import 'package:freezed_annotation/freezed_annotation.dart';

part 'place_type.freezed.dart';

@freezed
abstract class PlaceType with _$PlaceType {
  const factory PlaceType.kosRoom({
    required String id,
    required String name,
    required String subtitle,
    required List<String> options,
  }) = KosRoom;

  const factory PlaceType.apartment({
    required String id,
    required String name,
    required String subtitle,
    required List<String> options,
  }) = Apartment;

  const factory PlaceType.house({
    required String id,
    required String name,
    required String subtitle,
    required List<String> options,
  }) = House;
}

extension PlaceTypeX on PlaceType {
  String get displayName => when(
        kosRoom: (_, name, __, ___) => name,
        apartment: (_, name, __, ___) => name,
        house: (_, name, __, ___) => name,
      );

  String get subtitle => when(
        kosRoom: (_, __, subtitle, ___) => subtitle,
        apartment: (_, __, subtitle, ___) => subtitle,
        house: (_, __, subtitle, ___) => subtitle,
      );

  List<String> get options => when(
        kosRoom: (_, __, ___, options) => options,
        apartment: (_, __, ___, options) => options,
        house: (_, __, ___, options) => options,
      );

  String get id => when(
        kosRoom: (id, _, __, ___) => id,
        apartment: (id, _, __, ___) => id,
        house: (id, _, __, ___) => id,
      );
}

const List<PlaceType> kPlaceTypes = [
  PlaceType.kosRoom(
    id: 'kos_room',
    name: 'Kos / Room',
    subtitle: '1 room',
    options: ['1 room'],
  ),
  PlaceType.apartment(
    id: 'apartment',
    name: 'Apartment',
    subtitle: 'Studio & units',
    options: ['Studio', '1 room', '2 rooms', '3+ rooms'],
  ),
  PlaceType.house(
    id: 'house',
    name: 'House',
    subtitle: 'All sizes',
    options: ['Small', 'Medium', 'Large'],
  ),
];