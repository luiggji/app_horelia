import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_negocios/features/access/domain/entities/membership.dart';
import 'package:horelia_negocios/features/agenda/data/mappers/salon_agenda_mapper.dart';
import 'package:horelia_negocios/features/agenda/data/mappers/salon_appointment_mapper.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_agenda.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_appointment.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_date.dart';

import '../../../helpers/agenda_fixtures.dart';

void main() {
  group('SalonAgendaMapper', () {
    test('reads the salon, the viewer, the staff in order and the days', () {
      final agenda = agendaOf();
      expect(agenda.establishment.name, 'Studio Bela Flor');
      expect(agenda.zone.name, 'America/Sao_Paulo');
      expect(agenda.establishment.status, EstablishmentStatus.approved);
      expect(agenda.viewer.role, MembershipRole.owner);
      expect(agenda.viewer.seesEveryone, isTrue);
      expect(agenda.staff.map((s) => s.displayName), ['Ana Paula', 'Bianca']);
      expect(agenda.days.single.date, const SalonDate(2026, 11, 27));
      expect(agenda.days.single.workOf(ana).single.length.inHours, 9);
    });

    test('reads every kind of entry, in UTC', () {
      final entries = agendaOf().entries;
      final appointment = entries.whereType<AppointmentEntry>().single;
      expect(appointment.client.name, 'Maria Souza');
      expect(appointment.status, AppointmentStatus.confirmed);
      expect(appointment.attendance, Attendance.confirmed);
      expect(appointment.startsAt, DateTime.utc(2026, 11, 27, 18));
      expect(appointment.startsAt.isUtc, isTrue);
      // A flag the app does not know yet is left out.
      expect(appointment.flags, {AppointmentFlag.lateReschedule});
      expect(entries.whereType<BufferEntry>(), hasLength(1));
      expect(entries.whereType<BlockEntry>().single.note, 'Curso on-line');
      expect(entries.whereType<TimeOffEntry>().single.kind, TimeOffKind.dayOff);
      expect(entries.whereType<BusyElsewhereEntry>(), hasLength(1));
    });

    test('skips rows it cannot read and types it does not know', () {
      final agenda = agendaOf(
        agendaJson(
          entries: [
            {'type': 'future_kind', 'staff_member_id': ana},
            {'type': 'block', 'staff_member_id': ana},
            {
              'type': 'appointment',
              'staff_member_id': ana,
              'starts_at': '2026-11-27T18:00:00Z',
              'ends_at': '2026-11-27T18:45:00Z',
            },
          ],
        ),
      );
      expect(agenda.entries, isEmpty);
      expect(agenda.isEmpty, isTrue);
    });

    test(
      'an unknown role sees the least, and a deleted account has no name',
      () {
        final agenda = agendaOf(
          agendaJson(
            role: 'stranger',
            entries: [
              {
                'type': 'appointment',
                'appointment_id': apptId,
                'staff_member_id': ana,
                'starts_at': '2026-11-27T18:00:00Z',
                'ends_at': '2026-11-27T18:45:00Z',
                'client': {'name': null, 'whatsapp_e164': null},
                'status': 'cancelled_by_client',
                'flags': ['account_deleted', 'late_cancel'],
              },
            ],
          ),
        );
        expect(agenda.viewer.role, MembershipRole.professional);
        final entry = agenda.appointments.single;
        expect(entry.client.name, isNull);
        expect(entry.status.isCancelled, isTrue);
        expect(entry.itemId, apptId);
      },
    );

    test('reads the unclosed list with the optional names', () {
      final agenda = agendaOf(
        agendaJson(
          unclosed: [
            {
              'appointment_id': apptId,
              'starts_at': '2026-11-26T20:00:00Z',
              'staff_member_ids': [bia],
              'client_name': 'Tatiane Souza',
            },
            {'appointment_id': 'x'},
          ],
        ),
      );
      expect(agenda.unclosed.single.clientName, 'Tatiane Souza');
      expect(agenda.unclosed.single.staffMemberIds, [bia]);
    });

    test('a missing or unknown zone is São Paulo', () {
      expect(SalonAgendaMapper.zoneOf(null).name, 'America/Sao_Paulo');
      expect(
        SalonAgendaMapper.zoneOf('Mars/Olympus').name,
        'America/Sao_Paulo',
      );
    });

    test('reads every status, attendance and time off label', () {
      expect(
        SalonAgendaMapper.statusOf('attendance_confirmed'),
        AppointmentStatus.attendanceConfirmed,
      );
      expect(
        SalonAgendaMapper.statusOf('completed'),
        AppointmentStatus.completed,
      );
      expect(SalonAgendaMapper.statusOf('no_show'), AppointmentStatus.noShow);
      expect(
        SalonAgendaMapper.statusOf('cancelled_by_establishment'),
        AppointmentStatus.cancelledByEstablishment,
      );
      expect(SalonAgendaMapper.attendanceOf('no_answer'), Attendance.noAnswer);
      expect(SalonAgendaMapper.attendanceOf(null), Attendance.notRequested);
      expect(SalonAgendaMapper.timeOffKindOf('Férias'), TimeOffKind.vacation);
      expect(SalonAgendaMapper.timeOffKindOf('vacation'), TimeOffKind.vacation);
      expect(SalonAgendaMapper.timeOffKindOf('Ausência'), TimeOffKind.absence);
      expect(SalonAgendaMapper.timeOffKindOf('day_off'), TimeOffKind.dayOff);
    });

    test('reads the list of agenda_conflict, as text or as an object', () {
      final text = jsonEncode([
        {
          'starts_at': '2026-11-27T18:00:00Z',
          'ends_at': '2026-11-27T18:45:00Z',
          'kind': 'appointment',
          'client_name': 'Maria Souza',
        },
        {
          'starts_at': '2026-11-27T19:00:00Z',
          'ends_at': '2026-11-27T20:00:00Z',
          'kind': 'busy_elsewhere',
        },
      ]);
      final items = SalonAgendaMapper.conflictItems(text);
      expect(items, hasLength(2));
      expect(items.first.clientName, 'Maria Souza');
      expect(items.last.clientName, isNull);
      expect(
        SalonAgendaMapper.conflictItems({
          'items': [
            {
              'starts_at': '2026-11-27T18:00:00Z',
              'ends_at': '2026-11-27T18:45:00Z',
            },
          ],
        }).single.kind,
        'appointment',
      );
      expect(SalonAgendaMapper.conflictItems('not json'), isEmpty);
      expect(SalonAgendaMapper.conflictItems(null), isEmpty);
    });

    test('lists the entries of a professional on a day, in order', () {
      final agenda = agendaOf();
      final list = agenda.entriesOf(ana, const SalonDate(2026, 11, 27));
      expect(list.first, isA<BlockEntry>());
      expect(list.last, isA<BufferEntry>());
      expect(agenda.servicesOf(apptId), hasLength(1));
    });
  });

  group('SalonAppointmentMapper', () {
    test('reads the header, the services in order, the history newest first '
        'and the actions', () {
      final appointment = SalonAppointmentMapper.fromJson(appointmentJson())!;
      expect(appointment.client.name, 'Maria Souza');
      expect(appointment.note, 'Sem cheiro, por favor.');
      expect(appointment.flags, {AppointmentFlag.lateReschedule});
      expect(appointment.services.map((s) => s.serviceName), [
        'Escova modelada',
        'Manicure em gel',
      ]);
      expect(appointment.services.first.bufferMinutes, 15);
      expect(
        appointment.history.first.action,
        HistoryAction.attendanceConfirmed,
      );
      expect(appointment.history.first.actor, HistoryActor.client);
      expect(appointment.actions.canCancel, isTrue);
      expect(appointment.actions.any, isTrue);
    });

    test('is null without an id or a time', () {
      expect(
        SalonAppointmentMapper.fromJson({'appointment': <String, Object?>{}}),
        isNull,
      );
      expect(SalonAppointmentMapper.fromJson(null), isNull);
    });

    test('reads every action of the history', () {
      final json = appointmentJson();
      json['history'] = [
        for (final (index, action) in [
          'appointment.rescheduled',
          'appointment.cancelled_by_client',
          'appointment.cancelled_by_establishment',
          'appointment.completed',
          'appointment.no_show',
          'appointment.corrected',
          'something.else',
        ].indexed)
          {
            'at': '2026-11-2${index}T10:00:00Z',
            'actor_role': [
              'owner',
              'manager',
              'professional',
              'platform_admin',
              'system',
              'client',
              'x',
            ][index],
            'action': action,
            'late': index == 0,
            'reason': index == 2 ? 'Saiu mais cedo' : null,
          },
      ];
      final history = SalonAppointmentMapper.fromJson(json)!.history;
      expect(history.map((item) => item.action).toSet(), {
        HistoryAction.rescheduled,
        HistoryAction.cancelledByClient,
        HistoryAction.cancelledByEstablishment,
        HistoryAction.completed,
        HistoryAction.noShow,
        HistoryAction.corrected,
        HistoryAction.other,
      });
      expect(
        history.map((item) => item.actor).toSet(),
        containsAll([
          HistoryActor.owner,
          HistoryActor.manager,
          HistoryActor.professional,
          HistoryActor.platformAdmin,
          HistoryActor.system,
          HistoryActor.client,
        ]),
      );
    });
  });
}
