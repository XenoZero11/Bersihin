// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Profil pengguna (mock data untuk mode tanpa login).

@ProviderFor(CurrentUserNotifier)
final currentUserProvider = CurrentUserNotifierProvider._();

/// Profil pengguna (mock data untuk mode tanpa login).
final class CurrentUserNotifierProvider
    extends $NotifierProvider<CurrentUserNotifier, User> {
  /// Profil pengguna (mock data untuk mode tanpa login).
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
    r'b165957f51c60ae20fdefa151defe4b0ea7eb6b0';

/// Profil pengguna (mock data untuk mode tanpa login).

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
