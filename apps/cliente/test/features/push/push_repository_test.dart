import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/features/push/data/repositories/disabled_push_repository.dart';
import 'package:horelia_cliente/features/push/data/repositories/firebase_push_repository.dart';
import 'package:horelia_cliente/features/push/data/services/firebase_messaging_service.dart';
import 'package:horelia_cliente/features/push/data/services/local_notifications_service.dart';
import 'package:horelia_cliente/features/push/data/services/push_device_store.dart';
import 'package:horelia_cliente/features/push/data/services/push_devices_service.dart';
import 'package:horelia_cliente/features/push/data/services/system_settings_service.dart';
import 'package:horelia_cliente/features/push/domain/entities/push_message.dart';
import 'package:horelia_cliente/features/push/domain/entities/push_permission.dart';
import 'package:horelia_cliente/features/push/domain/entities/push_tap.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _Messaging extends Mock implements FirebaseMessagingService;

class _Notifications extends Mock implements LocalNotificationsService;

class _Settings extends Mock implements SystemSettingsService;

const String account = '1a2b3c4d-0000-4000-8000-000000000001';

/// The refusal of `register_push_device` when the code of the phone belongs
/// to another active account, as the database answers it
/// (supabase/tests/fixtures/rpc).
PostgrestException _tokenTaken() {
  final answer = jsonDecode(
    File(
      '../../supabase/tests/fixtures/rpc/'
      'register_push_device.refusal.push_token_taken.json',
    ).readAsStringSync(),
  ) as Map<String, Object?>;
  return PostgrestException(
    message: answer['message']! as String,
    code: answer['code'] as String?,
    details: answer['detail'],
  );
}

void main() {
  late _Messaging messaging;
  late _Notifications notifications;
  late _Settings settings;
  late PushDeviceStore store;
  late List<(String, Map<String, Object?>)> calls;
  late Map<String, Object? Function()> answers;
  late String? signedIn;
  late StreamController<String> refreshes;
  late FirebasePushRepository repository;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    messaging = _Messaging();
    notifications = _Notifications();
    settings = _Settings();
    store = PushDeviceStore();
    calls = [];
    answers = {
      'register_push_device': () => {'device_id': 'device-1'},
      'unregister_push_device': () => null,
    };
    signedIn = account;
    refreshes = StreamController<String>.broadcast();
    when(() => messaging.token()).thenAnswer((_) async => 'code-1');
    when(() => messaging.deleteToken()).thenAnswer((_) async {});
    when(() => messaging.tokenRefreshes()).thenAnswer((_) => refreshes.stream);
    when(() => notifications.areEnabled()).thenAnswer((_) async => true);
    when(() => notifications.asksPermission()).thenAnswer((_) async => true);
    when(() => notifications.cancelAll()).thenAnswer((_) async {});
    when(() => notifications.launchPayload()).thenAnswer((_) async => null);
    when(() => notifications.taps())
        .thenAnswer((_) => const Stream<Map<String, String>>.empty());
    when(() => settings.openNotifications()).thenAnswer((_) async {});
    repository = FirebasePushRepository(
      messaging: messaging,
      notifications: notifications,
      devices: PushDevicesService((function, params) async {
        calls.add((function, params));
        final value = answers[function]!();
        if (value is Exception) throw value;
        return value;
      }, accountId: () => signedIn),
      store: store,
      flavor: 'stg',
      appVersion: '0.1.0+1',
      settings: settings,
    );
  });

  tearDown(() => refreshes.close());

  List<String> called() => [for (final (name, _) in calls) name];

  group('permission', () {
    test('granted when the phone shows them', () async {
      expect(
        (await repository.permission()).valueOrNull,
        PushPermission.granted,
      );
    });

    test('Android 13: not asked, then denied once asked', () async {
      when(() => notifications.areEnabled()).thenAnswer((_) async => false);
      expect(
        (await repository.permission()).valueOrNull,
        PushPermission.notAsked,
      );
      await store.markPermissionAsked();
      expect(
        (await repository.permission()).valueOrNull,
        PushPermission.denied,
      );
    });

    test('Android 12: off in the settings is denied, never asked', () async {
      when(() => notifications.areEnabled()).thenAnswer((_) async => false);
      when(() => notifications.asksPermission()).thenAnswer((_) async => false);
      expect(
        (await repository.permission()).valueOrNull,
        PushPermission.denied,
      );
    });

    test('one request at a time, and it is remembered', () async {
      final answer = Completer<bool>();
      when(() => notifications.requestPermission())
          .thenAnswer((_) => answer.future);

      final first = repository.requestPermission();
      final second = repository.requestPermission();
      answer.complete(true);

      expect((await first).valueOrNull, PushPermission.granted);
      expect((await second).valueOrNull, PushPermission.granted);
      verify(() => notifications.requestPermission()).called(1);
      expect(await store.permissionAsked(), isTrue);
    });

    test('a refusal on the phone is denied', () async {
      when(() => notifications.requestPermission())
          .thenAnswer((_) async => false);
      expect(
        (await repository.requestPermission()).valueOrNull,
        PushPermission.denied,
      );
    });

    test('a failure of the phone is a failure', () async {
      when(() => notifications.areEnabled()).thenThrow(Exception('x'));
      expect(
        (await repository.permission()).failureOrNull,
        isA<UnexpectedFailure>(),
      );
    });
  });

  group('syncDevice', () {
    test(
      'with an account and the permission, registers and keeps the id',
      () async {
        expect(await repository.syncDevice(), isA<Success<void>>());

        expect(calls.single.$2, {
          'p_token': 'code-1',
          'p_flavor': 'stg',
          'p_app_version': '0.1.0+1',
        });
        expect(await store.deviceId(), 'device-1');
      },
    );

    test('a guest registers nothing', () async {
      signedIn = null;
      await repository.syncDevice();
      expect(calls, isEmpty);
      verifyNever(() => messaging.token());
    });

    test('without the permission, the device is unregistered', () async {
      await store.saveDeviceId('device-1');
      when(() => notifications.areEnabled()).thenAnswer((_) async => false);

      await repository.syncDevice();

      expect(called(), ['unregister_push_device']);
      expect(calls.single.$2, {'p_device_id': 'device-1'});
      expect(await store.deviceId(), isNull);
    });

    test('without the permission and no device, nothing is asked', () async {
      when(() => notifications.areEnabled()).thenAnswer((_) async => false);
      await repository.syncDevice();
      expect(calls, isEmpty);
    });

    test('a new code from the service is registered', () async {
      repository.start();
      when(() => messaging.token()).thenAnswer((_) async => 'code-2');
      answers['register_push_device'] = () => {'device_id': 'device-2'};

      refreshes.add('code-2');
      await pumpEventQueue();

      expect(calls.single.$2['p_token'], 'code-2');
      expect(await store.deviceId(), 'device-2');
      await repository.dispose();
    });

    test('a deleted account forgets the device id (FR-024)', () async {
      await store.saveDeviceId('device-1');
      answers['register_push_device'] = () =>
          const PostgrestException(message: 'account_deleted', code: 'P0001');

      final result = await repository.syncDevice();

      expect(
        result.failureOrNull,
        isA<ConflictFailure>().having(
          (f) => f.code,
          'code',
          ConflictCodes.accountDeleted,
        ),
      );
      expect(await store.deviceId(), isNull);
    });

    test(
      'a failed registration keeps the permission, tries again later',
      () async {
        await store.saveDeviceId('device-1');
        answers['register_push_device'] = () => const PostgrestException(
          message: 'invalid_push_token',
          code: 'P0001',
        );

        expect(await repository.syncDevice(), isA<Failure<void>>());
        expect(await store.deviceId(), 'device-1');

        answers['register_push_device'] = () => {'device_id': 'device-3'};
        expect(await repository.syncDevice(), isA<Success<void>>());
        expect(await store.deviceId(), 'device-3');
      },
    );

    group('the code still belongs to another account (FR-019)', () {
      test('a new code is registered once', () async {
        var tries = 0;
        answers['register_push_device'] = () =>
            ++tries == 1 ? _tokenTaken() : {'device_id': 'device-4'};
        when(() => messaging.token())
            .thenAnswer((_) async => tries == 0 ? 'code-old' : 'code-new');

        expect(await repository.syncDevice(), isA<Success<void>>());

        verify(() => messaging.deleteToken()).called(1);
        expect(called(), ['register_push_device', 'register_push_device']);
        expect(calls.last.$2['p_token'], 'code-new');
        expect(await store.deviceId(), 'device-4');
      });

      test('refused again: the failure, with no loop', () async {
        await store.saveDeviceId('device-1');
        answers['register_push_device'] = _tokenTaken;

        final result = await repository.syncDevice();

        expect(
          result.failureOrNull,
          isA<ConflictFailure>().having(
            (f) => f.code,
            'code',
            FirebasePushRepository.pushTokenTaken,
          ),
        );
        verify(() => messaging.deleteToken()).called(1);
        expect(called(), ['register_push_device', 'register_push_device']);
        expect(await store.deviceId(), 'device-1');
      });

      test('the code cannot be deleted: the refusal, nothing more', () async {
        answers['register_push_device'] = _tokenTaken;
        when(() => messaging.deleteToken()).thenThrow(Exception('offline'));

        expect(await repository.syncDevice(), isA<Failure<void>>());
        expect(called(), ['register_push_device']);
      });

      test('another refusal keeps the code', () async {
        answers['register_push_device'] = () => const PostgrestException(
          message: 'invalid_push_token',
          code: 'P0001',
        );

        expect(await repository.syncDevice(), isA<Failure<void>>());
        verifyNever(() => messaging.deleteToken());
        expect(called(), ['register_push_device']);
      });
    });

    test('no code from the service is a failure, nothing registered', () async {
      when(() => messaging.token()).thenAnswer((_) async => null);
      expect(await repository.syncDevice(), isA<Failure<void>>());
      expect(calls, isEmpty);
    });

    test('an answer of another shape is a failure', () async {
      answers['register_push_device'] = () => {'id': 'x'};
      expect(await repository.syncDevice(), isA<Failure<void>>());
      expect(await store.deviceId(), isNull);
    });

    test(
      'the pending removal of the code runs before any registration',
      () async {
        await store.setPendingTokenDelete(pending: true);
        final order = <String>[];
        when(() => messaging.deleteToken()).thenAnswer((_) async {
          order.add('deleteToken');
        });
        when(() => messaging.token()).thenAnswer((_) async {
          order.add('token');
          return 'code-new';
        });

        await repository.syncDevice();

        expect(order, ['deleteToken', 'token']);
        expect(await store.pendingTokenDelete(), isFalse);
        expect(called(), ['register_push_device']);
      },
    );

    test('a pending removal that fails again registers nothing', () async {
      await store.setPendingTokenDelete(pending: true);
      when(() => messaging.deleteToken()).thenThrow(Exception('offline'));

      expect(await repository.syncDevice(), isA<Failure<void>>());
      expect(calls, isEmpty);
      expect(await store.pendingTokenDelete(), isTrue);
    });
  });

  group('signing out', () {
    test('forgets the device id and clears the tray, offline', () async {
      await store.saveDeviceId('device-1');

      expect((await repository.forgetDevice()).valueOrNull, 'device-1');
      expect(await store.deviceId(), isNull);
      verify(() => notifications.cancelAll()).called(1);
      expect(calls, isEmpty);
    });

    test('unregisters by id', () async {
      expect(
        await repository.unregisterDevice('device-1'),
        isA<Success<void>>(),
      );
      expect(calls.single.$1, 'unregister_push_device');
      expect(calls.single.$2, {'p_device_id': 'device-1'});
    });

    test('releases the code, or keeps it pending offline', () async {
      expect(await repository.releaseToken(), isA<Success<void>>());
      expect(await store.pendingTokenDelete(), isFalse);

      when(() => messaging.deleteToken()).thenThrow(Exception('offline'));
      expect(await repository.releaseToken(), isA<Failure<void>>());
      expect(await store.pendingTokenDelete(), isTrue);
    });
  });

  group('taps', () {
    Map<String, String> payload({String device = 'device-1'}) => {
      'notification_id': 'n-1',
      'kind': 'appointment_reminder',
      'device_id': device,
      'appointment_id': 'a-1',
    };

    test('the one that opened the app first, then the others', () async {
      await store.saveDeviceId('device-1');
      when(() => notifications.launchPayload())
          .thenAnswer((_) async => payload());
      when(() => notifications.taps()).thenAnswer(
        (_) => Stream.value({
          'notification_id': 'n-2',
          'kind': 'waitlist_opening',
          'device_id': 'device-1',
        }),
      );

      expect(await repository.taps().toList(), [
        const PushTap(
          kind: PushKind.appointmentReminder,
          notificationId: 'n-1',
          forThisAccount: true,
          appointmentId: 'a-1',
        ),
        const PushTap(
          kind: PushKind.waitlistOpening,
          notificationId: 'n-2',
          forThisAccount: true,
        ),
      ]);
    });

    test('the request of a salon keeps its id', () async {
      await store.saveDeviceId('device-1');
      when(() => notifications.launchPayload()).thenAnswer(
        (_) async => {
          'notification_id': 'n-3',
          'kind': 'client_merge_request',
          'device_id': 'device-1',
          'merge_request_id': 'm-1',
        },
      );
      when(() => notifications.taps()).thenAnswer((_) => const Stream.empty());

      expect(await repository.taps().toList(), [
        const PushTap(
          kind: PushKind.clientMergeRequest,
          notificationId: 'n-3',
          forThisAccount: true,
          mergeRequestId: 'm-1',
        ),
      ]);
    });

    test('a tap of another account, or with no account, is marked', () async {
      await store.saveDeviceId('device-2');
      when(() => notifications.launchPayload())
          .thenAnswer((_) async => payload());
      expect((await repository.taps().first).forThisAccount, isFalse);

      await store.clearDeviceId();
      expect((await repository.taps().first).forThisAccount, isFalse);
    });

    test('an unreadable payload is left out', () async {
      when(() => notifications.launchPayload()).thenAnswer(
        (_) async => {'kind': 'review_request', 'notification_id': 'n'},
      );
      when(() => notifications.taps())
          .thenAnswer((_) => Stream.value({'kind': 'appointment_reminder'}));
      expect(await repository.taps().toList(), isEmpty);
    });
  });

  test('opens the settings, a failure is a failure', () async {
    expect(await repository.openSystemSettings(), isA<Success<void>>());
    when(() => settings.openNotifications()).thenThrow(Exception('x'));
    expect(await repository.openSystemSettings(), isA<Failure<void>>());
  });

  group('DisabledPushRepository', () {
    const disabled = DisabledPushRepository();

    test('answers unsupported and does nothing', () async {
      expect(
        (await disabled.permission()).valueOrNull,
        PushPermission.unsupported,
      );
      expect(
        (await disabled.requestPermission()).valueOrNull,
        PushPermission.unsupported,
      );
      expect(await disabled.syncDevice(), isA<Success<void>>());
      expect((await disabled.forgetDevice()).valueOrNull, isNull);
      expect(await disabled.unregisterDevice('d'), isA<Success<void>>());
      expect(await disabled.releaseToken(), isA<Success<void>>());
      expect(await disabled.taps().toList(), isEmpty);
      expect(await disabled.openSystemSettings(), isA<Failure<void>>());
    });
  });
}
