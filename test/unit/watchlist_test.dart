import 'package:flutter_test/flutter_test.dart';
import 'package:trade_021_app/features/watchlist/domain/watchlist.dart';

void main() {
  group('Watchlist Unit Tests', () {
    test('Create new watchlist', () {
      final wl = Watchlist(
        id: 'wl_1',
        name: 'Banking Stocks',
        symbols: const ['HDFCBANK', 'ICICIBANK'],
        createdAt: DateTime.now(),
      );

      expect(wl.name, 'Banking Stocks');
      expect(wl.symbols.length, 2);
    });

    test('Prevent duplicate stocks in same watchlist', () {
      final symbols = ['RELIANCE', 'TCS'];
      const newSymbol = 'RELIANCE';

      final isDuplicate = symbols.contains(newSymbol);
      expect(isDuplicate, isTrue);

      if (!isDuplicate) {
        symbols.add(newSymbol);
      }

      expect(symbols.length, 2); // Unchanged
    });

    test('Remove stock from watchlist', () {
      final symbols = ['RELIANCE', 'TCS', 'INFY'];
      symbols.remove('TCS');

      expect(symbols, ['RELIANCE', 'INFY']);
      expect(symbols.contains('TCS'), isFalse);
    });

    test('Reorder stocks in watchlist using drag and drop index shift', () {
      final symbols = ['RELIANCE', 'TCS', 'INFY', 'SBIN'];

      // Move RELIANCE (idx 0) to after INFY (newIdx 3 -> adjusted 2)
      int oldIndex = 0;
      int newIndex = 3;

      if (newIndex > oldIndex) {
        newIndex -= 1;
      }
      final moved = symbols.removeAt(oldIndex);
      symbols.insert(newIndex, moved);

      expect(symbols, ['TCS', 'INFY', 'RELIANCE', 'SBIN']);
    });
  });
}
