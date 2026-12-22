import 'package:flutter/material.dart';

/// Domain models for the Midtrans payment flow.
///
/// Everything here is transport-agnostic: the models only know Midtrans'
/// wire vocabulary (`transaction_status` strings such as `settlement`,
/// `pending`, ...), never the HTTP shapes, so they can be unit-tested and
/// reused by the repository, the screens and a future backend.
///
/// Money is kept as an `int` of rupiah — Midtrans' `gross_amount` is sent as
/// `"150000.00"` and is normalised on the way in, so the UI never has to deal
/// with doubles.

/// Payment channels exposed by BersihIn, mapped 1:1 onto Midtrans'
/// `enabled_payments` codes.
enum PaymentChannel {
  gopay('gopay', 'GoPay', PaymentChannelGroup.ewallet, Icons.account_balance_wallet),
  shopeepay('shopeepay', 'ShopeePay', PaymentChannelGroup.ewallet, Icons.shopping_bag_outlined),
  dana('dana', 'DANA', PaymentChannelGroup.ewallet, Icons.wallet),
  ovo('ovo', 'OVO', PaymentChannelGroup.ewallet, Icons.account_balance_wallet_outlined),
  qris('other_qris', 'QRIS', PaymentChannelGroup.qris, Icons.qr_code_2),
  bankTransfer('bank_transfer', 'Transfer Bank', PaymentChannelGroup.virtualAccount, Icons.account_balance),
  vaBca('bca', 'BCA Virtual Account', PaymentChannelGroup.virtualAccount, Icons.account_balance),
  vaMandiri('echannel', 'Mandiri Bill', PaymentChannelGroup.virtualAccount, Icons.account_balance),
  vaBni('bni', 'BNI Virtual Account', PaymentChannelGroup.virtualAccount, Icons.account_balance),
  vaPermata('permata', 'Permata Virtual Account', PaymentChannelGroup.virtualAccount, Icons.account_balance),
  creditCard('credit_card', 'Kartu Kredit / Debit', PaymentChannelGroup.card, Icons.credit_card);

  const PaymentChannel(this.code, this.label, this.group, this.icon);

  /// Midtrans `enabled_payments` / `payment_type` code.
  final String code;
  final String label;
  final PaymentChannelGroup group;
  final IconData icon;

  /// Resolves a Midtrans `payment_type` string (which can be `bca`,
  /// `echannel`, `other_qris`, `gopay`, ...) into a channel, or `null` when
  /// the channel is not part of BersihIn's catalogue.
  ///
  /// Snap is not fully consistent with the Core API here: the same QRIS payment
  /// arrives as `other_qris` in a status response but as `qris` in a Snap
  /// action, so [aliases] normalises both spellings.
  static PaymentChannel? fromCode(String? code) {
    if (code == null) return null;
    final normalised = code.trim().toLowerCase();
    if (normalised.isEmpty) return null;
    final alias = aliases[normalised];
    if (alias != null) return alias;
    for (final channel in values) {
      if (channel.code == normalised) return channel;
    }
    return null;
  }

  /// Midtrans spellings that differ from [PaymentChannel.code].
  static const Map<String, PaymentChannel> aliases = <String, PaymentChannel>{
    'qris': qris,
    'mandiri': vaMandiri,
    'mandiri_bill': vaMandiri,
    'bca_va': vaBca,
    'bni_va': vaBni,
    'permata_va': vaPermata,
  };
}

/// UI grouping for the channel picker.
enum PaymentChannelGroup {
  ewallet('Dompet Digital', 'GoPay, OVO, DANA, ShopeePay'),
  virtualAccount('Virtual Account', 'BCA, Mandiri, BNI, Permata'),
  qris('QRIS', 'Pindai QR dengan aplikasi bank atau dompet digital apa pun'),
  card('Kartu Kredit / Debit', 'Visa, Mastercard, JCB');

  const PaymentChannelGroup(this.label, this.description);

  final String label;
  final String description;
}

/// Midtrans transaction lifecycle.
///
/// Midtrans reports `capture` (credit card authorised), `settlement` (paid),
/// `pending` (waiting for the customer), `deny`, `cancel`, `expire` and
/// `failure` (or `refund`/`chargeback` after the fact). All of them are
/// modelled here so callers never fall back to bare strings.
enum TransactionStatus {
  capture('capture', 'Pembayaran berhasil'),
  settlement('settlement', 'Pembayaran berhasil'),
  pending('pending', 'Menunggu pembayaran'),
  deny('deny', 'Pembayaran ditolak'),
  cancel('cancel', 'Pembayaran dibatalkan'),
  expire('expire', 'Pembayaran kedaluwarsa'),
  failure('failure', 'Pembayaran gagal'),
  refund('refund', 'Pembayaran dikembalikan'),
  chargeback('chargeback', 'Pembayaran dibatalkan oleh bank'),
  unknown('unknown', 'Status tidak diketahui');

  const TransactionStatus(this.code, this.label);

  final String code;

  /// Indonesian label shown to the customer.
  final String label;

  static TransactionStatus fromCode(String? code) {
    final normalised = code?.trim().toLowerCase();
    for (final status in values) {
      if (status.code == normalised) return status;
    }
    return unknown;
  }

  /// Money has been received and the booking may be confirmed.
  bool get isSuccess => this == capture || this == settlement;

  /// The customer may still pay (VA / QRIS / e-wallet payment is open).
  bool get isPending => this == pending;

  /// Nothing more will happen with this transaction.
  bool get isFailure =>
      this == deny || this == cancel || this == expire || this == failure;

  /// Terminal for the UI: no need to keep polling.
  bool get isFinal => isSuccess || isFailure || this == refund || this == chargeback;

  /// Rupiah symbol/colour hint used by the result screen.
  bool get isRefunded => this == refund || this == chargeback;
}

/// Fake customer details sent to Midtrans so the receipt carries a name and
/// e-mail. Mirrors Snap's `customer_details`.
class PaymentCustomer {
  const PaymentCustomer({
    required this.firstName,
    this.lastName,
    this.email,
    this.phone,
  });

  final String firstName;
  final String? lastName;
  final String? email;
  final String? phone;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'first_name': firstName,
        if (lastName != null && lastName!.isNotEmpty) 'last_name': lastName,
        if (email != null && email!.isNotEmpty) 'email': email,
        if (phone != null && phone!.isNotEmpty) 'phone': phone,
      };
}

/// One line of the order sent to Midtrans (`item_details`), which Snap echoes
/// in the VA/e-wallet instructions and in the receipt e-mail.
class PaymentItem {
  const PaymentItem({
    required this.id,
    required this.name,
    required this.price,
    this.quantity = 1,
  });

  final String id;
  final String name;

  /// Unit price in rupiah.
  final int price;
  final int quantity;

  int get total => price * quantity;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'name': name,
        'price': price,
        'quantity': quantity,
      };
}

/// A request for `POST /snap/v1/transactions`.
class PaymentRequest {
  const PaymentRequest({
    required this.orderId,
    required this.grossAmount,
    this.items = const <PaymentItem>[],
    this.customer,
    this.channels = const <PaymentChannel>[],
    this.finishUrl,
    this.unfinishUrl,
    this.errorUrl,
    this.expiryMinutes = 60,
  });

  /// BersihIn booking reference, e.g. `BR-1712345678901`. Midtrans requires
  /// it to be unique per merchant.
  final String orderId;

  /// Total charged in rupiah (must equal the sum of [items] when items are
  /// provided, otherwise Midtrans rejects the request).
  final int grossAmount;
  final List<PaymentItem> items;
  final PaymentCustomer? customer;

  /// Restricts the Snap page to these channels. Empty means "everything the
  /// merchant has enabled in the Midtrans dashboard".
  final List<PaymentChannel> channels;

  /// Redirect targets for the hosted Snap page / 3DS flow.
  final String? finishUrl;
  final String? unfinishUrl;
  final String? errorUrl;

  /// How long the VA / QRIS code stays payable.
  final int expiryMinutes;

  /// Sum of [items]; used to assert the request is consistent before sending.
  int get itemsTotal => items.fold(0, (sum, item) => sum + item.total);

  Map<String, dynamic> toJson() => <String, dynamic>{
        'transaction_details': <String, dynamic>{
          'order_id': orderId,
          'gross_amount': grossAmount,
        },
        if (items.isNotEmpty) 'item_details': items.map((i) => i.toJson()).toList(),
        if (customer != null) 'customer_details': customer!.toJson(),
        if (channels.isNotEmpty)
          'enabled_payments': channels.map((c) => c.code).toList(),
        if (finishUrl != null || unfinishUrl != null || errorUrl != null)
          'callbacks': <String, dynamic>{
            if (finishUrl != null) 'finish': finishUrl,
            if (unfinishUrl != null) 'unfinish': unfinishUrl,
            if (errorUrl != null) 'error': errorUrl,
          },
        'expiry': <String, dynamic>{
          'unit': 'minutes',
          'duration': expiryMinutes,
        },
      };
}

/// A concrete way to pay, as returned by Snap inside `actions` / `va_numbers`.
class PaymentInstruction {
  const PaymentInstruction({
    required this.kind,
    this.url,
    this.method,
    this.vaNumber,
    this.bank,
    this.billerCode,
    this.billKey,
    this.qrString,
    this.deeplinkUrl,
    this.expiryTime,
  });

  /// `redirect_url`, `deeplink_redirect`, `qr_code`, `virtual_account`.
  final String kind;

  /// Web URL to open in the WebView (`kind == redirect_url`).
  final String? url;

  /// Snap action name, e.g. `deeplink_redirect`, `generate_qr_code`.
  final String? method;

  /// VA number for bank transfers.
  final String? vaNumber;
  final String? bank;

  /// Mandiri Bill (echannel) uses a biller code + bill key instead of a VA.
  final String? billerCode;
  final String? billKey;

  /// Payload encoded into the locally rendered QRIS image.
  final String? qrString;

  /// `gopay://...` / `shopeepay://...` style app link.
  final String? deeplinkUrl;

  final DateTime? expiryTime;

  bool get isRedirect => url != null && url!.isNotEmpty;
  bool get isQr => qrString != null && qrString!.isNotEmpty;
  bool get isVirtualAccount => vaNumber != null || billKey != null;
}

/// Response of `POST /snap/v1/transactions`.
class PaymentResponse {
  const PaymentResponse({
    required this.orderId,
    required this.token,
    this.redirectUrl,
    this.instructions = const <PaymentInstruction>[],
  });

  final String orderId;

  /// Snap token, usable with Snap.js / mobile SDKs.
  final String token;

  /// Hosted Snap page. This is what the WebView opens for 3DS, VA
  /// instructions, QRIS and e-wallet redirects.
  final String? redirectUrl;

  final List<PaymentInstruction> instructions;

  /// First instruction that can be opened in a WebView.
  PaymentInstruction? get redirect {
    for (final instruction in instructions) {
      if (instruction.isRedirect) return instruction;
    }
    return null;
  }

  /// QRIS payload, when the customer picked QRIS.
  PaymentInstruction? get qr {
    for (final instruction in instructions) {
      if (instruction.isQr) return instruction;
    }
    return null;
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'order_id': orderId,
        'token': token,
        if (redirectUrl != null) 'redirect_url': redirectUrl,
      };
}

/// Response of `GET /v2/{orderId}/status` (and the shape of a webhook
/// notification body).
class TransactionStatusResponse {
  const TransactionStatusResponse({
    required this.orderId,
    required this.status,
    required this.grossAmount,
    this.statusCode,
    this.fraudStatus,
    this.paymentType,
    this.transactionId,
    this.transactionTime,
    this.settlementTime,
    this.expiryTime,
    this.vaNumbers = const <String>[],
    this.qrString,
    this.channel,
    this.raw = const <String, dynamic>{},
  });

  final String orderId;
  final TransactionStatus status;

  /// Amount in rupiah.
  final int grossAmount;

  /// Midtrans' HTTP-ish status code (`200`, `201`, `202`, `407`, ...).
  final String? statusCode;

  /// `accept` / `challenge` / `deny` for credit cards.
  final String? fraudStatus;
  final String? paymentType;
  final String? transactionId;
  final DateTime? transactionTime;
  final DateTime? settlementTime;
  final DateTime? expiryTime;

  /// Formatted VA numbers (`"12345678"`), one per bank.
  final List<String> vaNumbers;
  final String? qrString;
  final PaymentChannel? channel;

  /// Raw payload, kept for logging / debugging without another round-trip.
  final Map<String, dynamic> raw;

  bool get isSuccess => status.isSuccess;
  bool get isPending => status.isPending;
  bool get isFailure => status.isFailure;

  /// Parses a `gross_amount` that Midtrans sends as `"150000.00"`.
  static int parseAmount(Object? value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is num) return value.round();
    final text = value.toString().trim();
    final dotIndex = text.indexOf('.');
    final normalised = dotIndex == -1 ? text : text.substring(0, dotIndex);
    return int.tryParse(normalised) ?? 0;
  }

  /// Parses Midtrans' naive timestamps (`2024-04-05 14:32:11`, Jakarta time).
  static DateTime? parseDateTime(Object? value) {
    if (value == null) return null;
    final text = value.toString().trim();
    if (text.isEmpty) return null;
    return DateTime.tryParse(text.replaceFirst(' ', 'T'));
  }

  factory TransactionStatusResponse.fromJson(Map<String, dynamic> json) {
    final paymentType = json['payment_type'] as String?;
    final vaNumbers = <String>[];
    final rawVa = json['va_numbers'];
    if (rawVa is List) {
      for (final entry in rawVa) {
        if (entry is Map && entry['va_number'] != null) {
          vaNumbers.add(entry['va_number'].toString());
        }
      }
    }
    final permataVa = json['permata_va_number'];
    if (permataVa != null) vaNumbers.add(permataVa.toString());

    return TransactionStatusResponse(
      orderId: json['order_id']?.toString() ?? '',
      status: TransactionStatus.fromCode(json['transaction_status'] as String?),
      grossAmount: parseAmount(json['gross_amount']),
      statusCode: json['status_code']?.toString(),
      fraudStatus: json['fraud_status'] as String?,
      paymentType: paymentType,
      transactionId: json['transaction_id']?.toString(),
      transactionTime: parseDateTime(json['transaction_time']),
      settlementTime: parseDateTime(json['settlement_time']),
      expiryTime: TransactionStatusResponse.parseDateTime(json['expiry_time']),
      vaNumbers: vaNumbers,
      qrString: json['qr_string'] as String?,
      channel: PaymentChannel.fromCode(paymentType),
      raw: json,
    );
  }

  /// A `copyWith` narrow enough for the UI: it only needs to override the
  /// status after a client-side poll, keeping the rest of the payload.
  TransactionStatusResponse withStatus(TransactionStatus next) {
    return TransactionStatusResponse(
      orderId: orderId,
      status: next,
      grossAmount: grossAmount,
      statusCode: statusCode,
      fraudStatus: fraudStatus,
      paymentType: paymentType,
      transactionId: transactionId,
      transactionTime: transactionTime,
      settlementTime: settlementTime,
      expiryTime: expiryTime,
      vaNumbers: vaNumbers,
      qrString: qrString,
      channel: channel,
      raw: raw,
    );
  }
}

/// Thrown for any non-2xx Midtrans response so the UI can show one message.
class MidtransException implements Exception {
  const MidtransException(this.message, {this.statusCode, this.details});

  final String message;
  final int? statusCode;
  final String? details;

  @override
  String toString() =>
      'MidtransException($statusCode): $message${details == null ? '' : ' — $details'}';
}
