// The contract between the database and the app of the client (spec 005):
// each fixture in supabase/tests/fixtures/rpc is the real JSON answer of a
// client function on the seed (supabase/tests/fixtures/generate.sh), and
// each `<function>.refusal[.<code>].json` a real refusal, as
// `{code, message, detail}`. The answers are read with the real DTOs and
// mappers of the app; the refusals go through the shared failure mapper.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/features/appointments/data/mappers/appointment_mapper.dart';
import 'package:horelia_cliente/features/appointments/data/models/appointment_dto.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/appointment.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/appointment_summary.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/day_availability.dart';
import 'package:horelia_cliente/features/booking/data/mappers/agenda_failure_mapper.dart';
import 'package:horelia_cliente/features/booking/data/mappers/availability_mapper.dart';
import 'package:horelia_cliente/features/booking/data/models/availability_dto.dart';
import 'package:horelia_cliente/features/booking/domain/entities/booking_limit.dart';
import 'package:horelia_cliente/features/booking/domain/entities/other_appointment.dart';
import 'package:horelia_cliente/features/establishment/data/mappers/public_catalog_mapper.dart';
import 'package:horelia_cliente/features/establishment/data/models/public_catalog_models.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/service.dart';
import 'package:horelia_cliente/features/favorites/data/mappers/favorites_mapper.dart';
import 'package:horelia_cliente/features/favorites/data/models/favorites_models.dart';
import 'package:horelia_cliente/features/notifications/data/mappers/notification_mapper.dart';
import 'package:horelia_cliente/features/notifications/data/models/notification_dto.dart';
import 'package:horelia_cliente/features/notifications/domain/entities/notification_item.dart';
import 'package:horelia_cliente/features/notifications/domain/entities/notification_preferences.dart';
import 'package:horelia_cliente/features/notifications/domain/entities/waitlist_offer.dart';
import 'package:horelia_cliente/features/profile/data/mappers/account_mapper.dart';
import 'package:horelia_cliente/features/reviews/data/mappers/review_mapper.dart';
import 'package:horelia_cliente/features/reviews/data/models/review_models.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/my_review.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/place_reviews_page.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/review_context.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_data/horelia_data.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../helpers/catalog_fixtures.dart';

const String _fixtures = '../../supabase/tests/fixtures/rpc';

Object? _fixture(String name) {
  final file = File('$_fixtures/$name.json');
  expect(file.existsSync(), isTrue, reason: 'missing fixture $name.json');
  return jsonDecode(file.readAsStringSync());
}

String _media(String path) => 'https://media.test/$path';

/// A zone that is not the one of the seed: the answers must bring theirs.
final EstablishmentTimeZone _elsewhere = switch (EstablishmentTimeZone.parse(
  'America/Manaus',
)) {
  Success(:final value) => value,
  Failure() => throw StateError('no zone'),
};

Appointment _appointment(String name) => AppointmentMapper.toAppointment(
  AppointmentDto.read(_fixture(name)),
  mediaUrl: _media,
);

void _expectWhole(Appointment appointment) {
  expect(appointment.id, isNotEmpty);
  expect(appointment.start.zone.name, 'America/Sao_Paulo');
  expect(appointment.end.isAfter(appointment.start), isTrue);
  expect(appointment.place.id, isNotEmpty);
  expect(appointment.place.slug, isNotEmpty);
  expect(appointment.place.name, isNotEmpty);
  expect(appointment.place.addressLine, isNotEmpty);
  expect(appointment.services, isNotEmpty);
  for (final service in appointment.services) {
    expect(service.name, isNotEmpty);
    expect(service.durationMinutes, greaterThan(0));
    expect(service.start.zone, appointment.start.zone);
    expect(PriceMode.values, contains(service.priceMode));
  }
  expect(appointment.total.cents, greaterThanOrEqualTo(0));
  expect(appointment.cancelNoticeHours, greaterThanOrEqualTo(0));
  expect(appointment.freeCancelUntil.isAfter(appointment.start), isFalse);
}

void main() {
  group('appointment answers', () {
    test('get_my_appointment', () {
      final appointment = _appointment('get_my_appointment');
      _expectWhole(appointment);
      expect(appointment.status, AppointmentStatus.confirmed);
      expect(appointment.note, 'Recado de teste');
      expect(appointment.place.whatsapp, startsWith('55'));
      expect(appointment.reminder, ReminderLead.hours24);
    });

    for (final name in [
      'book_appointment',
      'confirm_attendance',
      'reschedule_appointment',
      'set_appointment_reminder',
    ]) {
      test(name, () {
        final appointment = _appointment(name);
        _expectWhole(appointment);
        expect(appointment.isUpcoming, isTrue);
      });
    }

    test('confirm_attendance ends with her presence confirmed', () {
      expect(
        _appointment('confirm_attendance').status,
        AppointmentStatus.attendanceConfirmed,
      );
    });

    test('cancel_appointment ends cancelled by her', () {
      final appointment = _appointment('cancel_appointment');
      _expectWhole(appointment);
      expect(appointment.status, AppointmentStatus.cancelledByClient);
      expect(appointment.isCancelled, isTrue);
    });

    test('list_my_appointments upcoming, with the waitlist', () {
      final upcoming = AppointmentMapper.toUpcoming(
        MyAppointmentsDto.read(_fixture('list_my_appointments.upcoming')),
        mediaUrl: _media,
      );
      expect(upcoming.appointments, isNotEmpty);
      expect(upcoming.waitlist, isNotEmpty);
      upcoming.appointments.forEach(_expectWhole);
      for (final item in upcoming.waitlist) {
        expect(item.day.zone.name, 'America/Sao_Paulo');
        expect(item.periods, isNotEmpty);
        expect(item.placeName, isNotEmpty);
        expect(item.serviceName, isNotEmpty);
      }
    });

    test('list_my_appointments past', () {
      final past = AppointmentMapper.toPast(
        MyAppointmentsDto.read(_fixture('list_my_appointments.past')),
        mediaUrl: _media,
      );
      for (final appointment in past) {
        _expectWhole(appointment);
        expect(appointment.isUpcoming, isFalse);
      }
    });
  });

  group('free times', () {
    for (final name in ['get_availability_month', 'get_reschedule_month']) {
      test('$name, in the zone it brings', () {
        final dto = AvailabilityMonthDto.read(_fixture(name));
        expect(dto.timezone, 'America/Sao_Paulo');
        final month = AvailabilityMapper.toMonth(
          dto,
          AvailabilityMapper.zoneOf(dto.timezone, _elsewhere),
        );
        expect(month.days, isNotEmpty);
        expect(month.today.zone.name, 'America/Sao_Paulo');
        expect(month.days.first.day.zone.name, 'America/Sao_Paulo');
        expect(
          month.days.map((day) => day.level),
          contains(AvailabilityLevel.available),
        );
      });
    }

    for (final name in [
      'get_available_slots',
      'get_nearest_slots',
      'get_reschedule_slots',
    ]) {
      test('$name, in the zone it brings', () {
        final dto = SlotsDto.read(_fixture(name));
        expect(dto.timezone, 'America/Sao_Paulo');
        final slots = AvailabilityMapper.toSlots(
          dto,
          AvailabilityMapper.zoneOf(dto.timezone, _elsewhere),
        );
        expect(slots, isNotEmpty);
        expect(slots.first.zone.name, 'America/Sao_Paulo');
        final sorted = [...slots]..sort();
        expect(slots, sorted);
      });
    }
  });

  group('waitlist', () {
    test('join_waitlist', () {
      final json = _fixture('join_waitlist')! as Map<String, dynamic>;
      final entries = [
        for (final entry in json['entries'] as List<dynamic>)
          AppointmentMapper.toWaitlistItem(
            WaitlistItemDto.read(Map<String, Object?>.from(entry as Map)),
          ),
      ];
      expect(entries, isNotEmpty);
      expect(entries.first.day.zone.name, 'America/Sao_Paulo');
      expect(entries.first.professionalName, 'Marina');
    });

    test('get_waitlist_offer opens the booking on the day', () {
      final offer = NotificationMapper.toOffer(
        WaitlistOfferDto.read(_fixture('get_waitlist_offer')),
      );
      expect(offer, isA<WaitlistOfferOpen>());
      final open = offer as WaitlistOfferOpen;
      expect(open.slug, 'teste-studio-bela-flor');
      expect(open.serviceCodes, hasLength(1));
      expect(open.professionalId, isNotNull);
      expect(open.day.zone.name, 'America/Sao_Paulo');
      expect(open.day.hour, 0);
    });
  });

  group('notifications', () {
    test('list_my_notifications', () {
      final items = NotificationMapper.toItems(
        NotificationDto.readList(_fixture('list_my_notifications')),
      );
      expect(items, isNotEmpty);
      expect(items.first.sentAt.zone.name, 'America/Sao_Paulo');
      expect(
        items.map((item) => item.kind),
        containsAll([
          NotificationKind.appointmentConfirmed,
          NotificationKind.waitlistOpening,
        ]),
      );
      expect(
        items
            .firstWhere((item) => item.kind == NotificationKind.waitlistOpening)
            .hasOffer,
        isTrue,
      );
      final sorted = [...items]..sort((a, b) => b.sentAt.compareTo(a.sentAt));
      expect(items, sorted);
    });

    test('count_my_unread_notifications is a whole number', () {
      expect(_fixture('count_my_unread_notifications'), isA<int>());
    });

    test('preferences and channels', () {
      for (final name in [
        'get_notification_preferences',
        'save_notification_preferences',
      ]) {
        expect(
          ReminderLead.values,
          contains(
            NotificationMapper.toPreferences(_fixture(name)).reminderLead,
          ),
        );
      }
      final channels = NotificationMapper.toChannels(
        _fixture('get_notification_channels'),
      );
      expect(channels.inApp, isTrue);
    });
  });

  group('refusals, through the shared failure mapper', () {
    Future<AppFailure> refusal(String name) async {
      final json = _fixture(name)! as Map<String, dynamic>;
      final result = await guardAgenda<void>(
        () => throw PostgrestException(
          message: json['message'] as String,
          code: json['code'] as String?,
          details: json['detail'],
        ),
      );
      return result.failureOrNull!;
    }

    test('not found, missing or not hers', () async {
      expect(
        await refusal('get_my_appointment.refusal.not_found'),
        isA<NotFoundFailure>(),
      );
    });

    test('presence before the request opens', () async {
      expect(
        await refusal('confirm_attendance.refusal.attendance_not_open'),
        isA<ConflictFailure>().having(
          (failure) => failure.code,
          'code',
          'attendance_not_open',
        ),
      );
    });

    test('the booking limit comes with its number', () async {
      const name = 'book_appointment.refusal.booking_limit_reached';
      final detail = (_fixture(name)! as Map<String, dynamic>)['detail'];
      final failure = await refusal(name) as ConflictFailure;
      expect(failure.code, ConflictCodes.bookingLimitReached);
      expect(
        (failure.cause! as BookingLimit).count,
        int.parse(detail as String),
      );
    });

    test('the overlap comes with the id of her other appointment', () async {
      const name = 'book_appointment.refusal.client_overlap';
      final detail = (_fixture(name)! as Map<String, dynamic>)['detail'];
      final failure = await refusal(name) as ConflictFailure;
      expect(failure.code, ConflictCodes.clientOverlap);
      expect((failure.cause! as OtherAppointment).appointmentId, detail);
    });

    test('every client refusal maps to a known failure', () async {
      final files = Directory(_fixtures)
          .listSync()
          .whereType<File>()
          .map((file) => file.uri.pathSegments.last)
          .where((name) => name.contains('.refusal'))
          .where((name) => !name.startsWith('block_agenda_time'))
          .toList();
      expect(files, isNotEmpty);
      for (final name in files) {
        final failure = await refusal(name.replaceAll('.json', ''));
        expect(
          failure,
          anyOf(isA<ConflictFailure>(), isA<NotFoundFailure>()),
          reason: name,
        );
        // The file name carries the code: <function>.refusal.<code>.json.
        final code = name.split('.refusal.').last.replaceAll('.json', '');
        if (failure is ConflictFailure) {
          expect(failure.code, code, reason: name);
        } else {
          expect(code, 'not_found', reason: name);
        }
      }
    });
  });

  group('public reads of the catalog, with the agenda (spec 004 and 005)', () {
    final mapper = testCatalogMapper();

    /// The time is read in the zone the answer brings, never a guess.
    void expectSlot(ZonedDateTime? slot, Map<String, dynamic> json) {
      expect(json['timezone'], 'America/Sao_Paulo', reason: '$json');
      expect(slot, isNotNull);
      expect(slot!.zone.name, json['timezone']);
      expect(slot.utc, DateTime.parse(json['next_free_slot'] as String));
    }

    test('search_public_places', () {
      final json = _fixture('search_public_places')! as Map<String, dynamic>;
      final answer = SearchAnswerDto.fromJson(json);
      expect(answer.places, isNotEmpty);
      final raw = json['places'] as List<dynamic>;
      for (final (index, place) in answer.places.indexed) {
        final summary = mapper.summary(place);
        expect(summary.id, isNotEmpty);
        expect(summary.slug, isNotEmpty);
        final item = raw[index] as Map<String, dynamic>;
        if (item['next_free_slot'] != null) {
          expectSlot(summary.nextFreeSlot, item);
        }
      }
    });

    test('get_public_place', () {
      final json = _fixture('get_public_place')! as Map<String, dynamic>;
      final place = mapper.place(PublicPlaceDto.fromJson(json));
      expect(place.id, isNotEmpty);
      expect(place.timeZone.name, json['timezone']);
      expect(place.acceptsNoPreference, json['accepts_no_preference']);
      expect(place.freeCancelHours, json['free_cancel_hours']);
      expect(place.lateToleranceMinutes, json['late_tolerance_minutes']);
      expectSlot(
        PublicCatalogMapper.nextFreeSlot(
          json['next_free_slot'] as String?,
          json['timezone'] as String?,
        ),
        json,
      );
    });

    test('get_public_place and a card without a point on the map', () {
      // The database accepts a salon without latitude and longitude (spec
      // 010, P1-A): the same answer with both null still reads.
      final json = {
        ...(_fixture('get_public_place')! as Map<String, dynamic>),
        'latitude': null,
        'longitude': null,
        'distance_meters': null,
      };
      final place = mapper.place(PublicPlaceDto.fromJson(json));
      expect(place.address.latitude, isNull);
      expect(place.address.longitude, isNull);
      final card = mapper.summary(PublicPlaceDto.fromJson(json));
      expect(card.onMap, isFalse);
      expect(card.distanceMeters, isNull);
    });

    test('list_public_team', () {
      final json = _fixture('list_public_team')! as List<dynamic>;
      expect(json, isNotEmpty);
      for (final item in json.cast<Map<String, dynamic>>()) {
        final professional = mapper.professional(PublicStaffDto.fromJson(item));
        expect(professional.name, isNotEmpty);
        if (item['next_free_slot'] != null) {
          expectSlot(professional.nextFreeSlot, item);
        }
      }
    });

    test('get_public_staff_member', () {
      final json = _fixture('get_public_staff_member')! as Map<String, dynamic>;
      final professional = mapper.professional(PublicStaffDto.fromJson(json));
      expect(professional.id, json['id']);
      expectSlot(professional.nextFreeSlot, json);
    });

    test('suggest_public_search, with the places free today', () {
      final json = _fixture('suggest_public_search')! as Map<String, dynamic>;
      final answer = SuggestAnswerDto.fromJson(json);
      // The generator guarantees a free time today, so the list is never empty.
      final raw = json['places_with_slot_today'] as List<dynamic>;
      expect(raw, isNotEmpty);
      expect(answer.placesWithSlotToday, hasLength(raw.length));
      for (final (index, place) in answer.placesWithSlotToday.indexed) {
        expectSlot(
          mapper.summary(place).nextFreeSlot,
          raw[index] as Map<String, dynamic>,
        );
      }
      for (final type in answer.serviceTypes) {
        expect(mapper.suggestion(type).name, isNotEmpty);
      }
    });

    test('a time whose zone is missing is no time, never São Paulo', () {
      final json = Map<String, dynamic>.from(
        _fixture('get_public_staff_member')! as Map,
      )..remove('timezone');
      expect(
        mapper.professional(PublicStaffDto.fromJson(json)).nextFreeSlot,
        isNull,
      );
      // A zone other than the one of the seed reads another hour: the
      // answer's zone, not a fallback, decides.
      final elsewhere = Map<String, dynamic>.from(json)
        ..['timezone'] = _elsewhere.name;
      expect(
        mapper
            .professional(PublicStaffDto.fromJson(elsewhere))
            .nextFreeSlot!
            .zone,
        _elsewhere,
      );
    });
  });

  group('favorites (spec 007)', () {
    final mapper = FavoritesMapper(testCatalogMapper());

    test('list_my_favorites', () {
      final json = _fixture('list_my_favorites')! as Map<String, dynamic>;
      final page = mapper.page(FavoritesAnswerDto.fromJson(json));
      final raw = json['places'] as List<dynamic>;
      expect(page.total, json['total']);
      expect(page.places, hasLength(raw.length));
      for (final (index, place) in page.places.indexed) {
        final item = raw[index] as Map<String, dynamic>;
        expect(place.id, item['id']);
        expect(place.slug, item['slug']);
        expect(place.isFavorite, isTrue);
        // The rating only with the rule of the three reviews (FR-026).
        expect(place.rating, item['rating']);
        expect(place.reviewCount, item['review_count']);
        if (item['next_free_slot'] != null) {
          expect(place.nextFreeSlot!.zone.name, item['timezone']);
          expect(
            place.nextFreeSlot!.utc,
            DateTime.parse(item['next_free_slot'] as String),
          );
        }
      }
    });

    test('set_favorite', () {
      final json = _fixture('set_favorite')! as Map<String, dynamic>;
      final dto = FavoriteSetDto.fromJson(json);
      expect(dto.establishmentId, json['establishment_id']);
      expect(dto.favoritedAt, isNotNull);
      expect(mapper.chosen(dto), isTrue);
    });

    test('the limit of favorites, through the shared failure mapper', () async {
      final json =
          _fixture('set_favorite.refusal.favorites_limit_reached')!
              as Map<String, dynamic>;
      final result = await guardSupabase<void>(
        () => throw PostgrestException(
          message: json['message'] as String,
          code: json['code'] as String?,
          details: json['detail'],
        ),
      );
      expect(
        result.failureOrNull,
        const ConflictFailure(code: ConflictCodes.favoritesLimitReached),
      );
    });

    test('the public reads bring the heart of the account', () {
      final search = SearchAnswerDto.fromJson(
        _fixture('search_public_places')! as Map<String, dynamic>,
      );
      final place = PublicPlaceDto.fromJson(
        _fixture('get_public_place')! as Map<String, dynamic>,
      );
      final suggest =
          _fixture('suggest_public_search')! as Map<String, dynamic>;
      // The fixtures are read by a guest: never saved.
      expect(
        search.places.map((place) => place.isFavorite),
        everyElement(false),
      );
      expect(place.isFavorite, isFalse);
      for (final item in suggest['places'] as List<dynamic>) {
        expect(
          PublicPlaceDto.fromJson(item as Map<String, dynamic>).isFavorite,
          isFalse,
        );
      }
      // And a saved one shows the heart full.
      final saved = Map<String, dynamic>.from(
        _fixture('get_public_place')! as Map,
      )..['is_favorite'] = true;
      expect(PublicPlaceDto.fromJson(saved).isFavorite, isTrue);
    });
  });

  group('reviews (spec 007)', () {
    const reviews = ReviewMapper(
      catalogMediaUrl: _media,
      reviewMediaUrl: _media,
    );

    Future<AppFailure> refusal(String name) async {
      final json = _fixture(name)! as Map<String, dynamic>;
      final result = await guardSupabase<void>(
        () => throw PostgrestException(
          message: json['message'] as String,
          code: json['code'] as String?,
        ),
      );
      return result.failureOrNull!;
    }

    test('get_review_context, can review and reviewed', () {
      final open = reviews.context(
        ReviewContextDto.read(_fixture('get_review_context')),
      );
      expect(open.state, ReviewContextState.canReview);
      expect(open.deadline, isNotNull);
      expect(open.services, isNotEmpty);
      expect(open.review, isNull);

      final done = reviews.context(
        ReviewContextDto.read(_fixture('get_review_context.reviewed')),
      );
      expect(done.state, ReviewContextState.reviewed);
      expect(done.review!.status, MyReviewStatus.published);
      expect(done.review!.photos, isNotEmpty);
    });

    test('get_review_context of a visit that is not hers', () async {
      expect(
        await refusal('get_review_context.refusal.not_found'),
        isA<NotFoundFailure>(),
      );
    });

    test('submit_review and each refusal', () async {
      final review = reviews.myReview(
        AuthorReviewDto.read(_fixture('submit_review')),
        _elsewhere,
      );
      expect(review.status, MyReviewStatus.published);
      expect(review.storePromptEligible, isTrue);
      for (final code in [
        ConflictCodes.reviewWindowClosed,
        ConflictCodes.reviewAlreadyExists,
        ConflictCodes.photoAuthorizationRequired,
        ConflictCodes.reviewNotAllowed,
      ]) {
        expect(
          await refusal('submit_review.refusal.$code'),
          ConflictFailure(code: code),
        );
      }
    });

    test('delete_my_review', () {
      final deleted = DeletedReviewDto.read(_fixture('delete_my_review'));
      expect(deleted.appointmentId, isNotEmpty);
      expect(deleted.canReview, isTrue);
    });

    test('get_public_place_reviews with none, 2 and many', () {
      PlaceReviewsPage read(String name) =>
          reviews.placeReviews(PlaceReviewsDto.read(_fixture(name)));
      final none = read('get_public_place_reviews.empty');
      expect(none.isEmpty, isTrue);
      expect(none.summary, isNull);
      final few = read('get_public_place_reviews.few');
      expect(few.totalLive, 2);
      expect(few.summary, isNull);
      expect(few.reviews, hasLength(2));
      final many = read('get_public_place_reviews');
      expect(many.summary!.count, many.totalLive);
      expect(many.summary!.starCounts, hasLength(5));
      expect(many.reviews.any((review) => review.reply != null), isTrue);
      expect(many.reviews.any((review) => review.photos.isNotEmpty), isTrue);
      // Never who wrote it beyond the name, nor the professional.
      final raw =
          (_fixture('get_public_place_reviews')! as Map)['reviews']
              as List<dynamic>;
      for (final item in raw) {
        expect(
          (item as Map).keys,
          isNot(anyOf(contains('author_profile_id'), contains('staff_id'))),
        );
      }
    });

    test('the appointments bring whether they can be reviewed', () {
      final appointment = _appointment('get_my_appointment');
      expect(appointment.canReview, isFalse);
      expect(appointment.reviewDeadline, isNotNull);
      expect(appointment.review, isNull);
    });

    test('a visit that can be reviewed, and one past the 30 days', () {
      final open = _appointment('get_my_appointment.can_review');
      _expectWhole(open);
      expect(open.canReview, isTrue);
      expect(open.reviewDeadline, isNotNull);
      expect(open.reviewDeadline!.zone, open.start.zone);
      expect(open.review, isNull);

      final late = _appointment('get_my_appointment.review_deadline_passed');
      _expectWhole(late);
      expect(late.canReview, isFalse);
      expect(late.review, isNull);
      final raw =
          _fixture('get_my_appointment.review_deadline_passed')!
              as Map<String, dynamic>;
      expect(
        late.reviewDeadline!.utc,
        DateTime.parse(raw['review_deadline'] as String).toUtc(),
      );
    });

    // appointment_json with her review in each review.status: the expected
    // values come from the files themselves.
    for (final (suffix, status) in [
      ('review_published', MyReviewStatus.published),
      ('review_replaced', MyReviewStatus.replaced),
      ('review_taken_down', MyReviewStatus.takenDown),
      ('review_cancelled_no_show', MyReviewStatus.cancelledNoShow),
    ]) {
      test('the appointment with her review $status', () {
        final name = 'get_my_appointment.$suffix';
        final appointment = _appointment(name);
        _expectWhole(appointment);
        final raw =
            (_fixture(name)! as Map<String, dynamic>)['review']
                as Map<String, dynamic>;
        final review = appointment.review!;
        expect(appointment.canReview, isFalse);
        expect(review.id, raw['id']);
        expect(review.status, status);
        expect(review.rating, raw['rating']);
        expect(
          review.publishedAt.utc,
          DateTime.parse(raw['published_at'] as String).toUtc(),
        );
        expect(review.publishedAt.zone, appointment.start.zone);
        expect(review.takenDownReason, raw['taken_down_reason']);
        expect(
          status == MyReviewStatus.takenDown,
          review.takenDownReason != null,
        );
        expect(
          review.replacedByPublishedAt?.utc,
          switch (raw['replaced_by_published_at']) {
            final String at => DateTime.parse(at).toUtc(),
            _ => null,
          },
        );
        expect(
          status == MyReviewStatus.replaced,
          review.replacedByPublishedAt != null,
        );
      });
    }

    test('list_my_appointments past, with a review and without', () {
      final past = AppointmentMapper.toPast(
        MyAppointmentsDto.read(_fixture('list_my_appointments.past.reviews')),
        mediaUrl: _media,
      );
      expect(past, isNotEmpty);
      for (final appointment in past) {
        _expectWhole(appointment);
        expect(appointment.isUpcoming, isFalse);
        expect(appointment.reviewDeadline, isNotNull);
      }
      expect(
        past
            .where((appointment) => appointment.review != null)
            .map((appointment) => appointment.review!.status),
        [MyReviewStatus.published],
      );
    });

    test('the summary of the deletion counts her reviews', () {
      final none = AccountMapper.deletionSummaryOf(
        _fixture('get_account_deletion_summary'),
        email: 'cliente@email.com',
      );
      expect(none.liveReviews, 0);
      expect(none.reviewPhotos, 0);

      final raw =
          _fixture('get_account_deletion_summary.reviews')!
              as Map<String, dynamic>;
      final some = AccountMapper.deletionSummaryOf(
        raw,
        email: 'cliente@email.com',
      );
      expect(some.liveReviews, raw['live_reviews']);
      expect(some.reviewPhotos, raw['review_photos']);
      expect(some.liveReviews, greaterThan(0));
      expect(some.reviewPhotos, greaterThan(0));
      expect(some.pushDevices, raw['push_devices']);
      expect(some.upcomingAppointments, raw['upcoming_appointments']);
    });

    test('the summary of the deletion of an account with salon access '
        '(spec 010) reads as the client app knows it', () {
      final raw =
          _fixture('get_account_deletion_summary.access')!
              as Map<String, dynamic>;
      final summary = AccountMapper.deletionSummaryOf(
        raw,
        email: 'cliente@email.com',
      );
      expect(summary.firstName, raw['first_name']);
      expect(summary.upcomingAppointments, raw['upcoming_appointments']);
      expect(summary.pushDevices, raw['push_devices']);
      expect(summary.blockingEstablishments, raw['blocking_establishments']);
      expect(summary.draftsToClose, raw['drafts_to_close']);
      // The keys of spec 010 the client app does not show yet (the second
      // factor, the salon profiles, the browser notices and the kept
      // invitations) are there, and left alone by the mapper.
      expect(
        raw.keys,
        containsAll(<String>[
          'second_factor',
          'staff_profiles',
          'web_push_devices',
          'kept_invitations',
        ]),
      );
    });

    test('claim_store_review_prompt answers yes or no', () {
      expect(_fixture('claim_store_review_prompt'), isTrue);
      expect(_fixture('claim_store_review_prompt.false'), isFalse);
    });
  });
}
