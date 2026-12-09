import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../domain/models/address.dart';
import '../../../domain/providers/address_provider.dart';
import '../../widgets/empty_state.dart';

/// Daftar alamat tersimpan: tambah, ubah, hapus, dan jadikan utama.
class AddressListScreen extends ConsumerWidget {
  const AddressListScreen({super.key});

  static const routeName = '/addresses';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final addressesAsync = ref.watch(addressListProvider);

    return Scaffold(
      backgroundColor: AppTheme.backgroundOf(context),
      appBar: AppBar(
        backgroundColor: AppTheme.cardOf(context),
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          onPressed: () => context.canPop() ? context.pop() : context.go('/'),
        ),
        title: const Text('Alamat Saya'),
      ),
      body: addressesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => EmptyState(
          icon: Icons.cloud_off,
          title: 'Gagal memuat alamat',
          message: 'Terjadi kesalahan saat membaca alamat tersimpan. '
              'Silakan coba lagi.',
          actionLabel: 'Coba lagi',
          onAction: () => ref.read(addressListProvider.notifier).refresh(),
        ),
        data: (addresses) {
          if (addresses.isEmpty) {
            return EmptyState(
              icon: Icons.location_off_outlined,
              title: 'Belum ada alamat',
              message: 'Tambahkan alamat rumah atau kantor supaya pesanan '
                  'berikutnya lebih cepat.',
              actionLabel: 'Tambah Alamat',
              onAction: () => _openPicker(context),
            );
          }

          return RefreshIndicator(
            onRefresh: () => ref.read(addressListProvider.notifier).refresh(),
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
              itemCount: addresses.length + 1,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                if (index == 0) {
                  return _AddAddressCard(onTap: () => _openPicker(context));
                }
                final address = addresses[index - 1];
                return _AddressCard(
                  address: address,
                  onEdit: () => _openPicker(context, address),
                  onDelete: () => _confirmDelete(context, ref, address),
                  onSetDefault: () => ref
                      .read(addressListProvider.notifier)
                      .setDefault(address.id),
                );
              },
            ),
          );
        },
      ),
    );
  }

  void _openPicker(BuildContext context, [Address? address]) {
    context.push('/address-picker', extra: address);
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    Address address,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus alamat?'),
        content: Text(
          'Alamat "${address.label}" akan dihapus dari daftar tersimpan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppTheme.errorRed,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await ref.read(addressListProvider.notifier).remove(address.id);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Alamat berhasil dihapus')),
        );
      }
    }
  }
}

class _AddAddressCard extends StatelessWidget {
  const _AddAddressCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.cardOf(context),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppTheme.primaryOf(context).withValues(alpha: 0.4),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppTheme.primaryOf(context).withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.add_location_alt_outlined,
                color: AppTheme.primaryOf(context),
                size: 22,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Tambah Alamat Baru',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppTheme.primaryOf(context),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Cari alamat atau pakai lokasi saat ini',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppTheme.textSecondaryOf(context),
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right,
              color: AppTheme.textSecondaryOf(context),
            ),
          ],
        ),
      ),
    );
  }
}

class _AddressCard extends StatelessWidget {
  const _AddressCard({
    required this.address,
    required this.onEdit,
    required this.onDelete,
    required this.onSetDefault,
  });

  final Address address;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onSetDefault;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
      decoration: BoxDecoration(
        color: AppTheme.cardOf(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: address.isDefault
              ? AppTheme.primaryOf(context)
              : AppTheme.dividerOf(context),
          width: address.isDefault ? 1.5 : 1,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppTheme.primaryOf(context).withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              _iconFor(address.resolvedLabelType),
              color: AppTheme.primaryOf(context),
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      address.label,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                    if (address.isDefault) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryOf(context)
                              .withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          'Utama',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: AppTheme.primaryOf(context),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  address.fullAddress,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppTheme.textSecondaryOf(context),
                    height: 1.4,
                  ),
                ),
                if (address.notes.trim().isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.sticky_note_2_outlined,
                        size: 14,
                        color: AppTheme.textSecondaryOf(context),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          address.notes,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: AppTheme.textSecondaryOf(context),
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
                if (!address.isDefault) ...[
                  const SizedBox(height: 6),
                  GestureDetector(
                    onTap: onSetDefault,
                    child: Text(
                      'Jadikan alamat utama',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: AppTheme.primaryOf(context),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          PopupMenuButton<String>(
            icon: Icon(
              Icons.more_vert,
              color: AppTheme.textSecondaryOf(context),
              size: 20,
            ),
            onSelected: (value) {
              if (value == 'edit') onEdit();
              if (value == 'delete') onDelete();
            },
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: 'edit',
                child: Row(
                  children: [
                    Icon(Icons.edit_outlined, size: 18),
                    SizedBox(width: 8),
                    Text('Ubah alamat'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(Icons.delete_outline, size: 18),
                    SizedBox(width: 8),
                    Text('Hapus alamat'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  IconData _iconFor(AddressLabelType type) {
    switch (type) {
      case AddressLabelType.home:
        return Icons.home_outlined;
      case AddressLabelType.office:
        return Icons.work_outline;
      case AddressLabelType.custom:
        return Icons.place_outlined;
    }
  }
}
