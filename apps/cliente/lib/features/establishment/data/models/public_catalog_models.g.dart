// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'public_catalog_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PhotoDto _$PhotoDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('_PhotoDto', json, ($checkedConvert) {
      final val = _PhotoDto(
        id: $checkedConvert('id', (v) => v as String),
        path: $checkedConvert('path', (v) => v as String),
        smallPath: $checkedConvert('small_path', (v) => v as String?),
        description: $checkedConvert('description', (v) => v as String?),
      );
      return val;
    }, fieldKeyMap: const {'smallPath': 'small_path'});

Map<String, dynamic> _$PhotoDtoToJson(_PhotoDto instance) => <String, dynamic>{
  'id': instance.id,
  'path': instance.path,
  'small_path': instance.smallPath,
  'description': instance.description,
};

_OpenRangeDto _$OpenRangeDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate(
  '_OpenRangeDto',
  json,
  ($checkedConvert) {
    final val = _OpenRangeDto(
      startMinute: $checkedConvert('start_minute', (v) => (v as num).toInt()),
      endMinute: $checkedConvert('end_minute', (v) => (v as num).toInt()),
    );
    return val;
  },
  fieldKeyMap: const {'startMinute': 'start_minute', 'endMinute': 'end_minute'},
);

Map<String, dynamic> _$OpenRangeDtoToJson(_OpenRangeDto instance) =>
    <String, dynamic>{
      'start_minute': instance.startMinute,
      'end_minute': instance.endMinute,
    };

_DayHoursDto _$DayHoursDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('_DayHoursDto', json, ($checkedConvert) {
      final val = _DayHoursDto(
        weekday: $checkedConvert('weekday', (v) => (v as num).toInt()),
        ranges: $checkedConvert(
          'ranges',
          (v) =>
              (v as List<dynamic>?)
                  ?.map((e) => OpenRangeDto.fromJson(e as Map<String, dynamic>))
                  .toList() ??
              const <OpenRangeDto>[],
        ),
      );
      return val;
    });

Map<String, dynamic> _$DayHoursDtoToJson(_DayHoursDto instance) =>
    <String, dynamic>{'weekday': instance.weekday, 'ranges': instance.ranges};

_PublicPlaceDto _$PublicPlaceDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate(
  '_PublicPlaceDto',
  json,
  ($checkedConvert) {
    final val = _PublicPlaceDto(
      id: $checkedConvert('id', (v) => v as String),
      slug: $checkedConvert('slug', (v) => v as String),
      name: $checkedConvert('name', (v) => v as String),
      kind: $checkedConvert('kind', (v) => v as String),
      latitude: $checkedConvert('latitude', (v) => (v as num?)?.toDouble()),
      longitude: $checkedConvert('longitude', (v) => (v as num?)?.toDouble()),
      district: $checkedConvert('district', (v) => v as String?),
      city: $checkedConvert('city', (v) => v as String?),
      state: $checkedConvert('state', (v) => v as String?),
      distanceMeters: $checkedConvert(
        'distance_meters',
        (v) => (v as num?)?.toInt(),
      ),
      cover: $checkedConvert(
        'cover',
        (v) => v == null ? null : PhotoDto.fromJson(v as Map<String, dynamic>),
      ),
      accentColor: $checkedConvert('accent_color', (v) => v as String?),
      initials: $checkedConvert('initials', (v) => v as String?),
      nicheCodes: $checkedConvert(
        'niche_codes',
        (v) =>
            (v as List<dynamic>?)?.map((e) => e as String).toList() ??
            const <String>[],
      ),
      nicheNames: $checkedConvert(
        'niche_names',
        (v) =>
            (v as List<dynamic>?)?.map((e) => e as String).toList() ??
            const <String>[],
      ),
      minPriceCents: $checkedConvert(
        'min_price_cents',
        (v) => (v as num?)?.toInt(),
      ),
      goesToClient: $checkedConvert(
        'goes_to_client',
        (v) => v as bool? ?? false,
      ),
      rating: $checkedConvert('rating', (v) => (v as num?)?.toDouble()),
      reviewCount: $checkedConvert(
        'review_count',
        (v) => (v as num?)?.toInt() ?? 0,
      ),
      nextFreeSlot: $checkedConvert('next_free_slot', (v) => v as String?),
      isFavorite: $checkedConvert('is_favorite', (v) => v as bool? ?? false),
      tagline: $checkedConvert('tagline', (v) => v as String?),
      description: $checkedConvert('description', (v) => v as String?),
      instagramHandle: $checkedConvert('instagram_handle', (v) => v as String?),
      whatsappE164: $checkedConvert('whatsapp_e164', (v) => v as String?),
      amenities: $checkedConvert(
        'amenities',
        (v) =>
            (v as List<dynamic>?)?.map((e) => e as String).toList() ??
            const <String>[],
      ),
      paymentMethods: $checkedConvert(
        'payment_methods',
        (v) =>
            (v as List<dynamic>?)?.map((e) => e as String).toList() ??
            const <String>[],
      ),
      timezone: $checkedConvert('timezone', (v) => v as String?),
      postalCode: $checkedConvert('postal_code', (v) => v as String?),
      street: $checkedConvert('street', (v) => v as String?),
      streetNumber: $checkedConvert('street_number', (v) => v as String?),
      addressComplement: $checkedConvert(
        'address_complement',
        (v) => v as String?,
      ),
      logo: $checkedConvert(
        'logo',
        (v) => v == null ? null : PhotoDto.fromJson(v as Map<String, dynamic>),
      ),
      photos: $checkedConvert(
        'photos',
        (v) =>
            (v as List<dynamic>?)
                ?.map((e) => PhotoDto.fromJson(e as Map<String, dynamic>))
                .toList() ??
            const <PhotoDto>[],
      ),
      weekHours: $checkedConvert(
        'week_hours',
        (v) =>
            (v as List<dynamic>?)
                ?.map((e) => DayHoursDto.fromJson(e as Map<String, dynamic>))
                .toList() ??
            const <DayHoursDto>[],
      ),
      closedDays: $checkedConvert(
        'closed_days',
        (v) =>
            (v as List<dynamic>?)?.map((e) => e as String).toList() ??
            const <String>[],
      ),
      hasVisibleServices: $checkedConvert(
        'has_visible_services',
        (v) => v as bool? ?? true,
      ),
      freeCancelHours: $checkedConvert(
        'free_cancel_hours',
        (v) => (v as num?)?.toInt(),
      ),
      lateToleranceMinutes: $checkedConvert(
        'late_tolerance_minutes',
        (v) => (v as num?)?.toInt(),
      ),
      acceptsNoPreference: $checkedConvert(
        'accepts_no_preference',
        (v) => v as bool? ?? true,
      ),
    );
    return val;
  },
  fieldKeyMap: const {
    'distanceMeters': 'distance_meters',
    'accentColor': 'accent_color',
    'nicheCodes': 'niche_codes',
    'nicheNames': 'niche_names',
    'minPriceCents': 'min_price_cents',
    'goesToClient': 'goes_to_client',
    'reviewCount': 'review_count',
    'nextFreeSlot': 'next_free_slot',
    'isFavorite': 'is_favorite',
    'instagramHandle': 'instagram_handle',
    'whatsappE164': 'whatsapp_e164',
    'paymentMethods': 'payment_methods',
    'postalCode': 'postal_code',
    'streetNumber': 'street_number',
    'addressComplement': 'address_complement',
    'weekHours': 'week_hours',
    'closedDays': 'closed_days',
    'hasVisibleServices': 'has_visible_services',
    'freeCancelHours': 'free_cancel_hours',
    'lateToleranceMinutes': 'late_tolerance_minutes',
    'acceptsNoPreference': 'accepts_no_preference',
  },
);

Map<String, dynamic> _$PublicPlaceDtoToJson(_PublicPlaceDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'slug': instance.slug,
      'name': instance.name,
      'kind': instance.kind,
      'latitude': instance.latitude,
      'longitude': instance.longitude,
      'district': instance.district,
      'city': instance.city,
      'state': instance.state,
      'distance_meters': instance.distanceMeters,
      'cover': instance.cover,
      'accent_color': instance.accentColor,
      'initials': instance.initials,
      'niche_codes': instance.nicheCodes,
      'niche_names': instance.nicheNames,
      'min_price_cents': instance.minPriceCents,
      'goes_to_client': instance.goesToClient,
      'rating': instance.rating,
      'review_count': instance.reviewCount,
      'next_free_slot': instance.nextFreeSlot,
      'is_favorite': instance.isFavorite,
      'tagline': instance.tagline,
      'description': instance.description,
      'instagram_handle': instance.instagramHandle,
      'whatsapp_e164': instance.whatsappE164,
      'amenities': instance.amenities,
      'payment_methods': instance.paymentMethods,
      'timezone': instance.timezone,
      'postal_code': instance.postalCode,
      'street': instance.street,
      'street_number': instance.streetNumber,
      'address_complement': instance.addressComplement,
      'logo': instance.logo,
      'photos': instance.photos,
      'week_hours': instance.weekHours,
      'closed_days': instance.closedDays,
      'has_visible_services': instance.hasVisibleServices,
      'free_cancel_hours': instance.freeCancelHours,
      'late_tolerance_minutes': instance.lateToleranceMinutes,
      'accepts_no_preference': instance.acceptsNoPreference,
    };

_ServicePartDto _$ServicePartDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate(
      '_ServicePartDto',
      json,
      ($checkedConvert) {
        final val = _ServicePartDto(
          id: $checkedConvert('id', (v) => v as String),
          name: $checkedConvert('name', (v) => v as String),
          durationMinutes: $checkedConvert(
            'duration_minutes',
            (v) => (v as num).toInt(),
          ),
          priceCents: $checkedConvert('price_cents', (v) => (v as num).toInt()),
        );
        return val;
      },
      fieldKeyMap: const {
        'durationMinutes': 'duration_minutes',
        'priceCents': 'price_cents',
      },
    );

Map<String, dynamic> _$ServicePartDtoToJson(_ServicePartDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'duration_minutes': instance.durationMinutes,
      'price_cents': instance.priceCents,
    };

_PublicServiceDto _$PublicServiceDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate(
  '_PublicServiceDto',
  json,
  ($checkedConvert) {
    final val = _PublicServiceDto(
      id: $checkedConvert('id', (v) => v as String),
      establishmentId: $checkedConvert('establishment_id', (v) => v as String),
      nicheCode: $checkedConvert('niche_code', (v) => v as String),
      nicheName: $checkedConvert('niche_name', (v) => v as String),
      name: $checkedConvert('name', (v) => v as String),
      priceMode: $checkedConvert('price_mode', (v) => v as String),
      durationMinutes: $checkedConvert(
        'duration_minutes',
        (v) => (v as num).toInt(),
      ),
      nicheImagePath: $checkedConvert('niche_image_path', (v) => v as String?),
      description: $checkedConvert('description', (v) => v as String?),
      preparationNote: $checkedConvert('preparation_note', (v) => v as String?),
      priceCents: $checkedConvert('price_cents', (v) => (v as num?)?.toInt()),
      optionsTitle: $checkedConvert('options_title', (v) => v as String?),
      variants: $checkedConvert(
        'variants',
        (v) =>
            (v as List<dynamic>?)
                ?.map((e) => ServicePartDto.fromJson(e as Map<String, dynamic>))
                .toList() ??
            const <ServicePartDto>[],
      ),
      addons: $checkedConvert(
        'addons',
        (v) =>
            (v as List<dynamic>?)
                ?.map((e) => ServicePartDto.fromJson(e as Map<String, dynamic>))
                .toList() ??
            const <ServicePartDto>[],
      ),
      photo: $checkedConvert(
        'photo',
        (v) => v == null ? null : PhotoDto.fromJson(v as Map<String, dynamic>),
      ),
      establishmentSlug: $checkedConvert(
        'establishment_slug',
        (v) => v as String?,
      ),
    );
    return val;
  },
  fieldKeyMap: const {
    'establishmentId': 'establishment_id',
    'nicheCode': 'niche_code',
    'nicheName': 'niche_name',
    'priceMode': 'price_mode',
    'durationMinutes': 'duration_minutes',
    'nicheImagePath': 'niche_image_path',
    'preparationNote': 'preparation_note',
    'priceCents': 'price_cents',
    'optionsTitle': 'options_title',
    'establishmentSlug': 'establishment_slug',
  },
);

Map<String, dynamic> _$PublicServiceDtoToJson(_PublicServiceDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'establishment_id': instance.establishmentId,
      'niche_code': instance.nicheCode,
      'niche_name': instance.nicheName,
      'name': instance.name,
      'price_mode': instance.priceMode,
      'duration_minutes': instance.durationMinutes,
      'niche_image_path': instance.nicheImagePath,
      'description': instance.description,
      'preparation_note': instance.preparationNote,
      'price_cents': instance.priceCents,
      'options_title': instance.optionsTitle,
      'variants': instance.variants,
      'addons': instance.addons,
      'photo': instance.photo,
      'establishment_slug': instance.establishmentSlug,
    };

_PortfolioDto _$PortfolioDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate(
      '_PortfolioDto',
      json,
      ($checkedConvert) {
        final val = _PortfolioDto(
          id: $checkedConvert('id', (v) => v as String),
          path: $checkedConvert('path', (v) => v as String),
          title: $checkedConvert('title', (v) => v as String),
          smallPath: $checkedConvert('small_path', (v) => v as String?),
          tag: $checkedConvert('tag', (v) => v as String?),
          description: $checkedConvert('description', (v) => v as String?),
          serviceId: $checkedConvert('service_id', (v) => v as String?),
        );
        return val;
      },
      fieldKeyMap: const {'smallPath': 'small_path', 'serviceId': 'service_id'},
    );

Map<String, dynamic> _$PortfolioDtoToJson(_PortfolioDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'path': instance.path,
      'title': instance.title,
      'small_path': instance.smallPath,
      'tag': instance.tag,
      'description': instance.description,
      'service_id': instance.serviceId,
    };

_PublicStaffDto _$PublicStaffDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate(
  '_PublicStaffDto',
  json,
  ($checkedConvert) {
    final val = _PublicStaffDto(
      id: $checkedConvert('id', (v) => v as String),
      establishmentId: $checkedConvert('establishment_id', (v) => v as String),
      displayName: $checkedConvert('display_name', (v) => v as String),
      roleShort: $checkedConvert('role_short', (v) => v as String?),
      roleLong: $checkedConvert('role_long', (v) => v as String?),
      bio: $checkedConvert('bio', (v) => v as String?),
      photo: $checkedConvert(
        'photo',
        (v) => v == null ? null : PhotoDto.fromJson(v as Map<String, dynamic>),
      ),
      serviceIds: $checkedConvert(
        'service_ids',
        (v) =>
            (v as List<dynamic>?)?.map((e) => e as String).toList() ??
            const <String>[],
      ),
      portfolio: $checkedConvert(
        'portfolio',
        (v) =>
            (v as List<dynamic>?)
                ?.map((e) => PortfolioDto.fromJson(e as Map<String, dynamic>))
                .toList() ??
            const <PortfolioDto>[],
      ),
      nextFreeSlot: $checkedConvert('next_free_slot', (v) => v as String?),
      timezone: $checkedConvert('timezone', (v) => v as String?),
      establishmentSlug: $checkedConvert(
        'establishment_slug',
        (v) => v as String?,
      ),
    );
    return val;
  },
  fieldKeyMap: const {
    'establishmentId': 'establishment_id',
    'displayName': 'display_name',
    'roleShort': 'role_short',
    'roleLong': 'role_long',
    'serviceIds': 'service_ids',
    'nextFreeSlot': 'next_free_slot',
    'establishmentSlug': 'establishment_slug',
  },
);

Map<String, dynamic> _$PublicStaffDtoToJson(_PublicStaffDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'establishment_id': instance.establishmentId,
      'display_name': instance.displayName,
      'role_short': instance.roleShort,
      'role_long': instance.roleLong,
      'bio': instance.bio,
      'photo': instance.photo,
      'service_ids': instance.serviceIds,
      'portfolio': instance.portfolio,
      'next_free_slot': instance.nextFreeSlot,
      'timezone': instance.timezone,
      'establishment_slug': instance.establishmentSlug,
    };

_ServiceTypeDto _$ServiceTypeDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('_ServiceTypeDto', json, ($checkedConvert) {
      final val = _ServiceTypeDto(
        id: $checkedConvert('id', (v) => v as String),
        code: $checkedConvert('code', (v) => v as String),
        name: $checkedConvert('name', (v) => v as String),
        isOther: $checkedConvert('is_other', (v) => v as bool? ?? false),
      );
      return val;
    }, fieldKeyMap: const {'isOther': 'is_other'});

Map<String, dynamic> _$ServiceTypeDtoToJson(_ServiceTypeDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'code': instance.code,
      'name': instance.name,
      'is_other': instance.isOther,
    };

_NicheDto _$NicheDtoFromJson(Map<String, dynamic> json) => $checkedCreate(
  '_NicheDto',
  json,
  ($checkedConvert) {
    final val = _NicheDto(
      code: $checkedConvert('code', (v) => v as String),
      name: $checkedConvert('name', (v) => v as String),
      imagePath: $checkedConvert('image_path', (v) => v as String?),
      listedPlaceCount: $checkedConvert(
        'listed_place_count',
        (v) => (v as num?)?.toInt() ?? 0,
      ),
      types: $checkedConvert(
        'types',
        (v) =>
            (v as List<dynamic>?)
                ?.map((e) => ServiceTypeDto.fromJson(e as Map<String, dynamic>))
                .toList() ??
            const <ServiceTypeDto>[],
      ),
    );
    return val;
  },
  fieldKeyMap: const {
    'imagePath': 'image_path',
    'listedPlaceCount': 'listed_place_count',
  },
);

Map<String, dynamic> _$NicheDtoToJson(_NicheDto instance) => <String, dynamic>{
  'code': instance.code,
  'name': instance.name,
  'image_path': instance.imagePath,
  'listed_place_count': instance.listedPlaceCount,
  'types': instance.types,
};

_CityDto _$CityDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('_CityDto', json, ($checkedConvert) {
      final val = _CityDto(
        name: $checkedConvert('name', (v) => v as String),
        latitude: $checkedConvert('latitude', (v) => (v as num).toDouble()),
        longitude: $checkedConvert('longitude', (v) => (v as num).toDouble()),
        state: $checkedConvert('state', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$CityDtoToJson(_CityDto instance) => <String, dynamic>{
  'name': instance.name,
  'latitude': instance.latitude,
  'longitude': instance.longitude,
  'state': instance.state,
};

_SearchAnswerDto _$SearchAnswerDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('_SearchAnswerDto', json, ($checkedConvert) {
      final val = _SearchAnswerDto(
        city: $checkedConvert(
          'city',
          (v) => CityDto.fromJson(v as Map<String, dynamic>),
        ),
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
        total: $checkedConvert('total', (v) => (v as num?)?.toInt() ?? 0),
        locationKnown: $checkedConvert(
          'location_known',
          (v) => v as bool? ?? false,
        ),
        alternatives: $checkedConvert(
          'alternatives',
          (v) =>
              (v as List<dynamic>?)?.map((e) => e as String).toList() ??
              const <String>[],
        ),
      );
      return val;
    }, fieldKeyMap: const {'locationKnown': 'location_known'});

Map<String, dynamic> _$SearchAnswerDtoToJson(_SearchAnswerDto instance) =>
    <String, dynamic>{
      'city': instance.city,
      'places': instance.places,
      'total': instance.total,
      'location_known': instance.locationKnown,
      'alternatives': instance.alternatives,
    };

_SuggestedTypeDto _$SuggestedTypeDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate(
      '_SuggestedTypeDto',
      json,
      ($checkedConvert) {
        final val = _SuggestedTypeDto(
          name: $checkedConvert('name', (v) => v as String),
          nicheName: $checkedConvert('niche_name', (v) => v as String),
          placeCount: $checkedConvert('place_count', (v) => (v as num).toInt()),
          nicheCode: $checkedConvert('niche_code', (v) => v as String?),
        );
        return val;
      },
      fieldKeyMap: const {
        'nicheName': 'niche_name',
        'placeCount': 'place_count',
        'nicheCode': 'niche_code',
      },
    );

Map<String, dynamic> _$SuggestedTypeDtoToJson(_SuggestedTypeDto instance) =>
    <String, dynamic>{
      'name': instance.name,
      'niche_name': instance.nicheName,
      'place_count': instance.placeCount,
      'niche_code': instance.nicheCode,
    };

_SuggestAnswerDto _$SuggestAnswerDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate(
  '_SuggestAnswerDto',
  json,
  ($checkedConvert) {
    final val = _SuggestAnswerDto(
      serviceTypes: $checkedConvert(
        'service_types',
        (v) =>
            (v as List<dynamic>?)
                ?.map(
                  (e) => SuggestedTypeDto.fromJson(e as Map<String, dynamic>),
                )
                .toList() ??
            const <SuggestedTypeDto>[],
      ),
      places: $checkedConvert(
        'places',
        (v) =>
            (v as List<dynamic>?)
                ?.map((e) => PublicPlaceDto.fromJson(e as Map<String, dynamic>))
                .toList() ??
            const <PublicPlaceDto>[],
      ),
      placesWithSlotToday: $checkedConvert(
        'places_with_slot_today',
        (v) =>
            (v as List<dynamic>?)
                ?.map((e) => PublicPlaceDto.fromJson(e as Map<String, dynamic>))
                .toList() ??
            const <PublicPlaceDto>[],
      ),
    );
    return val;
  },
  fieldKeyMap: const {
    'serviceTypes': 'service_types',
    'placesWithSlotToday': 'places_with_slot_today',
  },
);

Map<String, dynamic> _$SuggestAnswerDtoToJson(_SuggestAnswerDto instance) =>
    <String, dynamic>{
      'service_types': instance.serviceTypes,
      'places': instance.places,
      'places_with_slot_today': instance.placesWithSlotToday,
    };
