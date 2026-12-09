import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_client.dart';
import '../../core/api/api_result.dart';
import '../../domain/models/address.dart';
import '../../domain/models/index.dart';
import '../../domain/providers/user_provider.dart' show User;
import '../../domain/repositories/user_repository.dart';
import '../local/isar_service.dart';
import '../local/mappers.dart';
import '../local/models/address_isar.dart';
import '../local/models/payment_method_isar.dart';
import '../local/models/user_isar.dart';
import 'remote_json.dart';

/// Implementasi [UserRepository] dengan profil, alamat, dan metode pembayaran
/// disimpan pada satu baris `UserIsar`.
///
/// Kebijakan konflik: field profil dari server menang, tetapi alamat yang hanya
/// ada di perangkat tetap dipertahankan (merge) agar alamat yang dibuat saat
/// offline tidak hilang setelah sinkronisasi.
class UserRepositoryImpl implements UserRepository {
  UserRepositoryImpl({required ApiClient apiClient, required IsarService isar})
      : _api = apiClient,
        _isar = isar;

  final ApiClient _api;
  final IsarService _isar;

  static const String path = '/profile';
  static const String addressPath = '/profile/addresses';

  bool get _networkDisabled => OfflineDetector.isPlaceholder(baseUrl);

  @override
  Future<User?> fetchProfile({bool forceRefresh = false}) async {
    final cached = await _isar.getUser();

    if (!forceRefresh && cached != null) {
      if (!_networkDisabled) unawaited(_pullProfile());
      return _toDomain(cached);
    }

    if (!_networkDisabled) {
      final merged = await _pullProfile();
      if (merged != null) return _toDomain(merged);
    }

    return cached == null ? null : _toDomain(cached);
  }

  /// Mengambil profil terbaru dari server lalu menggabungkannya dengan cache.
  /// Mengembalikan `null` bila permintaan gagal.
  Future<UserIsar?> _pullProfile() async {
    try {
      final response = await _api.get<dynamic>(path);
      final json = readObject(response.data);
      if (json == null) return null;
      final merged = _merge(await _isar.getUser(), json);
      await _isar.saveUser(merged);
      return merged;
    } catch (error) {
      _log('fetchProfile', error);
      return null;
    }
  }

  @override
  Future<void> updateProfile({
    String? name,
    String? phone,
    String? avatarUrl,
  }) async {
    final current = await _isar.getUser() ?? UserIsar();
    await _isar.saveUser(UserIsar(
      remoteId: current.remoteId,
      name: name ?? current.name,
      email: current.email,
      avatarUrl: avatarUrl ?? current.avatarUrl,
      phone: phone ?? current.phone,
      addresses: current.addresses,
      paymentMethods: current.paymentMethods,
      updatedAt: DateTime.now(),
    ));

    if (_networkDisabled) return;
    try {
      await _api.patch<dynamic>(path, data: <String, dynamic>{
        if (name != null) 'name': name,
        if (phone != null) 'phone': phone,
        if (avatarUrl != null) 'avatar_url': avatarUrl,
      });
    } catch (error) {
      // Perubahan sudah tersimpan lokal; server menerima saat sinkron berikut.
      _log('updateProfile', error);
    }
  }

  @override
  Future<List<Address>> fetchAddresses() async {
    final cached = await _isar.getAddresses();

    if (!_networkDisabled) {
      try {
        final response = await _api.get<dynamic>(addressPath);
        final remote = readObjectList(response.data)
            .map(_parseAddress)
            .whereType<AddressIsar>()
            .toList();
        if (remote.isNotEmpty) {
          await _saveAddresses(_mergeAddresses(cached, remote));
        }
      } catch (error) {
        _log('fetchAddresses', error);
      }
    }

    final rows = await _isar.getAddresses();
    if (rows.isEmpty) return List<Address>.unmodifiable(kSeedAddresses);

    // Pastikan selalu ada satu alamat default agar UI punya tujuan pengiriman.
    final hasDefault = rows.any((row) => row.isDefault);
    final normalized = hasDefault
        ? rows
        : _replace(rows, rows.first, isDefault: true);
    if (!hasDefault) await _saveAddresses(normalized);

    return normalized.map((row) => row.toDomain()).toList();
  }

  @override
  Future<Address> addAddress(Address address) async {
    final localId = address.id.trim().isEmpty ? _isar.newLocalId() : address.id;
    var stored = address.copyWith(id: localId);

    final current = await _isar.getAddresses();
    final rows = current.where((row) => row.id != localId).toList()
      ..add(stored.toIsar());
    final normalized = rows.length == 1 || stored.isDefault
        ? _withSingleDefault(rows, stored.id)
        : rows;
    await _saveAddresses(normalized);

    if (_networkDisabled) return stored;

    try {
      final response = await _api.post<dynamic>(
        addressPath,
        data: _addressBody(stored),
      );
      final json = readObject(response.data);
      final serverId = json == null
          ? ''
          : readString(json, const <String>['id', 'address_id', 'addressId']);
      if (serverId.isNotEmpty && serverId != localId) {
        // Server memberi ID berbeda: ganti ID lokal agar sinkron berikutnya
        // tidak membuat duplikat.
        final renamed = (await _isar.getAddresses())
            .map((row) => row.id == localId
                ? _copyAddress(row, id: serverId)
                : row)
            .toList();
        await _saveAddresses(renamed);
        stored = stored.copyWith(id: serverId);
      }
    } catch (error) {
      _log('addAddress', error);
    }

    return stored;
  }

  @override
  Future<void> updateAddress(Address address) async {
    final id = address.id.trim();
    if (id.isEmpty) return;

    final rows = await _isar.getAddresses();
    if (!rows.any((row) => row.id == id)) {
      await addAddress(address);
      return;
    }

    var updated = rows
        .map((row) => row.id == id ? address.toIsar() : row)
        .toList();
    if (address.isDefault) {
      updated = _withSingleDefault(updated, id);
    }
    await _saveAddresses(updated);

    if (_networkDisabled) return;
    try {
      await _api.put<dynamic>('$addressPath/$id', data: _addressBody(address));
    } catch (error) {
      _log('updateAddress', error);
    }
  }

  @override
  Future<void> deleteAddress(String addressId) async {
    final id = addressId.trim();
    if (id.isEmpty) return;

    final rows = await _isar.getAddresses();
    final remaining = rows.where((row) => row.id != id).toList();
    if (remaining.isEmpty) {
      await _saveAddresses(const <AddressIsar>[]);
    } else if (!remaining.any((row) => row.isDefault)) {
      await _saveAddresses(_replace(remaining, remaining.first, isDefault: true));
    } else {
      await _saveAddresses(remaining);
    }

    if (_networkDisabled) return;
    try {
      await _api.delete<dynamic>('$addressPath/$id');
    } catch (error) {
      _log('deleteAddress', error);
    }
  }

  @override
  Future<void> setDefaultAddress(String addressId) async {
    final id = addressId.trim();
    if (id.isEmpty) return;

    final rows = await _isar.getAddresses();
    if (!rows.any((row) => row.id == id)) return;

    await _saveAddresses(_withSingleDefault(rows, id));

    if (_networkDisabled) return;
    try {
      await _api.patch<dynamic>(
        '$addressPath/$id/default',
        data: const <String, dynamic>{'is_default': true},
      );
    } catch (error) {
      _log('setDefaultAddress', error);
    }
  }

  // -------------------------------------------------------------------------
  // Isar helpers
  // -------------------------------------------------------------------------

  Future<void> _saveAddresses(List<AddressIsar> addresses) async {
    final current = await _isar.getUser() ?? UserIsar();
    await _isar.saveUser(UserIsar(
      remoteId: current.remoteId,
      name: current.name,
      email: current.email,
      avatarUrl: current.avatarUrl,
      phone: current.phone,
      addresses: addresses,
      paymentMethods: current.paymentMethods,
      updatedAt: DateTime.now(),
    ));
  }

  /// Membuat ulang [AddressIsar] dengan field yang diganti (kelas embedded
  /// tidak punya `copyWith`).
  AddressIsar _copyAddress(AddressIsar row, {String? id, bool? isDefault}) {
    return AddressIsar(
      id: id ?? row.id,
      label: row.label,
      street: row.street,
      city: row.city,
      province: row.province,
      postalCode: row.postalCode,
      lat: row.lat,
      lng: row.lng,
      isDefault: isDefault ?? row.isDefault,
    );
  }

  List<AddressIsar> _replace(
    List<AddressIsar> rows,
    AddressIsar target, {
    bool? isDefault,
  }) {
    return rows
        .map((row) => row.id == target.id
            ? _copyAddress(row, isDefault: isDefault)
            : row)
        .toList();
  }

  /// Menjadikan [id] satu-satunya alamat default.
  List<AddressIsar> _withSingleDefault(List<AddressIsar> rows, String id) {
    return rows
        .map((row) => _copyAddress(row, isDefault: row.id == id))
        .toList();
  }

  /// Gabungkan alamat server dengan lokal: entri server menang, alamat lokal
  /// yang tidak dikenal server tetap disimpan.
  List<AddressIsar> _mergeAddresses(
    List<AddressIsar> local,
    List<AddressIsar> remote,
  ) {
    final byId = <String, AddressIsar>{
      for (final row in local) row.id: row,
      for (final row in remote) row.id: row,
    };
    return byId.values.toList();
  }

  UserIsar _merge(UserIsar? local, Map<dynamic, dynamic> json) {
    final remoteAddresses = readObjectList(json['addresses'])
        .map(_parseAddress)
        .whereType<AddressIsar>()
        .toList();
    final remotePayments = readObjectList(json['payment_methods'])
        .map(_parsePaymentMethod)
        .whereType<PaymentMethodIsar>()
        .toList();

    return UserIsar(
      remoteId: readString(
        json,
        const <String>['id', 'user_id', 'userId'],
        fallback: local?.remoteId ?? singletonId,
      ),
      name: readString(
        json,
        const <String>['name', 'full_name', 'fullName'],
        fallback: local?.name ?? '',
      ),
      email: readString(
        json,
        const <String>['email'],
        fallback: local?.email ?? '',
      ),
      avatarUrl: readString(
        json,
        const <String>['avatar_url', 'avatarUrl', 'photo'],
        fallback: local?.avatarUrl ?? '',
      ),
      phone: readString(
        json,
        const <String>['phone', 'phone_number', 'phoneNumber'],
        fallback: local?.phone ?? '',
      ),
      addresses: remoteAddresses.isEmpty
          ? (local?.addresses ?? const <AddressIsar>[])
          : _mergeAddresses(
              local?.addresses ?? const <AddressIsar>[],
              remoteAddresses,
            ),
      paymentMethods: remotePayments.isEmpty
          ? (local?.paymentMethods ?? const <PaymentMethodIsar>[])
          : remotePayments,
      updatedAt: DateTime.now(),
    );
  }

  User _toDomain(UserIsar row) {
    final addresses = row.domainAddresses;
    final Address? defaultAddress = addresses.isEmpty
        ? null
        : addresses.firstWhere(
            (address) => address.isDefault,
            orElse: () => addresses.first,
          );

    return User(
      id: row.remoteId == singletonId ? '' : row.remoteId,
      name: row.name,
      email: row.email,
      phone: row.phone,
      location: defaultAddress?.city ?? '',
      bookingsCount: 0,
      rating: 0,
      vouchersCount: 0,
      avatarUrl: row.avatarUrl,
      address: defaultAddress?.fullAddress ?? '',
      totalBookings: 0,
      vouchers: const <String>[],
    );
  }

  AddressIsar? _parseAddress(Map<dynamic, dynamic> json) {
    final id = readString(json, const <String>['id', 'address_id', 'addressId']);
    if (id.isEmpty) return null;
    return AddressIsar(
      id: id,
      label: readString(json, const <String>['label', 'name'],
          fallback: 'Alamat'),
      street: readString(json, const <String>['street', 'address'], fallback: ''),
      city: readString(json, const <String>['city', 'kota'], fallback: ''),
      province:
          readString(json, const <String>['province', 'provinsi'], fallback: ''),
      postalCode: readString(
        json,
        const <String>['postal_code', 'postalCode', 'zip'],
        fallback: '',
      ),
      lat: readDouble(json, const <String>['lat', 'latitude']),
      lng: readDouble(json, const <String>['lng', 'lon', 'longitude']),
      isDefault:
          readBool(json, const <String>['is_default', 'isDefault'], fallback: false),
    );
  }

  PaymentMethodIsar? _parsePaymentMethod(Map<dynamic, dynamic> json) {
    final id = readString(json, const <String>['id', 'payment_method_id']);
    if (id.isEmpty) return null;
    final raw = readString(json, const <String>['type', 'kind'])
        .trim()
        .toLowerCase();
    return PaymentMethodIsar(
      id: id,
      name: readString(json, const <String>['name', 'label']),
      description: readString(json, const <String>['description']),
      iconPath:
          readString(json, const <String>['icon_path', 'iconPath', 'icon']),
      type: switch (raw) {
        'virtual_account' || 'virtualaccount' || 'va' => virtualAccountType,
        'qris' => qrisType,
        _ => ewalletType,
      },
      providers: readStringList(json, const <String>['providers']),
      banks: readStringList(json, const <String>['banks']),
      isDefault:
          readBool(json, const <String>['is_default', 'isDefault'], fallback: false),
    );
  }

  Map<String, dynamic> _addressBody(Address address) => <String, dynamic>{
        'label': address.label,
        'street': address.street,
        'city': address.city,
        'province': address.province,
        'postal_code': address.postalCode,
        'lat': address.latitude,
        'lng': address.longitude,
        'is_default': address.isDefault,
      };

  void _log(String action, Object error) {
    // ignore: avoid_print
    print('[UserRepositoryImpl] $action gagal: $error');
  }
}

/// Provider repository profil pengguna.
final userRepositoryProvider = Provider<UserRepository>((ref) {
  return UserRepositoryImpl(
    apiClient: ref.watch(apiClientProvider),
    isar: ref.watch(isarServiceProvider),
  );
});
