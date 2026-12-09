import '../models/index.dart';

/// Kontrak data slot waktu (jam kedatangan cleaner).
abstract interface class TimeSlotRepository {
  /// Slot waktu untuk satu hari; bila [day] `null` seluruh slot diambil.
  Future<List<TimeSlot>> fetchTimeSlots({DateTime? day, bool forceRefresh = false});

  /// Menandai slot sebagai tidak tersedia setelah booking dibuat.
  Future<void> markUnavailable(String timeSlotId);
}
