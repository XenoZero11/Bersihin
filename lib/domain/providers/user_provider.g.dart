// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Profil pengguna yang sedang masuk.
///
/// Sumber datanya adalah [authStateProvider] (Firebase Auth), bukan data
/// hardcoded. Selama pengguna belum masuk, nilai ini adalah profil kosong —
/// layar yang membutuhkannya sudah dilindungi oleh `authGuardProvider`.

@ProviderFor(CurrentUserNotifier)
final currentUserProvider = CurrentUserNotifierProvider._();

/// Profil pengguna yang sedang masuk.
///
/// Sumber datanya adalah [authStateProvider] (Firebase Auth), bukan data
/// hardcoded. Selama pengguna belum masuk, nilai ini adalah profil kosong —
/// layar yang membutuhkannya sudah dilindungi oleh `authGuardProvider`.
final class CurrentUserNotifierProvider
    extends $NotifierProvider<CurrentUserNotifier, User> {
  /// Profil pengguna yang sedang masuk.
  ///
  /// Sumber datanya adalah [authStateProvider] (Firebase Auth), bukan data
  /// hardcoded. Selama pengguna belum masuk, nilai ini adalah profil kosong —
  /// layar yang membutuhkannya sudah dilindungi oleh `authGuardProvider`.
  CurrentUserNotifierProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'currentUserProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$currentUserNotifierHash();

  @$internal
  @override
  CurrentUserNotifier create() => CurrentUserNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(User value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<User>(value),
    );
  }
}

String _$currentUserNotifierHash() =>
    r'bfa43ac4aa28b589545f179d6088e6b34c58ee07';

/// Profil pengguna yang sedang masuk.
///
/// Sumber datanya adalah [authStateProvider] (Firebase Auth), bukan data
/// hardcoded. Selama pengguna belum masuk, nilai ini adalah profil kosong —
/// layar yang membutuhkannya sudah dilindungi oleh `authGuardProvider`.

abstract class _$CurrentUserNotifier extends $Notifier<User> {
  User build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<User, User>;
    final element = ref.element as $ClassProviderElement<
        AnyNotifier<User, User>, User, Object?, Object?>;
    return element.handleCreate(ref, build);
  }
}
