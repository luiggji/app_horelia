import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_core/horelia_core.dart';

part 'place.freezed.dart';

/// What a salon chooses to look like (DS-02): logo, cover, one color and one
/// phrase. The color shows only in details, never on what is tapped.
@freezed
abstract class PlaceIdentity with _$PlaceIdentity {
  const factory PlaceIdentity({
    /// The letters shown while there is no logo image: "BF".
    required String initials,

    /// The color it chose, as `0xAARRGGBB`.
    required int accentColor,

    /// Its phrase: "Beleza com calma, do seu jeito."; null when it wrote
    /// none.
    String? tagline,

    /// Where its logo is: an asset path or a URL.
    String? logoRef,
  }) = _PlaceIdentity;
}

/// A photo of a place with what it shows, for screen readers.
@freezed
abstract class PlacePhoto with _$PlacePhoto {
  const factory PlacePhoto({
    /// An asset path or a URL.
    required String ref,
    required String description,
  }) = _PlacePhoto;
}

/// Where a place is.
@freezed
abstract class PlaceAddress with _$PlaceAddress {
  const factory PlaceAddress({
    required String neighborhood,

    /// Null while the salon has no point on the map: no "Como chegar".
    double? latitude,
    double? longitude,

    /// Street and number: "Rua das Flores, 120". Null for a professional who
    /// only goes to the client (`home_service`, FR-047): her point is
    /// rounded and her street is never shown.
    String? street,

    /// The city, with its state: "Santo Antônio da Platina".
    String? city,
  }) = _PlaceAddress;
}

/// One stretch of a day a place is open, in minutes from midnight in the
/// zone of the place: the start counts, the end does not.
@freezed
abstract class OpenRange with _$OpenRange {
  const factory OpenRange({required int start, required int end}) = _OpenRange;

  const OpenRange._();

  /// Whether [minute] of the day falls in it.
  bool contains(int minute) => minute >= start && minute < end;
}

/// When a place opens on one day of the week: one or more stretches, such
/// as 09:00 to 12:00 and 13:00 to 18:00 with a lunch break (FR-023). A
/// closed day has none.
@freezed
abstract class DayHours with _$DayHours {
  const factory DayHours({
    /// From `DateTime.monday` (1) to `DateTime.sunday` (7).
    required int weekday,

    /// In the order of the day, never overlapping.
    @Default(<OpenRange>[]) List<OpenRange> ranges,
  }) = _DayHours;

  /// A day with one stretch, from [opensAt] to [closesAt].
  factory DayHours.single({
    required int weekday,
    required int opensAt,
    required int closesAt,
  }) => DayHours(
    weekday: weekday,
    ranges: [OpenRange(start: opensAt, end: closesAt)],
  );

  const DayHours._();

  /// Whether the place does not open on this day.
  bool get isClosed => ranges.isEmpty;

  /// When the first stretch starts; null on a closed day.
  int? get opensAt => isClosed ? null : ranges.first.start;

  /// When the last stretch ends; null on a closed day.
  int? get closesAt => isClosed ? null : ranges.last.end;
}

/// Whether a place is open at a given moment, and when that changes.
@freezed
abstract class OpenStatus with _$OpenStatus {
  const factory OpenStatus({
    required bool isOpen,

    /// When it closes, if open; when it opens next, if closed. Null when no
    /// day of the week has opening hours.
    ZonedDateTime? changesAt,
  }) = _OpenStatus;
}

/// What a place offers besides the services, with its code in the
/// database (`public.amenity`).
enum Amenity {
  wifi('wifi'),
  coffee('coffee'),
  parking('parking'),
  accessible('accessible'),
  kidsArea('kids_area'),
  privateRoom('private_room');

  Amenity(this.code);

  /// The value the public reads send.
  final String code;
}

/// How a place takes the payment, always at the salon (ADR-0010).
enum PaymentMethod { pix, card, cash }

/// The profile of an establishment (spec 002, data-model.md): what the
/// client sees to decide to book there.
@freezed
abstract class Place with _$Place {
  const factory Place({
    required String id,

    /// The address of its profile: `/places/<slug>`.
    required String slug,
    required String name,

    /// The types of service it offers, in the order shown.
    required List<String> nicheNames,
    required PlaceIdentity identity,

    /// The cover first, then the other photos of the space.
    required List<PlacePhoto> photos,

    required int reviewCount,

    /// What it says about itself, in one or two sentences.
    required String about,
    required PlaceAddress address,

    /// One entry for each day of the week it has hours for.
    required List<DayHours> weekHours,
    required EstablishmentTimeZone timeZone,

    /// From 1 to 5; null while it has no reviews.
    double? rating,

    /// Its WhatsApp number, digits only, with the country code.
    String? whatsapp,

    /// Its Instagram handle, without the `@`.
    String? instagram,
    @Default(<Amenity>[]) List<Amenity> amenities,
    @Default(<PaymentMethod>[]) List<PaymentMethod> paymentMethods,

    /// Until how many hours before a client can cancel or reschedule.
    int? freeCancelHours,

    /// How many minutes late a client can arrive.
    int? lateToleranceMinutes,

    /// Whether the salon takes "sem preferência" on booking (spec 005); off,
    /// she chooses who attends.
    @Default(true) bool acceptsNoPreference,

    /// How far it is from the client, in meters; null when her location is
    /// not known (Q10a), and the distance is not shown.
    int? distanceMeters,

    /// The local days of the next two weeks it is closed by a recess or a
    /// holiday (FR-028), as dates at midnight UTC.
    @Default(<DateTime>[]) List<DateTime> closedDays,

    /// Whether it also goes to the home of the client (Q7).
    @Default(false) bool goesToClient,

    /// Whether it has a service to book now. An approved place left without
    /// one opens with "sem serviços no momento" (Q9d).
    @Default(true) bool hasServices,

    /// Saved by this client.
    @Default(false) bool isFavorite,
  }) = _Place;

  const Place._();

  /// The other photos of the space, shown on the "Sobre" tab.
  List<PlacePhoto> get gallery => photos.skip(1).toList();

  /// Its hours on [weekday], or null when it has none for that day.
  DayHours? hoursOn(int weekday) {
    for (final day in weekHours) {
      if (day.weekday == weekday) return day;
    }
    return null;
  }

  /// Whether it is closed all of [day] (a local date) by a recess or a
  /// holiday.
  bool isClosedOn(ZonedDateTime day) => closedDays.any(
    (closed) =>
        closed.year == day.year &&
        closed.month == day.month &&
        closed.day == day.day,
  );

  /// The stretches it is open on the local [day], with the recesses and
  /// holidays of [closedDays].
  List<OpenRange> _rangesOn(ZonedDateTime day) {
    if (isClosedOn(day)) return const [];
    return hoursOn(day.weekday)?.ranges ?? const [];
  }

  /// Whether it is open at [nowUtc], read in its own time zone (CLAUDE.md,
  /// section 6, rule 7), and when that changes: the end of the stretch it
  /// is in, or the start of the next one, today or in the next days. The
  /// same rule as `private.is_open_at` (`109_open_now`).
  OpenStatus openStatus(DateTime nowUtc) {
    final now = ZonedDateTime.fromUtc(nowUtc, timeZone);
    final today = now.startOfDay();
    final minute = now.hour * 60 + now.minute;
    final ranges = _rangesOn(today);
    for (final range in ranges) {
      if (range.contains(minute)) {
        return OpenStatus(isOpen: true, changesAt: _at(today, 0, range.end));
      }
    }
    for (final range in ranges) {
      if (minute < range.start) {
        return OpenStatus(isOpen: false, changesAt: _at(today, 0, range.start));
      }
    }
    // Two weeks ahead: the closed days the place tells reach that far.
    for (var ahead = 1; ahead <= _lookAheadDays; ahead++) {
      final next = _rangesOn(today.plusDays(ahead));
      if (next.isNotEmpty) {
        return OpenStatus(
          isOpen: false,
          changesAt: _at(today, ahead, next.first.start),
        );
      }
    }
    return const OpenStatus(isOpen: false);
  }

  static const int _lookAheadDays = 14;

  ZonedDateTime _at(ZonedDateTime today, int daysAhead, int minutes) =>
      ZonedDateTime.local(
        timeZone,
        today.year,
        today.month,
        today.day + daysAhead,
        minutes ~/ 60,
        minutes % 60,
      );
}
