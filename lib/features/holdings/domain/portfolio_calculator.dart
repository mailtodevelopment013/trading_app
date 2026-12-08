import 'package:equatable/equatable.dart';
import 'package:trading_app/core/money/money.dart';

enum HoldingSort { pnl, symbol, value }

class HoldingRow extends Equatable {
  const HoldingRow({
    required this.symbol,
    required this.qty,
    required this.investedPaise,
    required this.ltpPaise,
  });

  final String symbol;
  final int qty;
  final int investedPaise;
  final int ltpPaise;

  int get avgPaise => roundDiv(investedPaise, qty);
  int get valuePaise => qty * ltpPaise;
  int get pnlPaise => valuePaise - investedPaise;

  @override
  List<Object> get props => [symbol, qty, investedPaise, ltpPaise];
}

List<HoldingRow> sortRows(List<HoldingRow> rows, HoldingSort sort) {
  final l = [...rows];
  switch (sort) {
    case HoldingSort.pnl:
      l.sort((a, b) => b.pnlPaise.compareTo(a.pnlPaise));
    case HoldingSort.symbol:
      l.sort((a, b) => a.symbol.compareTo(b.symbol));
    case HoldingSort.value:
      l.sort((a, b) => b.valuePaise.compareTo(a.valuePaise));
  }
  return l;
}
