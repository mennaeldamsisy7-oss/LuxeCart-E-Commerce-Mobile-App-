import 'package:intl/intl.dart';

/// One place for currency formatting. Change the symbol here only.
final NumberFormat _formatter = NumberFormat.currency(
  locale: 'en_US',
  symbol: 'EGP ',
  decimalDigits: 2,
);

String money(num value) => _formatter.format(value);
