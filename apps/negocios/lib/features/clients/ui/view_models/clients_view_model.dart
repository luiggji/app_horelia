import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/clients/domain/entities/salon_client.dart';
import 'package:horelia_negocios/features/clients/domain/use_cases/load_clients_page.dart';

part 'clients_view_model.freezed.dart';

/// NGW-24, the clients of the salon.
@freezed
sealed class ClientsState with _$ClientsState {
  const factory ClientsState.loading({@Default('') String query}) =
      ClientsLoading;

  /// Offline or an error, with "Tentar de novo".
  const factory ClientsState.failure(
    AppFailure failure, {
    @Default('') String query,
  }) = ClientsFailure;

  /// No record at all ([query] empty: "Marcar para uma cliente"), or none
  /// for the search.
  const factory ClientsState.empty({@Default('') String query}) = ClientsEmpty;

  const factory ClientsState.success({
    required List<SalonClient> items,
    required EstablishmentTimeZone zone,
    @Default('') String query,
    ClientsCursor? next,
    @Default(false) bool loadingMore,
    AppFailure? moreFailure,
  }) = ClientsSuccess;
}

/// The list of the records of the salon (US-084, FR-015): the most recent
/// visit first, a page at a time; the search of 2 letters or more looks in
/// the names without accents and in the phones. Who sees which records is
/// for the database (R16).
class ClientsViewModel extends Cubit<ClientsState> {
  ClientsViewModel(
    this._loadPage, {
    required this.establishmentId,
    this.debounce = const Duration(milliseconds: 300),
    this.pageSize = 30,
  }) : super(const ClientsState.loading());

  final LoadClientsPage _loadPage;
  final String establishmentId;
  final Duration debounce;
  final int pageSize;

  Timer? _timer;
  int _generation = 0;

  String get _query => switch (state) {
    ClientsLoading(:final query) ||
    ClientsFailure(:final query) ||
    ClientsEmpty(:final query) ||
    ClientsSuccess(:final query) => query,
  };

  /// Opens with the search of the link (`?q=`).
  Future<void> open({String query = ''}) => _load(query);

  /// What she types; searches after the wait, from 2 letters (or back to
  /// the whole list).
  void search(String query) {
    _timer?.cancel();
    final before = _query.trim();
    final now = query.trim();
    if (now.length < 2 && before.length < 2) {
      _remember(query);
      return;
    }
    _remember(query);
    _timer = Timer(debounce, () => unawaited(_load(query)));
  }

  void _remember(String query) => emit(switch (state) {
    ClientsLoading() => ClientsState.loading(query: query),
    ClientsFailure(:final failure) => ClientsState.failure(
      failure,
      query: query,
    ),
    ClientsEmpty() => ClientsState.empty(query: query),
    final ClientsSuccess success => success.copyWith(query: query),
  });

  Future<void> retry() => _load(_query);

  Future<void> _load(String query) async {
    final generation = ++_generation;
    emit(ClientsState.loading(query: query));
    final text = query.trim();
    final result = await _loadPage(
      establishmentId,
      query: text.length >= 2 ? text : null,
      limit: pageSize,
    );
    if (isClosed || generation != _generation) return;
    emit(switch (result) {
      Success(:final value) when value.items.isEmpty => ClientsState.empty(
        query: query,
      ),
      Success(:final value) => ClientsState.success(
        items: value.items,
        query: query,
        next: value.next,
        // LoadClientsPage always brings the zone of the salon.
        zone: value.zone!,
      ),
      Failure(:final failure) => ClientsState.failure(failure, query: query),
    });
  }

  /// The next page; nothing at the end of the list or while one comes.
  Future<void> loadMore() async {
    final current = state;
    if (current is! ClientsSuccess ||
        current.next == null ||
        current.loadingMore) {
      return;
    }
    final generation = _generation;
    emit(current.copyWith(loadingMore: true, moreFailure: null));
    final text = current.query.trim();
    final result = await _loadPage(
      establishmentId,
      query: text.length >= 2 ? text : null,
      cursor: current.next,
      limit: pageSize,
    );
    final now = state;
    if (isClosed || generation != _generation || now is! ClientsSuccess) {
      return;
    }
    emit(switch (result) {
      Success(:final value) => now.copyWith(
        items: [...now.items, ...value.items],
        next: value.next,
        loadingMore: false,
      ),
      Failure(:final failure) => now.copyWith(
        loadingMore: false,
        moreFailure: failure,
      ),
    });
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
