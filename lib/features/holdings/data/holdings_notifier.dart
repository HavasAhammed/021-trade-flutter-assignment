import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/services/storage_service.dart';
import '../../../features/market/data/market_feed_notifier.dart';
import '../domain/holding.dart';

enum HoldingSortBy { profitLossDesc, symbolAsc, currentValueDesc }

class PortfolioSummary {
  final double totalInvestedRupees;
  final double totalCurrentValueRupees;

  const PortfolioSummary({
    required this.totalInvestedRupees,
    required this.totalCurrentValueRupees,
  });

  double get totalProfitLossRupees => totalCurrentValueRupees - totalInvestedRupees;

  double get totalProfitLossPercentage {
    if (totalInvestedRupees == 0) return 0.0;
    return (totalProfitLossRupees / totalInvestedRupees) * 100;
  }
}

class HoldingsState {
  final List<Holding> holdings;
  final HoldingSortBy sortBy;

  const HoldingsState({
    required this.holdings,
    this.sortBy = HoldingSortBy.profitLossDesc,
  });

  HoldingsState copyWith({
    List<Holding>? holdings,
    HoldingSortBy? sortBy,
  }) {
    return HoldingsState(
      holdings: holdings ?? this.holdings,
      sortBy: sortBy ?? this.sortBy,
    );
  }
}

class HoldingsNotifier extends StateNotifier<HoldingsState> {
  final StorageService _storageService;

  HoldingsNotifier(this._storageService)
      : super(const HoldingsState(holdings: [])) {
    loadHoldings();
  }

  void loadHoldings() {
    final loaded = _storageService.getHoldings();
    state = state.copyWith(holdings: loaded);
  }

  void setSortBy(HoldingSortBy sortBy) {
    state = state.copyWith(sortBy: sortBy);
  }

  Holding? getHoldingForSymbol(String symbol) {
    try {
      return state.holdings.firstWhere((h) => h.symbol == symbol);
    } catch (_) {
      return null;
    }
  }
}

final holdingsProvider =
    StateNotifierProvider<HoldingsNotifier, HoldingsState>((ref) {
  final storage = ref.watch(storageServiceProvider);
  return HoldingsNotifier(storage);
});

/// Portfolio Summary calculation watching live market feed & holdings
final portfolioSummaryProvider = Provider<PortfolioSummary>((ref) {
  final holdings = ref.watch(holdingsProvider).holdings;
  final marketState = ref.watch(marketFeedProvider);

  double invested = 0.0;
  double currentValue = 0.0;

  for (final holding in holdings) {
    invested += holding.investedValueRupees;
    final stock = marketState.stocks[holding.symbol];
    final livePrice = stock?.currentPrice ?? holding.averageCostRupees;
    currentValue += holding.currentValueRupees(livePrice);
  }

  return PortfolioSummary(
    totalInvestedRupees: invested,
    totalCurrentValueRupees: currentValue,
  );
});

/// Sorted Holdings Provider that dynamically re-sorts when market prices or sort setting changes
final sortedHoldingsProvider = Provider<List<Holding>>((ref) {
  final holdingsState = ref.watch(holdingsProvider);
  final marketState = ref.watch(marketFeedProvider);

  final list = List<Holding>.from(holdingsState.holdings);

  switch (holdingsState.sortBy) {
    case HoldingSortBy.profitLossDesc:
      list.sort((a, b) {
        final priceA = marketState.stocks[a.symbol]?.currentPrice ?? a.averageCostRupees;
        final priceB = marketState.stocks[b.symbol]?.currentPrice ?? b.averageCostRupees;
        return b.profitLossRupees(priceB).compareTo(a.profitLossRupees(priceA));
      });
      break;
    case HoldingSortBy.symbolAsc:
      list.sort((a, b) => a.symbol.compareTo(b.symbol));
      break;
    case HoldingSortBy.currentValueDesc:
      list.sort((a, b) {
        final priceA = marketState.stocks[a.symbol]?.currentPrice ?? a.averageCostRupees;
        final priceB = marketState.stocks[b.symbol]?.currentPrice ?? b.averageCostRupees;
        return b.currentValueRupees(priceB).compareTo(a.currentValueRupees(priceA));
      });
      break;
  }

  return list;
});
