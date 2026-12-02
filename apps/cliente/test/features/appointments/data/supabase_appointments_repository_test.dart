import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/features/appointments/data/repositories/supabase_appointments_repository.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/appointment.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/appointment_summary.dart';
import 'package:horelia_cliente/features/appointments/domain/repositories/appointments_repository.dart';
import 'package:horelia_cliente/features/notifications/domain/entities/notification_preferences.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_data/horelia_data.dart';

import '../../../helpers/fake_agenda.dart';

void main() {
  late FakeAgenda agenda;
  late StreamController<void> topic;
  late StreamController<void> resumes;
  late List<String> topics;
  late SupabaseAppointmentsRepository repository;
  final zone = EstablishmentTimeZone.saoPaulo;

  setUp(() {
    agenda = FakeAgenda();
    topic = StreamController<void>.broadcast();
    resumes = StreamController<void>.broadcast();
    topics = [];
    repository = SupabaseAppointmentsRepository(
      agenda.service,
      signals: (name) {
        topics.add(name);
        return topic.stream;
      },
      resumes: () => resumes.stream,
    );
  });

  tearDown(() async {
    await repository.dispose();
    await topic.close();
    await resumes.close();
  });

  Map<String, Object?> upcomingJson() => {
    'appointments': [appointmentJson()],
    'waitlist': [
      {
        'id': 'w1',
        'place_name': 'Studio Bela Flor',
        'service_name': 'Escova',
        'local_date': '2026-11-14',
        'periods': ['morning'],
        'professional_name': null,
        'timezone': 'America/Sao_Paulo',
      },
    ],
  };

  group('reads', () {
    test('upcoming asks the scope and reads the waitlist', () async {
      agenda.answer('list_my_appointments', upcomingJson());

      final result = await repository.upcoming();

      final upcoming = result.valueOrNull!;
      expect(upcoming.appointments.single.id, 'a1');
      expect(upcoming.waitlist.single.id, 'w1');
      expect(
        agenda.paramsOf('list_my_appointments').single['p_scope'],
        'upcoming',
      );
    });

    test('past asks the past', () async {
      agenda.answer('list_my_appointments', {
        'appointments': [appointmentJson(status: 'no_show')],
      });

      final result = await repository.past();

      expect(result.valueOrNull!.single.status, AppointmentStatus.noShow);
      expect(agenda.paramsOf('list_my_appointments').single['p_scope'], 'past');
    });

    test('one that is not hers is not found', () async {
      agenda.refuse('get_my_appointment', 'not_found', sqlState: 'P0002');

      final result = await repository.get('other');

      expect(result.failureOrNull, isA<NotFoundFailure>());
    });

    test('not_found as a rule code is not found too', () async {
      agenda.refuse('get_my_appointment', 'not_found');

      final result = await repository.get('other');

      expect(result.failureOrNull, isA<NotFoundFailure>());
    });

    test('a guest asks nothing and is invited to sign in', () async {
      agenda.accountId = null;

      final results = [
        await repository.upcoming(),
        await repository.past(),
        await repository.get('a1'),
        await repository.cancel('a1'),
        await repository.leaveWaitlist('w1'),
      ];

      for (final result in results) {
        expect(result.failureOrNull, isA<UnauthenticatedFailure>());
      }
      expect(agenda.calls, isEmpty);
    });

    test('without connection it is a network failure', () async {
      agenda.answer('list_my_appointments', const SocketException('x'));

      final result = await repository.upcoming();

      expect(result.failureOrNull, isA<NetworkFailure>());
    });
  });

  group('a session the server refused (spec 003, FR-024)', () {
    late List<AppFailure> handed;

    Future<bool> session(AppFailure failure) async {
      handed.add(failure);
      return true;
    }

    setUp(() {
      handed = [];
      AccountRefusals.register(session);
    });

    tearDown(() => AccountRefusals.unregister(session));

    test('an account deleted elsewhere goes to the session', () async {
      agenda.refuse('list_my_appointments', 'account_deleted');

      final result = await repository.upcoming();

      // The screen reads it as a guest and shows the invitation.
      expect(result.failureOrNull, isA<UnauthenticatedFailure>());
      expect(handed, [
        const ConflictFailure(code: ConflictCodes.accountDeleted),
      ]);
    });

    test('the refusal of an action goes to the session too', () async {
      agenda.refuse('cancel_appointment', 'account_deleted');

      await repository.cancel('a1');

      expect(handed.single, isA<ConflictFailure>());
    });

    test('an answer or another refusal is not handed over', () async {
      agenda
        ..answer('list_my_appointments', upcomingJson())
        ..refuse('cancel_appointment', 'invalid_appointment_status');

      await repository.upcoming();
      await repository.cancel('a1');

      expect(handed, isEmpty);
    });
  });

  group('actions', () {
    test('confirm attendance answers the appointment as it is', () async {
      agenda.answer(
        'confirm_attendance',
        appointmentJson(status: 'attendance_confirmed'),
      );

      final result = await repository.confirmAttendance('a1');

      expect(result.valueOrNull!.status, AppointmentStatus.attendanceConfirmed);
      expect(
        agenda.paramsOf('confirm_attendance').single['p_appointment_id'],
        'a1',
      );
    });

    test('an answer that is not the appointment reads it again', () async {
      agenda
        ..answer('confirm_attendance', {'status': 'attendance_confirmed'})
        ..answer(
          'get_my_appointment',
          appointmentJson(status: 'attendance_confirmed'),
        );

      final result = await repository.confirmAttendance('a1');

      expect(result.valueOrNull!.status, AppointmentStatus.attendanceConfirmed);
      expect(agenda.paramsOf('get_my_appointment'), hasLength(1));
    });

    test('presence before the request opens is its code', () async {
      agenda.refuse(
        'confirm_attendance',
        AppointmentConflicts.attendanceNotOpen,
      );

      final result = await repository.confirmAttendance('a1');

      expect(
        (result.failureOrNull! as ConflictFailure).code,
        AppointmentConflicts.attendanceNotOpen,
      );
    });

    test('cancel sends the reason and whether she knows it is late', () async {
      agenda.answer(
        'cancel_appointment',
        appointmentJson(status: 'cancelled_by_client'),
      );

      final result = await repository.cancel(
        'a1',
        reason: CancelReason.foundOtherTime,
        acceptLate: true,
      );

      expect(result.valueOrNull!.status, AppointmentStatus.cancelledByClient);
      final params = agenda.paramsOf('cancel_appointment').single;
      expect(params['p_reason'], 'found_other_time');
      expect(params['p_accept_late'], isTrue);
    });

    test('cancel without a reason sends none', () async {
      agenda.answer(
        'cancel_appointment',
        appointmentJson(status: 'cancelled_by_client'),
      );

      await repository.cancel('a1');

      final params = agenda.paramsOf('cancel_appointment').single;
      expect(params['p_reason'], isNull);
      expect(params['p_accept_late'], isFalse);
    });

    test('cancel after the notice is its code', () async {
      agenda.refuse(
        'cancel_appointment',
        AppointmentConflicts.cancelNoticePassed,
      );

      final result = await repository.cancel('a1');

      expect(
        (result.failureOrNull! as ConflictFailure).code,
        AppointmentConflicts.cancelNoticePassed,
      );
    });

    test('cancel of one that started or was cancelled is its code', () async {
      agenda.refuse('cancel_appointment', AppointmentConflicts.invalidStatus);

      final result = await repository.cancel('a1');

      expect(
        (result.failureOrNull! as ConflictFailure).code,
        AppointmentConflicts.invalidStatus,
      );
    });

    test('reschedule sends the new start in UTC and acceptLate', () async {
      agenda.answer(
        'reschedule_appointment',
        appointmentJson(startsAt: '2026-11-14T13:00:00Z'),
      );

      final result = await repository.reschedule(
        'a1',
        ZonedDateTime.local(zone, 2026, 11, 14, 10),
        acceptLate: true,
      );

      expect(result.valueOrNull!.start.hour, 10);
      final params = agenda.paramsOf('reschedule_appointment').single;
      expect(params['p_starts_at'], '2026-11-14T13:00:00.000Z');
      expect(params['p_accept_late'], isTrue);
    });

    test(
      'reschedule after the notice without acceptLate is its code',
      () async {
        agenda.refuse(
          'reschedule_appointment',
          AppointmentConflicts.rescheduleNoticePassed,
        );

        final result = await repository.reschedule(
          'a1',
          ZonedDateTime.local(zone, 2026, 11, 14, 10),
        );

        expect(
          (result.failureOrNull! as ConflictFailure).code,
          AppointmentConflicts.rescheduleNoticePassed,
        );
        expect(
          agenda.paramsOf('reschedule_appointment').single['p_accept_late'],
          isFalse,
        );
      },
    );

    test('a time taken while she moved it is the time taken', () async {
      agenda.refuse('reschedule_appointment', 'x', sqlState: '23P01');

      final result = await repository.reschedule(
        'a1',
        ZonedDateTime.local(zone, 2026, 11, 14, 10),
      );

      expect(
        (result.failureOrNull! as ConflictFailure).code,
        ConflictCodes.slotUnavailable,
      );
    });

    test('the reminder sends the lead of the database', () async {
      agenda.answer(
        'set_appointment_reminder',
        appointmentJson(reminderLead: 'minutes_30'),
      );

      final result = await repository.setReminder('a1', ReminderLead.minutes30);

      expect(result.valueOrNull!.reminder, ReminderLead.minutes30);
      expect(
        agenda.paramsOf('set_appointment_reminder').single['p_lead'],
        'minutes_30',
      );
    });

    test('leave the waitlist', () async {
      agenda.answer('leave_waitlist', null);

      final result = await repository.leaveWaitlist('w1');

      expect(result, isA<Success<void>>());
      expect(agenda.paramsOf('leave_waitlist').single['p_entry_id'], 'w1');
    });

    test('a review is "Em breve", and nothing is sent', () async {
      final result = await repository.review('a1', rating: 5);

      expect(
        (result.failureOrNull! as ConflictFailure).code,
        AppointmentConflicts.reviewsUnavailable,
      );
      expect(agenda.calls, isEmpty);
    });
  });

  group('rescheduling free times', () {
    Map<String, Object?> month() => {
      'year': 2026,
      'month': 11,
      'today': '2026-11-11',
      'has_previous': false,
      'has_next': true,
      'days': [
        {'date': '2026-11-14', 'level': 'available'},
      ],
    };

    test('opened by a link, reads the appointment for its zone', () async {
      agenda
        ..answer(
          'get_my_appointment',
          appointmentJson(timezone: 'America/Manaus'),
        )
        ..answer('get_reschedule_month', month());

      final result = await repository.rescheduleDays(
        'a1',
        year: 2026,
        month: 11,
      );

      expect(result.valueOrNull!.today.zone.name, 'America/Manaus');
      expect(agenda.paramsOf('get_my_appointment'), hasLength(1));
      final params = agenda.paramsOf('get_reschedule_month').single;
      expect(params['p_appointment_id'], 'a1');
      expect(params['p_year'], 2026);
    });

    test('the zone the answer brings wins', () async {
      agenda
        ..answer('get_my_appointment', appointmentJson())
        ..answer('get_reschedule_slots', {
          'date': '2026-11-14',
          'timezone': 'America/Manaus',
          'slots': ['2026-11-14T13:00:00Z'],
        });
      await repository.get('a1');

      final result = await repository.rescheduleSlots(
        'a1',
        ZonedDateTime.local(zone, 2026, 11, 14),
      );

      expect(result.valueOrNull!.single.zone.name, 'America/Manaus');
      expect(result.valueOrNull!.single.hour, 9);
    });

    test('an appointment read before is not read again', () async {
      agenda
        ..answer('get_my_appointment', appointmentJson())
        ..answer('get_reschedule_slots', {
          'date': '2026-11-14',
          'slots': ['2026-11-14T13:00:00Z'],
        });
      await repository.get('a1');

      final result = await repository.rescheduleSlots(
        'a1',
        ZonedDateTime.local(zone, 2026, 11, 14),
      );

      expect(result.valueOrNull!.single.hour, 10);
      expect(agenda.paramsOf('get_my_appointment'), hasLength(1));
      expect(
        agenda.paramsOf('get_reschedule_slots').single['p_date'],
        '2026-11-14',
      );
    });

    test('one that is not hers is not found', () async {
      agenda.refuse('get_my_appointment', 'not_found', sqlState: 'P0002');

      final result = await repository.rescheduleSlots(
        'other',
        ZonedDateTime.local(zone, 2026, 11, 14),
      );

      expect(result.failureOrNull, isA<NotFoundFailure>());
      expect(agenda.paramsOf('get_reschedule_slots'), isEmpty);
    });

    test('a second late move is its code', () async {
      agenda
        ..answer('get_my_appointment', appointmentJson())
        ..refuse(
          'get_reschedule_month',
          AppointmentConflicts.lateRescheduleUsed,
        );

      final result = await repository.rescheduleDays(
        'a1',
        year: 2026,
        month: 11,
      );

      expect(
        (result.failureOrNull! as ConflictFailure).code,
        AppointmentConflicts.lateRescheduleUsed,
      );
    });
  });

  group('watchChanges', () {
    test('listens to the topic of the account', () async {
      final signals = <void>[];
      final subscription = repository.watchChanges().listen(signals.add);
      await pumpEventQueue();

      topic.add(null);
      await pumpEventQueue();

      expect(topics, ['client:$agendaAccountId']);
      expect(signals, hasLength(1));
      await subscription.cancel();
    });

    test(
      'follows the account of the session, and signals when it changes',
      () async {
        final sessions = StreamController<void>.broadcast();
        final following = SupabaseAppointmentsRepository(
          agenda.service,
          signals: (name) {
            topics.add(name);
            return topic.stream;
          },
          resumes: () => resumes.stream,
          accountChanges: () => sessions.stream,
        );
        final signals = <void>[];
        final subscription = following.watchChanges().listen(signals.add);
        await pumpEventQueue();

        sessions.add(null);
        await pumpEventQueue();
        expect(signals, isEmpty, reason: 'the same account changes nothing');

        agenda.accountId = null;
        sessions.add(null);
        await pumpEventQueue();
        agenda.accountId = 'other';
        sessions.add(null);
        await pumpEventQueue();

        expect(topics, ['client:$agendaAccountId', 'client:other']);
        expect(signals, hasLength(2));
        await subscription.cancel();
        await following.dispose();
        await sessions.close();
      },
    );

    test('fires when the app comes back to the foreground', () async {
      final signals = <void>[];
      final subscription = repository.watchChanges().listen(signals.add);
      await pumpEventQueue();

      resumes.add(null);
      await pumpEventQueue();

      expect(signals, hasLength(1));
      await subscription.cancel();
    });

    test('fires after an action of hers', () async {
      agenda.answer(
        'cancel_appointment',
        appointmentJson(status: 'cancelled_by_client'),
      );
      final signals = <void>[];
      final subscription = repository.watchChanges().listen(signals.add);
      await pumpEventQueue();

      await repository.cancel('a1');
      await pumpEventQueue();

      expect(signals, hasLength(1));
      await subscription.cancel();
    });

    test('a refusal because it changed fires, the screens are stale', () async {
      agenda.refuse('cancel_appointment', AppointmentConflicts.invalidStatus);
      final signals = <void>[];
      final subscription = repository.watchChanges().listen(signals.add);
      await pumpEventQueue();

      await repository.cancel('a1');
      await pumpEventQueue();

      expect(signals, hasLength(1));
      await subscription.cancel();
    });

    test('a refused action does not fire', () async {
      agenda.refuse(
        'cancel_appointment',
        AppointmentConflicts.cancelNoticePassed,
      );
      final signals = <void>[];
      final subscription = repository.watchChanges().listen(signals.add);
      await pumpEventQueue();

      await repository.cancel('a1');
      await pumpEventQueue();

      expect(signals, isEmpty);
      await subscription.cancel();
    });

    test('a guest has no topic, only the foreground', () async {
      agenda.accountId = null;
      final subscription = repository.watchChanges().listen((_) {});
      await pumpEventQueue();

      expect(topics, isEmpty);
      await subscription.cancel();
    });

    test('cancelling stops every signal', () async {
      final signals = <void>[];
      final subscription = repository.watchChanges().listen(signals.add);
      await pumpEventQueue();
      await subscription.cancel();

      topic.add(null);
      resumes.add(null);
      await pumpEventQueue();

      expect(signals, isEmpty);
      expect(topic.hasListener, isFalse);
      expect(resumes.hasListener, isFalse);
    });
  });
}
