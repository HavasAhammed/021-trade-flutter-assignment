import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/utils/money_formatter.dart';
import '../../../core/widgets/flash_container.dart';
import '../../trading/domain/trade_order.dart';
import '../data/market_feed_notifier.dart';

class StockTile extends ConsumerWidget {
  final String symbol;
  final VoidCallback? onTap;
  final void Function(OrderType orderType)? onTradeTap;
  final VoidCallback? onRemove;
  final int? reorderIndex;

  const StockTile({
    super.key,
    required this.symbol,
    this.onTap,
    this.onTradeTap,
    this.onRemove,
    this.reorderIndex,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Granular binding: rebuild ONLY when this specific stock changes
    final stock = ref.watch(stockProvider(symbol));

    if (stock == null) {
      return const SizedBox.shrink();
    }

    final isPositive = stock.absoluteChange >= 0;
    final changeColor =
        isPositive ? AppColors.positiveGreen : AppColors.negativeRed;

    return FlashContainer(
      direction: stock.direction,
      currentPrice: stock.currentPrice,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap ?? () => onTradeTap?.call(OrderType.buy),
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                // Drag handle if inside reorderable list
                if (reorderIndex != null)
                  ReorderableDragStartListener(
                    index: reorderIndex!,
                    child: Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: Icon(
                        Icons.drag_indicator,
                        size: 20,
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withValues(alpha: 0.3),
                      ),
                    ),
                  ),

                // Stock Symbol & Company Name
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        stock.symbol,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                          letterSpacing: 0.2,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        stock.name,
                        style: TextStyle(
                          fontSize: 12,
                          color: Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withValues(alpha: 0.5),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 8),

                // Current Price & Change stats
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      MoneyFormatter.formatRupees(stock.currentPrice),
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: changeColor,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          MoneyFormatter.formatChange(stock.absoluteChange),
                          style: TextStyle(
                            fontSize: 12,
                            color: changeColor,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '(${MoneyFormatter.formatPercentage(stock.percentageChange)})',
                          style: TextStyle(
                            fontSize: 12,
                            color: changeColor,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),

                // Quick BUY / SELL Action Buttons
                if (onTradeTap != null) ...[
                  const SizedBox(width: 10),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      InkWell(
                        onTap: () => onTradeTap!(OrderType.buy),
                        borderRadius: BorderRadius.circular(4),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.positiveGreen,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Text(
                            'BUY',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      InkWell(
                        onTap: () => onTradeTap!(OrderType.sell),
                        borderRadius: BorderRadius.circular(4),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.negativeRed,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Text(
                            'SELL',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],

                // Optional Dismiss/Remove icon
                if (onRemove != null) ...[
                  const SizedBox(width: 4),
                  IconButton(
                    icon: Icon(
                      Icons.close,
                      size: 18,
                      color: Theme.of(context)
                          .colorScheme
                          .onSurface
                          .withValues(alpha: 0.4),
                    ),
                    onPressed: onRemove,
                    tooltip: 'Remove from Watchlist',
                    visualDensity: VisualDensity.compact,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
