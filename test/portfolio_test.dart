import 'package:flutter_test/flutter_test.dart';
import 'package:trading_app/features/holdings/bloc/holdings_cubit.dart';
import 'package:trading_app/features/holdings/domain/portfolio_calculator.dart';

void main() {
  const a = HoldingRow(
    symbol: 'A',
    qty: 10,
    investedPaise: 1000,
    ltpPaise: 120,
  );
  const b = HoldingRow(symbol: 'B', qty: 5, investedPaise: 500, ltpPaise: 90);

  test('totals equal the sum of rows', () {
    const s = HoldingsState(rows: [a, b]);
    expect(s.invested, a.investedPaise + b.investedPaise);
    expect(s.value, a.valuePaise + b.valuePaise);
    expect(s.pnl, a.pnlPaise + b.pnlPaise);
  });

  test('sorting by P&L reorders when a price moves', () {
    expect(sortRows([a, b], HoldingSort.pnl).first.symbol, 'A');
    const b2 = HoldingRow(
      symbol: 'B',
      qty: 5,
      investedPaise: 500,
      ltpPaise: 150,
    );
    expect(sortRows([a, b2], HoldingSort.pnl).first.symbol, 'B');
  });
}
