import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/utils/money_formatter.dart';
import '../../market/data/market_feed_notifier.dart';
import '../../trading/data/trading_notifier.dart';
import '../../watchlist/data/watchlist_notifier.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final marketState = ref.watch(marketFeedProvider);
    final marketNotifier = ref.read(marketFeedProvider.notifier);
    final tradingState = ref.watch(tradingProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings & Debug Controls'),
      ),
      body: ListView(
        children: [
          // Section 1: Market Engine Controls
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              'MARKET SIMULATION ENGINE',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.8,
                color: theme.colorScheme.primary,
              ),
            ),
          ),
          SwitchListTile(
            title: const Text('Pause Price Feed'),
            subtitle: Text(
              marketState.isPaused
                  ? 'Price ticks are currently paused'
                  : 'Emitting live price ticks continuously',
            ),
            value: marketState.isPaused,
            onChanged: (_) => marketNotifier.togglePause(),
          ),
          ListTile(
            title: const Text('Tick Rate Speed'),
            subtitle: Text('${marketState.tickIntervalMs} ms per tick'),
            trailing: DropdownButton<int>(
              value: marketState.tickIntervalMs,
              items: const [
                DropdownMenuItem(value: 200, child: Text('200 ms (Fastest)')),
                DropdownMenuItem(value: 500, child: Text('500 ms (Fast)')),
                DropdownMenuItem(value: 1000, child: Text('1000 ms (Normal)')),
                DropdownMenuItem(value: 2000, child: Text('2000 ms (Slow)')),
              ],
              onChanged: (val) {
                if (val != null) {
                  marketNotifier.setTickInterval(val);
                }
              },
            ),
          ),

          const Divider(height: 32),

          // Section 2: Wallet Controls
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Text(
              'WALLET CONTROLS',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.8,
                color: theme.colorScheme.primary,
              ),
            ),
          ),
          ListTile(
            title: const Text('Available Wallet Balance'),
            subtitle: Text(
              MoneyFormatter.formatRupees(tradingState.walletBalanceRupees),
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            trailing: ElevatedButton(
              onPressed: () async {
                await ref.read(tradingProvider.notifier).resetWallet(
                      AppConstants.initialWalletBalanceRupees,
                    );
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Wallet reset to ₹1,000,000'),
                    ),
                  );
                }
              },
              child: const Text('Reset Wallet'),
            ),
          ),

          const Divider(height: 32),

          // Section 3: Storage & Data Reset
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Text(
              'DATA & PERSISTENCE',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.8,
                color: theme.colorScheme.error,
              ),
            ),
          ),
          ListTile(
            title: Text(
              'Reset All Application Data',
              style: TextStyle(color: theme.colorScheme.error),
            ),
            subtitle: const Text(
              'Clears all local Hive storage (watchlists, holdings, orders) and resets to initial defaults.',
            ),
            trailing: IconButton(
              icon: Icon(Icons.delete_forever, color: theme.colorScheme.error),
              onPressed: () async {
                final messenger = ScaffoldMessenger.of(context);
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Reset All App Data?'),
                    content: const Text(
                      'This will delete all saved watchlists, holdings, and order history. Are you sure?',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('Cancel'),
                      ),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: theme.colorScheme.error,
                          foregroundColor: theme.colorScheme.onError,
                        ),
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text('Reset All'),
                      ),
                    ],
                  ),
                );

                if (confirm == true) {
                  final storage = ref.read(storageServiceProvider);
                  await storage.clearAllData();
                  // Refresh providers
                  ref.read(watchlistProvider.notifier).selectWatchlist('default_wl_1');
                  ref.read(tradingProvider.notifier).resetWallet(AppConstants.initialWalletBalanceRupees);
                  messenger.showSnackBar(
                    const SnackBar(
                      content: Text('Application data successfully reset'),
                    ),
                  );
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}
