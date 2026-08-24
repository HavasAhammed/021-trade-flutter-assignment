import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/constants/app_constants.dart';
import '../features/holdings/presentation/holdings_screen.dart';
import '../features/settings/presentation/settings_screen.dart';
import '../features/trading/presentation/orders_screen.dart';
import '../features/trading/presentation/trading_ticket_sheet.dart';
import '../features/watchlist/presentation/watchlist_screen.dart';
import 'theme.dart';

class MainNavigationApp extends ConsumerStatefulWidget {
  const MainNavigationApp({super.key});

  @override
  ConsumerState<MainNavigationApp> createState() => _MainNavigationAppState();
}

class _MainNavigationAppState extends ConsumerState<MainNavigationApp> {
  int _currentIndex = 0;

  void _openTradingTicket(String symbol) {
    TradingTicketSheet.show(context, symbol: symbol);
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      WatchlistScreen(onStockTap: _openTradingTicket),
      HoldingsScreen(onHoldingTap: _openTradingTicket),
      const OrdersScreen(),
      const SettingsScreen(),
    ];

    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.dark, // High-density dark trading mode as default
      home: Scaffold(
        body: IndexedStack(
          index: _currentIndex,
          children: screens,
        ),
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) => setState(() => _currentIndex = index),
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.show_chart),
              activeIcon: Icon(Icons.show_chart_rounded),
              label: 'Watchlists',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.account_balance_wallet_outlined),
              activeIcon: Icon(Icons.account_balance_wallet),
              label: 'Holdings',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.receipt_long_outlined),
              activeIcon: Icon(Icons.receipt_long),
              label: 'Orders',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.settings_outlined),
              activeIcon: Icon(Icons.settings),
              label: 'Settings',
            ),
          ],
        ),
      ),
    );
  }
}
