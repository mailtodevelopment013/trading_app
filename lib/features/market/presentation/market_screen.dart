import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:trading_app/features/market/domain/stock.dart';
import 'package:trading_app/features/market/presentation/quote_row.dart';
import 'package:trading_app/features/market/presentation/tick_rate_sheet.dart';

class MarketScreen extends StatelessWidget {
  const MarketScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Market'),
        actions: [
          IconButton(
            tooltip: 'Tick rate',
            icon: const Icon(Icons.speed),
            onPressed: () => showTickRateSheet(context),
          ),
        ],
      ),
      body: ListView.builder(
        itemCount: kStocks.length,
        itemBuilder: (_, i) {
          final s = kStocks[i].symbol;
          return QuoteRow(
            key: ValueKey(s),
            symbol: s,
            onTap: () => context.push('/ticket?symbol=$s'),
          );
        },
      ),
    );
  }
}
