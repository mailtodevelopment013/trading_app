import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trading_app/core/db/app_database.dart';
import 'package:trading_app/core/money/money.dart';
import 'package:trading_app/core/theme.dart';
import 'package:trading_app/features/holdings/data/portfolio_repository.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  late final Stream<List<Order>> _orders = context
      .read<PortfolioRepository>()
      .watchOrders();
  late final Stream<int> _balance = context
      .read<PortfolioRepository>()
      .watchBalance();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Orders'),
        actions: [
          StreamBuilder<int>(
            stream: _balance,
            builder: (_, s) => Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Center(
                child: Text(formatPaise(s.data ?? 0), style: kNumStyle),
              ),
            ),
          ),
        ],
      ),
      body: StreamBuilder<List<Order>>(
        stream: _orders,
        builder: (context, snap) {
          final orders = snap.data ?? const <Order>[];
          if (orders.isEmpty) return const Center(child: Text('No orders yet'));
          return ListView.separated(
            itemCount: orders.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (_, i) {
              final o = orders[i];
              final buy = o.side == 'BUY';
              return ListTile(
                title: Text('${o.side} ${o.symbol} ×${o.qty}'),
                subtitle: Text(
                  DateFormat('dd MMM, hh:mm a').format(o.createdAt),
                ),
                trailing: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      formatPaise(o.valuePaise),
                      style: kNumStyle.copyWith(color: buy ? kDown : kUp),
                    ),
                    Text(
                      '@ ${formatPaise(o.pricePaise)}',
                      style: kNumStyle.copyWith(fontSize: 12),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
