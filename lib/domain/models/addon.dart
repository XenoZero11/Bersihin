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
    name: 'Fridge cleaning',
    description: 'Deep clean inside & out',
    price: 30000,
    iconPath: 'assets/icons/fridge_cleaning.svg',
  ),
  Addon(
    id: 'ironing',
    name: 'Ironing',
    description: 'Press & fold laundry',
    price: 25000,
    iconPath: 'assets/icons/ironing.svg',
  ),
  Addon(
    id: 'eco_supplies',
    name: 'Eco supplies',
    description: 'Green cleaning products',
    price: 15000,
    iconPath: 'assets/icons/eco_supplies.svg',
  ),
];