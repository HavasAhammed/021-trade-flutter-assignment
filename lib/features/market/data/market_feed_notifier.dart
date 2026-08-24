import 'dart:async';
import 'dart:math';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/services/storage_service.dart';
import '../domain/stock.dart';

class MarketFeedState {
  final Map<String, Stock> stocks;
  final bool isPaused;
  final int tickIntervalMs;

  const MarketFeedState({
    required this.stocks,
    this.isPaused = false,
    this.tickIntervalMs = 1000,
  });

  MarketFeedState copyWith({
    Map<String, Stock>? stocks,
    bool? isPaused,
    int? tickIntervalMs,
  }) {
    return MarketFeedState(
      stocks: stocks ?? this.stocks,
      isPaused: isPaused ?? this.isPaused,
      tickIntervalMs: tickIntervalMs ?? this.tickIntervalMs,
    );
  }
}

class MarketFeedNotifier extends StateNotifier<MarketFeedState> {
  final StorageService _storageService;
  Timer? _timer;
  final Random _random = Random();

  MarketFeedNotifier(this._storageService)
      : super(MarketFeedState(
          stocks: {
            for (final stock in AppConstants.initialStocks)
              stock.symbol: stock,
          },
          tickIntervalMs: _storageService.getTickIntervalMs(),
        )) {
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    if (state.isPaused) return;

    _timer = Timer.periodic(
      Duration(milliseconds: state.tickIntervalMs),
      (_) => _tickPrices(),
    );
  }

  void _tickPrices() {
    if (state.isPaused) return;

    final updatedStocks = Map<String, Stock>.from(state.stocks);
    final now = DateTime.now();

    for (final symbol in updatedStocks.keys) {
      final currentStock = updatedStocks[symbol]!;

      // Realistic random price tick delta between -0.35% and +0.35%
      final changeFactor = (_random.nextDouble() * 0.007) - 0.0035;

      // Small chance (10%) of a zero change tick
      final actualFactor = _random.nextDouble() < 0.1 ? 0.0 : changeFactor;

      final rawNewPrice = currentStock.currentPrice * (1 + actualFactor);
      // Ensure rounded to 2 decimal places cleanly
      final newPrice = (rawNewPrice * 100).roundToDouble() / 100.0;

      // Determine price movement direction
      PriceDirection direction = PriceDirection.unchanged;
      if (newPrice > currentStock.currentPrice) {
        direction = PriceDirection.up;
      } else if (newPrice < currentStock.currentPrice) {
        direction = PriceDirection.down;
      } else {
        direction = currentStock.direction; // Keep prior direction if unchanged
      }

      updatedStocks[symbol] = currentStock.copyWith(
        previousPrice: currentStock.currentPrice,
        currentPrice: newPrice,
        lastUpdated: now,
        direction: direction,
      );
    }

    state = state.copyWith(stocks: updatedStocks);
  }

  void setTickInterval(int intervalMs) {
    if (intervalMs < 100) return;
    _storageService.saveTickIntervalMs(intervalMs);
    state = state.copyWith(tickIntervalMs: intervalMs);
    _startTimer();
  }

  void togglePause() {
    final nextPaused = !state.isPaused;
    state = state.copyWith(isPaused: nextPaused);
    if (nextPaused) {
      _timer?.cancel();
    } else {
      _startTimer();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

/// Global Storage Provider initialized at main
final storageServiceProvider = Provider<StorageService>((ref) {
  throw UnimplementedError('storageServiceProvider must be overridden in ProviderScope');
});

/// Market Feed Engine Provider
final marketFeedProvider =
    StateNotifierProvider<MarketFeedNotifier, MarketFeedState>((ref) {
  final storage = ref.watch(storageServiceProvider);
  return MarketFeedNotifier(storage);
});

/// Granular Stock Provider: Widgets subscribing to a specific stock symbol
/// will ONLY re-render when that specific stock updates.
final stockProvider = Provider.family<Stock?, String>((ref, symbol) {
  final marketState = ref.watch(marketFeedProvider);
  return marketState.stocks[symbol];
});
