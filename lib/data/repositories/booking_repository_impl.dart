import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_client.dart';
import '../../core/api/api_result.dart';
import '../../domain/models/index.dart';
import '../../domain/repositories/booking_repository.dart';
import '../local/isar_service.dart';
import '../local/mappers.dart';
import '../local/models/booking_isar.dart';
import 'remote_json.dart';

/// Implementasi [BookingRepository] dengan Isar sebagai sumber kebenaran lokal.
///
/// Setiap booking — termasuk yang dibuat saat offline — ditulis ke Isar lebih
/// dulu (`isSynced = false` untuk draf). Bila server dapat dihubungi, draf
/// langsung dikirim dan id server menggantikan UUID lokal; bila tidak, draf
/// dibiarkan menunggu `SyncService`.
class BookingRepositoryImpl implements BookingRepository {
  BookingRepositoryImpl({required ApiClient apiClient, required IsarService isar})
      : _api = apiClient,
        _isar = isar;

  final ApiClient _api;
  final IsarService _isar;

  static const String path = '/bookings';

  bool get _networkDisabled => OfflineDetector.isPlaceholder(baseUrl);

  @override
  Future<List<Booking>> fetchBookings({bool forceRefresh = false}) async {
    final cached = await _isar.getBookings();

    // Cache tidak kosong dan pemanggil tidak memaksa: tampilkan cache seketika,
    // lalu segarkan dari server di latar belakang.
    if (!forceRefresh && cached.isNotEmpty) {
      if (!_networkDisabled) unawaited(_pull());
      return _toDomain(cached);
    }

    if (!_networkDisabled) {
      final pulled = await _pull();
      if (pulled != null) return _toDomain(pulled);
    }

    return _toDomain(cached);
  }

  @override
  Future<Booking?> fetchActiveBooking() async {
    final rows = await _isar.getBookings();
    for (final row in rows) {
      if (BookingStatusMapper.isDraft(row.status)) continue;
      if (row.status == BookingStatusMapper.completed) continue;
      return _one(row);
    }

    if (!_networkDisabled) {
      final pulled = await _pull();
      if (pulled != null) {
        for (final row in pulled) {
          if (BookingStatusMapper.isDraft(row.status)) continue;
          if (row.status == BookingStatusMapper.completed) continue;
          return _one(row);
        }
      }
    }
    return null;
  }

  @override
  Future<Booking?> findById(String bookingId) async {
    final id = bookingId.trim();
    if (id.isEmpty) return null;

    final cached = await _isar.getBooking(id);
    if (cached != null) return _one(cached);

    if (!_networkDisabled) {
      try {
        final response = await _api.get<dynamic>('$path/$id');
        final json = readObject(response.data);
        if (json != null) {
          final row = _parse(json);
          if (row != null) {
            await _isar.saveBooking(row);
            return await _one(row);
          }
        }
      } catch (error) {
        _log('findById', error);
      }
    }
    return null;
  }

  @override
  Future<Booking> createBooking({
    required Service service,
    required PlaceType placeType,
    required String placeSize,
    required DateTime scheduledAt,
    required List<Addon> addons,
    required PaymentMethod paymentMethod,
    required Address? address,
    String? accessNotes,
    int discount = 0,
  }) async {
    final addonTotal = addons.fold<int>(0, (sum, addon) => sum + addon.price);
    final total = service.basePrice + addonTotal - discount;
    final localId = _isar.newLocalId();
    final addonIds = await _persistAddons(addons);

    final draft = BookingIsar(
      remoteId: localId,
      serviceName: service.name,
      placeType: placeType.id,
      placeSize: placeSize,
      scheduledAt: scheduledAt,
      totalPrice: total < 0 ? 0 : total,
      status: draftStatus,
      cleanerName: '',
      addonIds: addonIds,
      isSynced: false,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    await _isar.saveBooking(draft);

    if (!_networkDisabled) {
      try {
        final response = await _api.post<dynamic>(path, data: <String, dynamic>{
          'service_id': service.id,
          'place_type': placeType.id,
          'place_size': placeSize,
          'scheduled_at': scheduledAt.toUtc().toIso8601String(),
          'addon_ids': addons.map((addon) => addon.id).toList(),
          'payment_method': paymentMethod.map(
            ewallet: (value) => value.id,
            virtualAccount: (value) => value.id,
            qris: (value) => value.id,
          ),
          'address_id': address?.id,
          'access_notes': accessNotes,
          'discount': discount,
          'total_price': draft.totalPrice,
          'client_id': localId,
        });

        final json = readObject(response.data);
        final serverId = json == null
            ? ''
            : readString(json, const ['id', 'booking_id', 'bookingId']);
        if (serverId.isNotEmpty) {
          await _isar.markSynced(localId, serverId: serverId);
          final synced = await _isar.getBooking(serverId);
          if (synced != null) return await _one(synced);
        }
      } catch (error) {
        // Gagal kirim bukan kegagalan alur: draf sudah tersimpan dan akan
        // dikirim ulang oleh SyncService.
        _log('createBooking', error);
      }
    }

    return _one(draft);
  }

  @override
  Future<void> updateStatus(String bookingId, BookingStatus status) async {
    final id = bookingId.trim();
    if (id.isEmpty) return;

    final row = await _isar.getBooking(id);
    if (row == null) return;

    final updated = BookingIsar(
      remoteId: row.remoteId,
      serviceName: row.serviceName,
      placeType: row.placeType,
      placeSize: row.placeSize,
      scheduledAt: row.scheduledAt,
      totalPrice: row.totalPrice,
      status: BookingStatusMapper.fromDomain(status),
      cleanerName: row.cleanerName,
      addonIds: row.addonIds,
      isSynced: row.isSynced,
      createdAt: row.createdAt,
      updatedAt: DateTime.now(),
    );
    await _isar.saveBooking(updated);

    if (_networkDisabled || !row.isSynced) return;
    try {
      await _api.patch<dynamic>(
        '$path/$id',
        data: <String, dynamic>{'status': updated.status},
      );
    } catch (error) {
      _log('updateStatus', error);
    }
  }

  /// Menarik daftar booking dari server lalu menyimpannya ke Isar.
  ///
  /// Draf lokal yang belum tersinkron sengaja tidak dihapus — server belum
  /// mengenalnya, jadi draf tersebut tetap menunggu di antrean.
  Future<List<BookingIsar>?> _pull() async {
    try {
      final response = await _api.get<dynamic>(path);
      final parsed = readObjectList(response.data)
          .map(_parse)
          .whereType<BookingIsar>()
          .toList();
      await _isar.saveBookings(parsed);
      return await _isar.getBookings();
    } catch (error) {
      _log('_pull', error);
      return null;
    }
  }

  Future<List<int>> _persistAddons(List<Addon> addons) async {
    if (addons.isEmpty) return const <int>[];
    await _isar.saveAddons(addons.map((addon) => addon.toIsar()).toList());
    final rows = await _isar.getAddonsByIds(
      addons.map((addon) => addon.id).toList(),
    );
    return rows.map((row) => row.id).toList();
  }

  BookingIsar? _parse(Map<dynamic, dynamic> json) {
    final id = readString(json, const ['id', 'booking_id', 'bookingId']);
    if (id.isEmpty) return null;

    final scheduled = readDateTime(
      json,
      const ['scheduled_at', 'scheduledAt', 'date'],
      fallback: DateTime.now(),
    );
    final status = readString(
      json,
      const ['status', 'booking_status'],
      fallback: BookingStatusMapper.confirmed,
    );
    return BookingIsar(
      remoteId: id,
      serviceName: readString(
        json,
        const ['service_name', 'serviceName', 'service'],
        fallback: 'Layanan',
      ),
      placeType: readString(
        json,
        const ['place_type', 'placeType', 'place'],
        fallback: readString(json, const ['place_type_id', 'placeTypeId']),
      ),
      placeSize: readString(json, const ['place_size', 'placeSize', 'size']),
      scheduledAt: scheduled ?? DateTime.now(),
      totalPrice: readInt(
        json,
        const ['total_price', 'totalPrice', 'total'],
      ),
      status: _normalizeStatus(status),
      cleanerName: readString(
        json,
        const ['cleaner_name', 'cleanerName', 'cleaner'],
      ),
      addonIds: const <int>[],
      isSynced: true,
      createdAt: readDateTime(json, const ['created_at', 'createdAt']) ??
          DateTime.now(),
      updatedAt: readDateTime(json, const ['updated_at', 'updatedAt']) ??
          DateTime.now(),
    );
  }

  String _normalizeStatus(String raw) {
    switch (raw) {
      case BookingStatusMapper.cleanerOnWay:
      case BookingStatusMapper.inProgress:
      case BookingStatusMapper.completed:
      case BookingStatusMapper.confirmed:
        return raw;
      case 'pending':
        return BookingStatusMapper.confirmed;
      case 'cancelled':
      case 'canceled':
        return BookingStatusMapper.completed;
      default:
        return BookingStatusMapper.confirmed;
    }
  }

  Future<List<Booking>> _toDomain(List<BookingIsar> rows) async {
    final result = <Booking>[];
    for (final row in rows) {
      result.add(await _one(row));
    }
    return result;
  }

  Future<Booking> _one(BookingIsar row) async {
    final addons = row.addonIds.isEmpty
        ? const <Addon>[]
        : (await _isar.getAddons()).where((addon) {
            return row.addonIds.contains(addon.id);
          }).map((addon) => addon.toDomain()).toList();

    final cleaner = row.cleanerName.isEmpty
        ? placeholderCleaner
        : Cleaner(
            id: row.cleanerName,
            name: row.cleanerName,
            rating: 0,
            jobsCompleted: 0,
            avatarUrl: '',
            isOnline: false,
          );

    return row.toDomain(cleaner: cleaner, addons: addons);
  }

  void _log(String action, Object error) {
    // ignore: avoid_print
    print('[BookingRepositoryImpl] $action gagal: $error');
  }
}

/// Provider repository booking.
final bookingRepositoryProvider = Provider<BookingRepository>((ref) {
  return BookingRepositoryImpl(
    apiClient: ref.watch(apiClientProvider),
    isar: ref.watch(isarServiceProvider),
  );
});
