import 'package:flutter/material.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'theme_provider.g.dart';

/// Mode tema yang didukung aplikasi.
enum AppThemeMode {
  /// Ikuti pengaturan sistem (light/dark).
  system,

  /// Paksa tema terang.
  light,

  /// Paksa tema gelap.
  dark,
}

/// Penyedia mode tema aplikasi dengan persistensi ke SharedPreferences.
@riverpod
class ThemeModeNotifier extends _$ThemeModeNotifier {
  static const _key = 'app_theme_mode';

  @override
  Future<AppThemeMode> build() async {
    final prefs = await SharedPreferences.getInstance();
    final index = prefs.getInt(_key) ?? AppThemeMode.system.index;
    return AppThemeMode.values[index];
  }

  /// Mengubah mode tema dan menyimpannya.
  Future<void> setThemeMode(AppThemeMode mode) async {
    state = AsyncValue.data(mode);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_key, mode.index);
  }
}

/// Provider yang mengekspos [ThemeMode] Flutter berdasarkan [AppThemeMode] aktif.
@riverpod
ThemeMode appThemeMode(Ref ref) {
  final asyncMode = ref.watch(themeModeProvider);
  return asyncMode.when(
    data: (mode) {
      switch (mode) {
        case AppThemeMode.system:
          return ThemeMode.system;
        case AppThemeMode.light:
          return ThemeMode.light;
        case AppThemeMode.dark:
          return ThemeMode.dark;
      }
    },
    loading: () => ThemeMode.system,
    error: (_, __) => ThemeMode.system,
  );
}