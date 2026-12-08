import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:trading_app/core/money/money.dart';
import 'package:trading_app/core/theme.dart';
import 'package:trading_app/features/ticket/domain/order_service.dart';
import 'package:trading_app/features/ticket/domain/order_validator.dart';

class ConfirmationScreen extends StatelessWidget {
  const ConfirmationScreen({super.key, required this.result});
  final OrderSuccessData result;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Order executed'),
        automaticallyImplyLeading: false,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Icon(Icons.check_circle, size: 72, color: kUp),
            const SizedBox(height: 16),
            _Line('Symbol', result.symbol),
            _Line('Side', result.side == Side.buy ? 'BUY' : 'SELL'),
            _Line('Quantity', '${result.qty}'),
            _Line('Executed price', formatPaise(result.pricePaise)),
            _Line('Order value', formatPaise(result.valuePaise)),
            _Line('New balance', formatPaise(result.newBalancePaise)),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => context.go('/holdings'),
                child: const Text('Done'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label),
        Text(value, style: kNumStyle.copyWith(fontWeight: FontWeight.w600)),
      ],
    ),
  );
}
