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
    bool freeTime = true,
  }) : super(FiltersState.initial(filters: filters, freeTime: freeTime));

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
    final freeTime = state.freeTime;
    final known = state.locationKnown;
    emit(
      FiltersState.loading(
        filters: filters,
        freeTime: freeTime,
        locationKnown: known,
      ),
    );
    final result = await _search.search(query, filters);
    if (isClosed || request != _request) return;
    emit(switch (result) {
      Success(:final value) when value.total == 0 => FiltersState.empty(
        filters: filters,
        freeTime: freeTime,
        locationKnown: value.locationKnown,
      ),
      Success(:final value) => FiltersState.success(
        filters: filters,
        total: value.total,
        freeTime: freeTime,
        locationKnown: value.locationKnown,
      ),
      // Asked by distance without the location: the chips go off.
      Failure(failure: ConflictFailure(code: ConflictCodes.locationRequired)) =>
        FiltersState.failure(
          filters: filters,
          failure: const ConflictFailure(code: ConflictCodes.locationRequired),
          freeTime: freeTime,
          locationKnown: false,
        ),
      Failure(:final failure) => FiltersState.failure(
        filters: filters,
        failure: failure,
        freeTime: freeTime,
        locationKnown: known,
      ),
    });
  }

  /// The chip [minRating] of the line "Nota" (4.0 or 4.5), one at a time:
  /// tapping the chosen one takes it off. The count follows (rule 14).
  Future<void> chooseMinRating(double minRating) {
    final filters = state.filters;
    return change(
      filters.copyWith(
        minRating: filters.minRating == minRating ? null : minRating,
      ),
    );
  }

  /// Back to no filter.
  Future<void> clear() => change(const SearchFilters());
}
