import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trade_021_app/app/app.dart';
import 'package:trade_021_app/core/services/storage_service.dart';
import 'package:trade_021_app/features/holdings/domain/holding.dart';
import 'package:trade_021_app/features/market/data/market_feed_notifier.dart';
import 'package:trade_021_app/features/trading/domain/trade_order.dart';
import 'package:trade_021_app/features/watchlist/domain/watchlist.dart';

class MockStorageService extends StorageService {
  @override
  double getWalletBalance() => 1000000.0;

  @override
  List<Watchlist> getWatchlists() => [
        Watchlist(
          id: 'w1',
          name: 'Nifty 10',
          symbols: const ['RELIANCE', 'TCS'],
          createdAt: DateTime.now(),
        )
      ];

  @override
  List<Holding> getHoldings() => [];

  @override
  List<TradeOrder> getOrders() => [];

  @override
  int getTickIntervalMs() => 1000;
}

void main() {
  testWidgets('App renders main navigation bar and tabs', (WidgetTester tester) async {
    final mockStorage = MockStorageService();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          storageServiceProvider.overrideWithValue(mockStorage),
        ],
        child: const MainNavigationApp(),
      ),
    );

    await tester.pump();

    // Verify main bottom navigation tabs exist
    expect(find.text('Watchlists'), findsWidgets);
    expect(find.text('Holdings'), findsOneWidget);
    expect(find.text('Orders'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
  });
}
