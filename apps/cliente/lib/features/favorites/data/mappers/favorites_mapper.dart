import 'package:horelia_cliente/features/establishment/data/mappers/public_catalog_mapper.dart';
import 'package:horelia_cliente/features/favorites/data/models/favorites_models.dart';
import 'package:horelia_cliente/features/favorites/domain/entities/favorites_page.dart';

/// Turns the answers of the favorites functions into entities: each place
/// as the card of the search ([PublicCatalogMapper.summary]), with the
/// heart full.
class FavoritesMapper {
  const FavoritesMapper(this._catalog);

  final PublicCatalogMapper _catalog;

  /// A page of `list_my_favorites`.
  FavoritesPage page(FavoritesAnswerDto dto) => FavoritesPage(
    places: [
      for (final place in dto.places) _catalog.summary(place, isFavorite: true),
    ],
    total: dto.total,
  );

  /// The state a place ended in, from `set_favorite`.
  bool chosen(FavoriteSetDto dto) => dto.isFavorite;
}
