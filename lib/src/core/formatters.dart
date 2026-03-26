import 'package:intl/intl.dart';

class PosFormatters {
  static String formatCurrency(double amount, {String symbol = '\$', String locale = 'en_US'}) {
    final formatter = NumberFormat.currency(locale: locale, symbol: symbol);
    return formatter.format(amount);
  }

  static String formatDate(DateTime date) {
    return DateFormat('yyyy-MM-dd HH:mm:ss').format(date);
  }
}
