import 'package:horelia_cliente/features/appointments/domain/entities/appointment_summary.dart';
import 'package:horelia_cliente/features/discover/domain/entities/search_results.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/niche.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/place_summary.dart';
import 'package:horelia_cliente/features/home/domain/entities/home_feed.dart';
import 'package:horelia_core/horelia_core.dart';

/// Data for the tests of Início and Descobrir, independent of the
/// demonstration data. "Now" is 10:00 of Friday, 20/11/2026, in São Paulo.
final Clock fixedClock = FixedClock(DateTime.utc(2026, 11, 20, 13));

final ZonedDateTime _today1630 = ZonedDateTime.local(
  EstablishmentTimeZone.saoPaulo,
  2026,
  11,
  20,
  16,
  30,
);

final PlaceSummary studio = PlaceSummary(
  id: 'studio',
  slug: 'studio-bela-flor',
  name: 'Studio Bela Flor',
  nicheNames: const ['Cabelo', 'Unhas'],
  distanceMeters: 450,
  latitude: -23.293,
  longitude: -50.0795,
  coverRef: 'assets/demo/lugar-studio-bela-flor.jpg',
  rating: 4.9,
  reviewCount: 128,
  nextFreeSlot: _today1630,
);

final PlaceSummary dalia = PlaceSummary(
  id: 'dalia',
  slug: 'espaco-dalia',
  name: 'Espaço Dália',
  nicheNames: const ['Unhas', 'Estética'],
  distanceMeters: 1200,
  latitude: -23.2905,
  longitude: -50.069,
  coverRef: 'assets/demo/lugar-espaco-dalia.jpg',
  rating: 4.8,
  reviewCount: 86,
  nextFreeSlot: _today1630.add(const Duration(minutes: 45)),
  isFavorite: true,
);

const List<Niche> niches = [
  Niche(id: 'cabelo', name: 'Cabelo', imageRef: 'assets/demo/nicho-cabelo.jpg'),
  Niche(id: 'unhas', name: 'Unhas', imageRef: 'assets/demo/nicho-unhas.jpg'),
];

/// Início of a guest.
final HomeFeed guestFeed = HomeFeed(niches: niches, nearby: [studio, dalia]);

/// Início of a client with an account.
final HomeFeed accountFeed = HomeFeed(
  niches: niches,
  nearby: [studio, dalia],
  firstName: 'Marina',
  avatarRef: 'assets/demo/avatar-marina.jpg',
  unreadNotifications: 2,
  nextAppointment: AppointmentSummary(
    id: 'a1',
    serviceName: 'Manicure em gel',
    start: _today1630.add(const Duration(minutes: -30)),
    placeName: 'Studio Bela Flor',
    professionalName: 'Bianca',
    status: AppointmentStatus.confirmed,
    imageRef: 'assets/demo/servico-manicure.jpg',
  ),
  bookAgain: const [
    RebookSuggestion(
      serviceName: 'Escova modelada',
      placeName: 'Espaço Dália',
      placeSlug: 'espaco-dalia',
      imageRef: 'assets/demo/servico-escova.jpg',
    ),
  ],
  reminder: const CareReminder(
    title: 'Seus cílios estão no 18º dia',
    message: 'O Ateliê Íris indica a manutenção a cada 21 dias.',
    placeSlug: 'atelie-iris',
  ),
);

/// Two places found in the city.
final SearchResults twoPlaces = SearchResults(
  places: [studio, dalia],
  total: 2,
  cityName: 'Santo Antônio da Platina',
  latitude: -23.296,
  longitude: -50.077,
);

/// Nothing found, with other searches to try.
const SearchResults noPlaces = SearchResults(
  places: [],
  total: 0,
  cityName: 'Santo Antônio da Platina',
  latitude: -23.296,
  longitude: -50.077,
  alternatives: ['Pedicure'],
);
