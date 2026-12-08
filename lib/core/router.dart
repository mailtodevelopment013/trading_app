import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:trading_app/features/holdings/data/portfolio_repository.dart';
import 'package:trading_app/features/holdings/presentation/holdings_screen.dart';
import 'package:trading_app/features/market/bloc/market_cubit.dart';
import 'package:trading_app/features/market/presentation/market_screen.dart';
import 'package:trading_app/features/orders/presentation/orders_screen.dart';
import 'package:trading_app/features/ticket/bloc/ticket_cubit.dart';
import 'package:trading_app/features/ticket/domain/order_service.dart';
import 'package:trading_app/features/ticket/domain/order_validator.dart';
import 'package:trading_app/features/ticket/presentation/confirmation_screen.dart';
import 'package:trading_app/features/ticket/presentation/ticket_screen.dart';
import 'package:trading_app/features/watchlist/presentation/watchlist_screen.dart';

final appRouter = GoRouter(
  initialLocation: '/market',
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => Scaffold(
        body: shell,
        bottomNavigationBar: NavigationBar(
          selectedIndex: shell.currentIndex,
          onDestinationSelected: (i) =>
              shell.goBranch(i, initialLocation: i == shell.currentIndex),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.show_chart),
              label: 'Market',
            ),
            NavigationDestination(
              icon: Icon(Icons.list_alt),
              label: 'Watchlist',
            ),
            NavigationDestination(
              icon: Icon(Icons.pie_chart),
              label: 'Holdings',
            ),
            NavigationDestination(
              icon: Icon(Icons.receipt_long),
              label: 'Orders',
            ),
          ],
        ),
      ),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/market', builder: (_, _) => const MarketScreen()),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/watchlist',
              builder: (_, _) => const WatchlistScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/holdings',
              builder: (_, _) => const HoldingsScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/orders', builder: (_, _) => const OrdersScreen()),
          ],
        ),
      ],
    ),
    GoRoute(
      path: '/ticket',
      builder: (context, state) {
        final symbol = state.uri.queryParameters['symbol']!;
        final side = state.uri.queryParameters['side'] == 'SELL'
            ? Side.sell
            : Side.buy;
        return BlocProvider(
          create: (c) => TicketCubit(
            symbol: symbol,
            side: side,
            market: c.read<MarketCubit>(),
            portfolio: c.read<PortfolioRepository>(),
            orders: c.read<OrderService>(),
          ),
          child: TicketScreen(symbol: symbol),
        );
      },
    ),
    GoRoute(
      path: '/confirmation',
      builder: (_, state) =>
          ConfirmationScreen(result: state.extra as OrderSuccessData),
    ),
  ],
);
