import 'package:firebase_core/firebase_core.dart';

/// Konfigurasi Firebase berbasis `--dart-define`.
///
/// Aplikasi harus bisa dijalankan tanpa file `google-services.json` agar
/// checkout lokal tetap aman. Bila `FIREBASE_APP_ID` dan `FIREBASE_API_KEY`
/// diisi, konfigurasi diambil dari `--dart-define`; bila tidak, aplikasi
/// mencoba memakai `google-services.json` bawaan Android dan, jika file itu
/// juga tidak ada, Firebase dinonaktifkan (mode offline/tiruan).
///
/// Contoh:
///
/// ```sh
/// flutter run \
///   --dart-define=FIREBASE_API_KEY=AIza... \
///   --dart-define=FIREBASE_APP_ID=1:1234567890:android:abcdef \
///   --dart-define=FIREBASE_MESSAGING_SENDER_ID=1234567890 \
///   --dart-define=FIREBASE_PROJECT_ID=bersihin-app \
///   --dart-define=FIREBASE_AUTH_DOMAIN=bersihin-app.firebaseapp.com
/// ```
class FirebaseConfig {
  const FirebaseConfig._();

  static const String apiKey = String.fromEnvironment('FIREBASE_API_KEY');
  static const String appId = String.fromEnvironment('FIREBASE_APP_ID');
  static const String messagingSenderId = String.fromEnvironment(
    'FIREBASE_MESSAGING_SENDER_ID',
  );
  static const String projectId = String.fromEnvironment('FIREBASE_PROJECT_ID');
  static const String authDomain = String.fromEnvironment(
    'FIREBASE_AUTH_DOMAIN',
  );
  static const String storageBucket = String.fromEnvironment(
    'FIREBASE_STORAGE_BUCKET',
  );

  /// `true` bila konfigurasi dasar Firebase lengkap.
  static bool get isConfigured =>
      apiKey.isNotEmpty && appId.isNotEmpty && messagingSenderId.isNotEmpty;

  /// Opsi Firebase dari `--dart-define`, atau `null` bila belum diisi.
  static FirebaseOptions? get options {
    if (!isConfigured) return null;

    return FirebaseOptions(
      apiKey: apiKey,
      appId: appId,
      messagingSenderId: messagingSenderId,
      projectId: projectId.isEmpty ? 'bersihin-app' : projectId,
      authDomain: authDomain.isEmpty ? null : authDomain,
      storageBucket: storageBucket.isEmpty ? null : storageBucket,
    );
  }
}
