import 'package:intl/intl.dart';

final currencyFormat = NumberFormat.currency(
  locale: 'id_ID',
  symbol: 'Rp',
  decimalDigits: 0,
);

String formatCurrency(int amount) {
  return currencyFormat.format(amount);
}

String formatCurrencyWithK(int amount) {
  if (amount >= 1000) {
    return 'Rp${(amount / 1000).toStringAsFixed(amount % 1000 == 0 ? 0 : 1)}k';
  }
  return formatCurrency(amount);
}