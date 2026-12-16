# Remove Login Feature Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Remove all authentication/login features from the app. Make all screens accessible without login, show mock user data, and remove Firebase auth dependencies.

**Architecture:** The app currently uses Firebase Auth with Riverpod providers (`authStateProvider`, `authRepositoryProvider`, `firebaseAuthProvider`) and GoRouter redirect guard (`authGuardProvider`). We'll remove the auth guard from router, replace `currentUserProvider` with a static mock user, update all screens that check `isLoggedIn` to show full content, and delete auth-related files.

**Tech Stack:** Flutter, Riverpod, GoRouter, Firebase Auth (to be removed)

**Spec:** User request: "buang fitur bagian login nya"

## Global Constraints
- Language: Indonesian
- Keep existing UI/UX patterns (AppTheme, BottomNavigationBar, etc.)
- Mock user data should look realistic (name, email, address, stats)
- All 4 bottom nav tabs (Home, Bookings, Chat, Profile) must work fully
- No breaking changes to booking flow, messages, or settings screens

## Review Focus
1. **Router redirect** - No more redirect to `/login`; all routes accessible directly
2. **Mock user data** - `currentUserProvider` returns consistent mock user across all screens
3. **Bookings screen** - Shows full history without login prompt
4. **Profile screen** - Shows stats, menu items, no logout button
5. **Messages screen** - Shows chat directly without login prompt

---

### Task 1: Update Router - Remove Auth Guard and Auth Routes

**Files:**
- Modify: `lib/core/router/app_router.dart`

**Interfaces:**
- Produces: GoRouter with no redirect guard, no `/login`, `/register`, `/forgot-password` routes

- [ ] **Step 1: Remove auth imports and auth guard usage**
- [ ] **Step 2: Remove `/login`, `/register`, `/forgot-password` routes**
- [ ] **Step 3: Remove `refreshListenable` and `redirect` from GoRouter**
- [ ] **Step 4: Verify all other routes remain intact**

---

### Task 2: Update User Provider - Return Mock User

**Files:**
- Modify: `lib/domain/providers/user_provider.dart`

**Interfaces:**
- Consumes: None (no more `authStateProvider`)
- Produces: `currentUserProvider` returning static mock `User`

- [ ] **Step 1: Remove `authStateProvider` import and usage**
- [ ] **Step 2: Create realistic mock user with name, email, address, stats**
- [ ] **Step 3: Return mock user directly in `build()`**
- [ ] **Step 4: Keep `updateLocation`, `incrementBookings`, `updateProfile` methods working**

---

### Task 3: Update Bookings Screen - Remove Login Check

**Files:**
- Modify: `lib/presentation/screens/bookings/bookings_screen.dart`

**Interfaces:**
- Consumes: `currentUserProvider` (mock user), `activeBookingProvider`
- Produces: Full bookings UI with history always visible

- [ ] **Step 1: Remove `authStateProvider` import and `isLoggedIn` logic**
- [ ] **Step 2: Always show `_historyBookings` (remove ternary)**
- [ ] **Step 3: Remove login prompt container and buttons**
- [ ] **Step 4: Keep active booking + history sections always visible**

---

### Task 4: Update Profile Screen - Remove Login Check & Logout

**Files:**
- Modify: `lib/presentation/screens/profile/profile_screen.dart`

**Interfaces:**
- Consumes: `currentUserProvider` (mock user)
- Produces: Full profile UI with stats, menu sections, no logout

- [ ] **Step 1: Remove `auth_repository.dart` import**
- [ ] **Step 2: Remove `isLoggedIn` logic (always true with mock user)**
- [ ] **Step 3: Always show stats row and full menu sections**
- [ ] **Step 4: Remove login prompt container**
- [ ] **Step 5: Remove logout menu item and `_confirmSignOut` method**
- [ ] **Step 6: Keep settings/personal-info, addresses, payment-methods, theme, help, terms, privacy menu items**

---

### Task 5: Update Messages Screen - Remove Login Check

**Files:**
- Modify: `lib/presentation/screens/messages/messages_screen.dart`

**Interfaces:**
- Consumes: None (mock user via provider if needed)
- Produces: Chat UI directly accessible

- [ ] **Step 1: Remove `authStateProvider` import and `isLoggedIn` logic**
- [ ] **Step 2: Remove login prompt scaffold (lines 95-152)**
- [ ] **Step 3: Return chat scaffold directly**
- [ ] **Step 4: Keep bottomNavigationBar with currentIndex: 2**

---

### Task 6: Update Home Screen - Clean Up User Display

**Files:**
- Modify: `lib/presentation/screens/home/home_screen.dart`

**Interfaces:**
- Consumes: `currentUserProvider` (mock user)
- Produces: Header with mock user name/location

- [ ] **Step 1: Verify mock user data displays correctly in header**
- [ ] **Step 2: No auth-related changes needed (already uses `currentUserProvider`)**

---

### Task 7: Delete Auth-Related Files

**Files:**
- Delete: `lib/core/auth/auth_guard.dart`
- Delete: `lib/core/auth/auth_repository.dart`
- Delete: `lib/presentation/screens/auth/login_screen.dart`
- Delete: `lib/presentation/screens/auth/register_screen.dart`
- Delete: `lib/presentation/screens/auth/forgot_password_screen.dart`
- Delete: `lib/presentation/screens/auth/auth_shared.dart`
- Delete: `lib/core/config/firebase_config.dart` (if only used for auth)

**Interfaces:**
- Removes all Firebase Auth dependencies from codebase

- [ ] **Step 1: Delete all auth screen files**
- [ ] **Step 2: Delete auth guard and repository**
- [ ] **Step 3: Delete firebase_config.dart if unused**
- [ ] **Step 4: Verify no remaining imports of deleted files**

---

### Task 8: Update main.dart - Remove Firebase Initialization

**Files:**
- Modify: `lib/main.dart`

**Interfaces:**
- Removes Firebase Core, Firebase Messaging, permission handler init

- [ ] **Step 1: Remove Firebase imports and initialization**
- [ ] **Step 2: Remove `_initializeFirebase`, `_setupMessaging`, `firebaseMessagingBackgroundHandler`**
- [ ] **Step 3: Remove `requestAppPermissions` if only for notifications/location**
- [ ] **Step 4: Keep `initializeDateFormatting` and `runApp`**
- [ ] **Step 5: Simplify `BersihinApp` builder (remove permission gate)**

---

### Task 9: Update pubspec.yaml - Remove Firebase Dependencies

**Files:**
- Modify: `pubspec.yaml`

**Interfaces:**
- Removes `firebase_core`, `firebase_auth`, `firebase_messaging`, `google_sign_in`, `permission_handler`

- [ ] **Step 1: Remove firebase_core, firebase_auth, firebase_messaging**
- [ ] **Step 2: Remove google_sign_in**
- [ ] **Step 3: Remove permission_handler**
- [ ] **Step 4: Run `flutter pub get` to verify**

---

### Task 10: Verify Build and Test on Emulator

**Files:**
- All modified files

**Interfaces:**
- Clean build, app runs on emulator, all 4 tabs work

- [ ] **Step 1: Run `flutter analyze` - no errors**
- [ ] **Step 2: Run `flutter build apk --debug` - success**
- [ ] **Step 3: Install on emulator and verify all 4 tabs**
- [ ] **Step 4: Verify Home shows mock user, Bookings shows history, Chat shows messages, Profile shows stats/menu**