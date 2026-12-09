import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../data/repositories/payment_repository.dart';

/// Layar hasil pembayaran Midtrans.
///
/// Menerima `extra` dari `PaymentScreen` berupa `Map` dengan kunci:
/// - `outcome`: [PaymentOutcome] (success / pending / failure)
/// - `orderId`: kode pesanan Midtrans
/// - `message`: keterangan opsional untuk ditampilkan
class PaymentResultScreen extends ConsumerWidget {
  const PaymentResultScreen({
    super.key,
    required this.outcome,
    this.orderId,
    this.message,
  });

  final PaymentOutcome outcome;
  final String? orderId;
  final String? message;

  /// Membaca hasil dari `GoRouterState.extra`; aman untuk `extra` kosong.
  factory PaymentResultScreen.fromExtra(Object? extra) {
    if (extra is Map) {
      final rawOutcome = extra['outcome'];
      return PaymentResultScreen(
        outcome: rawOutcome is PaymentOutcome
            ? rawOutcome
            : PaymentOutcome.values.firstWhere(
                (value) => value.name == rawOutcome?.toString(),
                orElse: () => PaymentOutcome.pending,
              ),
        orderId: extra['orderId']?.toString(),
        message: extra['message']?.toString(),
      );
    }
    return const PaymentResultScreen(outcome: PaymentOutcome.pending);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final view = _ResultView.of(outcome);

    return PopScope(
      // Hasil pembayaran tidak boleh ditutup dengan tombol back sistem tanpa
      // kembali ke beranda, supaya pengguna tidak terjebak di alur pembayaran.
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) context.go('/');
      },
      child: Scaffold(
        backgroundColor: AppTheme.backgroundOf(context),
        appBar: AppBar(
          title: const Text(
            'Hasil Pembayaran',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          backgroundColor: AppTheme.cardOf(context),
          elevation: 0,
          automaticallyImplyLeading: false,
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 24),
                _StatusBadge(view: view),
                const SizedBox(height: 20),
                Text(
                  view.title,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimaryOf(context),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  message ?? view.description,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppTheme.textSecondaryOf(context),
                    height: 1.5,
                  ),
                ),
                if (orderId != null && orderId!.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  _OrderIdChip(orderId: orderId!),
                ],
                const Spacer(),
                if (view.showRetry)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: OutlinedButton.icon(
                      onPressed: () => context.pushReplacement('/payment'),
                      icon: const Icon(Icons.refresh, size: 18),
                      label: const Text('Coba lagi'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppTheme.primaryGreen,
                        side: const BorderSide(color: AppTheme.primaryGreen),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ),
                ElevatedButton(
                  onPressed: () => context.go('/bookings'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryGreen,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: Text(
                    view.primaryLabel,
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontSize: 16,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () => context.go('/'),
                  child: Text(
                    'Kembali ke beranda',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: AppTheme.textSecondaryOf(context),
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

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.view});

  final _ResultView view;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 96,
        height: 96,
        decoration: BoxDecoration(
          color: view.color.withValues(alpha: 0.12),
          shape: BoxShape.circle,
        ),
        child: Icon(view.icon, size: 48, color: view.color),
      ),
    );
  }
}

class _OrderIdChip extends StatelessWidget {
  const _OrderIdChip({required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: AppTheme.cardOf(context),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          'Kode pesanan: $orderId',
          style: theme.textTheme.bodySmall?.copyWith(
            color: AppTheme.textSecondaryOf(context),
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ),
    );
  }
}

/// Teks, ikon, dan warna per status pembayaran.
class _ResultView {
  const _ResultView({
    required this.title,
    required this.description,
    required this.primaryLabel,
    required this.icon,
    required this.color,
    this.showRetry = false,
  });

  final String title;
  final String description;
  final String primaryLabel;
  final IconData icon;
  final Color color;
  final bool showRetry;

  static _ResultView of(PaymentOutcome outcome) {
    switch (outcome) {
      case PaymentOutcome.success:
        return const _ResultView(
          title: 'Pembayaran berhasil',
          description:
              'Pesanan Anda sudah terkonfirmasi. Penyedia jasa akan menghubungi '
              'Anda melalui menu Pesan.',
          primaryLabel: 'Lihat pesanan saya',
          icon: Icons.check_circle_outline,
          color: AppTheme.primaryGreen,
        );
      case PaymentOutcome.pending:
        return const _ResultView(
          title: 'Menunggu pembayaran',
          description:
              'Pembayaran belum kami terima. Selesaikan pembayaran sesuai '
              'instruksi sebelum waktu kedaluwarsa, lalu buka kembali halaman '
              'ini untuk memeriksa status.',
          primaryLabel: 'Lihat pesanan saya',
          icon: Icons.schedule,
          color: AppTheme.warningOrange,
          showRetry: true,
        );
      case PaymentOutcome.failure:
        return const _ResultView(
          title: 'Pembayaran gagal',
          description:
              'Transaksi ditolak atau dibatalkan. Tidak ada dana yang ditarik. '
              'Anda dapat mencoba metode pembayaran lain.',
          primaryLabel: 'Lihat pesanan saya',
          icon: Icons.error_outline,
          color: AppTheme.errorRed,
          showRetry: true,
        );
    }
  }
}
