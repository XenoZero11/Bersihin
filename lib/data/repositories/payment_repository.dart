import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/models/payment.dart';
import '../services/midtrans_service.dart';

/// Glue between the UI and [MidtransService].
///
/// The screen never talks to Midtrans directly: it asks the repository for a
/// transaction, then polls the status until it reaches a final state. Keeping
/// the polling here means the WebView, the QR page and the "check status"
/// button all behave identically.
class PaymentRepository {
  PaymentRepository({
    required MidtransService service,
    Duration pollInterval = const Duration(seconds: 3),
    Duration pollTimeout = const Duration(minutes: 5),
  })  : _service = service,
        _pollInterval = pollInterval,
        _pollTimeout = pollTimeout;

  final MidtransService _service;
  final Duration _pollInterval;
  final Duration _pollTimeout;

  MidtransService get service => _service;

  /// Creates a Snap transaction for a booking and returns the redirect URL /
  /// QRIS payload the payment screen renders.
  ///
  /// [amount] must already include every component the user sees in the order
  /// summary (service price, add-ons, platform fee) minus the discount; the
  /// [items] are only the human readable breakdown and must sum to [amount].
  Future<PaymentResponse> createPayment({
    required String orderId,
    required int amount,
    List<PaymentItem> items = const <PaymentItem>[],
    PaymentCustomer? customer,
    List<PaymentChannel> channels = const <PaymentChannel>[],
    int expiryMinutes = 60,
    String? finishUrl,
    String? unfinishUrl,
    String? errorUrl,
  }) {
    final request = PaymentRequest(
      orderId: orderId,
      grossAmount: amount,
      items: items,
      customer: customer,
      channels: channels,
      expiryMinutes: expiryMinutes,
      finishUrl: finishUrl,
      unfinishUrl: unfinishUrl,
      errorUrl: errorUrl,
    );
    return _service.createTransaction(request);
  }

  /// One status read. Errors are rethrown as [MidtransException].
  Future<TransactionStatusResponse> checkStatus(String orderId) =>
      _service.getTransactionStatus(orderId);

  /// Polls the status until it is final (success, failure, refunded) or
  /// [pollTimeout] elapses.
  ///
  /// Midtrans sends the settlement webhook only after the customer finishes
  /// paying, so a short poll is the only way the screen can react while the
  /// WebView is still open. [onUpdate] fires after every read so the UI can
  /// show "Menunggu pembayaran..." while the bank processes the transfer.
  Future<TransactionStatusResponse> waitForFinalStatus(
    String orderId, {
    void Function(TransactionStatusResponse status)? onUpdate,
    Duration? timeout,
  }) async {
    final deadline = DateTime.now().add(timeout ?? _pollTimeout);
    TransactionStatusResponse? last;

    while (DateTime.now().isBefore(deadline)) {
      try {
        last = await checkStatus(orderId);
        onUpdate?.call(last);
        if (last.status.isFinal) return last;
      } on MidtransException {
        // A transient network error must not abort the wait: the customer may
        // still be completing the payment in the WebView.
      }
      await Future<void>.delayed(_pollInterval);
    }

    if (last != null) return last;
    throw MidtransException(
      'Status transaksi $orderId belum tersedia. Silakan periksa kembali '
      'beberapa saat lagi.',
    );
  }

  /// Maps a Midtrans status to the copy shown to the user.
  static PaymentOutcome outcomeOf(TransactionStatus status) {
    if (status.isSuccess) return PaymentOutcome.success;
    if (status.isPending) return PaymentOutcome.pending;
    if (status.isFailure) return PaymentOutcome.failure;
    return PaymentOutcome.pending;
  }

  String newOrderId() => _service.generateOrderId();

  bool verifyWebhookSignature({
    required String orderId,
    required String statusCode,
    required String grossAmount,
    required String signatureKey,
  }) =>
      _service.verifyWebhookSignature(
        orderId: orderId,
        statusCode: statusCode,
        grossAmount: grossAmount,
        signatureKey: signatureKey,
      );
}

/// Three states the result screen cares about.
enum PaymentOutcome { success, pending, failure }

final paymentRepositoryProvider = Provider<PaymentRepository>((ref) {
  return PaymentRepository(service: ref.watch(midtransServiceProvider));
});
