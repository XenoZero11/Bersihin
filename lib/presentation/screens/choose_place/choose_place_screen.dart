import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/haptics.dart';
import '../../../../domain/models/index.dart';
import '../../../../domain/providers/booking_provider.dart';

class ChoosePlaceScreen extends ConsumerWidget {
  const ChoosePlaceScreen({super.key});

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
        title: Text('Pilih Tempat', style: theme.textTheme.titleLarge),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Di mana lokasi yang akan dibersihkan?',
            style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Text(
            'Pilih jenis dan ukuran tempat',
            style: theme.textTheme.bodyMedium?.copyWith(color: AppTheme.textSecondaryOf(context)),
          ),
          const SizedBox(height: 24),

          // Place Type Tabs
          ...kPlaceTypes.map((placeType) => _PlaceTypeCard(
                placeType: placeType,
                isSelected: bookingFlow.selectedPlaceType?.id == placeType.id,
                onTap: () {
                  Haptics.tap();
                  notifier.selectPlaceType(placeType);
                },
              )),

          const SizedBox(height: 24),

          // Size selector (only shown when place type selected)
          if (bookingFlow.selectedPlaceType != null) ...[
            Text(
              'Seberapa besar tempatmu?',
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: bookingFlow.selectedPlaceType!.options.map((size) {
                final isSelected = bookingFlow.selectedPlaceSize == size;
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
          ],

          const SizedBox(height: 32),

          // Continue button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              // Tanpa tipe & ukuran tempat, langkah berikutnya (/customize)
              // tidak bisa dirender, jadi tombol ditahan sampai keduanya
              // terpilih. Tombol tetap tampil agar alurnya jelas.
              onPressed: bookingFlow.selectedPlaceType != null &&
                      bookingFlow.selectedPlaceSize != null
                  ? () {
                      Haptics.medium();
                      context.go('/address-picker?pick=1');
                    }
                  : null,
              child: const Text('Lanjut Pilih Alamat'),
            ),
          ),
        ],
      ),
    );
  }
}

class _PlaceTypeCard extends StatelessWidget {
  final PlaceType placeType;
  final bool isSelected;
  final VoidCallback onTap;

  const _PlaceTypeCard({
    required this.placeType,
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
                  _getPlaceIcon(placeType.id),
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
                      placeType.displayName,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      placeType.subtitle,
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

  IconData _getPlaceIcon(String id) {
    switch (id) {
      case 'kos_room':
        return Icons.hotel_outlined;
      case 'apartment':
        return Icons.apartment_outlined;
      case 'house':
        return Icons.house_outlined;
      default:
        return Icons.home_outlined;
    }
  }
}