import 'package:isar_community/isar.dart';

part 'address_isar.g.dart';

/// Alamat tersimpan, dipakai sebagai objek tertanam di `UserIsar`.
///
/// Kelas `@embedded` tidak boleh mendefinisikan `Id`, jadi [id] di sini adalah
/// string biasa yang berasal dari API.
@embedded
class AddressIsar {
  AddressIsar({
    this.id = '',
    this.label = '',
    this.street = '',
    this.city = '',
    this.province = '',
    this.postalCode = '',
    this.lat = 0,
    this.lng = 0,
    this.isDefault = false,
  });

  String id = '';

  /// Label tampilan, mis. `Rumah` atau `Kantor`.
  String label = '';

  String street = '';

  String city = '';

  String province = '';

  String postalCode = '';

  double lat = 0;

  double lng = 0;

  bool isDefault = false;
}
