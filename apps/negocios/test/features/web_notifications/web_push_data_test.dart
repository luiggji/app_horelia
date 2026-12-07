import 'dart:convert';
import 'dart:io';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_auth/horelia_auth.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/session/account_view_model.dart';
import 'package:horelia_negocios/features/web_notifications/data/repositories/browser_web_push_repository.dart';
import 'package:horelia_negocios/features/web_notifications/data/services/web_push_bridge.dart';
import 'package:horelia_negocios/features/web_notifications/data/services/web_push_service.dart';
import 'package:horelia_negocios/features/web_notifications/domain/entities/web_push.dart';
import 'package:horelia_negocios/features/web_notifications/domain/repositories/web_push_repository.dart';
import 'package:horelia_negocios/features/web_notifications/ui/view_models/web_notifications_state.dart';
import 'package:horelia_negocios/features/web_notifications/ui/view_models/web_notifications_view_model.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/test_app.dart';

class _MockService extends Mock implements WebPushService;

class _MockRepository extends Mock implements WebPushRepository;

const _key = 'BPublicVapidKeyForTests';

// Spec 010, T087: the notices of this browser: the permission and the
// subscription from the browser, the registration in the database, and
// this browser forgotten before the account leaves (FR-043 to FR-046).
void main() {
  setUpAll(
    () => registerFallbackValue(
      const PushSubscriptionKeys(endpoint: 'e', p256dh: 'p', auth: 'a'),
    ),
  );

  late FakeWebPushBridge bridge;
  late DemoWebPushService service;

  BrowserWebPushRepository build({String? key = _key}) =>
      BrowserWebPushRepository(
        bridge: bridge,
        service: service,
        vapidPublicKey: key,
      );

  setUp(() {
    bridge = FakeWebPushBridge();
    service = DemoWebPushService();
  });

  group('status', () {
    test('from the browser, in the order of NGW-37', () async {
      final repository = build();
      expect(await repository.status(), WebPushStatus.notAsked);
      bridge.permission = PushPermission.denied;
      expect(await repository.status(), WebPushStatus.denied);
      bridge.permission = PushPermission.granted;
      expect(await repository.status(), WebPushStatus.off);
      await bridge.subscribe(_key);
      expect(await repository.status(), WebPushStatus.on);
      bridge.supported = false;
      expect(await repository.status(), WebPushStatus.unsupported);
      bridge.apple = true;
      expect(await repository.status(), WebPushStatus.appleInstallFirst);
      bridge
        ..standalone = true
        ..supported = true;
      expect(await repository.status(), WebPushStatus.on);
    });

    test('an empty key: off, and the browser is never touched', () async {
      final repository = build(key: null);
      expect(repository.available, isFalse);
      expect(await repository.enable(), const Success(WebPushStatus.notAsked));
      expect(bridge.asked, 0);
      await repository.beforeSignOut();
      repository.answerShowing((_) => true);
      expect(bridge.showing, isNull);
    });
  });

  group('enable and disable', () {
    test('"Ligar": the browser asks, subscribes and registers', () async {
      final repository = build();
      expect(await repository.enable(), const Success(WebPushStatus.on));
      expect(bridge.asked, 1);
      expect(bridge.usedKey, _key);
      expect(service.registered, {
        'https://push.example/test-endpoint': 'Navegador de teste',
      });
      // Already on: nothing more.
      expect(await repository.enable(), const Success(WebPushStatus.on));
      expect(bridge.asked, 1);
      expect(await repository.disable(), const Success(WebPushStatus.off));
      expect(service.registered, isEmpty);
      // Allowed before: on again without the browser asking.
      expect(await repository.enable(), const Success(WebPushStatus.on));
      expect(bridge.asked, 1);
    });

    test('refused, or closed without answering', () async {
      bridge.answer = PushPermission.denied;
      expect(await build().enable(), const Success(WebPushStatus.denied));
      expect(await build().enable(), const Success(WebPushStatus.denied));
      expect(bridge.asked, 1, reason: 'never asked again alone');
      bridge
        ..permission = PushPermission.ask
        ..answer = PushPermission.ask;
      expect(await build().enable(), const Success(WebPushStatus.notAsked));
      expect(service.registered, isEmpty);
    });

    test('the push service fails: nothing registered', () async {
      bridge.fails = true;
      final result = await build().enable();
      expect((result as Failure).failure, isA<UnexpectedFailure>());
      expect(service.registered, isEmpty);
    });

    test('the database fails: this browser unsubscribes again', () async {
      final failing = _MockService();
      when(() => failing.register(any(), any()))
          .thenThrow(const SocketException('offline'));
      final repository = BrowserWebPushRepository(
        bridge: bridge,
        service: failing,
        vapidPublicKey: _key,
      );
      final result = await repository.enable();
      expect((result as Failure).failure, isA<NetworkFailure>());
      expect(bridge.subscription, isNull);
    });

    test('before signing out: forgotten here and there', () async {
      final repository = build();
      await repository.enable();
      await repository.beforeSignOut();
      expect(service.registered, isEmpty);
      expect(bridge.subscription, isNull);
      // Nothing to forget: nothing happens.
      await repository.beforeSignOut();
    });

    test('the service worker asks whether the salon is on screen', () {
      build().answerShowing((id) => id == 's1');
      expect(bridge.showing!('s1'), isTrue);
      expect(bridge.showing!('s2'), isFalse);
    });
  });

  group('WebNotificationsViewModel', () {
    late _MockRepository repository;
    late int enabled;

    setUpAll(() => registerFallbackValue(WebPushStatus.on));

    setUp(() {
      repository = _MockRepository();
      enabled = 0;
      when(repository.status).thenAnswer((_) async => WebPushStatus.notAsked);
    });

    WebNotificationsViewModel buildViewModel() =>
        WebNotificationsViewModel(repository, onEnabled: () => enabled++);

    blocTest<WebNotificationsViewModel, WebNotificationsState>(
      'Ligar locks the switch until the browser answers',
      setUp: () =>
          when(repository.enable)
              .thenAnswer((_) async => const Success(WebPushStatus.on)),
      build: buildViewModel,
      act: (viewModel) async {
        await viewModel.load();
        await Future.wait([viewModel.enable(), viewModel.enable()]);
      },
      expect: () => const [
        WebNotificationsState.ready(WebPushStatus.notAsked),
        WebNotificationsState.ready(WebPushStatus.notAsked, busy: true),
        WebNotificationsState.ready(WebPushStatus.on),
      ],
      verify: (_) {
        verify(repository.enable).called(1);
        expect(enabled, 1);
      },
    );

    blocTest<WebNotificationsViewModel, WebNotificationsState>(
      'a failure keeps the state and tells it; turning off',
      setUp: () {
        when(repository.status).thenAnswer((_) async => WebPushStatus.on);
        when(repository.disable)
            .thenAnswer((_) async => const Failure(NetworkFailure()));
      },
      build: buildViewModel,
      act: (viewModel) async {
        await viewModel.disable();
        await viewModel.load();
        await viewModel.disable();
      },
      expect: () => const [
        WebNotificationsState.ready(WebPushStatus.on),
        WebNotificationsState.ready(WebPushStatus.on, busy: true),
        WebNotificationsState.ready(
          WebPushStatus.on,
          failure: NetworkFailure(),
        ),
      ],
      verify: (_) => expect(enabled, 0),
    );
  });

  test('signing out from the top bar forgets this browser first', () async {
    final auth = signedInAuth();
    final calls = <String>[];
    when(auth.signOut).thenAnswer((_) async {
      calls.add('signOut');
      return const Success(null);
    });
    final viewModel = AccountViewModel(
      auth,
      beforeSignOut: () async {
        calls.add('push');
        throw StateError('the push service is down');
      },
    );
    await viewModel.signOut();
    expect(calls, ['push', 'signOut']);
    await viewModel.close();
    expect(auth, isA<AuthRepository>());
  });

  test('the titles of push-sw.js are the ones of the ARB', () {
    final worker = File('web/push-sw.js').readAsStringSync();
    final arb = jsonDecode(
      File('lib/l10n/app_pt.arb').readAsStringSync(),
    ) as Map<String, dynamic>;
    expect(worker, contains("newTitle: '${arb['webPushNewTitle']}'"));
    expect(
      worker,
      contains("cancelledTitle: '${arb['webPushCancelledTitle']}'"),
    );
  });
}
