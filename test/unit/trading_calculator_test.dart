import 'package:flutter_test/flutter_test.dart';
import 'package:trade_021_app/core/utils/decimal_money.dart';
import 'package:trade_021_app/features/holdings/domain/holding.dart';

void main() {
  group('Trading Calculations & Logic Tests', () {
    test('Calculates total order value correctly', () {
      const price = 2850.50;
      const qty = 5;
      final totalOrderValue = DecimalMoney.fromRupees(price) * qty;

      expect(totalOrderValue.toRupees(), 14252.50);
    });

    test('Weighted Average Cost Calculation on multiple sequential buys', () {
      // First Buy: 10 shares of RELIANCE @ ₹2000 = ₹20,000 invested
      var holding = const Holding(
        symbol: 'RELIANCE',
        quantity: 10,
        averageCostRupees: 2000.00,
      );

      // Second Buy: 10 shares of RELIANCE @ ₹3000 = ₹30,000 invested
      const buy2Qty = 10;
      const buy2Price = 3000.00;
      final buy2Money = DecimalMoney.fromRupees(buy2Price) * buy2Qty;

      final newTotalQty = holding.quantity + buy2Qty; // 20 shares
      final newTotalInvestedMoney = holding.investedMoney + buy2Money; // ₹50,000
      final newAvgCostMoney = newTotalInvestedMoney / newTotalQty;

      holding = holding.copyWith(
        quantity: newTotalQty,
        averageCostRupees: newAvgCostMoney.toRupees(),
      );

      expect(holding.quantity, 20);
      expect(holding.averageCostRupees, 2500.00); // (20000 + 30000) / 20 = 2500
    });

    test('Validation: Insufficient Wallet Balance for Buy', () {
      const walletBalance = 5000.00;
      const executionPrice = 2000.00;
      const qty = 3; // Needs ₹6,000

      final totalNeeded = (DecimalMoney.fromRupees(executionPrice) * qty).toRupees();
      final isSufficient = walletBalance >= totalNeeded;

      expect(isSufficient, isFalse);
    });

    test('Validation: Insufficient Holding Quantity for Sell', () {
      const holding = Holding(
        symbol: 'INFY',
        quantity: 5,
        averageCostRupees: 1600.00,
      );

      const sellQty = 10;
      final canSell = holding.quantity >= sellQty;

      expect(canSell, isFalse);
    });

    test('Partial Sell reduces quantity without altering average cost', () {
      const holding = Holding(
        symbol: 'TCS',
        quantity: 15,
        averageCostRupees: 3900.00,
      );

      const sellQty = 5;
      final remainingQty = holding.quantity - sellQty;

      final updatedHolding = holding.copyWith(quantity: remainingQty);

      expect(updatedHolding.quantity, 10);
      expect(updatedHolding.averageCostRupees, 3900.00);
    });

    test('Full Sell reduces quantity to zero requiring holding removal', () {
      const holding = Holding(
        symbol: 'SBIN',
        quantity: 8,
        averageCostRupees: 750.00,
      );

      const sellQty = 8;
      final remainingQty = holding.quantity - sellQty;

      expect(remainingQty, 0);
    });
  });
}
