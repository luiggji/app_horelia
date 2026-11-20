import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_cliente/features/discover/domain/entities/search_results.dart';
import 'package:horelia_core/horelia_core.dart';

part 'search_state.freezed.dart';

/// The search screen (CLI-14). Every state keeps what is typed.
@freezed
sealed class SearchState with _$SearchState {
  /// Just opened.
  const factory SearchState.initial({@Default('') String query}) =
      SearchInitial;

  /// Looking for suggestions.
  const factory SearchState.loading({required String query}) = SearchLoading;

  /// Services, places or recent searches to choose from.
  const factory SearchState.success({
    required String query,
    required SearchSuggestions suggestions,
  }) = SearchSuccess;

  /// Nothing to suggest for what was typed.
  const factory SearchState.empty({required String query}) = SearchEmpty;

  /// The suggestions could not load.
  const factory SearchState.failure({
    required String query,
    required AppFailure failure,
  }) = SearchFailure;
}
