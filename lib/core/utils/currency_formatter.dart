import 'package:intl/intl.dart';

abstract final class CurrencyFormatter {
  static String format(
    num amount, {
    String currency = 'INR',
    String locale = 'en_IN',
  }) {
    return NumberFormat.simpleCurrency(
      locale: locale,
      name: currency,
    ).format(amount);
  }
}
