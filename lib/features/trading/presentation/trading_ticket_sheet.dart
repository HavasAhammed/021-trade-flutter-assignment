import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/utils/money_formatter.dart';
import '../../holdings/data/holdings_notifier.dart';
import '../../holdings/domain/holding.dart';
import '../../market/data/market_feed_notifier.dart';
import '../data/trading_notifier.dart';
import '../domain/trade_order.dart';

class TradingTicketSheet extends ConsumerStatefulWidget {
  final String initialSymbol;
  final OrderType initialOrderType;

  const TradingTicketSheet({
    super.key,
    required this.initialSymbol,
    this.initialOrderType = OrderType.buy,
  });

  static Future<void> show(
    BuildContext context, {
    required String symbol,
    OrderType orderType = OrderType.buy,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: TradingTicketSheet(
          initialSymbol: symbol,
          initialOrderType: orderType,
        ),
      ),
    );
  }

  @override
  ConsumerState<TradingTicketSheet> createState() => _TradingTicketSheetState();
}

class _TradingTicketSheetState extends ConsumerState<TradingTicketSheet> {
  late String _selectedSymbol;
  late OrderType _orderType;
  final TextEditingController _qtyController = TextEditingController(text: '1');
  String? _inlineError;

  @override
  void initState() {
    super.initState();
    _selectedSymbol = widget.initialSymbol;
    _orderType = widget.initialOrderType;
  }

  @override
  void dispose() {
    _qtyController.dispose();
    super.dispose();
  }

  int get _quantity {
    final text = _qtyController.text.trim();
    if (text.isEmpty) return 0;
    return int.tryParse(text) ?? 0;
  }

  void _validateInput(double currentLtp, double walletBalance, int currentHoldingQty) {
    final qty = _quantity;
    if (qty <= 0) {
      setState(() => _inlineError = 'Please enter a quantity greater than 0');
      return;
    }

    if (_orderType == OrderType.buy) {
      final totalValue = qty * currentLtp;
      if (totalValue > walletBalance) {
        setState(() => _inlineError =
            'Insufficient balance. Order needs ${MoneyFormatter.formatRupees(totalValue)}, available balance is ${MoneyFormatter.formatRupees(walletBalance)}');
        return;
      }
    } else {
      if (qty > currentHoldingQty) {
        setState(() => _inlineError =
            'Exceeds available holding. You only own $currentHoldingQty shares of $_selectedSymbol');
        return;
      }
    }

    setState(() => _inlineError = null);
  }

  void _adjustQty(int delta, double currentLtp, double walletBalance, int currentHoldingQty) {
    final newQty = (_quantity + delta).clamp(1, 999999);
    _qtyController.text = newQty.toString();
    _validateInput(currentLtp, walletBalance, currentHoldingQty);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final marketState = ref.watch(marketFeedProvider);
    final tradingState = ref.watch(tradingProvider);
    final holdingsState = ref.watch(holdingsProvider);

    final stock = marketState.stocks[_selectedSymbol];
    final currentLtp = stock?.currentPrice ?? 0.0;

    final holding = holdingsState.holdings.firstWhere(
      (h) => h.symbol == _selectedSymbol,
      orElse: () => Holding(symbol: _selectedSymbol, quantity: 0, averageCostRupees: 0),
    );
    final currentHoldingQty = holding.quantity;

    final isBuy = _orderType == OrderType.buy;
    final primaryColor = isBuy ? AppColors.positiveGreen : AppColors.negativeRed;
    final totalOrderValue = _quantity * currentLtp;

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Sheet Handle & Drag Bar
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: theme.dividerColor,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Symbol & Stock Switcher Selector Header
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _selectedSymbol,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                        ),
                      ),
                      Text(
                        stock?.name ?? '',
                        style: TextStyle(
                          fontSize: 13,
                          color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                        ),
                      ),
                    ],
                  ),
                ),

                // Live Market Price Display
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text(
                      'LIVE LTP',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey,
                      ),
                    ),
                    Text(
                      MoneyFormatter.formatRupees(currentLtp),
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: primaryColor,
                      ),
                    ),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 20),

            // BUY / SELL Toggle Segmented Button
            Container(
              height: 48,
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: theme.dividerColor),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        setState(() => _orderType = OrderType.buy);
                        _validateInput(
                            currentLtp, tradingState.walletBalanceRupees, currentHoldingQty);
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        decoration: BoxDecoration(
                          color: isBuy
                              ? AppColors.positiveGreen
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          'BUY',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: isBuy
                                ? Colors.white
                                : theme.colorScheme.onSurface,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        setState(() => _orderType = OrderType.sell);
                        _validateInput(
                            currentLtp, tradingState.walletBalanceRupees, currentHoldingQty);
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        decoration: BoxDecoration(
                          color: !isBuy
                              ? AppColors.negativeRed
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          'SELL',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: !isBuy
                                ? Colors.white
                                : theme.colorScheme.onSurface,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Available Info Banner (Wallet Balance for Buy / Shares Owned for Sell)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: primaryColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: primaryColor.withValues(alpha: 0.3)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    isBuy ? 'Available Wallet Balance:' : 'Shares Currently Owned:',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.8),
                    ),
                  ),
                  Text(
                    isBuy
                        ? MoneyFormatter.formatRupees(tradingState.walletBalanceRupees)
                        : '$currentHoldingQty Shares',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: primaryColor,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Quantity Input & Stepper
            const Text(
              'QUANTITY',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.5,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 8),

            Row(
              children: [
                IconButton.outlined(
                  onPressed: () => _adjustQty(
                      -1, currentLtp, tradingState.walletBalanceRupees, currentHoldingQty),
                  icon: const Icon(Icons.remove),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _qtyController,
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    onChanged: (_) => _validateInput(
                        currentLtp, tradingState.walletBalanceRupees, currentHoldingQty),
                    decoration: InputDecoration(
                      contentPadding: const EdgeInsets.symmetric(vertical: 12),
                      errorText: _inlineError,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.outlined(
                  onPressed: () => _adjustQty(
                      1, currentLtp, tradingState.walletBalanceRupees, currentHoldingQty),
                  icon: const Icon(Icons.add),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // Quick Qty Shortcut Buttons
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [5, 10, 25, 50, 100].map((step) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        visualDensity: VisualDensity.compact,
                      ),
                      onPressed: () {
                        _qtyController.text = step.toString();
                        _validateInput(
                            currentLtp, tradingState.walletBalanceRupees, currentHoldingQty);
                      },
                      child: Text('+$step'),
                    ),
                  );
                }).toList(),
              ),
            ),

            const SizedBox(height: 24),

            // Order Value Summary Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Market Price (LTP)',
                        style: TextStyle(color: Colors.grey, fontSize: 13),
                      ),
                      Text(
                        MoneyFormatter.formatRupees(currentLtp),
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Quantity',
                        style: TextStyle(color: Colors.grey, fontSize: 13),
                      ),
                      Text(
                        '$_quantity',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                  const Divider(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Total Order Value',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      Text(
                        MoneyFormatter.formatRupees(totalOrderValue),
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                          color: primaryColor,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Confirm Submit Button
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: _inlineError != null || _quantity <= 0
                    ? null
                    : () async {
                        final navigator = Navigator.of(context);
                        final messenger = ScaffoldMessenger.of(context);
                        final notifier = ref.read(tradingProvider.notifier);
                        final result = isBuy
                            ? await notifier.executeBuyOrder(
                                symbol: _selectedSymbol,
                                quantity: _quantity,
                                executionPriceRupees: currentLtp,
                              )
                            : await notifier.executeSellOrder(
                                symbol: _selectedSymbol,
                                quantity: _quantity,
                                executionPriceRupees: currentLtp,
                              );

                        navigator.pop();
                        messenger.showSnackBar(
                          SnackBar(
                            content: Text(result.message),
                            backgroundColor: result.isSuccess
                                ? primaryColor
                                : theme.colorScheme.error,
                            duration: const Duration(seconds: 2),
                          ),
                        );
                      },
                child: Text(
                  '${isBuy ? 'BUY' : 'SELL'} $_selectedSymbol',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
