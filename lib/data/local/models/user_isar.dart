import 'package:isar_community/isar.dart';

import 'package:bersihin/data/local/models/address_isar.dart';
import 'package:bersihin/data/local/models/payment_method_isar.dart';

part 'user_isar.g.dart';

/// Kunci tetap untuk profil yang sedang login.
///
/// Diletakkan di level atas karena kode hasil generator Isar merujuknya dari
/// fungsi top-level; konstanta anggota kelas tidak terlihat di sana.
const String singletonId = 'current';

/// Koleksi Isar untuk profil pengguna beserta alamat dan metode pembayaran.
///
/// Profil bersifat tunggal: selalu disimpan dengan
/// [remoteId] = [singletonId].
@collection
class UserIsar {
  UserIsar({
    this.remoteId = singletonId,
    this.name = '',
    this.email = '',
    this.avatarUrl = '',
    this.phone = '',
    this.addresses = const <AddressIsar>[],
    this.paymentMethods = const <PaymentMethodIsar>[],
    this.updatedAt,
  });

  /// Primary key lokal yang dibuat otomatis oleh Isar.
  Id id = Isar.autoIncrement;

  /// ID pengguna dari backend (atau [singletonId] untuk profil lokal).
  @Index(unique: true, replace: true)
  String remoteId = singletonId;

  String name = '';

  String email = '';

  String avatarUrl = '';

  String phone = '';

  List<AddressIsar> addresses = const <AddressIsar>[];

  List<PaymentMethodIsar> paymentMethods = const <PaymentMethodIsar>[];

  DateTime? updatedAt;
}
