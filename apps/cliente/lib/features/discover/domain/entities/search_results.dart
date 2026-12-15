import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/place_summary.dart';

part 'search_results.freezed.dart';

/// The answer of a search in Descobrir (CLI-12, CLI-16).
@freezed
abstract class SearchResults with _$SearchResults {
  const factory SearchResults({
    required List<PlaceSummary> places,

    /// How many places match in all; the list may bring only the first.
    required int total,

    /// The city searched in.
    required String cityName,

    /// Where the client is (or the center of the city), for the map.
    required double latitude,
    required double longitude,

    /// Other searches with results, offered when this one has none.
    @Default(<String>[]) List<String> alternatives,

    /// Whether the search knew where the client is. Without it, the
    /// distances are not shown, and "Mais perto" and "Distância de você"
    /// are off (Q10a).
    @Default(true) bool locationKnown,
  }) = _SearchResults;

  const SearchResults._();

  /// The places with a point, the ones the map shows.
  List<PlaceSummary> get mapPlaces => [
    for (final place in places)
      if (place.onMap) place,
  ];
}

/// A service suggested while the client types (CLI-14).
@freezed
abstract class ServiceSuggestion with _$ServiceSuggestion {
  const factory ServiceSuggestion({
    required String name,
    required String nicheName,
    required int placeCount,
  }) = _ServiceSuggestion;
}

/// What the search screen offers for what was typed (CLI-14).
@freezed
abstract class SearchSuggestions with _$SearchSuggestions {
  const factory SearchSuggestions({
    @Default(<ServiceSuggestion>[]) List<ServiceSuggestion> services,
    @Default(<PlaceSummary>[]) List<PlaceSummary> places,

    /// The client's last searches, newest first.
    @Default(<String>[]) List<String> recent,
  }) = _SearchSuggestions;

  const SearchSuggestions._();

  /// Nothing to offer.
  bool get isEmpty => services.isEmpty && places.isEmpty && recent.isEmpty;
}
