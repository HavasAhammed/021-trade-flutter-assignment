import '../../features/market/domain/stock.dart';

class AppConstants {
  static const String appName = '021 Trade';
  static const double initialWalletBalanceRupees = 1000000.0; // ₹1,000,000

  // Hive Box Names
  static const String walletBoxName = 'wallet_box';
  static const String watchlistsBoxName = 'watchlists_box';
  static const String holdingsBoxName = 'holdings_box';
  static const String ordersBoxName = 'orders_box';
  static const String settingsBoxName = 'settings_box';

  // The 10 explicit assignment stocks with realistic initial prices in INR
  static final List<Stock> initialStocks = [
    const Stock(
      symbol: 'RELIANCE',
      name: 'Reliance Industries Ltd',
      currentPrice: 2850.50,
      previousPrice: 2840.00,
    ),
    const Stock(
      symbol: 'TCS',
      name: 'Tata Consultancy Services Ltd',
      currentPrice: 3920.00,
      previousPrice: 3910.00,
    ),
    const Stock(
      symbol: 'INFY',
      name: 'Infosys Ltd',
      currentPrice: 1640.25,
      previousPrice: 1648.00,
    ),
    const Stock(
      symbol: 'HDFCBANK',
      name: 'HDFC Bank Ltd',
      currentPrice: 1450.75,
      previousPrice: 1445.00,
    ),
    const Stock(
      symbol: 'ICICIBANK',
      name: 'ICICI Bank Ltd',
      currentPrice: 1080.30,
      previousPrice: 1075.00,
    ),
    const Stock(
      symbol: 'SBIN',
      name: 'State Bank of India',
      currentPrice: 750.60,
      previousPrice: 755.00,
    ),
    const Stock(
      symbol: 'ITC',
      name: 'ITC Ltd',
      currentPrice: 430.40,
      previousPrice: 429.50,
    ),
    const Stock(
      symbol: 'LT',
      name: 'Larsen & Toubro Ltd',
      currentPrice: 3550.80,
      previousPrice: 3540.00,
    ),
    const Stock(
      symbol: 'BHARTIARTL',
      name: 'Bharti Airtel Ltd',
      currentPrice: 1210.15,
      previousPrice: 1205.00,
    ),
    const Stock(
      symbol: 'AXISBANK',
      name: 'Axis Bank Ltd',
      currentPrice: 1095.50,
      previousPrice: 1100.00,
    ),
  ];
}
