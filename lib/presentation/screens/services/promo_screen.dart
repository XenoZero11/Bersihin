import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/currency.dart';
import '../../../../core/utils/haptics.dart';
import '../../../../domain/models/index.dart';
import '../../../../domain/providers/booking_provider.dart';
import '../../widgets/app_bottom_nav_bar.dart';

class PromoScreen extends ConsumerWidget {
  const PromoScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final bookingFlow = ref.watch(bookingFlowProvider);
    final notifier = ref.read(bookingFlowProvider.notifier);
    final subtotal = notifier.basePrice + notifier.addonsPrice;

    // Tampilkan semua promo aktif; kelayakannya dihitung per promo sehingga
    // pengguna tetap bisa melihat promo yang butuh layanan/minimal tertentu.
    final availablePromos = kPromos.where((promo) {
      if (!promo.isActive) return false;
      if (promo.expiryDate != null &&
          DateTime.now().isAfter(promo.expiryDate!)) {
        return false;
      }
      return true;
    }).toList();

    return Scaffold(
      backgroundColor: AppTheme.backgroundOf(context),
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          onPressed: () => context.canPop() ? context.pop() : context.go('/'),
        ),
        title: Text('Promo Tersedia', style: theme.textTheme.titleLarge),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          Haptics.light();
          await Future<void>.delayed(const Duration(milliseconds: 400));
        },
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          children: [
          Text(
            'Pilih Promo',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Gunakan promo untuk hemat lebih banyak',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: AppTheme.textSecondaryOf(context),
            ),
          ),
          const SizedBox(height: 24),
          if (availablePromos.isEmpty) ...[
            const _EmptyPromoState(
              message: 'Belum ada promo aktif saat ini. Coba lagi nanti.',
            ),
          ] else ...[
            ...availablePromos.map((promo) => _PromoTile(
                  promo: promo,
                  subtotal: subtotal,
                  serviceId: bookingFlow.selectedService?.id,
                  hasService: bookingFlow.selectedService != null,
                  isApplied: bookingFlow.promoCode == promo.id,
                  onTap: () {
                    final discount = calculatePromoDiscount(promo, subtotal,
                        serviceId: bookingFlow.selectedService?.id);
                    final serviceMissing = bookingFlow.selectedService == null;

                    if (discount > 0 || serviceMissing) {
                      // Saat layanan belum dipilih, kode promo tetap disimpan
                      // dan nominalnya dihitung ulang setelah layanan dipilih.
                      notifier.applyPromoDiscount(
                        discount,
                        code: promo.id,
                        message: discount > 0
                            ? 'Promo "${promo.title}" dipakai. Hemat ${formatCurrency(discount)}.'
                            : null,
                      );
                      ScaffoldMessenger.of(context)
                        ..hideCurrentSnackBar()
                        ..showSnackBar(
                          SnackBar(
                            content: Text(
                              discount > 0
                                  ? 'Promo "${promo.title}" dipakai. Hemat ${formatCurrency(discount)}.'
                                  : 'Promo "${promo.title}" dipilih. Pilih layanan agar diskon dihitung.',
                            ),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      if (serviceMissing) {
                        context.go('/services');
                      } else if (context.canPop()) {
                        context.pop();
                      } else {
                        context.go('/customize');
                      }
                    } else {
                      ScaffoldMessenger.of(context)
                        ..hideCurrentSnackBar()
                        ..showSnackBar(
                          SnackBar(
                            content: Text(
                                'Minimal belanja ${formatCurrency(promo.minOrder)} untuk promo ini.'),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                    }
                  },
                )),
          ],
          const SizedBox(height: 24),
          ],
        ),
      ),
      bottomNavigationBar: AppBottomNavBar(currentIndex: 0),
    );
  }
}

class _EmptyPromoState extends StatelessWidget {
  final String message;

  const _EmptyPromoState({required this.message});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.card_giftcard_outlined,
              size: 64,
              color: AppTheme.textSecondaryOf(context),
            ),
            const SizedBox(height: 16),
            Text(
              'Belum Ada Promo',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: AppTheme.textSecondaryOf(context),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: () =>
                  context.canPop() ? context.pop() : context.go('/'),
              child: const Text('Kembali'),
            ),
          ],
        ),
      ),
    );
  }
}

class _PromoTile extends StatelessWidget {
  final Promo promo;
  final int subtotal;
  final String? serviceId;
  final bool hasService;
  final bool isApplied;
  final VoidCallback onTap;

  const _PromoTile({
    required this.promo,
    required this.subtotal,
    required this.serviceId,
    required this.hasService,
    required this.isApplied,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final discount =
        calculatePromoDiscount(promo, subtotal, serviceId: serviceId);
    final eligible = discount > 0;
    // Promo tetap bisa dipilih walau layanan belum dipilih; nominalnya baru
    // dihitung setelah layanan ada.
    final selectable = eligible || !hasService;
    final shortfall = promo.minOrder - subtotal;
    final wrongService = serviceId != null &&
        promo.applicableServiceId != null &&
        promo.applicableServiceId != serviceId;

    final badgeLabel = promo.discountPercent > 0
        ? 'Hemat ${promo.discountPercent}%'
        : 'Hemat ${formatCurrencyWithK(promo.flatDiscount)}';

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: selectable ? onTap : null,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.cardOf(context),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isApplied
                  ? AppTheme.primaryGreen
                  : (eligible
                      ? AppTheme.primaryGreen.withValues(alpha: 0.5)
                      : AppTheme.dividerOf(context)),
              width: isApplied ? 2 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryGreen.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      badgeLabel,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: AppTheme.primaryGreen,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      promo.title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textPrimaryOf(context),
                      ),
                    ),
                  ),
                  if (isApplied)
                    Icon(Icons.check_circle,
                        color: AppTheme.primaryGreen, size: 24)
                  else if (!selectable)
                    Icon(Icons.lock_outline,
                        color: AppTheme.textSecondaryOf(context), size: 24)
                  else
                    Icon(Icons.arrow_forward_ios,
                        color: AppTheme.textSecondaryOf(context), size: 20),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                promo.description,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: AppTheme.textSecondaryOf(context),
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _PromoChip(
                    icon: Icons.shopping_bag_outlined,
                    label: promo.minOrder <= 0
                        ? 'Tanpa minimal belanja'
                        : 'Min. ${formatCurrency(promo.minOrder)}',
                  ),
                  if (promo.expiryDate != null)
                    _PromoChip(
                      icon: Icons.event_outlined,
                      label: 's/d ${_formatDate(promo.expiryDate!)}',
                    ),
                  if (promo.applicableServiceId != null)
                    _PromoChip(
                      icon: Icons.cleaning_services_outlined,
                      label:
                          'Khusus ${_getServiceName(promo.applicableServiceId!)}',
                    ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      eligible
                          ? 'Hemat ${formatCurrency(discount)}'
                          : wrongService
                              ? 'Hanya untuk ${_getServiceName(promo.applicableServiceId!)}'
                              : !hasService
                                  ? 'Pilih layanan dulu untuk memakai promo ini'
                                  : shortfall > 0
                                      ? 'Tambah ${formatCurrency(shortfall)} lagi untuk pakai'
                                      : 'Tidak dapat dipakai untuk pesanan ini',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: eligible
                            ? AppTheme.successGreen
                            : AppTheme.warningOrange,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: selectable ? onTap : null,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppTheme.primaryGreen,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 18, vertical: 10),
                    ),
                    child: Text(isApplied ? 'Dipakai' : 'Pakai Promo'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  String _getServiceName(String id) {
    switch (id) {
      case 'general_cleaning':
        return 'General Cleaning';
      case 'deep_cleaning':
        return 'Deep Cleaning';
      case 'bathroom_kitchen':
        return 'Bathroom & Kitchen';
      case 'ac_cleaning':
        return 'AC Cleaning';
      default:
        return id;
    }
  }
}

class _PromoChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _PromoChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppTheme.backgroundOf(context),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppTheme.textSecondaryOf(context)),
          const SizedBox(width: 6),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppTheme.textSecondaryOf(context),
                ),
          ),
        ],
      ),
    );
  }
}
