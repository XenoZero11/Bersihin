import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_client.dart';
import '../../core/api/api_result.dart';
import '../../domain/models/index.dart';
import '../../domain/repositories/service_repository.dart';
import '../local/isar_service.dart';
import '../local/mappers.dart';
import '../local/models/service_isar.dart';
import 'remote_json.dart';

/// Implementasi [ServiceRepository]: katalog layanan diambil dari API,
/// disimpan ke Isar, dan dipakai sebagai cadangan saat offline.
///
/// Backend tiruan (`example.com`) tidak pernah dihubungi sama sekali â€” seluruh
/// permintaan langsung dilayani cache/seed supaya aplikasi tidak menunggu
/// timeout di lingkungan tanpa server.
class ServiceRepositoryImpl implements ServiceRepository {
  ServiceRepositoryImpl({required ApiClient apiClient, required IsarService isar})
      : _api = apiClient,
        _isar = isar;

  static const String path = '/services';

  final ApiClient _api;
  final IsarService _isar;

  bool get _networkDisabled => OfflineDetector.isPlaceholder(baseUrl);

  @override
  Future<List<Service>> fetchServices({bool forceRefresh = false}) async {
    if (!forceRefresh) {
      final fresh = await _freshCache();
      if (fresh != null) return fresh;
    }

    if (!_networkDisabled) {
      try {
        final response = await _api.get<dynamic>(path);
        final rows = readObjectList(response.data)
            .map(_parse)
            .whereType<ServiceIsar>()
            .toList();
        if (rows.isNotEmpty) {
          await _isar.saveServices(rows);
          return rows.map((row) => row.toDomain()).toList();
        }
      } catch (error) {
        _log('fetchServices', error);
      }
    }

    return _cached();
  }

  @override
  Future<Service?> findById(String id) async {
    final services = await fetchServices();
    for (final service in services) {
      if (service.id == id) return service;
    }
    return _isar.getService(id).then((row) => row?.toDomain());
  }

  /// Cache yang umurnya masih dalam [CacheTtl.catalogue]; `null` bila kosong
  /// atau sudah kedaluwarsa.
  Future<List<Service>?> _freshCache() async {
    final updatedAt = await _isar.servicesUpdatedAt();
    if (updatedAt == null) return null;
    if (DateTime.now().difference(updatedAt) > CacheTtl.catalogue) return null;
    final rows = await _isar.getServices();
    if (rows.isEmpty) return null;
    return rows.map((row) => row.toDomain()).toList();
  }

  /// Cache apa adanya; bila kosong, katalog bawaan [kServices] di-seed ke Isar
  /// agar permintaan berikutnya sudah punya data lokal.
  Future<List<Service>> _cached() async {
    final rows = await _isar.getServices();
    if (rows.isNotEmpty) return rows.map((row) => row.toDomain()).toList();

    await _isar.saveServices(kServices.map((item) => item.toIsar()).toList());
    return kServices;
  }

  ServiceIsar? _parse(Map<dynamic, dynamic> json) {
    final id = readString(json, const <String>['id', 'serviceId', 'service_id']);
    if (id.isEmpty) return null;
    return ServiceIsar(
      remoteId: id,
      name: readString(json, const <String>['name', 'title']),
      description: readString(json, const <String>['description', 'shortDescription']),
      basePrice: readInt(json, const <String>['basePrice', 'base_price', 'price']),
      category: readString(json, const <String>['category'], fallback: 'lainnya'),
      imageUrl: readString(json, const <String>['imageUrl', 'image_url']),
      iconPath: readString(json, const <String>['iconPath', 'icon_path']),
      isPopular: readBool(json, const <String>['isPopular', 'is_popular', 'popular']),
      estimatedDuration: readString(
        json,
        const <String>['estimatedDuration', 'estimated_duration', 'duration'],
      ),
      details: readString(json, const <String>['details', 'longDescription']),
      updatedAt: DateTime.now(),
    );
  }

  void _log(String method, Object error) =>
      debugPrint('ServiceRepository.$method gagal: $error');
}

/// Provider [ServiceRepository] untuk lapisan presentasi.
final serviceRepositoryProvider = Provider<ServiceRepository>((ref) {
  return ServiceRepositoryImpl(
    apiClient: ref.watch(apiClientProvider),
    isar: ref.watch(isarServiceProvider),
  );
});
