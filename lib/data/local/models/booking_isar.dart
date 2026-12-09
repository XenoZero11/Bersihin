import 'package:isar_community/isar.dart';

part 'booking_isar.g.dart';

/// Status draf lokal (belum pernah dikirim ke server).
const String draftStatus = 'draft';

/// Koleksi Isar untuk booking, termasuk draf yang belum tersinkron.
///
/// Status disimpan sebagai string agar aman terhadap perubahan skema dan mudah
/// dipetakan kembali ke `BookingStatus` (sealed class) di `mappers.dart`.
@collection
class BookingIsar {
  BookingIsar({
    required this.remoteId,
    required this.serviceName,
    required this.placeType,
    required this.placeSize,
    required this.scheduledAt,
    required this.totalPrice,
    this.status = draftStatus,
    this.cleanerName = '',
    this.addonIds = const <int>[],
    this.isSynced = false,
    this.createdAt,
    this.updatedAt,
  });

  /// Primary key lokal yang dibuat otomatis oleh Isar.
  Id id = Isar.autoIncrement;

  /// ID booking dari backend; untuk draf memakai UUID lokal.
  @Index(unique: true, replace: true)
  late String remoteId;

  late String serviceName;

  /// `kos_room`, `apartment`, atau `house`.
  late String placeType;

  /// Label ukuran tempat, mis. `Studio` atau `2 rooms`.
  late String placeSize;

  late DateTime scheduledAt;

  /// Total harga dalam rupiah.
  late int totalPrice;

  /// `draft`, `confirmed`, `cleaner_on_way`, `in_progress`, atau `completed`.
  @Index()
  String status = draftStatus;

  String cleanerName = '';

  /// ID auto-increment Isar dari `AddonIsar` yang dipilih.
  List<int> addonIds = const <int>[];

  /// `false` berarti baris masih menunggu di antrean sinkronisasi.
  @Index()
  bool isSynced = false;

  DateTime? createdAt;

  DateTime? updatedAt;
}
