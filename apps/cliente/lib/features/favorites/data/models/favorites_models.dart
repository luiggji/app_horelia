import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_cliente/features/establishment/data/models/public_catalog_models.dart';

part 'favorites_models.freezed.dart';
part 'favorites_models.g.dart';

// The answers of the favorites functions (spec 007,
// contracts/rpc-cliente.md), as they come. The mapper turns them into
// entities.

/// `set_favorite`: the state the place ended in.
@freezed
abstract class FavoriteSetDto with _$FavoriteSetDto {
  const factory FavoriteSetDto({
    required String establishmentId,
    required bool isFavorite,

    /// When it was saved; null when it was removed.
    String? favoritedAt,
  }) = _FavoriteSetDto;

  factory FavoriteSetDto.fromJson(Map<String, dynamic> json) =>
      _$FavoriteSetDtoFromJson(json);
}

/// `list_my_favorites`: one page of the saved places, as the cards of the
/// search, with the total of public ones.
@freezed
abstract class FavoritesAnswerDto with _$FavoritesAnswerDto {
  const factory FavoritesAnswerDto({
    @Default(0) int total,
    @Default(<PublicPlaceDto>[]) List<PublicPlaceDto> places,
  }) = _FavoritesAnswerDto;

  factory FavoritesAnswerDto.fromJson(Map<String, dynamic> json) =>
      _$FavoritesAnswerDtoFromJson(json);
}
