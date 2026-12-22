import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/haptics.dart';
import '../../widgets/app_bottom_nav_bar.dart';
import '../../../../core/utils/currency.dart';
import '../../../../domain/models/index.dart';
import '../../../../domain/providers/booking_provider.dart';

class AddonsScreen extends ConsumerWidget {
  const AddonsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final bookingFlow = ref.watch(bookingFlowProvider);
    final notifier = ref.watch(bookingFlowProvider.notifier);

    return Scaffold(
      backgroundColor: AppTheme.backgroundOf(context),
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          onPressed: () => context.canPop() ? context.pop() : context.go('/'),
        ),
        title: Text('Tambahan', style: theme.textTheme.titleLarge),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Tambah layanan ekstra',
            style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Text(
            'Layanan tambahan opsional untuk pembersihanmu',
            style: theme.textTheme.bodyMedium?.copyWith(color: AppTheme.textSecondaryOf(context)),
          ),
          const SizedBox(height: 24),

          ...kAddons.map((addon) => _AddonTile(
                addon: addon,
                isSelected: bookingFlow.selectedAddons.contains(addon),
                onTap: () => notifier.toggleAddon(addon),
              )),

          const SizedBox(height: 24),

          // Price summary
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
                  label: 'Layanan utama',
                  value: formatCurrency(notifier.basePrice),
                ),
                if (notifier.addonsPrice > 0) ...[
                  const SizedBox(height: 8),
                  _PriceRow(
                    label: 'Tambahan (${bookingFlow.selectedAddons.length})',
                    value: formatCurrency(notifier.addonsPrice),
                    isPositive: true,
                  ),
                ],
                const SizedBox(height: 12),
                Divider(color: AppTheme.dividerOf(context)),
                const SizedBox(height: 12),
                _PriceRow(
                  label: 'Perkiraan total',
                  value: formatCurrency(notifier.totalPrice),
                  isTotal: true,
                ),
              ],
            ),
          ),

          const SizedBox(height: 32),

          // Continue button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                Haptics.medium();
                context.go('/schedule');
              },
              child: const Text('Lanjut'),
            ),
          ),

          const SizedBox(height: 24),
        ],
      ),
      bottomNavigationBar: AppBottomNavBar(currentIndex: 0),
    );
  }
}

class _AddonTile extends StatelessWidget {
  final Addon addon;
  final bool isSelected;
  final VoidCallback onTap;

  const _AddonTile({
    required this.addon,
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
                  _getAddonIcon(addon.id),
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
                      addon.name,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      addon.description,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: AppTheme.textSecondaryOf(context),
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '+ ${formatCurrency(addon.price)}',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppTheme.primaryGreen,
                    ),
                  ),
                  if (isSelected)
                    Icon(Icons.check_circle, color: AppTheme.primaryGreen, size: 24)
                  else
                    Icon(Icons.radio_button_unchecked, color: AppTheme.textSecondaryOf(context), size: 24),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _getAddonIcon(String id) {
    switch (id) {
      case 'fridge_cleaning':
        return Icons.kitchen_outlined;
      case 'ironing':
        return Icons.iron_outlined;
      case 'eco_supplies':
        return Icons.eco_outlined;
      default:
        return Icons.add_outlined;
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
