import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/features/appointments/data/mappers/appointment_mapper.dart';
import 'package:horelia_cliente/features/appointments/data/models/appointment_dto.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/appointment.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/appointment_summary.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/waitlist_item.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/service.dart';
import 'package:horelia_cliente/features/notifications/domain/entities/notification_preferences.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/my_review.dart';
import 'package:horelia_core/horelia_core.dart';

import '../../../helpers/fake_agenda.dart';

void main() {
  String media(String path) => 'https://media.test/$path';

  Appointment read(Map<String, Object?> json) =>
      AppointmentMapper.toAppointment(
        AppointmentDto.read(json),
        mediaUrl: media,
      );

  test('reads an appointment in the zone the answer brings', () {
    final appointment = read(
      appointmentJson(variantName: 'Longo', reminderLead: 'hours_2'),
    );

    expect(appointment.id, 'a1');
    expect(appointment.start.zone.name, 'America/Sao_Paulo');
    expect(appointment.start.hour, 15);
    expect(appointment.end.minute, 45);
    expect(appointment.freeCancelUntil.utc, DateTime.utc(2026, 11, 12, 18));
    expect(appointment.cancelNoticeHours, 24);
    expect(appointment.total, const Money.fromCents(8000));
    expect(appointment.reminder, ReminderLead.hours2);
    expect(appointment.place.accentColor, 0xFF5E7A64);
    expect(appointment.place.logoRef, 'https://media.test/p1/logo.jpg');
    expect(appointment.place.whatsapp, '5543999990101');
    expect(appointment.placeAcceptsBookings, isTrue);
    expect(appointment.services.single.name, 'Escova · Longo');
    expect(appointment.services.single.professionalId, 's1');
    expect(appointment.services.single.price, const Money.fromCents(8000));
  });

  test('reads her review and whether it can be reviewed (spec 007)', () {
    final plain = read(appointmentJson());
    expect(plain.canReview, isFalse);
    expect(plain.review, isNull);
    expect(plain.reviewDeadline, isNull);

    final reviewed = read({
      ...appointmentJson(),
      'rating': null,
      'can_review': false,
      'review_deadline': '2026-12-14T03:00:00+00:00',
      'review': {
        'id': 'r1',
        'status': 'replaced',
        'rating': 4,
        'published_at': '2026-11-14T13:00:00Z',
        'taken_down_reason': null,
        'replaced_by_published_at': '2026-12-02T23:30:00Z',
      },
    });
    expect(reviewed.reviewDeadline!.day, 14);
    expect(reviewed.reviewDeadline!.hour, 0);
    final review = reviewed.review!;
    expect(review.status, MyReviewStatus.replaced);
    expect(review.rating, 4);
    expect(review.publishedAt.hour, 10);
    // 23:30 UTC of 2 December is still the 2nd in São Paulo.
    expect(review.replacedByPublishedAt!.day, 2);

    final reviewable = read({...appointmentJson(), 'can_review': true});
    expect(reviewable.canReview, isTrue);
  });

  test('reads whether the salon booked it (spec 008)', () {
    expect(
      read(appointmentJson(bookedByEstablishment: true)).bookedByEstablishment,
      isTrue,
    );
    expect(
      read(appointmentJson(bookedByEstablishment: false)).bookedByEstablishment,
      isFalse,
    );
    // An answer from before spec 008 has no key: booked by her.
    expect(read(appointmentJson()).bookedByEstablishment, isFalse);
  });

  test('reads the sample answer of spec 008 with the salon booking', () {
    final file = File(
      '../../supabase/tests/fixtures/rpc/'
      'list_my_appointments.booked_by_establishment.json',
    );
    final upcoming = AppointmentMapper.toUpcoming(
      MyAppointmentsDto.read(jsonDecode(file.readAsStringSync())),
      mediaUrl: media,
    );
    expect(
      {
        for (final appointment in upcoming.appointments)
          appointment.id: appointment.bookedByEstablishment,
      },
      {
        'e6fa4aaa-1f8f-4331-8403-3a79ff23b3a1': true,
        '9d729363-b729-4559-9a3f-81338b298b55': false,
      },
    );
  });

  test('reads every situation of the client', () {
    const statuses = {
      'confirmed': AppointmentStatus.confirmed,
      'attendance_confirmed': AppointmentStatus.attendanceConfirmed,
      'awaiting_close': AppointmentStatus.awaitingClose,
      'completed': AppointmentStatus.completed,
      'no_show': AppointmentStatus.noShow,
      'cancelled_by_client': AppointmentStatus.cancelledByClient,
      'cancelled_by_establishment': AppointmentStatus.cancelledByEstablishment,
    };
    for (final MapEntry(:key, :value) in statuses.entries) {
      expect(read(appointmentJson(status: key)).status, value, reason: key);
    }
    expect(
      () => read(appointmentJson(status: 'approved')),
      throwsFormatException,
    );
  });

  test('a suspended place keeps it, without moving it', () {
    final appointment = read(appointmentJson(acceptsBookings: false));

    expect(appointment.placeAcceptsBookings, isFalse);
    expect(appointment.canReschedule(DateTime.utc(2026, 11, 10)), isFalse);
  });

  test('an unknown zone breaks the contract', () {
    expect(
      () => read(appointmentJson(timezone: 'Mars/Olympus')),
      throwsFormatException,
    );
  });

  test('a color that is not one falls back to the Framboesa', () {
    expect(AppointmentMapper.accent(null), AppointmentMapper.defaultAccent);
    expect(AppointmentMapper.accent('red'), AppointmentMapper.defaultAccent);
    expect(AppointmentMapper.accent('#b63b64'), 0xFFB63B64);
    expect(AppointmentMapper.whatsapp(null), isNull);
    expect(AppointmentMapper.whatsapp('+'), isNull);
  });

  test('upcoming soonest first, past latest first, with the waitlist', () {
    final dto = MyAppointmentsDto.read({
      'appointments': [
        appointmentJson(id: 'late', startsAt: '2026-11-20T18:00:00Z'),
        appointmentJson(id: 'soon'),
      ],
      'waitlist': [
        {
          'id': 'w2',
          'place_name': 'Studio Bela Flor',
          'service_name': 'Escova e Manicure',
          'local_date': '2026-11-21',
          'periods': ['evening', 'night'],
          'professional_name': null,
          'timezone': 'America/Sao_Paulo',
        },
        {
          'id': 'w1',
          'place_name': 'Studio Bela Flor',
          'service_name': 'Escova',
          'local_date': '2026-11-14',
          'periods': ['morning'],
          'professional_name': 'Ana Paula',
          'timezone': 'America/Manaus',
        },
      ],
    });

    final upcoming = AppointmentMapper.toUpcoming(dto, mediaUrl: media);
    expect([for (final a in upcoming.appointments) a.id], ['soon', 'late']);
    expect([for (final w in upcoming.waitlist) w.id], ['w1', 'w2']);
    final first = upcoming.waitlist.first;
    expect(first.day.zone.name, 'America/Manaus');
    expect(first.periods, [DayPart.morning]);
    expect(first.professionalName, 'Ana Paula');
    // Each item in the zone it brings; an unknown period is left out.
    expect(upcoming.waitlist.last.day.zone, EstablishmentTimeZone.saoPaulo);
    expect(upcoming.waitlist.last.periods, [DayPart.evening]);

    final past = AppointmentMapper.toPast(dto, mediaUrl: media);
    expect([for (final a in past) a.id], ['late', 'soon']);
  });

  test('a waitlist item without its zone breaks the contract', () {
    expect(
      () => WaitlistItemDto.read({
        'id': 'w1',
        'place_name': 'Studio',
        'service_name': 'Escova',
        'local_date': '2026-11-14',
        'periods': ['morning'],
      }),
      throwsFormatException,
    );
  });

  test('the price mode and the add-ons of each service', () {
    final json = appointmentJson();
    final services = json['services']! as List<Object?>;
    final service = Map<String, Object?>.from(services.first! as Map)
      ..['price_mode'] = 'from'
      ..['addon_names'] = ['Hidratação', 'Franja'];
    final appointment = read({
      ...json,
      'services': [service],
    });

    expect(appointment.services.single.priceMode, PriceMode.from);
    expect(appointment.services.single.addOnNames, ['Hidratação', 'Franja']);
    expect(appointment.hasPriceFrom, isTrue);
    expect(appointment.hasPriceOnRequest, isFalse);
    expect(AppointmentMapper.priceMode('on_evaluation'), PriceMode.onRequest);
    expect(AppointmentMapper.priceMode('fixed'), PriceMode.fixed);
    expect(AppointmentMapper.priceMode('new'), PriceMode.fixed);
  });

  test('writes the values of the enums of the database', () {
    expect(
      [
        for (final lead in ReminderLead.values)
          AppointmentMapper.reminderLeadParam(lead),
      ],
      ['minutes_30', 'hours_2', 'hours_6', 'hours_24'],
    );
    for (final lead in ReminderLead.values) {
      expect(
        AppointmentMapper.reminderLead(
          AppointmentMapper.reminderLeadParam(lead),
        ),
        lead,
      );
    }
    expect(AppointmentMapper.reminderLead('weekly'), ReminderLead.hours24);
    expect(
      [
        for (final reason in CancelReason.values)
          AppointmentMapper.cancelReasonParam(reason),
      ],
      ['unforeseen', 'changed_mind', 'found_other_time', 'other'],
    );
    for (final part in DayPart.values) {
      expect(
        AppointmentMapper.dayPart(AppointmentMapper.dayPartParam(part)),
        part,
      );
    }
  });
}
