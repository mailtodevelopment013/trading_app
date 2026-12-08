import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trading_app/features/market/domain/stock.dart';
import 'package:trading_app/features/watchlist/bloc/watchlist_cubit.dart';

void showStockPicker(BuildContext context) {
  final cubit = context.read<WatchlistCubit>();
  showModalBottomSheet<void>(
    context: context,
    builder: (_) => BlocProvider.value(
      value: cubit,
      child: BlocBuilder<WatchlistCubit, WatchlistState>(
        builder: (context, state) => ListView(
          children: [
            for (final s in kStocks)
              ListTile(
                title: Text(s.symbol),
                subtitle: Text(s.name),
                enabled: !state.symbols.contains(s.symbol),
                trailing: state.symbols.contains(s.symbol)
                    ? const Icon(Icons.check)
                    : null,
                onTap: () => cubit.addSymbol(s.symbol),
              ),
          ],
        ),
      ),
    ),
  );
}
