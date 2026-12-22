import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/haptics.dart';
import '../../../core/utils/currency.dart';
import '../../../data/repositories/payment_repository.dart';
import '../../../data/services/midtrans_service.dart';
import '../../../domain/models/booking.dart';
import '../../../domain/models/payment.dart';
import '../../../domain/providers/booking_provider.dart';

/// Checkout step 8: pick a payment channel and pay through Midtrans Snap.
///
/// Flow:
/// 1. The user picks one of the `kPaymentMethods` runtime channels (e-wallet,
///    VA, QRIS, card).
/// 2. "Bayar sekarang" creates a Snap transaction and stores its token.
/// 3. The redirect URL opens in a WebView (3DS, VA instructions, QRIS, e-wallet
///    hand-off). The QRIS payload is *also* drawn locally with `qr_flutter` so
///    the customer can scan it from another phone.
/// 4. A parallel status poll and the WebView URL watcher both resolve to
///    success/pending/failure and push `/payment/result`.
class PaymentScreen extends ConsumerStatefulWidget {
  const PaymentScreen({super.key});

  @override
  ConsumerState<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends ConsumerState<PaymentScreen> {
  PaymentResponse? _response;
  PaymentMethod? _selected;
  WebViewController? _webController;
  String? _error;
  bool _isCreating = false;
  bool _isWaiting = false;
  bool _openingRedirect = false;
  bool _isFinishing = false; // guard against double navigation

  @override
  void dispose() {
    _webController = null;
    super.dispose();
  }

  Future<void> _createTransaction(PaymentMethod method) async {
    final booking = ref.read(bookingFlowProvider);
    final notifier = ref.read(bookingFlowProvider.notifier);
    final repository = ref.read(paymentRepositoryProvider);

    setState(() {
      _selected = method;
      _error = null;
      _isCreating = true;
      _response = null;
    });

    try {
      final orderId = repository.newOrderId();
      final channels = _channelsFor(method);
      final response = await repository.createPayment(
        orderId: orderId,
        amount: notifier.totalPrice,
        items: _itemsFrom(booking, notifier),
        channels: channels,
      );
      if (!mounted) return;
      setState(() {
        _response = response;
        _isCreating = false;
      });
      _startPolling(response.orderId);
    } on MidtransException catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.message;
        _isCreating = false;
      });
    }
  }

  void _startPolling(String orderId) {
    final repository = ref.read(paymentRepositoryProvider);
    setState(() => _isWaiting = true);
    repository
        .waitForFinalStatus(
      orderId,
      onUpdate: (status) {
        if (!mounted) return;
        if (status.status.isFinal) {
          _finish(orderId, status.status);
        }
      },
    )
        .then((status) {
      if (!mounted) return;
      if (status.status.isFinal) {
        _finish(orderId, status.status);
      } else {
        setState(() => _isWaiting = false);
      }
    })
        .catchError((Object error) {
      if (!mounted) return;
      setState(() {
        _isWaiting = false;
        _error = error is MidtransException
            ? error.message
            : 'Gagal memeriksa status pembayaran.';
      });
    });
  }

  void _finish(String orderId, TransactionStatus status) {
    if (!mounted || _isFinishing) return;
    _isFinishing = true;
    setState(() => _isWaiting = false);
    final outcome = PaymentRepository.outcomeOf(status);
    if (outcome == PaymentOutcome.success) {
      ref.read(bookingFlowProvider.notifier).confirmBooking();
    }
    context.go(
      '/payment/result',
      extra: <String, Object>{
        'outcome': outcome,
        'orderId': orderId,
      },
    );
  }

  Future<void> _openRedirect() async {
    final url = _response?.redirectUrl;
    if (url == null || _openingRedirect) return;
    setState(() => _openingRedirect = true);

    final controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onUrlChange: (change) {
            final current = change.url ?? '';
            // Snap sends the customer back to `finish` / `unfinish` / `error`
            // URLs; catching them here reacts before the poll interval ticks.
            if (current.contains('status_code=200') ||
                current.contains('transaction_status=settlement') ||
                current.contains('/payment/finish')) {
              final orderId = _response?.orderId;
              if (orderId != null) _refetchAndFinish(orderId);
            }
          },
          onWebResourceError: (error) {
            if (!mounted) return;
            setState(() => _error = 'Halaman pembayaran gagal dimuat: ${error.description}');
          },
        ),
      )
      ..loadRequest(Uri.parse(url));

    setState(() {
      _webController = controller;
      _openingRedirect = false;
    });
  }

  Future<void> _refetchAndFinish(String orderId) async {
    final repository = ref.read(paymentRepositoryProvider);
    try {
      final status = await repository.checkStatus(orderId);
      if (!mounted) return;
      if (status.status.isFinal) {
        _finish(orderId, status.status);
      }
    } on MidtransException {
      // The poll loop keeps running; a failed manual check is not fatal.
    }
  }

  static List<PaymentChannel> _channelsFor(PaymentMethod method) {
    // `kPaymentMethods` carries display names ("GoPay", "BCA"), while Snap wants
    // channel codes (`gopay`, `bca`); match case-insensitively and fall back to
    // the whole group when a name does not map to a single Midtrans channel.
    final names = method.map(
      ewallet: (value) => value.providers,
      virtualAccount: (value) => value.banks,
      qris: (_) => const <String>[],
    );
    final channels = <PaymentChannel>{};
    for (final name in names) {
      final channel = PaymentChannel.fromCode(name.toLowerCase().replaceAll(' ', ''));
      if (channel != null) channels.add(channel);
    }
    if (channels.isNotEmpty) return channels.toList();
    return switch (method.id) {
      'ewallet' => const [
          PaymentChannel.gopay,
          PaymentChannel.shopeepay,
          PaymentChannel.dana,
          PaymentChannel.ovo,
        ],
      'virtual_account' => const [
          PaymentChannel.vaBca,
          PaymentChannel.vaMandiri,
          PaymentChannel.vaBni,
        ],
      'qris' => const [PaymentChannel.qris],
      _ => const <PaymentChannel>[],
    };
  }

  static List<PaymentItem> _itemsFrom(
    BookingFlowState booking,
    BookingFlowNotifier notifier,
  ) {
    final items = <PaymentItem>[
      PaymentItem(
        id: booking.selectedService?.id ?? 'service',
        name: booking.selectedService?.name ?? 'Layanan',
        price: notifier.basePrice,
        quantity: 1,
      ),
    ];
    if (notifier.addonsPrice > 0) {
      items.add(
        PaymentItem(
          id: 'addons',
          name: 'Tambahan layanan',
          price: notifier.addonsPrice,
          quantity: 1,
        ),
      );
    }
    if (notifier.platformFee > 0) {
      items.add(
        PaymentItem(
          id: 'platform-fee',
          name: 'Biaya platform',
          price: notifier.platformFee,
          quantity: 1,
        ),
      );
    }
    if (notifier.discount > 0) {
      items.add(
        PaymentItem(
          id: 'discount',
          name: 'Diskon',
          price: -notifier.discount,
          quantity: 1,
        ),
      );
    }
    return items;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final booking = ref.watch(bookingFlowProvider);
    final notifier = ref.watch(bookingFlowProvider.notifier);
    final config = ref.watch(midtransConfigProvider);
    final methods = kPaymentMethods;

    if (_webController != null) {
      return _buildWebView(theme);
    }

    return Scaffold(
      backgroundColor: AppTheme.backgroundOf(context),
      appBar: AppBar(
        title: const Text(
          'Pembayaran',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
        backgroundColor: AppTheme.cardOf(context),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/checkout');
            }
          },
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildOrderSummary(theme, booking, notifier, methods.length,
              isDemoMode: config.usesPlaceholderKeys),
          if (config.configWarning != null) _buildSandboxBanner(theme, config.configWarning!),
          const SizedBox(height: 24),
          Text('Pilih metode pembayaran', style: theme.textTheme.titleSmall),
          const SizedBox(height: 12),
          ...methods.map(
            (method) => _PaymentOptionTile(
              method: method,
              isSelected: _selected?.id == method.id,
              isDisabled: _isCreating || _isWaiting,
              onTap: () {
                setState(() => _selected = method);
              },
            ),
          ),
          const SizedBox(height: 24),
          if (_error != null) ...[
            _buildErrorBanner(theme, _error!),
            const SizedBox(height: 16),
          ],
          if (_isCreating) ...[
            const Center(child: CircularProgressIndicator()),
            const SizedBox(height: 16),
          ],
          if (_response != null && !_response!.instructions.any((i) => i.isRedirect)) ...[
            _buildLocalQr(theme, _response!),
            const SizedBox(height: 16),
          ],
          if (_response != null && _response!.instructions.any((i) => i.isRedirect))
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _openRedirect,
                icon: const Icon(Icons.open_in_new, size: 18),
                label: const Text('Buka halaman pembayaran'),
              ),
            ),
          if (_response != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                'Kode pesanan: ${_response!.orderId}',
                style: theme.textTheme.bodySmall?.copyWith(color: AppTheme.textSecondaryOf(context)),
              ),
            ),
          if (_isWaiting) ...[
            const SizedBox(height: 16),
            Row(
              children: [
                const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Menunggu pembayaran... Jangan tutup halaman ini.',
                    style: theme.textTheme.bodySmall?.copyWith(color: AppTheme.textSecondaryOf(context)),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 24),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: ElevatedButton(
            onPressed: _selected != null && !_isCreating && !_isWaiting
                ? () {
                    Haptics.medium();
                    _createTransaction(_selected!);
                  }
                : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryGreen,
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: Text(
              _isCreating
                  ? 'Memproses...'
                  : 'Bayar ${formatCurrency(notifier.totalPrice)}',
              style: theme.textTheme.labelLarge?.copyWith(
                fontSize: 16,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildWebView(ThemeData theme) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundOf(context),
      appBar: AppBar(
        title: const Text(
          'Pembayaran Midtrans',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        backgroundColor: AppTheme.cardOf(context),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, size: 22),
          onPressed: () {
            setState(() {
              _webController = null;
              _isWaiting = false;
            });
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, size: 20),
            onPressed: _webController?.reload,
          ),
        ],
      ),
      body: WebViewWidget(controller: _webController!),
    );
  }

  Widget _buildOrderSummary(
    ThemeData theme,
    BookingFlowState booking,
    BookingFlowNotifier notifier,
    int count, {
    bool isDemoMode = false,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardOf(context),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('Ringkasan pesanan', style: theme.textTheme.titleSmall),
              if (isDemoMode) ...[
                const SizedBox(width: 8),
                _buildDemoBadge(theme),
              ],
            ],
          ),
          const SizedBox(height: 12),
          _SummaryRow(
            label: booking.selectedService?.name ?? 'Layanan',
            value: formatCurrency(notifier.basePrice),
          ),
          if (notifier.addonsPrice > 0)
            _SummaryRow(label: 'Tambahan layanan', value: formatCurrency(notifier.addonsPrice)),
          if (notifier.platformFee > 0)
            _SummaryRow(label: 'Biaya platform', value: formatCurrency(notifier.platformFee)),
          if (notifier.discount > 0)
            _SummaryRow(
              label: 'Diskon',
              value: '-${formatCurrency(notifier.discount)}',
              isPositive: true,
            ),
          Divider(color: AppTheme.dividerOf(context)),
          _SummaryRow(
            label: 'Total',
            value: formatCurrency(notifier.totalPrice),
            isBold: true,
          ),
          const SizedBox(height: 8),
          Text(
            '$count metode pembayaran tersedia melalui Midtrans',
            style: theme.textTheme.bodySmall?.copyWith(color: AppTheme.textSecondaryOf(context)),
          ),
        ],
      ),
    );
  }

  Widget _buildDemoBadge(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: AppTheme.infoBlue.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        'Mode demo',
        style: theme.textTheme.labelSmall?.copyWith(
          color: AppTheme.infoBlue,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildSandboxBanner(ThemeData theme, String warning) {
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.infoBlue.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline, size: 18, color: AppTheme.infoBlue),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              warning,
              style: theme.textTheme.bodySmall?.copyWith(color: AppTheme.infoBlue),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorBanner(ThemeData theme, String message) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.errorRed.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.error_outline, size: 18, color: AppTheme.errorRed),
          const SizedBox(width: 8),
          Expanded(
            child: Text(message, style: theme.textTheme.bodySmall?.copyWith(color: AppTheme.errorRed)),
          ),
        ],
      ),
    );
  }

  Widget _buildLocalQr(ThemeData theme, PaymentResponse response) {
    final qr = response.qr;
    if (qr?.qrString == null) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardOf(context),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Text('Pindai QRIS untuk membayar', style: theme.textTheme.titleSmall),
          const SizedBox(height: 12),
          QrImageView(
            data: qr!.qrString!,
            version: QrVersions.auto,
            size: 220,
            backgroundColor: Colors.white,
          ),
          const SizedBox(height: 8),
          Text(
            'QR ini hanya berlaku 60 menit. Setelah bayar, status akan diperbarui otomatis.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(color: AppTheme.textSecondaryOf(context)),
          ),
        ],
      ),
    );
  }
}

class _PaymentOptionTile extends StatelessWidget {
  const _PaymentOptionTile({
    required this.method,
    required this.isSelected,
    required this.onTap,
    this.isDisabled = false,
  });

  final PaymentMethod method;
  final bool isSelected;
  final bool isDisabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Opacity(
      opacity: isDisabled ? 0.6 : 1,
      child: InkWell(
        onTap: isDisabled ? null : onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.cardOf(context),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? AppTheme.primaryGreen : AppTheme.dividerOf(context),
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Row(
            children: [
              Icon(
                _iconFor(method),
                size: 24,
                color: isSelected ? AppTheme.primaryGreen : AppTheme.textSecondaryOf(context),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      method.name,
                      style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      method.description,
                      style: theme.textTheme.bodySmall?.copyWith(color: AppTheme.textSecondaryOf(context)),
                    ),
                  ],
                ),
              ),
              if (isSelected)
                const Icon(Icons.check_circle, color: AppTheme.primaryGreen, size: 22),
            ],
          ),
        ),
      ),
    );
  }

  static IconData _iconFor(PaymentMethod method) {
    return switch (method.id) {
      'ewallet' => Icons.account_balance_wallet_outlined,
      'virtual_account' => Icons.account_balance_outlined,
      'qris' => Icons.qr_code_2,
      _ => switch (method.iconPath) {
          'gopay' => Icons.wallet,
          'ovo' => Icons.credit_card,
          'dana' => Icons.account_balance_wallet,
          _ => Icons.payment,
        },
    };
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.isBold = false,
    this.isPositive = false,
  });

  final String label;
  final String value;
  final bool isBold;
  final bool isPositive;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = isPositive ? AppTheme.successGreen : AppTheme.textPrimaryOf(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: theme.textTheme.bodySmall?.copyWith(color: AppTheme.textSecondaryOf(context))),
          Text(
            value,
            style: (isBold ? theme.textTheme.bodyMedium : theme.textTheme.bodySmall)?.copyWith(
              color: isBold ? AppTheme.textPrimaryOf(context) : color,
              fontWeight: isBold ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}
