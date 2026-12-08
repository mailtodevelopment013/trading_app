import 'package:intl/intl.dart';

/// Integer division rounded half-up. Use only with a >= 0 and b > 0.
int roundDiv(int a, int b) => (a * 2 + b) ~/ (b * 2);

final _rupees = NumberFormat.decimalPattern('en_IN');

/// 12345678 -> ₹1,23,456.78 (all money is int paise)
String formatPaise(int paise, {bool showSign = false}) {
  final abs = paise.abs();
  final body =
      '₹${_rupees.format(abs ~/ 100)}.${(abs % 100).toString().padLeft(2, '0')}';
  if (paise < 0) return '-$body';
  return showSign && paise > 0 ? '+$body' : body;
}

/// Display only. Never feed this back into calculations.
String formatPercent(int numerPaise, int denomPaise, {bool showSign = true}) {
  if (denomPaise == 0) return '0.00%';
  final v = numerPaise * 100 / denomPaise;
  return '${showSign && v > 0 ? '+' : ''}${v.toStringAsFixed(2)}%';
}
