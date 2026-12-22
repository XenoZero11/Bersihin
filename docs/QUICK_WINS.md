# Quick Wins — Bisa Dikerjakan 1–2 Hari

> Cocok untuk momentum "ngoding santai" sambil nunggu keputusan fitur besar.

---

## ✅ Sudah Siap di Kode (Cuma Butuh Wiring)

| # | Fitur | File Terkait | Estimasi |
|---|-------|--------------|----------|
| 1 | **Dark Mode Toggle** | `settings/theme_screen.dart`, `AppTheme`, `main.dart` | 2 jam |
| 2 | **Address CRUD** (lokal Isar) | `address_list_screen.dart`, `address_picker_screen.dart`, `user_repository_impl.dart` | 4 jam |
| 3 | **Invoice PDF** di hasil bayar | `payment_result_screen.dart`, `pdf` package | 3 jam |
| 4 | ✅ **Onboarding Screen** (3 slide) — selesai | `onboarding_screen.dart`, `shared_preferences` | 3 jam |
| 5 | ✅ **Haptic Feedback** tombol utama — selesai | `checkout_screen.dart`, `payment_screen.dart`, `HapticFeedback` | 1 jam |
| 6 | **Empty State Illustrations** | `bookings_screen.dart`, `promo_screen.dart`, `address_list_screen.dart` | 2 jam |

---

## 🎯 Impact Tinggi, Effort Rendah

| # | Fitur | Kenapa Penting |
|---|-------|----------------|
| 1 | ✅ **Copywriting Audit** — selesai | Semua teks Indo natural, konsisten (sudah 80% tapi ada yang masih "Payment method", "Lanjut ke pembayaran" dll) |
| 2 | **Loading Shimmer** | UX saat fetch data (Home, Promo, Booking) — pakai `shimmer` package |
| 3 | ✅ **Pull-to-Refresh** — selesai | `RefreshIndicator` di Home, Bookings, Promo |
| 4 | **Snackbar/Toast System** | Wrapper `AppSnackBar` biar konsisten (success/error/info) |
| 5 | **Image Cache Placeholder** | `cached_network_image` sudah dipakai, tapi placeholder masih default grey |

---

## 🧪 Test & Quality (Non-Fitur)

| # | Task | Command |
|---|------|---------|
| 1 | **Coverage Report** | `flutter test --coverage && genhtml coverage/lcov.info -o coverage/html` |
| 2 | **Golden Test Setup** | `flutter pub add --dev golden_toolkit` + 1 test screenshot |
| 3 | **Integration Test Skeleton** | `integration_test/booking_flow_test.dart` pakai `flutter_driver` |
| 4 | **Analyze Strict** | `flutter analyze --fatal-infos` (matikan info deprecation) |

---

## 📦 Siap Build & Deploy

| # | Task | Status |
|---|------|--------|
| 1 | **Build AAB** (Play Store) | `flutter build appbundle --release` — belum dicoba |
| 2 | **Fastlane Setup** | `fastlane init` → deploy Internal Testing otomatis |
| 3 | **GitHub Actions CI** | `.github/workflows/ci.yml` — test + analyze + build APK |
| 4 | **Sentry/Error Tracking** | `sentry_flutter` init + DSN |

---

## 🎨 Polish UI (Visual Only)

| # | Perubahan | File |
|---|-----------|------|
| 1 | **Rounded AppBar** di semua screen | `AppTheme.appBarTheme` |
| 2 | **Consistent Spacing** (8dp grid) | Cari hardcoded `16`, `24`, `32` → pakai `AppSpacing` constant |
| 3 | **Button Loading State** | `ElevatedButton` → `LoadingButton` wrapper |
| 4 | **Bottom Sheet Standard** | `showModalBottomSheet` → `AppBottomSheet` (rounded top, drag handle) |
| 5 | **Typography Scale** | `AppTextStyles` (heading, body, caption, button) |

---

## 🚀 Saran Urutan Pengerjaan (Kalau Mau Lanjut Besok)

```
Hari 1 (2–3 jam):
  1. Dark Mode Toggle          ← paling gampang, visible banget
  2. Haptic Feedback           ← 1 jam, feel "premium"
  3. Copywriting Audit         ← baca semua string, fix yang aneh

Hari 2 (3–4 jam):
  4. Address CRUD              ← core fitur, user butuh simpan alamat
  5. Onboarding Screen         ← first impression, retention

Hari 3 (opsional):
  6. Invoice PDF               ← value add untuk user bisnis
  7. Golden Test 1 screen      ← CI cek regression UI
```

---

> **Selesai 2026-12-18** (paket polish, tanpa dependency baru, 65 test pass): Onboarding 3 slide sekali-tampil, Haptic Feedback, Pull-to-Refresh, Copywriting Audit. Detail: `docs/superpowers/specs/2026-12-18-polish-fitur-design.md`.

> **Catatan**: Semua dependensi sudah di `pubspec.yaml` (`pdf`, `shimmer`, `shared_preferences`, `cached_network_image`, `isar_community`, `go_router`, `riverpod`, `freezed`). Cukup `flutter pub get` lalu coding.