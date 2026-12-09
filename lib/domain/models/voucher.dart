/// Model voucher / promo code.
///
/// Ditulis manual (tanpa freezed) agar dapat dipakai bersama oleh layer
/// domain, repository, dan UI tanpa urutan codegen khusus.
library;

/// Tipe potongan harga.
enum VoucherDiscountType {
  /// Potongan berupa persentase dari subtotal (0-100).
  percent('Persen'),

  /// Potongan berupa nominal rupiah tetap.
  fixed('Nominal');

  const VoucherDiscountType(this.displayName);

  final String displayName;

  static VoucherDiscountType fromName(String? raw) {
    return VoucherDiscountType.values.firstWhere(
      (type) => type.name == raw,
      orElse: () => VoucherDiscountType.percent,
    );
  }
}

/// Voucher yang bisa dipakai pada alur booking.
class Voucher {
  const Voucher({
    required this.code,
    required this.title,
    required this.description,
    required this.discountType,
    required this.value,
    this.minOrder = 0,
    this.maxDiscount,
    this.expiry,
    this.usageLimit = 0,
    this.usedCount = 0,
    this.applicableServices = const [],
    this.terms = const [],
    this.isActive = true,
  });

  /// Kode unik yang diketik pengguna, mis. "WELCOME20" (selalu uppercase).
  final String code;

  final String title;
  final String description;
  final VoucherDiscountType discountType;

  /// Nilai potongan: 20 berarti 20% bila [discountType] percent, atau
  /// Rp 50.000 bila [discountType] fixed.
  final int value;

  /// Minimal subtotal agar voucher bisa dipakai (0 = tanpa minimum).
  final int minOrder;

  /// Batas maksimal potongan untuk tipe persen (null = tanpa batas).
  final int? maxDiscount;

  /// Tanggal kedaluwarsa (null = tanpa kedaluwarsa).
  final DateTime? expiry;

  /// Batas pemakaian total (0 = tanpa batas).
  final int usageLimit;

  final int usedCount;

  /// ID layanan yang berlaku. Kosong berarti berlaku untuk semua layanan.
  final List<String> applicableServices;

  /// Syarat & ketentuan singkat untuk ditampilkan di kartu voucher.
  final List<String> terms;

  final bool isActive;

  bool get isExpired {
    final exp = expiry;
    return exp != null && exp.isBefore(DateTime.now());
  }

  bool get isQuotaExhausted => usageLimit > 0 && usedCount >= usageLimit;

  /// Sisa pemakaian; null berarti tanpa batas.
  int? get remainingUses =>
      usageLimit == 0 ? null : (usageLimit - usedCount).clamp(0, usageLimit);

  bool get isUsable => isActive && !isExpired && !isQuotaExhausted;

  /// Voucher berlaku untuk layanan tertentu?
  bool appliesToService(String? serviceId) {
    if (applicableServices.isEmpty) return true;
    if (serviceId == null) return false;
    return applicableServices.contains(serviceId);
  }

  /// Label potongan siap tampil: "20%" atau "Rp 50.000".
  String get discountLabel {
    if (discountType == VoucherDiscountType.percent) {
      return '${value.toStringAsFixed(value.truncateToDouble() == value ? 0 : 1)}%';
    }
    final digits = value.toString();
    final buffer = StringBuffer('Rp ');
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) buffer.write('.');
      buffer.write(digits[i]);
    }
    return buffer.toString();
  }

  /// Hitung potongan untuk subtotal tertentu.
  ///
  /// Mengembalikan 0 bila voucher tidak memenuhi syarat; potongan tidak
  /// pernah melebihi subtotal.
  int discountFor(int subtotal, {String? serviceId}) {
    if (!isUsable) return 0;
    if (subtotal < minOrder) return 0;
    if (!appliesToService(serviceId)) return 0;

    int raw;
    if (discountType == VoucherDiscountType.percent) {
      raw = (subtotal * value) ~/ 100;
      final cap = maxDiscount;
      if (cap != null && raw > cap) raw = cap;
    } else {
      raw = value;
    }
    if (raw > subtotal) raw = subtotal;
    return raw < 0 ? 0 : raw;
  }

  /// Total bersih setelah voucher.
  int totalAfter(int subtotal, {String? serviceId}) {
    final after = subtotal - discountFor(subtotal, serviceId: serviceId);
    return after < 0 ? 0 : after;
  }

  Voucher copyWith({
    String? code,
    String? title,
    String? description,
    VoucherDiscountType? discountType,
    int? value,
    int? minOrder,
    int? maxDiscount,
    DateTime? expiry,
    int? usageLimit,
    int? usedCount,
    List<String>? applicableServices,
    List<String>? terms,
    bool? isActive,
  }) {
    return Voucher(
      code: code ?? this.code,
      title: title ?? this.title,
      description: description ?? this.description,
      discountType: discountType ?? this.discountType,
      value: value ?? this.value,
      minOrder: minOrder ?? this.minOrder,
      maxDiscount: maxDiscount ?? this.maxDiscount,
      expiry: expiry ?? this.expiry,
      usageLimit: usageLimit ?? this.usageLimit,
      usedCount: usedCount ?? this.usedCount,
      applicableServices: applicableServices ?? this.applicableServices,
      terms: terms ?? this.terms,
      isActive: isActive ?? this.isActive,
    );
  }

  Map<String, dynamic> toJson() => {
        'code': code,
        'title': title,
        'description': description,
        'discountType': discountType.name,
        'value': value,
        'minOrder': minOrder,
        'maxDiscount': maxDiscount,
        'expiry': expiry?.toIso8601String(),
        'usageLimit': usageLimit,
        'usedCount': usedCount,
        'applicableServices': applicableServices,
        'terms': terms,
        'isActive': isActive,
      };

  factory Voucher.fromJson(Map<String, dynamic> json) {
    return Voucher(
      code: (json['code'] as String? ?? '').toUpperCase(),
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      discountType: VoucherDiscountType.fromName(json['discountType'] as String?),
      value: (json['value'] as num?)?.toInt() ?? 0,
      minOrder: (json['minOrder'] as num?)?.toInt() ?? 0,
      maxDiscount: (json['maxDiscount'] as num?)?.toInt(),
      expiry: json['expiry'] is String
          ? DateTime.tryParse(json['expiry'] as String)
          : null,
      usageLimit: (json['usageLimit'] as num?)?.toInt() ?? 0,
      usedCount: (json['usedCount'] as num?)?.toInt() ?? 0,
      applicableServices:
          (json['applicableServices'] as List<dynamic>? ?? const [])
              .map((item) => item.toString())
              .toList(),
      terms: (json['terms'] as List<dynamic>? ?? const [])
          .map((item) => item.toString())
          .toList(),
      isActive: json['isActive'] as bool? ?? true,
    );
  }

  @override
  String toString() => 'Voucher($code, $discountLabel)';

  @override
  bool operator ==(Object other) =>
      other is Voucher &&
      other.code == code &&
      other.value == value &&
      other.discountType == discountType &&
      other.usedCount == usedCount &&
      other.isActive == isActive;

  @override
  int get hashCode => Object.hash(code, value, discountType, usedCount, isActive);
}

/// Hasil validasi kode voucher.
class VoucherValidation {
  const VoucherValidation({
    required this.isValid,
    this.voucher,
    this.discount = 0,
    this.message = '',
  });
  const VoucherValidation.invalid(this.message, {this.voucher})
      : isValid = false,
        discount = 0;

  final bool isValid;
  final Voucher? voucher;

  /// Nominal potongan bila valid.
  final int discount;

  /// Pesan error/penjelasan bahasa Indonesia.
  final String message;

  @override
  String toString() =>
      'VoucherValidation(valid: $isValid, discount: $discount, $message)';
}

/// Contoh voucher untuk data awal (sebelum backend siap).
///
/// Kode `WELCOME20`, `SAVE50`, dan `FREECLEAN` sengaja sama dengan
/// `User.vouchers` pada `user_provider.dart`.
final List<Voucher> kSeedVouchers = [
  Voucher(
    code: 'WELCOME20',
    title: 'Diskon Pengguna Baru',
    description: 'Potongan 20% untuk pembersihan pertamamu.',
    discountType: VoucherDiscountType.percent,
    value: 20,
    minOrder: 50000,
    maxDiscount: 30000,
    expiry: DateTime(2027, 12, 31),
    usageLimit: 1,
    terms: const [
      'Minimum transaksi Rp 50.000',
      'Maksimal potongan Rp 30.000',
      'Berlaku sekali per akun',
    ],
  ),
  Voucher(
    code: 'SAVE50',
    title: 'Hemat Rp 50.000',
    description: 'Potongan langsung Rp 50.000 untuk pembersihan besar.',
    discountType: VoucherDiscountType.fixed,
    value: 50000,
    minOrder: 150000,
    expiry: DateTime(2027, 6, 30),
    usageLimit: 3,
    usedCount: 1,
    terms: const [
      'Minimum transaksi Rp 150.000',
      'Berlaku untuk semua layanan',
    ],
  ),
  Voucher(
    code: 'FREECLEAN',
    title: 'Gratis Bersih Kamar',
    description: 'Potongan hingga Rp 90.000 untuk layanan general cleaning.',
    discountType: VoucherDiscountType.percent,
    value: 100,
    minOrder: 90000,
    maxDiscount: 90000,
    expiry: DateTime(2027, 3, 31),
    usageLimit: 1,
    applicableServices: const ['general_cleaning'],
    terms: const [
      'Hanya untuk General Cleaning',
      'Maksimal potongan Rp 90.000',
    ],
  ),
];
