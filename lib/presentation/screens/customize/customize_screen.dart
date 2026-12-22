import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/haptics.dart';
import '../../widgets/app_bottom_nav_bar.dart';
import '../../../../core/utils/currency.dart';
import '../../../../domain/models/index.dart';
import '../../../../domain/providers/booking_provider.dart';

class CustomizeScreen extends ConsumerWidget {
  const CustomizeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final bookingFlow = ref.watch(bookingFlowProvider);
    final notifier = ref.read(bookingFlowProvider.notifier);

    final service = bookingFlow.selectedService;
    final placeType = bookingFlow.selectedPlaceType;
    final placeSize = bookingFlow.selectedPlaceSize;

    if (service == null || placeType == null || placeSize == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Sesuaikan')),
        body: const Center(
          child: Text('Pilih tempat dan layanan terlebih dahulu'),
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
        title: Text(service.name, style: theme.textTheme.titleLarge),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Service info card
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
                        _getServiceIcon(service.id),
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
                            service.name,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            '${placeType.displayName} · $placeSize',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: AppTheme.textSecondaryOf(context),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      formatCurrencyWithK(notifier.basePrice),
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppTheme.primaryGreen,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  'Biasanya memakan waktu ${service.estimatedDuration}',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppTheme.textSecondaryOf(context),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Size selector
          Text(
            'Pilih ukuran',
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: placeType.options.map((size) {
              final isSelected = placeSize == size;
              return FilterChip(
                label: Text(size, style: theme.textTheme.bodyMedium),
                selected: isSelected,
                onSelected: (_) => notifier.selectPlaceSize(size),
                backgroundColor: AppTheme.cardOf(context),
                selectedColor: AppTheme.primaryGreen.withValues(alpha: 0.1),
                checkmarkColor: AppTheme.primaryGreen,
                side: BorderSide(
                  color: isSelected ? AppTheme.primaryGreen : AppTheme.dividerOf(context),
                ),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              );
            }).toList(),
          ),

          const SizedBox(height: 24),

          // Details
          Text(
            'Detail layanan',
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.check_circle_outline, color: AppTheme.primaryGreen, size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    service.details,
                    style: theme.textTheme.bodyMedium,
                  ),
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
                context.go('/addons');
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
