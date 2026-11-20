import 'package:horelia_cliente/features/discover/domain/entities/search_filters.dart';
import 'package:horelia_cliente/features/discover/domain/entities/search_results.dart';
import 'package:horelia_core/horelia_core.dart';

/// Searching for services and places (spec 002, contracts/repositories.md).
abstract interface class SearchRepository {
  /// Services, places and recent searches for [query]. An empty [query]
  /// answers only the recent searches.
  Future<Result<SearchSuggestions>> suggestions(String query);

  /// The places for [query] under [filters], and remembers the search. An
  /// empty [query] answers every place nearby.
  Future<Result<SearchResults>> search(String query, SearchFilters filters);

  /// Forgets the recent searches.
  Future<Result<void>> clearRecent();
}
