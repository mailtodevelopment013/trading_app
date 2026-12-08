import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:trading_app/core/money/money.dart';
import 'package:trading_app/core/theme.dart';
import 'package:trading_app/features/holdings/bloc/holdings_cubit.dart';
import 'package:trading_app/features/holdings/domain/portfolio_calculator.dart';

class HoldingsScreen extends StatelessWidget {
  const HoldingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Holdings')),
      body: Column(
        children: [
          // 1) Summary: rebuilds only when totals change
          BlocSelector<HoldingsCubit, HoldingsState, (int, int)>(
            selector: (s) => (s.invested, s.value),
            builder: (context, t) => _SummaryCard(invested: t.$1, value: t.$2),
          ),
          // 2) Sort control
          BlocSelector<HoldingsCubit, HoldingsState, HoldingSort>(
            selector: (s) => s.sort,
            builder: (context, sort) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: SegmentedButton<HoldingSort>(
                segments: const [
                  ButtonSegment(value: HoldingSort.pnl, label: Text('P&L')),
                  ButtonSegment(
                    value: HoldingSort.symbol,
                    label: Text('Symbol'),
                  ),
                  ButtonSegment(value: HoldingSort.value, label: Text('Value')),
                ],
                selected: {sort},
                onSelectionChanged: (v) =>
                    context.read<HoldingsCubit>().setSort(v.first),
              ),
            ),
          ),
          const SizedBox(height: 8),
          // 3) List: rebuilds only when the ORDER of symbols changes
          Expanded(
            child: BlocSelector<HoldingsCubit, HoldingsState, String>(
              selector: (s) => s.rows.map((r) => r.symbol).join(','),
              builder: (context, joined) {
                if (joined.isEmpty) {
                  return const Center(
                    child: Text('No holdings yet. Place a buy order.'),
                  );
                }
                final symbols = joined.split(',');
                return ListView.builder(
                  itemCount: symbols.length,
                  itemBuilder: (_, i) => _HoldingTile(
                    key: ValueKey(symbols[i]),
                    symbol: symbols[i],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.invested, required this.value});
  final int invested;
  final int value;

  @override
  Widget build(BuildContext context) {
    final pnl = value - invested;
    final color = pnl >= 0 ? kUp : kDown;
    return Card(
      margin: const EdgeInsets.all(12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _kv('Invested', formatPaise(invested)),
            _kv('Current value', formatPaise(value)),
            const Divider(),
            _kv(
              'Total P&L',
              '${formatPaise(pnl, showSign: true)} (${formatPercent(pnl, invested)})',
              color: color,
            ),
          ],
        ),
      ),
    );
  }

  Widget _kv(String k, String v, {Color? color}) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 2),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(k),
        Text(
          v,
          style: kNumStyle.copyWith(fontWeight: FontWeight.w600, color: color),
        ),
      ],
    ),
  );
}

/// Each row selects only its own data.
class _HoldingTile extends StatelessWidget {
  const _HoldingTile({super.key, required this.symbol});
  final String symbol;

  @override
  Widget build(BuildContext context) {
    return BlocSelector<HoldingsCubit, HoldingsState, HoldingRow?>(
      selector: (s) => s.rows.where((r) => r.symbol == symbol).firstOrNull,
      builder: (context, r) {
        if (r == null) return const SizedBox.shrink();
        final color = r.pnlPaise >= 0 ? kUp : kDown;
        return InkWell(
          onTap: () => context.push('/ticket?symbol=$symbol'),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '$symbol  ×${r.qty}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        'Avg ${formatPaise(r.avgPaise)}  •  LTP ${formatPaise(r.ltpPaise)}',
                        style: kNumStyle.copyWith(fontSize: 12),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(formatPaise(r.valuePaise), style: kNumStyle),
                    Text(
                      '${formatPaise(r.pnlPaise, showSign: true)} '
                      '(${formatPercent(r.pnlPaise, r.investedPaise)})',
                      style: kNumStyle.copyWith(color: color, fontSize: 12),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
