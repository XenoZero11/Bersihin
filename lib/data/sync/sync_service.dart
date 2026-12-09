import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_client.dart';
import '../../core/api/api_result.dart';
import '../../core/network/connectivity_service.dart';
import '../../domain/repositories/addon_repository.dart';
import '../../domain/repositories/booking_repository.dart';
import '../../domain/repositories/service_repository.dart';
import '../../domain/repositories/time_slot_repository.dart';
import '../../domain/repositories/user_repository.dart';
import '../local/isar_service.dart';
import '../local/mappers.dart';
import '../repositories/addon_repository_impl.dart';
import '../repositories/booking_repository_impl.dart';
import '../repositories/remote_json.dart';
import '../repositories/service_repository_impl.dart';
import '../repositories/time_slot_repository_impl.dart';
import '../repositories/user_repository_impl.dart';

/// Hasil satu siklus sinkronisasi.
class SyncResult {
  const SyncResult({
    this.pushed = 0,
    this.pulledBookings = false,
    this.pulledServices = false,
    this.pulledProfile = false,
    this.skipped = false,
    this.error,
  });

  /// Jumlah draf lokal yang berhasil dikirim ke server.
  final int pushed;

  /// `true` bila daftar booking disegarkan dari server.
  final bool pulledBookings;

  /// `true` bila layanan/add-on/slot disegarkan dari server.
  final bool pulledServices;

  /// `true` bila profil digabung dengan data server.
  final bool pulledProfile;

  /// `true` bila siklus dilewati karena offline atau backend tiruan.
  final bool skipped;

  /// Pesan kegagalan yang tidak fatal; siklus berikutnya mencoba lagi.
  final String? error;

  @override
  String toString() => 'SyncResult(pushed: $pushed, bookings: $pulledBookings, '
      'services: $pulledServices, profile: $pulledProfile, '
      'skipped: $skipped, error: $error)';
}

/// Sinkronisasi dua arah antara Isar lokal dan API.
///
/// Setiap siklus:
/// 1. Dilewati bila perangkat offline atau `baseUrl` masih backend tiruan.
/// 2. **Push** — booking dengan `isSynced == false` yang sudah dikonfirmasi
///    pengguna dikirim ke server. Booking milik pengguna, jadi **server menang**:
///    id server menggantikan UUID lokal lewat [IsarService.markSynced].
/// 3. **Pull** — booking, layanan, add-on, slot, dan profil disegarkan. Pull
///    didelegasikan ke repository agar pemetaan JSON hanya ada di satu tempat.
/// 4. Profil memakai **merge**: alamat/metode pembayaran yang hanya ada di
///    perangkat tidak dihapus (lihat `UserRepositoryImpl`).
class SyncService {
  SyncService({
    required ApiClient apiClient,
    required IsarService isar,
    required ServiceRepository serviceRepository,
    required BookingRepository bookingRepository,
    required AddonRepository addonRepository,
    required TimeSlotRepository timeSlotRepository,
    required UserRepository userRepository,
    required ConnectivityService connectivity,
    this.interval = const Duration(seconds: 30),
  })  : _api = apiClient,
        _isar = isar,
        _serviceRepository = serviceRepository,
        _bookingRepository = bookingRepository,
        _addonRepository = addonRepository,
        _timeSlotRepository = timeSlotRepository,
        _userRepository = userRepository,
        _connectivity = connectivity;

  final ApiClient _api;
  final IsarService _isar;
  final ServiceRepository _serviceRepository;
  final BookingRepository _bookingRepository;
  final AddonRepository _addonRepository;
  final TimeSlotRepository _timeSlotRepository;
  final UserRepository _userRepository;
  final ConnectivityService _connectivity;

  /// Jeda antar siklus otomatis.
  final Duration interval;

  Timer? _timer;
  bool _running = false;
  DateTime? _lastSuccess;

  /// `true` bila timer otomatis sedang aktif.
  bool get isRunning => _timer?.isActive ?? false;

  /// Waktu siklus terakhir yang berhasil (`null` bila belum pernah).
  DateTime? get lastSuccessAt => _lastSuccess;

  bool get _networkDisabled => OfflineDetector.isPlaceholder(baseUrl);

  /// Memulai sinkronisasi periodik; siklus pertama langsung berjalan.
  ///
  /// Pemanggilan berulang tidak menggandakan timer.
  void start() {
    if (_timer != null) {
      return;
    }
    _connectivity.start();
    _timer = Timer.periodic(interval, (_) => unawaited(syncNow()));
    unawaited(syncNow());
  }

  /// Menghentikan timer; siklus yang sedang berjalan dibiarkan selesai.
  void stop() {
    _timer?.cancel();
    _timer = null;
  }

  /// Menjalankan satu siklus sinkronisasi.
  ///
  /// Tidak pernah melempar kesalahan: kegagalan jaringan dikembalikan lewat
  /// [SyncResult.error] supaya UI tetap tenang.
  Future<SyncResult> syncNow() async {
    if (_running) return const SyncResult(skipped: true);
    if (_networkDisabled) return const SyncResult(skipped: true);
    if (!_connectivity.isOnline) return const SyncResult(skipped: true);

    _running = true;
    try {
      final pushed = await _pushUnsyncedBookings();
      final bookings = await _pullBookings();
      final services = await _pullServices();
      final profile = await _pullProfile();

      _lastSuccess = DateTime.now();
      return SyncResult(
        pushed: pushed,
        pulledBookings: bookings,
        pulledServices: services,
        pulledProfile: profile,
      );
    } catch (error) {
      _log('syncNow', error);
      return SyncResult(error: error.toString());
    } finally {
      _running = false;
    }
  }

  // -------------------------------------------------------------------------
  // Push
  // -------------------------------------------------------------------------

  /// Mengirim draf yang sudah dikonfirmasi lalu menandainya tersinkron.
  Future<int> _pushUnsyncedBookings() async {
    final pending = await _isar.getUnsyncedBookings();
    if (pending.isEmpty) return 0;

    // `addonIds` menyimpan primary key Isar; server hanya mengenal `remoteId`.
    final addons = await _isar.getAddons();
    final addonRemoteIds = <int, String>{
      for (final addon in addons) addon.id: addon.remoteId,
    };

    var pushed = 0;
    for (final draft in pending) {
      // Draf yang belum ditekan "Pesan" belum lengkap; biarkan menunggu.
      if (BookingStatusMapper.isDraft(draft.status)) continue;

      try {
        final response = await _api.post<dynamic>(
          BookingRepositoryPath.value,
          data: <String, dynamic>{
            'service_name': draft.serviceName,
            'place_type': draft.placeType,
            'place_size': draft.placeSize,
            'scheduled_at': draft.scheduledAt.toUtc().toIso8601String(),
            'addon_ids': draft.addonIds
                .map((id) => addonRemoteIds[id])
                .whereType<String>()
                .toList(),
            'total_price': draft.totalPrice,
            'status': draft.status,
            'client_id': draft.remoteId,
          },
        );
        final json = readObject(response.data);
        final serverId = json == null
            ? ''
            : readString(json, const <String>['id', 'booking_id', 'bookingId']);
        if (serverId.isEmpty) continue;

        await _isar.markSynced(draft.remoteId, serverId: serverId);
        pushed++;
      } catch (error) {
        _log('push(${draft.remoteId})', error);
      }
    }
    return pushed;
  }

  // -------------------------------------------------------------------------
  // Pull
  // -------------------------------------------------------------------------

  /// Server menang: repository menimpa baris lokal dengan id yang sama,
  /// sementara draf yang belum dikenali server tetap tersimpan.
  Future<bool> _pullBookings() async {
    try {
      await _bookingRepository.fetchBookings(forceRefresh: true);
      return true;
    } catch (error) {
      _log('pullBookings', error);
      return false;
    }
  }

  Future<bool> _pullServices() async {
    var ok = false;
    try {
      await _serviceRepository.fetchServices(forceRefresh: true);
      await _addonRepository.fetchAddons(forceRefresh: true);
      await _timeSlotRepository.fetchTimeSlots(forceRefresh: true);
      ok = true;
    } catch (error) {
      _log('pullServices', error);
    }
    return ok;
  }

  /// Merge profil: nilai yang dikirim server menang per field, alamat lokal
  /// dipertahankan oleh repository.
  Future<bool> _pullProfile() async {
    try {
      await _userRepository.fetchProfile(forceRefresh: true);
      return true;
    } catch (error) {
      _log('pullProfile', error);
      return false;
    }
  }

  void _log(String action, Object error) {
    debugPrint('[SyncService] $action gagal: $error');
  }
}

/// Path koleksi booking pada API, dipakai bersama oleh repository dan sync.
abstract final class BookingRepositoryPath {
  static const String value = '/bookings';
}

/// Provider tunggal [SyncService].
///
/// Timer tidak dinyalakan di sini; [syncServiceProvider] hanya merakit
/// dependensi. Nyalakan lewat `ref.read(syncServiceProvider).start()` atau
/// gunakan [syncBootstrapProvider] dari root aplikasi.
final syncServiceProvider = Provider<SyncService>((ref) {
  final service = SyncService(
    apiClient: ref.watch(apiClientProvider),
    isar: ref.watch(isarServiceProvider),
    serviceRepository: ref.watch(serviceRepositoryProvider),
    bookingRepository: ref.watch(bookingRepositoryProvider),
    addonRepository: ref.watch(addonRepositoryProvider),
    timeSlotRepository: ref.watch(timeSlotRepositoryProvider),
    userRepository: ref.watch(userRepositoryProvider),
    connectivity: ref.watch(connectivityServiceProvider),
  );
  ref.onDispose(service.stop);
  return service;
});

/// Menyalakan sinkronisasi otomatis selama aplikasi hidup dan mengembalikan
/// `true` bila timer aktif. Backend tiruan tidak pernah dihubungi.
final syncBootstrapProvider = Provider<bool>((ref) {
  final service = ref.watch(syncServiceProvider);
  if (OfflineDetector.isPlaceholder(baseUrl)) {
    // Tetap pantau konektivitas agar UI bisa menampilkan status jaringan.
    ref.watch(connectionStatusProvider);
    return false;
  }
  service.start();
  return service.isRunning;
});
