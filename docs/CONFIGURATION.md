# Konfigurasi Build BersihIn

Semua kredensial dan alamat backend dibaca dari `--dart-define`, sehingga
tidak ada secret yang tertanam di dalam repository.

## Cara cepat (PowerShell)

```powershell
cd D:\DeepSeek_Harness\TechnoApp\bersihin

flutter run `
  --dart-define=API_BASE_URL=https://api.bersihin.example.com/v1 `
  --dart-define=MIDTRANS_CLIENT_KEY=SB-Mid-client-xxxxxxxx `
  --dart-define=MIDTRANS_MERCHANT_ID=G123456789 `
  --dart-define=MIDTRANS_SERVER_KEY=SB-Mid-server-xxxxxxxx `
  --dart-define=MIDTRANS_SNAP_URL=https://api.sandbox.midtrans.com `
  --dart-define=MIDTRANS_API_URL=https://api.sandbox.midtrans.com
```

## Daftar `--dart-define`

| Key | Default | Dipakai di | Catatan |
| --- | --- | --- | --- |
| `API_BASE_URL` | `https://api.bersihin.example.com/v1` | `lib/core/api/api_client.dart`, `lib/core/config/midtrans_config.dart` | Backend utama + proxy status pembayaran. Nilai default masih tiruan, sehingga `OfflineDetector` otomatis mematikan semua request jaringan. |
| `MIDTRANS_CLIENT_KEY` | `SB-Mid-client-REPLACE_WITH_YOUR_SANDBOX_CLIENT_KEY` | `lib/core/config/midtrans_config.dart` | Aman untuk disimpan di aplikasi (key publik). |
| `MIDTRANS_MERCHANT_ID` | `G000000000` | `lib/core/config/midtrans_config.dart` | `G...` untuk sandbox, `M...` untuk produksi. |
| `MIDTRANS_SERVER_KEY` | `SB-Mid-server-REPLACE_WITH_YOUR_SANDBOX_SERVER_KEY` | `lib/core/config/midtrans_config.dart` | **Jangan pernah** dipakai dari sisi aplikasi di produksi; harus di backend saja. |
| `MIDTRANS_SNAP_URL` | `https://api.sandbox.midtrans.com` | `lib/core/config/midtrans_config.dart` | Host Snap/Core API sandbox. |
| `MIDTRANS_API_URL` | `https://api.sandbox.midtrans.com` | `lib/core/config/midtrans_config.dart` | Host Core API sandbox. |
| `FIREBASE_API_KEY` | *(kosong)* | `lib/core/config/firebase_config.dart` | API key web Firebase. |
| `FIREBASE_APP_ID` | *(kosong)* | `lib/core/config/firebase_config.dart` | Format `1:1234567890:android:abcdef`. |
| `FIREBASE_MESSAGING_SENDER_ID` | *(kosong)* | `lib/core/config/firebase_config.dart` | Dipakai juga oleh FCM. |
| `FIREBASE_PROJECT_ID` | `bersihin-app` | `lib/core/config/firebase_config.dart` | Opsional. |
| `FIREBASE_AUTH_DOMAIN` | *(kosong)* | `lib/core/config/firebase_config.dart` | Opsional, dipakai untuk redirect auth web. |
| `FIREBASE_STORAGE_BUCKET` | *(kosong)* | `lib/core/config/firebase_config.dart` | Opsional. |
| `GOOGLE_SERVER_CLIENT_ID` | *(kosong)* | `lib/core/auth/auth_repository.dart` | Client ID OAuth dari Google Cloud Console (bukan client ID Android). |

## Firebase

Ada dua jalur konfigurasi:

1. **Lewat `--dart-define`** (disarankan untuk development dan CI).
   `lib/main.dart` memakai `FirebaseConfig.options` bila `FIREBASE_APP_ID`,
   `FIREBASE_API_KEY`, dan `FIREBASE_MESSAGING_SENDER_ID` terisi.
2. **Lewat `android/app/google-services.json`.** Salin berkas contoh
   `android/app/google-services.json.example`, ganti semua nilai
   `REPLACE_WITH_*` dengan data dari Firebase Console, lalu simpan sebagai
   `android/app/google-services.json`. Berkas ini tidak di-commit.

Bila tidak ada konfigurasi apa pun, `Firebase.initializeApp()` gagal dengan
aman, catch di `lib/main.dart`, dan aplikasi tetap berjalan dalam mode data
tiruan (tanpa auth dan tanpa push notification). Banner Mode Sandbox pada
halaman pembayaran menandakan kunci Midtrans masih placeholder.

## Mode data tiruan

`OfflineDetector.isPlaceholder(baseUrl)` menyalakan mode ini secara otomatis
bila `API_BASE_URL` masih berupa domain `.example.com`. Semua repository
kemudian mengembalikan data lokal, sehingga aplikasi tetap bisa didemokan
tanpa backend.

## Build rilis

```powershell
flutter build apk --release `
  --dart-define=API_BASE_URL=https://api.bersihin.co.id/v1 `
  --dart-define=MIDTRANS_CLIENT_KEY=... `
  --dart-define=MIDTRANS_MERCHANT_ID=M... `
  --dart-define=MIDTRANS_SNAP_URL=https://app.midtrans.com/snap/v1 `
  --dart-define=MIDTRANS_API_URL=https://api.midtrans.com
```

`android/app/build.gradle.kts` masih memakai signing key debug untuk build
release. Ganti dengan keystore rilis sebelum dikirim ke Play Store.
