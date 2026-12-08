import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trading_app/core/db/app_database.dart';
import 'package:trading_app/features/market/data/market_feed.dart';
import 'package:trading_app/features/ticket/domain/order_service.dart';
import 'package:trading_app/features/ticket/domain/order_validator.dart';

void main() {
  late AppDatabase db;
  late MarketFeed feed;
  late OrderService svc;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    feed = MarketFeed();
    svc = OrderService(db, feed);
  });

  tearDown(() async {
    await db.close();
    feed.dispose();
  });

  Future<Holding?> holding(String s) => (db.select(
    db.holdings,
  )..where((t) => t.symbol.equals(s))).getSingleOrNull();

  test('two buys then partial sell keeps money exact', () async {
    feed.debugSetPrice('TCS', 10005);
    expect(
      await svc.place(symbol: 'TCS', side: Side.buy, qty: 10),
      isA<OrderOk>(),
    );
    feed.debugSetPrice('TCS', 10110);
    expect(
      await svc.place(symbol: 'TCS', side: Side.buy, qty: 5),
      isA<OrderOk>(),
    );
    expect(
      await svc.place(symbol: 'TCS', side: Side.sell, qty: 7),
      isA<OrderOk>(),
    );

    final h = (await holding('TCS'))!;
    expect(h.qty, 8);
    expect(h.investedPaise, 80320);
    final w = await db.select(db.wallets).getSingle();
    expect(w.balancePaise, 99920170);
  });

  test('selling to zero removes the holding', () async {
    await svc.place(symbol: 'ITC', side: Side.buy, qty: 3);
    await svc.place(symbol: 'ITC', side: Side.sell, qty: 3);
    expect(await holding('ITC'), isNull);
  });

  test('insufficient funds fails and leaves the wallet unchanged', () async {
    feed.debugSetPrice('TCS', 100000001);
    final r = await svc.place(symbol: 'TCS', side: Side.buy, qty: 1);
    expect(r, isA<OrderFail>());
    final w = await db.select(db.wallets).getSingle();
    expect(w.balancePaise, kStartingBalancePaise);
    expect(await holding('TCS'), isNull);
  });

  test('selling more than held fails', () async {
    await svc.place(symbol: 'SBIN', side: Side.buy, qty: 2);
    final r = await svc.place(symbol: 'SBIN', side: Side.sell, qty: 3);
    expect(r, isA<OrderFail>());
    expect((await holding('SBIN'))!.qty, 2);
  });
}
