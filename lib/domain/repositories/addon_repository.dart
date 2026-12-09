import '../models/index.dart';

/// Kontrak data add-on (layanan tambahan).
abstract interface class AddonRepository {
  /// Daftar add-on yang tersedia.
  Future<List<Addon>> fetchAddons({bool forceRefresh = false});

  /// Satu add-on berdasarkan id backend.
  Future<Addon?> findById(String id);

  /// Beberapa add-on sekaligus; urutan hasil tidak dijamin.
  Future<List<Addon>> findByIds(List<String> ids);
}
