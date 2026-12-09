import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config/midtrans_config.dart';
import '../../domain/models/payment.dart';

/// Midtrans Snap transaction gateway.
///
/// Two calls matter for the app:
///
/// * `createTransaction` hits Snap (`POST /snap/v1/transactions`) with the
///   public client key. Snap answers with a `token` and a `redirect_url`; the
///   app opens the redirect URL in a WebView for 3DS, VA instructions, QRIS and
///   e-wallet app hand-off.
/// * `getTransactionStatus` reads `GET /v2/{orderId}/status`.
///
/// The status endpoint and the webhook both require the **server key**, so the
/// app only calls them directly while `MidtransConfig.enableDirectApi` is on
/// (sandbox debugging). In production the same call goes through the Bersihin
/// backend proxy so the server key never ships inside the APK.
class MidtransService {
  MidtransService({
    required this.config,
    Dio? dio,
    Dio? proxyDio,
  })  : _dio = dio ??
            Dio(
              BaseOptions(
                connectTimeout: const Duration(seconds: 20),
                receiveTimeout: const Duration(seconds: 30),
                sendTimeout: const Duration(seconds: 20),
                headers: <String, dynamic>{
                  'Accept': 'application/json',
                  'Content-Type': 'application/json',
                },
                // Snap answers with 4xx bodies that still carry a useful
                // `status_message`; we read them ourselves instead of letting
                // Dio throw.
                validateStatus: (status) => status != null && status < 500,
              ),
            ),
        _proxyDio = proxyDio ?? Dio();

  final MidtransConfig config;
  final Dio _dio;
  final Dio _proxyDio;

  /// `Basic base64(clientKey + ':')`. Empty credentials are still required by
  /// Snap, so an unset key surfaces as a clear 401 rather than a header error.
  String get _clientAuthHeader =>
      'Basic ${base64Encode(utf8.encode('${config.clientKey}:'))}';

  String get _serverAuthHeader =>
      'Basic ${base64Encode(utf8.encode('${config.serverKey}:'))}';

  /// Creates a Snap transaction and normalises the answer into [PaymentResponse].
  Future<PaymentResponse> createTransaction(PaymentRequest request) async {
    if (request.grossAmount <= 0) {
      throw const MidtransException(
        'Total pembayaran harus lebih besar dari nol.',
      );
    }
    if (request.items.isNotEmpty && request.itemsTotal != request.grossAmount) {
      // Snap rejects mismatched totals with a 400; catching it here keeps the
      // error message readable (it usually means a missing fee or discount).
      throw MidtransException(
        'Total item (${request.itemsTotal}) tidak sama dengan total tagihan '
        '(${request.grossAmount}).',
      );
    }

    final uri = Uri.parse('${config.snapBaseUrl}/snap/v1/transactions');

    try {
      final response = await _dio.postUri<Map<String, dynamic>>(
        uri,
        data: request.toJson(),
        options: Options(headers: <String, dynamic>{'Authorization': _clientAuthHeader}),
      );

      final body = response.data ?? const <String, dynamic>{};
      if (response.statusCode != 200 && response.statusCode != 201) {
        throw MidtransException(
          _readMessage(body) ?? 'Midtrans menolak permintaan pembayaran.',
          statusCode: response.statusCode,
          details: body.toString(),
        );
      }

      final token = body['token'] as String?;
      final redirectUrl = body['redirect_url'] as String?;
      if (token == null || token.isEmpty) {
        throw MidtransException(
          'Midtrans tidak mengembalikan token pembayaran.',
          statusCode: response.statusCode,
          details: body.toString(),
        );
      }

      return PaymentResponse(
        orderId: request.orderId,
        token: token,
        redirectUrl: redirectUrl ?? config.snapRedirectUrl(token),
        instructions: _parseInstructions(body),
      );
    } on DioException catch (error) {
      throw _asMidtransException(error);
    }
  }

  /// Reads the transaction status.
  ///
  /// With [MidtransConfig.enableDirectApi] the app talks to Midtrans directly
  /// using the server key; otherwise it asks the backend proxy, which holds the
  /// server key and answers with the same Midtrans JSON shape.
  Future<TransactionStatusResponse> getTransactionStatus(String orderId) async {
    final trimmed = orderId.trim();
    if (trimmed.isEmpty) {
      throw const MidtransException('Order ID tidak boleh kosong.');
    }

    final direct = config.enableDirectApi;
    final uri = direct
        ? Uri.parse('${config.apiBaseUrl}/v2/$trimmed/status')
        : Uri.parse('${config.proxyBaseUrl}/payments/midtrans/$trimmed/status');

    try {
      // The backend proxy has its own Dio so the call never inherits Midtrans
      // specific headers (or the Bersihin bearer token, added downstream).
      final response = await (direct ? _dio : _proxyDio).getUri<Map<String, dynamic>>(
        uri,
        options: Options(
          headers: <String, dynamic>{
            if (direct) 'Authorization': _serverAuthHeader,
          },
        ),
      );

      final body = response.data;
      if (body == null || body.isEmpty) {
        throw MidtransException(
          'Status transaksi tidak ditemukan.',
          statusCode: response.statusCode,
        );
      }

      final statusCode = response.statusCode ?? 0;
      if (statusCode == 404) {
        throw MidtransException(
          'Transaksi $trimmed tidak ditemukan.',
          statusCode: statusCode,
          details: body.toString(),
        );
      }
      if (statusCode >= 400) {
        throw MidtransException(
          _readMessage(body) ?? 'Gagal membaca status transaksi.',
          statusCode: statusCode,
          details: body.toString(),
        );
      }

      return TransactionStatusResponse.fromJson(body);
    } on DioException catch (error) {
      throw _asMidtransException(error);
    }
  }

  /// Verifies a webhook notification.
  ///
  /// Midtrans signs every notification with
  /// `signature_key = SHA512(order_id + status_code + gross_amount + serverKey)`.
  /// The backend must run this check before touching the booking status; the
  /// app exposes the same maths so it can be unit-tested in one place.
  bool verifyWebhookSignature({
    required String orderId,
    required String statusCode,
    required String grossAmount,
    required String signatureKey,
  }) {
    if (signatureKey.isEmpty || config.serverKey.isEmpty) return false;
    final expected = webhookSignature(
      orderId: orderId,
      statusCode: statusCode,
      grossAmount: grossAmount,
      serverKey: config.serverKey,
    );
    return _constantTimeEquals(expected, signatureKey);
  }

  /// Computes the Midtrans signature without comparing it.
  static String webhookSignature({
    required String orderId,
    required String statusCode,
    required String grossAmount,
    required String serverKey,
  }) {
    final payload = '$orderId$statusCode$grossAmount$serverKey';
    return sha512.convert(utf8.encode(payload)).toString();
  }

  /// Parses a webhook body (`application/json` notification) into a status
  /// response. Useful for the demo/test path where no backend exists yet.
  TransactionStatusResponse parseNotification(Map<String, dynamic> json) =>
      TransactionStatusResponse.fromJson(json);

  /// `BR-1754621234567` style order id; Midtrans requires uniqueness per
  /// merchant, so the millisecond timestamp is the cheapest safe source.
  String generateOrderId({String prefix = 'BR'}) =>
      '$prefix-${DateTime.now().millisecondsSinceEpoch}';

  static bool _constantTimeEquals(String a, String b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
    }
    return diff == 0;
  }

  static String? _readMessage(Map<String, dynamic> body) {
    final message = body['status_message'] ?? body['error_messages'];
    if (message == null) return null;
    if (message is List) return message.join(', ');
    return message.toString();
  }

  static MidtransException _asMidtransException(DioException error) {
    final response = error.response;
    final statusCode = response?.statusCode;
    final data = response?.data;
    var message = error.message ?? 'Koneksi ke Midtrans gagal.';
    if (data is Map && data.isNotEmpty) {
      message = _readMessage(Map<String, dynamic>.from(data)) ?? message;
    }
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        message = 'Waktu koneksi ke Midtrans habis. Periksa jaringan Anda.';
      case DioExceptionType.connectionError:
        message = 'Tidak dapat terhubung ke Midtrans. Periksa jaringan Anda.';
      case DioExceptionType.badCertificate:
        message = 'Sertifikat server Midtrans tidak valid.';
      case DioExceptionType.cancel:
        message = 'Permintaan pembayaran dibatalkan.';
      case DioExceptionType.badResponse:
      case DioExceptionType.unknown:
        break;
    }
    return MidtransException(
      message,
      statusCode: statusCode,
      details: data?.toString(),
    );
  }

  /// Snap returns `actions` (newer) and/or `instructions` (older); both are
  /// folded into [PaymentInstruction] so the UI has one shape to render.
  static List<PaymentInstruction> _parseInstructions(Map<String, dynamic> body) {
    final instructions = <PaymentInstruction>[];
    final redirectUrl = body['redirect_url'] as String?;
    if (redirectUrl != null && redirectUrl.isNotEmpty) {
      instructions.add(PaymentInstruction(kind: 'redirect_url', url: redirectUrl));
    }

    final qrString = body['qr_string'] as String?;
    if (qrString != null && qrString.isNotEmpty) {
      instructions.add(
        PaymentInstruction(
          kind: 'qr_code',
          method: 'generate_qr_code',
          qrString: qrString,
          expiryTime: TransactionStatusResponse.parseDateTime(body['expiry_time']),
        ),
      );
    }

    final vaNumbers = body['va_numbers'];
    if (vaNumbers is List) {
      for (final entry in vaNumbers) {
        if (entry is! Map) continue;
        final bank = entry['bank']?.toString();
        final number = entry['va_number']?.toString();
        instructions.add(
          PaymentInstruction(
            kind: 'virtual_account',
            bank: bank,
            vaNumber: number,
            expiryTime: TransactionStatusResponse.parseDateTime(body['expiry_time']),
          ),
        );
      }
    }

    final permataVa = body['permata_va_number'] as String?;
    if (permataVa != null && permataVa.isNotEmpty) {
      instructions.add(
        PaymentInstruction(
          kind: 'virtual_account',
          bank: 'permata',
          vaNumber: permataVa,
          expiryTime: TransactionStatusResponse.parseDateTime(body['expiry_time']),
        ),
      );
    }

    final actions = body['actions'];
    if (actions is List) {
      for (final entry in actions) {
        if (entry is! Map) continue;
        final url = entry['url']?.toString();
        final name = entry['name']?.toString();
        final method = entry['method']?.toString();
        if (url == null || url.isEmpty) continue;
        if (name == 'deeplink_redirect' || (method?.contains('deeplink') ?? false)) {
          instructions.add(
            PaymentInstruction(
              kind: 'deeplink_redirect',
              method: method,
              deeplinkUrl: url,
            ),
          );
        } else if (name == 'generate_qr_code') {
          instructions.add(
            PaymentInstruction(kind: 'qr_code', method: method, url: url),
          );
        } else {
          instructions.add(PaymentInstruction(kind: name ?? 'redirect_url', method: method, url: url));
        }
      }
    }

    return instructions;
  }
}

/// Active Midtrans configuration (sandbox by default).
final midtransConfigProvider = Provider<MidtransConfig>((ref) => MidtransConfig.sandbox);

final midtransServiceProvider = Provider<MidtransService>((ref) {
  final config = ref.watch(midtransConfigProvider);
  return MidtransService(config: config);
});
