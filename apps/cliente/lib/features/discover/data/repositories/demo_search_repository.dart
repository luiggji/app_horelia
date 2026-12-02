import 'package:horelia_cliente/app/demo/demo_controller.dart';
import 'package:horelia_cliente/app/text/search_text.dart';
import 'package:horelia_cliente/demo/demo_appointments.dart';
import 'package:horelia_cliente/demo/demo_places.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/appointment.dart';
import 'package:horelia_cliente/features/discover/domain/entities/search_filters.dart';
import 'package:horelia_cliente/features/discover/domain/entities/search_results.dart';
import 'package:horelia_cliente/features/discover/domain/repositories/search_repository.dart';
import 'package:horelia_cliente/features/favorites/data/repositories/demo_favorites_repository.dart';
import 'package:horelia_core/horelia_core.dart';

/// The recent searches of the demonstration, kept in memory.
class DemoRecentSearches {
  final List<String> queries = [...DemoPlaces.recentSearches];
}

/// [SearchRepository] of the demonstration: searches the three places of
/// the V2 screens in memory. The "empty" scenario finds nothing.
class DemoSearchRepository implements SearchRepository {
  DemoSearchRepository(this._demo);

  final DemoController _demo;

  /// What the client booked, as the agenda of the places sees it: the next
  /// free time on the cards leaves it out.
  List<Appointment> get _booked =>
      _demo.memory(() => DemoAppointments(_demo.clock.nowUtc())).appointments;

  static const int _maxRecent = 6;

  List<String> get _recent => _demo.memory(DemoRecentSearches.new).queries;

  bool get _empty => _demo.scenario.value == DemoScenario.empty;

  @override
  Future<Result<SearchSuggestions>> suggestions(String query) =>
      _demo.respond(() {
        final typed = foldForSearch(query);
        final recent = [..._recent];
        if (typed.isEmpty) return SearchSuggestions(recent: recent);
        if (_empty) return const SearchSuggestions();
        final now = _demo.clock.nowUtc();
        return SearchSuggestions(
          services: [
            for (final (name, niche) in DemoPlaces.serviceCatalog)
              if (_startsAWord(name, typed))
                ServiceSuggestion(
                  name: name,
                  nicheName: niche,
                  // The same count Descobrir shows when the service is picked.
                  placeCount: DemoPlaces.all
                      .where((place) => _mentions(place, foldForSearch(name)))
                      .length,
                ),
          ],
          places: [
            for (final place in DemoPlaces.all)
              if (_startsAWord(place.name, typed))
                place.summary(
                  now,
                  isFavorite: _isFavorite(place),
                  booked: _booked,
                ),
          ],
          recent: recent,
        );
      });

  /// Whether a word of [text] starts with [typed] ("es" finds "Estética
  /// facial" and "Espaço Dália", not "Design").
  bool _startsAWord(String text, String typed) =>
      foldForSearch(text).split(' ').any((word) => word.startsWith(typed));

  @override
  Future<Result<SearchResults>> search(
    String query,
    SearchFilters filters,
  ) => _demo.respond(() {
    _remember(query);
    final now = _demo.clock.nowUtc();
    final today = ZonedDateTime.fromUtc(now, DemoPlaces.timeZone);
    final typed = foldForSearch(query);
    final booked = _booked;
    bool matches(DemoPlace place) {
      final slot = place.nextFreeSlot(now, booked);
      final daysAhead = slot == null
          ? null
          : slot.startOfDay().utc.difference(today.startOfDay().utc).inHours ~/
                23;
      return (typed.isEmpty || _mentions(place, typed)) &&
          switch (filters.when) {
            SearchWhen.any => true,
            SearchWhen.today => daysAhead == 0,
            SearchWhen.tomorrow => daysAhead != null && daysAhead <= 1,
          } &&
          (filters.maxDistanceKm == null ||
              place.distanceMeters <= filters.maxDistanceKm! * 1000) &&
          (filters.maxPrice == null ||
              place.fromPrice.compareTo(filters.maxPrice!) <= 0) &&
          (!filters.homeService || place.homeService) &&
          (!filters.wheelchairAccessible || place.wheelchairAccessible) &&
          (!filters.openNow || place.openNow) &&
          // A place without a rating (fewer than 3 reviews) never passes.
          (filters.minRating == null ||
              (place.reviewCount >= 3 && place.rating >= filters.minRating!));
    }

    final found = _empty ? <DemoPlace>[] : DemoPlaces.all.where(matches);
    final sorted = [...found]
      ..sort(switch (filters.sort) {
        SearchSort.relevance ||
        SearchSort.nearest => (a, b) => a.distanceMeters - b.distanceMeters,
        SearchSort.bestRated => bestRatedOrder,
        SearchSort.lowestPrice => (a, b) => a.fromPrice.compareTo(b.fromPrice),
      });
    return SearchResults(
      places: [
        for (final place in sorted)
          place.summary(now, isFavorite: _isFavorite(place), booked: _booked),
      ],
      total: sorted.length,
      cityName: DemoPlaces.city,
      latitude: DemoPlaces.latitude,
      longitude: DemoPlaces.longitude,
      alternatives: sorted.isEmpty ? DemoPlaces.alternatives : const [],
    );
  });

  @override
  Future<Result<void>> clearRecent() => _demo.respond(_recent.clear);

  bool _mentions(DemoPlace place, String typed) => [
    place.name,
    ...place.niches,
    ...place.services,
  ].any((text) => foldForSearch(text).contains(typed));

  bool _isFavorite(DemoPlace place) =>
      _demo.session.value == DemoSession.signedIn &&
      _demo.memory(DemoFavorites.new).placeIds.contains(place.id);

  void _remember(String query) {
    final text = query.trim();
    if (text.isEmpty) return;
    _recent
      ..removeWhere((old) => foldForSearch(old) == foldForSearch(text))
      ..insert(0, text);
    if (_recent.length > _maxRecent) _recent.removeLast();
  }
}

/// "Melhor avaliados" (spec 007, FR-027): the places with a rating (3 or
/// more reviews) first, the best first; the ones without it at the end.
int bestRatedOrder(DemoPlace a, DemoPlace b) {
  final ratedA = a.reviewCount >= 3;
  final ratedB = b.reviewCount >= 3;
  if (ratedA != ratedB) return ratedA ? -1 : 1;
  return ratedA ? b.rating.compareTo(a.rating) : 0;
}
