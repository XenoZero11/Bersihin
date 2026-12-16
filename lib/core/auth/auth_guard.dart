import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'auth_repository.dart';

/// Rute yang boleh diakses tanpa login.
const Set<String> publicRoutes = <String>{
  '/',
  '/login',
  '/register',
  '/forgot-password',
  '/settings/theme',
  '/settings/help-support',
  '/settings/terms',
  '/settings/privacy',
  // Halaman ini merender state "belum masuk" sendiri (dengan CTA Masuk/Daftar),
  // jadi tidak dialihkan paksa ke /login.
  '/bookings',
  '/profile',
  // Chat punya state "belum masuk" sendiri (dengan CTA Masuk/Daftar), jadi
  // tab Chat tidak boleh dialihkan paksa ke /login.
  '/messages',
};

/// Rute alur pemesanan yang wajib login.
const Set<String> protectedRoutes = <String>{
  '/choose-place',
  '/services',
  '/customize',
  '/addons',
  '/schedule',
  '/checkout',
  '/track',
  '/messages',
};

/// Apakah [location] termasuk rute publik (login/daftar/lupa sandi).
bool isPublicRoute(String location) {
  return publicRoutes.any(
    (route) => location == route || location.startsWith('$route/'),
  );
}

/// Apakah [location] perlu login.
///
/// Selain [protectedRoutes], rute berparameter seperti `/track/:id` dan
/// `/messages/:id` juga ikut dilindungi. Rute tak dikenal tetap dilindungi
/// (secure by default) supaya fitur baru tidak bocor tanpa sengaja.
bool isProtectedRoute(String location) {
  if (isPublicRoute(location)) return false;
  if (location == '/') return false;
  return true;
}

/// Logika `redirect` GoRouter untuk autentikasi.
///
/// - Belum login + rute dilindungi → `/login?from=<lokasi>`
/// - Sudah login + membuka `/login` atau `/register` → `/` atau `from`
class AuthGuard {
  const AuthGuard({required this.isAuthenticated});

  /// Status login saat ini (sinkron, mis. `FirebaseAuth.currentUser != null`).
  final bool Function() isAuthenticated;

  /// Menerjemahkan [AuthGuard] menjadi callback `redirect` GoRouter.
  String? call(GoRouterState state) {
    final location = state.matchedLocation;
    final signedIn = isAuthenticated();

    if (!signedIn) {
      if (!isProtectedRoute(location)) return null;
      final from = state.uri.toString();
      return Uri(
        path: '/login',
        queryParameters: from == '/login' ? null : <String, String>{'from': from},
      ).toString();
    }

    if (location == '/login' || location == '/register') {
      final target = state.uri.queryParameters['from'];
      if (target != null && target.startsWith('/') && !isPublicRoute(target)) {
        return target;
      }
      return '/';
    }

    return null;
  }
}

/// Guard yang dipakai [appRouterProvider].
///
/// Jika Firebase belum dikonfigurasi (`firebaseAuth == null`), gunakan
/// [authStateProvider] untuk mengecek status login (akan `null` sampai login
/// manual dilakukan). Ini memastikan rute terlindung tetap memerlukan login
/// meski Firebase belum aktif (mode demo/offline pakai autentikasi lokal).
final authGuardProvider = Provider<AuthGuard>((ref) {
  final repository = ref.watch(authRepositoryProvider);
  final firebaseAuth = ref.watch(firebaseAuthProvider);
  return AuthGuard(
    isAuthenticated: () {
      if (firebaseAuth != null) {
        return repository.firebaseUser != null;
      }
      // Firebase tidak tersedia: cek apakah ada user dari authStateProvider
      // (mis. login manual/offline). Kalau null → belum login.
      final authState = ref.read(authStateProvider);
      return authState.value != null;
    },
  );
});

/// [Listenable] yang berdering setiap status login berubah.
///
/// Dipasang sebagai `refreshListenable` GoRouter agar `redirect` dijalankan
/// ulang saat login/logout tanpa perlu membuat ulang router (stack navigasi
/// tetap terjaga).
class AuthRefreshNotifier extends ChangeNotifier {
  AuthRefreshNotifier(Stream<Object?> authState) {
    _subscription = authState.listen(
      (_) => notifyListeners(),
      onError: (Object _) => notifyListeners(),
    );
  }

  late final StreamSubscription<Object?> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

final authRefreshListenableProvider = Provider<AuthRefreshNotifier>((ref) {
  final notifier = AuthRefreshNotifier(
    ref.watch(authRepositoryProvider).authStateChanges,
  );
  ref.onDispose(notifier.dispose);
  return notifier;
});
