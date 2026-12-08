import 'package:drift/drift.dart';
import 'package:trading_app/core/db/app_database.dart';

class PortfolioRepository {
  PortfolioRepository(this.db);
  final AppDatabase db;

  Stream<List<Holding>> watchHoldings() => db.select(db.holdings).watch();

  Stream<int> watchBalance() => (db.select(
    db.wallets,
  )..where((w) => w.id.equals(1))).watchSingle().map((w) => w.balancePaise);

  Stream<List<Order>> watchOrders() => (db.select(
    db.orders,
  )..orderBy([(o) => OrderingTerm.desc(o.createdAt)])).watch();
}
