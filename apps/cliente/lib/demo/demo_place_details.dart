import 'dart:math' as math;

import 'package:horelia_cliente/demo/demo_availability.dart';
import 'package:horelia_cliente/demo/demo_places.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/appointment.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/place.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/professional.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/review.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/service.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/place_reviews_page.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/review_highlight.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/review_photo.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/review_reply.dart';
import 'package:horelia_core/horelia_core.dart';

/// Who attends at a demonstration place. Her next free time comes from the
/// agenda ([DemoAvailability.nextFree]), so a booked time is not offered as
/// her next one.
class DemoProfessional {
  const DemoProfessional({
    required this.id,
    required this.name,
    required this.role,
    required this.bio,
    required this.serviceIds,
    this.fullRole,
    this.photo,
    this.portfolio = const [],
  });

  final String id;
  final String name;
  final String role;
  final String? fullRole;
  final String bio;
  final String? photo;
  final List<String> serviceIds;
  final List<PortfolioItem> portfolio;

  /// The professional of [placeId], free next at [nextFreeSlot].
  Professional professional(String placeId, ZonedDateTime? nextFreeSlot) =>
      Professional(
        id: id,
        placeId: placeId,
        name: name,
        role: role,
        fullRole: fullRole,
        bio: bio,
        photoRef: photo,
        serviceIds: serviceIds,
        portfolio: portfolio,
        nextFreeSlot: nextFreeSlot,
      );
}

/// A review of a demonstration place, written [daysAgo] days before "now",
/// so the demonstration never looks old.
class DemoReview {
  const DemoReview({
    required this.id,
    required this.authorName,
    required this.rating,
    required this.text,
    required this.serviceName,
    required this.category,
    required this.daysAgo,
    this.photos = const [],
    this.reply,
    this.highlights = const [],
  });

  final String id;

  /// What she marked she liked most (spec 007).
  final List<ReviewHighlight> highlights;
  final String authorName;
  final int rating;
  final String text;
  final String serviceName;
  final String category;
  final int daysAgo;
  final List<PlacePhoto> photos;
  final String? reply;

  Review review(DateTime now) => Review(
    id: id,
    authorName: authorName,
    rating: rating,
    text: text,
    serviceName: serviceName,
    category: category,
    createdAt: now.subtract(Duration(days: daysAgo)),
    photos: photos,
    reply: reply,
  );

  /// The review as the profile of [placeName] shows it (spec 007), seen from
  /// [now], in the zone of the demonstration places.
  PublicReview publicReview(DateTime now, String placeName) {
    final at = ZonedDateTime.fromUtc(
      now.subtract(Duration(days: daysAgo)),
      DemoPlaces.timeZone,
    );
    final answer = reply;
    return PublicReview(
      id: id,
      authorName: authorName,
      publishedAt: at,
      rating: rating,
      serviceNames: [serviceName],
      highlights: highlights,
      body: text,
      photos: [
        for (final photo in photos)
          ReviewPhoto(url: photo.ref, smallUrl: photo.ref, width: 4, height: 3),
      ],
      reply: answer == null
          ? null
          : ReviewReply(
              body: answer,
              establishmentName: placeName,
              updatedAt: at.add(const Duration(days: 1)),
            ),
    );
  }
}

/// What the profile of a demonstration place shows beyond its card (spec
/// 002, data-model.md): identity, hours, services, team and reviews.
class DemoPlaceProfile {
  const DemoPlaceProfile({
    required this.summary,
    required this.identity,
    required this.photos,
    required this.about,
    required this.street,
    required this.neighborhood,
    required this.weekHours,
    required this.services,
    required this.team,
    required this.reviews,
    required this.starCounts,
    this.topHighlights = const [],
    this.whatsapp,
    this.instagram,
    this.amenities = const [],
    this.paymentMethods = const [
      PaymentMethod.pix,
      PaymentMethod.card,
      PaymentMethod.cash,
    ],
    this.freeCancelHours = 24,
    this.lateToleranceMinutes = 15,
  });

  /// The card of the same place in Início and Descobrir.
  final DemoPlace summary;
  final PlaceIdentity identity;
  final List<PlacePhoto> photos;
  final String about;
  final String street;
  final String neighborhood;
  final List<DayHours> weekHours;
  final List<Service> services;
  final List<DemoProfessional> team;

  /// The latest reviews; [starCounts] sums every review of the place.
  final List<DemoReview> reviews;

  /// How many reviews gave 5, 4, 3, 2 and 1 stars.
  final List<int> starCounts;

  /// "As clientes destacam" over every review of the place, the most
  /// marked first (spec 007): coherent with [starCounts] and [reviews].
  final List<HighlightCount> topHighlights;
  final String? whatsapp;
  final String? instagram;
  final List<Amenity> amenities;
  final List<PaymentMethod> paymentMethods;
  final int freeCancelHours;
  final int lateToleranceMinutes;

  /// The profile of the place. [reviewed] false shows it as a place nobody
  /// reviewed yet.
  Place place({required bool isFavorite, bool reviewed = true}) => Place(
    id: summary.id,
    slug: summary.slug,
    name: summary.name,
    nicheNames: summary.niches,
    identity: identity,
    photos: photos,
    distanceMeters: summary.distanceMeters,
    rating: reviewed ? summary.rating : null,
    reviewCount: reviewed ? summary.reviewCount : 0,
    about: about,
    address: PlaceAddress(
      street: street,
      neighborhood: neighborhood,
      latitude: summary.latitude,
      longitude: summary.longitude,
    ),
    weekHours: weekHours,
    timeZone: DemoPlaces.timeZone,
    whatsapp: whatsapp,
    instagram: instagram,
    amenities: amenities,
    paymentMethods: paymentMethods,
    freeCancelHours: freeCancelHours,
    lateToleranceMinutes: lateToleranceMinutes,
    isFavorite: isFavorite,
  );

  /// Who attends there, seen from [now], each free next when the agenda
  /// says, with what [booked] takes.
  List<Professional> professionals(
    DateTime now, [
    Iterable<Appointment> booked = const [],
  ]) => [for (final member in team) professionalOf(member, now, booked)];

  /// [member], free next at the first time the agenda has for the shortest
  /// of her services; with none of them here, never.
  Professional professionalOf(
    DemoProfessional member,
    DateTime now, [
    Iterable<Appointment> booked = const [],
  ]) {
    final minutes = [
      for (final service in services)
        if (member.serviceIds.contains(service.id)) service.durationMinutes,
    ];
    return member.professional(
      summary.id,
      minutes.isEmpty
          ? null
          : DemoAvailability.nextFree(
              DemoPlaces.timeZone,
              now,
              placeId: summary.id,
              professionalId: member.id,
              minutes: minutes.reduce(math.min),
              booked: booked,
            ),
    );
  }

  /// The first time anyone of the team is free, seen from [now], with what
  /// [booked] takes: the next time on the card of the place.
  ZonedDateTime? nextFreeSlot(
    DateTime now, [
    Iterable<Appointment> booked = const [],
  ]) {
    ZonedDateTime? first;
    for (final professional in professionals(now, booked)) {
      final slot = professional.nextFreeSlot;
      if (slot != null && (first == null || slot.isBefore(first))) {
        first = slot;
      }
    }
    return first;
  }

  /// The type of the first service of [appointment] here ("Unhas"), as the
  /// reviews name it; empty when it is not a service of this place.
  String nicheOf(Appointment appointment) {
    final first = appointment.serviceNames.firstOrNull;
    for (final service in services) {
      if (service.name == first) return service.category;
    }
    return '';
  }

  /// The reviews with their summary, seen from [now].
  PlaceReviews placeReviews(DateTime now) => PlaceReviews(
    average: summary.rating,
    total: summary.reviewCount,
    starCounts: starCounts,
    reviews: [for (final review in reviews) review.review(now)],
  );
}

/// Monday to Saturday from [opens] to [closes] (minutes from midnight), and
/// closed on Sunday and on the [closed] days.
List<DayHours> _week(int opens, int closes, {Set<int> closed = const {}}) => [
  for (var day = DateTime.monday; day <= DateTime.sunday; day++)
    if (day == DateTime.sunday || closed.contains(day))
      DayHours(weekday: day)
    else
      DayHours.single(weekday: day, opensAt: opens, closesAt: closes),
];

/// The profiles of the three demonstration places (CLI-20 to CLI-25, DS-02).
/// Never real data.
abstract final class DemoPlaceProfiles {
  static const String _photos = 'assets/demo';

  static final DemoPlaceProfile studioBelaFlor = DemoPlaceProfile(
    summary: DemoPlaces.studioBelaFlor,
    identity: const PlaceIdentity(
      initials: 'BF',
      accentColor: 0xFF5E7A64,
      tagline: 'Beleza com calma, do seu jeito.',
    ),
    photos: const [
      PlacePhoto(
        ref: '$_photos/capa-studio-bela-flor.jpg',
        description:
            'Studio Bela Flor por dentro: bancadas com espelhos, poltronas '
            'rosadas e plantas',
      ),
      PlacePhoto(
        ref: '$_photos/espaco-bela-flor-1.jpg',
        description:
            'Mesa de manicure com esmaltes e a placa do Studio Bela Flor',
      ),
      PlacePhoto(
        ref: '$_photos/espaco-bela-flor-2.jpg',
        description: 'Salão com espelhos iluminados e poltronas',
      ),
      PlacePhoto(
        ref: '$_photos/espaco-bela-flor-3.jpg',
        description: 'Bancada de cabelo com espelho',
      ),
    ],
    about:
        'Um salão acolhedor no centro, para cuidar do cabelo e das unhas sem '
        'pressa.',
    street: 'Rua das Flores, 120',
    neighborhood: 'Centro',
    weekHours: _week(9 * 60, 19 * 60),
    whatsapp: '5543999990101',
    instagram: 'studiobelaflor',
    amenities: const [
      Amenity.wifi,
      Amenity.coffee,
      Amenity.parking,
      Amenity.accessible,
    ],
    services: const [
      Service(
        id: 'bela-flor-escova-modelada',
        placeId: 'place-studio-bela-flor',
        category: 'Cabelo',
        name: 'Escova modelada',
        description: 'Lava, seca e modela, com o acabamento que você preferir.',
        priceMode: PriceMode.fixed,
        price: Money.fromReais(60),
        durationMinutes: 45,
        imageRef: '$_photos/servico-escova-modelada.jpg',
      ),
      Service(
        id: 'bela-flor-progressiva',
        placeId: 'place-studio-bela-flor',
        category: 'Cabelo',
        name: 'Progressiva',
        description: 'Alisa e reduz o volume. O efeito dura até 4 meses.',
        priceMode: PriceMode.from,
        price: Money.fromReais(180),
        durationMinutes: 150,
        imageRef: '$_photos/servico-progressiva.jpg',
        coverRef: '$_photos/capa-servico-progressiva.jpg',
        coverDescription:
            'Cabelo escuro, liso e brilhante depois da progressiva',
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
          ServiceOption(
            id: 'longo',
            name: 'Longo',
            durationMinutes: 180,
            price: Money.fromReais(280),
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
        preparation: 'venha com o cabelo lavado e sem creme.',
      ),
      Service(
        id: 'bela-flor-corte',
        placeId: 'place-studio-bela-flor',
        category: 'Cabelo',
        name: 'Corte',
        description: 'Corte com lavagem e finalização simples.',
        priceMode: PriceMode.fixed,
        price: Money.fromReais(70),
        durationMinutes: 60,
        imageRef: '$_photos/portfolio-ana-4.jpg',
      ),
      Service(
        id: 'bela-flor-penteado-festa',
        placeId: 'place-studio-bela-flor',
        category: 'Cabelo',
        name: 'Penteado para festa',
        description: 'Preso, meio preso ou solto, combinado com você na hora.',
        priceMode: PriceMode.fixed,
        price: Money.fromReais(150),
        durationMinutes: 90,
        imageRef: '$_photos/portfolio-ana-3.jpg',
      ),
      Service(
        id: 'bela-flor-manicure-gel',
        placeId: 'place-studio-bela-flor',
        category: 'Unhas',
        name: 'Manicure em gel',
        description: 'Cutilagem e esmaltação em gel, que dura até 3 semanas.',
        priceMode: PriceMode.fixed,
        price: Money.fromReais(85),
        durationMinutes: 75,
        imageRef: '$_photos/servico-manicure.jpg',
      ),
      Service(
        id: 'bela-flor-alongamento-gel',
        placeId: 'place-studio-bela-flor',
        category: 'Unhas',
        name: 'Alongamento em gel',
        description: 'Alongamento com molde, no formato que você escolher.',
        priceMode: PriceMode.fixed,
        price: Money.fromReais(160),
        durationMinutes: 120,
        imageRef: '$_photos/servico-alongamento.jpg',
      ),
      Service(
        id: 'bela-flor-esmaltacao-gel',
        placeId: 'place-studio-bela-flor',
        category: 'Unhas',
        name: 'Esmaltação em gel',
        description: 'Só a esmaltação em gel, sem cutilagem.',
        priceMode: PriceMode.fixed,
        price: Money.fromReais(55),
        durationMinutes: 45,
        imageRef: '$_photos/avaliacao-foto-1.jpg',
      ),
      Service(
        id: 'bela-flor-pedicure',
        placeId: 'place-studio-bela-flor',
        category: 'Unhas',
        name: 'Pedicure',
        description: 'Cutilagem, hidratação e esmaltação dos pés.',
        priceMode: PriceMode.fixed,
        price: Money.fromReais(50),
        durationMinutes: 50,
        imageRef: '$_photos/nicho-unhas.jpg',
      ),
      Service(
        id: 'bela-flor-design-sobrancelhas',
        placeId: 'place-studio-bela-flor',
        category: 'Sobrancelhas',
        name: 'Design de sobrancelhas',
        description: 'Medição do rosto e modelagem com pinça.',
        priceMode: PriceMode.fixed,
        price: Money.fromReais(45),
        durationMinutes: 30,
        imageRef: '$_photos/nicho-sobrancelhas.jpg',
      ),
    ],
    team: const [
      DemoProfessional(
        id: 'pro-ana-paula',
        name: 'Ana Paula',
        role: 'Cabeleireira · cor e cachos',
        fullRole: 'Cabeleireira · cor, mechas e cachos',
        bio:
            'Há 8 anos cuidando de cor e de cachos. Para ela, cabelo bonito '
            'é cabelo saudável.',
        photo: '$_photos/pro-ana-paula.jpg',
        serviceIds: [
          'bela-flor-escova-modelada',
          'bela-flor-progressiva',
          'bela-flor-corte',
          'bela-flor-penteado-festa',
        ],
        portfolio: [
          PortfolioItem(
            id: 'ana-1',
            imageRef: '$_photos/portfolio-ana-1.jpg',
            title: 'Mechas cor de mel',
            tag: 'Mechas',
            description: 'Cabelo castanho com mechas cor de mel',
          ),
          PortfolioItem(
            id: 'ana-2',
            imageRef: '$_photos/portfolio-ana-2.jpg',
            title: 'Cachos definidos',
            tag: 'Cachos',
            description: 'Cabelo cacheado, com os cachos definidos',
          ),
          PortfolioItem(
            id: 'ana-3',
            imageRef: '$_photos/portfolio-ana-3.jpg',
            largeImageRef: '$_photos/portfolio-ana-3-grande.jpg',
            title: 'Penteado meio preso',
            tag: 'Penteado',
            description:
                'Penteado meio preso, com ondas e flores, visto de costas',
            serviceId: 'bela-flor-penteado-festa',
          ),
          PortfolioItem(
            id: 'ana-4',
            imageRef: '$_photos/portfolio-ana-4.jpg',
            title: 'Corte chanel',
            tag: 'Corte',
            description: 'Corte chanel, liso e escuro',
            serviceId: 'bela-flor-corte',
          ),
          PortfolioItem(
            id: 'ana-5',
            imageRef: '$_photos/portfolio-ana-5.jpg',
            title: 'Mechas loiras',
            tag: 'Mechas',
            description: 'Cabelo longo com mechas loiras',
          ),
          PortfolioItem(
            id: 'ana-6',
            imageRef: '$_photos/portfolio-ana-6.jpg',
            title: 'Corte em camadas',
            tag: 'Corte',
            description: 'Corte em camadas, na altura dos ombros',
            serviceId: 'bela-flor-corte',
          ),
        ],
      ),
      DemoProfessional(
        id: 'pro-bianca',
        name: 'Bianca',
        role: 'Manicure · unhas em gel',
        bio:
            'Caprichosa com cutícula e com acabamento. Gosta de unha que '
            'dura e de cor que combina com a cliente.',
        photo: '$_photos/pro-bianca.jpg',
        serviceIds: [
          'bela-flor-manicure-gel',
          'bela-flor-alongamento-gel',
          'bela-flor-esmaltacao-gel',
          'bela-flor-pedicure',
        ],
        portfolio: [
          PortfolioItem(
            id: 'bianca-1',
            imageRef: '$_photos/servico-manicure.jpg',
            title: 'Manicure em gel',
            tag: 'Gel',
            description: 'Mãos na mesa da manicure, com esmalte rosado',
            serviceId: 'bela-flor-manicure-gel',
          ),
          PortfolioItem(
            id: 'bianca-2',
            imageRef: '$_photos/avaliacao-foto-1.jpg',
            title: 'Esmaltação rosada',
            tag: 'Gel',
            description: 'Unhas em gel rosadas',
            serviceId: 'bela-flor-esmaltacao-gel',
          ),
          PortfolioItem(
            id: 'bianca-3',
            imageRef: '$_photos/avaliacao-foto-2.jpg',
            title: 'Unhas curtas e delicadas',
            tag: 'Gel',
            description: 'Detalhe de unhas curtas com esmalte claro',
          ),
          PortfolioItem(
            id: 'bianca-4',
            imageRef: '$_photos/servico-alongamento.jpg',
            title: 'Alongamento em gel',
            tag: 'Alongamento',
            description: 'Mãos com unhas alongadas em gel',
            serviceId: 'bela-flor-alongamento-gel',
          ),
          PortfolioItem(
            id: 'bianca-5',
            imageRef: '$_photos/nicho-unhas.jpg',
            title: 'Francesinha',
            tag: 'Gel',
            description: 'Unhas com francesinha',
          ),
        ],
      ),
      DemoProfessional(
        id: 'pro-carol',
        name: 'Carol',
        role: 'Designer de sobrancelhas',
        bio:
            'Desenha a sobrancelha para o seu rosto, sem pressa e sem '
            'exagero.',
        photo: '$_photos/pro-carol.jpg',
        serviceIds: ['bela-flor-design-sobrancelhas'],
      ),
    ],
    starCounts: const [110, 13, 4, 1, 0],
    topHighlights: const [
      HighlightCount(highlight: ReviewHighlight.service, count: 52),
      HighlightCount(highlight: ReviewHighlight.result, count: 47),
      HighlightCount(highlight: ReviewHighlight.punctuality, count: 31),
    ],
    reviews: const [
      DemoReview(
        id: 'bela-flor-review-1',
        highlights: [ReviewHighlight.service, ReviewHighlight.result],
        authorName: 'Juliana M.',
        rating: 5,
        text:
            'A Bianca é muito caprichosa. O esmalte durou três semanas sem '
            'lascar.',
        serviceName: 'Manicure em gel',
        category: 'Unhas',
        daysAgo: 18,
        photos: [
          PlacePhoto(
            ref: '$_photos/avaliacao-foto-1.jpg',
            description: 'Foto da cliente: unhas em gel rosadas',
          ),
          PlacePhoto(
            ref: '$_photos/avaliacao-foto-2.jpg',
            description: 'Foto da cliente: detalhe das unhas',
          ),
        ],
        reply: 'Obrigada pelo carinho, Juliana! Esperamos você de novo.',
      ),
      DemoReview(
        id: 'bela-flor-review-2',
        highlights: [ReviewHighlight.result],
        authorName: 'Camila T.',
        rating: 4,
        text: 'Resultado ótimo, só com um pequeno atraso.',
        serviceName: 'Progressiva',
        category: 'Cabelo',
        daysAgo: 32,
      ),
      DemoReview(
        id: 'bela-flor-review-3',
        highlights: [ReviewHighlight.service, ReviewHighlight.result],
        authorName: 'Renata S.',
        rating: 5,
        text:
            'Saí com o cabelo leve e a escova durou a semana toda. A Ana '
            'Paula ouve o que a gente pede.',
        serviceName: 'Escova modelada',
        category: 'Cabelo',
        daysAgo: 41,
      ),
      DemoReview(
        id: 'bela-flor-review-4',
        highlights: [ReviewHighlight.ambience, ReviewHighlight.punctuality],
        authorName: 'Patrícia L.',
        rating: 5,
        text: 'Ambiente calmo e atendimento no horário. Voltarei.',
        serviceName: 'Design de sobrancelhas',
        category: 'Sobrancelhas',
        daysAgo: 55,
        reply: 'Que bom, Patrícia. Até a próxima!',
      ),
    ],
  );

  static final DemoPlaceProfile espacoDalia = DemoPlaceProfile(
    summary: DemoPlaces.espacoDalia,
    identity: const PlaceIdentity(
      initials: 'ED',
      accentColor: 0xFFA4573F,
      tagline: 'Um respiro no meio do dia.',
    ),
    photos: const [
      PlacePhoto(
        ref: '$_photos/lugar-espaco-dalia.jpg',
        description:
            'Espaço Dália por dentro: maca, luminária e prateleiras de '
            'madeira',
      ),
      PlacePhoto(
        ref: '$_photos/nicho-estetica.jpg',
        description: 'Cliente recebendo um cuidado de pele',
      ),
      PlacePhoto(
        ref: '$_photos/nicho-massagem.jpg',
        description: 'Sala de massagem com toalhas e velas',
      ),
    ],
    about:
        'Estética, unhas e massagem num espaço tranquilo, com atendimento '
        'também em casa.',
    street: 'Avenida Rui Barbosa, 845',
    neighborhood: 'Jardim Europa',
    weekHours: _week(10 * 60, 20 * 60),
    whatsapp: '5543999990202',
    instagram: 'espacodalia',
    amenities: const [Amenity.wifi, Amenity.coffee],
    freeCancelHours: 12,
    lateToleranceMinutes: 10,
    services: const [
      Service(
        id: 'dalia-manicure-gel',
        placeId: 'place-espaco-dalia',
        category: 'Unhas',
        name: 'Manicure em gel',
        description: 'Cutilagem e esmaltação em gel.',
        priceMode: PriceMode.fixed,
        price: Money.fromReais(80),
        durationMinutes: 70,
        imageRef: '$_photos/servico-manicure.jpg',
      ),
      Service(
        id: 'dalia-pedicure',
        placeId: 'place-espaco-dalia',
        category: 'Unhas',
        name: 'Pedicure',
        description: 'Cutilagem, hidratação e esmaltação dos pés.',
        priceMode: PriceMode.fixed,
        price: Money.fromReais(60),
        durationMinutes: 50,
        imageRef: '$_photos/nicho-unhas.jpg',
      ),
      Service(
        id: 'dalia-estetica-facial',
        placeId: 'place-espaco-dalia',
        category: 'Estética',
        name: 'Estética facial',
        description: 'Higienização leve, máscara e massagem no rosto.',
        priceMode: PriceMode.fixed,
        price: Money.fromReais(120),
        durationMinutes: 60,
        imageRef: '$_photos/nicho-estetica.jpg',
      ),
      Service(
        id: 'dalia-limpeza-pele',
        placeId: 'place-espaco-dalia',
        category: 'Estética',
        name: 'Limpeza de pele',
        description: 'Limpeza profunda com extração, feita com calma.',
        priceMode: PriceMode.from,
        price: Money.fromReais(150),
        durationMinutes: 90,
        imageRef: '$_photos/banner-rosto.jpg',
        preparation: 'venha sem maquiagem.',
      ),
      Service(
        id: 'dalia-massagem-relaxante',
        placeId: 'place-espaco-dalia',
        category: 'Massagem',
        name: 'Massagem relaxante',
        description: 'Uma hora de massagem com óleo morno.',
        priceMode: PriceMode.fixed,
        price: Money.fromReais(130),
        durationMinutes: 60,
        imageRef: '$_photos/nicho-massagem.jpg',
      ),
      Service(
        id: 'dalia-escova-modelada',
        placeId: 'place-espaco-dalia',
        category: 'Cabelo',
        name: 'Escova modelada',
        description: 'Lava, seca e modela.',
        priceMode: PriceMode.fixed,
        price: Money.fromReais(65),
        durationMinutes: 45,
        imageRef: '$_photos/servico-escova.jpg',
      ),
    ],
    team: const [
      DemoProfessional(
        id: 'pro-juliana',
        name: 'Juliana',
        role: 'Esteticista · limpeza de pele',
        bio:
            'Cuida de pele há 10 anos e explica cada passo antes de '
            'começar.',
        photo: '$_photos/pro-juliana.jpg',
        serviceIds: [
          'dalia-estetica-facial',
          'dalia-limpeza-pele',
          'dalia-massagem-relaxante',
        ],
      ),
      DemoProfessional(
        id: 'pro-carla',
        name: 'Carla',
        role: 'Manicure e escovista',
        bio: 'Atende no espaço e em casa, sempre com hora marcada.',
        photo: '$_photos/pro-carla.jpg',
        serviceIds: [
          'dalia-manicure-gel',
          'dalia-pedicure',
          'dalia-escova-modelada',
        ],
      ),
    ],
    starCounts: const [72, 10, 3, 1, 0],
    topHighlights: const [
      HighlightCount(highlight: ReviewHighlight.service, count: 38),
      HighlightCount(highlight: ReviewHighlight.ambience, count: 29),
      HighlightCount(highlight: ReviewHighlight.result, count: 26),
    ],
    reviews: const [
      DemoReview(
        id: 'dalia-review-1',
        highlights: [ReviewHighlight.result, ReviewHighlight.service],
        authorName: 'Fernanda R.',
        rating: 5,
        text:
            'A limpeza de pele foi cuidadosa e a Juliana explicou tudo. '
            'Saí com o rosto descansado.',
        serviceName: 'Limpeza de pele',
        category: 'Estética',
        daysAgo: 6,
        reply: 'Obrigada, Fernanda! Sua pele agradece.',
      ),
      DemoReview(
        id: 'dalia-review-2',
        highlights: [ReviewHighlight.service, ReviewHighlight.ambience],
        authorName: 'Bruna A.',
        rating: 5,
        text: 'A massagem vale cada minuto.',
        serviceName: 'Massagem relaxante',
        category: 'Massagem',
        daysAgo: 20,
      ),
      DemoReview(
        id: 'dalia-review-3',
        highlights: [ReviewHighlight.result],
        authorName: 'Lívia C.',
        rating: 4,
        text: 'Gostei da manicure. O estacionamento na rua é difícil.',
        serviceName: 'Manicure em gel',
        category: 'Unhas',
        daysAgo: 37,
      ),
    ],
  );

  static final DemoPlaceProfile atelieIris = DemoPlaceProfile(
    summary: DemoPlaces.atelieIris,
    identity: const PlaceIdentity(
      initials: 'AÍ',
      accentColor: 0xFF2F5D73,
      tagline: 'Seu olhar, sua assinatura.',
    ),
    photos: const [
      PlacePhoto(
        ref: '$_photos/lugar-atelie-iris.jpg',
        description: 'Ateliê Íris por dentro: maca clara, cortina e plantas',
      ),
      PlacePhoto(
        ref: '$_photos/nicho-sobrancelhas.jpg',
        description: 'Sobrancelha sendo desenhada',
      ),
      PlacePhoto(
        ref: '$_photos/nicho-maquiagem.jpg',
        description: 'Maquiagem sendo aplicada com pincel',
      ),
    ],
    about:
        'Um ateliê só para o olhar: cílios, sobrancelhas e maquiagem com '
        'hora marcada.',
    street: 'Rua Sete de Setembro, 58',
    neighborhood: 'Vila Claro',
    // Opens after lunch, from Tuesday to Saturday.
    weekHours: _week(13 * 60, 20 * 60, closed: const {DateTime.monday}),
    whatsapp: '5543999990303',
    instagram: 'atelie.iris',
    amenities: const [Amenity.wifi, Amenity.parking],
    freeCancelHours: 48,
    services: const [
      Service(
        id: 'iris-extensao-cilios',
        placeId: 'place-atelie-iris',
        category: 'Cílios',
        name: 'Extensão de cílios',
        description: 'Fio a fio ou volume, do natural ao marcante.',
        priceMode: PriceMode.from,
        price: Money.fromReais(180),
        durationMinutes: 120,
        imageRef: '$_photos/banner-rosto.jpg',
        optionsTitle: 'Escolha o efeito',
        options: [
          ServiceOption(
            id: 'fio-a-fio',
            name: 'Fio a fio',
            durationMinutes: 120,
            price: Money.fromReais(180),
          ),
          ServiceOption(
            id: 'volume',
            name: 'Volume',
            durationMinutes: 150,
            price: Money.fromReais(230),
          ),
        ],
        preparation: 'venha sem rímel e sem lente de contato.',
      ),
      Service(
        id: 'iris-manutencao-cilios',
        placeId: 'place-atelie-iris',
        category: 'Cílios',
        name: 'Manutenção de cílios',
        description: 'Reposição dos fios, indicada a cada 21 dias.',
        priceMode: PriceMode.fixed,
        price: Money.fromReais(95),
        durationMinutes: 60,
        imageRef: '$_photos/banner-rosto.jpg',
      ),
      Service(
        id: 'iris-design-sobrancelhas',
        placeId: 'place-atelie-iris',
        category: 'Sobrancelhas',
        name: 'Design de sobrancelhas',
        description: 'Medição do rosto e modelagem com pinça e linha.',
        priceMode: PriceMode.fixed,
        price: Money.fromReais(80),
        durationMinutes: 40,
        imageRef: '$_photos/nicho-sobrancelhas.jpg',
      ),
      Service(
        id: 'iris-maquiagem-social',
        placeId: 'place-atelie-iris',
        category: 'Maquiagem',
        name: 'Maquiagem social',
        description: 'Para festas e eventos, com a pele preparada antes.',
        priceMode: PriceMode.fixed,
        price: Money.fromReais(150),
        durationMinutes: 60,
        imageRef: '$_photos/nicho-maquiagem.jpg',
      ),
    ],
    team: const [
      // No photo yet: her initials show instead.
      DemoProfessional(
        id: 'pro-iris',
        name: 'Íris Nogueira',
        role: 'Lash designer e maquiadora',
        bio:
            'Abriu o ateliê para atender uma cliente por vez, com calma e '
            'atenção aos detalhes.',
        serviceIds: [
          'iris-extensao-cilios',
          'iris-manutencao-cilios',
          'iris-design-sobrancelhas',
          'iris-maquiagem-social',
        ],
      ),
    ],
    starCounts: const [41, 10, 2, 1, 0],
    topHighlights: const [
      HighlightCount(highlight: ReviewHighlight.result, count: 30),
      HighlightCount(highlight: ReviewHighlight.service, count: 17),
      HighlightCount(highlight: ReviewHighlight.punctuality, count: 9),
    ],
    reviews: const [
      DemoReview(
        id: 'iris-review-1',
        highlights: [ReviewHighlight.result, ReviewHighlight.service],
        authorName: 'Marcela D.',
        rating: 5,
        text: 'Os cílios ficaram naturais, do jeito que eu pedi.',
        serviceName: 'Extensão de cílios',
        category: 'Cílios',
        daysAgo: 9,
      ),
      DemoReview(
        id: 'iris-review-2',
        highlights: [ReviewHighlight.result],
        authorName: 'Aline P.',
        rating: 4,
        text: 'Sobrancelha linda. Só abre à tarde, então é bom marcar antes.',
        serviceName: 'Design de sobrancelhas',
        category: 'Sobrancelhas',
        daysAgo: 27,
        reply: 'Obrigada, Aline! De manhã a agenda é só para noivas.',
      ),
    ],
  );

  /// In the order of the cards of Descobrir.
  static final List<DemoPlaceProfile> all = [
    studioBelaFlor,
    espacoDalia,
    atelieIris,
  ];

  /// The profile at `/places/<slug>`, or null.
  static DemoPlaceProfile? bySlug(String slug) {
    for (final profile in all) {
      if (profile.summary.slug == slug) return profile;
    }
    return null;
  }

  /// The profile of the place with [id], or null.
  static DemoPlaceProfile? byId(String id) {
    for (final profile in all) {
      if (profile.summary.id == id) return profile;
    }
    return null;
  }
}
