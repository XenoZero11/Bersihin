# Paket Polish Fitur Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Menambahkan onboarding sekali-tampil, haptic feedback tombol utama, pull-to-refresh, dan merapikan copywriting UI ke Bahasa Indonesia.

**Architecture:** Provider onboarding manual (`AsyncNotifierProvider`) dengan SharedPreferences, `AppEntryScreen` sebagai gate route `/`, helper statis `Haptics`, `RefreshIndicator` di tiga layar, dan terjemahan string di layar/model.

**Tech Stack:** Flutter, flutter_riverpod, shared_preferences, go_router, flutter_test.

**Spec:** `docs/superpowers/specs/2026-12-18-polish-fitur-design.md`

## Global Constraints

- Jangan mengubah `lib/core/theme/app_theme.dart` dan `lib/presentation/widgets/app_bottom_nav_bar.dart`.
- Jangan menambah dependency di `pubspec.yaml`.
- Jangan menghapus provider/route yang ada.
- Semua test suite harus lolos; `flutter analyze` tanpa error/warning baru.
- Nama layanan produk dipertahankan: General Cleaning, Deep Cleaning, Bathroom & Kitchen, AC Cleaning.

## Review Focus

- SharedPreferences gagal/kosong saat boot → onboarding tetap tampil, tidak crash.
- Onboarding selesai (Lewati/Mulai) → flag tersimpan dan Home langsung tampil.
- Layar dengan konten pendek tetap bisa ditarik refresh (AlwaysScrollableScrollPhysics).
- Layar sempit 320dp tetap tanpa overflow setelah copy Indonesia lebih panjang.
- Label status panjang di pill Bookings/Track tidak overflow.

---

### Task 1: Onboarding + gate route `/`

**Files:**
- Create: `lib/core/onboarding/onboarding_provider.dart`
- Create: `lib/presentation/screens/onboarding/onboarding_screen.dart`
- Create: `lib/presentation/screens/onboarding/app_entry_screen.dart`
- Modify: `lib/core/router/app_router.dart`
- Test: `test/onboarding_test.dart`

**Interfaces:**
- Produces: `onboardingSeenProvider` (`AsyncNotifierProvider<OnboardingNotifier, bool>`), `OnboardingNotifier.complete()`, `const AppEntryScreen()`, `const OnboardingScreen()`.

- [x] **Step 1: Write failing test** — `test/onboarding_test.dart`:
  - `SharedPreferences.setMockInitialValues({})` → pump `ProviderScope(MaterialApp(home: AppEntryScreen()))` → `pumpAndSettle` → `find.text('Bersih-bersih Tanpa Ribet')` findsOneWidget; tap `Lanjut` 2x, tap `Mulai Sekarang`, `pumpAndSettle` → `find.byType(HomeScreen)` findsOneWidget; `SharedPreferences.getInstance().getBool('has_seen_onboarding') == true`.
  - `{'has_seen_onboarding': true}` → langsung `HomeScreen`, onboarding tidak tampil.
- [x] **Step 2: Run test** → gagal (file belum ada).
- [x] **Step 3: Implement** provider, `OnboardingScreen` (3 slide PageView, indikator, Lewati, Lanjut/Mulai Sekarang, haptic), `AppEntryScreen` gate, ubah route `/` ke `const AppEntryScreen()`.
- [x] **Step 4: Run `flutter test test/onboarding_test.dart`** → PASS.

### Task 2: Haptics helper + pemanggilan tombol utama

**Files:**
- Create: `lib/core/utils/haptics.dart`
- Modify: Home, choose-place, services, customize, addons, schedule, checkout, payment, onboarding.

**Interfaces:**
- Produces: `Haptics.tap()`, `Haptics.light()`, `Haptics.medium()`.

- [x] **Step 1: Implement helper** membungkus `HapticFeedback.selectionClick/lightImpact/mediumImpact`.
- [x] **Step 2: Panggil** di CTA/FAB Home, Pesan Cepat, tombol lanjut alur, tombol Bayar, tombol onboarding.
- [x] **Step 3: `flutter test`** → tetap PASS.

### Task 3: Pull-to-refresh

**Files:**
- Modify: `home_screen.dart`, `bookings_screen.dart`, `promo_screen.dart`
- Test: `test/refresh_indicator_test.dart`, `test/home_screen_test.dart`

- [x] **Step 1: Test** memastikan `RefreshIndicator` ada di Home, Bookings, Promo dan drag-down tidak menimbulkan exception.
- [x] **Step 2: Implement** `RefreshIndicator(onRefresh: jeda 350ms)` + `AlwaysScrollableScrollPhysics`.
- [x] **Step 3: Jalankan test** → PASS.

### Task 4: Audit copywriting

**Files:** model (`place_type.dart`, `service.dart`, `addon.dart`, `booking.dart`) dan layar (`choose_place`, `services`, `customize`, `addons`, `schedule`, `checkout`, `messages`, `track`, `bookings`, `promo`, `rate_cleaner`, `help_support`) + update assertion test (`booking_flow_test.dart`, `track_screen_test.dart`).

- [x] **Step 1: Terjemahkan** string Inggris user-facing; pertahankan nama layanan produk; "cleaner" → "petugas", "rating" → "penilaian" pada teks UI; status `CONFIRMED/ON THE WAY/IN PROGRESS/COMPLETED` → `DIKONFIRMASI/DALAM PERJALANAN/SEDANG DIKERJAKAN/SELESAI`; "% OFF" → "Hemat X%".
- [x] **Step 2: Update test** yang meng-assert copy lama.
- [x] **Step 3: Jalankan `flutter test` + `flutter analyze`** → PASS, 0 error/warning baru.

### Task 5: Dokumentasi

- [x] Update `docs/QUICK_WINS.md` / `docs/ROADMAP.md` mencatat item selesai.
