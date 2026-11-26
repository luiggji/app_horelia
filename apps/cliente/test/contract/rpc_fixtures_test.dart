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
import 'package:horelia_cliente/features/establishment/domain/entities/service.dart';
import 'package:horelia_cliente/features/notifications/data/mappers/notification_mapper.dart';
import 'package:horelia_cliente/features/notifications/data/models/notification_dto.dart';
import 'package:horelia_cliente/features/notifications/domain/entities/notification_item.dart';
import 'package:horelia_cliente/features/notifications/domain/entities/notification_preferences.dart';
import 'package:horelia_cliente/features/notifications/domain/entities/waitlist_offer.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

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
}
