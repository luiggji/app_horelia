import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/app/demo/demo_controller.dart';
import 'package:horelia_cliente/demo/demo_appointments.dart';
import 'package:horelia_cliente/demo/demo_merge_requests.dart';
import 'package:horelia_cliente/demo/demo_notifications.dart';
import 'package:horelia_cliente/features/notifications/data/repositories/demo_notifications_repository.dart';
import 'package:horelia_cliente/features/notifications/domain/entities/notification_item.dart';
import 'package:horelia_cliente/features/notifications/domain/entities/notification_preferences.dart';
import 'package:horelia_core/horelia_core.dart';

T _valueOf<T>(Result<T> result) => (result as Success<T>).value;

void main() {
  // 10:00 and 21:00 of a Friday in Santo Antônio da Platina.
  final morning = DateTime.utc(2026, 11, 20, 13);
  final evening = DateTime.utc(2026, 11, 21);

  late DemoController demo;
  late DemoNotificationsRepository repository;

  void open(DateTime now, {DemoSession session = DemoSession.signedIn}) {
    demo = DemoController(latency: Duration.zero, clock: FixedClock(now))
      ..session.value = session;
    repository = DemoNotificationsRepository(demo);
    addTearDown(() async {
      await repository.dispose();
      demo.dispose();
    });
  }

  test('lists the five of CLI-51 and the three of spec 008, newest first, '
      'two not read', () async {
    open(morning);

    final items = _valueOf(await repository.list());

    expect(items.map((item) => item.kind), [
      NotificationKind.appointmentConfirmed,
      NotificationKind.waitlistOpening,
      NotificationKind.reviewInvitation,
      NotificationKind.clientMergeRequest,
      NotificationKind.appointmentReminder,
      NotificationKind.appointmentRescheduledByEstablishment,
      NotificationKind.appointmentBookedByEstablishment,
      NotificationKind.careReminder,
    ]);
    expect(items.where((item) => !item.read).map((item) => item.id), [
      DemoNotifications.confirmed,
      DemoNotifications.waitlist,
    ]);
    for (var i = 1; i < items.length; i++) {
      expect(items[i].sentAt.isBefore(items[i - 1].sentAt), isTrue);
    }
    expect(
      items.first.sentAt.utc,
      morning.subtract(const Duration(minutes: 10)),
    );
    expect(items.first.body, contains('Manicure em gel, hoje, às 16:00 · '));
    expect(items.first.appointmentId, isNotNull);
    expect(items.last.placeSlug, 'atelie-iris');
  });

  test(
    'the notices of spec 008 lead to the brows and to the request',
    () async {
      open(morning);

      final items = {
        for (final item in _valueOf(await repository.list())) item.id: item,
      };
      final booked = items[DemoNotifications.bookedBySalon]!;
      final moved = items[DemoNotifications.movedBySalon]!;
      final merge = items[DemoNotifications.mergeRequest]!;

      expect(booked.appointmentId, DemoAppointments.browsId);
      expect(moved.appointmentId, DemoAppointments.browsId);
      expect(merge.mergeRequestId, DemoMergeRequests.belaFlorId);
      // The brows are on Thursday 26 at 14:30, first booked on Wednesday 25.
      expect(
        booked.body,
        'Ateliê Íris marcou um horário para você: Design de sobrancelhas com '
        'Íris Nogueira, quarta-feira, 25 de novembro, às 15:00.',
      );
      expect(
        moved.body,
        'Ateliê Íris mudou o seu horário para quinta-feira, 26 de novembro, '
        'às 14:30, com Íris Nogueira. Antes era quarta-feira, 25 de novembro, '
        'às 15:00.',
      );
      expect(merge.body, endsWith('Você decide até 26 de novembro.'));
    },
  );

  test('speaks of tomorrow once the time of today has passed', () async {
    open(evening);

    final items = _valueOf(await repository.list());

    expect(items.first.body, contains('Manicure em gel, amanhã, às 16:00 · '));
  });

  test('marks one as read, then all of them', () async {
    open(morning);

    await repository.markRead(DemoNotifications.confirmed);
    var items = _valueOf(await repository.list());
    expect(items.where((item) => !item.read).map((item) => item.id), [
      DemoNotifications.waitlist,
    ]);

    await repository.markAllRead();
    items = _valueOf(await repository.list());
    expect(items.every((item) => item.read), isTrue);
  });

  test('tells how many are unread, now and at each change', () async {
    open(morning);
    final counts = <int>[];
    final subscription = repository.watchUnreadCount().listen(counts.add);
    addTearDown(subscription.cancel);
    await pumpEventQueue();

    await repository.markRead(DemoNotifications.confirmed);
    await repository.markAllRead();
    await pumpEventQueue();

    expect(counts, [2, 1, 0]);
  });

  test('keeps what she chose to receive', () async {
    open(morning);
    expect(
      _valueOf(await repository.preferences()),
      const NotificationPreferences(),
    );

    const chosen = NotificationPreferences(
      email: false,
      reminderLead: ReminderLead.hours2,
    );
    await repository.setPreference(PreferenceKey.email, value: false);
    expect(
      _valueOf(await repository.saveReminderLead(ReminderLead.hours2)),
      chosen,
    );
    expect(_valueOf(await repository.preferences()), chosen);
  });

  test('every switch starts on (Q3); the reminder comes a day before', () {
    const preferences = NotificationPreferences();
    expect(preferences.email, isTrue);
    expect(preferences.waitlist, isTrue);
    expect(preferences.push, isTrue);
    for (final key in PreferenceKey.values) {
      expect(preferences.valueOf(key), isTrue);
      expect(preferences.withValue(key, value: false).valueOf(key), isFalse);
    }
    expect(preferences.reminderLead.duration, const Duration(hours: 24));
    expect(ReminderLead.values.map((lead) => lead.duration.inMinutes), [
      30,
      120,
      360,
      1440,
    ]);
  });

  test('is only for an account', () async {
    open(morning, session: DemoSession.guest);
    const guest = UnauthenticatedFailure();

    expect(
      await repository.list(),
      const Failure<List<NotificationItem>>(guest),
    );
    expect(await repository.markRead('any'), const Failure<void>(guest));
    expect(await repository.markAllRead(), const Failure<void>(guest));
    expect(
      await repository.preferences(),
      const Failure<NotificationPreferences>(guest),
    );
    expect(
      await repository.setPreference(PreferenceKey.push, value: false),
      const Failure<NotificationPreferences>(guest),
    );
    expect(
      await repository.saveReminderLead(ReminderLead.hours2),
      const Failure<NotificationPreferences>(guest),
    );
    expect(await repository.watchUnreadCount().first, 0);
  });

  test(
    'follows the scenario of the panel, saving nothing on failure',
    () async {
      open(morning);

      demo.scenario.value = DemoScenario.empty;
      expect(_valueOf(await repository.list()), isEmpty);

      demo.scenario.value = DemoScenario.offline;
      const offline = NetworkFailure();
      expect(
        await repository.list(),
        const Failure<List<NotificationItem>>(offline),
      );
      expect(await repository.markAllRead(), const Failure<void>(offline));
      expect(
        await repository.setPreference(PreferenceKey.waitlist, value: false),
        const Failure<NotificationPreferences>(offline),
      );

      demo.scenario.value = DemoScenario.normal;
      expect(
        _valueOf(await repository.list()).where((item) => !item.read),
        hasLength(2),
      );
      expect(
        _valueOf(await repository.preferences()),
        const NotificationPreferences(),
      );
    },
  );
}
