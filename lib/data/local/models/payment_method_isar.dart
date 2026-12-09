import 'package:isar_community/isar.dart';

part 'payment_method_isar.g.dart';

/// Metode pembayaran tersimpan, dipakai sebagai objek tertanam di `UserIsar`.
///
/// `PaymentMethod` di lapisan domain adalah sealed class dengan tiga varian,
/// sehingga varian disimpan sebagai [type] dan daftar penyedia diletakkan di
/// [providers] (e-wallet) atau [banks] (virtual account).
const String ewalletType = 'ewallet';
const String virtualAccountType = 'virtual_account';
const String qrisType = 'qris';

@embedded
class PaymentMethodIsar {
  PaymentMethodIsar({
    this.id = '',
    this.name = '',
    this.description = '',
    this.iconPath = '',
    this.type = ewalletType,
    this.providers = const <String>[],
    this.banks = const <String>[],
    this.isDefault = false,
  });

  String id = '';

  String name = '';

  String description = '';

  String iconPath = '';

  /// `ewallet`, `virtual_account`, atau `qris`.
  String type = ewalletType;

  /// Daftar penyedia e-wallet, mis. `GoPay`, `OVO`, `DANA`.
  List<String> providers = const <String>[];

  /// Daftar bank untuk virtual account, mis. `BCA`, `Mandiri`.
  List<String> banks = const <String>[];

  bool isDefault = false;
}
