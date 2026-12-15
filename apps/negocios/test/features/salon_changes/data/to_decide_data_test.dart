import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/demo/demo_ids.dart';
import 'package:horelia_negocios/features/agenda/data/services/demo_salon_agenda_service.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_agenda.dart';
import 'package:horelia_negocios/features/salon_changes/data/mappers/flagged_appointments_mapper.dart';
import 'package:horelia_negocios/features/salon_changes/data/repositories/supabase_to_decide_repository.dart';
import 'package:horelia_negocios/features/salon_changes/data/services/demo_to_decide_service.dart';
import 'package:horelia_negocios/features/salon_changes/data/services/to_decide_service.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _MockService extends Mock implements ToDecideService;

/// `list_flagged_appointments` as the migration
/// `20261203120600_add_flagged_appointments` answers it.
final Map<String, Object?> flaggedAnswer = {
  'total': 3,
  'appointments': [
    {
      'appointment_id': 'b',
      'starts_at': '2026-12-09T12:00:00+00:00',
      'ends_at': '2026-12-09T13:00:00+00:00',
      'client_label': 'Paula Ramos',
      'staff': [
        {'id': 's1', 'display_name': 'Ana Paula'},
      ],
      'services': ['Escova modelada'],
      'flags': ['service_unavailable', 'unclosed'],
    },
    {
      'appointment_id': 'a',
      'starts_at': '2026-12-08T13:00:00+00:00',
      'ends_at': '2026-12-08T14:30:00+00:00',
      'client_label': 'Fernanda Lima',
      'staff': [
        {'id': 's2', 'display_name': 'Juliana'},
        {'id': 's1', 'display_name': 'Ana Paula'},
      ],
      'services': ['Extensão de cílios', 'Design de sobrancelha'],
      'flags': ['staff_inactive', 'staff_service_removed'],
    },
    // Only marks that ask for no decision: left out.
    {
      'appointment_id': 'c',
      'starts_at': '2026-12-10T12:00:00+00:00',
      'ends_at': '2026-12-10T13:00:00+00:00',
      'client_label': 'Cliente',
      'staff': null,
      'services': null,
      'flags': ['late_cancel'],
    },
    // Without a time: left out.
    {
      'appointment_id': 'd',
      'flags': ['staff_inactive'],
    },
  ],
};

void main() {
  group('FlaggedAppointmentsMapper', () {
    test('reads the times in order, with the marks to decide only', () {
      final list = FlaggedAppointmentsMapper.fromJson(flaggedAnswer);
      expect(list.zone, EstablishmentTimeZone.saoPaulo);
      expect([for (final a in list.appointments) a.appointmentId], ['a', 'b']);
      final first = list.appointments.first;
      expect(first.startsAt, DateTime.utc(2026, 12, 8, 13));
      expect(first.endsAt, DateTime.utc(2026, 12, 8, 14, 30));
      expect(first.clientLabel, 'Fernanda Lima');
      expect(first.staffNames, ['Juliana', 'Ana Paula']);
      expect(first.services, ['Extensão de cílios', 'Design de sobrancelha']);
      expect(first.flags, {
        AppointmentFlag.staffInactive,
        AppointmentFlag.staffServiceRemoved,
      });
      expect(list.appointments.last.flags, {
        AppointmentFlag.serviceUnavailable,
      });
    });

    test('a zone in the answer is used; a bad one falls back', () {
      expect(
        FlaggedAppointmentsMapper.fromJson({'timezone': 'America/Manaus'})
            .zone
            .name,
        'America/Manaus',
      );
      expect(
        FlaggedAppointmentsMapper.fromJson({'timezone': 'Nowhere/City'}).zone,
        EstablishmentTimeZone.saoPaulo,
      );
    });

    test('an odd answer reads as an empty list', () {
      expect(FlaggedAppointmentsMapper.fromJson(null).isEmpty, isTrue);
      expect(
        FlaggedAppointmentsMapper.fromJson({'appointments': 'x'}).isEmpty,
        isTrue,
      );
    });
  });

  group('SupabaseToDecideRepository', () {
    late _MockService service;
    late SupabaseToDecideRepository repository;

    setUp(() {
      service = _MockService();
      repository = SupabaseToDecideRepository(service);
    });

    test('reads the list of the salon', () async {
      when(() => service.listFlaggedAppointments('e'))
          .thenAnswer((_) async => flaggedAnswer);
      expect((await repository.listFlagged('e')).valueOrNull?.total, 2);
    });

    test('another role: a typed refusal', () async {
      when(() => service.listFlaggedAppointments(any())).thenThrow(
        const PostgrestException(message: 'forbidden', code: '42501'),
      );
      expect(
        (await repository.listFlagged('e')).failureOrNull,
        isA<PermissionFailure>(),
      );
    });

    test('"Manter" sends the time; a refusal comes typed', () async {
      when(() => service.keepFlaggedAppointment('a')).thenAnswer((_) async {});
      expect((await repository.keep('a')).isSuccess, isTrue);
      when(() => service.keepFlaggedAppointment('b')).thenThrow(
        const PostgrestException(
          message: 'invalid_appointment_status',
          code: 'P0001',
        ),
      );
      expect(
        (await repository.keep('b')).failureOrNull,
        const ConflictFailure(code: 'invalid_appointment_status'),
      );
    });
  });

  group('DemoToDecideService', () {
    test('marks the first open times of the agenda; "Manter" takes one '
        'off', () async {
      final agenda = DemoSalonAgendaService(
        clock: FixedClock(DateTime.utc(2026, 11, 27, 17, 20)),
      );
      final demo = DemoToDecideService(agenda);
      final repository = SupabaseToDecideRepository(demo);
      final list = (await repository.listFlagged(DemoIds.belaFlor))
          .valueOrNull!;
      expect(list.total, inInclusiveRange(1, DemoToDecideService.marked));
      final open = agenda.openFutureAppointments(DemoIds.belaFlor);
      expect(
        list.appointments.first.appointmentId,
        open.first['appointment_id'],
      );
      final kept = list.appointments.first.appointmentId;
      await repository.keep(kept);
      final after = (await repository.listFlagged(DemoIds.belaFlor))
          .valueOrNull!;
      expect(after.has(kept), isFalse);
      expect(after.total, list.total - 1);
    });
  });
}
