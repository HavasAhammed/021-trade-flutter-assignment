import 'package:intl/intl.dart';
import 'decimal_money.dart';

class MoneyFormatter {
  static final DateFormat _timeFormat = DateFormat('hh:mm:ss a');

  /// Formats double value in INR (e.g. ₹1,00,000.00)
  static String formatRupees(
    double amount, {
    bool showSymbol = true,
    int decimalDigits = 2,
    bool compact = false,
  }) {
    if (amount.isNaN || amount.isInfinite) {
      return showSymbol ? '₹0.00' : '0.00';
    }

    if (compact && amount.abs() >= 10000000) {
      // Crores
      final cr = amount / 10000000;
      return '${showSymbol ? "₹" : ""}${cr.toStringAsFixed(2)} Cr';
    } else if (compact && amount.abs() >= 100000) {
      // Lakhs
      final lac = amount / 100000;
      return '${showSymbol ? "₹" : ""}${lac.toStringAsFixed(2)} L';
    }

    final formatter = NumberFormat.currency(
      locale: 'en_IN',
      symbol: showSymbol ? '₹' : '',
      decimalDigits: decimalDigits,
    );
    return formatter.format(amount);
  }

  /// Formats DecimalMoney value
  static String formatDecimal(DecimalMoney money, {bool showSymbol = true}) {
    return formatRupees(money.toRupees(), showSymbol: showSymbol);
  }

  /// Formats change value with sign (+₹12.50 or -₹12.50)
  static String formatChange(double change, {bool showSymbol = true}) {
    final sign = change > 0 ? '+' : '';
    final formatted = formatRupees(change.abs(), showSymbol: showSymbol);
    if (change < 0) {
      return '-$formatted';
    }
    return '$sign$formatted';
  }

  /// Formats percentage value with sign (+0.45% or -0.45%)
  static String formatPercentage(double percentage) {
    final sign = percentage > 0 ? '+' : '';
    return '$sign${percentage.toStringAsFixed(2)}%';
  }

  /// Formats timestamp for live market updates
  static String formatTime(DateTime time) {
    return _timeFormat.format(time);
  }
}
