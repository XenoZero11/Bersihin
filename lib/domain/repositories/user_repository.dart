import '../models/index.dart';
import '../providers/user_provider.dart' show User;

/// Kontrak data profil pengguna beserta alamat dan metode pembayaran.
///
/// Profil disimpan di Isar agar aplikasi tetap menampilkan data terakhir saat
/// offline. Konflik dengan server diselesaikan dengan cara *merge* (nilai
/// server menang untuk field yang diisi server, alamat lokal yang belum ada
/// di server tetap dipertahankan).
abstract interface class UserRepository {
  /// Profil pengguna aktif, atau `null` bila belum ada data.
  Future<User?> fetchProfile({bool forceRefresh = false});

  /// Menyimpan perubahan profil (nama, telepon, avatar) ke cache dan server.
  Future<void> updateProfile({String? name, String? phone, String? avatarUrl});

  /// Daftar alamat pengguna.
  Future<List<Address>> fetchAddresses();

  /// Menambah alamat baru dan mengembalikan salinannya (dengan id).
  Future<Address> addAddress(Address address);

  /// Memperbarui alamat berdasarkan [Address.id].
  Future<void> updateAddress(Address address);

  /// Menghapus alamat berdasarkan id.
  Future<void> deleteAddress(String addressId);

  /// Menjadikan satu alamat sebagai alamat utama.
  Future<void> setDefaultAddress(String addressId);
}
