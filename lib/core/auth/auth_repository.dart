import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../domain/providers/user_provider.dart';
import '../storage/token_storage.dart';

/// Client ID OAuth tipe "Web" dari Firebase Console.
///
/// Diperlukan Google Sign-In 7.x agar Firebase menerima `idToken`. Isi lewat
/// `--dart-define=GOOGLE_SERVER_CLIENT_ID=xxxx.apps.googleusercontent.com`.
const String googleServerClientId = String.fromEnvironment(
  'GOOGLE_SERVER_CLIENT_ID',
  defaultValue: '',
);

/// Kegagalan autentikasi yang sudah diterjemahkan ke bahasa Indonesia.
class AuthFailure implements Exception {
  const AuthFailure(this.message, {this.code});

  /// Pesan siap tampil di UI.
  final String message;

  /// Kode teknis dari Firebase (mis. `wrong-password`).
  final String? code;

  @override
  String toString() => 'AuthFailure($code): $message';
}

/// Sumber tunggal operasi autentikasi (Firebase + Google Sign-In).
///
/// Semua token disimpan di [TokenStorage] sehingga [ApiClient] bisa langsung
/// memasang header `Authorization` untuk permintaan berikutnya.
///
/// Firebase mungkin belum diinisialisasi (mis. google-services.json belum ada).
/// Bila `_firebaseAuth` null, semua operasi auth mengembalikan fallback kosong
/// (stream bernilai null, metode gagal dengan AuthFailure 'firebase-not-initialized'),
/// agar aplikasi tetap jalan tanpa auth/FCM.
class AuthRepository {
  AuthRepository({
    this.firebaseAuth,
    required TokenStorage tokenStorage,
    GoogleSignIn? googleSignIn,
  })  : _tokenStorage = tokenStorage,
        _googleSignIn = googleSignIn ?? GoogleSignIn.instance;

  final fb.FirebaseAuth? firebaseAuth;
  final TokenStorage _tokenStorage;
  final GoogleSignIn _googleSignIn;

  fb.FirebaseAuth get _firebaseAuth {
    if (firebaseAuth == null) {
      throw Exception('Firebase not initialized');
    }
    return firebaseAuth!;
  }

  bool _googleInitialized = false;

  /// Perubahan status login (sudah dipetakan ke model [User] aplikasi).
  Stream<User?> get authStateChanges {
    if (firebaseAuth == null) return Stream.value(null);
    return _firebaseAuth.authStateChanges().map(userFromFirebase);
  }

  /// Pengguna Firebase mentah, dipakai untuk operasi yang butuh objek asli.
  fb.User? get firebaseUser => firebaseAuth?.currentUser;

  Future<User?> signInWithEmailPassword(String email, String password) async {
    return _guard(() async {
      final credential = await _firebaseAuth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      await _persistTokens(credential.user);
      return userFromFirebase(credential.user);
    });
  }

  Future<User?> registerWithEmailPassword(
    String email,
    String password,
    String name,
  ) async {
    return _guard(() async {
      final credential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = credential.user;
      final trimmedName = name.trim();
      if (user != null && trimmedName.isNotEmpty) {
        await user.updateDisplayName(trimmedName);
        await user.reload();
      }
      final current = _firebaseAuth.currentUser ?? user;
      await _persistTokens(current);
      return userFromFirebase(current);
    });
  }

  Future<User?> signInWithGoogle() async {
    return _guard(() async {
      await _ensureGoogleInitialized();

      final GoogleSignInAccount account;
      try {
        account = await _googleSignIn.authenticate();
      } on GoogleSignInException catch (error) {
        if (error.code == GoogleSignInExceptionCode.canceled) {
          return null; // Pengguna menutup dialog: bukan error.
        }
        throw AuthFailure('Gagal masuk dengan Google. Silakan coba lagi.');
      }

      final idToken = account.authentication.idToken;
      if (idToken == null || idToken.isEmpty) {
        throw const AuthFailure(
          'ID token Google tidak tersedia. Periksa konfigurasi OAuth aplikasi.',
          code: 'missing-google-id-token',
        );
      }

      final credential = await _firebaseAuth.signInWithCredential(
        fb.GoogleAuthProvider.credential(idToken: idToken),
      );
      await _persistTokens(credential.user);
      return userFromFirebase(credential.user);
    });
  }

  Future<void> signOut() async {
    try {
      await _googleSignIn.signOut();
    } catch (_) {
      // Google Sign-In boleh gagal (belum pernah login) tanpa menggagalkan
      // proses keluar dari Firebase.
    }
    if (firebaseAuth != null) {
      await _firebaseAuth.signOut();
    }
    await _tokenStorage.clear();
  }

  Future<User?> getCurrentUser() async {
    if (firebaseAuth == null) return null;
    try {
      final user = _firebaseAuth.currentUser;
      if (user == null) return null;
      return userFromFirebase(user);
    } catch (_) {
      return null;
    }
  }

  /// ID token Firebase untuk dipakai sebagai Bearer token ke backend.
  ///
  /// Hasilnya sekaligus disimpan di [TokenStorage] agar interceptor [ApiClient]
  /// selalu memakai token terbaru.
  Future<String?> getIdToken({bool forceRefresh = false}) async {
    if (firebaseAuth == null) return null;
    try {
      final user = _firebaseAuth.currentUser;
      if (user == null) return null;
      final token = await user.getIdToken(forceRefresh);
      if (token != null && token.isNotEmpty) {
        await _tokenStorage.saveTokens(accessToken: token);
      }
      return token;
    } catch (_) {
      return null;
    }
  }

  /// Dipakai [ApiClient] saat server membalas 401: ambil token Firebase baru.
  Future<String?> refreshAccessToken() => getIdToken(forceRefresh: true);

  Future<void> sendPasswordResetEmail(String email) async {
    if (firebaseAuth == null) {
      throw AuthFailure('Firebase belum dikonfigurasi', code: 'firebase-not-initialized');
    }
    await _guard<void>(() async {
      await _firebaseAuth.sendPasswordResetEmail(email: email.trim());
    });
  }

  Future<void> _ensureGoogleInitialized() async {
    if (_googleInitialized) return;
    await _googleSignIn.initialize(
      serverClientId: googleServerClientId.isEmpty ? null : googleServerClientId,
    );
    _googleInitialized = true;
  }

  Future<void> _persistTokens(fb.User? user) async {
    if (user == null) return;
    final token = await user.getIdToken();
    if (token != null && token.isNotEmpty) {
      await _tokenStorage.saveTokens(accessToken: token);
    }
  }

  /// Membungkus pemanggilan Firebase agar semua kegagalan menjadi
  /// [AuthFailure] berbahasa Indonesia.
  Future<T?> _guard<T>(Future<T?> Function() action) async {
    try {
      return await action();
    } on AuthFailure {
      rethrow;
    } on fb.FirebaseAuthException catch (error) {
      throw AuthFailure(authMessageForCode(error.code), code: error.code);
    } on GoogleSignInException catch (error) {
      throw AuthFailure(
        'Gagal masuk dengan Google. Silakan coba lagi.',
        code: error.code.name,
      );
    } on StateError {
      throw const AuthFailure(
        'Layanan autentikasi belum siap. Jalankan ulang aplikasi.',
        code: 'firebase-not-initialized',
      );
    } catch (error) {
      throw AuthFailure('Terjadi kesalahan tak terduga. Silakan coba lagi.');
    }
  }
}

/// Memetakan pengguna Firebase ke model [User] aplikasi.
User? userFromFirebase(fb.User? user) {
  if (user == null) return null;
  final displayName = user.displayName?.trim();
  final fallbackName =
      user.email?.split('@').first ?? 'Pengguna BersihIn';
  return User(
    id: user.uid,
    name: displayName != null && displayName.isNotEmpty
        ? displayName
        : fallbackName,
    email: user.email ?? '',
    phone: user.phoneNumber ?? '',
    location: '',
    bookingsCount: 0,
    rating: 0,
    vouchersCount: 0,
    avatarUrl: user.photoURL ?? '',
    address: '',
    totalBookings: 0,
    vouchers: const <String>[],
  );
}

/// Pemetaan kode error Firebase Auth ke pesan berbahasa Indonesia.
String authMessageForCode(String code) {
  switch (code) {
    case 'invalid-email':
      return 'Format email tidak valid.';
    case 'user-disabled':
      return 'Akun ini telah dinonaktifkan.';
    case 'user-not-found':
    case 'wrong-password':
    case 'invalid-credential':
      return 'Email atau kata sandi salah.';
    case 'email-already-in-use':
      return 'Email sudah terdaftar. Silakan masuk.';
    case 'weak-password':
      return 'Kata sandi terlalu lemah (minimal 6 karakter).';
    case 'operation-not-allowed':
      return 'Metode masuk ini belum diaktifkan.';
    case 'too-many-requests':
      return 'Terlalu banyak percobaan. Coba lagi beberapa saat lagi.';
    case 'network-request-failed':
      return 'Tidak ada koneksi internet. Periksa jaringan Anda.';
    case 'requires-recent-login':
      return 'Silakan masuk ulang untuk melanjutkan.';
    default:
      return 'Gagal memproses permintaan. Silakan coba lagi.';
  }
}

/// Provider [fb.FirebaseAuth] tunggal.
///
/// Firebase mungkin belum diinisialisasi (mis. google-services.json belum ada).
/// Return nullable instance; bila `Firebase.apps.isEmpty` kembalikan `null`
/// agar AuthRepository bisa jalan dalam mode fallback.
final firebaseAuthProvider = Provider<fb.FirebaseAuth?>((ref) {
  if (Firebase.apps.isEmpty) {
    return null;
  }
  return fb.FirebaseAuth.instance;
});

/// Provider [AuthRepository] tunggal.
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(
    firebaseAuth: ref.watch(firebaseAuthProvider),
    tokenStorage: ref.watch(tokenStorageProvider),
  );
});

/// Status login aplikasi; `null` pada [AsyncValue.value] berarti belum masuk.
final authStateProvider = StreamProvider<User?>((ref) {
  return ref.watch(authRepositoryProvider).authStateChanges;
});
