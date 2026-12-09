import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar_community/isar.dart';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

import 'models/addon_isar.dart';
import 'models/address_isar.dart';
import 'models/booking_isar.dart';
import 'models/payment_method_isar.dart';
import 'models/service_isar.dart';
import 'models/time_slot_isar.dart';
import 'models/user_isar.dart';

/// Penyimpanan lokal (offline-first) berbasis Isar.
///
/// Satu instance dipakai bersama seluruh aplikasi lewat [isarServiceProvider].
/// Database dibuka secara *lazy* pada pemakaian pertama sehingga `main()` cukup
/// memanggil [init] sekali tanpa memblokir render awal bila gagal.
///
/// Semua metode baca/tulis aman dipanggil saat database belum siap: hasilnya
/// kosong/`false` dan kesalahan dicatat lewat [debugPrint]. Lapisan repository
/// memanfaatkan perilaku ini untuk jatuh ke mode "tanpa cache" di lingkungan
/// pengujian atau ketika penyimpanan perangkat tidak tersedia.
class IsarService {
  IsarService({Isar? isar}) : _isar = isar;

  static const String _dbName = 'bersihin';

  final Uuid _uuid = const Uuid();

  Isar? _isar;

  /// Instance Isar, atau `null` bila belum dibuka.
  Isar? get isar => _isar;

  /// `true` bila database sudah terbuka dan bisa dipakai.
  bool get isOpen => _isar != null;

  /// Membuka database di direktori dokumen aplikasi.
  ///
  /// Bila [directory] diberikan (dipakai pengujian), direktori tersebut yang
  /// dipakai alih-alih `getApplicationDocumentsDirectory()`.
  Future<void> init({String? directory, bool inspector = false}) async {
    if (_isar != null) return;

    final dir = directory ?? (await getApplicationDocumentsDirectory()).path;
    _isar = await Isar.open(
      const <CollectionSchema<dynamic>>[
        ServiceIsarSchema,
        AddonIsarSchema,
        BookingIsarSchema,
        TimeSlotIsarSchema,
        UserIsarSchema,
      ],
      directory: dir,
      name: _dbName,
      inspector: inspector,
    );
  }

  /// Menutup database (dipakai pengujian dan saat aplikasi dimatikan).
  Future<void> close() async {
    final db = _isar;
    _isar = null;
    if (db != null && db.isOpen) {
      await db.close();
    }
  }

  /// Menghapus seluruh data lokal.
  Future<void> clearAll() async {
    final db = _isar;
    if (db == null) return;
    try {
      await db.writeTxn(() async {
        await db.serviceIsars.clear();
        await db.addonIsars.clear();
        await db.bookingIsars.clear();
        await db.timeSlotIsars.clear();
        await db.userIsars.clear();
      });
    } catch (error) {
      _warn('clearAll', error);
    }
  }

  // -------------------------------------------------------------------------
  // Service
  // -------------------------------------------------------------------------

  /// Menyimpan (upsert) daftar layanan hasil tarikan API.
  Future<void> saveServices(List<ServiceIsar> services) async {
    final db = _isar;
    if (db == null || services.isEmpty) return;
    try {
      await db.writeTxn(() => db.serviceIsars.putAll(services));
    } catch (error) {
      _warn('saveServices', error);
    }
  }

  /// Seluruh layanan dari cache, diurutkan menurut nama.
  Future<List<ServiceIsar>> getServices() async {
    final db = _isar;
    if (db == null) return const <ServiceIsar>[];
    try {
      return await db.serviceIsars.where().sortByName().findAll();
    } catch (error) {
      _warn('getServices', error);
      return const <ServiceIsar>[];
    }
  }

  /// Satu layanan berdasarkan id backend.
  Future<ServiceIsar?> getService(String remoteId) async {
    final db = _isar;
    if (db == null) return null;
    try {
      return await db.serviceIsars
          .filter()
          .remoteIdEqualTo(remoteId)
          .findFirst();
    } catch (error) {
      _warn('getService', error);
      return null;
    }
  }

  /// Waktu cache layanan terakhir diperbarui.
  Future<DateTime?> servicesUpdatedAt() async {
    final db = _isar;
    if (db == null) return null;
    try {
      final services = await db.serviceIsars.where().findAll();
      if (services.isEmpty) return null;
      return services
          .map((service) => service.updatedAt)
          .whereType<DateTime>()
          .fold<DateTime?>(
            null,
            (latest, value) =>
                latest == null || value.isAfter(latest) ? value : latest,
          );
    } catch (error) {
      _warn('servicesUpdatedAt', error);
      return null;
    }
  }

  // -------------------------------------------------------------------------
  // Addon
  // -------------------------------------------------------------------------

  Future<void> saveAddons(List<AddonIsar> addons) async {
    final db = _isar;
    if (db == null || addons.isEmpty) return;
    try {
      await db.writeTxn(() => db.addonIsars.putAll(addons));
    } catch (error) {
      _warn('saveAddons', error);
    }
  }

  Future<List<AddonIsar>> getAddons() async {
    final db = _isar;
    if (db == null) return const <AddonIsar>[];
    try {
      return await db.addonIsars.where().sortByName().findAll();
    } catch (error) {
      _warn('getAddons', error);
      return const <AddonIsar>[];
    }
  }

  Future<AddonIsar?> getAddon(String remoteId) async {
    final db = _isar;
    if (db == null) return null;
    try {
      return await db.addonIsars.filter().remoteIdEqualTo(remoteId).findFirst();
    } catch (error) {
      _warn('getAddon', error);
      return null;
    }
  }

  /// Mengambil beberapa add-on sekaligus berdasarkan id backend.
  Future<List<AddonIsar>> getAddonsByIds(List<String> remoteIds) async {
    final db = _isar;
    if (db == null || remoteIds.isEmpty) return const <AddonIsar>[];
    try {
      return await db.addonIsars
          .filter()
          .anyOf(remoteIds, (q, String id) => q.remoteIdEqualTo(id))
          .findAll();
    } catch (error) {
      _warn('getAddonsByIds', error);
      return const <AddonIsar>[];
    }
  }

  /// Waktu cache add-on terakhir diperbarui.
  Future<DateTime?> addonsUpdatedAt() async {
    final db = _isar;
    if (db == null) return null;
    try {
      final addons = await db.addonIsars.where().findAll();
      if (addons.isEmpty) return null;
      return addons
          .map((addon) => addon.updatedAt)
          .whereType<DateTime>()
          .fold<DateTime?>(
            null,
            (latest, value) =>
                latest == null || value.isAfter(latest) ? value : latest,
          );
    } catch (error) {
      _warn('addonsUpdatedAt', error);
      return null;
    }
  }

  // -------------------------------------------------------------------------
  // TimeSlot
  // -------------------------------------------------------------------------

  Future<void> saveTimeSlots(List<TimeSlotIsar> slots) async {
    final db = _isar;
    if (db == null || slots.isEmpty) return;
    try {
      await db.writeTxn(() => db.timeSlotIsars.putAll(slots));
    } catch (error) {
      _warn('saveTimeSlots', error);
    }
  }

  /// Slot waktu pada satu hari (bila [day] diberikan) atau seluruhnya.
  Future<List<TimeSlotIsar>> getTimeSlots({DateTime? day}) async {
    final db = _isar;
    if (db == null) return const <TimeSlotIsar>[];
    try {
      final query = db.timeSlotIsars.where().sortByDateTime();
      if (day == null) return await query.findAll();
      final start = DateTime(day.year, day.month, day.day);
      final end = start.add(const Duration(days: 1));
      return await db.timeSlotIsars
          .filter()
          .dateTimeBetween(start, end)
          .findAll();
    } catch (error) {
      _warn('getTimeSlots', error);
      return const <TimeSlotIsar>[];
    }
  }

  // -------------------------------------------------------------------------
  // Booking
  // -------------------------------------------------------------------------

  /// Menyimpan booking (draf maupun hasil server) berdasarkan [BookingIsar.remoteId].
  Future<void> saveBooking(BookingIsar booking) async {
    final db = _isar;
    if (db == null) return;
    try {
      await db.writeTxn(() => db.bookingIsars.put(booking));
    } catch (error) {
      _warn('saveBooking', error);
    }
  }

  Future<void> saveBookings(List<BookingIsar> bookings) async {
    final db = _isar;
    if (db == null || bookings.isEmpty) return;
    try {
      await db.writeTxn(() => db.bookingIsars.putAll(bookings));
    } catch (error) {
      _warn('saveBookings', error);
    }
  }

  /// Seluruh booking, terbaru lebih dulu.
  Future<List<BookingIsar>> getBookings() async {
    final db = _isar;
    if (db == null) return const <BookingIsar>[];
    try {
      return await db.bookingIsars
          .where()
          .sortByScheduledAtDesc()
          .findAll();
    } catch (error) {
      _warn('getBookings', error);
      return const <BookingIsar>[];
    }
  }

  Future<BookingIsar?> getBooking(String bookingId) async {
    final db = _isar;
    if (db == null) return null;
    try {
      return await db.bookingIsars
          .filter()
          .remoteIdEqualTo(bookingId)
          .findFirst();
    } catch (error) {
      _warn('getBooking', error);
      return null;
    }
  }

  /// Booking yang belum tersinkron ke server — inti antrean sinkronisasi.
  Future<List<BookingIsar>> getUnsyncedBookings() async {
    final db = _isar;
    if (db == null) return const <BookingIsar>[];
    try {
      return await db.bookingIsars
          .filter()
          .isSyncedEqualTo(false)
          .sortByCreatedAt()
          .findAll();
    } catch (error) {
      _warn('getUnsyncedBookings', error);
      return const <BookingIsar>[];
    }
  }

  /// Menandai booking sebagai sudah ada di server.
  ///
  /// [serverId] mengisi [BookingIsar.remoteId] bila draf lokal mendapat id baru
  /// dari backend (draf semula memakai UUID lokal).
  Future<void> markSynced(String bookingId, {String? serverId}) async {
    final db = _isar;
    if (db == null) return;
    try {
      await db.writeTxn(() async {
        final booking =
            await db.bookingIsars.filter().remoteIdEqualTo(bookingId).findFirst();
        if (booking == null) return;
        booking
          ..isSynced = true
          ..updatedAt = DateTime.now();
        if (serverId != null && serverId.isNotEmpty) {
          booking.remoteId = serverId;
        }
        await db.bookingIsars.put(booking);
      });
    } catch (error) {
      _warn('markSynced', error);
    }
  }

  Future<void> deleteBooking(String bookingId) async {
    final db = _isar;
    if (db == null) return;
    try {
      await db.writeTxn(() async {
        final booking = await db.bookingIsars
            .filter()
            .remoteIdEqualTo(bookingId)
            .findFirst();
        if (booking != null) {
          await db.bookingIsars.delete(booking.id);
        }
      });
    } catch (error) {
      _warn('deleteBooking', error);
    }
  }

  // -------------------------------------------------------------------------
  // User
  // -------------------------------------------------------------------------

  /// Menyimpan profil beserta alamat dan metode pembayaran.
  Future<void> saveUser(UserIsar user) async {
    final db = _isar;
    if (db == null) return;
    try {
      await db.writeTxn(() async {
        final existing = await db.userIsars
            .filter()
            .remoteIdEqualTo(user.remoteId)
            .findFirst();
        if (existing != null) {
          user.id = existing.id;
        }
        user.updatedAt = DateTime.now();
        await db.userIsars.put(user);
      });
    } catch (error) {
      _warn('saveUser', error);
    }
  }

  Future<UserIsar?> getUser() async {
    final db = _isar;
    if (db == null) return null;
    try {
      return await db.userIsars
          .filter()
          .remoteIdEqualTo(singletonId)
          .findFirst();
    } catch (error) {
      _warn('getUser', error);
      return null;
    }
  }

  Future<List<AddressIsar>> getAddresses() async {
    final user = await getUser();
    return user?.addresses ?? const <AddressIsar>[];
  }

  Future<List<PaymentMethodIsar>> getPaymentMethods() async {
    final user = await getUser();
    return user?.paymentMethods ?? const <PaymentMethodIsar>[];
  }

  // -------------------------------------------------------------------------
  // Bantuan
  // -------------------------------------------------------------------------

  /// ID lokal baru untuk draf booking (dipakai sebelum server memberi id).
  String newLocalId() => _uuid.v4();

  void _warn(String method, Object error) {
    debugPrint('IsarService.$method gagal: $error');
  }
}

/// Provider tunggal [IsarService].
final isarServiceProvider = Provider<IsarService>((ref) => IsarService());
