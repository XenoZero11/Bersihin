import 'package:freezed_annotation/freezed_annotation.dart';

part 'promo.freezed.dart';

@freezed
abstract class Promo with _$Promo {
  const factory Promo({
    required String id,
    required String title,
    required String description,
    required int discountPercent,
    @Default(0) int flatDiscount,
    required int minOrder,
    DateTime? expiryDate,
    String? imageUrl,
    required bool isActive,
    String? applicableServiceId, // null = semua layanan
  }) = _Promo;
}

final List<Promo> kPromos = [
  Promo(
    id: 'welcome20',
    title: 'Selamat Datang 20%',
    description: 'Diskon 20% untuk pemesanan pertama Anda. Berlaku untuk semua layanan.',
    discountPercent: 20,
    minOrder: 100000,
    expiryDate: DateTime(2027, 12, 31),
    imageUrl: 'assets/images/promo_welcome.png',
    isActive: true,
    applicableServiceId: null,
  ),
  Promo(
    id: 'deep15',
    title: 'Deep Cleaning 15%',
    description: 'Hemat 15% untuk layanan Deep Cleaning. Cocok untuk pembersihan menyeluruh.',
    discountPercent: 15,
    minOrder: 150000,
    expiryDate: DateTime(2027, 6, 30),
    imageUrl: 'assets/images/promo_deep.png',
    isActive: true,
    applicableServiceId: 'deep_cleaning',
  ),
  Promo(
    id: 'weekend10',
    title: 'Weekend Special 10%',
    description: 'Pesan di hari Sabtu/Minggu dapat diskon 10% untuk semua layanan.',
    discountPercent: 10,
    minOrder: 80000,
    expiryDate: DateTime(2027, 3, 31),
    imageUrl: 'assets/images/promo_weekend.png',
    isActive: true,
    applicableServiceId: null,
  ),
  Promo(
    id: 'ac50k',
    title: 'AC Cleaning Hemat 50rb',
    description: 'Potongan langsung Rp50.000 untuk layanan AC Cleaning per unit.',
    discountPercent: 0,
    flatDiscount: 50000,
    minOrder: 75000,
    expiryDate: DateTime(2027, 5, 31),
    imageUrl: 'assets/images/promo_ac.png',
    isActive: true,
    applicableServiceId: 'ac_cleaning',
  ),
];

// Helper untuk hitung diskon
int calculatePromoDiscount(Promo promo, int subtotal, {String? serviceId}) {
  if (!promo.isActive) return 0;
  if (promo.expiryDate != null && DateTime.now().isAfter(promo.expiryDate!)) return 0;
  if (subtotal < promo.minOrder) return 0;
  if (promo.applicableServiceId != null && promo.applicableServiceId != serviceId) {
    return 0;
  }

  final value = promo.discountPercent > 0
      ? (subtotal * promo.discountPercent / 100).round()
      : promo.flatDiscount;

  // Diskon tidak boleh melebihi subtotal.
  if (value <= 0) return 0;
  return value > subtotal ? subtotal : value;
}

bool isPromoEligible(Promo promo, int subtotal, {String? serviceId}) {
  return calculatePromoDiscount(promo, subtotal, serviceId: serviceId) > 0;
}