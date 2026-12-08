import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

class Watchlists extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 40)();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

class WatchlistItems extends Table {
  IntColumn get watchlistId =>
      integer().references(Watchlists, #id, onDelete: KeyAction.cascade)();
  TextColumn get symbol => text()();
  IntColumn get position => integer()();

  @override
  Set<Column> get primaryKey => {watchlistId, symbol};
}

class Holdings extends Table {
  TextColumn get symbol => text()();
  IntColumn get qty => integer()();
  IntColumn get investedPaise => integer()();

  @override
  Set<Column> get primaryKey => {symbol};
}

class Orders extends Table {
  TextColumn get id => text()();
  TextColumn get symbol => text()();
  TextColumn get side => text()(); // 'BUY' | 'SELL'
  IntColumn get qty => integer()();
  IntColumn get pricePaise => integer()();
  IntColumn get valuePaise => integer()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

class Wallets extends Table {
  IntColumn get id => integer()();
  IntColumn get balancePaise => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

const kStartingBalancePaise = 100000000; // ₹10,00,000.00

@DriftDatabase(tables: [Watchlists, WatchlistItems, Holdings, Orders, Wallets])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'trading'));

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await into(wallets).insert(
        WalletsCompanion.insert(
          id: const Value(1),
          balancePaise: kStartingBalancePaise,
        ),
      );
      final id = await into(watchlists)
          .insert(WatchlistsCompanion.insert(name: 'My Watchlist'));
      const seed = ['RELIANCE', 'TCS', 'INFY'];
      for (var i = 0; i < seed.length; i++) {
        await into(watchlistItems).insert(
          WatchlistItemsCompanion.insert(
            watchlistId: id,
            symbol: seed[i],
            position: i,
          ),
        );
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
