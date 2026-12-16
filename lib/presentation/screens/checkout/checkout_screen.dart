import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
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
        appBar: AppBar(title: const Text('Checkout')),
        body: const Center(child: Text('Please complete all previous steps')),
      );
    }

    return Scaffold(
      backgroundColor: AppTheme.backgroundOf(context),
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          onPressed: () => context.canPop() ? context.pop() : context.go('/'),
        ),
        title: Text('Checkout', style: theme.textTheme.titleLarge),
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
            'Promo code',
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
                    hintText: 'Enter promo code',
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
                  'Apply',
                  style: theme.textTheme.labelLarge?.copyWith(color: AppTheme.primaryGreen),
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Payment method
          Text(
            'Payment method',
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),

          ...kPaymentMethods.map((method) => _PaymentMethodTile(
                method: method,
                isSelected: bookingFlow.selectedPaymentMethod?.id == method.id,
                onTap: () => notifier.selectPaymentMethod(method),
              )),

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
                  label: 'Cleaning service',
                  value: formatCurrency(notifier.basePrice),
                ),
                if (notifier.addonsPrice > 0) ...[
                  const SizedBox(height: 8),
                  _PriceRow(
                    label: 'Add-ons',
                    value: formatCurrency(notifier.addonsPrice),
                    isPositive: true,
                  ),
                ],
                if (notifier.discount > 0) ...[
                  const SizedBox(height: 8),
                  _PriceRow(
                    label: 'Discount (${bookingFlow.promoCode})',
                    value: '-${formatCurrency(notifier.discount)}',
                    isPositive: false,
                  ),
                ],
                const SizedBox(height: 12),
                Divider(color: AppTheme.dividerOf(context)),
                const SizedBox(height: 12),
                _PriceRow(
                  label: 'Platform fee',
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
                  ? () => context.push('/payment')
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

IconData _getPaymentIcon(String? iconPath) {
  if (iconPath == null) return Icons.payment_outlined;
  switch (iconPath) {
    case 'gopay':
      return Icons.account_balance_wallet_outlined;
    case 'ovo':
      return Icons.account_balance_outlined;
    case 'dana':
      return Icons.payment_outlined;
    case 'bca':
    case 'mandiri':
    case 'bni':
      return Icons.account_balance_outlined;
    case 'qris':
      return Icons.qr_code_outlined;
    default:
      return Icons.payment_outlined;
  }
}

class _PaymentMethodTile extends StatelessWidget {
  final PaymentMethod method;
  final bool isSelected;
  final VoidCallback onTap;

  const _PaymentMethodTile({
    required this.method,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.cardOf(context),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected ? AppTheme.primaryGreen : AppTheme.dividerOf(context),
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppTheme.primaryGreen.withValues(alpha: 0.1)
                      : AppTheme.backgroundOf(context),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  _getPaymentIcon(method.iconPath),
                  color: isSelected ? AppTheme.primaryGreen : AppTheme.textSecondaryOf(context),
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      method.name,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      method.description,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppTheme.textSecondaryOf(context),
                      ),
                    ),
                  ],
                ),
              ),
              if (isSelected)
                Icon(Icons.check_circle, color: AppTheme.primaryGreen, size: 24)
              else
                Icon(Icons.radio_button_unchecked, color: AppTheme.textSecondaryOf(context), size: 24),
            ],
          ),
        ),
      ),
    );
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
