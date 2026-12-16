# Alur Pemesanan Ends-to-End Mode Demo — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Membawa pengguna dari Home sampai layar rating dalam satu alur pemesanan yang utuh di emulator, tanpa login dan tanpa kunci Midtrans sungguhan.

**Architecture:** State alur dipindah ke provider keep-alive (`bookingFlowProvider` sudah, `activeBookingProvider` menyusul). `BookingFlowNotifier.confirmBooking()` membangun objek `Booking` dari state alur dan menyimpannya ke `activeBookingProvider`. Pembayaran memakai mode demo lokal di `PaymentRepository` selama kunci Midtrans masih placeholder. `TrackScreen` menjalankan timer yang majukan status booking secara bertahap sampai `completed`, lalu menampilkan CTA rating.

**Tech Stack:** Flutter 3.x, Riverpod 3.5 + riverpod_generator 4 (`@Riverpod(keepAlive: true)`), Freezed, go_router 18, `flutter_test`.

**Spec:** `docs/superpowers/specs/2026-12-17-demo-booking-flow-design.md`

## Global Constraints

- Bahasa: identifier & komentar kode dalam Bahasa Indonesia (mengikuti gaya repo yang ada).
- Tidak mengubah `AppTheme`, `AppBottomNavBar`, dan pola UI/UX layar yang sudah ada; tambahan hanya berupa badge "Mode demo" pada layar pembayaran dan status-dependent headline di Track.
- Kunci API tidak boleh di-commit. `MAPS_API_KEY` & kunci Midtrans hanya lewat `--dart-define` / `local.properties`.
- Semua perintah shell di repo `D:\DeepSeek_Harness\TechnoApp\bersihin` wajib memakai: `$env:GIT_DIR=""; $env:GIT_INDEX_FILE=""; $env:GIT_WORK_TREE=""; $env:JAVA_HOME="C:\Program Files\Android\Android Studio\jbr"; $env:ANDROID_HOME="$env:LOCALAPPDATA\Android\sdk"; $env:PATH="C:\src\flutter\bin;C:\Program Files\Git\cmd;$env:PATH"`.
- `flutter analyze` keluar dengan exit code 1 yang berisi `NativeCommandError` diabaikan **hanya** bila tidak ada baris `error`/`warning`.
- Setiap task berakhir dengan commit; tidak ada dua task dalam satu commit.

## Review Focus

- Navigasi keluar dari `/checkout` sebelum metode pembayaran dipilih → tombol lanjut harus tetap nonaktif (regresi gerbang checkout).
- Pembayaran dengan kunci Midtrans sungguhan terpasang → jalur API harus tetap dipakai, bukan mode demo (jangan sampai mode demo menutupi konfigurasi produksi).
- Pengguna menekan tombol "Bayar" dua kali → hanya satu transaksi yang dibuat.
- Status booking sudah `completed` saat layar track dibuka → timer tidak boleh mengubah status atau melempar exception.
- Rating dikirim untuk booking yang tidak ada di `activeBookingProvider` → halaman rating harus tetap terbuka (fallback booking demo).

---

### Task 1: Booking aktif persisten & `confirmBooking()` membangun Booking

**Files:**
- Modify: `lib/domain/providers/booking_provider.dart` (`ActiveBookingNotifier` → keep-alive; `BookingFlowNotifier.confirmBooking()`; `ActiveBookingNotifier.advanceStatus()`)
- Modify (generated): `lib/domain/providers/booking_provider.g.dart` (hasil `build_runner`, jangan diedit manual)
- Test: `test/booking_flow_test.dart`

**Interfaces:**
- Consumes: `BookingFlowState` (existing), `Booking`/`BookingStatus`/`Cleaner`/`ChecklistItem` dari `lib/domain/models/booking.dart`.
- Produces:
  - `BookingFlowNotifier.confirmBooking()` → membuat `Booking` dari state alur lalu menyimpannya ke `activeBookingProvider`; idempoten (dipanggil dua kali tetap menghasilkan satu booking).
  - `Booking ActiveBookingNotifier.advanceStatus()` → `confirmed → cleanerOnWay(etaMinutes: 18) → inProgress(estimatedDuration: '2 jam') → completed`; status `completed` tidak berubah lagi.
  - `Booking? ActiveBookingNotifier.current` → booking aktif saat ini (state provider).

- [ ] **Step 1: Tulis tes failing**

Tambahkan ke `test/booking_flow_test.dart` (group baru `Booking aktif`):

```dart
Booking bookingFromFlow() => Booking(
  id: 'BR-TEST',
  serviceName: 'Deep Cleaning',
  placeType: 'Kos',
  placeSize: '1 room',
  scheduledAt: DateTime(2026, 12, 20, 9),
  totalPrice: 180000,
  status: const BookingStatus.cleanerOnWay(etaMinutes: 18),
  cleaner: const Cleaner(id: 'cleaner_1', name: 'Nadia A.', rating: 4.9, jobsCompleted: 428, avatarUrl: '', isOnline: true),
  checklist: const [ChecklistItem(id: 'c1', name: 'Bedroom', isCompleted: false)],
  addons: const [],
);
```

- Test A `confirmBooking() membuat booking dari state alur`:
  `fillStepsBeforeCheckout()` → `notifier().confirmBooking()` → expect `container.read(activeBookingProvider)` bukan null; `serviceName == kServices.first.name`; `placeType == kPlaceTypes.first.displayName`; `totalPrice == notifier().totalPrice`; `status` adalah `BookingCleanerOnWay`; `id` diawali `BR-`.
- Test B `advanceStatus() berjalan dari menuju ke selesai`:
  `confirmBooking()` → `advanceStatus()` → expect status `BookingInProgress` → `advanceStatus()` → expect `BookingCompleted` → `advanceStatus()` lagi → tetap `BookingCompleted`.
- Test C `booking aktif bertahan setelah tidak ada layar yang mendengarkannya`:
  set booking lewat `container.read(activeBookingProvider.notifier).setBooking(bookingFromFlow())`, tutup listener `container.listen(...)`, `await Future<void>.delayed(Duration.zero)`, expect `container.read(activeBookingProvider)` bukan null.

- [ ] **Step 2: Jalankan tes untuk memastikan gagal**

Run: `flutter test test/booking_flow_test.dart --plain-name "confirmBooking"`
Expected: FAIL — `confirmBooking()` masih tidak melakukan apa pun (`activeBookingProvider` null) dan `advanceStatus()` belum ada.

- [ ] **Step 3: Implementasikan**

Di `lib/domain/providers/booking_provider.dart`:
1. Ubah anotasi `ActiveBookingNotifier` menjadi `@Riverpod(keepAlive: true)` dengan komentar singkat bahwa booking aktif harus bertahan lintas navigasi (pola yang sama seperti `BookingFlowNotifier`).
2. Implementasikan `confirmBooking()` di `BookingFlowNotifier`:

```dart
void confirmBooking() {
  final service = state.selectedService;
  final placeType = state.selectedPlaceType;
  final placeSize = state.selectedPlaceSize;
  if (service == null || placeType == null || placeSize == null) return;

  final now = DateTime.now();
  final booking = Booking(
    id: 'BR-${_two(now.year % 100)}-${_two(now.month)}-${_two(now.day)}-${_two(now.hour)}${_two(now.minute)}${_two(now.second)}',
    serviceName: service.name,
    placeType: placeType.displayName,
    placeSize: placeSize,
    scheduledAt: selectedDateTime ?? now,
    totalPrice: totalPrice,
    status: const BookingStatus.cleanerOnWay(etaMinutes: 18),
    cleaner: const Cleaner(id: 'cleaner_1', name: 'Nadia A.', rating: 4.9, jobsCompleted: 428, avatarUrl: 'https://i.pravatar.cc/150?u=cleaner_1', isOnline: true),
    checklist: _checklistFor(placeSize),
    addons: state.selectedAddons,
  );
  ref.read(activeBookingProvider.notifier).setBooking(booking);
}
```

Helper privat di kelas yang sama: `String _two(int value) => value.toString().padLeft(2, '0');` dan
`List<ChecklistItem> _checklistFor(String placeSize)` → `['Living room', 'Bedroom 1', ...(jumlah kamar dari digit placeSize, default 1), 'Bathroom', 'Kitchen']` dengan `isCompleted: false`.
3. Implementasikan `advanceStatus()` di `ActiveBookingNotifier`: baca `state`, tentukan status berikutnya (`confirmed → cleanerOnWay(etaMinutes: 18) → inProgress(estimatedDuration: '2 jam') → completed`), saat masuk `inProgress` tandai checklistitem pertama sebagai selesai, saat masuk `completed` tandai **semua** item selesai, lalu `state = state!.copyWith(status: next, checklist: ...)`; bila status sudah `completed`, jangan ubah apa pun.

- [ ] **Step 4: Regenerasi kode dan jalankan tes**

Run:
```
flutter pub run build_runner build
flutter test test/booking_flow_test.dart
```
Expected: `booking_provider.g.dart` berisi `isAutoDispose: false` untuk `activeBookingProvider`; semua tes di file itu PASS.

- [ ] **Step 5: Commit**

```bash
git add lib/domain/providers/booking_provider.dart lib/domain/providers/booking_provider.g.dart test/booking_flow_test.dart
git commit -m "feat: booking aktif persisten dan confirmBooking membuat booking dari alur"
```

---

### Task 2: Mode demo pembayaran (tanpa kunci Midtrans)

**Files:**
- Modify: `lib/data/repositories/payment_repository.dart`
- Modify: `lib/core/config/midtrans_config.dart` (copy `configWarning`)
- Modify: `lib/presentation/screens/checkout/payment_screen.dart` (badge "Mode demo")
- Test: `test/payment_test.dart`

**Interfaces:**
- Consumes: `MidtransService.config` (field `config` sudah ada di `lib/data/services/midtrans_service.dart`), `PaymentResponse`, `TransactionStatusResponse`, `TransactionStatus.settlement`.
- Produces:
  - `bool PaymentRepository.isDemoMode` → true bila `config.usesPlaceholderKeys`.
  - `String PaymentRepository.newOrderId()` → di mode demo diawali `DEMO-` (mis. `DEMO-BR-261217-114500`).
  - `Future<PaymentResponse> createPayment(...)` → di mode demo mengembalikan respons lokal **tanpa** memanggil jaringan; respons tidak punya `redirectUrl`/`instructions`.
  - `Future<TransactionStatusResponse> waitForFinalStatus(...)` → di mode demo resolve `TransactionStatus.settlement` setelah jeda pendek (default 2 detik, dapat dikustomisasi lewat parameter constructor `demoDelay`).

- [ ] **Step 1: Tulis tes failing**

Tambahkan ke `test/payment_test.dart`:

- Test A `mode demo tidak memanggil jaringan dan menghasilkan orderId DEMO`:
  buat `PaymentRepository` dengan `MidtransService` sungguhan (placeholder default) → `expect(repository.isDemoMode, isTrue)`; `final orderId = repository.newOrderId(); expect(orderId, startsWith('DEMO-'));` → `final response = await repository.createPayment(orderId: orderId, amount: 150000, items: [...], channels: [PaymentChannel.gopay]);` → expect `response.orderId == orderId`, `response.redirectUrl == null`, `response.instructions` kosong; dan expect **tidak ada** exception (sebelum ini `createPayment` melempar `MidtransException` 401 dari jaringan).
- Test B `mode demo resolve status settlement setelah jeda`:
  `final repository = PaymentRepository(service: service, demoDelay: Duration(milliseconds: 10));` → create payment → `final status = await repository.waitForFinalStatus(orderId);` → expect `status.status == TransactionStatus.settlement`, `status.isSuccess` true, `status.grossAmount == 150000`.
- Test C `orderId demo menyimpan nominal transaksi` (bila Test B sudah assert `grossAmount`, gabung ke Test B).

- [ ] **Step 2: Jalankan tes untuk memastikan gagal**

Run: `flutter test test/payment_test.dart`
Expected: FAIL — `PaymentRepository` tidak punya `isDemoMode`/`demoDelay`, dan `createPayment` mencoba jaringan sehingga melempar `MidtransException`.

- [ ] **Step 3: Implementasikan**

Di `lib/data/repositories/payment_repository.dart`:
1. Constructor gaining parameter `Duration demoDelay = const Duration(seconds: 2)` → field `_demoDelay`.
2. `bool get isDemoMode => _service.config.usesPlaceholderKeys;`
3. `newOrderId()` → `isDemoMode ? 'DEMO-${_service.generateOrderId()}' : _service.generateOrderId();`
4. `createPayment(...)` → bila `isDemoMode`, simpan `amount` pada map internal `_demoAmounts[orderId] = amount` dan kembalikan `PaymentResponse(orderId: orderId, token: 'demo-token-$orderId')` **tanpa** memanggil `_service.createTransaction`.
5. `waitForFinalStatus(...)` → bila `isDemoMode`: `await Future<void>.delayed(_demoDelay);` lalu kembalikan `TransactionStatusResponse(orderId: orderId, status: TransactionStatus.settlement, grossAmount: _demoAmounts[orderId] ?? 0, statusCode: '200')` (panggil `onUpdate` sekali sebelum return).
6. Di `lib/core/config/midtrans_config.dart`, ganti copy `configWarning` menjadi: `'Mode demo: kunci Midtrans belum diisi, pembayaran disimulasikan di perangkat ini.'`
7. Di `lib/presentation/screens/checkout/payment_screen.dart`, di dalam `_buildOrderSummary`, tambahkan chip kecil berisi teks **"Mode demo"** yang hanya tampil bila `config.usesPlaceholderKeys` (gunakan `AppTheme.infoBlue` agar konsisten dengan banner sandbox).

- [ ] **Step 4: Jalankan tes**

Run: `flutter test test/payment_test.dart`
Expected: PASS semua.

- [ ] **Step 5: Commit**

```bash
git add lib/data/repositories/payment_repository.dart lib/core/config/midtrans_config.dart lib/presentation/screens/checkout/payment_screen.dart test/payment_test.dart
git commit -m "feat: mode demo pembayaran saat kunci Midtrans masih placeholder"
```

---

### Task 3: Timer status di TrackScreen

**Files:**
- Modify: `lib/presentation/screens/track/track_screen.dart`
- Test: `test/track_screen_test.dart` (baru)

**Interfaces:**
- Consumes: `activeBookingProvider` + `ActiveBookingNotifier.advanceStatus()` (Task 1).
- Produces: `TrackScreen` menjadi `ConsumerStatefulWidget`; selama layar terbuka dan status belum `completed`, status maju otomatis tiap **8 detik**; headline status mengikuti status booking.

- [ ] **Step 1: Tulis tes failing**

Buat `test/track_screen_test.dart`:

- Setup: `ProviderContainer`, `UncontrolledProviderScope`, `MaterialApp(home: TrackScreen(bookingId: 'BR-TEST'))`, viewport `Size(1600, 2400)`, DPR 1.0.
- Before: isi `activeBookingProvider` dengan booking berstatus `cleanerOnWay` (re-use helper booking minimal).
- Test A `status booking maju otomatis setelah 8 detik`:
  `await tester.pumpWidget(...)` → `await tester.pumpAndSettle()` → expect teks status 'ON THE WAY' ada → `await tester.pump(const Duration(seconds: 8))` → `await tester.pumpAndSettle()` → expect status `IN PROGRESS` tampil → `await tester.pump(const Duration(seconds: 8))` → `await tester.pumpAndSettle()` → expect `COMPLETED` tampil dan tombol 'Beri rating cleaner' ada.
- Test B `timer berhenti saat status sudah selesai`: setelah status `completed`, `await tester.pump(const Duration(seconds: 16))` → expect tidak ada exception (`tester.takeException()` null) dan status tetap `COMPLETED`.

- [ ] **Step 2: Jalankan tes untuk memastikan gagal**

Run: `flutter test test/track_screen_test.dart`
Expected: FAIL — status tidak pernah berubah otomatis.

- [ ] **Step 3: Implementasikan**

Di `lib/presentation/screens/track/track_screen.dart`:
1. Ubah `class TrackScreen extends ConsumerWidget` → `ConsumerStatefulWidget`, buat `_TrackScreenState extends ConsumerState<TrackScreen>`, pindahkan isi `build` ke `State.build` dengan `widget.bookingId` menggantikan parameter `bookingId`.
2. Tambahkan `Timer? _statusTimer;` dan di `initState` mulai `Timer.periodic(const Duration(seconds: 8), (_) { if (!mounted) return; final status = ref.read(activeBookingProvider)?.status; if (status is BookingCompleted) return; ref.read(activeBookingProvider.notifier).advanceStatus(); });` — batalkan di `dispose`.
3. Headline status (sekitar teks `'Your cleaner is coming!'`) diganti helper `String _headlineFor(BookingStatus status)` → `confirmed: 'Booking confirmed'`, `cleanerOnWay: 'Your cleaner is coming!'`, `inProgress: 'Cleaning in progress'`, `completed: 'Cleaning completed'`.
4. `bookingId` yang tampil di header memakai `widget.bookingId`; fallback booking demo memakai `widget.bookingId` juga.

- [ ] **Step 4: Jalankan tes**

Run: `flutter test test/track_screen_test.dart`
Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add lib/presentation/screens/track/track_screen.dart test/track_screen_test.dart
git commit -m "feat: status booking maju otomatis di layar track"
```

---

### Task 4: Booking selesai tampil di Riwayat tab Bookings

**Files:**
- Modify: `lib/presentation/screens/bookings/bookings_screen.dart`
- Test: `test/booking_flow_test.dart` (group `BookingsScreen`)

**Interfaces:**
- Consumes: `activeBookingProvider` (Task 1) dan status `BookingCompleted`.
- Produces: di `BookingsScreen`, booking aktif berstatus `completed` **tidak** lagi tampil di section "Berlangsung", melainkan menjadi item pertama section "Riwayat".

- [ ] **Step 1: Tulis tes failing**

Tambahkan group `BookingsScreen` di `test/booking_flow_test.dart`:
- Isi `activeBookingProvider` dengan booking berstatus `completed` → pump `BookingsScreen` (viewport lebar) → expect `find.text('Berlangsung')` findsNothing, `find.text('Riwayat')` findsOneWidget, dan `find.text('COMPLETED')` findsOneWidget.
- Booking aktif berstatus `cleanerOnWay` → expect `find.text('Berlangsung')` findsOneWidget.

- [ ] **Step 2: Jalankan tes untuk memastikan gagal**

Run: `flutter test test/booking_flow_test.dart --plain-name "BookingsScreen"`
Expected: FAIL — booking `completed` masih tampil di section "Berlangsung".

- [ ] **Step 3: Implementasikan**

Di `lib/presentation/screens/bookings/bookings_screen.dart`:
1. Hitung `final isCompleted = activeBooking?.status is BookingCompleted;`
2. Section "Berlangsung" hanya dirender bila `activeBooking != null && !isCompleted`.
3. Daftar "Riwayat" dibangun dari `final history = [...?isCompleted ? [activeBooking!] : null, ..._historyBookings];` sehingga booking yang selesai berada di posisi pertama.
4. Copy empty-state tetap konsisten: bila `activeBooking == null` → "Pesanan yang sudah selesai akan muncul di sini."; bila ada booking aktif yang belum selesai → "Selesaikan pesanan berjalanmu untuk melihat riwayat."

- [ ] **Step 4: Jalankan tes**

Run: `flutter test test/booking_flow_test.dart`
Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add lib/presentation/screens/bookings/bookings_screen.dart test/booking_flow_test.dart
git commit -m "feat: booking selesai dipindahkan ke riwayat pada tab bookings"
```

---

### Task 5: Verifikasi menyeluruh + simulasi emulator dengan screenshot

**Files:**
- Modify: `docs/superpowers/specs/2026-12-17-demo-booking-flow-design.md` (status → selesai)
- Create: `docs/superpowers/reports/2026-12-17-emulator-run.md` (catatan langkah + path screenshot)

**Interfaces:**
- Consumes: seluruh hasil Task 1–4.
- Produces: bukti alur lengkap di emulator + screenshot tiap langkah.

- [x] **Step 1: Jalankan seluruh tes**

Run: `flutter test`
Expected: semua tes PASS (termasuk 40 tes lama + tes baru).

- [x] **Step 2: Jalankan analyze**

Run: `flutter analyze`
Expected: tidak ada baris `error`/`warning` baru.

- [x] **Step 3: Build & jalankan di emulator**

Run (foreground 600 detik, lalu detach bila perlu):
```
flutter run -d emulator-5554 --debug
```
Expected: `✓ Built build\app\outputs\flutter-apk\app-debug.apk`, app terpasang & tampil di layar emulator.

- [x] **Step 4: Simulasikan alur, screenshot tiap langkah**

Urutannya (gunakan `adb shell input tap` + `adb shell screencap -p /sdcard/sN.png` + `adb pull` → `$env:TEMP\sN.png`, lalu `read` tiap file agar masuk chat):
1. Home (user mock Ilham Pratama)
2. Choose your place (pilih Kos / Room → 1 room)
3. Pilih Alamat (gunakan lokasi saat ini → "Pakai Alamat Ini")
4. Popular services (pilih Deep Cleaning)
5. Customize (ukuran tempat)
6. Add-ons
7. Schedule (tanggal + slot)
8. Checkout (pilih metode E-Wallet)
9. Pembayaran (badge "Mode demo", tekan Bayar)
10. Hasil Pembayaran (sukses)
11. Bookings — section "Berlangsung"
12. Track — status ON THE WAY
13. Track — status IN PROGRESS (tunggu 8 detik)
14. Track — status COMPLETED + CTA rating
15. Bookings — booking pindah ke "Riwayat"
16. Rate cleaner (bintang + kirim)

- [x] **Step 5: Tulis laporan singkat**

Isi `docs/superpowers/reports/2026-12-17-emulator-run.md` dengan daftar langkah, hasil yang terlihat per langkah, dan path screenshot. Update status design doc menjadi "selesai".

- [x] **Step 6: Commit**

```bash
git add docs/superpowers/reports/2026-12-17-emulator-run.md docs/superpowers/specs/2026-12-17-demo-booking-flow-design.md
git commit -m "docs: laporan simulasi alur pemesanan di emulator"
```
