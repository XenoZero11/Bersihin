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
  '/settings/personal-info',
  '/settings/addresses',
  '/settings/payment-methods',
  '/settings/help-support',
  '/settings/terms',
  '/settings/privacy',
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
  '/bookings',
  '/profile',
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
/// Jika Firebase belum dikonfigurasi (`firebaseAuth == null`),anggap pengguna
/// sudah "login" agar aplikasi bisa dipakai tanpa autentikasi (mode demo/offline).
final authGuardProvider = Provider<AuthGuard>((ref) {
  final repository = ref.watch(authRepositoryProvider);
  final firebaseAuth = ref.watch(firebaseAuthProvider);
  return AuthGuard(
    isAuthenticated: () => firebaseAuth != null ? repository.firebaseUser != null : true,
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
