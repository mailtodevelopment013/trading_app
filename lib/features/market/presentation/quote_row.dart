import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trading_app/core/money/money.dart';
import 'package:trading_app/core/theme.dart';
import 'package:trading_app/features/market/bloc/market_cubit.dart';
import 'package:trading_app/features/market/domain/quote.dart';
import 'package:trading_app/features/market/domain/stock.dart';
import 'package:trading_app/features/market/presentation/flash_text.dart';

/// Used by Market and Watchlist. Rebuilds only when THIS symbol's quote changes.
class QuoteRow extends StatelessWidget {
  const QuoteRow({super.key, required this.symbol, this.onTap, this.trailing});

  final String symbol;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    symbol,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    stockOf(symbol).name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            BlocSelector<MarketCubit, MarketState, Quote>(
              selector: (s) => s.quotes[symbol]!,
              builder: (context, q) {
                final color = q.changePaise >= 0 ? kUp : kDown;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    FlashPrice(paise: q.ltpPaise),
                    Text(
                      '${formatPaise(q.changePaise, showSign: true)}  '
                      '${formatPercent(q.changePaise, q.previousClosePaise)}',
                      style: kNumStyle.copyWith(color: color, fontSize: 12),
                    ),
                  ],
                );
              },
            ),
            ?trailing,
          ],
        ),
      ),
    );
  }
}
