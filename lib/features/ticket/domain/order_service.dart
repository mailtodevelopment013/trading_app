import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';
import 'package:trading_app/core/db/app_database.dart';
import 'package:trading_app/core/money/money.dart';
import 'package:trading_app/features/market/data/market_feed.dart';
import 'package:trading_app/features/ticket/domain/order_validator.dart';

class OrderSuccessData {
  const OrderSuccessData({
    required this.symbol,
    required this.side,
    required this.qty,
    required this.pricePaise,
    required this.valuePaise,
    required this.newBalancePaise,
  });
  final String symbol;
  final Side side;
  final int qty;
  final int pricePaise;
  final int valuePaise;
  final int newBalancePaise;
}

sealed class OrderResult {}

class OrderOk extends OrderResult {
  OrderOk(this.data);
  final OrderSuccessData data;
}

class OrderFail extends OrderResult {
  OrderFail(this.message);
  final String message;
}

class OrderService {
  OrderService(this.db, this.feed);
  final AppDatabase db;
  final MarketFeed feed;

  Future<OrderResult> place({
    required String symbol,
    required Side side,
    required int qty,
  }) async {
    // Price is read HERE, at submit time, never from what the screen showed.
    final price = feed.latest(symbol).ltpPaise;
    final value = qty * price;

    try {
      return await db.transaction<OrderResult>(() async {
        // Re-read inside the transaction, then validate again.
        final wallet = await (db.select(
          db.wallets,
        )..where((w) => w.id.equals(1))).getSingle();
        final h = await (db.select(
          db.holdings,
        )..where((t) => t.symbol.equals(symbol))).getSingleOrNull();

        final err = validateOrder(
          side: side,
          qtyText: '$qty',
          ltpPaise: price,
          balancePaise: wallet.balancePaise,
          heldQty: h?.qty ?? 0,
        );
        if (err != null) return OrderFail(err);

        int newBalance;
        if (side == Side.buy) {
          newBalance = wallet.balancePaise - value;
          await db
              .into(db.holdings)
              .insertOnConflictUpdate(
                HoldingsCompanion.insert(
                  symbol: symbol,
                  qty: (h?.qty ?? 0) + qty,
                  investedPaise: (h?.investedPaise ?? 0) + value,
                ),
              );
        } else {
          newBalance = wallet.balancePaise + value;
          final remaining = h!.qty - qty;
          if (remaining == 0) {
            await (db.delete(
              db.holdings,
            )..where((t) => t.symbol.equals(symbol))).go();
          } else {
            // Reduce invested cost proportionally (integer rounding).
            final soldCost = roundDiv(h.investedPaise * qty, h.qty);
            await db
                .into(db.holdings)
                .insertOnConflictUpdate(
                  HoldingsCompanion.insert(
                    symbol: symbol,
                    qty: remaining,
                    investedPaise: h.investedPaise - soldCost,
                  ),
                );
          }
        }

        await (db.update(db.wallets)..where((w) => w.id.equals(1))).write(
          WalletsCompanion(balancePaise: Value(newBalance)),
        );

        await db
            .into(db.orders)
            .insert(
              OrdersCompanion.insert(
                id: const Uuid().v4(),
                symbol: symbol,
                side: side == Side.buy ? 'BUY' : 'SELL',
                qty: qty,
                pricePaise: price,
                valuePaise: value,
                createdAt: DateTime.now(),
              ),
            );

        return OrderOk(
          OrderSuccessData(
            symbol: symbol,
            side: side,
            qty: qty,
            pricePaise: price,
            valuePaise: value,
            newBalancePaise: newBalance,
          ),
        );
      });
    } catch (_) {
      return OrderFail('Could not place order. Please try again.');
    }
  }
}
