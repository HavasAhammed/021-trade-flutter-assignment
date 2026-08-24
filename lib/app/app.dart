import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/constants/app_constants.dart';
import '../features/holdings/presentation/holdings_screen.dart';
import '../features/settings/presentation/settings_screen.dart';
import '../features/trading/domain/trade_order.dart';
import '../features/trading/presentation/orders_screen.dart';
import '../features/trading/presentation/trading_ticket_sheet.dart';
import '../features/watchlist/presentation/watchlist_screen.dart';
import 'theme.dart';

class MainNavigationApp extends StatelessWidget {
  const MainNavigationApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.dark, // High-density dark trading mode as default
      home: const MainNavigationHomeScreen(),
    );
  }
}

class MainNavigationHomeScreen extends ConsumerStatefulWidget {
  const MainNavigationHomeScreen({super.key});

  @override
  ConsumerState<MainNavigationHomeScreen> createState() =>
      _MainNavigationHomeScreenState();
}

class _MainNavigationHomeScreenState
    extends ConsumerState<MainNavigationHomeScreen> {
  int _currentIndex = 0;

  void _openTradingTicket(String symbol, {OrderType orderType = OrderType.buy}) {
    // context here is UNDER MaterialApp, providing Navigator and MaterialLocalizations
    TradingTicketSheet.show(context, symbol: symbol, orderType: orderType);
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      WatchlistScreen(onStockTap: _openTradingTicket),
      HoldingsScreen(onHoldingTap: _openTradingTicket),
      const OrdersScreen(),
      const SettingsScreen(),
    ];

    return Scaffold(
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
    );
  }
}
