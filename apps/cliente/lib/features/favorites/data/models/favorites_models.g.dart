// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'favorites_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_FavoriteSetDto _$FavoriteSetDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate(
      '_FavoriteSetDto',
      json,
      ($checkedConvert) {
        final val = _FavoriteSetDto(
          establishmentId: $checkedConvert(
            'establishment_id',
            (v) => v as String,
          ),
          isFavorite: $checkedConvert('is_favorite', (v) => v as bool),
          favoritedAt: $checkedConvert('favorited_at', (v) => v as String?),
        );
        return val;
      },
      fieldKeyMap: const {
        'establishmentId': 'establishment_id',
        'isFavorite': 'is_favorite',
        'favoritedAt': 'favorited_at',
      },
    );

Map<String, dynamic> _$FavoriteSetDtoToJson(_FavoriteSetDto instance) =>
    <String, dynamic>{
      'establishment_id': instance.establishmentId,
      'is_favorite': instance.isFavorite,
      'favorited_at': instance.favoritedAt,
    };

_FavoritesAnswerDto _$FavoritesAnswerDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('_FavoritesAnswerDto', json, ($checkedConvert) {
      final val = _FavoritesAnswerDto(
        total: $checkedConvert('total', (v) => (v as num?)?.toInt() ?? 0),
        places: $checkedConvert(
          'places',
          (v) =>
              (v as List<dynamic>?)
                  ?.map(
                    (e) => PublicPlaceDto.fromJson(e as Map<String, dynamic>),
                  )
                  .toList() ??
              const <PublicPlaceDto>[],
        ),
      );
      return val;
    });

Map<String, dynamic> _$FavoritesAnswerDtoToJson(_FavoritesAnswerDto instance) =>
    <String, dynamic>{'total': instance.total, 'places': instance.places};
