import 'package:isar_community/isar.dart';

part 'addon_isar.g.dart';

/// Koleksi Isar untuk add-on yang di-cache dari API.
@collection
class AddonIsar {
  AddonIsar({
    required this.remoteId,
    required this.name,
    required this.price,
    this.description = '',
    this.iconPath = '',
    this.updatedAt,
  });

  /// Primary key lokal yang dibuat otomatis oleh Isar.
  Id id = Isar.autoIncrement;

  /// ID add-on dari backend (mis. `fridge_cleaning`).
  @Index(unique: true, replace: true)
  late String remoteId;

  late String name;

  /// Harga add-on dalam rupiah.
  late int price;

  String description = '';

  /// Path aset ikon lokal.
  String iconPath = '';

  DateTime? updatedAt;
}
