# Prompt Siap Pakai — Redesign Dashboard (Home) Bersihin

> Copy-paste prompt di bawah ini ke AI coding agent / designer (Claude, Cursor, v0, dll).
> Untuk acuan token lengkap lihat `docs/DESIGN_SYSTEM.md`.

---

## PROMPT

Kamu adalah senior Flutter UI/UX designer + engineer. Redesign **HomeScreen (dashboard)** aplikasi "Bersihin" — aplikasi booking jasa bersih-bersih rumah — agar terasa **premium, modern, dan tidak sesederhana tampilan sekarang**.

### Konteks Teknis
- Flutter + Material 3, state management **Riverpod**, routing **go_router**
- File target: `lib/presentation/screens/home/home_screen.dart`
- Data yang sudah tersedia di provider/model (jangan bikin API baru):
  - `currentUserProvider` → `user.name`, `user.address`, `user.location`
  - `kPromos` (list `Promo`: `name`, `code`, `description`, `discountPercent`/`discountAmount`, `isActive`, `imageUrl`)
  - Daftar layanan (`kServices` / model `Service`)
  - `bookingFlowProvider` (state booking berjalan)
- **Jangan ubah** `lib/presentation/widgets/app_bottom_nav_bar.dart` dan `lib/core/theme/app_theme.dart` (boleh baca token warnanya, jangan modifikasi file-nya).
- Semua test yang ada (`flutter test`, 52 test) harus tetap PASS.

### Masalah Desain Sekarang
1. Dashboard terlalu datar — hanya greeting, list promo sederhana, dan grid layanan polos.
2. Tidak ada hierarki visual: hero area, promo unggulan, dan aksi cepat terlihat setara.
3. Kurang "feel" aplikasi premium: tidak ada gradient/hero card, tidak ada animasi, spacing monoton.
4. Empty state & loading state belum ada.

### Arah Desain (WAJIB)
Gaya: **clean, breathable, brand-forward** dengan *soul color* hijau `#2E7D32` (gunakan palet di `AppTheme`: `primaryGreen`, `primaryGreenLight`, `primaryGreenDark`, `accentOrange`, `accentRed`). Font **Inter**. Sudut kartu 16dp, screen padding 16dp, jarak antar section 24dp.

### Struktur Layout Baru (CustomScrollView + Slivers)

1. **SliverAppBar (pinned + floating, background transparan → solid saat scroll)**
   - Kiri: sapaan dinamis berdasarkan jam (`Selamat pagi/siang/sore/malam`) + nama user (fallback "Tamu").
   - Kanan: tombol notifikasi (ikon bell dengan badge opsional) + avatar bulat inisial nama.
   - Di bawah sapaan: **Location pill** — container rounded-full berisi ikon pin + alamat user (fallback "Alamat belum diatur") + chevron; tap → arahkan ke pemilihan alamat (`/addresses` atau route yang sesuai).

2. **Hero Promo Banner** (full-width card, radius 20, margin 16)
   - Gradient hijau `primaryGreen → primaryGreenDark`, ada pola dekoratif (circle/blob semi-transparan via `Positioned` + `Opacity`, tanpa asset gambar).
   - Label kecil "PROMO SPESIAL" (uppercase, letter-spacing), headline 2 baris, subteks singkat, tombol CTA putih rounded-full "Pesan Sekarang".
   - Tap → buka detail promo / `/promo`.

3. **Section "Promo Aktif"**
   - Header row: judul (titleLarge, bold) + teks aksi "Lihat Semua" (warna primaryGreen) → `/promo`.
   - **Horizontal carousel** (tinggi ±140–160, `ListView.separated` horizontal atau `PageView` dengan `viewportFraction: 0.88`), kartu promo dengan:
     - Badge diskon di pojok (mis. "-20%" pill accentOrange / hijau)
     - Nama promo, deskripsi 1 baris (ellipsis), kode promo dalam chip monospace-like.
     - State terpilih: border 2dp primaryGreen + scale 1.02 (AnimatedScale).
   - Bila tidak ada promo aktif → tampilkan empty state compact.

4. **Section "Layanan Populer"**
   - Header row: judul + "Semua" → `/services`.
   - **Grid 2 kolom** (`SliverGrid` / `GridView` shrinkWrap, childAspectRatio ~0.78) tiap kartu:
     - Area atas: ikon/ilustrasi layanan dalam container gradient lembut (primaryGreen 8% → 16%), radius 12.
     - Nama layanan (titleMedium w600), harga mulai (labelLarge, primaryGreen, format `formatCurrency`), meta baris rating ⭐ + estimasi durasi (bodySmall, textSecondary).
     - Tap → set layanan di `bookingFlowProvider` lalu ke `/choose-place` (atau alur existing).

5. **Section "Akses Cepat" (Quick Actions)** — 3 item horizontal (mis. "Pesan Cepat", "Pesanan Saya", "Bantuan"):
   - Container kartu rounded 16, ikon dalam lingkaran berwarna lembut (hijau/oranye/biru), label 2 baris center.
   - Tap → navigasi ke route masing-masing (`/choose-place`, `/bookings`, `/help`).

6. **Section "Pesanan Aktif" (kondisional)**
   - Hanya tampil jika ada booking berjalan.
   - Kartu status dengan accent bar kiri berwarna sesuai status, badge status (pill), judul layanan, tanggal/jam, tombol "Lacak" → `/track`.

7. **Spacing bawah ekstra** (≥96dp) agar konten terakhir tidak tertutup `AppBottomNavBar` yang sudah ada.

### Micro-interaction & Detail Visual
- Semua kartu yang bisa di-tap punya **InkWell ripple** radius sesuai + animasi tekan scale 0.98 (`AnimatedScale`, 150ms).
- Gunakan `Hero` untuk ikon/ilustrasi layanan dari grid → halaman detail layanan (tag unik per service id) jika memungkinkan tanpa merusak test.
- Section muncul dengan **fade + slide-up** halus saat pertama build (`TweenAnimationBuilder`/`AnimatedOpacity`, 250–350ms, jangan pakai package tambahan baru).
- Pastikan **tidak overflow** di layar 360dp lebar (gunakan `Expanded`, `Flexible`, `maxLines` + `TextOverflow.ellipsis`).
- Dukung mode terang; jika `AppTheme` sudah menyediakan `cardOf/backgroundOf/textSecondaryOf/dividerOf`, gunakan helper itu agar dark mode tetap aman.

### Batasan
- **Jangan** menambah dependency baru ke `pubspec.yaml`.
- **Jangan** menghapus provider/route yang sudah ada; semua navigasi pakai `context.push/go` (go_router) sesuai pola existing.
- Pertahankan komentar berbahasa Indonesia yang menjelaskan bagian non-obvious.
- Pecah widget besar menjadi komponen privat (`_HeroPromoBanner`, `_PromoCarousel`, `_ServiceGrid`, `_QuickActions`, `_ActiveBookingCard`) di file yang sama atau `home/widgets/`.

### Output yang Diharapkan
1. Kode `home_screen.dart` baru yang lengkap dan bisa langsung dikompilasi.
2. Ringkasan singkat perubahan + daftar file yang disentuh.
3. Jalankan `flutter analyze` (tanpa error/warning baru) dan `flutter test` (semua PASS), laporkan hasilnya.
