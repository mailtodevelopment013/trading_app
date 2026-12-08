import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:trading_app/core/money/money.dart';
import 'package:trading_app/features/market/presentation/flash_text.dart';
import 'package:trading_app/features/ticket/bloc/ticket_cubit.dart';
import 'package:trading_app/features/ticket/domain/order_validator.dart';

class TicketScreen extends StatefulWidget {
  const TicketScreen({super.key, required this.symbol});
  final String symbol;

  @override
  State<TicketScreen> createState() => _TicketScreenState();
}

class _TicketScreenState extends State<TicketScreen> {
  final _qty = TextEditingController();

  @override
  void dispose() {
    _qty.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<TicketCubit, TicketState>(
      listenWhen: (p, c) => p.status != c.status,
      listener: (context, s) {
        if (s.status == TicketStatus.success) {
          // Replace, so Back does not return to a filled form.
          context.pushReplacement('/confirmation', extra: s.result);
        } else if (s.status == TicketStatus.failure) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(s.message ?? 'Order failed')));
        }
      },
      builder: (context, s) {
        final cubit = context.read<TicketCubit>();
        final error = s.error;
        final showError = s.qtyText.isNotEmpty && error != null;

        return Scaffold(
          appBar: AppBar(title: Text(widget.symbol)),
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Last traded price'),
                FlashPrice(paise: s.ltpPaise),
                const SizedBox(height: 16),
                SegmentedButton<Side>(
                  segments: const [
                    ButtonSegment(value: Side.buy, label: Text('BUY')),
                    ButtonSegment(value: Side.sell, label: Text('SELL')),
                  ],
                  selected: {s.side},
                  onSelectionChanged: (v) => cubit.setSide(v.first),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _qty,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: InputDecoration(
                    labelText: 'Quantity',
                    border: const OutlineInputBorder(),
                    errorText: showError ? error : null,
                  ),
                  onChanged: cubit.setQty,
                ),
                const SizedBox(height: 12),
                Text('Order value: ${formatPaise(s.projectedValuePaise)}'),
                Text(
                  'Balance: ${formatPaise(s.balancePaise)}   |   Held: ${s.heldQty}',
                ),
                const Spacer(),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed:
                        (error != null || s.status == TicketStatus.submitting)
                        ? null
                        : cubit.submit,
                    child: s.status == TicketStatus.submitting
                        ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(s.side == Side.buy ? 'Buy' : 'Sell'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
