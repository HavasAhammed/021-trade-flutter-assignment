import 'package:flutter_test/flutter_test.dart';
import 'package:trade_021_app/core/utils/decimal_money.dart';
import 'package:trade_021_app/core/utils/money_formatter.dart';

void main() {
  group('DecimalMoney Tests', () {
    test('Converts rupees to paise accurately without double precision drift', () {
      final money = DecimalMoney.fromRupees(2850.50);
      expect(money.paise, 285050);
      expect(money.toRupees(), 2850.50);
    });

    test('Addition and Subtraction of money amounts', () {
      final m1 = DecimalMoney.fromRupees(100.25);
      final m2 = DecimalMoney.fromRupees(50.75);

      final sum = m1 + m2;
      expect(sum.toRupees(), 151.00);

      final diff = m1 - m2;
      expect(diff.toRupees(), 49.50);
    });

    test('Multiplication by integer quantity', () {
      final unitPrice = DecimalMoney.fromRupees(1450.75);
      final total = unitPrice * 10;
      expect(total.toRupees(), 14507.50);
    });

    test('Division by total quantity for weighted average cost', () {
      final totalInvested = DecimalMoney.fromRupees(10000.00);
      final avgPrice = totalInvested / 3;
      expect(avgPrice.toRupees(), 3333.33);
    });

    test('MoneyFormatter en_IN formatting', () {
      final formatted = MoneyFormatter.formatRupees(1000000.00);
      expect(formatted, contains('10,00,000'));
    });
  });
}
