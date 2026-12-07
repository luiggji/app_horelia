import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_negocios/features/agenda/data/mappers/json_reader.dart';
import 'package:horelia_negocios/features/agenda/data/mappers/salon_agenda_mapper.dart';
import 'package:horelia_negocios/features/agenda/data/mappers/salon_appointment_mapper.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_agenda.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_appointment.dart';

import '../../../helpers/rpc_fixture.dart';

// Spec 008, T062 and T082: the agenda and the detail read the new keys
// (client record, origin, fit-in, whether she has the app, who booked, the
// note for the team and the two new actions) from the answers the database
// generates. The expected values come from the same files, so a new seed
// changes nothing here; what the seed has no example of (a fit-in, a client
// without the app, an unclosed time) is the generated entry with the one key
// changed.
void main() {
  group('get_salon_agenda (spec 008)', () {
    final json = JsonReader.map(
      rpcFixture('get_salon_agenda.booked_by_establishment'),
    );
    final raw = [
      for (final item in JsonReader.list(json['entries']))
        if (JsonReader.map(item)['type'] == 'appointment') JsonReader.map(item),
    ];
    final agenda = SalonAgendaMapper.fromJson(json);

    test('reads the client record, the origin and the fit-in', () {
      final entries = agenda.appointments.toList();
      expect(raw, isNotEmpty);
      expect(entries, hasLength(raw.length));
      for (final (index, entry) in entries.indexed) {
        final map = raw[index];
        final client = JsonReader.map(map['client']);
        expect(entry.appointmentId, map['appointment_id']);
        expect(entry.clientId, map['client_id']);
        expect(entry.clientId, isNotNull);
        expect(entry.source, SalonAgendaMapper.sourceOf(map['source']));
        expect(entry.fitIn, map['fit_in']);
        expect(entry.hasApp, client['has_app']);
        expect(entry.client.name, client['name']);
      }
      expect(
        entries.map((e) => e.source),
        contains(BookingSource.establishment),
      );
    });

    test('a fit-in for a client without the app, outside the schedule', () {
      final entry =
          SalonAgendaMapper.entry({
                ...raw.first,
                'fit_in': true,
                'flags': ['outside_schedule'],
                'client': {
                  ...JsonReader.map(raw.first['client']),
                  'has_app': false,
                },
              })!
              as AppointmentEntry;
      expect(entry.fitIn, isTrue);
      expect(entry.hasApp, isFalse);
      expect(entry.flags, contains(AppointmentFlag.outsideSchedule));
    });

    test('the unclosed appointments carry the client record', () {
      final unclosed = SalonAgendaMapper.fromJson({
        ...json,
        'unclosed': [
          {
            'appointment_id': raw.first['appointment_id'],
            'starts_at': raw.first['starts_at'],
            'staff_member_ids': [raw.first['staff_member_id']],
            'client_name': JsonReader.map(raw.first['client'])['name'],
            'service_name': raw.first['service_name'],
            'client_id': raw.first['client_id'],
          },
        ],
      }).unclosed.single;
      expect(unclosed.clientId, raw.first['client_id']);
      expect(
        agenda.unclosed,
        hasLength(JsonReader.list(json['unclosed']).length),
      );
    });

    test('an answer of spec 005 reads as booked in the app, with the app', () {
      final entry =
          SalonAgendaMapper.entry({
                'type': 'appointment',
                'appointment_id': 'a',
                'staff_member_id': 's',
                'starts_at': '2026-12-02T13:00:00Z',
                'ends_at': '2026-12-02T14:00:00Z',
                'client': {'name': 'Lívia'},
              })!
              as AppointmentEntry;
      expect(entry.source, BookingSource.app);
      expect(entry.fitIn, isFalse);
      expect(entry.hasApp, isTrue);
      expect(entry.clientId, isNull);
    });
  });

  group('get_salon_appointment (spec 008)', () {
    final json = JsonReader.map(
      rpcFixture('get_salon_appointment.booked_by_establishment'),
    );
    final raw = JsonReader.map(json['appointment']);
    final rawActions = JsonReader.map(json['actions']);
    final appointment = SalonAppointmentMapper.fromJson(json)!;

    test('reads the record, the origin, who booked and the team note', () {
      expect(appointment.clientId, raw['client_id']);
      expect(appointment.source, BookingSource.establishment);
      expect(appointment.fitIn, raw['fit_in']);
      expect(appointment.bookedByName, raw['booked_by_name']);
      expect(appointment.bookedByName, isNotNull);
      expect(appointment.staffNote, raw['staff_note']);
      expect(appointment.staffNote, isNotNull);
      expect(
        appointment.client.hasApp,
        JsonReader.map(raw['client'])['has_app'],
      );
    });

    test('reads the two new actions', () {
      expect(appointment.actions.canReschedule, rawActions['can_reschedule']);
      expect(appointment.actions.canOpenRecord, rawActions['can_open_record']);
      expect(appointment.actions.canReschedule, isTrue);
      expect(appointment.actions.any, isTrue);
    });

    test('reads the new history actions', () {
      expect(
        appointment.history.map((h) => h.action),
        contains(HistoryAction.bookedByEstablishment),
      );
      HistoryAction actionOf(String name) => SalonAppointmentMapper.fromJson({
        'appointment': {
          'id': 'a',
          'starts_at': '2026-12-08T13:00:00Z',
          'ends_at': '2026-12-08T14:00:00Z',
        },
        'history': [
          {'at': '2026-12-03T14:10:00Z', 'action': name},
        ],
      })!.history.single.action;
      expect(actionOf('appointment.fit_in'), HistoryAction.fitIn);
      expect(
        actionOf('appointment.rescheduled_by_establishment'),
        HistoryAction.rescheduledByEstablishment,
      );
    });

    test('a time booked in the app reads its own actions', () {
      final json = JsonReader.map(rpcFixture('get_salon_appointment'));
      final actions = JsonReader.map(json['actions']);
      final detail = SalonAppointmentMapper.fromJson(json)!;
      expect(detail.actions.canReschedule, actions['can_reschedule']);
      expect(detail.actions.canOpenRecord, actions['can_open_record']);
      expect(detail.source, BookingSource.app);
      expect(
        detail.staffNote,
        JsonReader.map(json['appointment'])['staff_note'],
      );
    });

    test('a detail of spec 005, without the new keys, has neither action', () {
      final old = SalonAppointmentMapper.fromJson({
        'appointment': {
          'id': 'a',
          'starts_at': '2026-12-08T13:00:00Z',
          'ends_at': '2026-12-08T14:00:00Z',
        },
        'actions': {'can_cancel': true},
      })!;
      expect(old.actions.canReschedule, isFalse);
      expect(old.actions.canOpenRecord, isFalse);
      expect(old.source, BookingSource.app);
      expect(old.staffNote, isNull);
    });
  });
}
