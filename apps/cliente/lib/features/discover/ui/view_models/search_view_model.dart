import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_cliente/features/discover/domain/repositories/search_repository.dart';
import 'package:horelia_cliente/features/discover/ui/view_models/search_state.dart';
import 'package:horelia_core/horelia_core.dart';

/// The search screen (CLI-14): suggestions while the client types, and her
/// recent searches before that.
class SearchViewModel extends Cubit<SearchState> {
  SearchViewModel(this._search) : super(const SearchState.initial());

  final SearchRepository _search;

  // Only the answer for the latest text is shown.
  int _request = 0;

  /// Suggestions for [query]; empty brings the recent searches.
  Future<void> queryChanged(String query) async {
    final request = ++_request;
    emit(SearchState.loading(query: query));
    final result = await _search.suggestions(query);
    if (isClosed || request != _request) return;
    emit(switch (result) {
      Success(:final value) when value.isEmpty => SearchState.empty(
        query: query,
      ),
      Success(:final value) => SearchState.success(
        query: query,
        suggestions: value,
      ),
      Failure(:final failure) => SearchState.failure(
        query: query,
        failure: failure,
      ),
    });
  }

  /// Forgets the recent searches.
  Future<void> clearRecent() async {
    final before = state;
    if (before is! SearchSuccess) return;
    final cleared = before.suggestions.copyWith(recent: const <String>[]);
    emit(
      cleared.isEmpty
          ? SearchState.empty(query: before.query)
          : before.copyWith(suggestions: cleared),
    );
    final result = await _search.clearRecent();
    if (isClosed) return;
    if (result is Failure<void>) emit(before);
  }
}
