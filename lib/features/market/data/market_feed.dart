import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:trading_app/features/market/domain/quote.dart';
import 'package:trading_app/features/market/domain/stock.dart';

const kDefaultTicksPerSecondPerStock = 2.0;

/// The single source of price data for the whole app.
/// Ticks are generated at the configured rate; the UI receives them
/// batched every 100 ms, so 200+ ticks/sec never means 200 rebuilds/sec.
class MarketFeed {
  MarketFeed({double? ticksPerSecondPerStock, Random? random})
    : _rate = ticksPerSecondPerStock ?? kDefaultTicksPerSecondPerStock,
      _rnd = random ?? Random() {
    for (final s in kStocks) {
      _latest[s.symbol] = Quote(
        symbol: s.symbol,
        ltpPaise: s.basePricePaise,
        previousClosePaise: s.basePricePaise, // fixed for the session
      );
    }
  }

  static const _genMs = 50;
  static const _flushMs = 100;

  double _rate;
  double get ticksPerSecondPerStock => _rate;
  set ticksPerSecondPerStock(double v) => _rate = v.clamp(0, 100).toDouble();

  final Random _rnd;
  final Map<String, Quote> _latest = {};
  final Set<String> _dirty = {};
  final _updates = StreamController<Map<String, Quote>>.broadcast();
  Timer? _genTimer;
  Timer? _flushTimer;
  double _acc = 0;

  /// Batched changes, emitted every 100 ms.
  Stream<Map<String, Quote>> get updates => _updates.stream;

  Map<String, Quote> snapshot() => Map.of(_latest);

  /// Freshest price. OrderService uses this at submit time.
  Quote latest(String symbol) => _latest[symbol]!;

  void start() {
    _genTimer ??= Timer.periodic(const Duration(milliseconds: _genMs), (_) {
      _acc += _rate * kStocks.length * _genMs / 1000;
      while (_acc >= 1) {
        _acc -= 1;
        tickOnce();
      }
    });
    _flushTimer ??= Timer.periodic(const Duration(milliseconds: _flushMs), (_) {
      if (_dirty.isEmpty) return;
      _updates.add({for (final s in _dirty) s: _latest[s]!});
      _dirty.clear();
    });
  }

  /// One random-walk step on a random stock.
  void tickOnce() {
    final symbol = kStocks[_rnd.nextInt(kStocks.length)].symbol;
    final q = _latest[symbol]!;
    final step = (_rnd.nextInt(21) - 10) * 5; // ±50 paise in 5-paise steps
    final next = max(100, q.ltpPaise + step); // never below ₹1.00
    if (next == q.ltpPaise) return;
    _latest[symbol] = q.withLtp(next);
    _dirty.add(symbol);
  }

  @visibleForTesting
  void debugSetPrice(String symbol, int paise) {
    _latest[symbol] = _latest[symbol]!.withLtp(paise);
    _dirty.add(symbol);
  }

  void dispose() {
    _genTimer?.cancel();
    _flushTimer?.cancel();
    _updates.close();
  }
}
