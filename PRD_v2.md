# PRD v2.0 — Bersihin: On-Demand Cleaning Service Platform

> **Tujuan:** Menjadikan Bersihin aplikasi #1 layanan kebersihan on-demand di Indonesia dengan pengalaman pengguna mulus, keandalan teknis, dan skalabilitas bisnis.

---

## 1. Ringkasan Eksekutif

Bersihin v1 sudah memiliki fondasi solid: arsitektur clean (core/data/domain/presentation), Riverpod state management, GoRouter navigation, Isar offline-first, Midtrans payment, Firebase push notification foundation, dan theme system (light/dark/system).

PRD v2 fokus pada **3 pilar**:
1. **Pengalaman Booking End-to-End** — mengurangi gesekan dari buka app hingga booking selesai
2. **Kepercayaan & Transparansi** — real-time tracking, chat, rating, jaminan kualitas
3. **Skalabilitas & Monetisasi** — multi-provider, subscription, corporate, marketplace add-on

---

## 2. User Persona & Jobs-to-be-Done

| Persona | Kebutuhan Utama | Pain Points v1 |
|---------|----------------|----------------|
| **Ibu Rumah Tangga (25-45)** | Booking cepat, harga transparan, cleaner terpercaya | Alur 6 langkah terasa lama, tidak ada ETA real-time |
| **Profesional Sibuk (25-40)** | Booking malam/weekend, auto-recurring, invoice rapi | Tidak ada subscription, manual booking tiap minggu |
| **Manajer Kantor/Co-working** | Bulk booking, tagihan bulanan, PIC dedicated | Belum ada fitur corporate/team |
| **Cleaner Partner** | Penghasilan stabil, jadwal fleksibel, rating adil | Belum ada app cleaner terpisah, dispatch manual |

---

## 3. Fitur Prioritas Tinggi (MVP v2.0 — 8 minggu)

### 3.1 Smart Booking Flow (Minggu 1-2)
**Masalah:** 6 langkah (choose-place → services → customize → addons → schedule → checkout) terlalu panjang, drop-off tinggi di customize/addons.

**Solusi:**
- **One-page booking** untuk layanan standar (General/Deep Cleaning): pilih layanan → pilih jam → konfirmasi (3 langkah)
- **Smart defaults**: otomatis isi alamat terakhir, durasi estimasi dari m², add-on rekomendasi berbasis riwayat
- **Quick rebook**: "Pesan lagi" dari riwayat booking dengan 1 tap
- **Draft otomatis**: simpan progress ke Isar, resume nanti tanpa mulai dari awal

**KPI:** Booking completion rate > 65% (vs ~40% estimated v1), time-to-book < 90 detik untuk repeat user.

### 3.2 Real-Time Tracking & Communication (Minggu 3-4)
**Masalah:** User tidak tahu cleaner kapan sampai, tidak bisa chat, tidak ada ETA.

**Solusi:**
- **Live map tracking** (Google Maps SDK) — cleaner share location saat "On the way" & "Arrived"
- **In-app chat** (Firebase Firestore + FCM) — text, foto, voice note, preset quick-reply ("Sudah di depan", "Butuh kunci")
- **Push notification timeline**: Confirmed → Assigned → On the way → Arrived → Started → Completed → Review
- **ETA berbasis traffic** (Google Maps Directions API) — update real-time di track screen

**KPI:** < 5% user hubungi CS untuk "cleaner mana?", chat response time < 2 menit.

### 3.3 Quality Assurance & Trust (Minggu 4-5)
**Masalah:** Tidak ada jaminan kualitas, rating cleaner tidak transparan, tidak ada "re-do" policy.

**Solusi:**
- **Cleaner profile publik**: foto, bio, rating, jumlah job, spesialisasi, bahasa, verifikasi KTP/background check badge
- **Rating 2 arah**: user rate cleaner (1-5 + tag: "Rapi", "Tepat waktu", "Ramah"), cleaner rate user (kebersihan awal, komunikasi)
- **Photo proof**: cleaner wajib upload foto before/after (min 3 foto) sebelum mark "Completed"
- **Re-do guarantee**: jika rating ≤ 2, user klaim re-do gratis 48 jam (system-generated voucher)
- **Insurance badge**: partner terverifikasi mendapat badge "Bersihin Guaranteed" + asuransi kerusakan hingga 5jt

**KPI:** Average cleaner rating ≥ 4.7, re-do rate < 3%, 90% job punya photo proof.

### 3.4 Subscription & Recurring Booking (Minggu 5-6)
**Masalah:** User booking mingguan manual, tidak ada diskon loyalitas.

**Solusi:**
- **Plan bulanan**: 4x/bulan (mingguan), 8x/bulan (2x/minggu), 12x/bulan (3x/minggu) — diskon 10/15/20%
- **Auto-schedule**: pilih hari/jam tetap, system auto-create booking + reminder H-1
- **Pause/skip**: user bisa skip 1 minggu tanpa kehilangan quota (max 2x/bulan)
- **Invoice bulanan**: PDF otomatis untuk pajak/reimbursement kantor
- **Payment method default**: e-wallet/VA tersimpan, auto-charge saat booking dibuat

**KPI:** 30% active user berlangganan dalam 3 bulan, churn < 5%/bulan.

### 3.5 Corporate/Team Dashboard (Minggu 6-7)
**Masalah:** Belum bisa kelola kebersihan kantor/co-working.

**Solusi:**
- **Team workspace**: admin invite member, set budget bulanan, approval workflow (member request → admin approve → booking)
- **Multi-location**: kantor pusat + cabang, PIC berbeda per lokasi
- **Reporting**: PDF/Excel bulanan (total booking, jam, biaya per lokasi, rating cleaner)
- **Dedicated cleaner pool**: request cleaner yang sama untuk konsistensi
- **Billing**: tagihan konsolidasi 1 invoice/bulan, pembayaran transfer/VA corporate

**KPI:** 10 corporate accounts dalam 6 bulan, ARPU corporate 5x retail.

### 3.6 Marketplace Add-on & Upsell (Minggu 7-8)
**Masalah:** Add-on statis, tidak personal, upsell lemah.

**Solusi:**
- **Dynamic add-on pricing**: harga berdasarkan m², kondisi (kotor/normal), frekuensi
- **Smart upsell**: "Karena kamar mandi Anda 2, tambah Deep Bathroom Cleaning hanya +Rp 75rb" (rule-based)
- **Seasonal packages**: "Lebaran Deep Clean", "Year-End Office Reset" — bundling layanan + diskon
- **Add-on subscription**: "AC cleaning bulanan" terpisah dari general cleaning
- **Partner cross-sell**: laundry, disinfection, pest control (revenue share 15%)

**KPI:** Add-on attach rate > 40%, AOV naik 25%.

---

## 4. Fitur Prioritas Menengah (v2.1 — 6 minggu)

| Fitur | Deskripsi | Estimasi |
|-------|-----------|----------|
| **Cleaner App (terpisah)** | App dedicated untuk cleaner: jadwal, navigasi, chat, earnings, verifikasi dokumen | 3 minggu |
| **Loyalty Program** | Poin per booking, redeem voucher, tier (Silver/Gold/Platinum) prioritas cleaner & support | 2 minggu |
| **Referral System** | Share link → teman booking → keduanya dapat Rp 50k, tracking viral coefficient | 1 minggu |
| **Advanced Scheduling** | Recurring custom (setiap 2 minggu, hari ke-15, dll), blackout dates, buffer time antar job | 2 minggu |
| **Analytics Dashboard (Admin)** | Real-time: booking volume, revenue, cleaner utilization, CSAT, cohort retention | 2 minggu |

---

## 5. Fitur Jangka Panjang (v3.0+)

- **AI/ML**: Dynamic pricing (demand-based), cleaner-user matching (preferensi, lokasi, rating), churn prediction
- **IoT Integration**: Smart lock (digital key untuk cleaner), air quality sensor (upsell disinfection)
- **B2B Marketplace**: Office management platform (vendor management, SLA, tender cleaning contract)
- **Franchise/White-label**: Jual solusi Bersihin ke laundry/local cleaning brand lain
- **Expansion**: City-by-city rollout dengan hyperlocal supply acquisition

---

## 6. Teknis: Arsitektur & Infra Target v2

### 6.1 Backend Migration (Firebase → Custom + Supabase/PostgreSQL)
| Komponen | v1 (Sekarang) | v2 Target | Alasan |
|----------|---------------|-----------|--------|
| Auth | Firebase Auth (belum konfigurasi) | Supabase Auth (email/phone/Google/Apple) | Self-hosted, biaya terduga, RLS |
| Database | Isar (local) + dummy API | Supabase (PostgreSQL) + Isar sync | Real-time, relational, row-level security |
| Realtime | — | Supabase Realtime (chat, tracking, booking status) | WebSocket native, scale otomatis |
| Storage | — | Supabase Storage (foto before/after, avatar, invoice) | CDN, signed URL, transformation |
| Push | Firebase Messaging (foundation) | FCM via Supabase Edge Functions | Satu pipeline, template notif |
| Payments | Midtrans (client-side) | Midtrans + Supabase webhook (server-verified) | Keamanan, idempotency, refund API |
| Search | — | PostgreSQL full-text + PostGIS (cleaner near me) | Geo-query, ranking |

### 6.2 Mobile Architecture Enhancements
- **Offline-first tetap**: Isar sebagai cache + optimistic UI, sync ke Supabase saat online
- **Background sync**: WorkManager (Android) / BGTaskScheduler (iOS) untuk sync booking, chat, location
- **Modular features**: Setiap fitur besar (booking, chat, tracking) jadi feature module dengan `pubspec.yaml` sendiri, load dinamik (deferred components)
- **Telemetry**: Sentry (crash), PostHog (analytics), custom events untuk funnel booking

### 6.3 CI/CD & Quality
- **Pipeline**: GitHub Actions → build → test → analyze → deploy staging (Firebase App Distribution) → promote production (Play Console internal → production)
- **Automated testing**: Unit (Riverpod providers, mappers), Widget (golden tests), Integration (patrol/integration_test untuk flow booking)
- **Performance budgets**: App size < 80MB, cold start < 2.5s, 60fps scroll, memory < 150MB
- **Feature flags**: Remote config (Supabase) untuk rollout bertahap (dark launch)

---

## 7. Data Model Updates (Supabase Schema)

```sql
-- Core tables (ringkas)
profiles (id, role: user/cleaner/admin, full_name, phone, avatar_url, verified_at, created_at)
cleaners (profile_id, bio, skills[], rating_avg, jobs_completed, is_active, bank_account, kyc_status, kyc_docs[])
bookings (id, user_id, cleaner_id, status, service_type, address_id, scheduled_at, started_at, completed_at, total_price, discount, notes, recurrence_rule)
booking_addons (booking_id, addon_id, qty, price)
addresses (id, user_id, label, full_address, lat, lng, place_id, is_default)
messages (id, booking_id, sender_id, type: text/image/voice/system, content, read_at)
tracking_events (id, booking_id, cleaner_id, lat, lng, event_type: assigned/enroute/arrived/started/completed, timestamp)
reviews (id, booking_id, from_user_id, to_user_id, rating, tags[], comment, photos[], created_at)
subscriptions (id, user_id, plan_id, status, current_period_start, current_period_end, paused_until, auto_renew)
invoices (id, user_id, booking_id?, subscription_id?, amount, status, pdf_url, issued_at, paid_at)
addons (id, name, description, base_price, pricing_rules_json, is_active, category)
```

---

## 8. UI/UX Design System Update

### 8.1 Color & Brand
- **Primary**: `#2E7D32` (hijau Bersihin) — tetap
- **Secondary**: `#1565C0` (biru) — untuk corporate/trust
- **Accent**: `#FF9800` (oranye) — untuk urgency/promo
- **Semantic**: Success `#2E7D32`, Warning `#F57F17`, Error `#C62828`, Info `#1565C0`

### 8.2 Typography
- **Display**: Inter Variable (sudah ada) — heading
- **Body**: Inter Variable — body
- **Mono**: JetBrains Mono — kode/invoice/nomor booking

### 8.3 Component Library (Storybook/Widgetbook)
Atomic components: Button, Card, Input, Avatar, Badge, Chip, Sheet, Dialog, Snackbar, Loading, EmptyState, ErrorState
Molecular: ServiceCard, BookingStepper, CleanerCard, AddressPicker, PriceBreakdown, RatingStars, ChatBubble, TrackingMap
Organism: BookingFlow, HomeDashboard, ProfileSettings, CorporateDashboard

### 8.4 Motion & Micro-interactions
- Page transition: `FadeThrough` (Material 3)
- List reorder: `AnimatedList` + `ReorderableListView`
- Feedback: `HapticFeedback.lightImpact` pada aksi penting (booking, pay, rate)
- Skeleton loading untuk semua list/grid

---

## 9. Rencana Rilis & Milestone

| Minggu | Sprint | Deliverable | Definition of Done |
|--------|--------|-------------|-------------------|
| 1-2 | Smart Booking Flow | One-page booking, quick rebook, draft autosave | Beta tester 20 orang complete booking < 90s |
| 3-4 | Real-time Tracking & Chat | Live map, in-app chat, push timeline | < 5% "cleaner mana" CS ticket, chat < 2 min |
| 4-5 | Quality Assurance | Cleaner profile, 2-way rating, photo proof, re-do | Rating ≥ 4.7, re-do < 3%, 90% photo proof |
| 5-6 | Subscription | Plans, auto-schedule, invoice, auto-charge | 10% user subscribe trial, churn < 5% |
| 6-7 | Corporate Dashboard | Team workspace, multi-loc, reporting, billing | 3 pilot corporate onboarded |
| 7-8 | Marketplace Add-on | Dynamic pricing, smart upsell, seasonal packs | Attach rate > 40%, AOV +25% |
| 9 | **Hardening** | Bug bash, performance, a11y, iOS build, Play Console | Crash-free > 99.5%, cold start < 2.5s |
| 10 | **Launch v2.0** | Staged rollout 10% → 50% → 100% | Metrics stable 7 hari |

---

## 10. Metrik Sukses (North Star & Guardrails)

| Kategori | Metrik | Target v2 (6 bln) |
|----------|--------|-------------------|
| **North Star** | Weekly Active Bookers | 5.000 |
| **Akuisisi** | CAC (blended) | < Rp 150.000 |
| **Aktivasi** | Booking completion rate | > 65% |
| **Retensi** | D30 retention (booker) | > 40% |
| **Revenue** | GMV bulanan | Rp 2 M |
| **Revenue** | Take rate | 20% |
| **Kualitas** | Cleaner rating avg | ≥ 4.7 |
| **Kualitas** | Re-do rate | < 3% |
| **Operasional** | Avg response time (chat) | < 2 menit |
| **Teknis** | Crash-free sessions | > 99.5% |
| **Teknis** | App size (release) | < 80 MB |

---

## 11. Risiko & Mitigasi

| Risiko | Probabilitas | Dampak | Mitigasi |
|--------|-------------|--------|----------|
| Cleaner supply tidak cukup untuk real-time tracking | Tinggi | Tinggi | Recruitment program paralel, incentive onboarding, part-time pool |
| Midtrans webhook gagal → booking status desync | Sedang | Tinggi | Idempotency key, polling fallback, reconciliation job harian |
| Firebase FCM quota habis / biaya naik | Sedang | Sedang | Migrasi ke Supabase Edge Functions + FCM, batch notifikasi |
| Isar ↔ Supabase sync conflict (offline edit) | Rendah | Tinggi | Last-write-wins + user conflict resolution UI, server-authoritative untuk booking |
| App size melebihi 100MB (maps, chat, tracking) | Sedang | Sedang | Deferred components, dynamic feature modules, tree-shake icons |
| Regulasi Pajak/PPKM mengubah operasional | Rendah | Tinggi | Legal review kuartalan, arsitektur konfigurabel (tax rate, fee) |

---

## 12. Kebutuhan Tim (Estimasi)

| Peran | Kuantitas | Fokus v2 |
|-------|-----------|----------|
| Flutter Engineer (Senior) | 2 | Core booking, tracking, chat, offline sync |
| Flutter Engineer (Mid) | 2 | UI/UX, settings, subscription, corporate |
| Backend Engineer (Supabase/PostgreSQL) | 1 | Schema, RLS, Edge Functions, realtime, webhook |
| QA Engineer | 1 | Test plan, automation, device lab, beta management |
| Product Designer | 1 | Design system, prototyping, usability testing |
| Product Manager | 1 | Prioritasi, stakeholder, metrics, launch coordination |
| Cleaner Operations Lead | 1 | Supply acquisition, onboarding, SLA, quality control |
| Customer Support | 2 | Chat support, escalation, re-do handling |

---

## 13. Budget Kasar (6 bulan)

| Kategori | Estimasi (IDR) | Catatan |
|----------|----------------|---------|
| Tim (gaji + benefit) | ~Rp 1.8 M | 10 orang × 6 bln |
| Infra (Supabase Pro, Maps API, FCM, Sentry, PostHog) | ~Rp 150 jt | Pay-as-you-grow |
| Cleaner acquisition (onboarding bonus, training, kit) | ~Rp 500 jt | 200 cleaner × Rp 2.5jt |
| Marketing (digital ads, referral, content) | ~Rp 800 jt | CAC target Rp 150k × 5k user |
| Legal, accounting, compliance | ~Rp 100 jt | PKP, kontrak, kebijakan privasi |
| Buffer (15%) | ~Rp 500 jt | Kontinjensi |
| **Total** | **~Rp 3.85 M** | |

---

## 14. Definition of Ready (untuk setiap Sprint)

- [ ] User story jelas, acceptance criteria tertulis (Gherkin format)
- [ ] Desain Figma approved (desktop + mobile, light/dark)
- [ ] API contract (Supabase types) generated & reviewed
- [ ] Dependencies (package, infra) tersedia & versi dikunci
- [ ] Test case tertulis (unit + widget + integration)
- [ ] Feature flag direncanakan (remote config key)

---

## 15. Definition of Done (per fitur)

- [ ] Semua AC pass (manual + otomatis)
- [ ] Unit test coverage ≥ 80% pada logic baru
- [ ] Widget test untuk happy path + error state
- [ ] Integration test untuk flow kritis (booking, payment, chat)
- [ ] Golden test untuk UI baru (light/dark, RTL-ready)
- [ ] Performance: tidak regress cold start, memory, frame time
- [ ] Accessibility: semantic label, contrast, font scaling, talkback/VoiceOver tested
- [ ] Documentation: README fitur, API changelog, migration guide (jika ada)
- [ ] Code review approved (min 1 senior)
- [ ] Deployed ke staging, smoke test pass
- [ ] Feature flag OFF di production (dark launch)

---

## 16. Lampiran: Referensi Kompetitor & Inspirasi

| App | Fitur Ruju | Catatan |
|-----|------------|---------|
| **Homepay / SweepSouth** (Africa) | Cleaner profile, rating, photo proof, subscription | Model pasar mirip emerging market |
| **Urban Company** (India) | Pro verification, service guarantee, re-do, corporate | Skala besar, SLA ketat |
| **Handy / TaskRabbit** (US) | Real-time tracking, in-app chat, instant booking | UX polish, trust signals |
| **Gojek/Grab Home Services** (SEA) | Super-app integration, points, promo engine | Ecosystem lock-in |
| **Qloo / TIDY** (US) | AI matching, dynamic pricing, recurring | Tech-forward |

---

## 17. Catatan Implementasi Khusus (Flutter)

### 17.1 Package Baru yang Direkomendasikan
```yaml
dependencies:
  # Backend & Realtime
  supabase_flutter: ^2.5.0
  postgrest: ^4.0.0  # untuk query kompleks
  
  # Maps & Location
  google_maps_flutter: ^2.9.0  # sudah ada
  geolocator: ^13.0.1  # sudah ada
  flutter_polyline_points: ^2.0.0  # rute tracking
  
  # Chat & Media
  image_picker: ^1.1.2
  voice_message_package: ^0.2.0  # atau custom
  firebase_storage: ^12.4.0  # atau supabase_storage
  
  # Background & Sync
  workmanager: ^0.5.2
  background_fetch: ^1.3.0
  
  # PDF & Document
  pdf: ^3.11.0
  printing: ^5.13.0
  open_filex: ^4.4.0
  
  # Analytics & Crash
  sentry_flutter: ^8.12.0
  posthog_flutter: ^3.3.0
  
  # Feature Flags
  remote_config: ^4.0.0  # Supabase atau Firebase
  
  # Testing
  patrol: ^2.5.0  # integration test modern
  golden_toolkit: ^0.15.0
```

### 17.2 Konfigurasi Gradle (android/app/build.gradle.kts)
```kotlin
android {
    namespace = "com.davai.bersihin"
    compileSdk = 35
    ndkVersion = "27.0.12077973"  // pin NDK
    
    defaultConfig {
        applicationId = "com.davai.bersihin"
        minSdk = 24
        targetSdk = 35
        versionCode = 2
        versionName = "2.0.0"
        multiDexEnabled = true
        vectorDrawables.useSupportLibrary = true
    }
    
    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("release")
            isMinifyEnabled = true  // R8 full
            isShrinkResources = true
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro"
            )
            // Bundle splitting
            splits {
                abi {
                    enable = true
                    reset()
                    include("arm64-v8a", "armeabi-v7a", "x86_64")
                    universalApk = false
                }
            }
        }
    }
    
    packagingOptions {
        resources.excludes.add("META-INF/*.kotlin_module")
        jniLibs.pickFirsts.add("lib/**/*")
    }
}

dependencies {
    implementation("androidx.multidex:multidex:2.0.1")
    implementation("com.google.android.gms:play-services-location:21.2.0")
    implementation("com.google.android.gms:play-services-maps:18.2.0")
}
```

### 17.3 Proguard Rules (android/app/proguard-rules.pro)
```
-keep class com.davai.bersihin.** { *; }
-keep class io.flutter.plugins.** { *; }
-keep class com.google.firebase.** { *; }
-keep class io.supabase.** { *; }
-dontwarn io.flutter.plugins.**
-dontwarn com.google.firebase.**
```

---

## 18. Next Steps (Action Items)

1. **Setup Supabase Project** — schema, RLS policies, Edge Functions skeleton
2. **Migrasi Auth** — Firebase → Supabase Auth (email/phone/Google/Apple)
3. **Setup CI/CD** — GitHub Actions workflow (build, test, analyze, deploy staging)
4. **Design System v2** — Figma library, Storybook/Widgetbook components
5. **Sprint Planning** — Break down Sprint 1 (Smart Booking Flow) ke task Jira/Linear
6. **Recruitment Cleaner** — Mulai paralel 50 cleaner pertama untuk Jakarta Selatan
7. **Legal Review** — Terms of Service, Privacy Policy, Cleaner Agreement, Corporate MSA

---

**Dibuat:** 8 Desember 2026  
**Versi:** 2.0-draft  
**Pemilik Produk:** [Nama PM]  
**Teknis Lead:** [Nama Tech Lead]  
**Status:** Siap untuk review stakeholder → finalisasi → sprint planning