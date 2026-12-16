import 'package:flutter_test/flutter_test.dart';

import 'package:bersihin/core/config/midtrans_config.dart';
import 'package:bersihin/data/repositories/payment_repository.dart';
import 'package:bersihin/data/services/midtrans_service.dart';
import 'package:bersihin/domain/models/payment.dart';

/// Unit tests for the Midtrans layer.
///
/// Everything here is transport-free: no widget tree is pumped (the app boots
/// `NetworkImage` avatars that cannot resolve in an offline test) and no HTTP
/// request is made. The `createTransaction` guards are checked because they
/// throw before Dio is touched.
MidtransConfig _testConfig({bool enableDirectApi = false}) {
  return MidtransConfig(
    clientKey: 'SB-Mid-client-TESTKEY',
    merchantId: 'G123456789',
    serverKey: 'SB-Mid-server-TESTKEY',
    snapBaseUrl: 'https://api.sandbox.midtrans.com',
    apiBaseUrl: 'https://api.sandbox.midtrans.com',
    proxyBaseUrl: 'https://api.bersihin.test/v1',
    enableDirectApi: enableDirectApi,
  );
}

void main() {
  group('PaymentChannel', () {
    test('maps every Midtrans code used by BersihIn', () {
      expect(PaymentChannel.fromCode('gopay'), PaymentChannel.gopay);
      expect(PaymentChannel.fromCode('shopeepay'), PaymentChannel.shopeepay);
      expect(PaymentChannel.fromCode('dana'), PaymentChannel.dana);
      expect(PaymentChannel.fromCode('ovo'), PaymentChannel.ovo);
      expect(PaymentChannel.fromCode('other_qris'), PaymentChannel.qris);
      expect(PaymentChannel.fromCode('bca'), PaymentChannel.vaBca);
      expect(PaymentChannel.fromCode('echannel'), PaymentChannel.vaMandiri);
      expect(PaymentChannel.fromCode('bni'), PaymentChannel.vaBni);
      expect(PaymentChannel.fromCode('permata'), PaymentChannel.vaPermata);
      expect(PaymentChannel.fromCode('credit_card'), PaymentChannel.creditCard);
      expect(PaymentChannel.fromCode('bank_transfer'), PaymentChannel.bankTransfer);
    });

    test('returns null for unknown or empty codes', () {
      expect(PaymentChannel.fromCode('alfamart'), isNull);
      expect(PaymentChannel.fromCode(''), isNull);
      expect(PaymentChannel.fromCode(null), isNull);
    });
  });

  group('TransactionStatus', () {
    test('covers every Midtrans transaction_status', () {
      const codes = <String>[
        'capture',
        'settlement',
        'pending',
        'deny',
        'cancel',
        'expire',
        'failure',
        'refund',
        'chargeback',
      ];
      for (final code in codes) {
        expect(
          TransactionStatus.fromCode(code),
          isNot(TransactionStatus.unknown),
          reason: '$code should map to a known status',
        );
      }
    });

    test('normalises case and whitespace, falls back to unknown', () {
      expect(TransactionStatus.fromCode(' SETTLEMENT '), TransactionStatus.settlement);
      expect(TransactionStatus.fromCode('nope'), TransactionStatus.unknown);
      expect(TransactionStatus.fromCode(null), TransactionStatus.unknown);
    });

    test('classifies success, pending and failures', () {
      expect(TransactionStatus.capture.isSuccess, isTrue);
      expect(TransactionStatus.settlement.isSuccess, isTrue);
      expect(TransactionStatus.pending.isSuccess, isFalse);

      expect(TransactionStatus.pending.isPending, isTrue);
      expect(TransactionStatus.settlement.isPending, isFalse);

      expect(TransactionStatus.deny.isFailure, isTrue);
      expect(TransactionStatus.cancel.isFailure, isTrue);
      expect(TransactionStatus.expire.isFailure, isTrue);
      expect(TransactionStatus.failure.isFailure, isTrue);
      expect(TransactionStatus.settlement.isFailure, isFalse);

      expect(TransactionStatus.settlement.isFinal, isTrue);
      expect(TransactionStatus.expire.isFinal, isTrue);
      expect(TransactionStatus.pending.isFinal, isFalse);

      expect(TransactionStatus.refund.isRefunded, isTrue);
      expect(TransactionStatus.chargeback.isRefunded, isTrue);
      expect(TransactionStatus.settlement.isRefunded, isFalse);
    });

    test('ships Indonesian labels for the UI', () {
      expect(TransactionStatus.settlement.label, 'Pembayaran berhasil');
      expect(TransactionStatus.pending.label, 'Menunggu pembayaran');
      expect(TransactionStatus.expire.label, 'Pembayaran kedaluwarsa');
    });
  });

  group('TransactionStatusResponse', () {
    test('parses a settlement notification', () {
      final status = TransactionStatusResponse.fromJson(<String, dynamic>{
        'order_id': 'BR-1765153965000',
        'transaction_status': 'settlement',
        'status_code': '200',
        'gross_amount': '150000.00',
        'payment_type': 'qris',
        'transaction_id': 'abc-123',
        'transaction_time': '2026-12-08 01:12:45',
        'settlement_time': '2026-12-08 01:13:02',
        'fraud_status': 'accept',
        'qr_string': '00020101021226610014ID.CO.QRIS.WWW',
      });

      expect(status.orderId, 'BR-1765153965000');
      expect(status.status, TransactionStatus.settlement);
      expect(status.isSuccess, isTrue);
      expect(status.grossAmount, 150000);
      expect(status.statusCode, '200');
      expect(status.fraudStatus, 'accept');
      expect(status.channel, PaymentChannel.qris);
      expect(status.qrString, isNotNull);
      expect(status.transactionTime, DateTime(2026, 12, 8, 1, 12, 45));
      expect(status.settlementTime, DateTime(2026, 12, 8, 1, 13, 2));
    });

    test('parses virtual account numbers from va_numbers and permata', () {
      final bca = TransactionStatusResponse.fromJson(<String, dynamic>{
        'order_id': 'BR-1',
        'transaction_status': 'pending',
        'status_code': '201',
        'gross_amount': '90000.00',
        'payment_type': 'bank_transfer',
        'va_numbers': [
          {'bank': 'bca', 'va_number': '12345678901'},
        ],
      });
      expect(bca.isPending, isTrue);
      expect(bca.vaNumbers, ['12345678901']);

      final permata = TransactionStatusResponse.fromJson(<String, dynamic>{
        'order_id': 'BR-2',
        'transaction_status': 'pending',
        'status_code': '201',
        'gross_amount': '90000.00',
        'payment_type': 'bank_transfer',
        'permata_va_number': '987654321',
      });
      expect(permata.vaNumbers, ['987654321']);
    });

    test('parseAmount handles Midtrans string amounts', () {
      expect(TransactionStatusResponse.parseAmount('150000.00'), 150000);
      expect(TransactionStatusResponse.parseAmount('150000'), 150000);
      expect(TransactionStatusResponse.parseAmount(150000), 150000);
      expect(TransactionStatusResponse.parseAmount(150000.4), 150000);
      expect(TransactionStatusResponse.parseAmount(null), 0);
      expect(TransactionStatusResponse.parseAmount('bukan angka'), 0);
    });

    test('withStatus keeps the rest of the payload', () {
      final status = TransactionStatusResponse.fromJson(<String, dynamic>{
        'order_id': 'BR-3',
        'transaction_status': 'pending',
        'status_code': '201',
        'gross_amount': '75000.00',
        'transaction_id': 'tx-3',
      });
      final paid = status.withStatus(TransactionStatus.settlement);
      expect(paid.status, TransactionStatus.settlement);
      expect(paid.orderId, 'BR-3');
      expect(paid.grossAmount, 75000);
      expect(paid.transactionId, 'tx-3');
    });
  });

  group('PaymentRequest', () {
    test('serialises the Snap payload', () {
      const request = PaymentRequest(
        orderId: 'BR-1765153965000',
        grossAmount: 135000,
        items: [
          PaymentItem(id: 'deep_cleaning', name: 'Deep Cleaning', price: 90000),
          PaymentItem(id: 'addons', name: 'Tambahan layanan', price: 30000),
          PaymentItem(id: 'platform-fee', name: 'Biaya platform', price: 25000),
          PaymentItem(id: 'discount', name: 'Diskon', price: -10000),
        ],
        customer: PaymentCustomer(
          firstName: 'Ilham',
          email: 'ilham@example.com',
        ),
        channels: [PaymentChannel.gopay, PaymentChannel.qris],
        expiryMinutes: 30,
      );

      final json = request.toJson();
      expect(json['transaction_details'], {
        'order_id': 'BR-1765153965000',
        'gross_amount': 135000,
      });
      expect(json['enabled_payments'], ['gopay', 'other_qris']);
      expect(json['expiry'], {'unit': 'minutes', 'duration': 30});
      expect((json['item_details'] as List).length, 4);
      expect(json['customer_details'], {
        'first_name': 'Ilham',
        'email': 'ilham@example.com',
      });
      expect(request.itemsTotal, 135000);
    });

    test('omits empty optional sections', () {
      const request = PaymentRequest(orderId: 'BR-4', grossAmount: 50000);
      final json = request.toJson();
      expect(json.containsKey('item_details'), isFalse);
      expect(json.containsKey('customer_details'), isFalse);
      expect(json.containsKey('enabled_payments'), isFalse);
      expect(json.containsKey('callbacks'), isFalse);
    });
  });

  group('PaymentResponse', () {
    test('finds redirect and QR instructions', () {
      const response = PaymentResponse(
        orderId: 'BR-5',
        token: 'token-5',
        redirectUrl: 'https://app.sandbox.midtrans.com/snap/v2/vtweb/token-5',
        instructions: [
          PaymentInstruction(
            kind: 'qr_code',
            method: 'generate_qr_code',
            qrString: '00020101021226610014ID.CO.QRIS.WWW',
          ),
          PaymentInstruction(
            kind: 'redirect_url',
            url: 'https://app.sandbox.midtrans.com/snap/v2/vtweb/token-5',
          ),
        ],
      );

      expect(response.redirect?.url, contains('vtweb/token-5'));
      expect(response.qr?.qrString, startsWith('000201'));
    });

    test('returns null when no instructions match', () {
      const response = PaymentResponse(orderId: 'BR-6', token: 'token-6');
      expect(response.redirect, isNull);
      expect(response.qr, isNull);
    });
  });

  group('MidtransService', () {
    test('computes the documented SHA512 webhook signature', () {
      // sha512("BR-123" + "200" + "150000.00" + serverKey), computed offline.
      const expected =
          '4b1aaceb7d5a154168e1650230a95f79ec66bdf4cfc0c550c3f38ab2861b06c9'
          '892f9d17c9af21965a1fe1166831a1beeb93c97080eb9377376b484472ef3184';
      final signature = MidtransService.webhookSignature(
        orderId: 'BR-123',
        statusCode: '200',
        grossAmount: '150000.00',
        serverKey: 'SB-Mid-server-TESTKEY',
      );
      expect(signature, expected);
    });

    test('verifies a valid signature and rejects a tampered one', () {
      final service = MidtransService(config: _testConfig());
      final valid = MidtransService.webhookSignature(
        orderId: 'BR-123',
        statusCode: '200',
        grossAmount: '150000.00',
        serverKey: 'SB-Mid-server-TESTKEY',
      );

      expect(
        service.verifyWebhookSignature(
          orderId: 'BR-123',
          statusCode: '200',
          grossAmount: '150000.00',
          signatureKey: valid,
        ),
        isTrue,
      );

      expect(
        service.verifyWebhookSignature(
          orderId: 'BR-999',
          statusCode: '200',
          grossAmount: '150000.00',
          signatureKey: valid,
        ),
        isFalse,
      );

      expect(
        service.verifyWebhookSignature(
          orderId: 'BR-123',
          statusCode: '200',
          grossAmount: '150000.00',
          signatureKey: '',
        ),
        isFalse,
      );
    });

    test('generateOrderId is prefixed and timestamped', () {
      final service = MidtransService(config: _testConfig());
      final orderId = service.generateOrderId();
      expect(orderId, startsWith('BR-'));
      expect(int.tryParse(orderId.substring(3)), isNotNull);
      expect(service.generateOrderId(prefix: 'INV').startsWith('INV-'), isTrue);
    });

    test('rejects a non-positive amount before calling Midtrans', () {
      final service = MidtransService(config: _testConfig());
      expect(
        () => service.createTransaction(
          const PaymentRequest(orderId: 'BR-7', grossAmount: 0),
        ),
        throwsA(isA<MidtransException>()),
      );
    });

    test('rejects a mismatched item total before calling Midtrans', () {
      final service = MidtransService(config: _testConfig());
      expect(
        () => service.createTransaction(
          const PaymentRequest(
            orderId: 'BR-8',
            grossAmount: 100000,
            items: [PaymentItem(id: 'svc', name: 'Layanan', price: 90000)],
          ),
        ),
        throwsA(isA<MidtransException>()),
      );
    });

    test('parses a notification body into a status response', () {
      final service = MidtransService(config: _testConfig());
      final status = service.parseNotification(<String, dynamic>{
        'order_id': 'BR-9',
        'transaction_status': 'expire',
        'status_code': '407',
        'gross_amount': '150000.00',
      });
      expect(status.status, TransactionStatus.expire);
      expect(status.isFailure, isTrue);
    });
  });

  group('PaymentRepository', () {
    test('maps Midtrans statuses to the three UI outcomes', () {
      expect(PaymentRepository.outcomeOf(TransactionStatus.capture), PaymentOutcome.success);
      expect(PaymentRepository.outcomeOf(TransactionStatus.settlement), PaymentOutcome.success);
      expect(PaymentRepository.outcomeOf(TransactionStatus.pending), PaymentOutcome.pending);
      expect(PaymentRepository.outcomeOf(TransactionStatus.expire), PaymentOutcome.failure);
      expect(PaymentRepository.outcomeOf(TransactionStatus.cancel), PaymentOutcome.failure);
      expect(PaymentRepository.outcomeOf(TransactionStatus.deny), PaymentOutcome.failure);
      expect(PaymentRepository.outcomeOf(TransactionStatus.failure), PaymentOutcome.failure);
    });

    test('exposes the underlying service', () {
      final service = MidtransService(config: _testConfig());
      final repository = PaymentRepository(service: service);
      expect(repository.service, same(service));
      expect(repository.newOrderId(), startsWith('BR-'));
    });

    group('mode demo', () {
      // Kunci placeholder = tidak ada jaringan sama sekali: transaksi dibangun
      // lokal supaya alur pemesanan tetap bisa disimulasikan di emulator.
      PaymentRepository demoRepository({
        Duration demoDelay = const Duration(seconds: 2),
      }) =>
          PaymentRepository(
            service: MidtransService(config: MidtransConfig.sandbox),
            demoDelay: demoDelay,
          );

      test('tidak memanggil jaringan dan menghasilkan orderId DEMO', () async {
        final repository = demoRepository();
        expect(repository.isDemoMode, isTrue);

        final orderId = repository.newOrderId();
        expect(orderId, startsWith('DEMO-'));

        final response = await repository.createPayment(
          orderId: orderId,
          amount: 150000,
          items: const [
            PaymentItem(id: 'svc', name: 'Deep Cleaning', price: 150000),
          ],
          channels: const [PaymentChannel.gopay],
        );

        expect(response.orderId, orderId);
        expect(response.redirectUrl, isNull);
        expect(response.instructions, isEmpty);
      });

      test('resolve status settlement setelah jeda', () async {
        final repository = demoRepository(
          demoDelay: const Duration(milliseconds: 10),
        );
        final orderId = repository.newOrderId();
        await repository.createPayment(orderId: orderId, amount: 150000);

        TransactionStatusResponse? update;
        final status = await repository.waitForFinalStatus(
          orderId,
          onUpdate: (value) => update = value,
        );

        expect(status.orderId, orderId);
        expect(status.status, TransactionStatus.settlement);
        expect(status.isSuccess, isTrue);
        expect(status.grossAmount, 150000);
        expect(status.statusCode, '200');
        expect(update, isNotNull, reason: 'onUpdate harus dipanggil sekali');
      });

      test('kunci sungguhan tetap memakai jalur API', () {
        final repository = PaymentRepository(
          service: MidtransService(config: _testConfig()),
        );
        expect(repository.isDemoMode, isFalse);
        expect(repository.newOrderId(), startsWith('BR-'));
      });
    });
  });

  group('MidtransConfig', () {
    test('default sandbox config uses placeholder keys', () {
      expect(MidtransConfig.sandbox.usesPlaceholderKeys, isTrue);
      expect(MidtransConfig.sandbox.configWarning, isNotNull);
      expect(MidtransConfig.sandbox.snapBaseUrl, 'https://api.sandbox.midtrans.com');
      expect(MidtransConfig.sandbox.enableDirectApi, isFalse);
    });

    test('filled keys hide the sandbox warning', () {
      final config = _testConfig();
      expect(config.usesPlaceholderKeys, isFalse);
      expect(config.configWarning, isNull);
    });

    test('builds the hosted Snap redirect url from a token', () {
      expect(
        MidtransConfig.sandbox.snapRedirectUrl('abc-123'),
        'https://app.sandbox.midtrans.com/snap/v2/vtweb/abc-123',
      );
    });
  });
}
