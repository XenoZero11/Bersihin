// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'theme_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Penyedia mode tema aplikasi dengan persistensi ke SharedPreferences.

@ProviderFor(ThemeModeNotifier)
final themeModeProvider = ThemeModeNotifierProvider._();

/// Penyedia mode tema aplikasi dengan persistensi ke SharedPreferences.
final class ThemeModeNotifierProvider
    extends $AsyncNotifierProvider<ThemeModeNotifier, AppThemeMode> {
  /// Penyedia mode tema aplikasi dengan persistensi ke SharedPreferences.
  ThemeModeNotifierProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'themeModeProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$themeModeNotifierHash();

  @$internal
  @override
  ThemeModeNotifier create() => ThemeModeNotifier();
}

String _$themeModeNotifierHash() => r'e0903d5746cfa202233fa51cb7418c21cc3c33af';

/// Penyedia mode tema aplikasi dengan persistensi ke SharedPreferences.

abstract class _$ThemeModeNotifier extends $AsyncNotifier<AppThemeMode> {
  FutureOr<AppThemeMode> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<AppThemeMode>, AppThemeMode>;
    final element = ref.element as $ClassProviderElement<
        AnyNotifier<AsyncValue<AppThemeMode>, AppThemeMode>,
        AsyncValue<AppThemeMode>,
        Object?,
        Object?>;
    return element.handleCreate(ref, build);
  }
}

/// Provider yang mengekspos [ThemeMode] Flutter berdasarkan [AppThemeMode] aktif.

@ProviderFor(appThemeMode)
final appThemeModeProvider = AppThemeModeProvider._();

/// Provider yang mengekspos [ThemeMode] Flutter berdasarkan [AppThemeMode] aktif.

final class AppThemeModeProvider
    extends $FunctionalProvider<ThemeMode, ThemeMode, ThemeMode>
    with $Provider<ThemeMode> {
  /// Provider yang mengekspos [ThemeMode] Flutter berdasarkan [AppThemeMode] aktif.
  AppThemeModeProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'appThemeModeProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$appThemeModeHash();

  @$internal
  @override
  $ProviderElement<ThemeMode> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ThemeMode create(Ref ref) {
    return appThemeMode(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ThemeMode value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ThemeMode>(value),
    );
  }
}

String _$appThemeModeHash() => r'527e4f943855ab658c270769842b8cb1e45720e0';
