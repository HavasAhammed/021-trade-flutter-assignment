import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/empty_state.dart';
import '../../market/presentation/stock_tile.dart';
import '../../trading/domain/trade_order.dart';
import '../data/watchlist_notifier.dart';
import 'add_stock_dialog.dart';
import 'watchlist_dialogs.dart';

typedef TradeTapCallback = void Function(String symbol, {OrderType orderType});

class WatchlistScreen extends ConsumerWidget {
  final TradeTapCallback onStockTap;

  const WatchlistScreen({
    super.key,
    required this.onStockTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final watchlistState = ref.watch(watchlistProvider);
    final notifier = ref.read(watchlistProvider.notifier);
    final theme = Theme.of(context);

    if (watchlistState.watchlists.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Watchlists')),
        body: EmptyStateWidget(
          icon: Icons.list_alt,
          title: 'No Watchlists',
          description: 'Create your first watchlist to track market stocks.',
          actionLabel: 'Create Watchlist',
          onAction: () async {
            final name = await WatchlistDialogs.showCreateDialog(context);
            if (name != null) {
              await notifier.createWatchlist(name);
            }
          },
        ),
      );
    }

    final activeWatchlist = watchlistState.activeWatchlist;
    if (activeWatchlist == null) return const SizedBox.shrink();

    return Scaffold(
      appBar: AppBar(
        title: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: watchlistState.watchlists.map((wl) {
              final isActive = wl.id == activeWatchlist.id;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: FilterChip(
                  label: Text(wl.name),
                  selected: isActive,
                  onSelected: (_) => notifier.selectWatchlist(wl.id),
                  selectedColor: theme.colorScheme.primary.withValues(alpha: 0.2),
                  checkmarkColor: theme.colorScheme.primary,
                  labelStyle: TextStyle(
                    fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                    color: isActive
                        ? theme.colorScheme.primary
                        : theme.colorScheme.onSurface,
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: 'Create Watchlist',
            onPressed: () async {
              final name = await WatchlistDialogs.showCreateDialog(context);
              if (name != null) {
                await notifier.createWatchlist(name);
              }
            },
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert),
            onSelected: (val) async {
              if (val == 'rename') {
                final newName = await WatchlistDialogs.showRenameDialog(
                  context,
                  activeWatchlist.name,
                );
                if (newName != null) {
                  await notifier.renameWatchlist(activeWatchlist.id, newName);
                }
              } else if (val == 'delete') {
                final confirm = await WatchlistDialogs.showDeleteConfirmation(
                  context,
                  activeWatchlist.name,
                );
                if (confirm) {
                  await notifier.deleteWatchlist(activeWatchlist.id);
                }
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'rename',
                child: Row(
                  children: [
                    Icon(Icons.edit, size: 18),
                    SizedBox(width: 8),
                    Text('Rename Watchlist'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(Icons.delete,
                        size: 18, color: theme.colorScheme.error),
                    const SizedBox(width: 8),
                    Text('Delete Watchlist',
                        style: TextStyle(color: theme.colorScheme.error)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          // Sub-header bar with stock count and Add Stock button
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            color: theme.colorScheme.surface,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${activeWatchlist.symbols.length} Stocks',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                  ),
                ),
                TextButton.icon(
                  onPressed: () {
                    AddStockDialog.show(
                      context,
                      activeWatchlist.id,
                      activeWatchlist.symbols,
                    );
                  },
                  icon: const Icon(Icons.add, size: 16),
                  label: const Text('Add Stock'),
                ),
              ],
            ),
          ),
          const Divider(height: 1),

          // Watchlist Stock List or Empty State
          Expanded(
            child: activeWatchlist.symbols.isEmpty
                ? EmptyStateWidget(
                    icon: Icons.add_chart,
                    title: 'Watchlist is Empty',
                    description:
                        'Tap "Add Stock" to populate "${activeWatchlist.name}" with market stocks.',
                    actionLabel: 'Add Stock',
                    onAction: () {
                      AddStockDialog.show(
                        context,
                        activeWatchlist.id,
                        activeWatchlist.symbols,
                      );
                    },
                  )
                : ReorderableListView.builder(
                    itemCount: activeWatchlist.symbols.length,
                    onReorder: (oldIdx, newIdx) {
                      notifier.reorderStock(
                          activeWatchlist.id, oldIdx, newIdx);
                    },
                    itemBuilder: (context, index) {
                      final symbol = activeWatchlist.symbols[index];
                      return StockTile(
                        key: ValueKey('${activeWatchlist.id}_$symbol'),
                        symbol: symbol,
                        reorderIndex: index,
                        onTap: () => onStockTap(symbol),
                        onTradeTap: (orderType) =>
                            onStockTap(symbol, orderType: orderType),
                        onRemove: () {
                          notifier.removeStockFromWatchlist(
                              activeWatchlist.id, symbol);
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
