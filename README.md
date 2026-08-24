# 021 Trade - Flutter Mock Trading Application

A production-quality, high-performance mock stock trading application built in Flutter for the **021 Trade Flutter Developer Assignment**.

The application features real-time market price simulation, multi-watchlist management with drag-and-drop reordering, buy/sell trade execution with exact decimal financial calculations, continuous portfolio P&L tracking, offline local persistence, and granular state management.

---

## Technical Stack & Key Architecture Decisions

* **Framework**: Flutter (Channel stable, Dart 3.11+)
* **State Management**: `flutter_riverpod` (v2.x) with granular family/selector bindings
* **Local Persistence**: `hive` & `hive_flutter` for persistent wallet, watchlists, holdings, and order logs
* **Financial Calculations**: Decimal-safe integer minor currency units (`DecimalMoney` backed by integer paise) to avoid double floating-point precision drift
* **Formatting**: `intl` with Indian locale currency formatting (`en_IN` format e.g., `₹1,00,000.00`)
* **Architecture**: Feature-first structure (`app/`, `core/`, `features/`) with repository abstraction and domain models

---

## Folder Structure

```text
lib/
├── app/
│   ├── app.dart              # MainNavigationApp with bottom navigation & tab routing
│   ├── router.dart           # Route definitions & ticket modal binding
│   └── theme.dart            # High-density dark & light theme configurations
│
├── core/
│   ├── constants/
│   │   ├── app_colors.dart    # Up/down green/red, dark surface color tokens
│   │   └── app_constants.dart # The 10 explicit target stocks, wallet, & storage keys
│   ├── utils/
│   │   ├── decimal_money.dart   # Integer paise decimal-safe arithmetic engine
│   │   └── money_formatter.dart # Indian currency (`en_IN`), change & % formatting
│   ├── services/
│   │   └── storage_service.dart # Hive storage initialization & persistent box layer
│   └── widgets/
│       ├── empty_state.dart     # Polished reusable empty state widget
│       └── flash_container.dart # Price tick flash animation widget (green/red fade)
│
├── features/
│   ├── market/
│   │   ├── data/             # MarketFeedNotifier (central mock market feed engine)
│   │   ├── domain/           # Stock model, PriceDirection enum
│   │   └── presentation/     # StockTile widget with granular price binding
│   │
│   ├── watchlist/
│   │   ├── data/             # WatchlistNotifier (multi-watchlist CRUD & reordering)
│   │   ├── domain/           # Watchlist model
│   │   └── presentation/     # WatchlistScreen, AddStockDialog, WatchlistDialogs
│   │
│   ├── trading/
│   │   ├── data/             # TradingNotifier (buy/sell validation & trade execution)
│   │   ├── domain/           # TradeOrder model, OrderType enum
│   │   └── presentation/     # TradingTicketSheet, OrdersScreen (history log)
│   │
│   ├── holdings/
│   │   ├── data/             # HoldingsNotifier, portfolio summary & sorted providers
│   │   ├── domain/           # Holding model with live P&L methods
│   │   └── presentation/     # HoldingsScreen, HoldingTile
│   │
│   └── settings/
│       └── presentation/     # SettingsScreen (tick speed, wallet reset, app data reset)
│
└── main.dart                 # App entry point initializing Hive & ProviderScope
```

---

## Key Features

### 1. Centralized Mock Market Engine
* Emits continuous price ticks across all **10 target stocks** (`RELIANCE`, `TCS`, `INFY`, `HDFCBANK`, `ICICIBANK`, `SBIN`, `ITC`, `LT`, `BHARTIARTL`, `AXISBANK`).
* Configurable tick intervals (200ms, 500ms, 1000ms, 2000ms, Paused) controlled dynamically via Settings.
* **Granular Rebuild Performance**: Stock tiles subscribe specifically to `stockProvider(symbol)`. A price update for `RELIANCE` rebuilds *only* the `RELIANCE` row without triggering whole-screen or app-wide re-renders.

### 2. Multi-Watchlist Management
* **Watchlist Operations**: Create, rename, delete watchlists.
* **Stock Management**: Add stocks from available market list (with duplicate prevention), remove stocks, drag-and-drop reordering via `ReorderableListView`.
* **Live Price Indicators**: Stock rows display live LTP, absolute change, percentage change, and brief background color flashes (Green for tick up, Red for tick down).
* **Persistence**: Watchlist names, stock lists, and drag-and-drop order persist across app restarts.

### 3. Buy / Sell Trading Ticket
* Modal bottom sheet prefilled when tapping any stock from Watchlist or Holdings.
* **Buy Validation**: Checks positive quantity, integer inputs, and sufficient wallet balance (`Order Value <= Wallet Balance`).
* **Sell Validation**: Checks positive quantity and available holding quantity (`Sell Qty <= Shares Owned`).
* **Execution Logic**:
  * **BUY**: Deducts exact total cost from wallet balance. Creates new holding or updates existing holding using weighted average purchase price:
    $$\text{New Avg Price} = \frac{(\text{Old Qty} \times \text{Old Avg}) + (\text{Buy Qty} \times \text{Buy Price})}{\text{Old Qty} + \text{Buy Qty}}$$
  * **SELL**: Adds total proceeds to wallet balance. Reduces holding quantity. When quantity hits 0, automatically removes the holding from portfolio.
  * Saves trade execution log to order history.

### 4. Holdings & Portfolio Management
* **Summary Header**: Displays Total Invested Value, Total Current Value, Total P&L (₹), Total P&L (%), and Available Wallet Balance.
* **Aggregate Equality**: Aggregate portfolio P&L strictly equals the sum of individual holding P&Ls.
* **Dynamic Sorting**: Sort holdings by P&L (High-Low) [Default], Symbol (A-Z), or Current Value (High-Low). Holdings re-sort dynamically as live market ticks occur.
* **Empty State**: Polished empty state shown when no stocks are owned.

### 5. Settings & Debug Controls
* Pause / Resume live market simulation.
* Change simulation tick rate speed.
* Reset wallet balance back to initial ₹1,000,000.
* Reset all local application data (clears Hive storage and restores defaults).

---

## How to Run

### Prerequisites
* Flutter SDK (3.19+ stable)
* Dart 3.3+

### Execution Commands

```bash
# 1. Fetch dependencies
flutter pub get

# 2. Run unit & widget test suite
flutter test

# 3. Perform static analysis check
flutter analyze

# 4. Launch application
flutter run
```

---

## Testing Coverage

The application includes a comprehensive automated test suite in `test/unit/` and `test/`:

* `test/unit/decimal_money_test.dart`: Integer paise arithmetic, addition, subtraction, quantity multiplication, and Indian currency formatting.
* `test/unit/trading_calculator_test.dart`: Total order value calculation, weighted average purchase cost math across multiple buys, insufficient wallet balance validation, insufficient holding quantity validation, partial sell logic, and zero-quantity holding removal.
* `test/unit/holdings_test.dart`: Individual holding P&L (₹ and %), aggregate portfolio P&L matching sum of individual holding P&Ls, and sorting logic.
* `test/unit/watchlist_test.dart`: Watchlist creation, rename, deletion, duplicate stock prevention, stock removal, and drag-and-drop reordering index shifts.
* `test/widget_test.dart`: Main application rendering and bottom navigation bar widget test.

Run tests using:
```bash
flutter test
```

---

## Verification Checklist

- [x] Flutter project located at `/Users/havas/Development/assigment`
- [x] `flutter pub get` completes successfully
- [x] `flutter analyze` reports zero warnings/errors
- [x] `flutter test` passes 100% of test cases
- [x] 10 target stocks configured with realistic initial market prices
- [x] Multi-watchlist management (Create, Rename, Delete, Add, Remove, Drag-and-drop reorder)
- [x] Granular price tick updates with green/red flashes
- [x] Buy/Sell ticket with inline validation and weighted average cost calculation
- [x] Holdings screen with live P&L, portfolio summary header, and sorting
- [x] Decimal-safe money arithmetic avoiding floating-point precision loss
- [x] Offline local storage persistence via Hive
