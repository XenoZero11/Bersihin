import 'package:isar_community/isar.dart';

part 'service_isar.g.dart';

/// Koleksi Isar untuk layanan (service) yang di-cache dari API.
///
/// Model ini sengaja terpisah dari `Service` (freezed) karena generator Isar
/// membutuhkan kelas konkret dengan constructor tanpa nama. Pemetaan dilakukan
/// di `mappers.dart` sehingga lapisan UI tetap memakai model freezed.
@collection
class ServiceIsar {
  ServiceIsar({
    required this.remoteId,
    required this.name,
    required this.description,
    required this.basePrice,
    this.category = '',
    this.imageUrl = '',
    this.iconPath = '',
    this.isPopular = false,
    this.estimatedDuration = '',
    this.details = '',
    this.updatedAt,
  });

  /// Primary key lokal yang dibuat otomatis oleh Isar.
  Id id = Isar.autoIncrement;

  /// ID layanan dari backend (mis. `general_cleaning`).
  @Index(unique: true, replace: true)
  late String remoteId;

  late String name;

  late String description;

  /// Harga dasar dalam rupiah.
  late int basePrice;

  /// Kategori layanan; belum ada di model domain, ditambahkan agar skema
  /// selaras dengan kontrak API.
  String category = '';

  /// URL gambar dari API (aset lokal memakai `iconPath`).
  String imageUrl = '';

  /// Path aset ikon lokal (mis. `assets/icons/general_cleaning.svg`).
  String iconPath = '';

  bool isPopular = false;

  /// Perkiraan durasi, mis. `2-3 jam`.
  String estimatedDuration = '';

  /// Deskripsi lengkap.
  String details = '';

  /// Waktu cache terakhir diperbarui, dipakai untuk invalidasi.
  DateTime? updatedAt;
}
