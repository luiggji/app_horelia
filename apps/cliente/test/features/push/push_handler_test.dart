import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/features/push/data/push_background.dart';
import 'package:horelia_cliente/features/push/data/push_text.dart';
import 'package:horelia_cliente/features/push/data/services/local_notifications_service.dart';
import 'package:horelia_cliente/features/push/data/services/push_device_store.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/pump_app.dart';
import 'push_message_mapper_test.dart'
    show reminderData, salonData, waitlistData;

class _Notifications extends Mock implements LocalNotificationsService;

void main() {
  late _Notifications notifications;
  late PushDeviceStore store;
  late List<PushDisplay> shown;

  // Friday, 4/12, 12:00 in São Paulo; the reminder is Saturday 9:00.
  final now = DateTime.utc(2026, 12, 4, 15);

  PushMessageHandler handlerAt(DateTime nowUtc) => PushMessageHandler(
    store: store,
    notifications: notifications,
    text: PushText(l10n, clock: FixedClock(nowUtc)),
    clock: FixedClock(nowUtc),
  );

  setUpAll(() {
    registerFallbackValue((
      id: 0,
      tag: '',
      category: PushCategory.appointments,
      title: '',
      body: '',
      timeoutAfter: Duration.zero,
      payload: const <String, String>{},
    ));
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    store = PushDeviceStore();
    await store.saveDeviceId('d-1');
    notifications = _Notifications();
    shown = [];
    when(() => notifications.show(any())).thenAnswer((invocation) async {
      shown.add(invocation.positionalArguments.first as PushDisplay);
    });
  });

  test('shows the reminder of this account, with what the tap needs', () async {
    expect(await handlerAt(now).handle(reminderData()), PushOutcome.shown);

    final display = shown.single;
    expect(display.title, 'Lembrete: amanhã às 09:00 · Studio Bela Flor');
    expect(display.body, 'Você vem? Toque para confirmar.');
    expect(display.category, PushCategory.appointments);
    expect(display.tag, 'appointment:a-1');
    expect(display.payload, {
      'notification_id': 'n-1',
      'kind': 'appointment_reminder',
      'device_id': 'd-1',
      'appointment_id': 'a-1',
    });
  });

  test('the time the salon moved takes the place of the reminder', () async {
    final handler = handlerAt(now);
    await handler.handle(reminderData());
    expect(
      await handler.handle(
        salonData('appointment_rescheduled_by_establishment'),
      ),
      PushOutcome.shown,
    );

    expect(shown[1].tag, shown[0].tag);
    expect(shown[1].id, shown[0].id);
    expect(shown[1].category, PushCategory.appointments);
    expect(shown[1].payload, {
      'notification_id': 'n-appointment_rescheduled_by_establishment',
      'kind': 'appointment_rescheduled_by_establishment',
      'device_id': 'd-1',
      'appointment_id': 'a-1',
    });
  });

  test('the request of a salon shows with its id, never a decoy', () async {
    expect(
      await handlerAt(now).handle(salonData('client_merge_request')),
      PushOutcome.shown,
    );

    final display = shown.single;
    expect(display.title, 'Juntar o seu histórico');
    expect(display.category, PushCategory.appointments);
    expect(display.tag, 'notification:n-client_merge_request');
    expect(display.payload, {
      'notification_id': 'n-client_merge_request',
      'kind': 'client_merge_request',
      'device_id': 'd-1',
      'merge_request_id': 'm-1',
    });
    final all = '${display.title} ${display.body} ${display.payload}';
    expect(all, isNot(contains('ISCA')));
  });

  test('goes away when the appointment starts (P3)', () async {
    await handlerAt(now).handle(reminderData());
    expect(shown.single.timeoutAfter, const Duration(hours: 21));
  });

  test('another account, or none, is dropped (FR-021)', () async {
    expect(
      await handlerAt(now).handle(reminderData(more: {'device_id': 'd-2'})),
      PushOutcome.otherAccount,
    );
    await store.clearDeviceId();
    expect(
      await handlerAt(now).handle(reminderData()),
      PushOutcome.otherAccount,
    );
    expect(shown, isEmpty);
  });

  test('past its time it is dropped (FR-004)', () async {
    expect(
      await handlerAt(DateTime.utc(2026, 12, 5, 12)).handle(reminderData()),
      PushOutcome.expired,
    );
    expect(
      await handlerAt(DateTime.utc(2026, 12, 6, 3)).handle(waitlistData()),
      PushOutcome.expired,
    );
    expect(shown, isEmpty);
  });

  test('an unreadable message is dropped', () async {
    expect(
      await handlerAt(now).handle(reminderData(more: {'v': '2'})),
      PushOutcome.unreadable,
    );
    expect(shown, isEmpty);
  });

  test('the cancellation takes the place of the reminder (P2)', () async {
    final handler = handlerAt(now);
    await handler.handle(reminderData());
    await handler.handle(
      reminderData(
        more: {
          'notification_id': 'n-9',
          'kind': 'appointment_cancelled_by_establishment',
        },
      ),
    );

    expect(shown[1].id, shown[0].id);
    expect(shown[1].tag, shown[0].tag);
    expect(shown[1].title, startsWith('Horário cancelado'));
  });

  test('a repeated message takes the place of the first', () async {
    final handler = handlerAt(now);
    await handler.handle(reminderData());
    await handler.handle(reminderData());
    expect(shown[1].id, shown[0].id);
  });

  test('the open time does not take the place of the reminder', () async {
    final handler = handlerAt(now);
    await handler.handle(reminderData());
    await handler.handle(waitlistData());

    expect(shown[1].tag, 'notification:n-2');
    expect(shown[1].id, isNot(shown[0].id));
    expect(shown[1].category, PushCategory.waitlist);
    expect(shown[1].payload.containsKey('appointment_id'), isFalse);
    // Until the end of its day in São Paulo.
    expect(shown[1].timeoutAfter, const Duration(hours: 36));
  });

  test('the id is the same on every run, positive', () {
    expect(
      PushMessageHandler.stableId('appointment:a-1'),
      PushMessageHandler.stableId('appointment:a-1'),
    );
    expect(PushMessageHandler.stableId('x'), isNonNegative);
    expect(PushMessageHandler.stableId('x'), lessThan(1 << 31));
  });
}
