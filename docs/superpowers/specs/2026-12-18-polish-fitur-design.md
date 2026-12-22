# Design: Paket Polish Fitur — Onboarding, Haptic, Pull-to-Refresh, Audit Copywriting

Tanggal: 2026-12-18
Status: disetujui (scope dipilih user: Onboarding, Haptic feedback, Pull-to-refresh, Copywriting audit)

## Intent

Meningkatkan rasa "aplikasi jadi" pada Bersihin tanpa menambah dependency
dan tanpa mengubah `AppTheme` maupun `AppBottomNavBar` (read only).

## Goals

- Onboarding 3 slide singkat, hanya tampil sekali (flag `has_seen_onboarding`
  di SharedPreferences), dengan gate di route `/`.
- Haptic feedback ringan pada tombol aksi utama (CTA/FAB Home, tombol lanjut
  alur pemesanan, tombol bayar, tombol onboarding).
- Pull-to-refresh di Home, Bookings, dan Promo.
- Copywriting UI konsisten Bahasa Indonesia; nama layanan produk
  ("General Cleaning", "Deep Cleaning", "Bathroom & Kitchen", "AC Cleaning")
  dipertahankan.

## Non-goals

- Tidak menambah dependency di `pubspec.yaml` (invoice PDF ditunda).
- Tidak mengubah `AppTheme` / `AppBottomNavBar`; label tab "Home"/"Bookings"
  di nav bar yang read-only tidak diubah.
- Tidak menyentuh dark mode / address CRUD (sudah berjalan).
- Empty state & invoice PDF tidak dikerjakan.

## Approaches

1. **Onboarding gate di route `/` (dipilih).** Route `/` menampilkan
   `AppEntryScreen` yang menonton provider onboarding (`AsyncNotifierProvider`
   manual, tanpa codegen) lalu memilih `OnboardingScreen` atau `HomeScreen`.
   `context.go('/')` yang sudah ada tetap bekerja. Alternatif ditolak: route
   `/onboarding` terpisah (harus mengubah semua navigasi + redirect) dan
   mengganti `HomeScreen` route (mengganggu widget test Home).
2. **Helper `Haptics` statis (dipilih).** Membungkus `HapticFeedback` Flutter
   tanpa dependency; dipanggil di closure tombol aksi utama. Alternatif
   ditolak: wrapper widget (menambah lapisan UI).
3. **`RefreshIndicator` + `AlwaysScrollableScrollPhysics` (dipilih).** Data
   saat ini lokal/mock, jadi refresh memakai jeda singkat sebagai umpan balik
   visual. Alternatif ditolak: memanggil API palsu.
4. **Terjemahan langsung di string UI (dipilih).** Mengganti string Inggris di
   layar/model dan memperbarui assertion test yang terdampak. Alternatif
   ditolak: layer lokalisasi `intl` (terlalu besar untuk scope ini).

## Perubahan

| Area | File |
|---|---|
| Onboarding | `lib/core/onboarding/onboarding_provider.dart`, `lib/presentation/screens/onboarding/onboarding_screen.dart`, `lib/presentation/screens/onboarding/app_entry_screen.dart`, `lib/core/router/app_router.dart` |
| Haptic | `lib/core/utils/haptics.dart` + pemanggilan di Home, choose-place, services, customize, addons, schedule, checkout, payment, onboarding |
| Pull-to-refresh | `home_screen.dart`, `bookings_screen.dart`, `promo_screen.dart` |
| Copywriting | `choose_place_screen.dart`, `services_screen.dart`, `customize_screen.dart`, `addons_screen.dart`, `schedule_screen.dart`, `checkout_screen.dart`, `messages_screen.dart`, `track_screen.dart`, `bookings_screen.dart`, `promo_screen.dart`, `rate_cleaner_screen.dart`, `help_support_screen.dart`, `place_type.dart`, `service.dart`, `addon.dart`, `booking.dart` |
| Test | update `booking_flow_test.dart`, `track_screen_test.dart`, `home_screen_test.dart`; tambah `onboarding_test.dart`, `refresh_indicator_test.dart` |

## Verifikasi

- `flutter test` seluruhnya hijau.
- `flutter analyze` tanpa error/warning baru.
- Review manual: onboarding tampil sekali, tombol utama bergetar, tarik-untuk-
  refresh bekerja di 3 layar, tidak ada teks Inggris user-facing tersisa
  (selain nama layanan produk & label nav bar read-only).
