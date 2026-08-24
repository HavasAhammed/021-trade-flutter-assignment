import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/utils/money_formatter.dart';
import '../../market/data/market_feed_notifier.dart';
import '../data/watchlist_notifier.dart';

class AddStockDialog extends ConsumerStatefulWidget {
  final String watchlistId;
  final List<String> existingSymbols;

  const AddStockDialog({
    super.key,
    required this.watchlistId,
    required this.existingSymbols,
  });

  static Future<void> show(
    BuildContext context,
    String watchlistId,
    List<String> existingSymbols,
  ) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => AddStockDialog(
        watchlistId: watchlistId,
        existingSymbols: existingSymbols,
      ),
    );
  }

  @override
  ConsumerState<AddStockDialog> createState() => _AddStockDialogState();
}

class _AddStockDialogState extends ConsumerState<AddStockDialog> {
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final marketState = ref.watch(marketFeedProvider);
    final theme = Theme.of(context);

    // Filter target stocks matching search query
    final availableStocks = AppConstants.initialStocks.where((s) {
      final q = _searchQuery.toLowerCase();
      return s.symbol.toLowerCase().contains(q) ||
          s.name.toLowerCase().contains(q);
    }).toList();

    return DraggableScrollableSheet(
      initialChildSize: 0.75,
      minChildSize: 0.5,
      maxChildSize: 0.9,
      expand: false,
      builder: (context, scrollController) {
        return Column(
          children: [
            // Sheet Header Handle & Title
            Padding(
              padding: const EdgeInsets.only(top: 12, bottom: 8),
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: theme.dividerColor,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Add Stocks to Watchlist',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),

            // Search input field
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
              child: TextField(
                onChanged: (val) => setState(() => _searchQuery = val),
                decoration: InputDecoration(
                  hintText: 'Search stock by symbol or name...',
                  prefixIcon: const Icon(Icons.search, size: 20),
                  isDense: true,
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 8),
            const Divider(),

            // List of available 10 stocks
            Expanded(
              child: ListView.separated(
                controller: scrollController,
                itemCount: availableStocks.length,
                separatorBuilder: (context, index) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final initialStock = availableStocks[index];
                  // Live stock from market engine
                  final liveStock =
                      marketState.stocks[initialStock.symbol] ?? initialStock;
                  final isAlreadyAdded =
                      widget.existingSymbols.contains(liveStock.symbol);

                  return ListTile(
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                    title: Row(
                      children: [
                        Text(
                          liveStock.symbol,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                        if (isAlreadyAdded) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primary
                                  .withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              'ADDED',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: theme.colorScheme.primary,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    subtitle: Text(
                      liveStock.name,
                      style: TextStyle(
                        fontSize: 12,
                        color:
                            theme.colorScheme.onSurface.withValues(alpha: 0.6),
                      ),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          MoneyFormatter.formatRupees(liveStock.currentPrice),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(width: 12),
                        IconButton(
                          icon: Icon(
                            isAlreadyAdded
                                ? Icons.check_circle
                                : Icons.add_circle_outline,
                            color: isAlreadyAdded
                                ? Colors.grey
                                : theme.colorScheme.primary,
                          ),
                          onPressed: isAlreadyAdded
                              ? null
                              : () async {
                                  final success = await ref
                                      .read(watchlistProvider.notifier)
                                      .addStockToWatchlist(
                                          widget.watchlistId, liveStock.symbol);

                                  if (mounted) {
                                    if (success) {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            'Added ${liveStock.symbol} to watchlist',
                                          ),
                                          duration: const Duration(seconds: 1),
                                        ),
                                      );
                                    }
                                  }
                                },
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}
