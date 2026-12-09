import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_client.dart';
import '../../core/api/api_result.dart';
import '../../domain/models/index.dart';
import '../../domain/repositories/time_slot_repository.dart';
import '../local/isar_service.dart';
import '../local/models/time_slot_isar.dart';
import '../local/mappers.dart';
import 'remote_json.dart';

/// Implementasi [TimeSlotRepository] berbasis API + cache Isar.
///
/// Slot waktu cepat berubah (orang lain bisa memesan lebih dulu), jadi TTL
/// cache-nya pendek ([CacheTtl.timeSlots]) dan [markUnavailable] langsung
/// menulis ke cache supaya slot yang baru dipakai tidak muncul lagi.
class TimeSlotRepositoryImpl implements TimeSlotRepository {
  TimeSlotRepositoryImpl({
    required ApiClient apiClient,
    required IsarService isar,
  })  : _api = apiClient,
        _isar = isar;

  final ApiClient _api;
  final IsarService _isar;

  /// Endpoint ketersediaan slot; `?date=` dipakai bila [day] diberikan.
  static const String path = '/time-slots';

  bool get _networkDisabled => OfflineDetector.isPlaceholder(baseUrl);

  @override
  Future<List<TimeSlot>> fetchTimeSlots({
    DateTime? day,
    bool forceRefresh = false,
  }) async {
    final cached = await _isar.getTimeSlots(day: day);

    if (!forceRefresh && _isFresh(cached)) {
      return _sorted(cached).map((row) => row.toDomain()).toList();
    }

    if (!_networkDisabled) {
      try {
        final query =
            day == null ? null : <String, dynamic>{'date': _dateKey(day)};
        final response = await _api.get<dynamic>(path, queryParameters: query);
        final rows = readObjectList(response.data).map(_parse).toList()
          ..removeWhere((row) => row.remoteId.isEmpty);
        if (rows.isNotEmpty) {
          await _isar.saveTimeSlots(rows);
          return _sorted(rows).map((row) => row.toDomain()).toList();
        }
      } catch (error) {
        _log('fetchTimeSlots', error);
      }
    }

    if (cached.isNotEmpty) {
      return _sorted(cached).map((row) => row.toDomain()).toList();
    }

    // Belum ada data sama sekali: pakai jadwal bawaan supaya pemilih jam tetap
    // bisa dipakai, lalu geser tanggalnya ke hari yang diminta.
    final seeds = _seedFor(day);
    await _isar.saveTimeSlots(seeds);
    return _sorted(seeds).map((row) => row.toDomain()).toList();
  }

  @override
  Future<void> markUnavailable(String timeSlotId) async {
    final id = timeSlotId.trim();
    if (id.isEmpty) return;

    final rows = await _isar.getTimeSlots();
    for (final row in rows) {
      if (row.remoteId != id) continue;
      // `remoteId` bertanda unik + replace, jadi menulis ulang baris dengan id
      // yang sama akan memperbarui slot tersebut di cache.
      await _isar.saveTimeSlots(<TimeSlotIsar>[
        TimeSlotIsar(
          remoteId: row.remoteId,
          dateTime: row.dateTime,
          isAvailable: false,
          updatedAt: DateTime.now(),
        ),
      ]);
      return;
    }
  }

  bool _isFresh(List<TimeSlotIsar> rows) {
    if (rows.isEmpty) return false;
    DateTime newest = DateTime.fromMillisecondsSinceEpoch(0);
    for (final row in rows) {
      final updated = row.updatedAt;
      if (updated != null && updated.isAfter(newest)) newest = updated;
    }
    if (newest.millisecondsSinceEpoch == 0) return false;
    return DateTime.now().difference(newest) <= CacheTtl.timeSlots;
  }

  List<TimeSlotIsar> _sorted(List<TimeSlotIsar> rows) {
    return List<TimeSlotIsar>.from(rows)
      ..sort((a, b) => a.dateTime.compareTo(b.dateTime));
  }

  TimeSlotIsar _parse(Map<dynamic, dynamic> json) {
    final parsed = readDateTime(
      json,
      const ['date_time', 'dateTime', 'start_time', 'time'],
    );
    return TimeSlotIsar(
      remoteId: readString(json, const ['id', 'slot_id', 'slotId']),
      dateTime: parsed ?? DateTime.now(),
      isAvailable: readBool(
        json,
        const ['is_available', 'isAvailable', 'available'],
        fallback: true,
      ),
      updatedAt:
          readDateTime(json, const ['updated_at', 'updatedAt']) ?? DateTime.now(),
    );
  }

  /// Jadwal bawaan (`kTimeSlots`) yang tanggalnya dipindah ke [day].
  List<TimeSlotIsar> _seedFor(DateTime? day) {
    final target = day ?? DateTime.now();
    final base = DateTime(target.year, target.month, target.day);
    return kTimeSlots.map((slot) {
      final offset = slot.dateTime.difference(
        DateTime(2024, 5, 17),
      ).inDays;
      return TimeSlotIsar(
        remoteId: slot.id,
        dateTime: DateTime(
          base.year,
          base.month,
          base.day + offset,
          slot.dateTime.hour,
          slot.dateTime.minute,
        ),
        isAvailable: slot.isAvailable,
        updatedAt: DateTime.now(),
      );
    }).toList();
  }

  String _dateKey(DateTime day) {
    final month = day.month.toString().padLeft(2, '0');
    final date = day.day.toString().padLeft(2, '0');
    return '${day.year}-$month-$date';
  }

  void _log(String action, Object error) {
    // ignore: avoid_print
    print('[TimeSlotRepositoryImpl] $action gagal: $error');
  }
}

/// Provider repository slot waktu.
final timeSlotRepositoryProvider = Provider<TimeSlotRepository>((ref) {
  return TimeSlotRepositoryImpl(
    apiClient: ref.watch(apiClientProvider),
    isar: ref.watch(isarServiceProvider),
  );
});
