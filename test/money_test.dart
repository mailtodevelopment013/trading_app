import 'package:flutter_test/flutter_test.dart';
import 'package:trading_app/core/money/money.dart';

void main() {
  test('formatPaise uses Indian grouping', () {
    expect(formatPaise(12345678), '₹1,23,456.78');
    expect(formatPaise(5), '₹0.05');
    expect(formatPaise(-5), '-₹0.05');
    expect(formatPaise(5, showSign: true), '+₹0.05');
  });

  test('roundDiv rounds half up', () {
    expect(roundDiv(10, 4), 3);
    expect(roundDiv(9, 4), 2);
    expect(roundDiv(150600, 15), 10040);
  });
}
