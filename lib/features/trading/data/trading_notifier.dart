import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/services/storage_service.dart';
import '../../../core/utils/decimal_money.dart';
import '../../holdings/data/holdings_notifier.dart';
import '../../market/data/market_feed_notifier.dart';
import '../../holdings/domain/holding.dart';
import '../domain/trade_order.dart';

class TradeResult {
  final bool isSuccess;
  final String message;

  const TradeResult.success(this.message) : isSuccess = true;
  const TradeResult.failure(this.message) : isSuccess = false;
}

class TradingState {
  final double walletBalanceRupees;
  final List<TradeOrder> orders;

  const TradingState({
    required this.walletBalanceRupees,
    required this.orders,
  });

  DecimalMoney get walletMoney => DecimalMoney.fromRupees(walletBalanceRupees);

  TradingState copyWith({
    double? walletBalanceRupees,
    List<TradeOrder>? orders,
  }) {
    return TradingState(
      walletBalanceRupees: walletBalanceRupees ?? this.walletBalanceRupees,
      orders: orders ?? this.orders,
    );
  }
}

class TradingNotifier extends StateNotifier<TradingState> {
  final StorageService _storageService;
  final Ref _ref;
  final _uuid = const Uuid();

  TradingNotifier(this._storageService, this._ref)
      : super(const TradingState(walletBalanceRupees: 0, orders: [])) {
    _loadState();
  }

  void _loadState() {
    final balance = _storageService.getWalletBalance();
    final orders = _storageService.getOrders();
    state = TradingState(walletBalanceRupees: balance, orders: orders);
  }

  Future<TradeResult> executeBuyOrder({
    required String symbol,
    required int quantity,
    required double executionPriceRupees,
  }) async {
    if (quantity <= 0) {
      return const TradeResult.failure('Quantity must be greater than 0');
    }

    final totalOrderValue = DecimalMoney.fromRupees(executionPriceRupees) * quantity;
    final walletMoney = DecimalMoney.fromRupees(state.walletBalanceRupees);

    if (totalOrderValue.paise > walletMoney.paise) {
      return const TradeResult.failure(
        'Insufficient wallet balance for this order.',
      );
    }

    // 1. Deduct Wallet Balance
    final newWalletMoney = walletMoney - totalOrderValue;
    final newWalletBalance = newWalletMoney.toRupees();
    await _storageService.saveWalletBalance(newWalletBalance);

    // 2. Update or Create Holding with Weighted Average Cost
    final existingHolding =
        _ref.read(holdingsProvider.notifier).getHoldingForSymbol(symbol);

    Holding updatedHolding;
    if (existingHolding == null) {
      updatedHolding = Holding(
        symbol: symbol,
        quantity: quantity,
        averageCostRupees: executionPriceRupees,
      );
    } else {
      final oldQty = existingHolding.quantity;
      final newQty = oldQty + quantity;

      // Weighted Average Purchase Price Calculation
      final oldTotalValue = existingHolding.investedMoney;
      final newTotalValue = oldTotalValue + totalOrderValue;
      final newAvgCostMoney = newTotalValue / newQty;

      updatedHolding = Holding(
        symbol: symbol,
        quantity: newQty,
        averageCostRupees: newAvgCostMoney.toRupees(),
      );
    }
    await _storageService.saveHolding(updatedHolding);

    // 3. Log Trade Order
    final order = TradeOrder(
      id: _uuid.v4(),
      symbol: symbol,
      type: OrderType.buy,
      quantity: quantity,
      executionPriceRupees: executionPriceRupees,
      totalAmountRupees: totalOrderValue.toRupees(),
      timestamp: DateTime.now(),
    );
    await _storageService.saveOrder(order);

    // 4. Update state & notifier dependents
    _ref.read(holdingsProvider.notifier).loadHoldings();
    state = TradingState(
      walletBalanceRupees: newWalletBalance,
      orders: [order, ...state.orders],
    );

    return TradeResult.success(
      'Successfully bought $quantity shares of $symbol',
    );
  }

  Future<TradeResult> executeSellOrder({
    required String symbol,
    required int quantity,
    required double executionPriceRupees,
  }) async {
    if (quantity <= 0) {
      return const TradeResult.failure('Quantity must be greater than 0');
    }

    final existingHolding =
        _ref.read(holdingsProvider.notifier).getHoldingForSymbol(symbol);

    if (existingHolding == null || existingHolding.quantity < quantity) {
      final available = existingHolding?.quantity ?? 0;
      return TradeResult.failure(
        'Insufficient holding. You hold $available shares of $symbol.',
      );
    }

    final proceedsMoney = DecimalMoney.fromRupees(executionPriceRupees) * quantity;
    final walletMoney = DecimalMoney.fromRupees(state.walletBalanceRupees);

    // 1. Add Proceeds to Wallet Balance
    final newWalletMoney = walletMoney + proceedsMoney;
    final newWalletBalance = newWalletMoney.toRupees();
    await _storageService.saveWalletBalance(newWalletBalance);

    // 2. Reduce or Remove Holding
    final remainingQty = existingHolding.quantity - quantity;
    if (remainingQty == 0) {
      await _storageService.deleteHolding(symbol);
    } else {
      final updatedHolding = existingHolding.copyWith(quantity: remainingQty);
      await _storageService.saveHolding(updatedHolding);
    }

    // 3. Log Trade Order
    final order = TradeOrder(
      id: _uuid.v4(),
      symbol: symbol,
      type: OrderType.sell,
      quantity: quantity,
      executionPriceRupees: executionPriceRupees,
      totalAmountRupees: proceedsMoney.toRupees(),
      timestamp: DateTime.now(),
    );
    await _storageService.saveOrder(order);

    // 4. Update state & notifier dependents
    _ref.read(holdingsProvider.notifier).loadHoldings();
    state = TradingState(
      walletBalanceRupees: newWalletBalance,
      orders: [order, ...state.orders],
    );

    return TradeResult.success(
      'Successfully sold $quantity shares of $symbol',
    );
  }

  Future<void> resetWallet(double amountRupees) async {
    await _storageService.saveWalletBalance(amountRupees);
    state = state.copyWith(walletBalanceRupees: amountRupees);
  }
}

final tradingProvider =
    StateNotifierProvider<TradingNotifier, TradingState>((ref) {
  final storage = ref.watch(storageServiceProvider);
  return TradingNotifier(storage, ref);
});
