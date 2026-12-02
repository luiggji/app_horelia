import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/place_summary.dart';

part 'favorites_page.freezed.dart';

/// One page of the places a client saved (spec 007, FR-004): the most
/// recently saved first, each one as the card of the search.
@freezed
abstract class FavoritesPage with _$FavoritesPage {
  const factory FavoritesPage({
    /// The places of this page, in order.
    required List<PlaceSummary> places,

    /// How many public places are saved in all, for the title ("3
    /// lugares"); places suspended, closed or not approved do not count
    /// (FR-006).
    required int total,
  }) = _FavoritesPage;

  /// No place saved.
  static const FavoritesPage none = FavoritesPage(places: [], total: 0);
}
