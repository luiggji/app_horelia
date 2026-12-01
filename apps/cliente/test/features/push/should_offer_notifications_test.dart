import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/features/notifications/domain/entities/notification_channels.dart';
import 'package:horelia_cliente/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:horelia_cliente/features/push/domain/entities/notification_offer.dart';
import 'package:horelia_cliente/features/push/domain/entities/push_permission.dart';
import 'package:horelia_cliente/features/push/domain/repositories/notification_offer_repository.dart';
import 'package:horelia_cliente/features/push/domain/repositories/push_repository.dart';
import 'package:horelia_cliente/features/push/domain/use_cases/answer_notification_offer.dart';
import 'package:horelia_cliente/features/push/domain/use_cases/should_offer_notifications.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:mocktail/mocktail.dart';

class _Push extends Mock implements PushRepository;

class _Offers extends Mock implements NotificationOfferRepository;

class _Notifications extends Mock implements NotificationsRepository;

void main() {
  late _Push push;
  late _Offers offers;
  late _Notifications notifications;
  late ShouldOfferNotifications shouldOffer;

  setUpAll(() => registerFallbackValue(NotificationOffer.never));

  void given({
    PushPermission permission = PushPermission.notAsked,
    NotificationOffer offer = NotificationOffer.never,
    bool pushOn = true,
  }) {
    when(() => push.permission()).thenAnswer((_) async => Success(permission));
    when(() => offers.current()).thenAnswer((_) async => Success(offer));
    when(() => notifications.activeChannels())
        .thenAnswer((_) async => Success(NotificationChannels(push: pushOn)));
  }

  setUp(() {
    push = _Push();
    offers = _Offers();
    notifications = _Notifications();
    shouldOffer = ShouldOfferNotifications(push, offers, notifications);
  });

  group('ShouldOfferNotifications (Q2, P1)', () {
    for (final (offer, signUp, booked) in [
      (NotificationOffer.never, true, true),
      (NotificationOffer.laterAtSignUp, false, true),
      (NotificationOffer.laterTwice, false, false),
      (NotificationOffer.granted, false, false),
      (NotificationOffer.deniedBySystem, false, false),
    ]) {
      test('after "${offer.name}"', () async {
        given(offer: offer);
        expect(await shouldOffer(OfferMoment.signUp), signUp);
        expect(await shouldOffer(OfferMoment.signIn), signUp);
        expect(await shouldOffer(OfferMoment.booked), booked);
      });
    }

    test('the entry flow over another screen waits for the booking', () async {
      given();
      expect(
        await shouldOffer(OfferMoment.signUp, entryHasCaller: true),
        false,
      );
      expect(
        await shouldOffer(OfferMoment.signIn, entryHasCaller: true),
        false,
      );
      expect(await shouldOffer(OfferMoment.booked, entryHasCaller: true), true);
    });

    test(
      'Android 12, or the permission already given (by any account)',
      () async {
        for (final permission in [
          PushPermission.granted,
          PushPermission.denied,
        ]) {
          given(permission: permission);
          expect(await shouldOffer(OfferMoment.signUp), false);
          expect(await shouldOffer(OfferMoment.booked), false);
        }
      },
    );

    test('iPhone, web, or a build without push (FR-011, FR-018)', () async {
      given(permission: PushPermission.unsupported);
      expect(await shouldOffer(OfferMoment.signUp), false);
    });

    test('push turned off by Horélia (FR-010)', () async {
      given(pushOn: false);
      expect(await shouldOffer(OfferMoment.signUp), false);
    });

    test('anything unknown is no', () async {
      given();
      when(() => offers.current())
          .thenAnswer((_) async => const Failure(UnauthenticatedFailure()));
      expect(await shouldOffer(OfferMoment.signUp), false);

      given();
      when(() => notifications.activeChannels())
          .thenAnswer((_) async => const Failure(NetworkFailure()));
      expect(await shouldOffer(OfferMoment.booked), false);
    });
  });

  group('AnswerNotificationOffer', () {
    late AnswerNotificationOffer answer;
    late List<NotificationOffer> saved;

    setUp(() {
      answer = AnswerNotificationOffer(push, offers);
      saved = [];
      when(() => offers.save(any())).thenAnswer((invocation) async {
        saved.add(invocation.positionalArguments.first as NotificationOffer);
        return const Success(null);
      });
      when(() => push.syncDevice())
          .thenAnswer((_) async => const Success(null));
    });

    test('allowed: kept, and this phone registered', () async {
      when(() => push.requestPermission())
          .thenAnswer((_) async => const Success(PushPermission.granted));

      expect(await answer.allow(), OfferAnswer.granted);
      expect(saved, [NotificationOffer.granted]);
      verify(() => push.syncDevice()).called(1);
    });

    test('a registration that fails keeps the permission', () async {
      when(() => push.requestPermission())
          .thenAnswer((_) async => const Success(PushPermission.granted));
      when(() => push.syncDevice())
          .thenAnswer((_) async => const Failure(NetworkFailure()));

      expect(await answer.allow(), OfferAnswer.granted);
      expect(saved, [NotificationOffer.granted]);
    });

    test('denied on the phone: never offered again', () async {
      when(() => push.requestPermission())
          .thenAnswer((_) async => const Success(PushPermission.denied));

      expect(await answer.allow(), OfferAnswer.denied);
      expect(saved, [NotificationOffer.deniedBySystem]);
      verifyNever(() => push.syncDevice());
    });

    test('"Agora não" never asks the phone (FR-014)', () async {
      expect(await answer.later(OfferMoment.signUp), OfferAnswer.later);
      expect(await answer.later(OfferMoment.signIn), OfferAnswer.later);
      expect(await answer.later(OfferMoment.booked), OfferAnswer.later);
      expect(saved, [
        NotificationOffer.laterAtSignUp,
        NotificationOffer.laterAtSignUp,
        NotificationOffer.laterTwice,
      ]);
      verifyNever(() => push.requestPermission());
    });
  });
}
