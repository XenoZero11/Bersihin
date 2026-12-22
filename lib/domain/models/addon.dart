import 'package:freezed_annotation/freezed_annotation.dart';

part 'addon.freezed.dart';

@freezed
abstract class Addon with _$Addon {
  const factory Addon({
    required String id,
    required String name,
    required String description,
    required int price, // in rupiah
    required String iconPath,
  }) = _Addon;
}

const List<Addon> kAddons = [
  Addon(
    id: 'fridge_cleaning',
    name: 'Bersihkan kulkas',
    description: 'Bersih bagian dalam & luar',
    price: 30000,
    iconPath: 'assets/icons/fridge_cleaning.svg',
  ),
  Addon(
    id: 'ironing',
    name: 'Setrika',
    description: 'Setrika & lipat pakaian',
    price: 25000,
    iconPath: 'assets/icons/ironing.svg',
  ),
  Addon(
    id: 'eco_supplies',
    name: 'Perlengkapan eco',
    description: 'Sabun pembersih ramah lingkungan',
    price: 15000,
    iconPath: 'assets/icons/eco_supplies.svg',
  ),
];