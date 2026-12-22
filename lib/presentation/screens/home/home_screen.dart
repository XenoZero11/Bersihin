import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/currency.dart';
import '../../../../core/utils/haptics.dart';
import '../../../../domain/models/index.dart';
import '../../../../domain/providers/booking_provider.dart';
import '../../../../domain/providers/user_provider.dart';
import '../../widgets/app_bottom_nav_bar.dart';

const double _kCardRadius = 16;
const double _kSectionGap = 24;
const double _kGridSpacing = 12;

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final activeBooking = ref.watch(activeBookingProvider);
    final activePromos = kPromos.where((p) => p.isActive).toList();
    final popularServices = kServices.where((s) => s.isPopular).toList();
    final displayName = user.name.trim().isEmpty ? 'Tamu' : user.name.trim();
    final locationLabel = user.address.trim().isNotEmpty
        ? user.address.trim()
        : (user.location.trim().isNotEmpty
            ? user.location.trim()
            : 'Alamat belum diatur');
    final initials = _getInitials(displayName);
    final greeting = _getTimeBasedGreeting();

    return Scaffold(
      backgroundColor: AppTheme.backgroundOf(context),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            Haptics.light();
            await Future<void>.delayed(const Duration(milliseconds: 400));
          },
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
            // 1. SliverAppBar (Pinned + Location Pill)
            SliverAppBar(
              pinned: true,
              elevation: 0,
              scrolledUnderElevation: 0,
              surfaceTintColor: Colors.transparent,
              backgroundColor:
                  AppTheme.backgroundOf(context).withValues(alpha: 0.95),
              automaticallyImplyLeading: false,
              toolbarHeight: _SliverAppBarContent.height,
              shape: Border(
                bottom: BorderSide(
                  color: AppTheme.dividerOf(context).withValues(alpha: 0.6),
                ),
              ),
              flexibleSpace: _SliverAppBarContent(
                greeting: greeting,
                displayName: displayName,
                locationLabel: locationLabel,
                initials: initials,
                onNotificationTap: () => _showNotificationSnackBar(context),
                onThemeTap: () => context.push('/settings/theme'),
                onProfileTap: () => context.push('/profile'),
                onLocationTap: () => context.push('/addresses'),
              ),
            ),

            // Main Content
            SliverPadding(
              padding: const EdgeInsets.only(top: 8, bottom: 112),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  // 2. Hero Promo Banner
                  _HeroPromoBanner(
                    onTap: () {
                      Haptics.medium();
                      context.push('/choose-place');
                    },
                  ),

                  // 3. Section Promo Aktif (Horizontal Carousel)
                  if (activePromos.isNotEmpty) ...[
                    const SizedBox(height: _kSectionGap),
                    _PromoCarousel(
                      promos: activePromos,
                      onSelectPromo: (promo) => _applyPromoAndNavigate(
                        context,
                        ref,
                        promo,
                      ),
                    ),
                  ],

                  // 4. Section Layanan Populer (2-Col Grid)
                  if (popularServices.isNotEmpty) ...[
                    const SizedBox(height: _kSectionGap),
                    _ServiceGrid(
                      services: popularServices,
                      onTap: (service) => _selectServiceAndNavigate(
                        context,
                        ref,
                        service,
                      ),
                    ),
                  ],

                  // 5. Section Akses Cepat (3 Item Horizontal)
                  const SizedBox(height: _kSectionGap),
                  const _QuickActions(),

                  // 6. Section Pesanan Aktif (Kondisional)
                  if (activeBooking != null) ...[
                    const SizedBox(height: _kSectionGap),
                    _ActiveBookingCard(
                      booking: activeBooking,
                      onTrack: () => context.push('/track/${activeBooking.id}'),
                    ),
                  ],
                ]),
              ),
            ),
            ],
          ),
        ),
      ),
      floatingActionButton: _FloatingActionButton(
        onPressed: () {
          Haptics.medium();
          context.push('/choose-place');
        },
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      bottomNavigationBar: AppBottomNavBar(currentIndex: 0),
    );
  }

  String _getTimeBasedGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 10) return 'Selamat pagi,';
    if (hour < 15) return 'Selamat siang,';
    if (hour < 18) return 'Selamat sore,';
    return 'Selamat malam,';
  }

  String _getInitials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length >= 2) {
      return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
    }
    return name.isNotEmpty ? name[0].toUpperCase() : '?';
  }

  void _showNotificationSnackBar(BuildContext context) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: const Text('Belum ada notifikasi baru.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  void _applyPromoAndNavigate(
    BuildContext context,
    WidgetRef ref,
    Promo promo,
  ) {
    final flow = ref.read(bookingFlowProvider);
    final bookingNotifier = ref.read(bookingFlowProvider.notifier);
    final subtotal = bookingNotifier.basePrice + bookingNotifier.addonsPrice;
    final discount = calculatePromoDiscount(
      promo,
      subtotal,
      serviceId: flow.selectedService?.id,
    );

    bookingNotifier.applyPromoDiscount(
      discount,
      code: promo.id,
      message: discount > 0
          ? null
          : 'Diskon dihitung setelah layanan dipilih.',
    );

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            discount > 0
                ? 'Promo "${promo.title}" dipakai. Hemat ${formatCurrency(discount)}.'
                : 'Promo "${promo.title}" dipilih. Diskon dihitung setelah layanan dipilih.',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );

    context.push('/choose-place');
  }

  void _selectServiceAndNavigate(
    BuildContext context,
    WidgetRef ref,
    Service service,
  ) {
    ref.read(bookingFlowProvider.notifier).selectService(service);
    context.push('/choose-place');
  }
}

/// ============================================================================
/// 1. SliverAppBar Content (Greeting + Actions + Location Pill)
/// ============================================================================

class _SliverAppBarContent extends StatelessWidget {
  /// Tinggi total header: 12 (atas) + 42 (greeting) + 8 + 44 (pill) + 8 (bawah).
  static const double height = 116;

  final String greeting;
  final String displayName;
  final String locationLabel;
  final String initials;
  final VoidCallback onNotificationTap;
  final VoidCallback onThemeTap;
  final VoidCallback onProfileTap;
  final VoidCallback onLocationTap;

  const _SliverAppBarContent({
    required this.greeting,
    required this.displayName,
    required this.locationLabel,
    required this.initials,
    required this.onNotificationTap,
    required this.onThemeTap,
    required this.onProfileTap,
    required this.onLocationTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Greeting + Actions Row
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppTheme.dividerOf(context)),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.asset(
                    'assets/icons/app_logo_mark.png',
                    fit: BoxFit.contain,
                    semanticLabel: 'Logo Bersihin',
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      greeting,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontSize: 12,
                        height: 16 / 12,
                        fontWeight: FontWeight.w400,
                        color: AppTheme.textSecondaryOf(context)
                            .withValues(alpha: 0.75),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      displayName,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontSize: 18,
                        height: 24 / 18,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimaryOf(context),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              _IconButton(
                icon: Icons.notifications_outlined,
                onTap: onNotificationTap,
                tooltip: 'Notifikasi',
                badge: true,
              ),
              const SizedBox(width: 4),
              _IconButton(
                icon: isDark
                    ? Icons.light_mode_outlined
                    : Icons.dark_mode_outlined,
                onTap: onThemeTap,
                tooltip: 'Ubah tema',
              ),
              const SizedBox(width: 4),
              _AvatarButton(initials: initials, onTap: onProfileTap),
            ],
          ),

          const SizedBox(height: 8),

          // Location Pill
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onLocationTap,
              borderRadius: BorderRadius.circular(999),
              child: Ink(
                height: 44,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: AppTheme.cardOf(context),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: AppTheme.dividerOf(context)),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.location_on_outlined,
                      color: AppTheme.primaryOf(context),
                      size: 22,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        locationLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontSize: 14,
                          height: 20 / 14,
                          fontWeight: FontWeight.w400,
                          color: AppTheme.textPrimaryOf(context),
                        ),
                      ),
                    ),
                    Icon(
                      Icons.keyboard_arrow_down,
                      color: AppTheme.textSecondaryOf(context),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _IconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final String tooltip;
  final bool badge;

  const _IconButton({
    required this.icon,
    required this.onTap,
    required this.tooltip,
    this.badge = false,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(999),
          child: Ink(
            width: 40,
            height: 40,
            decoration: const BoxDecoration(shape: BoxShape.circle),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Icon(
                  icon,
                  color: AppTheme.textPrimaryOf(context),
                  size: 24,
                ),
                if (badge)
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: Theme.of(context).brightness == Brightness.dark
                            ? const Color(0xFFEF9A9A)
                            : AppTheme.errorRed,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AvatarButton extends StatelessWidget {
  final String initials;
  final VoidCallback onTap;

  const _AvatarButton({required this.initials, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Material(
      color: AppTheme.primaryOf(context),
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          width: 36,
          height: 36,
          child: Center(
            child: Text(
              initials,
              style: theme.textTheme.labelMedium?.copyWith(
                fontSize: 12,
                height: 16 / 12,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.6,
                color: isDark ? const Color(0xFF0B1F0E) : Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// ============================================================================
/// 2. Hero Promo Banner
/// ============================================================================

class _HeroPromoBanner extends StatelessWidget {
  final VoidCallback onTap;

  const _HeroPromoBanner({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Ink(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: const LinearGradient(
                colors: [
                  AppTheme.primaryGreen,
                  AppTheme.primaryGreenDark,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Stack(
                clipBehavior: Clip.hardEdge,
                children: [
                  // Decorative circles
                  Positioned(
                    top: -32,
                    right: -24,
                    child: Container(
                      width: 144,
                      height: 144,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: 0.15),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: -40,
                    right: 56,
                    child: Container(
                      width: 112,
                      height: 112,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: 0.10),
                      ),
                    ),
                  ),
                  // Content — non-positioned child menentukan tinggi Stack.
                  Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryGreenDark,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            'PROMO KHUSUS',
                            style: theme.textTheme.labelSmall?.copyWith(
                              fontSize: 10,
                              height: 14 / 10,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.6,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Rumah Bersih,\nPikiran Tenang.',
                          style: theme.textTheme.displaySmall?.copyWith(
                            fontSize: 24,
                            height: 29 / 24,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.25,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Hemat hingga 20% untuk pesanan pertamamu.',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontSize: 14,
                            height: 20 / 14,
                            fontWeight: FontWeight.w400,
                            color: Colors.white.withValues(alpha: 0.9),
                          ),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: onTap,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: AppTheme.primaryGreenDark,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 12,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(999),
                            ),
                            elevation: 0,
                          ),
                          child: Text(
                            'Pesan Sekarang',
                            style: theme.textTheme.labelLarge?.copyWith(
                              fontSize: 14,
                              height: 20 / 14,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.primaryGreenDark,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// ============================================================================
/// 3. Promo Carousel (Horizontal)
/// ============================================================================

class _PromoCarousel extends ConsumerStatefulWidget {
  final List<Promo> promos;
  final ValueChanged<Promo> onSelectPromo;

  const _PromoCarousel({
    required this.promos,
    required this.onSelectPromo,
  });

  @override
  ConsumerState<_PromoCarousel> createState() => _PromoCarouselState();
}

class _PromoCarouselState extends ConsumerState<_PromoCarousel> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section Header
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Promo Aktif',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontSize: 16,
                    height: 22 / 16,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimaryOf(context),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              TextButton(
                onPressed: () => context.push('/promo'),
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  'Lihat Semua',
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontSize: 14,
                    height: 20 / 14,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.primaryOf(context),
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 12),

        // Horizontal Carousel
        SizedBox(
          height: 120,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            scrollDirection: Axis.horizontal,
            itemCount: widget.promos.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final promo = widget.promos[index];
              final isSelected = index == _selectedIndex;
              return _PromoCarouselItem(
                promo: promo,
                isSelected: isSelected,
                onTap: () {
                  setState(() => _selectedIndex = index);
                  widget.onSelectPromo(promo);
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

class _PromoCarouselItem extends StatelessWidget {
  final Promo promo;
  final bool isSelected;
  final VoidCallback onTap;

  const _PromoCarouselItem({
    required this.promo,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primary = AppTheme.primaryOf(context);

    final badgeLabel = promo.discountPercent > 0
        ? '-${promo.discountPercent}%'
        : '-${formatCurrencyWithK(promo.flatDiscount)}';

    final badgeColor = promo.discountPercent > 0
        ? AppTheme.accentOrange
        : primary.withValues(alpha: isDark ? 0.20 : 0.15);

    final badgeTextColor =
        promo.discountPercent > 0 ? Colors.white : primary;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      transform: isSelected
          ? Matrix4.diagonal3Values(1.01, 1.01, 1)
          : Matrix4.identity(),
      transformAlignment: Alignment.center,
      width: MediaQuery.sizeOf(context).width * 0.85,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(_kCardRadius),
          child: Ink(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.cardOf(context),
              borderRadius: BorderRadius.circular(_kCardRadius),
              border: Border.all(
                color: isSelected ? primary : AppTheme.dividerOf(context),
                width: isSelected ? 2 : 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        promo.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontSize: 14,
                          height: 20 / 14,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textPrimaryOf(context),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: badgeColor,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        badgeLabel,
                        style: theme.textTheme.labelSmall?.copyWith(
                          fontSize: 10,
                          height: 14 / 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.6,
                          color: badgeTextColor,
                        ),
                      ),
                    ),
                  ],
                ),
                Text(
                  promo.description,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontSize: 12,
                    height: 16 / 12,
                    fontWeight: FontWeight.w400,
                    color: AppTheme.textSecondaryOf(context),
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.backgroundOf(context),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: AppTheme.dividerOf(context),
                        ),
                      ),
                      child: Text(
                        promo.id.toUpperCase(),
                        style: theme.textTheme.labelSmall?.copyWith(
                          fontSize: 10,
                          height: 14 / 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.6,
                          color: AppTheme.textPrimaryOf(context),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        'Min. ${formatCurrencyWithK(promo.minOrder)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.right,
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontSize: 12,
                          height: 16 / 12,
                          fontWeight: FontWeight.w400,
                          color: AppTheme.textSecondaryOf(context),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// ============================================================================
/// 4. Service Grid (2-Col)
/// ============================================================================

class _ServiceGrid extends StatelessWidget {
  final List<Service> services;
  final ValueChanged<Service> onTap;

  const _ServiceGrid({
    required this.services,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section Header
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Layanan Populer',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontSize: 16,
                    height: 22 / 16,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimaryOf(context),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              TextButton(
                onPressed: () => context.push('/services'),
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  'Semua',
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontSize: 14,
                    height: 20 / 14,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.primaryOf(context),
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 12),

        // Grid — tinggi sel dihitung dari lebar item agar tidak overflow.
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final itemWidth =
                  (constraints.maxWidth - _kGridSpacing) / 2;
              // Border 1 + padding 12 di tiap sisi.
              const inset = 12.0 + 1.0;
              final iconHeight = (itemWidth - inset * 2) * 3 / 4;
              // Tinggi blok teks: nama (20) + 4 + harga (20) + 4 + rating (16).
              const textBlockHeight = 64.0;
              final itemHeight =
                  inset * 2 + iconHeight + 8 + textBlockHeight;

              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: EdgeInsets.zero,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: _kGridSpacing,
                  mainAxisSpacing: _kGridSpacing,
                  mainAxisExtent: itemHeight,
                ),
                itemCount: services.length,
                itemBuilder: (context, index) {
                  final service = services[index];
                  return _ServiceGridItem(
                    service: service,
                    onTap: () => onTap(service),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

class _ServiceGridItem extends StatelessWidget {
  final Service service;
  final VoidCallback onTap;

  const _ServiceGridItem({
    required this.service,
    required this.onTap,
  });

  IconData _getServiceIcon(String iconPath) {
    switch (iconPath) {
      case 'assets/icons/general_cleaning.svg':
        return Icons.cleaning_services;
      case 'assets/icons/deep_cleaning.svg':
        return Icons.auto_awesome;
      case 'assets/icons/bathroom_kitchen.svg':
        return Icons.bathtub;
      case 'assets/icons/ac_cleaning.svg':
        return Icons.ac_unit;
      default:
        return Icons.cleaning_services;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primary = AppTheme.primaryOf(context);
    final icon = _getServiceIcon(service.iconPath);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(_kCardRadius),
        child: Ink(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppTheme.cardOf(context),
            borderRadius: BorderRadius.circular(_kCardRadius),
            border: Border.all(color: AppTheme.dividerOf(context)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Icon Area
              AspectRatio(
                aspectRatio: 4 / 3,
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    gradient: LinearGradient(
                      colors: [
                        primary.withValues(alpha: isDark ? 0.15 : 0.10),
                        primary.withValues(alpha: isDark ? 0.25 : 0.20),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: Center(
                    child: Icon(
                      icon,
                      color: primary,
                      size: 32,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 8),

              // Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      service.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontSize: 14,
                        height: 20 / 14,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textPrimaryOf(context),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Mulai ${formatCurrency(service.basePrice)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontSize: 14,
                        height: 20 / 14,
                        fontWeight: FontWeight.w600,
                        color: primary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(
                          Icons.star,
                          color: AppTheme.accentOrange,
                          size: 16,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '4.9',
                          style: theme.textTheme.labelMedium?.copyWith(
                            fontSize: 12,
                            height: 16 / 12,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.textPrimaryOf(context),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '·',
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontSize: 12,
                            height: 16 / 12,
                            fontWeight: FontWeight.w400,
                            color: AppTheme.textSecondaryOf(context),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            service.estimatedDuration,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontSize: 12,
                              height: 16 / 12,
                              fontWeight: FontWeight.w400,
                              color: AppTheme.textSecondaryOf(context),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// ============================================================================
/// 5. Quick Actions (3 Item Horizontal)
/// ============================================================================

class _QuickActions extends StatelessWidget {
  const _QuickActions();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primary = AppTheme.primaryOf(context);

    final actions = [
      _QuickAction(
        icon: Icons.bolt,
        iconBgColor: primary.withValues(alpha: isDark ? 0.20 : 0.15),
        iconColor: primary,
        label: 'Pesan\nCepat',
        onTap: () => context.push('/choose-place'),
      ),
      _QuickAction(
        icon: Icons.receipt_long,
        iconBgColor: AppTheme.accentOrange.withValues(alpha: 0.15),
        iconColor: AppTheme.accentOrange,
        label: 'Pesanan\nSaya',
        onTap: () => context.push('/bookings'),
      ),
      _QuickAction(
        icon: Icons.support_agent,
        iconBgColor: AppTheme.infoBlue.withValues(alpha: 0.15),
        iconColor: AppTheme.infoBlue,
        label: 'Bantuan\n24/7',
        onTap: () => context.push('/settings/help-support'),
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            'Akses Cepat',
            style: theme.textTheme.titleLarge?.copyWith(
              fontSize: 16,
              height: 22 / 16,
              fontWeight: FontWeight.w700,
              color: AppTheme.textPrimaryOf(context),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              for (var i = 0; i < actions.length; i++) ...[
                if (i > 0) const SizedBox(width: _kGridSpacing),
                Expanded(child: actions[i]),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final Color iconBgColor;
  final Color iconColor;
  final String label;
  final VoidCallback onTap;

  const _QuickAction({
    required this.icon,
    required this.iconBgColor,
    required this.iconColor,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(_kCardRadius),
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
          decoration: BoxDecoration(
            color: AppTheme.cardOf(context),
            borderRadius: BorderRadius.circular(_kCardRadius),
            border: Border.all(color: AppTheme.dividerOf(context)),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: iconBgColor,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Icon(
                    icon,
                    color: iconColor,
                    size: 24,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelMedium?.copyWith(
                  fontSize: 12,
                  height: 16 / 12,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textPrimaryOf(context),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// ============================================================================
/// 6. Active Booking Card
/// ============================================================================

class _ActiveBookingCard extends StatelessWidget {
  final Booking booking;
  final VoidCallback onTrack;

  const _ActiveBookingCard({
    required this.booking,
    required this.onTrack,
  });

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year.toString().substring(2);
    return '$day/$month/$year';
  }

  String _formatTime(DateTime date) {
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  String _statusLabel() {
    return booking.status.when(
      confirmed: () => 'Menunggu Konfirmasi',
      cleanerOnWay: (etaMinutes) => 'Dalam Perjalanan · $etaMinutes mnt',
      inProgress: (estimatedDuration) =>
          'Sedang Dikerjakan · $estimatedDuration',
      completed: () => 'Selesai',
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primary = AppTheme.primaryOf(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Pesanan Aktif',
            style: theme.textTheme.titleLarge?.copyWith(
              fontSize: 16,
              height: 22 / 16,
              fontWeight: FontWeight.w700,
              color: AppTheme.textPrimaryOf(context),
            ),
          ),
          const SizedBox(height: 12),
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTrack,
              borderRadius: BorderRadius.circular(_kCardRadius),
              child: Ink(
                decoration: BoxDecoration(
                  color: AppTheme.cardOf(context),
                  borderRadius: BorderRadius.circular(_kCardRadius),
                  border: Border.all(color: AppTheme.dividerOf(context)),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(_kCardRadius - 1),
                  child: Stack(
                    children: [
                      // Content — non-positioned child menentukan tinggi Stack.
                      Padding(
                        padding: const EdgeInsets.fromLTRB(22, 16, 16, 16),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isDark
                                          ? AppTheme.darkPrimaryGreen
                                              .withValues(alpha: 0.20)
                                          : const Color(0xFFF1F5EB),
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      _statusLabel(),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: theme.textTheme.labelSmall
                                          ?.copyWith(
                                        fontSize: 10,
                                        height: 14 / 10,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 0.6,
                                        color: isDark
                                            ? AppTheme.darkPrimaryGreen
                                            : AppTheme.primaryGreenDark,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    booking.serviceName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.titleMedium
                                        ?.copyWith(
                                      fontSize: 14,
                                      height: 20 / 14,
                                      fontWeight: FontWeight.w600,
                                      color: AppTheme.textPrimaryOf(context),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${_formatDate(booking.scheduledAt)} · ${_formatTime(booking.scheduledAt)}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      fontSize: 12,
                                      height: 16 / 12,
                                      fontWeight: FontWeight.w400,
                                      color: AppTheme.textSecondaryOf(context),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            FilledButton(
                              onPressed: onTrack,
                              style: FilledButton.styleFrom(
                                backgroundColor: AppTheme.primaryGreen,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 8,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                minimumSize: const Size(0, 36),
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              child: Text(
                                'Lacak',
                                style: theme.textTheme.labelMedium?.copyWith(
                                  fontSize: 12,
                                  height: 16 / 12,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Accent bar
                      Positioned(
                        top: 0,
                        bottom: 0,
                        left: 0,
                        child: Container(
                          width: 6,
                          color: primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// ============================================================================
/// Floating Action Button
/// ============================================================================

class _FloatingActionButton extends StatelessWidget {
  final VoidCallback onPressed;

  const _FloatingActionButton({required this.onPressed});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(_kCardRadius),
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: AppTheme.primaryGreen,
            borderRadius: BorderRadius.circular(_kCardRadius),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.15),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.add,
                color: Colors.white,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                'Pesan Baru',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontSize: 14,
                  height: 20 / 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
