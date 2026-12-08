# trading_app
# Trading App (Flutter)

A simulated stock-trading app built for the Flutter assignment. It has a mock real-time market feed, multiple persistent watchlists, a validated Buy/Sell ticket, and a holdings screen with live P&L. There is no backend: all prices come from an in-app mock feed.

- **Walkthrough video:** `<add Loom / screen-recording link here>`
- **Repository:** https://github.com/pawanv013/trading_app

---

## Tested environment

| Tool | Version |
|---|---|
| Flutter | 3.47.6 (stable channel) |
| Dart | 3.13.5 |
| DevTools | 2.60.0 |
| Android SDK / build-tools | 37.0.0 |
| JDK | Temurin 21.0.12 |
| Xcode | 27.2 |
| Host OS | macOS (Apple Silicon, darwin-arm64) |

`flutter doctor -v` reports no issues on this setup. Target platforms: **Android and iOS**.

---

## How to run


git clone https://github.com/pawanv013/trading_app.git
cd trading_app
flutter pub get
flutter run


No other setup is needed. The Drift database code (`lib/core/db/app_database.g.dart`) is generated and **committed to the repo**, so you do not need to run `build_runner`.

Only if you change the database tables in `lib/core/db/app_database.dart`, regenerate it:


dart run build_runner build --delete-conflicting-outputs


Run the tests:


flutter test
flutter analyze


To start from a clean state (fresh wallet and default watchlist), uninstall the app or clear its storage. Hot restart does not clear the database.

---

## Stocks

RELIANCE, TCS, INFY, HDFCBANK, ICICIBANK, SBIN, ITC, LT, BHARTIARTL, AXISBANK. They are defined in `lib/features/market/domain/stock.dart` with their starting prices.

---

## Features

### 1. Live Prices
- Shows all 10 stocks with symbol, LTP, change, change %.
- Price cell flashes green when the price goes up and red when it goes down.
- Only the rows whose price changed are rebuilt.
- A debug slider (speed icon in the app bar) sets the tick rate from 0 to 50 ticks/sec per stock. The default is the constant `kDefaultTicksPerSecondPerStock` in `lib/features/market/data/market_feed.dart`.

### 2. Watchlists
- Create, rename and delete multiple watchlists (delete asks for confirmation).
- Add stocks through a picker of the 10 stocks (already added ones are disabled).
- Reorder by dragging the handle, and remove stocks with the X button.
- Each row shows symbol, LTP, change, change %, updating live.
- Empty states for "no watchlists" and "empty watchlist".
- Everything is saved and restored after a restart. Tapping a row opens the ticket pre-filled.

### 3. Buy/Sell ticket
- Pre-filled stock, Buy/Sell toggle and quantity input.
- Live LTP and projected order value (quantity x LTP) update while the form is open.
- Inline validation: empty, zero, negative, fractional, above the maximum, insufficient balance (Buy), more than held (Sell).
- The order executes at the LTP at the moment of submission (not the price on screen), and the checks are repeated at that price.
- On success: wallet and holding update, the order is recorded, and a confirmation screen is shown.
- Wallet balance and order history persist. An Orders tab shows the history.

### 4. Holdings
- Symbol, quantity, average cost, LTP, current value and P&L (amount and %).
- Live updates as ticks arrive.
- Sort by P&L (default, descending), symbol or current value.
- Summary at the top: total invested, current value, total P&L. It is computed from the same rows, so it always equals their sum.
- A holding is removed when a sell brings its quantity to zero. Empty state when there are no holdings.
- Tapping a row opens the ticket.

---

## Architecture

State management is **BLoC (Cubit)** with the `flutter_bloc` package. Data flows in one direction:


Screen (UI)  ->  Cubit (state)  ->  Repository / Service  ->  Database (Drift) or MarketFeed


Widgets never access the database directly.


lib/
  main.dart                      app wiring (providers, repositories, cubits)
  core/
    money/money.dart             int-paise helpers, formatting, rounding
    db/app_database.dart         Drift schema (+ generated .g.dart)
    router.dart                  go_router (tabs, ticket, confirmation)
    theme.dart                   colors, tabular number style
  features/
    market/
      domain/                    Stock list, Quote model
      data/market_feed.dart      the mock feed, the single source of prices
      bloc/market_cubit.dart     app-scoped price state
      presentation/              market screen, quote row, flash price, tick-rate sheet
    watchlist/
      data/                      WatchlistRepository
      bloc/                      WatchlistCubit
      presentation/              watchlist screen, stock picker
    ticket/
      domain/                    order validator, OrderService
      bloc/                      TicketCubit
      presentation/              ticket and confirmation screens
    holdings/
      data/                      PortfolioRepository
      domain/                    HoldingRow, sorting
      bloc/                      HoldingsCubit
      presentation/              holdings screen
    orders/presentation/         order history
test/                            money, feed, order service, portfolio tests


### Packages

| Package | Purpose |
|---|---|
| `flutter_bloc`, `equatable` | State management and value equality |
| `go_router` | Navigation with a bottom tab bar |
| `drift`, `drift_flutter` | SQLite persistence with transactions |
| `intl` | Indian number grouping (en_IN) |
| `uuid` | Order IDs |
| `bloc_test`, `mocktail`, `drift_dev`, `build_runner` | Dev dependencies |

Exact versions are in `pubspec.yaml` and `pubspec.lock`.

---

## Key design decisions

### Money handling
All money is stored and calculated as **`int` paise** (1 rupee = 100 paise). No `double` is used in any calculation, so there is no floating-point drift. Formatting to rupees (for example `₹1,23,456.78`) happens only at display time. Average cost is `invested / quantity` using integer rounding (`roundDiv`, half-up). On a partial sell, the invested amount is reduced in proportion to the quantity sold. The only `double` is the percentage text, which is display-only.

### Mock market feed
`MarketFeed` is the only source of prices for the whole app.
- A 50 ms timer creates ticks based on the configured rate. Each tick is a random walk step of up to 50 paise (up or down) on a random stock, with a floor of Rs 1.00.
- Changes are **coalesced and emitted every 100 ms** as one batch. Even at a stress rate of 200+ ticks/sec, the UI receives at most about 10 updates per second.
- `MarketCubit` is created once at app start and lives for the whole app. It always holds the latest quote for every stock, so returning to a screen never shows stale prices, and two watchlists containing the same stock show identical prices.
- Change is `LTP - previous close`, where previous close is the starting price of the session.

### Rendering under load
- Each row uses `BlocSelector` on its own symbol and `Quote` is `Equatable`, so only the rows that changed rebuild.
- List items use `ValueKey(symbol)`, so after a drag-reorder each row keeps the correct live price.
- `FlashPrice` is wrapped in `RepaintBoundary`, and numbers use tabular figures so digits do not jump.
- On the Holdings screen, the summary, the sort control, the list order and each row use separate selectors. The list rebuilds only when the order of symbols changes.

### Persistence and order atomicity
Watchlists, watchlist items (with order), holdings, orders and the wallet are stored in SQLite through Drift. Placing an order runs in **one database transaction**: re-read wallet and holding, validate again at the execution price, update wallet and holding, and insert the order. If any step fails, nothing is saved. Errors return a result object (`OrderOk` / `OrderFail`) instead of crashing, and the UI shows a message.

---

## Testing

`flutter test` covers:
- **Money:** Indian-style formatting and rounding.
- **Feed:** all 10 stocks exist, and prices never fall below the floor.
- **Order service** (in-memory database): two buys and a partial sell keep exact amounts; selling to zero removes the holding; insufficient funds and selling more than held fail and leave the wallet unchanged.
- **Portfolio:** totals equal the sum of the rows, and the P&L sort reorders when a price moves.

---

## Known limitations

- Prices are simulated and **start again from the base prices on every app launch** (they are not persisted). Because holdings are persisted, P&L after a restart is measured against the base prices.
- Single user and a single wallet, with no authentication.
- Market orders only. There are no limit orders, charges or taxes.
- Maximum order quantity is capped at 100,000 shares.
- Tested on Android and iOS only. Web and desktop are not targeted.
