import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_cliente/features/discover/domain/entities/search_filters.dart';
import 'package:horelia_cliente/features/discover/domain/repositories/search_repository.dart';
import 'package:horelia_cliente/features/discover/ui/view_models/filters_state.dart';
import 'package:horelia_core/horelia_core.dart';

/// The filters sheet (CLI-13): the client changes the filters and sees how
/// many places match before confirming.
class FiltersViewModel extends Cubit<FiltersState> {
  FiltersViewModel(
    this._search, {
    required this.query,
    required SearchFilters filters,
  }) : super(FiltersState.initial(filters: filters));

  final SearchRepository _search;

  /// The words of the search being filtered.
  final String query;

  // Only the count of the latest choice is shown.
  int _request = 0;

  /// Counts the places for the current filters.
  Future<void> load() => change(state.filters);

  /// Takes the new [filters] and counts the places again.
  Future<void> change(SearchFilters filters) async {
    final request = ++_request;
    emit(FiltersState.loading(filters: filters));
    final result = await _search.search(query, filters);
    if (isClosed || request != _request) return;
    emit(switch (result) {
      Success(:final value) when value.total == 0 => FiltersState.empty(
        filters: filters,
      ),
      Success(:final value) => FiltersState.success(
        filters: filters,
        total: value.total,
      ),
      Failure(:final failure) => FiltersState.failure(
        filters: filters,
        failure: failure,
      ),
    });
  }

  /// Back to no filter.
  Future<void> clear() => change(const SearchFilters());
}
