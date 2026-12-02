import 'package:horelia_cliente/features/discover/domain/entities/search_results.dart';
import 'package:horelia_cliente/features/establishment/data/models/public_catalog_models.dart';
import 'package:horelia_cliente/features/establishment/data/services/public_catalog_service.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/niche.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/place.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/place_summary.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/professional.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/service.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations.dart';
import 'package:horelia_core/horelia_core.dart';

/// Turns the answers of the public reads (spec 004,
/// contracts/public-read.md) into the entities of the screens (contracts/
/// app.md, "O que muda nas entidades"). It writes the screen-reader text of
/// a photo the salon did not describe (FR-033), from the pt-BR ARB.
class PublicCatalogMapper {
  const PublicCatalogMapper({required this.mediaUrl, required this.l10n});

  final MediaUrl mediaUrl;
  final AppLocalizations l10n;

  /// What a missing picture points to; the screens draw the neutral surface
  /// of the design system in its place (`imageFromRef`, FR-012). A missing
  /// logo or professional photo is null instead: the initials show (DS-02).
  static const String noImage = '';

  /// The color of a salon that chose none: the plum of Horélia (DS-02).
  static const int defaultAccent = 0xFF6B3B52;

  String _url(String? path) =>
      path == null || path.isEmpty ? noImage : mediaUrl(path);

  /// The small version, or the large one when it has none.
  String _small(PhotoDto photo) => _url(photo.smallPath ?? photo.path);

  // --- Niches and suggestions ------------------------------------------

  /// A niche of Horélia, by its code (US-029).
  Niche niche(NicheDto dto) =>
      Niche(id: dto.code, name: dto.name, imageRef: _url(dto.imagePath));

  /// A type of service suggested while typing (CLI-14): its name is the
  /// name of the type.
  ServiceSuggestion suggestion(SuggestedTypeDto dto) => ServiceSuggestion(
    name: dto.name,
    nicheName: dto.nicheName,
    placeCount: dto.placeCount,
  );

  // --- Places -----------------------------------------------------------

  /// The rating of [dto] (spec 007, FR-026): only from 3 reviews on the
  /// air, as the database answers it; a rating with fewer is not shown.
  static double? rating(PublicPlaceDto dto) =>
      dto.reviewCount >= minimumReviewsForRating ? dto.rating : null;

  /// From how many reviews on the air a place shows its rating (answer 5).
  static const int minimumReviewsForRating = 3;

  /// The card of a place (Início, Descobrir, Favoritos).
  PlaceSummary summary(PublicPlaceDto dto, {bool isFavorite = false}) =>
      PlaceSummary(
        id: dto.id,
        slug: dto.slug,
        name: dto.name,
        nicheNames: dto.nicheNames,
        latitude: dto.latitude,
        longitude: dto.longitude,
        coverRef: dto.cover == null ? noImage : _small(dto.cover!),
        reviewCount: dto.reviewCount,
        rating: rating(dto),
        distanceMeters: dto.distanceMeters,
        isFavorite: isFavorite,
        nextFreeSlot: nextFreeSlot(dto.nextFreeSlot, dto.timezone),
      );

  /// The profile of a place (CLI-20 to CLI-25).
  Place place(PublicPlaceDto dto, {bool isFavorite = false}) {
    final photos = dto.photos;
    return Place(
      id: dto.id,
      slug: dto.slug,
      name: dto.name,
      nicheNames: dto.nicheNames,
      identity: PlaceIdentity(
        initials: dto.initials ?? initialsOf(dto.name),
        accentColor: parseAccentColor(dto.accentColor),
        tagline: _text(dto.tagline),
        logoRef: dto.logo == null ? null : _small(dto.logo!),
      ),
      photos: [
        for (final (index, photo) in photos.indexed)
          PlacePhoto(
            ref: _url(photo.path),
            description:
                _text(photo.description) ??
                l10n.photoAutoPlace(index + 1, photos.length, dto.name),
          ),
      ],
      reviewCount: dto.reviewCount,
      rating: rating(dto),
      about: _text(dto.description) ?? '',
      address: PlaceAddress(
        neighborhood: _text(dto.district) ?? _text(dto.city) ?? '',
        city: _text(dto.city),
        latitude: dto.latitude,
        longitude: dto.longitude,
        street: _street(dto),
      ),
      weekHours: [
        for (final day in dto.weekHours)
          DayHours(
            weekday: day.weekday,
            ranges: [
              for (final range in day.ranges)
                OpenRange(start: range.startMinute, end: range.endMinute),
            ],
          ),
      ],
      timeZone: _zone(dto.timezone),
      distanceMeters: dto.distanceMeters,
      whatsapp: _digits(dto.whatsappE164),
      instagram: _text(dto.instagramHandle)?.replaceFirst('@', ''),
      amenities: [
        for (final code in dto.amenities)
          ?Amenity.values.where((value) => value.code == code).firstOrNull,
      ],
      paymentMethods: _known(PaymentMethod.values, dto.paymentMethods),
      freeCancelHours: dto.freeCancelHours,
      lateToleranceMinutes: dto.lateToleranceMinutes,
      acceptsNoPreference: dto.acceptsNoPreference,
      closedDays: [for (final day in dto.closedDays) ?_day(day)],
      goesToClient: dto.goesToClient,
      hasServices: dto.hasVisibleServices,
      isFavorite: isFavorite,
    );
  }

  /// `#B63B64` as `0xFFB63B64`; the plum of Horélia when there is none or
  /// it does not read.
  static int parseAccentColor(String? hex) {
    final digits = hex?.trim().replaceFirst('#', '');
    if (digits == null || digits.length != 6) return defaultAccent;
    final value = int.tryParse(digits, radix: 16);
    return value == null ? defaultAccent : 0xFF000000 | value;
  }

  /// "Rua das Flores, 120, sala 2"; null for who only goes to the client
  /// (FR-047), whose street never comes.
  static String? _street(PublicPlaceDto dto) {
    final street = _text(dto.street);
    if (street == null) return null;
    return [
      street,
      ?_text(dto.streetNumber),
      ?_text(dto.addressComplement),
    ].join(', ');
  }

  /// The values of [codes] the app knows, in their order; a new code of the
  /// database is left out until the app learns it.
  static List<T> _known<T extends Enum>(List<T> values, List<String> codes) => [
    for (final code in codes)
      ?values.where((value) => value.name == code).firstOrNull,
  ];

  /// The zone of the place, where every agenda rule is read: a profile
  /// without one, or with one the app does not know, breaks the contract
  /// (never a guessed zone).
  static EstablishmentTimeZone _zone(String? name) =>
      switch (EstablishmentTimeZone.parse(name ?? '')) {
        Success(:final value) => value,
        Failure() => throw FormatException('unknown time zone $name'),
      };

  /// `2026-12-24` as that date at midnight UTC; null when it is not one.
  static DateTime? _day(String text) {
    final parts = text.split('-');
    if (parts.length != 3) return null;
    final numbers = [for (final part in parts) int.tryParse(part)];
    if (numbers.contains(null)) return null;
    return DateTime.utc(numbers[0]!, numbers[1]!, numbers[2]!);
  }

  static String? _digits(String? phone) {
    final digits = phone?.replaceAll(RegExp(r'\D'), '');
    return digits == null || digits.isEmpty ? null : digits;
  }

  static String? _text(String? value) {
    final text = value?.trim();
    return text == null || text.isEmpty ? null : text;
  }

  // --- Services ---------------------------------------------------------

  /// A visible service. Without a photo it takes the image of its niche
  /// (FR-012); with options, the price is the lowest and the mode tells
  /// whether they differ (FR-006, computed by the database).
  Service service(PublicServiceDto dto) {
    final photo = dto.photo;
    return Service(
      id: dto.id,
      placeId: dto.establishmentId,
      category: dto.nicheName,
      name: dto.name,
      description: _text(dto.description) ?? '',
      priceMode: switch (dto.priceMode) {
        'from' => PriceMode.from,
        'on_evaluation' => PriceMode.onRequest,
        _ => PriceMode.fixed,
      },
      price: Money.fromCents(dto.priceCents ?? 0),
      durationMinutes: dto.durationMinutes,
      imageRef: photo == null ? _url(dto.nicheImagePath) : _small(photo),
      coverRef: photo == null ? null : _url(photo.path),
      coverDescription: photo == null
          ? null
          : _text(photo.description) ?? l10n.photoAutoService(dto.name),
      optionsTitle: dto.variants.isEmpty ? null : _text(dto.optionsTitle),
      options: [
        for (final option in dto.variants)
          ServiceOption(
            id: option.id,
            name: option.name,
            durationMinutes: option.durationMinutes,
            price: Money.fromCents(option.priceCents),
          ),
      ],
      addOns: [
        for (final addOn in dto.addons)
          ServiceAddOn(
            id: addOn.id,
            name: addOn.name,
            durationMinutes: addOn.durationMinutes,
            price: Money.fromCents(addOn.priceCents),
          ),
      ],
      preparation: _text(dto.preparationNote),
    );
  }

  /// The next free time of the agenda (spec 005, R19), read in the zone the
  /// answer brings next to it. A time without its offset, or without a zone
  /// the app knows, breaks the contract and is no time: a guessed zone would
  /// show another hour.
  static ZonedDateTime? nextFreeSlot(String? value, String? timezone) {
    final instant = DateTime.tryParse(value ?? '');
    if (instant == null || !instant.isUtc || timezone == null) return null;
    return switch (EstablishmentTimeZone.parse(timezone)) {
      Success(:final value) => ZonedDateTime.fromUtc(instant, value),
      Failure() => null,
    };
  }

  // --- Team -------------------------------------------------------------

  /// A visible professional. What she left empty stays empty, and the
  /// screens hide it.
  Professional professional(PublicStaffDto dto) {
    final name = dto.displayName;
    return Professional(
      id: dto.id,
      placeId: dto.establishmentId,
      name: name,
      role: _text(dto.roleShort) ?? '',
      bio: _text(dto.bio) ?? '',
      serviceIds: dto.serviceIds,
      fullRole: _text(dto.roleLong),
      photoRef: dto.photo == null ? null : _small(dto.photo!),
      nextFreeSlot: nextFreeSlot(dto.nextFreeSlot, dto.timezone),
      portfolio: [
        for (final item in dto.portfolio)
          PortfolioItem(
            id: item.id,
            imageRef: _url(item.smallPath ?? item.path),
            largeImageRef: _url(item.path),
            title: item.title,
            tag: _text(item.tag),
            description:
                _text(item.description) ??
                l10n.photoAutoPortfolio(item.title, name),
            serviceId: item.serviceId,
          ),
      ],
    );
  }
}
