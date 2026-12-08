import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trading_app/features/market/bloc/market_cubit.dart';

void showTickRateSheet(BuildContext context) {
  final cubit = context.read<MarketCubit>();
  showModalBottomSheet<void>(
    context: context,
    builder: (_) => StatefulBuilder(
      builder: (ctx, setState) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Ticks/sec/stock: ${cubit.tickRate.toStringAsFixed(0)}  '
              '(total ≈ ${(cubit.tickRate * 10).toStringAsFixed(0)}/sec)',
            ),
            Slider(
              min: 0,
              max: 50,
              divisions: 50,
              value: cubit.tickRate.clamp(0.0, 50.0).toDouble(),
              onChanged: (v) => setState(() => cubit.setTickRate(v)),
            ),
          ],
        ),
      ),
    ),
  );
}
