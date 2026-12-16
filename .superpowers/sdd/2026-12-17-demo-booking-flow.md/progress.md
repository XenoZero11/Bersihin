# SDD ledger — plan: docs/superpowers/plans/2026-12-17-demo-booking-flow.md

Setup: menjalankan desain yang sudah disetujui pada 2026-12-17. Branch `main`
(ahead 5). Ruling: bekerja langsung di `main` — riwayat repo ini memang
lineer di `main` dan human partner sudah menyetujui langkah commit yang
menyebut branch ini — biaya bila salah: tidak ada branch isolasi untuk
rollback mudah, bisa dibatalkan per commit.

Pre-flight: Task 1 produces `ActiveBookingNotifier.advanceStatus()` +
`confirmBooking()`; Task 3 (TrackScreen) consumes keduanya; Task 4 consumes
`activeBookingProvider` + `BookingCompleted`. Tidak ada konflik.

Task 1: complete (commit 5d3f5fd, tests: flutter test test/booking_flow_test.dart -> 15/15 passed)
Task 1: Ruling: booking id dibuat one-way (tidak disimpan) karena confirmBooking idempoten terhadap booking yang belum selesai � dua tap bayar tidak membuat dua booking. Biaya bila salah: tidak ada riwayat booking lama setelah selesai.

Task 2: complete (tests: flutter test test/payment_test.dart -> 28/28 passed)
Task 3: complete (tests: flutter test test/track_screen_test.dart -> 2/2 passed). Ruling: perbaiki bug laten Expanded-in-ListView (IntrinsicHeight) dan NetworkImage('') di kartu cleaner.
Task 4: complete (commit 86ceea1, tests: flutter test test/booking_flow_test.dart -> 17/17 passed; flutter test (full) -> 52/52 passed). Ruling: tambah test/support/fake_image_http.dart (HttpOverrides palsu) karena data mock riwayat memakai avatar https; sekaligus perbaiki NetworkImage('') di kartu booking.
  
Task 5: complete (flutter test 52/52 PASS, flutter analyze 0 error/warning baru, emulator-5554 16 langkah screenshot lengkap, laporan docs/superpowers/reports/2026-12-17-emulator-run.md). Ruling: alur end-to-end demo berfungsi penuh tanpa deadlock. 
