import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trading_app/features/market/data/market_feed.dart';
import 'package:trading_app/features/market/domain/quote.dart';

class MarketState extends Equatable {
  const MarketState(this.quotes);
  final Map<String, Quote> quotes;

  @override
  List<Object> get props => [quotes];
}

/// App-scoped cubit: always holds the latest quote of every stock.
class MarketCubit extends Cubit<MarketState> {
  MarketCubit(this._feed) : super(MarketState(_feed.snapshot())) {
    _sub = _feed.updates.listen((changed) {
      emit(MarketState({...state.quotes, ...changed}));
    });
  }

  final MarketFeed _feed;
  late final StreamSubscription<Map<String, Quote>> _sub;

  double get tickRate => _feed.ticksPerSecondPerStock;
  void setTickRate(double v) => _feed.ticksPerSecondPerStock = v;

  @override
  Future<void> close() {
    _sub.cancel();
    return super.close();
  }
}
