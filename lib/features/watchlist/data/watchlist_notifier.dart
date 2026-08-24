import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/services/storage_service.dart';
import '../../../features/market/data/market_feed_notifier.dart';
import '../domain/watchlist.dart';

class WatchlistState {
  final List<Watchlist> watchlists;
  final String activeWatchlistId;

  const WatchlistState({
    required this.watchlists,
    required this.activeWatchlistId,
  });

  Watchlist? get activeWatchlist {
    if (watchlists.isEmpty) return null;
    return watchlists.firstWhere(
      (w) => w.id == activeWatchlistId,
      orElse: () => watchlists.first,
    );
  }

  WatchlistState copyWith({
    List<Watchlist>? watchlists,
    String? activeWatchlistId,
  }) {
    return WatchlistState(
      watchlists: watchlists ?? this.watchlists,
      activeWatchlistId: activeWatchlistId ?? this.activeWatchlistId,
    );
  }
}

class WatchlistNotifier extends StateNotifier<WatchlistState> {
  final StorageService _storageService;
  final _uuid = const Uuid();

  WatchlistNotifier(this._storageService)
      : super(const WatchlistState(watchlists: [], activeWatchlistId: '')) {
    _loadWatchlists();
  }

  void _loadWatchlists() {
    final loaded = _storageService.getWatchlists();
    final activeId = loaded.isNotEmpty ? loaded.first.id : '';
    state = WatchlistState(watchlists: loaded, activeWatchlistId: activeId);
  }

  Future<void> selectWatchlist(String id) async {
    state = state.copyWith(activeWatchlistId: id);
  }

  Future<void> createWatchlist(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;

    final newWl = Watchlist(
      id: _uuid.v4(),
      name: trimmed,
      symbols: const [],
      createdAt: DateTime.now(),
    );

    await _storageService.saveWatchlist(newWl);
    final updatedList = [...state.watchlists, newWl];
    state = WatchlistState(
      watchlists: updatedList,
      activeWatchlistId: newWl.id,
    );
  }

  Future<void> renameWatchlist(String id, String newName) async {
    final trimmed = newName.trim();
    if (trimmed.isEmpty) return;

    final index = state.watchlists.indexWhere((w) => w.id == id);
    if (index == -1) return;

    final updated = state.watchlists[index].copyWith(name: trimmed);
    await _storageService.saveWatchlist(updated);

    final newWatchlists = List<Watchlist>.from(state.watchlists);
    newWatchlists[index] = updated;
    state = state.copyWith(watchlists: newWatchlists);
  }

  Future<void> deleteWatchlist(String id) async {
    if (state.watchlists.length <= 1) {
      // Keep at least one watchlist if possible or allow deletion if user intends
    }

    await _storageService.deleteWatchlist(id);
    final newWatchlists = state.watchlists.where((w) => w.id != id).toList();

    String nextActive = '';
    if (newWatchlists.isNotEmpty) {
      nextActive = newWatchlists.first.id;
    }

    state = WatchlistState(
      watchlists: newWatchlists,
      activeWatchlistId: nextActive,
    );
  }

  Future<bool> addStockToWatchlist(String watchlistId, String symbol) async {
    final index = state.watchlists.indexWhere((w) => w.id == watchlistId);
    if (index == -1) return false;

    final targetWl = state.watchlists[index];

    // Check duplicate
    if (targetWl.symbols.contains(symbol)) {
      return false; // Duplicate symbol in watchlist
    }

    final newSymbols = List<String>.from(targetWl.symbols)..add(symbol);
    final updated = targetWl.copyWith(symbols: newSymbols);
    await _storageService.saveWatchlist(updated);

    final newWatchlists = List<Watchlist>.from(state.watchlists);
    newWatchlists[index] = updated;
    state = state.copyWith(watchlists: newWatchlists);
    return true;
  }

  Future<void> removeStockFromWatchlist(String watchlistId, String symbol) async {
    final index = state.watchlists.indexWhere((w) => w.id == watchlistId);
    if (index == -1) return;

    final targetWl = state.watchlists[index];
    final newSymbols = targetWl.symbols.where((s) => s != symbol).toList();

    final updated = targetWl.copyWith(symbols: newSymbols);
    await _storageService.saveWatchlist(updated);

    final newWatchlists = List<Watchlist>.from(state.watchlists);
    newWatchlists[index] = updated;
    state = state.copyWith(watchlists: newWatchlists);
  }

  Future<void> reorderStock(
      String watchlistId, int oldIndex, int newIndex) async {
    final index = state.watchlists.indexWhere((w) => w.id == watchlistId);
    if (index == -1) return;

    final targetWl = state.watchlists[index];
    final newSymbols = List<String>.from(targetWl.symbols);

    if (newIndex > oldIndex) {
      newIndex -= 1;
    }
    final movedItem = newSymbols.removeAt(oldIndex);
    newSymbols.insert(newIndex, movedItem);

    final updated = targetWl.copyWith(symbols: newSymbols);
    await _storageService.saveWatchlist(updated);

    final newWatchlists = List<Watchlist>.from(state.watchlists);
    newWatchlists[index] = updated;
    state = state.copyWith(watchlists: newWatchlists);
  }
}

final watchlistProvider =
    StateNotifierProvider<WatchlistNotifier, WatchlistState>((ref) {
  final storage = ref.watch(storageServiceProvider);
  return WatchlistNotifier(storage);
});
