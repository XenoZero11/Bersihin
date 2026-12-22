# Roadmap & Ide Fitur — Bersihin App

> Dibuat otomatis saat user off. Status: **v1.0.0+1** (demo, 65 test pass, APK ready; paket polish 2026-12-18 selesai: Onboarding, Haptic, Pull-to-Refresh, Copywriting Audit).

---

## 🎯 Prioritas Tinggi (Core Booking)

| Fitur | Deskripsi | Kompleksitas |
|-------|-----------|-------------|
| **Real Midtrans Integration** | Ganti placeholder key → production Midtrans (Snap + Webhook) | Sedang |
| **User Auth** | Login/Register (Phone OTP, Google, Apple) + Riverpod `currentUserProvider` pakai repo sungguhan | Tinggi |
| **Push Notification** | FCM: booking konfirmasi, cleaner on way, pembayaran pending, rating reminder | Tinggi |
| **Address Book CRUD** | Tambah/edit/hapus alamat di `/addresses` (sudah ada UI, belum repo) | Sedang |
| **Cleaner Assignment Real** | Matching otomatis by lokasi/jam + status real-time (WebSocket/FCM) | Tinggi |

---

## 💳 Pembayaran & Transaksi

| Fitur | Deskripsi |
|-------|-----------|
| **Midtrans Webhook Handler** | Endpoint `/api/midtrans/webhook` → update status transaksi server-side |
| **Virtual Account Expiry** | Tampilkan countdown timer VA di PaymentResult + auto-cancel booking |
| **Refund Flow** | Tombol "Ajukan Refund" di booking gagal/batal + alur admin approve |
| **Invoice PDF** | Generate struk PDF (service detail, harga, diskon, pajak) → share/print |
| **Payment Method Tokenization** | Simpan kartu/e-wallet (Midtrans `save_card`/`one_click`) untuk repeat order |
| **Split Payment** | Bayar sebagian DP + sisanya setelah selesai (opsional) |

---

## 📅 Jadwal & Ketersediaan

| Fitur | Deskripsi |
|-------|-----------|
| **Real-time Slot Availability** | Kalender slots diambil dari API (cleaner schedule), bukan static mock |
| **Recurring Booking** | "Setiap Minggu/Jumat" → auto-create booking berulang |
| **Reschedule/Cancel** | Ubah tanggal/jam di BookingsScreen (min 2 jam sebelum, fee jika < 2 jam) |
| **Buffer Time** | Auto-tambah 30 menit antar booking cleaner (travel time) |

---

## 👥 Cleaner & Operasional

| Fitur | Deskripsi |
|-------|-----------|
| **Cleaner App (Separate)** | Aplikasi cleaner: terima job, navigasi, checklist, foto before/after, chat |
| **Admin Dashboard (Web)** | Kelola cleaner, booking, dispute, payout, promo, analytics |
| **Auto-assign Algorithm** | Score: jarak + rating + workload + specialization → assign optimal |
| **Cleaner Verification** | KYC (KTP, selfie, sertifikat), background check, rating minimum |
| **Payout System** | Weekly payout ke rekening cleaner + slip gaji detail |

---

## 🎁 Promo & Loyalty

| Fitur | Deskripsi |
|-------|-----------|
| **Promo Backend** | CRUD promo di admin (kode, tipe %/flat, min order, quota, date range, target user) |
| **Referral Program** | "Undang teman → kamu dapat 25k, teman 25k" (tracking link unik) |
| **Loyalty Points** | Poin per transaksi → redeem voucher/merch |
| **Birthday Promo** | Otomatis kirim kode ulang tahun ke user |
| **Flash Sale Banner** | Countdown timer di Home untuk promo terbatas |

---

## 💬 Komunikasi

| Fitur | Deskripsi |
|-------|-----------|
| **In-app Chat** | User ↔ Cleaner (text, foto, voice, lokasi) via Firebase/Stream |
| **Call Masking** | Nomor virtual (Twilio/Vonage) → privasi nomor HP |
| **Chatbot FAQ** | AI bot jawab pertanyaan umum (Dialogflow/Gemini) sebelum ke CS |
| **Broadcast Notification** | Admin kirim notif massal (promo, maintenance, update) |

---

## ⭐ Rating & Review

| Fitur | Deskripsi |
|-------|-----------|
| **Photo Review** | User upload foto hasil bersih + rating |
| **Cleaner Response** | Cleaner bisa balas review (public) |
| **Review Filter** | Filter by bintang, tanggal, layanan, foto |
| **NPS Survey** | Pop-up semesteran: "Seberapa merekomendasikan?" |

---

## 🏠 Layanan & Customisasi

| Fitur | Deskripsi |
|-------|-----------|
| **Custom Package Builder** | User pilih ruang + frekuensi → harga dinamis |
| **Add-on Marketplace** | Tambahan: cuci sofa, poles lantai, cuci karpet, dll (dengan cleaner terpisah) |
| **Deep Clean vs Regular** | Toggle per ruang (mis. kamar mandi deep clean, lainnya regular) |
| **Eco-friendly Option** | Pilih bahan ramah lingkungan (premium price) |
| **Pet-friendly Flag** | Tag booking "ada hewan peliharaan" → cleaner siap alat khusus |

---

## 📍 Lokasi & Logistik

| Fitur | Deskripsi |
|-------|-----------|
| **Google Places Autocomplete** | Sudah ada dependensi `geocoding`, tinggal wiring ke AddressPicker |
| **Service Area Map** | Tampilkan coverage area di Home (polygon) + cek kode pos |
| **Multi-address** | Simpan rumah, kantor, rumah orang tua → pilih saat booking |
| **Cleaner Tracking Real-time** | Map live location cleaner (seperti Gojek/Grab) di TrackScreen |

---

## 🛡️ Keamanan & Trust

| Fitur | Deskripsi |
|-------|-----------|
| **Insurance/Garansi** | Asuransi kerusakan/kehilangan hingga 5jt (partner Asuransi) |
| **Cleaner Background Check** | Badge "Verified" + cek catatan polisi (SKCK) |
| **SOS Button** | Emergency call ke 110/mitra security dari app cleaner/user |
| **Two-factor Auth** | OTP/Email untuk aksi sensitif (ganti password, hapus akun, payout) |

---

## 📊 Analytics & Growth

| Fitur | Deskripsi |
|-------|-----------|
| **Event Tracking** | Mixpanel/Amplitude: funnel booking, drop-off, LTV, retention |
| **A/B Test Framework** | Remote config (Firebase) untuk test harga, copy, flow |
| **Cohort Analysis** | Retention by channel akuisisi, promo, lokasi |
| **Revenue Dashboard** | GMV, take rate, ARPU, churn — real-time di admin |

---

## 🌐 Teknis & Infra

| Fitur | Deskripsi |
|-------|-----------|
| **CI/CD Pipeline** | GitHub Actions: test → analyze → build APK/AAB → deploy ke Play Console (internal) |
| **Feature Flags** | `package:remote_config` → toggle fitur baru tanpa deploy |
| **Error Monitoring** | Sentry/Flutter Crashlytics + custom error boundary |
| **Offline-first Sync** | Isar + background sync saat online (sudah pakai Isar Community) |
| **App Bundle (AAB)** | Build `.aab` untuk Play Store (dynamic delivery, smaller download) |
| **iOS Build** | Setup Xcode, signing, TestFlight → release iOS |
| **Localization (i18n)** | `intl` + `arb` files → English, Bahasa Indonesia (sudah ada `id_ID`) |

---

## 🎨 UI/UX Polish

| Fitur | Deskripsi |
|-------|-----------|
| **Dark Mode** | Sudah ada `AppTheme.darkTheme`, tinggal toggle di Settings (belum wiring) |
| **Animation & Micro-interaction** | Hero animation, shimmer loading, staggered list, page transition |
| **Accessibility (a11y)** | Semantic labels, contrast, font scaling, TalkBack/VoiceOver test |
| **Onboarding Flow** ✅ | 3-4 screen carousel first launch → "Mulai Pesan" (selesai 2026-12-18) |
| **Empty States Illustrate** | Custom illustration untuk: no booking, no promo, no address, error state |
| **Haptic Feedback** ✅ | `HapticFeedback.light/medium/heavy` di tombol aksi utama (selesai 2026-12-18) |

---

## 🧪 Testing & Quality

| Fitur | Deskripsi |
|-------|-----------|
| **Integration Test (Driver)** | `integration_test/`: flow booking end-to-end di device/emulator |
| **Golden Tests** | `golden_toolkit`: screenshot test UI konsisten across version |
| **Contract Test** | Pact/Schemathesis: API contract between app ↔ backend |
| **Load Test** | k6/Locust: simulasi 1000 user booking serentak |
| **Accessibility Audit** | `flutter_test` + `semantics_debugger` + manual test |

---

## 📋 Quick Wins (1–2 hari)

| Fitur | Estimasi |
|-------|----------|
| Wiring Dark Mode toggle di Settings → `ThemeProvider` | 2 jam |
| Address CRUD di `/addresses` (pakai Isar lokal dulu) | 4 jam |
| Invoice PDF generate di `PaymentResultScreen` | 3 jam |
| Empty state illustration untuk Bookings/Promo/Address | 2 jam |
| Haptic feedback di tombol utama (Checkout, Payment, Confirm) ✅ | 1 jam |
| Onboarding screen (shared_preferences flag `has_seen_onboarding`) ✅ | 3 jam |
| Copywriting audit: Bahasa Indonesia natural, konsisten ✅ | 2 jam |
| Pull-to-refresh di Home, Bookings, Promo ✅ | 1 jam |

---

## 🗂️ Struktur Branch Saran

```
main
├── feat/midtrans-production
├── feat/user-auth
├── feat/push-notifications
├── feat/address-crud
├── feat/recurring-booking
├── feat/cleaner-app
├── feat/admin-dashboard
├── feat/referral-program
├── feat/in-app-chat
├── feat/insurance-garansi
├── feat/ci-cd-pipeline
├── feat/dark-mode
├── feat/ios-build
└── chore/tech-debt (upgrade deps, null-safety, lint rules)
```

---

## 📌 Catatan Khusus

1. **Demo Mode Saat Ini**: Semua pembayaran pakai `DEMO-*` order ID, resolve 2 detik, tanpa Midtrans sungguhan. Siap diganti begitu key production tersedia.
2. **Riverpod keepAlive**: `BookingFlowProvider` & `ActiveBookingProvider` sudah `@Riverpod(keepAlive: true)` — state bertahan lintas navigasi.
3. **Test Coverage**: 65 unit/widget test pass. Target: >80% coverage + integration test.
4. **Assets**: Logo, font Inter, placeholder images sudah di `assets/`. ilustrasi empty state belum ada.

---

> **Next Step Saat Balik**: Pilih 1–2 fitur dari **Quick Wins** atau **Prioritas Tinggi** → buat branch → implement → test → PR.