import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trading_app/features/holdings/data/portfolio_repository.dart';
import 'package:trading_app/features/market/bloc/market_cubit.dart';
import 'package:trading_app/features/ticket/domain/order_service.dart';
import 'package:trading_app/features/ticket/domain/order_validator.dart';

enum TicketStatus { idle, submitting, success, failure }

class TicketState extends Equatable {
  const TicketState({
    required this.symbol,
    required this.side,
    required this.ltpPaise,
    this.qtyText = '',
    this.balancePaise = 0,
    this.heldQty = 0,
    this.status = TicketStatus.idle,
    this.message,
    this.result,
  });

  final String symbol;
  final Side side;
  final String qtyText;
  final int ltpPaise;
  final int balancePaise;
  final int heldQty;
  final TicketStatus status;
  final String? message;
  final OrderSuccessData? result;

  String? get error => validateOrder(
    side: side,
    qtyText: qtyText,
    ltpPaise: ltpPaise,
    balancePaise: balancePaise,
    heldQty: heldQty,
  );

  int get qty => int.tryParse(qtyText.trim()) ?? 0;
  int get projectedValuePaise => qty > 0 ? qty * ltpPaise : 0;

  TicketState copyWith({
    Side? side,
    String? qtyText,
    int? ltpPaise,
    int? balancePaise,
    int? heldQty,
    TicketStatus? status,
    String? message,
    OrderSuccessData? result,
  }) => TicketState(
    symbol: symbol,
    side: side ?? this.side,
    qtyText: qtyText ?? this.qtyText,
    ltpPaise: ltpPaise ?? this.ltpPaise,
    balancePaise: balancePaise ?? this.balancePaise,
    heldQty: heldQty ?? this.heldQty,
    status: status ?? this.status,
    message: message ?? this.message,
    result: result ?? this.result,
  );

  @override
  List<Object?> get props => [
    symbol,
    side,
    qtyText,
    ltpPaise,
    balancePaise,
    heldQty,
    status,
    message,
    result,
  ];
}

class TicketCubit extends Cubit<TicketState> {
  TicketCubit({
    required String symbol,
    required Side side,
    required MarketCubit market,
    required PortfolioRepository portfolio,
    required this._orders,
  }) : super(
         TicketState(
           symbol: symbol,
           side: side,
           ltpPaise: market.state.quotes[symbol]!.ltpPaise,
         ),
       ) {
    _subs = [
      // Live LTP: projected value and validation update automatically.
      market.stream.listen(
        (m) => emit(state.copyWith(ltpPaise: m.quotes[symbol]!.ltpPaise)),
      ),
      portfolio.watchBalance().listen(
        (b) => emit(state.copyWith(balancePaise: b)),
      ),
      portfolio.watchHoldings().listen(
        (h) => emit(
          state.copyWith(
            heldQty: h.where((x) => x.symbol == symbol).firstOrNull?.qty ?? 0,
          ),
        ),
      ),
    ];
  }

  final OrderService _orders;
  late final List<StreamSubscription<dynamic>> _subs;

  void setSide(Side s) => emit(state.copyWith(side: s));
  void setQty(String t) => emit(state.copyWith(qtyText: t));

  Future<void> submit() async {
    if (state.error != null || state.status == TicketStatus.submitting) return;
    emit(state.copyWith(status: TicketStatus.submitting));

    // OrderService reads the price from the feed at this exact moment.
    final r = await _orders.place(
      symbol: state.symbol,
      side: state.side,
      qty: int.parse(state.qtyText.trim()),
    );
    if (isClosed) return;

    switch (r) {
      case OrderOk(:final data):
        emit(state.copyWith(status: TicketStatus.success, result: data));
      case OrderFail(:final message):
        emit(state.copyWith(status: TicketStatus.failure, message: message));
    }
  }

  @override
  Future<void> close() {
    for (final s in _subs) {
      s.cancel();
    }
    return super.close();
  }
}
