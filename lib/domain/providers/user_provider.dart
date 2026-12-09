import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../core/auth/auth_repository.dart';

part 'user_provider.freezed.dart';
part 'user_provider.g.dart';

@freezed
abstract class User with _$User {
  const factory User({
    required String id,
    required String name,
    required String email,
    required String phone,
    required String location,
    required int bookingsCount,
    required double rating,
    required int vouchersCount,
    required String avatarUrl,
    required String address, // primary address
    required int totalBookings, // alias for bookingsCount
    required List<String> vouchers, // voucher codes/names
  }) = _User;
}

/// Profil pengguna yang sedang masuk.
///
/// Sumber datanya adalah [authStateProvider] (Firebase Auth), bukan data
/// hardcoded. Selama pengguna belum masuk, nilai ini adalah profil kosong —
/// layar yang membutuhkannya sudah dilindungi oleh `authGuardProvider`.
@riverpod
class CurrentUserNotifier extends _$CurrentUserNotifier {
  @override
  User build() => ref.watch(authStateProvider).value ?? emptyUser;

  void updateLocation(String location) {
    state = state.copyWith(location: location, address: location);
  }

  void incrementBookings() {
    state = state.copyWith(
      bookingsCount: state.bookingsCount + 1,
      totalBookings: state.totalBookings + 1,
    );
  }

  /// Memperbarui data profil yang bisa diedit pengguna (nama, email, alamat,
  /// avatar). Nilai `null` berarti "jangan ubah".
  ///
  /// Catatan: perubahan hanya disimpan di state lokal karena backend profil
  /// belum tersedia; `AuthRepository` tetap menjadi sumber identitas.
  void updateProfile({
    String? name,
    String? email,
    String? phone,
    String? location,
    String? address,
    String? avatarUrl,
  }) {
    state = state.copyWith(
      name: name ?? state.name,
      email: email ?? state.email,
      phone: phone ?? state.phone,
      location: location ?? state.location,
      address: address ?? state.address,
      avatarUrl: avatarUrl ?? state.avatarUrl,
    );
  }
}

/// Profil kosong untuk kondisi belum masuk / data profil belum tersedia.
const User emptyUser = User(
  id: '',
  name: '',
  email: '',
  phone: '',
  location: '',
  bookingsCount: 0,
  rating: 0,
  vouchersCount: 0,
  avatarUrl: '',
  address: '',
  totalBookings: 0,
  vouchers: <String>[],
);
