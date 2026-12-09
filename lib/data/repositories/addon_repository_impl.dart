import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_client.dart';
import '../../core/api/api_result.dart';
import '../../domain/models/index.dart';
import '../../domain/repositories/addon_repository.dart';
import '../local/isar_service.dart';
import '../local/mappers.dart';
import '../local/models/addon_isar.dart';
import 'remote_json.dart';

/// Implementasi [AddonRepository] dengan API sebagai sumber utama dan cache
/// Isar sebagai cadangan saat perangkat offline.
///
/// Pola sama dengan `ServiceRepositoryImpl`: cache dipakai lebih dulu bila
/// masih segar, lalu server, lalu cache/seed. Repository ini tidak pernah
/// melempar error ke UI ketika jaringan bermasalah.
class AddonRepositoryImpl implements AddonRepository {
  AddonRepositoryImpl({required ApiClient apiClient, required IsarService isar})
      : _api = apiClient,
        _isar = isar;

  final ApiClient _api;
  final IsarService _isar;

  /// Endpoint katalog add-on di backend.
  static const String path = '/addons';

  /// Backend proyek ini masih tiruan; jangan buang waktu mencoba HTTP ke
  /// alamat placeholder.
  bool get _networkDisabled => OfflineDetector.isPlaceholder(baseUrl);

  @override
  Future<List<Addon>> fetchAddons({bool forceRefresh = false}) async {
    if (!forceRefresh) {
      final cached = await _freshCache();
      if (cached != null) return cached;
    }

    if (!_networkDisabled) {
      try {
        final response = await _api.get<dynamic>(path);
        final rows = readObjectList(response.data);
        final parsed = rows.map(_parse).toList();
        if (parsed.isNotEmpty) {
          await _isar.saveAddons(parsed);
          return parsed.map((row) => row.toDomain()).toList();
        }
      } catch (error) {
        _log('fetchAddons', error);
      }
    }

    return _cached();
  }

  @override
  Future<Addon?> findById(String id) async {
    if (id.trim().isEmpty) return null;

    final cached = await _isar.getAddon(id);
    if (cached != null) return cached.toDomain();

    final addons = await fetchAddons();
    for (final addon in addons) {
      if (addon.id == id) return addon;
    }
    return null;
  }

  @override
  Future<List<Addon>> findByIds(List<String> ids) async {
    final wanted = ids
        .map((id) => id.trim())
        .where((id) => id.isNotEmpty)
        .toSet();
    if (wanted.isEmpty) return const <Addon>[];

    final rows = await _isar.getAddonsByIds(wanted.toList());
    if (rows.length == wanted.length) {
      return rows.map((row) => row.toDomain()).toList();
    }

    final all = await fetchAddons();
    return all.where((addon) => wanted.contains(addon.id)).toList();
  }

  /// Cache yang masih dalam masa berlaku, atau `null` bila harus ambil ulang.
  Future<List<Addon>?> _freshCache() async {
    final updatedAt = await _isar.addonsUpdatedAt();
    if (updatedAt == null) return null;
    final age = DateTime.now().difference(updatedAt);
    if (age > CacheTtl.catalogue) return null;

    final rows = await _isar.getAddons();
    if (rows.isEmpty) return null;
    return rows.map((row) => row.toDomain()).toList();
  }

  /// Cache apa adanya; bila kosong pakai katalog bawaan agar UI tetap terisi.
  Future<List<Addon>> _cached() async {
    final rows = await _isar.getAddons();
    if (rows.isNotEmpty) return rows.map((row) => row.toDomain()).toList();

    await _isar.saveAddons(kAddons.map((addon) => addon.toIsar()).toList());
    return kAddons;
  }

  AddonIsar _parse(Map<dynamic, dynamic> json) {
    final name = readString(json, const ['name', 'title']);
    return AddonIsar(
      remoteId: readString(
        json,
        const ['id', 'addon_id', 'addonId', 'slug'],
        fallback: name.toLowerCase().replaceAll(' ', '_'),
      ),
      name: name,
      price: readInt(json, const ['price', 'base_price', 'basePrice']),
      description: readString(json, const ['description', 'details', 'subtitle']),
      iconPath: readString(
        json,
        const ['icon_path', 'iconPath', 'icon'],
        fallback: 'assets/icons/eco_supplies.svg',
      ),
      updatedAt: readDateTime(json, const ['updated_at', 'updatedAt']) ??
          DateTime.now(),
    );
  }

  void _log(String action, Object error) {
    // ignore: avoid_print
    print('[AddonRepositoryImpl] $action gagal: $error');
  }
}

/// Provider repository add-on; menonton [apiClientProvider] dan
/// [isarServiceProvider] agar instance mengikuti konfigurasi terbaru.
final addonRepositoryProvider = Provider<AddonRepository>((ref) {
  return AddonRepositoryImpl(
    apiClient: ref.watch(apiClientProvider),
    isar: ref.watch(isarServiceProvider),
  );
});
