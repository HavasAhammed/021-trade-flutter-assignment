import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/utils/money_formatter.dart';
import '../../../core/widgets/flash_container.dart';
import '../../market/data/market_feed_notifier.dart';
import '../../market/domain/stock.dart';
import '../../trading/domain/trade_order.dart';
import '../domain/holding.dart';

class HoldingTile extends ConsumerWidget {
  final Holding holding;
  final VoidCallback? onTap;
  final void Function(OrderType orderType)? onTradeTap;

  const HoldingTile({
    super.key,
    required this.holding,
    this.onTap,
    this.onTradeTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    // Subscribe granularly to this stock's live market feed
    final stock = ref.watch(stockProvider(holding.symbol));
    final livePrice = stock?.currentPrice ?? holding.averageCostRupees;

    final currentValue = holding.currentValueRupees(livePrice);
    final pnl = holding.profitLossRupees(livePrice);
    final pnlPct = holding.profitLossPercentage(livePrice);
    final isPositive = pnl >= 0;
    final pnlColor = isPositive ? AppColors.positiveGreen : AppColors.negativeRed;

    return FlashContainer(
      direction: stock?.direction ?? PriceDirection.unchanged,
      currentPrice: livePrice,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap ?? () => onTradeTap?.call(OrderType.buy),
          borderRadius: BorderRadius.circular(10),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Column(
              children: [
                // Top Row: Symbol, Quantity, Live Value & Quick Buy/Sell
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Text(
                          holding.symbol,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.surface,
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(color: theme.dividerColor),
                          ),
                          child: Text(
                            '${holding.quantity} Qty',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: theme.colorScheme.onSurface
                                  .withValues(alpha: 0.7),
                            ),
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              MoneyFormatter.formatRupees(currentValue),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                            Text(
                              'LTP: ${MoneyFormatter.formatRupees(livePrice)}',
                              style: TextStyle(
                                fontSize: 11,
                                color: theme.colorScheme.onSurface
                                    .withValues(alpha: 0.5),
                              ),
                            ),
                          ],
                        ),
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
                      ],
                    ),
                  ],
                ),

                const SizedBox(height: 8),

                // Bottom Row: Avg Cost, Invested & Live P&L
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Avg: ${MoneyFormatter.formatRupees(holding.averageCostRupees)}',
                      style: TextStyle(
                        fontSize: 12,
                        color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                      ),
                    ),
                    Row(
                      children: [
                        Text(
                          'P&L: ',
                          style: TextStyle(
                            fontSize: 12,
                            color: theme.colorScheme.onSurface
                                .withValues(alpha: 0.6),
                          ),
                        ),
                        Text(
                          '${MoneyFormatter.formatChange(pnl)} (${MoneyFormatter.formatPercentage(pnlPct)})',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: pnlColor,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
