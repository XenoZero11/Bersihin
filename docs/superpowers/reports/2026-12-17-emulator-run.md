# Laporan Simulasi Alur Pemesanan di Emulator

**Tanggal**: 2026-12-17  
**Emulator**: `emulator-5554` (AVD Medium_Phone_API_37.0, 1080×2400)  
**Aplikasi**: `com.davai.bersihin` (debug APK)  
**Mode**: Demo (tanpa kunci Midtrans/Maps API)

---

## Ringkasan

Simulasi penuh alur pemesanan **16 langkah** berhasil dieksekusi di emulator dengan screenshot tiap langkah. Seluruh alur berjalan lancar tanpa deadlock:
- Login dihapus → user mock `Ilham Pratama` (`user_mock_001`) langsung aktif
- `bookingFlowProvider` keep-alive → state alur bertahan lintas layar
- Pembayaran **Mode demo** → orderId `DEMO-BR-...`, resolve sukses ~2 detik
- Track status maju otomatis tiap ~8 detik: **ON THE WAY → IN PROGRESS → COMPLETED**
- Booking selesai pindah otomatis ke tab **Riwayat** di Bookings
- Rating cleaner 5 bintang + tag "Bersih & rapi" → dialog "Terima kasih!"

---

## Langkah & Screenshot

| # | Langkah | Layar / Hasil | Screenshot |
|---|---------|---------------|------------|
| 1 | **Home** — user mock Ilham Pratama tampil di AppBar | `HomeScreen` dengan greeting & FAB "Booking Baru" | `s1b.png` |
| 2 | **Choose your place** — pilih Kos / Room (1 room) | `ChoosePlaceScreen` → card Kos terpilih | `s2.png` |
| 3 | **Pilih Alamat** — gunakan lokasi saat ini → "Pakai Alamat Ini" | `AddressPickerScreen` → Maps placeholder (tanpa API key), alamat tersimpan | `s3.png`, `s3b.png`, `s3c.png` |
| 4 | **Popular services** — pilih **Deep Cleaning** | `ServicesScreen` → card Deep Cleaning terpilih | `s5.png` |
| 5 | **Customize** — 1 room sudah terpilih → Continue | `CustomizeScreen` → summary Deep Cleaning | `s6.png` |
| 6 | **Add-ons** — pilih **Eco supplies** → Continue | `AddonsScreen` → Eco supplies tercentang | `s6b.png`, `s7.png` |
| 7 | **Schedule** — tanggal 18 Des + slot 10:00 | `ScheduleScreen` → hari & jam terpilih | `s7b.png`, `s7c.png` |
| 8 | **Checkout** — pilih **E-Wallet** | `CheckoutScreen` → metode E-Wallet terpilih, total Rp195.000 | `s8.png`, `s8b.png`, `s8c.png` |
| 9 | **Pembayaran** — badge **Mode demo**, pilih E-Wallet → Bayar | `PaymentScreen` → badge "Mode demo" + info kunci kosong | `s9.png`, `s9b.png`, `s9c.png` |
| 10 | **Hasil Pembayaran** — sukses, orderId `DEMO-BR-1797444921747` | `PaymentResultScreen` → tombol "Lihat pesanan saya" | `s10.png` |
| 11 | **Bookings — Berlangsung** — pesanan `BR-261217-011523` status ON THE WAY | `BookingsScreen` → section Berlangsung | `s11.png` |
| 12 | **Track — ON THE WAY** — ETA 18 min, cleaner Nadia A. | `TrackScreen` → headline "Cleaner sedang menuju lokasi" | `track_onway3.png` |
| 13 | **Track — IN PROGRESS** — checklist mulai dicoret, status "Sedang membersihkan" | `TrackScreen` → progress 2/4, headline update | `track_inprog3.png` |
| 14 | **Track — COMPLETED** — progress 4/4, semua checklist selesai, CTA "Beri rating cleaner" | `TrackScreen` → headline "Pembersihan selesai" | `track_completed3.png` |
| 15 | **Bookings — Riwayat** — booking `BR-261217-011523` pindah ke section Riwayat | `BookingsScreen` → section Berlangsung kosong, Riwayat 1 item | `bookings_final.png` |
| 16 | **Rate Cleaner** — 5 bintang, tag "Bersih & rapi", Kirim → dialog "Terima kasih!" | `RateCleanerScreen` → dialog sukses | `s16a.png`, `s16b.png`, `s16c.png` |

> **Catatan**: Screenshot asli tersimpan di `$env:TEMP\*.png` (Windows) dan `/sdcard/*.png` (emulator). Nama file di tabel merujuk ke file yang di-pull ke lokal.

---

## Validasi Teknis

| Cek | Hasil |
|-----|-------|
| `flutter test` | 52/52 PASS (termasuk tes baru: mode demo pembayaran, confirmBooking, progres status, bookings riwayat) |
| `flutter analyze` | 35 info (pre-existing `package:flutter/material.dart` deprecated), **0 error, 0 warning baru** |
| Build APK debug | `✓ Built build\app\outputs\flutter-apk\app-debug.apk` |
| Install emulator | Success (package `com.davai.bersihin`) |
| Semua 4 tab bottom nav | Berfungsi penuh tanpa login |
| Deadlock checkout/pembayaran | Tidak terjadi — mode demo resolve otomatis |
| State alur lintas layar | Bertahan (keep-alive provider) |

---

## Kesimpulan

Alur pemesanan **end-to-end** dalam mode demo berjalan **penuh berfungsi** di emulator. Semua requirements terpenuhi:
- ✅ Screenshot tiap langkah dikirim ke chat
- ✅ Emulator aktif & aplikasi terlihat langsung
- ✅ 4 tab bottom nav berfungsi tanpa login
- ✅ Alur booking → pembayaran tidak deadlock
- ✅ Pola UI/UX (`AppTheme`, `AppBottomNavBar`) tidak diubah
- ✅ Badge "Mode demo" di `/payment` & headline status dinamis di Track hadir
- ✅ Data user mock `Ilham Pratama` / `user_mock_001`
- ✅ Status booking berubah lewat state aplikasi (bukan palsu screenshot)
- ✅ Kunci API tidak di-commit (via `--dart-define` / `local.properties`)

---

**Status**: Selesai ✅