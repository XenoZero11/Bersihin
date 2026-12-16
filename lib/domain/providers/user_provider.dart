import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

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

/// Profil pengguna (mock data untuk mode tanpa login).
@riverpod
class CurrentUserNotifier extends _$CurrentUserNotifier {
  @override
  User build() => _mockUser;

  static const User _mockUser = User(
    id: 'user_mock_001',
    name: 'Ilham Pratama',
    email: 'ilham@example.com',
    phone: '081234567890',
    location: 'Jakarta Selatan',
    bookingsCount: 3,
    rating: 4.8,
    vouchersCount: 2,
    avatarUrl: '',
    address: 'Jl. Sudirman No. 123, Jakarta Selatan',
    totalBookings: 3,
    vouchers: <String>['WELCOME20', 'CLEAN10'],
  );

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
