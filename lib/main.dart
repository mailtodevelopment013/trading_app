import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trading_app/core/db/app_database.dart';
import 'package:trading_app/core/router.dart';
import 'package:trading_app/core/theme.dart';
import 'package:trading_app/features/holdings/bloc/holdings_cubit.dart';
import 'package:trading_app/features/holdings/data/portfolio_repository.dart';
import 'package:trading_app/features/market/bloc/market_cubit.dart';
import 'package:trading_app/features/market/data/market_feed.dart';
import 'package:trading_app/features/ticket/domain/order_service.dart';
import 'package:trading_app/features/watchlist/bloc/watchlist_cubit.dart';
import 'package:trading_app/features/watchlist/data/watchlist_repository.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(TradingApp(db: AppDatabase(), feed: MarketFeed()..start()));
}

class TradingApp extends StatelessWidget {
  const TradingApp({super.key, required this.db, required this.feed});
  final AppDatabase db;
  final MarketFeed feed;

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<AppDatabase>.value(value: db),
        RepositoryProvider<MarketFeed>.value(value: feed),
        RepositoryProvider(
          create: (c) => PortfolioRepository(c.read<AppDatabase>()),
        ),
        RepositoryProvider(
          create: (c) => WatchlistRepository(c.read<AppDatabase>()),
        ),
        RepositoryProvider(
          create: (c) =>
              OrderService(c.read<AppDatabase>(), c.read<MarketFeed>()),
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (c) => MarketCubit(c.read<MarketFeed>()),
            lazy: false,
          ),
          BlocProvider(
            create: (c) => WatchlistCubit(c.read<WatchlistRepository>()),
          ),
          BlocProvider(
            create: (c) => HoldingsCubit(
              c.read<PortfolioRepository>(),
              c.read<MarketCubit>(),
            ),
            lazy: false,
          ),
        ],
        child: MaterialApp.router(
          title: 'Trading App',
          theme: buildTheme(),
          routerConfig: appRouter,
          debugShowCheckedModeBanner: false,
        ),
      ),
    );
  }
}
