# SDD ledger — plan: docs/superpowers/plans/2026-12-18-polish-fitur.md

Workspace: repo bukan git; ledger disimpan di docs/superpowers/plans/.

Pre-flight: Task 1 produces onboarding provider + AppEntryScreen consumed by Task 2 (Haptics in OnboardingScreen) — no conflict expected.

## Task 1: Onboarding + gate route `/` — complete
- Create: `lib/core/onboarding/onboarding_provider.dart`, `lib/presentation/screens/onboarding/onboarding_screen.dart`, `lib/presentation/screens/onboarding/app_entry_screen.dart`
- Modify: `lib/core/router/app_router.dart` (route `/` → `const AppEntryScreen()`)
- Test: `test/onboarding_test.dart`
- Verification: `flutter test test/onboarding_test.dart` → 4/4 PASS.

## Task 2: Haptics helper + pemanggilan — complete
- Create: `lib/core/utils/haptics.dart` (`Haptics.tap()`, `Haptics.light()`, `Haptics.medium()`)
- Modify: onboarding, choose_place, services, customize, addons, schedule, checkout, payment, home (CTA/FAB)
- Test: `test/haptics_test.dart`
- Verification: `flutter test test/haptics_test.dart` → 3/3 PASS.

## Task 3: Pull-to-refresh — complete
- Modify: `home_screen.dart` (CustomScrollView), `bookings_screen.dart` (ListView), `promo_screen.dart` (ListView)
- Test: `test/refresh_indicator_test.dart`
- Also fixed: overflow Row kartu riwayat di `bookings_screen.dart` (tanggal/petugas/harga pakai Expanded/Flexible + ellipsis).
- Verification: `flutter test test/refresh_indicator_test.dart` → 3/3 PASS.

## Task 4: Copywriting audit — complete
- Modify models: `service.dart`, `place_type.dart`, `addon.dart`, `booking.dart`, `payment.dart`
- Modify screens: `choose_place_screen.dart`, `services_screen.dart`, `customize_screen.dart`, `addons_screen.dart`, `schedule_screen.dart`, `checkout_screen.dart`, `payment_screen.dart`, `messages_screen.dart`, `track_screen.dart`, `bookings_screen.dart`, `promo_screen.dart`, `rate_cleaner_screen.dart`, `help_support_screen.dart`, `legal_content.dart`, `payment_methods_screen.dart`, `home_screen.dart`
- Update assertions: `test/booking_flow_test.dart`, `test/track_screen_test.dart`, `test/home_screen_test.dart`
- TDD: assertion test diubah dulu → RED (8 gagal), lalu implementasi → GREEN.
- Verification: `flutter test` → 65/65 PASS; `flutter analyze` → 0 error/warning, 40 info `deprecated_member_use` (`package:flutter/material.dart`, pre-existing).

## Task 5: Dokumentasi — complete
- Update: `docs/QUICK_WINS.md`, `docs/ROADMAP.md`, checkbox plan, ledger ini.

## Rulings
- 2026-12-18: Provider onboarding memakai `AsyncNotifierProvider` manual (tanpa codegen) agar tidak perlu menambah file generated.
- 2026-12-18: `Haptics` berupa helper statis yang membungkus `HapticFeedback`; aman dipanggil di test/device tanpa dukungan getar.
- 2026-12-18: `onRefresh` memakai jeda 400ms + `Haptics.light()` (plan 350ms; 400ms dipilih agar animasi terasa selesai).
- 2026-12-18: Nama layanan produk (General Cleaning, Deep Cleaning, Bathroom & Kitchen, AC Cleaning) dan label nav bar (file read-only) tidak diubah.
- 2026-12-18: "cleaner" → "petugas", "rating" → "penilaian" pada teks UI; "Checkout" → "Ringkasan Pesanan"; "E-Wallet" → "Dompet Digital"; "Scan to pay"/"Scan QRIS" → "Pindai ..."; "% OFF" → "Hemat X%"; status uppercase jadi DIKONFIRMASI/DALAM PERJALANAN/SEDANG DIKERJAKAN/SELESAI.
- 2026-12-18: Typo legal "tercara" → "tercatat"; "checkout berikutnya" → "pembayaran berikutnya"; "di Home" → "di Beranda".
- 2026-12-18: Hapus unused import di `lib/core/router/app_router.dart` dan `test/refresh_indicator_test.dart` (warning analyze).

## Deferred minors
- Label tab nav bar "Home/Bookings/Chat/Profile" tetap Inggris karena `app_bottom_nav_bar.dart` read-only.
- Istilah standar dipertahankan: "Virtual Account", judul promo "Weekend Special", "payment gateway"/"cookie"/"email" di dokumen legal.
- APK release belum di-rebuild setelah paket polish ini (build terakhir sebelum Task 1–4).

Final review: self-review (no subagent tool)
