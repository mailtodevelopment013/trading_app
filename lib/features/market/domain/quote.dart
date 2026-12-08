import 'package:equatable/equatable.dart';

class Quote extends Equatable {
  const Quote({
    required this.symbol,
    required this.ltpPaise,
    required this.previousClosePaise,
  });

  final String symbol;
  final int ltpPaise;
  final int previousClosePaise;

  int get changePaise => ltpPaise - previousClosePaise;

  Quote withLtp(int p) => Quote(
    symbol: symbol,
    ltpPaise: p,
    previousClosePaise: previousClosePaise,
  );

  @override
  List<Object> get props => [symbol, ltpPaise, previousClosePaise];
}
