import 'package:drift/drift.dart';
import 'package:trading_app/core/db/app_database.dart';

class WatchlistRepository {
  WatchlistRepository(this.db);
  final AppDatabase db;

  Stream<List<Watchlist>> watchLists() => (db.select(
    db.watchlists,
  )..orderBy([(t) => OrderingTerm.asc(t.id)])).watch();

  Stream<List<String>> watchSymbols(int id) =>
      (db.select(db.watchlistItems)
            ..where((t) => t.watchlistId.equals(id))
            ..orderBy([(t) => OrderingTerm.asc(t.position)]))
          .watch()
          .map((rows) => rows.map((r) => r.symbol).toList());

  Future<int> create(String name) => db
      .into(db.watchlists)
      .insert(WatchlistsCompanion.insert(name: name.trim()));

  Future<void> rename(int id, String name) =>
      (db.update(db.watchlists)..where((t) => t.id.equals(id))).write(
        WatchlistsCompanion(name: Value(name.trim())),
      );

  /// Items are removed automatically (ON DELETE CASCADE).
  Future<void> delete(int id) =>
      (db.delete(db.watchlists)..where((t) => t.id.equals(id))).go();

  Future<void> addSymbol(int id, String symbol) async {
    final existing = await (db.select(
      db.watchlistItems,
    )..where((t) => t.watchlistId.equals(id))).get();
    await db
        .into(db.watchlistItems)
        .insert(
          WatchlistItemsCompanion.insert(
            watchlistId: id,
            symbol: symbol,
            position: existing.length,
          ),
          mode: InsertMode.insertOrIgnore,
        );
  }

  Future<void> removeSymbol(int id, String symbol) => (db.delete(
    db.watchlistItems,
  )..where((t) => t.watchlistId.equals(id) & t.symbol.equals(symbol))).go();

  /// Rewrites all positions in one transaction.
  Future<void> saveOrder(int id, List<String> symbols) =>
      db.transaction(() async {
        for (var i = 0; i < symbols.length; i++) {
          await (db.update(db.watchlistItems)..where(
                (t) => t.watchlistId.equals(id) & t.symbol.equals(symbols[i]),
              ))
              .write(WatchlistItemsCompanion(position: Value(i)));
        }
      });
}
