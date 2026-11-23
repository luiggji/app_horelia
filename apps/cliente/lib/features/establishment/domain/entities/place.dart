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

    /// Its phrase: "Beleza com calma, do seu jeito."
    required String tagline,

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
    /// Street and number: "Rua das Flores, 120".
    required String street,
    required String neighborhood,
    required double latitude,
    required double longitude,
  }) = _PlaceAddress;
}

/// When a place opens on one day of the week. Both times are minutes from
/// midnight in the zone of the place; a closed day has neither.
@freezed
abstract class DayHours with _$DayHours {
  const factory DayHours({
    /// From `DateTime.monday` (1) to `DateTime.sunday` (7).
    required int weekday,
    int? opensAt,
    int? closesAt,
  }) = _DayHours;

  const DayHours._();

  /// Whether the place does not open on this day.
  bool get isClosed => opensAt == null || closesAt == null;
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

/// What a place offers besides the services.
enum Amenity { wifi, coffee, parking, accessible }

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

    /// How far it is from the client, in meters.
    required int distanceMeters,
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

    /// Saved by this client.
    @Default(false) bool isFavorite,
  }) = _Place;

  const Place._();

  /// Its cover photo.
  PlacePhoto get cover => photos.first;

  /// The other photos of the space, shown on the "Sobre" tab.
  List<PlacePhoto> get gallery => photos.skip(1).toList();

  /// Its hours on [weekday], or null when it has none for that day.
  DayHours? hoursOn(int weekday) {
    for (final day in weekHours) {
      if (day.weekday == weekday) return day;
    }
    return null;
  }

  /// Whether it is open at [nowUtc], read in its own time zone (CLAUDE.md,
  /// section 6, rule 7), and when that changes.
  OpenStatus openStatus(DateTime nowUtc) {
    final now = ZonedDateTime.fromUtc(nowUtc, timeZone);
    final today = now.startOfDay();
    final minute = now.hour * 60 + now.minute;
    final hours = hoursOn(now.weekday);
    if (hours != null && !hours.isClosed) {
      if (minute >= hours.opensAt! && minute < hours.closesAt!) {
        return OpenStatus(
          isOpen: true,
          changesAt: _at(today, 0, hours.closesAt!),
        );
      }
      if (minute < hours.opensAt!) {
        return OpenStatus(
          isOpen: false,
          changesAt: _at(today, 0, hours.opensAt!),
        );
      }
    }
    for (var ahead = 1; ahead <= DateTime.daysPerWeek; ahead++) {
      final day = today.plusDays(ahead);
      final next = hoursOn(day.weekday);
      if (next != null && !next.isClosed) {
        return OpenStatus(
          isOpen: false,
          changesAt: _at(today, ahead, next.opensAt!),
        );
      }
    }
    return const OpenStatus(isOpen: false);
  }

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
