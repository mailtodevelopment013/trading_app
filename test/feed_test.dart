import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:trading_app/features/market/data/market_feed.dart';

void main() {
  test('has 10 stocks and prices never fall below 100 paise', () {
    final feed = MarketFeed(random: Random(1));
    addTearDown(feed.dispose);

    expect(feed.snapshot().length, 10);
    for (var i = 0; i < 20000; i++) {
      feed.tickOnce();
    }
    for (final q in feed.snapshot().values) {
      expect(q.ltpPaise, greaterThanOrEqualTo(100));
    }
  });
}
