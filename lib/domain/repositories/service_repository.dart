import '../models/index.dart';

/// Kontrak baca/tulis data layanan (service) untuk lapisan presentasi.
///
/// Implementasi konkret (`data/repositories/service_repository_impl.dart`)
/// memakai API sebagai sumber utama dan cache Isar sebagai cadangan sehingga
/// pemanggil tidak perlu tahu apakah perangkat sedang online.
abstract interface class ServiceRepository {
  /// Daftar layanan beserta harga.
  ///
  /// Bila [forceRefresh] `true`, cache diabaikan dan data selalu diambil dari
  /// server terlebih dahulu. Tanpa itu, cache dipakai lebih dulu ketika
  /// perangkat offline.
  Future<List<Service>> fetchServices({bool forceRefresh = false});

  /// Satu layanan berdasarkan id backend, atau `null` bila tidak ditemukan.
  Future<Service?> findById(String id);
}
