# Bersihin App — Design System & Dashboard Prototype

> **Target**: Elevate dari "simple/functional" → **premium, cohesive, delightful**  
> **Scope**: Home (Dashboard), Booking Flow, Profile, Settings — konsisten end-to-end

---

## 🎨 Design Philosophy

| Prinsip | Deskripsi |
|---------|-----------|
| **Clean & Breathable** | Whitespace generous, hierarchy jelas, tidak clutter |
| **Brand-Forward** | Hijau (#2E7D32) sebagai *soul color* — konsisten di action, accent, illustration |
| **Motion with Purpose** | Setiap animasi punya meaning: feedback, transition, loading, celebration |
| **Accessible by Default** | Kontras AA+, font scale support, semantic labels, touch target ≥48dp |
| **Platform-Native Feel** | Material 3 + iOS-style gestures (swipe back, pull-to-refresh) |

---

## 🌈 Enhanced Color System

### Extended Palette (Light)

```dart
// Primary - Brand Green
primary50  = #E8F5E9  // Background subtle
primary100 = #C8E6C9  // Hover/pressed states
primary200 = #A5D6A7  // Borders, dividers
primary300 = #81C784  // Icons secondary
primary400 = #66BB6A  // Illustrations
primary500 = #4CAF50  // Accent icons
primary600 = #43A047  // **Primary Action** (CTA)
primary700 = #388E3C  // **Primary Brand** (AppBar, FAB)
primary800 = #2E7D32  // **Primary Dark** (Text on light)
primary900 = #1B5E20  // Headlines

// Neutral - Grays (Material 3 compliant)
neutral0   = #FFFFFF  // Surface
neutral50  = #FAFAFA  // Page background
neutral100 = #F5F5F5  // Card background (current backgroundLight)
neutral200 = #EEEEEE  // Dividers, borders
neutral300 = #E0E0E0  // Disabled borders
neutral400 = #BDBDBD  // Placeholder icons
neutral500 = #9E9E9E  // Secondary text
neutral600 = #757575  // **Body secondary** (current textSecondary)
neutral700 = #616161  // Body primary (current textPrimary)
neutral800 = #424242  // Headlines
neutral900 = #212121  // **Display text** (current textPrimary)

// Semantic
success    = #2E7D32  // = primary700
warning    = #F57F17  // Amber 800
error      = #C62828  // Red 800
info       = #1565C0  // Blue 800

// Surface Variants
surfaceContainer     = #F5F5F5  // Card
surfaceContainerHigh = #EEEEEE  // Elevated card
surfaceContainerHighest = #E0E0E0 // Pressed state
```

### Dark Mode Palette (Refined)

```dart
darkPrimary600 = #66BB6A  // Primary action (brighter for contrast)
darkPrimary700 = #81C784  // Brand
darkPrimary800 = #A5D6A7  // Text on dark

darkSurface      = #1B1F1B    // Scaffold
darkSurfaceLow   = #232925    // Card
darkSurfaceHigh  = #2D3430    // Elevated card
darkSurfaceHighest = #373F3A  // Pressed

darkOnSurface    = #E8EDE8    // Primary text
darkOnSurfaceVariant = #A5B8AA // Secondary text
darkOutline      = #3E4843    // Borders
```

---

## 📝 Typography Scale (Inter + Display)

| Token | Size | Weight | Line Height | Use Case |
|-------|------|--------|-------------|----------|
| **Display Large** | 57 | 700 | 1.12 | Hero headline (landing) |
| **Display Medium** | 45 | 700 | 1.16 | Splash, empty state |
| **Display Small** | 36 | 600 | 1.22 | **Dashboard hero** |
| **Headline Large** | 32 | 600 | 1.25 | Screen title |
| **Headline Medium** | 28 | 600 | 1.29 | Section header |
| **Headline Small** | 24 | 600 | 1.33 | Card title |
| **Title Large** | 22 | 600 | 1.27 | List item primary |
| **Title Medium** | 16 | 500 | 1.50 | **Body emphasis** |
| **Title Small** | 14 | 500 | 1.43 | Label, chip |
| **Body Large** | 16 | 400 | 1.50 | **Primary body** |
| **Body Medium** | 14 | 400 | 1.43 | Secondary body |
| **Body Small** | 12 | 400 | 1.33 | Caption, meta |
| **Label Large** | 14 | 600 | 1.43 | **Button text** |
| **Label Medium** | 12 | 500 | 1.33 | Small button |
| **Label Small** | 11 | 500 | 1.50 | Badge, overline |

> **Responsive**: Tablet (≥600dp) → +2pt display/headline; Desktop (≥840dp) → +4pt

---

## 🧱 Component Library (New / Enhanced)

### 1. **AppCard** — Unified Card System

```dart
enum AppCardVariant { 
  outlined,      // Default: border, flat
  elevated,      // Shadow + surfaceContainerHigh
  filled,        // surfaceContainer fill, no border
  gradient,      // Brand gradient background
  glass,         // BackdropFilter blur (iOS style)
}

class AppCard extends StatelessWidget {
  final AppCardVariant variant;
  final EdgeInsets padding;
  final BorderRadius radius;        // Default 16, compact 12
  final Widget child;
  final VoidCallback? onTap;        // Ripple + scale animation
  final bool isInteractive;
}
```

**Variants Visual:**
| Variant | Light | Dark | Use Case |
|---------|-------|------|----------|
| `outlined` | White + #E0E0E0 border | #232925 + #3E4843 border | Default content |
| `elevated` | White + 4dp shadow | #2D3430 + 8dp shadow | Important actions |
| `filled` | #F5F5F5 no border | #232925 no border | Input areas |
| `gradient` | Green gradient | Dark green gradient | Hero, promo |
| `glass` | Blur 20 + 10% white | Blur 20 + 10% black | Overlays, bottom sheets |

---

### 2. **StatTile** — Dashboard Metrics

```dart
class StatTile extends StatelessWidget {
  final String label;
  final String value;
  final IconData? icon;
  final Color? iconColor;
  final String? trend;           // "+12%" / "-3%"
  final TrendDirection? trendDir; // up / down / neutral
  final Widget? trailing;         // Arrow, badge
  final VoidCallback? onTap;
}
```

**Visual:**
```
┌─────────────────────────────────────┐
│  📊  Total Bookings          ▲ +12% │
│  1,234                          │
└─────────────────────────────────────┘
```

---

### 3. **PromoCarousel** — Horizontal Scroll with Snap

```dart
class PromoCarousel extends StatelessWidget {
  final List<Promo> promos;
  final Promo? selectedPromo;
  final ValueChanged<Promo> onSelect;
  final bool autoScroll;          // 5s interval
  final bool showIndicator;       // Page dots
}
```

**Behavior:**
- Snap-to-center pagination
- Auto-scroll pause on touch
- Parallax background image (if promo has `imageUrl`)
- Badge: `% OFF` / `RpXX OFF` / `NEW`

---

### 4. **QuickActionGrid** — 2×2 or 3×2 Responsive

```dart
class QuickActionGrid extends StatelessWidget {
  final List<QuickAction> actions; // icon, label, badge, route
  final int crossAxisCount;        // 2 (phone), 3 (tablet), 4 (desktop)
  final double aspectRatio;        // Default 1.0
}
```

**Item Visual:**
```
┌─────────┐
│   📅    │  ← 48dp icon container
│ Booking │
│ History │
│   3  │  ← badge (optional)
└─────────┘
```

---

### 5. **BookingStatusCard** — Live Status

```dart
class BookingStatusCard extends StatelessWidget {
  final Booking booking;
  final bool showCleanerInfo;
  final bool showCountdown;        // ETA / time remaining
  final VoidCallback? onTrack;
  final VoidCallback? onChat;
}
```

**States:**
| Status | Visual | Action |
|--------|--------|--------|
| `confirmed` | Blue accent, calendar icon | "View Details" |
| `cleanerOnWay` | Green pulse, map pin | "Track Cleaner" |
| `inProgress` | Orange spinner, checklist | "View Progress" |
| `completed` | Green check, stars | "Rate & Review" |
| `cancelled` | Red outline, strikethrough | "Reorder" |

---

### 6. **EmptyState** — Illustrated + Action

```dart
class EmptyState extends StatelessWidget {
  final EmptyStateType type;     // bookings, promos, favorites, address, search
  final String? customTitle;
  final String? customMessage;
  final Widget? primaryAction;   // Filled button
  final Widget? secondaryAction; // Outlined button
  final String? illustrationAsset; // Custom lottie/svg
}
```

**Types:**
| Type | Illustration | Title | Primary Action |
|------|-------------|-------|----------------|
| `bookings` | 📭 Box + sparkles | "Belum ada pesanan" | "Buat Booking Baru" |
| `promos` | 🏷️ Tag + sparkles | "Tidak ada promo aktif" | "Cek Nanti" |
| `favorites` | ❤️ Heart outline | "Belum ada favorit" | "Jelajahi Layanan" |
| `address` | 📍 Pin + house | "Alamat belum ditambahkan" | "Tambah Alamat" |

---

### 7. **ShimmerLoader** — Skeleton Screens

```dart
class ShimmerLoader extends StatelessWidget {
  final Widget child;            // Shape to shimmer
  final Color baseColor;         // neutral100 / darkSurfaceLow
  final Color highlightColor;    // neutral200 / darkSurfaceHigh
  final Duration period;         // 1500ms
}
```

**Usage:** Wrap any list/grid item → automatic skeleton matching shape.

---

### 8. **BottomSheet** — Modal & Persistent

```dart
showAppBottomSheet({
  required BuildContext context,
  required Widget child,
  bool isDismissible = true,
  bool enableDrag = true,
  double? maxHeight,             // Default 90% screen
  BorderRadius? borderRadius,    // Default top 24
  Color? backgroundColor,
  Widget? dragHandle,            // Custom pill
});
```

---

## 🏠 Home / Dashboard — Screen Design

### Layout Structure (CustomScrollView)

```
┌─────────────────────────────────────────────────────────────┐
│  SliverAppBar (pinned, floating)                           │
│  ┌─────────────────────────────────────────────────────┐   │
│  │ Good morning, Ilham                    🔔 🌙  👤    │   │
│  │ ┌─────────────────────────────────────────────────┐  │   │
│  │ │ 📍 Jl. Sudirman No. 123, Jakarta Selatan  ▼    │  │   │
│  │ └─────────────────────────────────────────────────┘  │   │
│  └─────────────────────────────────────────────────────┘   │
├─────────────────────────────────────────────────────────────┤
│  SliverToBoxAdapter: Hero Promo Banner (gradient + CTA)    │
├─────────────────────────────────────────────────────────────┤
│  SliverPersistentHeader: "Promo Aktif" + "Lihat Semua"     │
├─────────────────────────────────────────────────────────────┤
│  SliverPadding → PromoCarousel (horizontal, snap)          │
├─────────────────────────────────────────────────────────────┤
│  SliverPersistentHeader: "Layanan Populer" + "Semua"       │
├─────────────────────────────────────────────────────────────┤
│  SliverPadding → ServiceGrid (2-col, auto-scroll)          │
├─────────────────────────────────────────────────────────────┤
│  SliverPersistentHeader: "Quick Actions"                   │
├─────────────────────────────────────────────────────────────┤
│  SliverToBoxAdapter → QuickActionGrid (3 items)            │
├─────────────────────────────────────────────────────────────┤
│  SliverPersistentHeader: "Pesanan Aktif" (if any)          │
├─────────────────────────────────────────────────────────────┤
│  SliverToBoxAdapter → BookingStatusCard (horizontal list)  │
├─────────────────────────────────────────────────────────────┤
│  SliverFillRemaining (bottom padding for FAB)              │
└─────────────────────────────────────────────────────────────┘
```

### Hero Promo Banner (Enhanced)

```dart
class HeroPromoBanner extends StatelessWidget {
  final String title;           // "Weekend Special"
  final String subtitle;        // "Bersihkan rumah, santai pikiran"
  final String ctaText;         // "Pesan Sekarang"
  final Gradient gradient;      // Green → Teal
  final Widget? background;     // Illustration / pattern
  final VoidCallback onTap;
}
```

**Visual:**
```
┌────────────────────────────────────────────────────┐
│  ╱╱╱╱╱╱╱╱╱╱╱╱╱╱╱╱╱╱╱╱╱╱╱╱╱╱╱╱╱╱╱╱╱╱╱╱╱╱╱╱╱╱╱╱╱╱╱  │
│  ╱  [WEEKEND DEAL]                                  ╱
│  ╱                                                  ╱
│  ╱  Bersihkan Rumah,      [ Pesan Sekarang ]       ╱
│  ╱  Santai Pikiran                                  ╱
│  ╱                                                  ╱
│  ╱  Hingga 30% OFF  ●  Gratis Antem                ╱
│  ╱╱╱╱╱╱╱╱╱╱╱╱╱╱╱╱╱╱╱╱╱╱╱╱╱╱╱╱╱╱╱╱╱╱╱╱╱╱╱╱╱╱╱╱╱╱╱╱╱╱  │
└────────────────────────────────────────────────────┘
```

---

### PromoCarousel Item

```dart
class _PromoCarouselItem extends StatelessWidget {
  final Promo promo;
  final bool isSelected;
  final VoidCallback onTap;
}
```

**States:**
| State | Visual |
|-------|--------|
| Default | Card 16dp radius, subtle shadow |
| Selected | Scale 1.02, primary border 2dp, glow shadow |
| Pressed | Scale 0.98, surfaceContainerHighest bg |

---

### Service Grid Item

```
┌─────────────────────┐
│                     │  ← 120dp image area (aspect 4:3)
│    🏠  Image        │
│                     │
├─────────────────────┤
│  Deep Cleaning      │  ← Title (titleMedium)
│  Mulai Rp 150.000   │  ← Price (labelLarge, green)
│  ⭐ 4.9  ·  120 min │  ← Meta (bodySmall)
└─────────────────────┘
```

---

## 📱 Other Key Screens — Design Specs

### Profile Screen (Enhanced)

```
┌────────────────────────────────────┐
│  Profile                    ⚙️     │  ← AppBar
├────────────────────────────────────┤
│                                    │
│     👤  Avatar (80dp)              │
│     Ilham Pratama                  │
│     ilham@email.com                │
│     ⭐ 4.9  •  42 pesanan          │
│                                    │
├────────────────────────────────────┤
│  ┌─────┬─────┬─────┬─────┐        │  ← StatTiles row
│  │ 42  │ 4.9 │ 12  │  3  │        │
│  │Order│Rate │Promo│Fav  │        │
│  └─────┴─────┴─────┴─────┘        │
├────────────────────────────────────┤
│  Menu Items (ListTile + trailing)  │
│  📍 Alamat Tersimpan       >       │
│  💳 Metode Pembayaran      >       │
│  🔔 Notifikasi             >       │
│  🌙 Tema                   >       │
│  🔐 Keamanan               >       │
│  📞 Bantuan                >       │
│  🚪 Keluar                 >       │
└────────────────────────────────────┘
```

---

### Bookings Screen (Tabbed)

```
┌────────────────────────────────────┐
│  Pesanan Saya                🔍    │
├────────────────────────────────────┤
│  [Berlangsung] [Riwayat]           │  ← Segmented control
├────────────────────────────────────┤
│  ▼ Berlangsung (1)                 │
│  ┌──────────────────────────────┐  │
│  │ 🟢 ON THE WAY  18 min        │  │
│  │ Deep Cleaning  •  Kos 1 room │  │
│  │ Sab, 20 Des  •  09:00        │  │
│  │ Rp 180.000                   │  │
│  │ [Track]  [Chat]  [Detail]    │  │
│  └──────────────────────────────┘  │
│                                    │
│  ▼ Riwayat (3)                     │
│  ┌──────────────────────────────┐  │
│  │ ✅ COMPLETED                 │  │
│  │ Regular Cleaning • Apt 2br   │  │
│  │ Min, 16 Des  •  10:00        │  │
│  │ Rp 150.000    [Pesan Lagi]   │  │
│  └──────────────────────────────┘  │
│  ...                               │
└────────────────────────────────────┘
```

---

### Settings Screen (Grouped)

```
┌────────────────────────────────────┐
│  Pengaturan                 ← Back │
├────────────────────────────────────┤
│  ▼ AKUN & PROFIL                   │
│  👤 Informasi Pribadi        >     │
│  📍 Alamat Tersimpan         >     │
│  💳 Metode Pembayaran        >     │
│  🔔 Notifikasi               >     │
│  🌙 Tema                     >     │
├────────────────────────────────────┤
│  ▼ KEAMANAN                        │
│  🔐 Kata Sandi & Keamanan    >     │
│  🔑 Verifikasi 2FA           >     │
│  📱 Perangkat Terhubung      >     │
├────────────────────────────────────┤
│  ▼ PREFERENSI                      │
│  🌐 Bahasa                   >     │
│  💰 Mata Uang                >     │
│  📊 Data & Analytics         >     │
├────────────────────────────────────┤
│  ▼ TENTANG                         │
│  ℹ️ Tentang Aplikasi          >     │
│  📜 Syarat & Ketentuan       >     │
│  🔒 Kebijakan Privasi        >     │
│  ⭐ Beri Rating              >     │
│  🔄 Cek Update               >     │
├────────────────────────────────────┤
│  [ Keluar ]  ← Error red, full width
└────────────────────────────────────┘
```

---

## ✨ Motion & Micro-interactions

### Animation Tokens

| Token | Duration | Easing | Use Case |
|-------|----------|--------|----------|
| `fast` | 150ms | `Easing.standard` | Ripple, hover, checkbox |
| `medium` | 250ms | `Easing.emphasized` | **Page transition, card expand, bottom sheet** |
| `slow` | 350ms | `Easing.emphasized` | Hero shared element, modal |
| `slowest` | 500ms | `Easing.decelerate` | Splash, onboarding |

### Key Interactions

| Component | Interaction | Animation |
|-----------|-------------|-----------|
| **NavBar** | Tab switch | Icon morph (scale 0.8→1.2), label fade |
| **Card Tap** | Press | Scale 0.98 + ripple, release → scale 1.0 |
| **FAB** | Scroll hide | Slide down + fade (200ms) |
| **Pull-to-refresh** | Pull | Elastic spring, spinner rotate |
| **PromoCarousel** | Auto-scroll | Smooth scroll 600ms, snap 300ms |
| **BookingStatus** | Status change | Icon morph (truck→check), color transition |
| **Shimmer** | Loading | Left→right wave, 1.5s loop |
| **BottomSheet** | Open | Slide up 300ms + backdrop fade |
| **Snackbar** | Show | Slide up + scale 0.9→1.0 |

### Hero Transitions (GoRouter)

```dart
// Home → Service Detail
PageTransitionsBuilder.buildTransitions<Hero>(
  'serviceImage',    // Tag matches
  flightShuttleBuilder: (settings) => Hero(
    tag: 'service_${service.id}',
    child: ServiceImage(service.imageUrl),
  ),
);
```

---

## ♿ Accessibility Checklist

| Requirement | Implementation |
|-------------|----------------|
| **Contrast AA** | All text: 4.5:1 (large 3:1) — verified in both themes |
| **Touch Target** | Min 48×48dp — all buttons, chips, list tiles |
| **Font Scale** | `MediaQuery.textScalerOf(context).scale` respected, max 1.3x |
| **Semantic Labels** | All icon-only buttons have `tooltip` / `Semantics` |
| **Focus Order** | Logical left→right, top→bottom; `FocusTraversalGroup` |
| **Screen Reader** | `excludeSemantics` on decorative images; `liveRegion` for status |
| **Color Blind** | Status never color-only (icon + text + pattern) |
| **Reduced Motion** | `MediaQuery.disableAnimations` respected — instant transitions |

---

## 🌙 Dark Mode — Specific Adjustments

| Element | Light | Dark | Note |
|---------|-------|------|------|
| **Scaffold** | #F5F5F5 | #111613 | True black OLED friendly |
| **Card** | White + border | #1B221E + border | Subtle elevation via border |
| **Hero Banner** | Green gradient | Dark green gradient | Same brand feel |
| **Images** | Full opacity | 0.92 opacity | Reduce glare |
| **Shadows** | 4dp/8dp | 8dp/16dp + darker | More visible on dark |
| **Divider** | #E0E0E0 | #2F3A34 | Visible but subtle |
| **Disabled** | 38% opacity | 30% opacity | Slightly more transparent |
| **Selection** | Primary 12% | Primary 18% | Stronger highlight |

---

## 📐 Spacing & Layout System

```dart
class AppSpacing {
  static const double xs = 4;    // Icon gaps, chip padding
  static const double sm = 8;    // Intra-component
  static const double md = 16;   // **Default screen padding** ✅
  static const double lg = 24;   // Section gaps
  static const double xl = 32;   // Major sections
  static const double xxl = 48;  // Hero sections
  
  // Border radius
  static const double radiusSm = 8;   // Chips, buttons
  static const double radiusMd = 12;  // Inputs, small cards
  static const double radiusLg = 16;  // **Default card** ✅
  static const double radiusXl = 24;  // Bottom sheets, modals
  static const double radiusFull = 999; // Pills, avatars
}
```

### Grid System
- **Phone (<600dp)**: 4-col grid, 16dp gutter, 16dp margin
- **Tablet (600-840dp)**: 8-col grid, 24dp gutter, 24dp margin
- **Desktop (>840dp)**: 12-col grid, 24dp gutter, 32dp margin

---

## 🛠 Implementation Guide

### 1. New Files to Create

```
lib/
├── core/
│   ├── design/
│   │   ├── app_spacing.dart
│   │   ├── app_typography.dart
│   │   ├── app_motion.dart
│   │   └── app_semantics.dart
│   └── theme/
│       ├── app_color_scheme.dart      # Extended colors
│       └── app_theme_extensions.dart  # Custom ThemeExtension
├── presentation/
│   ├── widgets/
│   │   ├── cards/
│   │   │   ├── app_card.dart
│   │   │   ├── stat_tile.dart
│   │   │   ├── promo_carousel.dart
│   │   │   ├── booking_status_card.dart
│   │   │   └── empty_state.dart
│   │   ├── layout/
│   │   │   ├── quick_action_grid.dart
│   │   │   ├── service_grid.dart
│   │   │   └── shimmer_loader.dart
│   │   ├── navigation/
│   │   │   └── app_bottom_sheet.dart
│   │   └── feedback/
│   │       ├── app_snackbar.dart
│   │       └── loading_overlay.dart
│   └── screens/
│       └── home/
│           ├── widgets/
│           │   ├── hero_promo_banner.dart
│           │   ├── location_card.dart
│           │   ├── promo_section.dart
│           │   ├── service_section.dart
│           │   ├── quick_actions_section.dart
│           │   └── active_booking_section.dart
│           └── home_screen_v2.dart      # New implementation
```

### 2. Migration Steps

```bash
# 1. Add design tokens
flutter pub add flutter_animate   # For micro-animations
flutter pub add shimmer           # Already in pubspec
flutter pub add lottie            # For empty state illustrations

# 2. Create design tokens (app_spacing, app_typography, app_motion)

# 3. Build component library (AppCard, StatTile, PromoCarousel, etc.)

# 4. Implement HomeScreenV2 using new components

# 5. A/B test: feature flag `new_home_design` → rollout 10% → 50% → 100%

# 6. Migrate other screens (Profile, Bookings, Settings) incrementally
```

### 3. Feature Flag (Remote Config)

```dart
// lib/core/config/feature_flags.dart
class FeatureFlags {
  static const String newHomeDesign = 'new_home_design';
  static const String promoCarousel = 'promo_carousel';
  static const String bookingStatusCard = 'booking_status_card';
  static const String shimmerLoading = 'shimmer_loading';
  
  static bool isEnabled(String flag) => 
      RemoteConfig.instance.getBool(flag);
}
```

---

## 📊 Success Metrics (Post-Launch)

| Metric | Baseline | Target | Measurement |
|--------|----------|--------|-------------|
| **Home → Booking Start** | 12% | 18% | Event funnel |
| **Promo Click-through** | 3% | 7% | `promo_tap` / `home_view` |
| **Quick Action Usage** | 5% | 12% | Per action tracking |
| **Scroll Depth** | 40% | 65% | 75th percentile scroll |
| **Time to Interactive** | 2.1s | <1.5s | Performance monitoring |
| **Crash-free Sessions** | 99.2% | 99.9% | Sentry/Play Console |
| **Accessibility Score** | — | 100/100 | Accessibility Scanner |

---

## 🎨 Visual References (Figma/Design Tokens)

> **Next Step**: Create Figma file with:
> - Color styles (all tokens)
> - Text styles (all typography tokens)
> - Component variants (AppCard, StatTile, PromoCarousel, etc.)
> - Screen designs (Home, Profile, Bookings, Settings)
> - Dark mode variants
> - Animation specs (timing, easing, choreography)
> - Handoff annotations for dev

---

## 📋 Quick Wins (Can Do This Week)

| Task | Effort | Impact |
|------|--------|--------|
| Add `AppSpacing` & `AppTypography` constants | 2h | Consistency |
| Create `AppCard` with 5 variants | 4h | Reusable |
| Build `PromoCarousel` (horizontal snap) | 6h | Visual upgrade |
| Implement `HeroPromoBanner` with gradient | 3h | Hero feel |
| Add `ShimmerLoader` to Home/Bookings | 4h | Perceived perf |
| Dark mode color refinements | 3h | Polish |
| `EmptyState` illustrations (3 types) | 4h | Delight |

---

> **Status**: Spec complete. Ready for design → dev handoff.  
> **Owner**: @design @flutter-dev  
> **Target**: v1.1.0 (Design System Release)