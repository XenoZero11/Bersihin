import 'package:isar_community/isar.dart';

part 'time_slot_isar.g.dart';

/// Koleksi Isar untuk slot waktu yang tersedia.
@collection
class TimeSlotIsar {
  TimeSlotIsar({
    required this.remoteId,
    required this.dateTime,
    this.isAvailable = true,
    this.updatedAt,
  });

  /// Primary key lokal yang dibuat otomatis oleh Isar.
  Id id = Isar.autoIncrement;

  /// ID slot dari backend (mis. `slot_1`) atau hasil turunan waktu.
  @Index(unique: true, replace: true)
  late String remoteId;

  @Index()
  late DateTime dateTime;

  bool isAvailable = true;

  DateTime? updatedAt;
}
