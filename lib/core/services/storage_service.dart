import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../constants/app_constants.dart';
import '../../features/watchlist/domain/watchlist.dart';
import '../../features/holdings/domain/holding.dart';
import '../../features/trading/domain/trade_order.dart';

class StorageService {
  late Box<String> _walletBox;
  late Box<String> _watchlistsBox;
  late Box<String> _holdingsBox;
  late Box<String> _ordersBox;
  late Box<dynamic> _settingsBox;

  Future<void> init() async {
    await Hive.initFlutter();

    _walletBox = await Hive.openBox<String>(AppConstants.walletBoxName);
    _watchlistsBox = await Hive.openBox<String>(AppConstants.watchlistsBoxName);
    _holdingsBox = await Hive.openBox<String>(AppConstants.holdingsBoxName);
    _ordersBox = await Hive.openBox<String>(AppConstants.ordersBoxName);
    _settingsBox = await Hive.openBox<dynamic>(AppConstants.settingsBoxName);

    await _seedDefaultsIfNecessary();
  }

  Future<void> _seedDefaultsIfNecessary() async {
    // 1. Seed Wallet
    if (!_walletBox.containsKey('balance')) {
      await saveWalletBalance(AppConstants.initialWalletBalanceRupees);
    }

    // 2. Seed Initial Watchlist if empty
    if (_watchlistsBox.isEmpty) {
      final defaultWatchlist = Watchlist(
        id: 'default_wl_1',
        name: 'Nifty 10',
        symbols: AppConstants.initialStocks.map((s) => s.symbol).toList(),
        createdAt: DateTime.now(),
      );
      await saveWatchlist(defaultWatchlist);
    }
  }

  // --- Wallet Operations ---
  double getWalletBalance() {
    final raw = _walletBox.get('balance');
    if (raw == null) return AppConstants.initialWalletBalanceRupees;
    return double.tryParse(raw) ?? AppConstants.initialWalletBalanceRupees;
  }

  Future<void> saveWalletBalance(double balance) async {
    await _walletBox.put('balance', balance.toString());
  }

  // --- Watchlist Operations ---
  List<Watchlist> getWatchlists() {
    final watchlists = <Watchlist>[];
    for (final rawJson in _watchlistsBox.values) {
      try {
        final map = jsonDecode(rawJson) as Map<String, dynamic>;
        watchlists.add(Watchlist.fromJson(map));
      } catch (e) {
        debugPrint('Error parsing watchlist JSON: $e');
      }
    }
    // Sort by createdAt ascending
    watchlists.sort((a, b) => a.createdAt.compareTo(b.createdAt));
    return watchlists;
  }

  Future<void> saveWatchlist(Watchlist watchlist) async {
    final jsonStr = jsonEncode(watchlist.toJson());
    await _watchlistsBox.put(watchlist.id, jsonStr);
  }

  Future<void> deleteWatchlist(String watchlistId) async {
    await _watchlistsBox.delete(watchlistId);
  }

  // --- Holdings Operations ---
  List<Holding> getHoldings() {
    final holdings = <Holding>[];
    for (final rawJson in _holdingsBox.values) {
      try {
        final map = jsonDecode(rawJson) as Map<String, dynamic>;
        holdings.add(Holding.fromJson(map));
      } catch (e) {
        debugPrint('Error parsing holding JSON: $e');
      }
    }
    return holdings;
  }

  Future<void> saveHolding(Holding holding) async {
    final jsonStr = jsonEncode(holding.toJson());
    await _holdingsBox.put(holding.symbol, jsonStr);
  }

  Future<void> deleteHolding(String symbol) async {
    await _holdingsBox.delete(symbol);
  }

  // --- Orders Operations ---
  List<TradeOrder> getOrders() {
    final orders = <TradeOrder>[];
    for (final rawJson in _ordersBox.values) {
      try {
        final map = jsonDecode(rawJson) as Map<String, dynamic>;
        orders.add(TradeOrder.fromJson(map));
      } catch (e) {
        debugPrint('Error parsing order JSON: $e');
      }
    }
    orders.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return orders;
  }

  Future<void> saveOrder(TradeOrder order) async {
    final jsonStr = jsonEncode(order.toJson());
    await _ordersBox.put(order.id, jsonStr);
  }

  // --- Settings / Debug Operations ---
  int getTickIntervalMs() {
    return _settingsBox.get('tickIntervalMs', defaultValue: 1000) as int;
  }

  Future<void> saveTickIntervalMs(int ms) async {
    await _settingsBox.put('tickIntervalMs', ms);
  }

  Future<void> clearAllData() async {
    await _walletBox.clear();
    await _watchlistsBox.clear();
    await _holdingsBox.clear();
    await _ordersBox.clear();
    await _settingsBox.clear();
    await _seedDefaultsIfNecessary();
  }
}
