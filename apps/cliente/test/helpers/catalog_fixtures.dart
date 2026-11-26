import 'package:horelia_cliente/features/establishment/data/mappers/public_catalog_mapper.dart';
import 'package:horelia_cliente/features/establishment/data/services/public_catalog_service.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations_pt.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Answers of the public reads of the catalog in the shape of
/// contracts/public-read.md (spec 004), for the tests of the real catalog.

const String placeId = '11111111-1111-4111-8111-111111111111';
const String homeServiceId = '22222222-2222-4222-8222-222222222222';
const String serviceId = '33333333-3333-4333-8333-333333333333';
const String optionsServiceId = '44444444-4444-4444-8444-444444444444';
const String staffId = '55555555-5555-4555-8555-555555555555';

/// A photo of the bucket.
Map<String, Object?> photoJson(String id, String path, {String? description}) =>
    {
      'id': id,
      'path': path,
      'small_path': path.replaceFirst('.jpg', '.sm.jpg'),
      'description': description,
    };

/// `place_summary`.
Map<String, Object?> summaryJson({
  String id = placeId,
  String slug = 'teste-studio-flor',
  String name = 'Teste · Studio Flor',
  String kind = 'salon',
  int? distanceMeters = 450,
  bool withCover = true,
  bool goesToClient = false,
}) => {
  'id': id,
  'slug': slug,
  'name': name,
  'kind': kind,
  'district': 'Centro',
  'city': 'Santo Antônio da Platina',
  'state': 'PR',
  'latitude': -23.295,
  'longitude': -50.077,
  'distance_meters': distanceMeters,
  'cover': withCover ? photoJson('c1', 'places/flor/capa.jpg') : null,
  'accent_color': '#5E7A64',
  'initials': 'SF',
  'niche_codes': ['cabelo', 'unhas'],
  'niche_names': ['Cabelo', 'Unhas'],
  'min_price_cents': 4500,
  'goes_to_client': goesToClient,
  'rating': null,
  'review_count': 0,
  'next_free_slot': null,
};

/// `get_public_place`.
Map<String, Object?> placeJson({
  String kind = 'salon',
  String? tagline = 'Beleza com calma.',
  bool hasServices = true,
  int? distanceMeters = 450,
  List<String> closedDays = const ['2026-11-20'],
}) => {
  ...summaryJson(
    kind: kind,
    distanceMeters: distanceMeters,
    id: kind == 'home_service' ? homeServiceId : placeId,
  ),
  'tagline': tagline,
  'description': 'Um salão no centro.',
  'instagram_handle': 'studioflor',
  'whatsapp_e164': '+5543999990000',
  'amenities': ['wifi', 'accessible', 'kids_area', 'private_room', 'sauna'],
  'payment_methods': ['pix', 'card'],
  'timezone': 'America/Sao_Paulo',
  'postal_code': kind == 'home_service' ? null : '86430-000',
  'street': kind == 'home_service' ? null : 'Rua das Flores',
  'street_number': kind == 'home_service' ? null : '120',
  'address_complement': null,
  'logo': photoJson('l1', 'places/flor/logo.jpg'),
  'photos': [
    photoJson('c1', 'places/flor/capa.jpg'),
    photoJson('g1', 'places/flor/espaco.jpg', description: 'A recepção'),
  ],
  'week_hours': [
    for (var day = 1; day <= 7; day++)
      {
        'weekday': day,
        'ranges': day == 7
            ? <Object?>[]
            : day == 3
            ? [
                {'start_minute': 540, 'end_minute': 720},
                {'start_minute': 780, 'end_minute': 1080},
              ]
            : [
                {'start_minute': 540, 'end_minute': 1140},
              ],
      },
  ],
  'closed_days': closedDays,
  'has_visible_services': hasServices,
  'free_cancel_hours': null,
  'late_tolerance_minutes': null,
};

/// "Serviço público".
Map<String, Object?> serviceJson({
  String id = serviceId,
  bool withPhoto = false,
  bool withOptions = false,
  String priceMode = 'fixed',
  String? slug,
}) => {
  'id': id,
  'establishment_id': placeId,
  'niche_code': 'cabelo',
  'niche_name': 'Cabelo',
  'niche_image_path': 'niches/cabelo.jpg',
  'name': withOptions ? 'Progressiva' : 'Escova modelada',
  'description': 'Escova com acabamento.',
  'preparation_note': null,
  'price_mode': priceMode,
  'price_cents': 6000,
  'duration_minutes': 45,
  'options_title': withOptions ? 'Escolha o comprimento' : null,
  'variants': withOptions
      ? [
          {
            'id': 'v1',
            'name': 'Curto',
            'duration_minutes': 90,
            'price_cents': 15000,
          },
          {
            'id': 'v2',
            'name': 'Longo',
            'duration_minutes': 150,
            'price_cents': 22000,
          },
        ]
      : <Object?>[],
  'addons': withOptions
      ? [
          {
            'id': 'a1',
            'name': 'Hidratação',
            'duration_minutes': 20,
            'price_cents': 3000,
          },
        ]
      : <Object?>[],
  'photo': withPhoto ? photoJson('s1', 'services/escova.jpg') : null,
  'establishment_slug': ?slug,
};

/// "Profissional pública".
Map<String, Object?> staffJson({
  String? roleShort = 'Cabeleireira',
  String? bio,
  String? portfolioServiceId = serviceId,
  String? slug,
}) => {
  'id': staffId,
  'establishment_id': placeId,
  'display_name': 'Ana Paula',
  'role_short': roleShort,
  'role_long': null,
  'bio': bio,
  'photo': photoJson('p1', 'staff/ana.jpg'),
  'service_ids': [serviceId],
  'portfolio': [
    {
      'id': 'f1',
      'path': 'portfolio/penteado.jpg',
      'small_path': 'portfolio/penteado.sm.jpg',
      'title': 'Penteado meio preso',
      'tag': 'Penteado',
      'description': null,
      'service_id': portfolioServiceId,
    },
  ],
  'next_free_slot': null,
  'establishment_slug': ?slug,
};

/// `list_public_taxonomy`.
List<Map<String, Object?>> taxonomyJson() => [
  {
    'code': 'cabelo',
    'name': 'Cabelo',
    'image_path': 'niches/cabelo.jpg',
    'listed_place_count': 2,
    'types': <Object?>[],
  },
  {
    'code': 'unhas',
    'name': 'Unhas',
    'image_path': null,
    'listed_place_count': 1,
    'types': <Object?>[],
  },
  {
    'code': 'laser',
    'name': 'Laser',
    'image_path': 'niches/laser.jpg',
    'listed_place_count': 0,
    'types': <Object?>[],
  },
];

/// `search_public_places`.
Map<String, Object?> searchJson({
  List<Map<String, Object?>>? places,
  bool locationKnown = false,
  List<String> alternatives = const [],
}) {
  final found = places ?? [summaryJson()];
  return {
    'places': found,
    'total': found.length,
    'city': {
      'name': 'Santo Antônio da Platina',
      'state': 'PR',
      'latitude': -23.2958,
      'longitude': -50.0775,
    },
    'location_known': locationKnown,
    'alternatives': alternatives,
  };
}

/// The public address the tests give to a path of the bucket.
String testMediaUrl(String path) => 'https://media.test/$path';

/// The mapper of the tests, with the pt-BR texts.
PublicCatalogMapper testCatalogMapper() =>
    PublicCatalogMapper(mediaUrl: testMediaUrl, l10n: AppLocalizationsPt());

/// Answers each function with what the test set, or throws what it set;
/// records every call.
class FakeCatalogRpc {
  final List<(String, Map<String, Object?>)> calls = [];
  final Map<String, Object?> answers = {};
  final Map<String, Exception> errors = {};

  Future<Object?> call(String function, Map<String, Object?> params) async {
    calls.add((function, params));
    if (errors[function] case final error?) throw error;
    return answers[function];
  }

  /// The parameters of the last call to [function].
  Map<String, Object?>? lastParams(String function) {
    for (final call in calls.reversed) {
      if (call.$1 == function) return call.$2;
    }
    return null;
  }

  CatalogSource get source => CatalogSource(rpc: call, mediaUrl: testMediaUrl);
}

/// A refusal of a public read, as Postgres sends a `raise exception`.
PostgrestException refusal(String code) =>
    PostgrestException(message: code, code: 'P0001');
