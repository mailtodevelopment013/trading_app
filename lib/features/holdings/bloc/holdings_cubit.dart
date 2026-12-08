import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trading_app/core/db/app_database.dart';
import 'package:trading_app/features/holdings/data/portfolio_repository.dart';
import 'package:trading_app/features/holdings/domain/portfolio_calculator.dart';
import 'package:trading_app/features/market/bloc/market_cubit.dart';

class HoldingsState extends Equatable {
  const HoldingsState({this.sort = HoldingSort.pnl, this.rows = const []});
  final HoldingSort sort;
  final List<HoldingRow> rows;

  // Totals come from the same rows, so they always equal the sum of the rows.
  int get invested => rows.fold(0, (a, r) => a + r.investedPaise);
  int get value => rows.fold(0, (a, r) => a + r.valuePaise);
  int get pnl => value - invested;

  @override
  List<Object> get props => [sort, rows];
}

class HoldingsCubit extends Cubit<HoldingsState> {
  HoldingsCubit(this._repo, this._market) : super(const HoldingsState()) {
    _hSub = _repo.watchHoldings().listen((h) {
      _held = h;
      _recompute();
    });
    _mSub = _market.stream.listen((_) => _recompute()); // at most ~10/sec
  }

  final PortfolioRepository _repo;
  final MarketCubit _market;
  late final StreamSubscription<dynamic> _hSub;
  late final StreamSubscription<dynamic> _mSub;
  List<Holding> _held = const [];
  HoldingSort _sort = HoldingSort.pnl;

  void setSort(HoldingSort s) {
    _sort = s;
    _recompute();
  }

  void _recompute() {
    final q = _market.state.quotes;
    final rows = sortRows([
      for (final h in _held)
        HoldingRow(
          symbol: h.symbol,
          qty: h.qty,
          investedPaise: h.investedPaise,
          ltpPaise: q[h.symbol]!.ltpPaise,
        ),
    ], _sort);
    emit(
      HoldingsState(sort: _sort, rows: rows),
    ); // Equatable: no emit if unchanged
  }

  @override
  Future<void> close() {
    _hSub.cancel();
    _mSub.cancel();
    return super.close();
  }
}
