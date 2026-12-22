import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/haptics.dart';
import '../../../../core/utils/currency.dart';
import '../../../../domain/models/index.dart';
import '../../../../domain/providers/booking_provider.dart';
import '../../widgets/app_bottom_nav_bar.dart';

class ServicesScreen extends ConsumerWidget {
  const ServicesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final bookingFlow = ref.watch(bookingFlowProvider);
    final notifier = ref.read(bookingFlowProvider.notifier);

    return Scaffold(
      backgroundColor: AppTheme.backgroundOf(context),
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          onPressed: () => context.canPop() ? context.pop() : context.go('/'),
        ),
        title: Text('Pilih Layanan', style: theme.textTheme.titleLarge),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Apa yang perlu dibersihkan?',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Pilih layanan sesuai kebutuhanmu',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: AppTheme.textSecondaryOf(context),
            ),
          ),
          const SizedBox(height: 24),

          ...kServices.map((service) => _ServiceTile(
                service: service,
                isSelected: bookingFlow.selectedService?.id == service.id,
                onTap: () {
                  Haptics.tap();
                  notifier.selectService(service);
                  context.push('/customize');
                },
              )),

          const SizedBox(height: 24),
        ],
      ),
      bottomNavigationBar: AppBottomNavBar(currentIndex: 0),
    );
  }
}

class _ServiceTile extends StatelessWidget {
  final Service service;
  final bool isSelected;
  final VoidCallback onTap;

  const _ServiceTile({
    required this.service,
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
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppTheme.primaryGreen.withValues(alpha: 0.1)
                      : AppTheme.backgroundOf(context),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  _getServiceIcon(service.id),
                  color:
                      isSelected ? AppTheme.primaryGreen : AppTheme.textSecondaryOf(context),
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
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
                    const SizedBox(height: 4),
                    Text(
                      service.description,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: AppTheme.textSecondaryOf(context),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'mulai ${formatCurrencyWithK(service.basePrice)}',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppTheme.primaryGreen,
                      ),
                    ),
                  ],
                ),
              ),
              if (isSelected)
                Icon(Icons.check_circle,
                    color: AppTheme.primaryGreen, size: 24)
              else
                Icon(Icons.radio_button_unchecked,
                    color: AppTheme.textSecondaryOf(context), size: 24),
            ],
          ),
        ),
      ),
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
