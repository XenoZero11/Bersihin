import 'dart:io' show Platform;

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart' show debugPrint, kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:permission_handler/permission_handler.dart';

import 'core/config/firebase_config.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_provider.dart';

/// Inisialisasi Firebase dan jalankan aplikasi.
///
/// Firebase bersifat *best effort*: bila konfigurasi platform belum lengkap
/// (mis. `google-services.json` belum ada) aplikasi tetap dijalankan dengan
/// dasar API + penyimpanan token, hanya fitur auth/FCM yang tidak aktif.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final firebaseReady = await _initializeFirebase();

  await initializeDateFormatting('id_ID', null);

  if (firebaseReady) {
    _setupMessaging();
  }

  runApp(const ProviderScope(child: BersihinApp()));
}

/// Menginisialisasi Firebase Core. Mengembalikan `true` bila berhasil.
///
/// Urutan percobaan:
/// 1. Opsi dari `--dart-define` (`FirebaseConfig.options`).
/// 2. Konfigurasi bawaan Android dari `google-services.json` (kalau file
///    tersebut ada di `android/app/`).
/// 3. Gagal → Firebase dimatikan, aplikasi tetap berjalan dengan data tiruan.
Future<bool> _initializeFirebase() async {
  try {
    final options = FirebaseConfig.options;
    if (options != null) {
      await Firebase.initializeApp(options: options);
      return true;
    }
    await Firebase.initializeApp();
    return true;
  } catch (error) {
    debugPrint('Firebase belum dikonfigurasi: $error');
    return false;
  }
}

/// Handler latar belakang untuk pesan push.
///
/// Harus berupa fungsi top-level dan dibungkus `@pragma('vm:entry-point')`
/// agar tidak dihapus AOT compiler.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // Pastikan Firebase tersedia pada isolate latar belakang.
  try {
    await Firebase.initializeApp();
  } catch (_) {
    // Abaikan — notifikasi tetap ditampilkan oleh sistem.
  }
  debugPrint('Pesan latar belakang: ${message.messageId}');
}

/// Mendaftarkan handler latar belakang dan berlangganan topik notifikasi.
void _setupMessaging() {
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

  FirebaseMessaging.instance.getInitialMessage().then((message) {
    if (message != null) {
      debugPrint('Dibuka dari notifikasi: ${message.messageId}');
    }
  });

  FirebaseMessaging.onMessage.listen((message) {
    debugPrint('Pesan diterima saat aplikasi terbuka: ${message.messageId}');
  });

  FirebaseMessaging.instance.subscribeToTopic('booking_updates').then((_) {
    debugPrint('Berlangganan topik booking_updates');
  }).catchError((Object error) {
    debugPrint('Gagal berlangganan topik: $error');
  });
}

/// Meminta izin yang dibutuhkan aplikasi.
///
/// - `POST_NOTIFICATIONS` (Android 13+) untuk notifikasi status booking.
/// - `LOCATION` untuk memilih alamat lewat peta / lokasi saat ini.
///
/// Dijalankan sekali saat layar utama pertama kali dibuka dan tidak pernah
/// mengganggu alur: penolakan izin hanya membuat fitur terkait memakai
/// fallback (mis. pilih alamat manual).
Future<void> requestAppPermissions() async {
  if (kIsWeb || !(Platform.isAndroid || Platform.isIOS)) return;

  try {
    final notifications = Permission.notification;
    if (await notifications.isDenied) {
      await notifications.request();
    }

    final location = Permission.locationWhenInUse;
    if (await location.isDenied) {
      await location.request();
    }
  } catch (_) {
    // Izin tidak wajib — abaikan bila platform tidak mendukung.
  }
}

class BersihinApp extends ConsumerWidget {
  const BersihinApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    final themeMode = ref.watch(appThemeModeProvider);

    return MaterialApp.router(
      title: 'Bersihin',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      routerConfig: router,
      builder: (context, child) {
        // Minta izin setelah frame pertama agar dialog tidak menutupi splash.
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _PermissionGate.ensureRequested();
        });
        return child ?? const SizedBox.shrink();
      },
    );
  }
}

/// Penjaga agar dialog izin hanya muncul sekali per proses.
class _PermissionGate {
  static bool _requested = false;

  static void ensureRequested() {
    if (_requested) return;
    _requested = true;
    requestAppPermissions();
  }
}
