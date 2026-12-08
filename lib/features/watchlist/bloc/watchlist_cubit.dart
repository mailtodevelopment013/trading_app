import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trading_app/core/db/app_database.dart';
import 'package:trading_app/features/watchlist/data/watchlist_repository.dart';

class WatchlistState extends Equatable {
  const WatchlistState({
    this.lists = const [],
    this.selectedId,
    this.symbols = const [],
    this.loaded = false,
  });

  final List<Watchlist> lists;
  final int? selectedId;
  final List<String> symbols;
  final bool loaded;

  @override
  List<Object?> get props => [lists, selectedId, symbols, loaded];
}

class WatchlistCubit extends Cubit<WatchlistState> {
  WatchlistCubit(this._repo) : super(const WatchlistState()) {
    _listsSub = _repo.watchLists().listen(_onLists);
  }

  final WatchlistRepository _repo;
  StreamSubscription<List<Watchlist>>? _listsSub;
  StreamSubscription<List<String>>? _itemsSub;

  void _onLists(List<Watchlist> lists) {
    int? sel = state.selectedId;
    if (lists.isEmpty) {
      sel = null;
    } else if (sel == null || !lists.any((l) => l.id == sel)) {
      sel = lists.first.id;
    }
    final changed = sel != state.selectedId;
    emit(
      WatchlistState(
        lists: lists,
        selectedId: sel,
        symbols: changed ? const [] : state.symbols,
        loaded: true,
      ),
    );
    if (changed) _bindItems(sel);
  }

  void _bindItems(int? id) {
    _itemsSub?.cancel();
    _itemsSub = null;
    if (id == null) return;
    _itemsSub = _repo.watchSymbols(id).listen((symbols) {
      emit(
        WatchlistState(
          lists: state.lists,
          selectedId: id,
          symbols: symbols,
          loaded: true,
        ),
      );
    });
  }

  void select(int id) {
    if (id == state.selectedId) return;
    emit(
      WatchlistState(
        lists: state.lists,
        selectedId: id,
        symbols: const [],
        loaded: true,
      ),
    );
    _bindItems(id);
  }

  Future<void> create(String name) async {
    final id = await _repo.create(name);
    select(id);
  }

  Future<void> rename(int id, String name) => _repo.rename(id, name);
  Future<void> delete(int id) => _repo.delete(id);

  Future<void> addSymbol(String symbol) async {
    final id = state.selectedId;
    if (id != null) await _repo.addSymbol(id, symbol);
  }

  Future<void> removeSymbol(String symbol) async {
    final id = state.selectedId;
    if (id != null) await _repo.removeSymbol(id, symbol);
  }

  /// Update the UI order first (no flicker), then persist.
  Future<void> reorder(int oldIndex, int newIndex) async {
    final id = state.selectedId;
    if (id == null) return;
    final list = [...state.symbols];
    list.insert(newIndex, list.removeAt(oldIndex));
    emit(
      WatchlistState(
        lists: state.lists,
        selectedId: id,
        symbols: list,
        loaded: true,
      ),
    );
    await _repo.saveOrder(id, list);
  }

  @override
  Future<void> close() {
    _listsSub?.cancel();
    _itemsSub?.cancel();
    return super.close();
  }
}
