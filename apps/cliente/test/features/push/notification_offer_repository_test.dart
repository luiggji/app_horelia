import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/app/demo/demo_controller.dart';
import 'package:horelia_cliente/features/push/data/repositories/demo_notification_offer_repository.dart';
import 'package:horelia_cliente/features/push/data/repositories/demo_push_repository.dart';
import 'package:horelia_cliente/features/push/data/repositories/local_notification_offer_repository.dart';
import 'package:horelia_cliente/features/push/domain/entities/notification_offer.dart';
import 'package:horelia_cliente/features/push/domain/entities/push_permission.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('LocalNotificationOfferRepository', () {
    late String? account;
    late LocalNotificationOfferRepository offers;

    setUp(() {
      SharedPreferences.setMockInitialValues({
        // An answer of spec 002, which does not count.
        'horelia.permissions.notifications': true,
      });
      account = 'account-a';
      offers = LocalNotificationOfferRepository(accountId: () => account);
    });

    test('never answered on this phone', () async {
      expect((await offers.current()).valueOrNull, NotificationOffer.never);
    });

    test('keeps the answer of each account apart', () async {
      await offers.save(NotificationOffer.laterAtSignUp);
      expect(
        (await offers.current()).valueOrNull,
        NotificationOffer.laterAtSignUp,
      );
      account = 'account-b';
      expect((await offers.current()).valueOrNull, NotificationOffer.never);
    });

    test('a guest has no answer', () async {
      account = null;
      expect(
        (await offers.current()).failureOrNull,
        isA<UnauthenticatedFailure>(),
      );
      expect(
        (await offers.save(NotificationOffer.granted)).failureOrNull,
        isA<UnauthenticatedFailure>(),
      );
    });

    test('forgets every answer of the phone, with no session', () async {
      await offers.save(NotificationOffer.granted);
      account = null;
      expect(await offers.forget(), isA<Success<void>>());
      account = 'account-a';
      expect((await offers.current()).valueOrNull, NotificationOffer.never);
      final preferences = await SharedPreferences.getInstance();
      expect(preferences.getBool('horelia.permissions.notifications'), isTrue);
    });

    test('an unknown value is no answer', () async {
      SharedPreferences.setMockInitialValues({
        LocalNotificationOfferRepository.keyOf('account-a'): 'other',
      });
      expect((await offers.current()).valueOrNull, NotificationOffer.never);
    });
  });

  group('the demonstration', () {
    late DemoController demo;

    setUp(() {
      demo = DemoController(clock: FixedClock(DateTime.utc(2026, 11, 13)))
        ..session.value = DemoSession.signedIn;
    });

    tearDown(() => demo.dispose());

    test('a phone that never asked, which allows', () async {
      final push = DemoPushRepository(demo);
      expect((await push.permission()).valueOrNull, PushPermission.notAsked);
      expect(
        (await push.requestPermission()).valueOrNull,
        PushPermission.granted,
      );
      expect((await push.permission()).valueOrNull, PushPermission.granted);
      expect(await push.syncDevice(), isA<Success<void>>());
      expect((await push.forgetDevice()).valueOrNull, isNull);
      expect(await push.unregisterDevice('d'), isA<Success<void>>());
      expect(await push.releaseToken(), isA<Success<void>>());
      expect(await push.openSystemSettings(), isA<Success<void>>());
      expect(await push.taps().toList(), isEmpty);
    });

    test('the answer in memory, only with an account', () async {
      final offers = DemoNotificationOfferRepository(demo);
      await offers.save(NotificationOffer.laterTwice);
      expect(
        (await offers.current()).valueOrNull,
        NotificationOffer.laterTwice,
      );
      await offers.forget();
      expect((await offers.current()).valueOrNull, NotificationOffer.never);

      demo.session.value = DemoSession.guest;
      expect(
        (await offers.current()).failureOrNull,
        isA<UnauthenticatedFailure>(),
      );
      expect(
        (await offers.save(NotificationOffer.granted)).failureOrNull,
        isA<UnauthenticatedFailure>(),
      );
    });
  });
}
