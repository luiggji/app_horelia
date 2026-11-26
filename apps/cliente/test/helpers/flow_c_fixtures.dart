import 'package:horelia_cliente/features/establishment/domain/entities/place.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/professional.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/review.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/service.dart';
import 'package:horelia_core/horelia_core.dart';

/// Data for the tests of the profile of a place, independent of the
/// demonstration data. "Now" is 10:00 of Friday, 20/11/2026, in São Paulo.
final Clock placeClock = FixedClock(DateTime.utc(2026, 11, 20, 13));

final ZonedDateTime _today15 = ZonedDateTime.local(
  EstablishmentTimeZone.saoPaulo,
  2026,
  11,
  20,
  15,
);

/// Monday to Saturday from 09:00 to 19:00, closed on Sunday.
final List<DayHours> weekHours = [
  for (var day = DateTime.monday; day <= DateTime.saturday; day++)
    DayHours.single(weekday: day, opensAt: 9 * 60, closesAt: 19 * 60),
  const DayHours(weekday: DateTime.sunday),
];

final Place belaFlor = Place(
  id: 'studio',
  slug: 'studio-bela-flor',
  name: 'Studio Bela Flor',
  nicheNames: const ['Cabelo', 'Unhas'],
  identity: const PlaceIdentity(
    initials: 'BF',
    accentColor: 0xFF5E7A64,
    tagline: 'Beleza com calma, do seu jeito.',
  ),
  photos: const [
    PlacePhoto(
      ref: 'assets/demo/capa-studio-bela-flor.jpg',
      description: 'O salão por dentro',
    ),
    PlacePhoto(
      ref: 'assets/demo/espaco-bela-flor-1.jpg',
      description: 'Mesa de manicure',
    ),
  ],
  distanceMeters: 450,
  rating: 4.9,
  reviewCount: 128,
  about: 'Um salão acolhedor no centro.',
  address: const PlaceAddress(
    street: 'Rua das Flores, 120',
    neighborhood: 'Centro',
    latitude: -23.293,
    longitude: -50.0795,
  ),
  weekHours: weekHours,
  timeZone: EstablishmentTimeZone.saoPaulo,
  whatsapp: '5543999990101',
  instagram: 'studiobelaflor',
  amenities: const [Amenity.wifi, Amenity.accessible],
  paymentMethods: const [
    PaymentMethod.pix,
    PaymentMethod.card,
    PaymentMethod.cash,
  ],
  freeCancelHours: 24,
  lateToleranceMinutes: 15,
);

const Service escova = Service(
  id: 'escova',
  placeId: 'studio',
  category: 'Cabelo',
  name: 'Escova modelada',
  description: 'Lava, seca e modela.',
  priceMode: PriceMode.fixed,
  price: Money.fromReais(60),
  durationMinutes: 45,
  imageRef: 'assets/demo/servico-escova-modelada.jpg',
);

const Service progressiva = Service(
  id: 'progressiva',
  placeId: 'studio',
  category: 'Cabelo',
  name: 'Progressiva',
  description: 'Alisa e reduz o volume.',
  priceMode: PriceMode.from,
  price: Money.fromReais(180),
  durationMinutes: 150,
  imageRef: 'assets/demo/servico-progressiva.jpg',
  coverRef: 'assets/demo/capa-servico-progressiva.jpg',
  coverDescription: 'Cabelo liso e brilhante',
  optionsTitle: 'Escolha o comprimento',
  options: [
    ServiceOption(
      id: 'curto',
      name: 'Curto',
      durationMinutes: 120,
      price: Money.fromReais(180),
    ),
    ServiceOption(
      id: 'medio',
      name: 'Médio',
      durationMinutes: 150,
      price: Money.fromReais(220),
    ),
  ],
  addOns: [
    ServiceAddOn(
      id: 'hidratacao',
      name: 'Hidratação',
      durationMinutes: 20,
      price: Money.fromReais(40),
    ),
  ],
  preparation: 'venha com o cabelo lavado.',
);

const Service manicure = Service(
  id: 'manicure',
  placeId: 'studio',
  category: 'Unhas',
  name: 'Manicure em gel',
  description: 'Cutilagem e esmaltação em gel.',
  priceMode: PriceMode.fixed,
  price: Money.fromReais(85),
  durationMinutes: 75,
  imageRef: 'assets/demo/servico-manicure.jpg',
);

const List<Service> studioServices = [escova, progressiva, manicure];

const PortfolioItem penteado = PortfolioItem(
  id: 'ana-1',
  imageRef: 'assets/demo/portfolio-ana-3.jpg',
  title: 'Penteado meio preso',
  tag: 'Penteado',
  serviceId: 'escova',
);

const PortfolioItem mechas = PortfolioItem(
  id: 'ana-2',
  imageRef: 'assets/demo/portfolio-ana-1.jpg',
  title: 'Mechas cor de mel',
  tag: 'Mechas',
);

final Professional anaPaula = Professional(
  id: 'ana',
  placeId: 'studio',
  name: 'Ana Paula',
  role: 'Cabeleireira · cor e cachos',
  fullRole: 'Cabeleireira · cor, mechas e cachos',
  bio: 'Há 8 anos cuidando de cor e de cachos.',
  photoRef: 'assets/demo/pro-ana-paula.jpg',
  serviceIds: const ['escova', 'progressiva'],
  portfolio: const [penteado, mechas],
  nextFreeSlot: _today15,
);

/// Without a photo and without a portfolio; free only tomorrow.
final Professional carol = Professional(
  id: 'carol',
  placeId: 'studio',
  name: 'Carol Dias',
  role: 'Designer de sobrancelhas',
  bio: 'Desenha a sobrancelha para o seu rosto.',
  serviceIds: const [],
  nextFreeSlot: _today15.plusDays(1),
);

final List<Professional> studioTeam = [anaPaula, carol];

final Review reviewWithPhoto = Review(
  id: 'r1',
  authorName: 'Juliana M.',
  rating: 5,
  text: 'A Bianca é muito caprichosa.',
  serviceName: 'Manicure em gel',
  category: 'Unhas',
  createdAt: DateTime.utc(2026, 11, 2, 15),
  photos: const [
    PlacePhoto(
      ref: 'assets/demo/avaliacao-foto-1.jpg',
      description: 'Unhas em gel rosadas',
    ),
  ],
  reply: 'Obrigada pelo carinho, Juliana!',
);

final Review reviewPlain = Review(
  id: 'r2',
  authorName: 'Camila T.',
  rating: 4,
  text: 'Resultado ótimo, só com um pequeno atraso.',
  serviceName: 'Progressiva',
  category: 'Cabelo',
  createdAt: DateTime.utc(2026, 10, 19, 15),
);

final PlaceReviews studioReviews = PlaceReviews(
  average: 4.9,
  total: 128,
  starCounts: const [110, 13, 4, 1, 0],
  reviews: [reviewWithPhoto, reviewPlain],
);
