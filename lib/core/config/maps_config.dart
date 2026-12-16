/// Konfigurasi Google Maps untuk layar alamat.
///
/// Kunci dibaca dari `--dart-define` supaya tidak tertanam di repository:
///
/// ```powershell
/// flutter run --dart-define=MAPS_API_KEY=AIza...
/// ```
///
/// Nilai yang sama harus sampai ke `AndroidManifest.xml` sebagai
/// `com.google.android.geo.API_KEY`. Itu diurus
/// `android/app/build.gradle.kts`, yang membaca properti `dart-defines`
/// milik Flutter (juga menerima `MAPS_API_KEY` dari
/// `android/local.properties` yang tidak di-commit).
///
/// Tanpa kunci, widget `GoogleMap` tidak dibangun sama sekali: membuat
/// `MapView` tanpa kunci membuat SDK Maps melempar `IllegalStateException`
/// di thread native, dan error itu tidak bisa ditangkap Dart (prosesnya
/// langsung dihentikan sistem). Lihat [isConfigured].
abstract final class MapsConfig {
  /// Nilai `--dart-define=MAPS_API_KEY=...` (string kosong bila tidak diisi).
  static const String apiKey = String.fromEnvironment('MAPS_API_KEY');

  /// `true` bila kunci peta tersedia sehingga `GoogleMap` aman dibuat.
  static bool get isConfigured => apiKey.trim().isNotEmpty;
}
