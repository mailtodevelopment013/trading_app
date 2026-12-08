import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:trading_app/features/market/presentation/quote_row.dart';
import 'package:trading_app/features/watchlist/bloc/watchlist_cubit.dart';
import 'package:trading_app/features/watchlist/presentation/stock_picker_sheet.dart';

class WatchlistScreen extends StatelessWidget {
  const WatchlistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<WatchlistCubit, WatchlistState>(
      builder: (context, state) {
        final cubit = context.read<WatchlistCubit>();
        final selected = state.lists
            .where((l) => l.id == state.selectedId)
            .firstOrNull;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Watchlists'),
            actions: [
              if (selected != null)
                PopupMenuButton<String>(
                  onSelected: (v) async {
                    if (v == 'rename') {
                      final name = await showDialog<String>(
                        context: context,
                        builder: (_) => _NameDialog(
                          title: 'Rename watchlist',
                          initial: selected.name,
                        ),
                      );
                      if (name != null) await cubit.rename(selected.id, name);
                    } else if (v == 'delete') {
                      final ok = await showDialog<bool>(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: const Text('Delete watchlist?'),
                          content: Text(
                            '"${selected.name}" and its stocks will be removed.',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx, false),
                              child: const Text('Cancel'),
                            ),
                            FilledButton(
                              onPressed: () => Navigator.pop(ctx, true),
                              child: const Text('Delete'),
                            ),
                          ],
                        ),
                      );
                      if (ok == true) await cubit.delete(selected.id);
                    }
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: 'rename', child: Text('Rename')),
                    PopupMenuItem(value: 'delete', child: Text('Delete')),
                  ],
                ),
            ],
          ),
          body: !state.loaded
              ? const Center(child: CircularProgressIndicator())
              : state.lists.isEmpty
              ? _Empty(
                  text: 'No watchlists yet',
                  action: 'Create watchlist',
                  onTap: () => _create(context, cubit),
                )
              : Column(
                  children: [
                    SizedBox(
                      height: 52,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        children: [
                          for (final l in state.lists)
                            Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ChoiceChip(
                                label: Text(l.name),
                                selected: l.id == state.selectedId,
                                onSelected: (_) => cubit.select(l.id),
                              ),
                            ),
                          ActionChip(
                            avatar: const Icon(Icons.add, size: 18),
                            label: const Text('New'),
                            onPressed: () => _create(context, cubit),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1),
                    Expanded(
                      child: state.symbols.isEmpty
                          ? _Empty(
                              text: 'No stocks in this watchlist',
                              action: 'Add stocks',
                              onTap: () => showStockPicker(context),
                            )
                          : ReorderableListView.builder(
                              buildDefaultDragHandles: false,
                              itemCount: state.symbols.length,
                              onReorderItem: cubit.reorder,
                              itemBuilder: (context, i) {
                                final s = state.symbols[i];
                                return QuoteRow(
                                  key: ValueKey(
                                    s,
                                  ), // keeps live price bound to this row
                                  symbol: s,
                                  onTap: () =>
                                      context.push('/ticket?symbol=$s'),
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        tooltip: 'Remove',
                                        icon: const Icon(Icons.close, size: 18),
                                        onPressed: () => cubit.removeSymbol(s),
                                      ),
                                      ReorderableDragStartListener(
                                        index: i,
                                        child: const Icon(Icons.drag_handle),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                ),
          floatingActionButton: state.selectedId == null
              ? null
              : FloatingActionButton(
                  onPressed: () => showStockPicker(context),
                  child: const Icon(Icons.add),
                ),
        );
      },
    );
  }

  Future<void> _create(BuildContext context, WatchlistCubit cubit) async {
    final name = await showDialog<String>(
      context: context,
      builder: (_) => const _NameDialog(title: 'New watchlist'),
    );
    if (name != null) await cubit.create(name);
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.text, required this.action, required this.onTap});
  final String text;
  final String action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.list_alt, size: 48),
        const SizedBox(height: 8),
        Text(text),
        const SizedBox(height: 8),
        FilledButton(onPressed: onTap, child: Text(action)),
      ],
    ),
  );
}

class _NameDialog extends StatefulWidget {
  const _NameDialog({required this.title, this.initial = ''});
  final String title;
  final String initial;

  @override
  State<_NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<_NameDialog> {
  late final _c = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.title),
    content: TextField(
      controller: _c,
      autofocus: true,
      maxLength: 40,
      decoration: const InputDecoration(hintText: 'Watchlist name'),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: () {
          final n = _c.text.trim();
          if (n.isNotEmpty) Navigator.pop(context, n);
        },
        child: const Text('Save'),
      ),
    ],
  );
}
