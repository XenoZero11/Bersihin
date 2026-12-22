import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/haptics.dart';
import '../../widgets/app_bottom_nav_bar.dart';
import '../../../../core/utils/currency.dart';
import '../../../../domain/models/index.dart';
import '../../../../domain/providers/booking_provider.dart';

class CheckoutScreen extends ConsumerWidget {
  const CheckoutScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final bookingFlow = ref.watch(bookingFlowProvider);
    final notifier = ref.watch(bookingFlowProvider.notifier);

    if (!notifier.canOpenCheckout) {
      return Scaffold(
        appBar: AppBar(title: const Text('Ringkasan Pesanan')),
        body: const Center(
          child: Text('Lengkapi semua langkah sebelumnya terlebih dahulu'),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppTheme.backgroundOf(context),
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          onPressed: () => context.canPop() ? context.pop() : context.go('/'),
        ),
        title: Text('Ringkasan Pesanan', style: theme.textTheme.titleLarge),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Booking summary card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.cardOf(context),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.dividerOf(context)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: AppTheme.primaryGreen.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        _getServiceIcon(bookingFlow.selectedService!.id),
                        color: AppTheme.primaryGreen,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            bookingFlow.selectedService!.name,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            '${bookingFlow.selectedPlaceType!.displayName} · ${bookingFlow.selectedPlaceSize}',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: AppTheme.textSecondaryOf(context),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Icon(Icons.calendar_today_outlined, size: 16, color: AppTheme.textSecondaryOf(context)),
                    const SizedBox(width: 8),
                    Text(
                      _formatDateTime(bookingFlow.selectedDate!, bookingFlow.selectedTimeSlot!),
                      style: theme.textTheme.bodyMedium?.copyWith(color: AppTheme.textSecondaryOf(context)),
                    ),
                  ],
                ),
                if (bookingFlow.accessNotes?.isNotEmpty ?? false) ...[
                  const SizedBox(height: 8),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.note_outlined, size: 16, color: AppTheme.textSecondaryOf(context)),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          bookingFlow.accessNotes ?? '',
                          style: theme.textTheme.bodyMedium?.copyWith(color: AppTheme.textSecondaryOf(context)),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Promo code
          Text(
            'Kode promo',
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: TextEditingController(text: bookingFlow.promoCode),
                  onChanged: notifier.setPromoCode,
                  decoration: InputDecoration(
                    hintText: 'Masukkan kode promo',
                    hintStyle: theme.textTheme.bodyMedium?.copyWith(color: AppTheme.textSecondaryOf(context)),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: AppTheme.dividerOf(context)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: AppTheme.primaryGreen, width: 2),
                    ),
                    filled: true,
                    fillColor: AppTheme.cardOf(context),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              OutlinedButton(
                onPressed: () {
                  // Apply promo logic here
                },
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  side: BorderSide(color: AppTheme.primaryGreen),
                ),
                child: Text(
                  'Terapkan',
                  style: theme.textTheme.labelLarge?.copyWith(color: AppTheme.primaryGreen),
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Price breakdown
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.cardOf(context),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.dividerOf(context)),
            ),
            child: Column(
              children: [
                _PriceRow(
                  label: 'Layanan kebersihan',
                  value: formatCurrency(notifier.basePrice),
                ),
                if (notifier.addonsPrice > 0) ...[
                  const SizedBox(height: 8),
                  _PriceRow(
                    label: 'Tambahan',
                    value: formatCurrency(notifier.addonsPrice),
                    isPositive: true,
                  ),
                ],
                if (notifier.discount > 0) ...[
                  const SizedBox(height: 8),
                  _PriceRow(
                    label: 'Diskon (${bookingFlow.promoCode})',
                    value: '-${formatCurrency(notifier.discount)}',
                    isPositive: false,
                  ),
                ],
                const SizedBox(height: 12),
                Divider(color: AppTheme.dividerOf(context)),
                const SizedBox(height: 12),
                _PriceRow(
                  label: 'Biaya platform',
                  value: formatCurrency(notifier.platformFee),
                ),
                const SizedBox(height: 12),
                Divider(color: AppTheme.dividerOf(context), thickness: 2),
                const SizedBox(height: 12),
                _PriceRow(
                  label: 'Total',
                  value: formatCurrency(notifier.totalPrice),
                  isTotal: true,
                ),
              ],
            ),
          ),

          const SizedBox(height: 32),

          // Continue to payment
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: notifier.isReadyToPay
                  ? () {
                      Haptics.medium();
                      context.push('/payment');
                    }
                  : null,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: Text(
                'Lanjut ke pembayaran · ${formatCurrency(notifier.totalPrice)}',
                style: theme.textTheme.labelLarge?.copyWith(fontSize: 16),
              ),
            ),
          ),

          const SizedBox(height: 24),
        ],
      ),
      bottomNavigationBar: AppBottomNavBar(currentIndex: 0),
    );
  }

  String _formatDateTime(DateTime date, TimeSlot slot) {
    final weekdays = ['Minggu', 'Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu'];
    final months = [
      'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
      'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
    ];
    return '${weekdays[date.weekday % 7]}, ${date.day} ${months[date.month - 1]} · ${slot.displayTime}';
  }

  IconData _getServiceIcon(String id) {
    switch (id) {
      case 'general_cleaning':
        return Icons.cleaning_services_outlined;
      case 'deep_cleaning':
        return Icons.cleaning_services;
      case 'bathroom_kitchen':
        return Icons.bathtub_outlined;
      case 'ac_cleaning':
        return Icons.ac_unit_outlined;
      default:
        return Icons.cleaning_services_outlined;
    }
  }
}

class _PriceRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isPositive;
  final bool isTotal;

  const _PriceRow({
    required this.label,
    required this.value,
    this.isPositive = false,
    this.isTotal = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: theme.textTheme.bodyLarge?.copyWith(
            fontWeight: isTotal ? FontWeight.w600 : FontWeight.w400,
            color: isTotal ? null : AppTheme.textSecondaryOf(context),
          ),
        ),
        Text(
          value,
          style: theme.textTheme.bodyLarge?.copyWith(
            fontWeight: isTotal ? FontWeight.w700 : FontWeight.w600,
            color: isPositive ? AppTheme.primaryGreen : (isTotal ? null : AppTheme.textSecondaryOf(context)),
            fontSize: isTotal ? 18 : null,
          ),
        ),
      ],
    );
  }
}
