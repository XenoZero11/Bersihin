# Design: Alur Pemesanan Ends-to-End dalam Mode Demo

Tanggal: 2026-12-17
Status: selesai

## Intent

Agar seluruh alur pemesanan bisa disimulasikan penuh di emulator — dari
memilih lokasi sampai jasa selesai dan layar rating — tanpa login, tanpa
deadlock, dan tanpa kunci Midtrans sungguhan.

## Latar belakang (temuan)

1. `bookingFlowProvider` dan `activeBookingProvider` adalah provider
   `@riverpod`, yang pada riverpod_annotation 4.x **auto-dispose secara
   default**. State alur (tipe tempat, layanan, jadwal) hilang saat pindah
   layar, sehingga `/customize` menampilkan "Please select place and service
   first" padahal pengguna sudah memilih. **Sudah diperbaiki** dengan
   `@Riverpod(keepAlive: true)` + tes regresi.
2. `/checkout` tidak pernah membuat `Booking`: `confirmBooking()` hanya
   komentar. `/track` dan `/bookings` memakai data demo hard-coded.
3. Pembayaran memanggil API Midtrans nyata; dengan key placeholder
   transaksi pasti ditolak (401) → alur buntu di `/payment`, tidak pernah
   sampai ke track/rating.

## Goals

- State alur bertahan lintas layar.
- Pembayaran berhasil dalam mode demo ketika kunci Midtrans belum diisi,
  dengan penanda visual yang jelas.
- Checkout membuat `Booking` sungguhan dari state alur, tampil di tab
  Bookings (status "Berlangsung") dan di layar Track.
- Status booking Maju otomatis di Track: cleaner menuju → sedang
  membersihkan → selesai → CTA rating.
- Tidak mengubah pola `AppTheme` / `AppBottomNavBar`.

## Non-goals

- Integrasi Midtrans produksi, backend nyata, atau penugasan cleaner nyata.
- Mengubah desain visual layar yang ada.

## Approaches (dipilih)

**A. Mode demo otomatis di repository (dipilih).** Saat
`MidtransConfig` masih memakai placeholder, `PaymentRepository` membuat
transaksi lokal (`orderId` berawalan `DEMO-`) dan resolve `success` setelah
~2 detik. Kode jalur produksi (API key sungguhan) tidak tersentuh.
Alternatif yang ditolak: tombol "lewati pembayaran" (menambah UI, alur
asli tidak pernah dieksekusi) dan melompati pembayaran dari checkout
(tidak ada simulasi pembayaran sama sekali).

**B. Timer otomatis di TrackScreen (dipilih).** TrackScreen berubah dari
`ConsumerWidget` menjadi `ConsumerStatefulWidget`; selama layar terbuka,
status di mantle Maju otomatis tiap ~8 detik. Alternatif yang ditolak:
tombol demo "advance status" (menambah UI) dan injeksi state dari luar
tidak reproducible).

## Perubahan

| File | Perubahan |
|---|---|
| `lib/domain/providers/booking_provider.dart` | `activeBookingProvider` jadi keep-alive; `confirmBooking()` membangun `Booking` dari state alur dan menyimpannya ke `activeBookingProvider` (id `BR-<tanggal>-<urutan>`, cleaner mock Nadia A., checklist per jenis tempat). |
| `lib/data/repositories/payment_repository.dart` | Mode demo: `createPayment` mengembalikan respons lokal tanpa memanggil jaringan bila kunci masih placeholder; `waitForFinalStatus` resolve sukses setelah delay singkat. |
| `lib/presentation/screens/track/track_screen.dart` | Timer Maju status; checklist ditandai selesai saat status `inProgress`/`completed`; headline status mengikuti status sebenarnya. |
| `lib/presentation/screens/checkout/payment_screen.dart` | Menampilkan penanda "Mode demo" agar transaksi simulasi tidak disalahartikan sebagai pembayaran nyata. |
| `test/` | Tes: mode demo pembayaran resolve sukses, `confirmBooking()` membuat booking dari alur, progres status Maju otomatis. |

## Verifikasi

- `flutter test` (semua tes hijau, termasuk tes regresi keep-alive).
- `flutter analyze` tanpa error/warning baru.
- Simulasi manual di emulator `emulator-5554` dengan screenshot tiap langkah:
  Home → pilih tempat → alamat → layanan → kustomisasi → add-ons → jadwal →
  checkout → pembayaran (demo) → hasil → Bookings → Track (3 status) →
  rating.
