import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/address_repository.dart';
import '../models/address.dart';

/// Daftar alamat pengguna untuk UI (list picker & settings).
class AddressListNotifier extends AsyncNotifier<List<Address>> {
  AddressRepository get _repository => ref.read(addressRepositoryProvider);

  @override
  Future<List<Address>> build() => _repository.fetchAll();

  Future<void> refresh() async {
    state = const AsyncValue<List<Address>>.loading();
    state = await AsyncValue.guard(_repository.fetchAll);
  }

  Future<Address> save(Address address) async {
    final current = state.asData?.value ?? const <Address>[];
    final isNew = address.id.isEmpty ||
        !current.any((item) => item.id == address.id);
    final saved = isNew
        ? await _repository.add(address)
        : await _repository.update(address);
    await refresh();
    return saved;
  }

  Future<void> remove(String id) async {
    await _repository.delete(id);
    await refresh();
  }

  Future<void> setDefault(String id) async {
    await _repository.setDefault(id);
    await refresh();
  }
}

final addressListProvider =
    AsyncNotifierProvider<AddressListNotifier, List<Address>>(
  AddressListNotifier.new,
);

/// Alamat utama pengguna (untuk ringkasan profil & checkout).
final primaryAddressProvider = FutureProvider<Address?>((ref) async {
  final addresses = await ref.watch(addressListProvider.future);
  for (final address in addresses) {
    if (address.isDefault) return address;
  }
  return addresses.isEmpty ? null : addresses.first;
});
