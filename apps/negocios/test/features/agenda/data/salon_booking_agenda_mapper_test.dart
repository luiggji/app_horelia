import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_negocios/features/agenda/data/mappers/salon_agenda_mapper.dart';
import 'package:horelia_negocios/features/agenda/data/mappers/salon_appointment_mapper.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_agenda.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_appointment.dart';

import '../../../helpers/rpc_fixture.dart';

// Spec 008, T062: the agenda and the detail read the new keys (client
// record, origin, fit-in, whether she has the app, who booked, the note for
// the team and the two new actions) from the sample answers.
void main() {
  group('get_salon_agenda (spec 008)', () {
    final agenda = SalonAgendaMapper.fromJson(
      rpcFixture('get_salon_agenda.booked_by_establishment'),
    );

    test('reads the client record, the origin and the fit-in', () {
      final entries = agenda.appointments.toList();
      expect(entries, hasLength(2));
      final livia = entries.first;
      expect(livia.clientId, '7c1e2a90-4b3d-4f6e-9a21-0d8c5b6e1a01');
      expect(livia.source, BookingSource.app);
      expect(livia.fitIn, isFalse);
      expect(livia.hasApp, isTrue);
      final cida = entries.last;
      expect(cida.clientId, '7c1e2a90-4b3d-4f6e-9a21-0d8c5b6e1a02');
      expect(cida.source, BookingSource.establishment);
      expect(cida.fitIn, isTrue);
      expect(cida.hasApp, isFalse);
      expect(cida.flags, contains(AppointmentFlag.outsideSchedule));
    });

    test('the unclosed appointments carry the client record', () {
      expect(
        agenda.unclosed.single.clientId,
        '7c1e2a90-4b3d-4f6e-9a21-0d8c5b6e1a02',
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
    final appointment = SalonAppointmentMapper.fromJson(
      rpcFixture('get_salon_appointment.booked_by_establishment'),
    )!;

    test('reads the record, the origin, who booked and the team note', () {
      expect(appointment.clientId, '7c1e2a90-4b3d-4f6e-9a21-0d8c5b6e1a02');
      expect(appointment.source, BookingSource.establishment);
      expect(appointment.fitIn, isFalse);
      expect(appointment.bookedByName, 'Carla');
      expect(appointment.staffNote, 'prefere esmalte claro');
      expect(appointment.client.hasApp, isFalse);
    });

    test('reads the two new actions', () {
      expect(appointment.actions.canReschedule, isTrue);
      expect(appointment.actions.canOpenRecord, isTrue);
      expect(appointment.actions.any, isTrue);
    });

    test('reads the new history actions', () {
      expect(
        appointment.history.single.action,
        HistoryAction.bookedByEstablishment,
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

    test('a detail of spec 005 has neither action', () {
      final old = SalonAppointmentMapper.fromJson(
        rpcFixture('get_salon_appointment'),
      )!;
      expect(old.actions.canReschedule, isFalse);
      expect(old.actions.canOpenRecord, isFalse);
      expect(old.source, BookingSource.app);
      expect(old.staffNote, isNull);
    });
  });
}
