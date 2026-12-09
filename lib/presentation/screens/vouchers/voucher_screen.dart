import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/currency.dart';
import '../../../data/repositories/voucher_repository.dart';
import '../../../domain/models/voucher.dart';
import '../../../domain/providers/booking_provider.dart';
import '../../widgets/empty_state.dart';

/// Daftar voucher yang bisa dipakai pada transaksi berjalan.
///
/// Harga acuan diambil dari [bookingFlowProvider] supaya voucher dengan minimal
/// transaksi tetap bisa ditampilkan dengan keterangan "min. belanja".
final availableVouchersProvider = FutureProvider.autoDispose<List<Voucher>>((ref) async {
  final flow = ref.watch(bookingFlowProvider);
  final notifier = ref.read(bookingFlowProvider.notifier);
  final repository = ref.watch(voucherRepositoryProvider);
  return repository.fetchAvailable(
    subtotal: notifier.basePrice + notifier.addonsPrice,
    serviceId: flow.selectedService?.id,
  );
});

class VoucherScreen extends ConsumerWidget {
  const VoucherScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final flow = ref.watch(bookingFlowProvider);
    final subtotal = ref.read(bookingFlowProvider.notifier).basePrice +
        ref.read(bookingFlowProvider.notifier).addonsPrice;
    final vouchersAsync = ref.watch(availableVouchersProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Voucher Saya'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.canPop() ? context.pop() : context.go('/'),
        ),
      ),
      body: vouchersAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => EmptyState(
          icon: Icons.wifi_off_rounded,
          title: 'Gagal memuat voucher',
          message: 'Periksa koneksi internet lalu coba lagi.',
          actionLabel: 'Coba lagi',
          onAction: () => ref.invalidate(availableVouchersProvider),
        ),
        data: (vouchers) {
          if (vouchers.isEmpty) {
            return EmptyState(
              icon: Icons.card_giftcard_outlined,
              title: 'Belum ada voucher',
              message: 'Voucher baru muncul di sini saat ada promo dari BersihIn.',
              actionLabel: 'Kembali',
              onAction: () => context.canPop() ? context.pop() : context.go('/'),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
            itemCount: vouchers.length + 1,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              if (index == 0) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    'Pakai kode voucher di halaman pembayaran. '
                    'Total transaksi saat ini ${formatCurrency(subtotal)}.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppTheme.textSecondaryOf(context),
                        ),
                  ),
                );
              }
              final voucher = vouchers[index - 1];
              return _VoucherCard(
                voucher: voucher,
                subtotal: subtotal,
                isApplied: flow.promoCode == voucher.code,
                serviceId: flow.selectedService?.id,
                onApply: () => _applyVoucher(context, ref, voucher, subtotal),
              );
            },
          );
        },
      ),
    );
  }

  void _applyVoucher(
    BuildContext context,
    WidgetRef ref,
    Voucher voucher,
    int subtotal,
  ) {
    final flow = ref.read(bookingFlowProvider);
    final discount = voucher.discountFor(
      subtotal,
      serviceId: flow.selectedService?.id,
    );

    ref.read(bookingFlowProvider.notifier).applyPromoDiscount(
          discount,
          code: voucher.code,
          message: discount > 0
              ? 'Voucher "${voucher.code}" dipakai. Kamu hemat '
                  '${formatCurrency(discount)}.'
              : 'Minimal belanja ${formatCurrency(voucher.minOrder)} untuk '
                  'memakai voucher ini.',
        );

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            discount > 0
                ? 'Voucher ${voucher.code} berhasil dipakai.'
                : 'Belanja minimal ${formatCurrency(voucher.minOrder)} belum terpenuhi.',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );

    if (discount > 0 && context.canPop()) context.pop();
  }
}

class _VoucherCard extends StatelessWidget {
  const _VoucherCard({
    required this.voucher,
    required this.subtotal,
    required this.isApplied,
    required this.serviceId,
    required this.onApply,
  });

  final Voucher voucher;
  final int subtotal;
  final bool isApplied;
  final String? serviceId;
  final VoidCallback onApply;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final discount = voucher.discountFor(subtotal, serviceId: serviceId);
    final eligible = discount > 0;
    final minOrderGap = voucher.minOrder - subtotal;

    return Container(
      decoration: BoxDecoration(
        color: AppTheme.cardOf(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isApplied ? AppTheme.primaryGreen : AppTheme.dividerOf(context),
          width: isApplied ? 2 : 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryGreen.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    voucher.discountLabel,
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: AppTheme.primaryGreen,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    voucher.title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textPrimaryOf(context),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              voucher.description,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: AppTheme.textSecondaryOf(context),
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _Chip(
                  icon: Icons.shopping_bag_outlined,
                  label: voucher.minOrder <= 0
                      ? 'Tanpa minimal belanja'
                      : 'Min. ${formatCurrency(voucher.minOrder)}',
                ),
                if (voucher.expiry != null)
                  _Chip(
                    icon: Icons.event_outlined,
                    label: 's/d ${_formatDate(voucher.expiry!)}',
                  ),
                _Chip(
                  icon: Icons.confirmation_number_outlined,
                  label: 'Sisa ${voucher.remainingUses} pemakaian',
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
                        : 'Tambah ${formatCurrency(minOrderGap)} lagi untuk memakai',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: eligible ? AppTheme.successGreen : AppTheme.warningOrange,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: eligible ? onApply : null,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppTheme.primaryGreen,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                  ),
                  child: Text(isApplied ? 'Dipakai' : 'Pakai'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.icon, required this.label});

  final IconData icon;
  final String label;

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
