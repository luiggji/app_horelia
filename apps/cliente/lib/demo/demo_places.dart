import 'package:horelia_cliente/demo/demo_place_details.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/appointment.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/niche.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/place_summary.dart';
import 'package:horelia_core/horelia_core.dart';

/// One of the three fictitious places of the V2 screens, with what the
/// demonstration search needs to filter it.
class DemoPlace {
  const DemoPlace({
    required this.id,
    required this.slug,
    required this.name,
    required this.niches,
    required this.services,
    required this.distanceMeters,
    required this.latitude,
    required this.longitude,
    required this.cover,
    required this.rating,
    required this.reviewCount,
    required this.fromPrice,
    this.homeService = false,
    this.wheelchairAccessible = false,
    this.openNow = true,
    this.favorite = false,
  });

  final String id;
  final String slug;
  final String name;
  final List<String> niches;
  final List<String> services;
  final int distanceMeters;
  final double latitude;
  final double longitude;
  final String cover;
  final double rating;
  final int reviewCount;

  /// Its cheapest service.
  final Money fromPrice;

  final bool homeService;
  final bool wheelchairAccessible;
  final bool openNow;

  /// Saved by the demonstration client from the start.
  final bool favorite;

  /// The first time anyone of its team is free, seen from [now], with what
  /// [booked] already takes: the agenda decides, as on the team tab.
  ZonedDateTime? nextFreeSlot(
    DateTime now, [
    Iterable<Appointment> booked = const [],
  ]) => DemoPlaceProfiles.byId(id)?.nextFreeSlot(now, booked);

  /// The card of the place, seen from [now], with what [booked] takes from
  /// the agenda.
  PlaceSummary summary(
    DateTime now, {
    required bool isFavorite,
    Iterable<Appointment> booked = const [],
  }) => PlaceSummary(
    id: id,
    slug: slug,
    name: name,
    nicheNames: niches,
    distanceMeters: distanceMeters,
    latitude: latitude,
    longitude: longitude,
    coverRef: cover,
    rating: rating,
    reviewCount: reviewCount,
    nextFreeSlot: nextFreeSlot(now, booked),
    isFavorite: isFavorite,
  );
}

/// The places, types of service and searches of the demonstration (spec
/// 002, data-model.md). Never real data.
abstract final class DemoPlaces {
  /// Every demonstration place is in Paraná.
  static final EstablishmentTimeZone timeZone = EstablishmentTimeZone.saoPaulo;

  static const String city = 'Santo Antônio da Platina';

  /// Where the demonstration client is.
  static const double latitude = -23.2960;
  static const double longitude = -50.0770;

  static const String _photos = 'assets/demo';

  static const DemoPlace studioBelaFlor = DemoPlace(
    id: 'place-studio-bela-flor',
    slug: 'studio-bela-flor',
    name: 'Studio Bela Flor',
    niches: ['Cabelo', 'Unhas', 'Sobrancelhas'],
    services: [
      'Manicure em gel',
      'Esmaltação em gel',
      'Pedicure',
      'Escova modelada',
      'Corte',
      'Design de sobrancelhas',
    ],
    distanceMeters: 450,
    latitude: -23.2930,
    longitude: -50.0795,
    cover: '$_photos/lugar-studio-bela-flor.jpg',
    rating: 4.9,
    reviewCount: 128,
    fromPrice: Money.fromReais(45),
    wheelchairAccessible: true,
  );

  static const DemoPlace espacoDalia = DemoPlace(
    id: 'place-espaco-dalia',
    slug: 'espaco-dalia',
    name: 'Espaço Dália',
    niches: ['Unhas', 'Estética', 'Massagem'],
    services: [
      'Manicure em gel',
      'Pedicure',
      'Estética facial',
      'Limpeza de pele',
      'Massagem relaxante',
      'Escova modelada',
    ],
    distanceMeters: 1200,
    latitude: -23.2905,
    longitude: -50.0690,
    cover: '$_photos/lugar-espaco-dalia.jpg',
    rating: 4.8,
    reviewCount: 86,
    fromPrice: Money.fromReais(60),
    homeService: true,
    favorite: true,
  );

  static const DemoPlace atelieIris = DemoPlace(
    id: 'place-atelie-iris',
    slug: 'atelie-iris',
    name: 'Ateliê Íris',
    niches: ['Cílios', 'Sobrancelhas', 'Maquiagem'],
    services: [
      'Extensão de cílios',
      'Design de sobrancelhas',
      'Maquiagem social',
    ],
    distanceMeters: 2100,
    latitude: -23.2915,
    longitude: -50.0930,
    cover: '$_photos/lugar-atelie-iris.jpg',
    rating: 4.7,
    reviewCount: 54,
    fromPrice: Money.fromReais(80),
    openNow: false,
  );

  /// Nearest first.
  static const List<DemoPlace> all = [studioBelaFlor, espacoDalia, atelieIris];

  static const List<Niche> niches = [
    Niche(id: 'cabelo', name: 'Cabelo', imageRef: '$_photos/nicho-cabelo.jpg'),
    Niche(id: 'unhas', name: 'Unhas', imageRef: '$_photos/nicho-unhas.jpg'),
    Niche(
      id: 'maquiagem',
      name: 'Maquiagem',
      imageRef: '$_photos/nicho-maquiagem.jpg',
    ),
    Niche(
      id: 'sobrancelhas',
      name: 'Sobrancelhas',
      imageRef: '$_photos/nicho-sobrancelhas.jpg',
    ),
    Niche(
      id: 'estetica',
      name: 'Estética',
      imageRef: '$_photos/nicho-estetica.jpg',
    ),
    Niche(
      id: 'massagem',
      name: 'Massagem',
      imageRef: '$_photos/nicho-massagem.jpg',
    ),
  ];

  /// The services the search suggests: name and type. How many places do
  /// each comes from the places themselves, as Descobrir counts them.
  static const List<(String, String)> serviceCatalog = [
    ('Escova modelada', 'Cabelo'),
    ('Esmaltação em gel', 'Unhas'),
    ('Estética facial', 'Estética'),
    ('Manicure em gel', 'Unhas'),
    ('Pedicure', 'Unhas'),
    ('Design de sobrancelhas', 'Sobrancelhas'),
    ('Extensão de cílios', 'Cílios'),
    ('Massagem relaxante', 'Massagem'),
    ('Maquiagem social', 'Maquiagem'),
  ];

  /// The searches the demonstration client did before.
  static const List<String> recentSearches = [
    'manicure',
    'design de sobrancelhas',
  ];

  /// Searches offered when one has no free time today.
  static const List<String> alternatives = ['Pedicure', 'Esmaltação em gel'];

  static const String avatar = '$_photos/avatar-marina.jpg';
  static const String banner = '$_photos/banner-rosto.jpg';
  static const String manicurePhoto = '$_photos/servico-manicure.jpg';
  static const String blowDryPhoto = '$_photos/servico-escova.jpg';
  static const String browsPhoto = '$_photos/nicho-sobrancelhas.jpg';
}
