import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/models/address.dart';

/// Penyimpanan alamat pengguna.
///
/// Implementasi sekarang menyimpan di memori dan di-seed dengan
/// [kSeedAddresses]. Layer Isar (`AddressIsar` milik modul offline) bisa
/// dipasang di belakang kelas ini tanpa mengubah UI: cukup ganti isi
/// [_read] dan [_write].
class AddressRepository {
  AddressRepository({List<Address>? initial})
      : _cache = List<Address>.from(initial ?? kSeedAddresses);

  final List<Address> _cache;

  /// Semua alamat, alamat utama lebih dulu.
  Future<List<Address>> fetchAll() async {
    final addresses = List<Address>.from(_cache);
    addresses.sort((a, b) {
      if (a.isDefault == b.isDefault) return a.label.compareTo(b.label);
      return a.isDefault ? -1 : 1;
    });
    return addresses;
  }

  /// Alamat utama, atau alamat pertama bila belum ada yang ditandai.
  Future<Address?> primary() async {
    final addresses = await fetchAll();
    if (addresses.isEmpty) return null;
    for (final address in addresses) {
      if (address.isDefault) return address;
    }
    return addresses.first;
  }

  /// Alamat dengan [id], atau `null` bila tidak ditemukan.
  Future<Address?> findById(String id) async {
    for (final address in _cache) {
      if (address.id == id) return address;
    }
    return null;
  }

  /// Menyimpan alamat baru. Bila [Address.isDefault] bernilai true, alamat lain
  /// otomatis kehilangan status utamanya.
  Future<Address> add(Address address) async {
    final id = address.id.isEmpty ? _newId() : address.id;
    final stored = address.copyWith(id: id);
    if (stored.isDefault) {
      _clearDefaultFlag();
    } else if (_cache.isEmpty) {
      _cache.add(stored.copyWith(isDefault: true));
      return _cache.last;
    }
    _cache.add(stored);
    return stored;
  }

  /// Memperbarui alamat yang sudah ada (berdasarkan id).
  Future<Address> update(Address address) async {
    final index = _cache.indexWhere((item) => item.id == address.id);
    if (index < 0) return add(address);
    if (address.isDefault) {
      _clearDefaultFlag();
    }
    _cache[index] = address;
    return address;
  }

  Future<void> delete(String id) async {
    final wasDefault = _cache.any((item) => item.id == id && item.isDefault);
    _cache.removeWhere((item) => item.id == id);
    if (wasDefault && _cache.isNotEmpty) {
      _cache[0] = _cache[0].copyWith(isDefault: true);
    }
  }

  /// Menjadikan [id] sebagai alamat utama.
  Future<void> setDefault(String id) async {
    for (var i = 0; i < _cache.length; i++) {
      _cache[i] = _cache[i].copyWith(isDefault: _cache[i].id == id);
    }
  }

  /// Alamat terdekat dari sebuah titik (untuk saran saat memakai lokasi kini).
  Future<Address?> nearest(double latitude, double longitude) async {
    if (_cache.isEmpty) return null;
    Address? best;
    var bestDistance = double.infinity;
    for (final address in _cache) {
      if (!address.hasCoordinate) continue;
      final distance = _distanceKm(
        latitude,
        longitude,
        address.latitude,
        address.longitude,
      );
      if (distance < bestDistance) {
        bestDistance = distance;
        best = address;
      }
    }
    return best;
  }

  void _clearDefaultFlag() {
    for (var i = 0; i < _cache.length; i++) {
      if (_cache[i].isDefault) {
        _cache[i] = _cache[i].copyWith(isDefault: false);
      }
    }
  }

  String _newId() {
    final random = math.Random().nextInt(0xFFFFFF);
    return 'addr_${DateTime.now().millisecondsSinceEpoch}_$random';
  }

  static double _distanceKm(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    const earthRadius = 6371.0;
    final dLat = _toRadians(lat2 - lat1);
    final dLon = _toRadians(lon2 - lon1);
    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_toRadians(lat1)) *
            math.cos(_toRadians(lat2)) *
            math.sin(dLon / 2) *
            math.sin(dLon / 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return earthRadius * c;
  }

  static double _toRadians(double degree) => degree * math.pi / 180.0;
}

final addressRepositoryProvider = Provider<AddressRepository>((ref) {
  return AddressRepository();
});
