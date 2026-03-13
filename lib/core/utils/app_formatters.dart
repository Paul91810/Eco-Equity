import 'package:intl/intl.dart';

class AppFormatters {
  const AppFormatters._();

  static final NumberFormat _currency = NumberFormat.currency(
    symbol: r'$',
    decimalDigits: 2,
  );
  static final NumberFormat _compactCurrency = NumberFormat.compactCurrency(
    symbol: r'$',
    decimalDigits: 1,
  );
  static final NumberFormat _compactNumber = NumberFormat.compact();

  static String currency(double value, {bool compact = false}) {
    return compact ? _compactCurrency.format(value) : _currency.format(value);
  }

  static String signedPercent(double value) {
    final prefix = value >= 0 ? '+' : '';
    return '$prefix${value.toStringAsFixed(2)}%';
  }

  static String emissions(double tons) {
    if (tons >= 1000) {
      return '${_compactNumber.format(tons)} tCO2e';
    }
    return '${tons.toStringAsFixed(1)} tCO2e';
  }

  static String companyEmissions(double tons) {
    return '${_compactNumber.format(tons)} tCO2e / yr';
  }

  static String shares(double value) {
    if (value == value.roundToDouble()) {
      return value.toInt().toString();
    }
    return value.toStringAsFixed(2);
  }
}
