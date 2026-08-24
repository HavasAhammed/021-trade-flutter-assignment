import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/utils/money_formatter.dart';
import '../../../core/widgets/empty_state.dart';
import '../../trading/data/trading_notifier.dart';
import '../../trading/domain/trade_order.dart';
import '../data/holdings_notifier.dart';
import 'holding_tile.dart';

typedef TradeTapCallback = void Function(String symbol, {OrderType orderType});

class HoldingsScreen extends ConsumerWidget {
  final TradeTapCallback onHoldingTap;

  const HoldingsScreen({
    super.key,
    required this.onHoldingTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final portfolioSummary = ref.watch(portfolioSummaryProvider);
    final sortedHoldings = ref.watch(sortedHoldingsProvider);
    final holdingsState = ref.watch(holdingsProvider);
    final tradingState = ref.watch(tradingProvider);
    final holdingsNotifier = ref.read(holdingsProvider.notifier);

    final totalPnl = portfolioSummary.totalProfitLossRupees;
    final totalPnlPct = portfolioSummary.totalProfitLossPercentage;
    final isPnlPositive = totalPnl >= 0;
    final pnlColor = isPnlPositive ? AppColors.positiveGreen : AppColors.negativeRed;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Portfolio & Holdings'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: theme.colorScheme.primary.withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.account_balance_wallet,
                        size: 14, color: AppColors.brandPrimary),
                    const SizedBox(width: 4),
                    Text(
                      MoneyFormatter.formatRupees(tradingState.walletBalanceRupees),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppColors.brandPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Portfolio Summary Header Card
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: theme.cardTheme.color,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: theme.dividerColor),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'INVESTED VALUE',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.5,
                            color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          MoneyFormatter.formatRupees(
                              portfolioSummary.totalInvestedRupees),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          'CURRENT VALUE',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.5,
                            color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          MoneyFormatter.formatRupees(
                              portfolioSummary.totalCurrentValueRupees),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const Divider(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'TOTAL P&L',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                        color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                      ),
                    ),
                    Row(
                      children: [
                        Text(
                          MoneyFormatter.formatChange(totalPnl),
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: pnlColor,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: pnlColor.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            MoneyFormatter.formatPercentage(totalPnlPct),
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: pnlColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Sorting Selector Bar
          if (sortedHoldings.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Row(
                children: [
                  Text(
                    'Sort by:',
                    style: TextStyle(
                      fontSize: 12,
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          ChoiceChip(
                            label: const Text('P&L (High to Low)'),
                            selected: holdingsState.sortBy ==
                                HoldingSortBy.profitLossDesc,
                            onSelected: (_) => holdingsNotifier
                                .setSortBy(HoldingSortBy.profitLossDesc),
                            visualDensity: VisualDensity.compact,
                          ),
                          const SizedBox(width: 6),
                          ChoiceChip(
                            label: const Text('Symbol (A-Z)'),
                            selected: holdingsState.sortBy ==
                                HoldingSortBy.symbolAsc,
                            onSelected: (_) => holdingsNotifier
                                .setSortBy(HoldingSortBy.symbolAsc),
                            visualDensity: VisualDensity.compact,
                          ),
                          const SizedBox(width: 6),
                          ChoiceChip(
                            label: const Text('Value (High to Low)'),
                            selected: holdingsState.sortBy ==
                                HoldingSortBy.currentValueDesc,
                            onSelected: (_) => holdingsNotifier
                                .setSortBy(HoldingSortBy.currentValueDesc),
                            visualDensity: VisualDensity.compact,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

          const SizedBox(height: 4),
          const Divider(height: 1),

          // Holdings List or Empty State
          Expanded(
            child: sortedHoldings.isEmpty
                ? const EmptyStateWidget(
                    icon: Icons.account_balance,
                    title: 'No Active Holdings',
                    description:
                        'Buy stocks from your watchlist to build your portfolio.',
                  )
                : ListView.separated(
                    itemCount: sortedHoldings.length,
                    separatorBuilder: (context, index) =>
                        const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final holding = sortedHoldings[index];
                      return HoldingTile(
                        holding: holding,
                        onTap: () => onHoldingTap(holding.symbol),
                        onTradeTap: (orderType) =>
                            onHoldingTap(holding.symbol, orderType: orderType),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
