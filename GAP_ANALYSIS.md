# BersihIn Gap Analysis — What's Missing

**Generated:** 2026-12-08  
**Project:** `D:\DeepSeek_Harness\TechnoApp\bersihin`  
**Status:** Frontend prototype working on emulator; zero backend integration.

---

## 🎯 Current State Summary

| Category | Status | Notes |
|----------|--------|-------|
| **UI / Navigation** | ✅ Complete | 13 screens, 4-tab bottom nav, FAB, GoRouter, push-based flow |
| **State Management** | ✅ Complete | Riverpod + Freezed; `BookingFlowNotifier`, `ActiveBookingNotifier`, `UserProvider` |
| **Models** | ✅ Complete | PlaceType, Service, Addon, Booking, TimeSlot, PaymentMethod, ChatMessage, Cleaner, ChecklistItem |
| **Theme** | ⚠️ Partial | Light only (Material3 green); dark theme missing |
| **Build / Test** | ✅ Passing | `flutter analyze` clean (14 deprecation infos), `flutter test` 2/2 pass, APK builds |

---

## 🔴 Critical Missing (Production Blockers)

| # | Area | What's Missing | Impact |
|---|------|----------------|--------|
| 1 | **Authentication** | No login/register, no JWT/session, no secure storage, no auth guard in router | Users can't identify; bookings not tied to account |
| 2 | **Backend API** | `dio` in pubspec but **unused**; all data hardcoded (`kServices`, `kAddons`, `kTimeSlots`, `kPaymentMethods`, mock bookings) | Zero real data; nothing persists |
| 3 | **Payment Processing** | PaymentMethod models + UI exist; **no gateway integration** (Midtrans/Xendit/Stripe), no webhook, no receipt | Can't collect money |
| 4 | **Push Notifications** | No FCM setup, no token registration, no background handler | No booking updates, promos, cleaner arrival alerts |
| 5 | **Offline / Local DB** | PRD mentions Isar; **no local persistence** (no `isar` dependency, no `isar generate`) | No offline booking draft, no cached history |
| 6 | **Real-time Chat** | `MessagesScreen` shows hardcoded 3 messages; no WebSocket/FCM/stream | Cleaner-customer comms don't work |

---

## 🟠 Important Missing (Core Features)

| # | Area | What's Missing | Notes |
|---|------|----------------|-------|
| 7 | **Address / Location Picker** | Home shows hardcoded "Bandongan, Magelang"; no map, no Google Places, no saved addresses CRUD | ChoosePlace screen picks type+size only |
| 8 | **Voucher / Promo Engine** | `promoCode` field in state + UI badge; **no validation, no discount calc** (see `discount` getter returns 0) | WELCOME20/SAVE50/FREECLEAN are dummy |
| 9 | **Booking History Persistence** | `BookingsScreen` shows 2 hardcoded bookings; no API, no local cache | History lost on reinstall |
| 10 | **Cleaner Assignment & Tracking** | `ActiveBookingNotifier` + `TrackScreen` mock cleaner "Nadia A."; no assignment logic, no live location | ETA/tracking is fake |
| 11 | **Ratings & Reviews** | No post-booking rating flow, no review model, no API | Quality loop broken |
| 12 | **Settings Screens** | Profile shows "Personal info", "Saved addresses", "Payment methods", "Help", "Terms", "Privacy" — **all dead taps** | 6 menu items → nowhere |
| 13 | **Favorites / Recurring** | Home quick-action "Favorites" does nothing; no recurring booking model | Retention feature missing |
| 14 | **Asset Files** | `kPaymentMethods` references `assets/icons/ewallet.svg`, `virtual_account.svg`, `qris.svg` — **files don't exist** | Icons broken in release |

---

## 🟡 Quality / Polish Gaps

| # | Area | Detail |
|---|------|--------|
| 15 | **Dark Theme** | Only `AppTheme.lightTheme`; `ThemeMode.system` not supported |
| 16 | **Localization (i18n)** | Hardcoded Indonesian strings everywhere; no `intl` arb files, no `LocalizationsDelegate` |
| 17 | **Error Handling** | Minimal `try/catch`; no global error UI, no Sentry/Crashlytics |
| 18 | **Loading / Empty States** | Most lists assume data exists; no skeleton loaders, no empty-state illustrations |
| 19 | **Accessibility** | Semantics labels sparse; `uiautomator` works only because we forced accessibility on |
| 20 | **Tests** | 2 widget tests only; no unit tests for notifiers, no integration tests, no golden tests |
| 21 | **Code Generation** | `freezed` + `riverpod_generator` + `build_runner` configured; run `dart run build_runner build --delete-conflicting-outputs` after model changes |
| 22 | **Deep Links** | No `android/app/src/main/AndroidManifest.xml` intent-filter for `bersihin://` |
| 23 | **App Icon / Splash** | Default Flutter icon; no custom launcher icon, no native splash config |
| 24 | **Analytics / Events** | No Firebase Analytics, Mixpanel, or Amplitude; no event taxonomy |

---

## 📦 Dependency Gaps (pubspec.yaml)

| Missing Package | Purpose |
|-----------------|---------|
| `isar` + `isar_flutter_libs` | Local offline DB (PRD requirement) |
| `firebase_core` + `firebase_messaging` + `firebase_auth` | Auth + FCM + Analytics |
| `flutter_secure_storage` | JWT/refresh token storage |
| `google_maps_flutter` + `geolocator` + `geocoding` | Address picker |
| `midtrans_sdk` / `xendit_flutter` / `stripe_flutter` | Payment gateway |
| `socket_io_client` / `pusher_channels_flutter` | Real-time chat |
| `flutter_localizations` + `intl` (arb) | i18n |
| `flutter_native_splash` + `flutter_launcher_icons` | Branding |
| `sentry_flutter` / `firebase_crashlytics` | Crash reporting |
| `package_info_plus` + `device_info_plus` | Build metadata |
| `permission_handler` | Runtime permissions (location, notifications, camera for QRIS) |
| `url_launcher` | Terms/Privacy web links |

---

## 🗂 Suggested Implementation Order

| Phase | Focus | Est. Effort |
|-------|-------|-------------|
| **0** | **Project hygiene**: add missing assets, run `build_runner`, fix deprecation warnings (`material_ui` migration), app icon/splash | 0.5 day |
| **1** | **Auth + API foundation**: Firebase Auth (email/password + Google), `dio` interceptor with JWT, secure storage, auth redirect in router | 2–3 days |
| **2** | **Core API integration**: replace all `k*` constants with repository + API calls (services, addons, time slots, payment methods, booking CRUD) | 3–4 days |
| **3** | **Payments**: integrate Midtrans/Xendit sandbox → webhook → receipt → booking confirm | 2 days |
| **4** | **Offline**: add Isar, cache services/bookings, enable offline draft → sync on reconnect | 2 days |
| **5** | **Real-time**: FCM + WebSocket for chat + cleaner tracking | 2 days |
| **6** | **Address/Location**: Google Places autocomplete, saved addresses CRUD, geofence for cleaner ETA | 2 days |
| **7** | **Vouchers/Ratings/Settings**: promo validation, post-booking rating flow, 6 settings screens | 2 days |
| **8** | **Polish**: dark theme, i18n (EN/ID), error boundaries, skeleton loaders, analytics events, crash reporting | 2 days |
| **9** | **Testing**: unit tests (notifiers), widget tests (screens), integration test (full flow), golden tests | 2 days |
| **10** | **Release prep**: signing config, Play Console, CI/CD (GitHub Actions + Fastlane) | 1 day |

**Total: ~20–22 dev days for MVP ready for Play Store beta.**

---

## 📋 Quick Wins (Can Do Today)

1. **Add missing SVG icons** → `assets/icons/ewallet.svg`, `virtual_account.svg`, `qris.svg`
2. **Run build_runner** → `dart run build_runner build --delete-conflicting-outputs`
3. **Enable dark theme** → add `AppTheme.darkTheme` + `ThemeMode.system` in `MaterialApp.router`
4. **Wire "See all" / quick-action taps** → Home "Booking History" → `/bookings`, "Vouchers" → new `/vouchers` screen, "Favorites" → new `/favorites` screen
5. **Add `permission_handler`** + request `POST_NOTIFICATIONS` on Android 13+ at app start
6. **Replace hardcoded user** in `HomeScreen` + `ProfileScreen` with `ref.watch(userProvider)`
7. **Add empty-state illustrations** to `BookingsScreen` (when no bookings) + `MessagesScreen` (when no chat)

---

## 📌 PRD Compliance Check (from original Kotatsu-inspired PRD)

| PRD Feature | Current | Gap |
|-------------|---------|-----|
| 1200+ sources (manga) → **Services marketplace** | 4 hardcoded services | Need provider onboarding + dynamic catalog |
| Offline reading → **Offline booking draft** | ❌ None | Isar + sync engine |
| Tracking (MyAnimeList/Anilist) → **Booking tracking** | Mock only | Real API + FCM + WebSocket |
| Material You theming | Light only | Dark + dynamic color (Android 12+) |
| Multi-source search | N/A | Service search/filter by category, price, rating |
| Custom reader settings | N/A | Settings screens (notifications, language, theme, data) |

---

## 🎯 Recommended Next Step

**Start Phase 0 + Phase 1 together:** set up Firebase project, add auth, wire `dio` with interceptor, secure storage, and auth router guard. This unblocks every subsequent feature (payments need user, chat needs user, bookings need user).

Want me to scaffold the Firebase/Auth foundation (Phase 1) or tackle the quick wins first?