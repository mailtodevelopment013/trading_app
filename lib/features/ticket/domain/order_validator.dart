enum Side { buy, sell }

const kMaxQty = 100000;

/// Returns an error message, or null when the order is valid.
String? validateOrder({
  required Side side,
  required String qtyText,
  required int ltpPaise,
  required int balancePaise,
  required int heldQty,
}) {
  final t = qtyText.trim();
  if (t.isEmpty) return 'Enter a quantity';
  final qty = int.tryParse(t);
  if (qty == null) return 'Quantity must be a whole number';
  if (qty <= 0) return 'Quantity must be at least 1';
  if (qty > kMaxQty) return 'Maximum quantity is $kMaxQty';
  if (side == Side.buy && qty * ltpPaise > balancePaise) {
    return 'Insufficient balance';
  }
  if (side == Side.sell && qty > heldQty) {
    return 'You hold only $heldQty shares';
  }
  return null;
}
