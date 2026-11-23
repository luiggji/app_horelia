import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/place.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/professional.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/review.dart';
import 'package:horelia_core/horelia_core.dart';

import '../../../helpers/flow_c_fixtures.dart';

void main() {
  final zone = EstablishmentTimeZone.saoPaulo;

  /// [hour]:[minute] in São Paulo on [day] of November 2026, as UTC.
  DateTime at(int day, int hour, [int minute = 0]) =>
      ZonedDateTime.local(zone, 2026, 11, day, hour, minute).utc;

  group('Place.openStatus', () {
    test('is open inside the hours and tells when it closes', () {
      final status = belaFlor.openStatus(at(20, 10));

      expect(status.isOpen, isTrue);
      expect(status.changesAt, ZonedDateTime.local(zone, 2026, 11, 20, 19));
    });

    test('is closed before opening and tells when it opens today', () {
      final status = belaFlor.openStatus(at(20, 8, 59));

      expect(status.isOpen, isFalse);
      expect(status.changesAt, ZonedDateTime.local(zone, 2026, 11, 20, 9));
    });

    test('opens at the first minute and closes at the last', () {
      expect(belaFlor.openStatus(at(20, 9)).isOpen, isTrue);
      expect(belaFlor.openStatus(at(20, 18, 59)).isOpen, isTrue);
      expect(belaFlor.openStatus(at(20, 19)).isOpen, isFalse);
    });

    test('after closing, the next opening is tomorrow', () {
      final status = belaFlor.openStatus(at(20, 21));

      expect(status.isOpen, isFalse);
      expect(status.changesAt, ZonedDateTime.local(zone, 2026, 11, 21, 9));
    });

    test('skips the days it does not open', () {
      // Saturday night: Sunday is closed, so it opens on Monday.
      final status = belaFlor.openStatus(at(21, 20));

      expect(status.changesAt, ZonedDateTime.local(zone, 2026, 11, 23, 9));
      // On Sunday itself, the same.
      expect(
        belaFlor.openStatus(at(22, 12)).changesAt,
        ZonedDateTime.local(zone, 2026, 11, 23, 9),
      );
    });

    test('reads the time in the zone of the place, not in UTC', () {
      // 21:30 UTC is 18:30 in São Paulo: still open.
      expect(
        belaFlor.openStatus(DateTime.utc(2026, 11, 20, 21, 30)).isOpen,
        isTrue,
      );
      // 01:00 UTC of the 21st is 22:00 of the 20th there: closed.
      expect(
        belaFlor.openStatus(DateTime.utc(2026, 11, 21, 1)).isOpen,
        isFalse,
      );
    });

    test('a place without hours is closed and never opens', () {
      final place = belaFlor.copyWith(
        weekHours: const [DayHours(weekday: DateTime.monday)],
      );

      expect(place.openStatus(at(20, 10)), const OpenStatus(isOpen: false));
      expect(
        belaFlor.copyWith(weekHours: const []).openStatus(at(20, 10)),
        const OpenStatus(isOpen: false),
      );
    });
  });

  test('the cover is the first photo and the gallery is the rest', () {
    expect(belaFlor.photos.first.ref, 'assets/demo/capa-studio-bela-flor.jpg');
    expect(belaFlor.gallery.map((photo) => photo.ref), [
      'assets/demo/espaco-bela-flor-1.jpg',
    ]);
  });

  test('hoursOn answers the day, or null when the place has none for it', () {
    expect(belaFlor.hoursOn(DateTime.sunday)?.isClosed, isTrue);
    expect(belaFlor.hoursOn(DateTime.monday)?.opensAt, 540);
    expect(belaFlor.copyWith(weekHours: const []).hoursOn(1), isNull);
    expect(
      const DayHours(weekday: 1, opensAt: 540).isClosed,
      isTrue,
      reason: 'a day needs both times to be open',
    );
  });

  group('initialsOf', () {
    test('takes the first letters of the first and the last word', () {
      expect(initialsOf('Juliana M.'), 'JM');
      expect(initialsOf('Íris de Nogueira'), 'ÍN');
      expect(initialsOf('  ana   paula  '), 'AP');
    });

    test('one word gives one letter and nothing gives nothing', () {
      expect(initialsOf('Carol'), 'C');
      expect(initialsOf('  '), '');
      expect(carol.initials, 'CD');
    });
  });

  group('PlaceReviews', () {
    test('tells the share of each number of stars', () {
      expect(studioReviews.starShares.first, closeTo(0.859, 0.001));
      expect(studioReviews.starShares.last, 0);
      expect(studioReviews.isEmpty, isFalse);
    });

    test('lists the types of service reviewed, once each, in order', () {
      final reviews = studioReviews.copyWith(
        reviews: [reviewWithPhoto, reviewPlain, reviewWithPhoto],
      );

      expect(reviews.categories, ['Unhas', 'Cabelo']);
    });

    test('a place nobody reviewed is empty, with no shares', () {
      expect(PlaceReviews.none.isEmpty, isTrue);
      expect(PlaceReviews.none.starShares, [0, 0, 0, 0, 0]);
      expect(PlaceReviews.none.average, isNull);
      // A count without the reviews themselves has nothing to show either.
      expect(studioReviews.copyWith(reviews: const []).isEmpty, isTrue);
    });
  });
}
