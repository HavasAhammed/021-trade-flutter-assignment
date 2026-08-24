import 'package:flutter_test/flutter_test.dart';
import 'package:trade_021_app/features/holdings/data/holdings_notifier.dart';
import 'package:trade_021_app/features/holdings/domain/holding.dart';

void main() {
  group('Holdings & Portfolio Metrics Tests', () {
    test('Calculates individual holding P&L in Rupees and Percentage', () {
      const holding = Holding(
        symbol: 'RELIANCE',
        quantity: 10,
        averageCostRupees: 2000.00, // Invested = ₹20,000
      );

      const livePrice = 2500.00; // Current Value = ₹25,000

      expect(holding.investedValueRupees, 20000.00);
      expect(holding.currentValueRupees(livePrice), 25000.00);
      expect(holding.profitLossRupees(livePrice), 5000.00);
      expect(holding.profitLossPercentage(livePrice), 25.0); // +25%
    });

    test('Aggregate portfolio P&L equals sum of individual holding P&Ls', () {
      final holdings = [
        const Holding(symbol: 'RELIANCE', quantity: 10, averageCostRupees: 2000.00), // Inv: 20000
        const Holding(symbol: 'TCS', quantity: 5, averageCostRupees: 4000.00),      // Inv: 20000
      ];

      final livePrices = {
        'RELIANCE': 2200.00, // Cur: 22000, PnL: +2000
        'TCS': 3800.00,      // Cur: 19000, PnL: -1000
      };

      double totalInvested = 0.0;
      double totalCurrent = 0.0;
      double sumIndividualPnl = 0.0;

      for (final h in holdings) {
        final price = livePrices[h.symbol]!;
        totalInvested += h.investedValueRupees;
        totalCurrent += h.currentValueRupees(price);
        sumIndividualPnl += h.profitLossRupees(price);
      }

      final summary = PortfolioSummary(
        totalInvestedRupees: totalInvested,
        totalCurrentValueRupees: totalCurrent,
      );

      expect(summary.totalInvestedRupees, 40000.00);
      expect(summary.totalCurrentValueRupees, 41000.00);
      expect(summary.totalProfitLossRupees, 1000.00);
      expect(summary.totalProfitLossRupees, equals(sumIndividualPnl));
      expect(summary.totalProfitLossPercentage, 2.5); // 1000 / 40000 * 100
    });

    test('Holdings sorting by P&L descending', () {
      final holdings = [
        const Holding(symbol: 'INFY', quantity: 10, averageCostRupees: 1500.00),
        const Holding(symbol: 'ITC', quantity: 100, averageCostRupees: 400.00),
      ];

      final livePrices = {
        'INFY': 1800.00, // PnL: +3000
        'ITC': 410.00,   // PnL: +1000
      };

      final sorted = List<Holding>.from(holdings);
      sorted.sort((a, b) {
        final pnlA = a.profitLossRupees(livePrices[a.symbol]!);
        final pnlB = b.profitLossRupees(livePrices[b.symbol]!);
        return pnlB.compareTo(pnlA);
      });

      expect(sorted.first.symbol, 'INFY');
      expect(sorted.last.symbol, 'ITC');
    });
  });
}
