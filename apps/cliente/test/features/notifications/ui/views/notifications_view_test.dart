import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/features/notifications/domain/entities/notification_item.dart';
import 'package:horelia_cliente/features/notifications/domain/entities/waitlist_offer.dart';
import 'package:horelia_cliente/features/notifications/ui/notification_time.dart';
import 'package:horelia_cliente/features/notifications/ui/view_models/notifications_state.dart';
import 'package:horelia_cliente/features/notifications/ui/view_models/notifications_view_model.dart';
import 'package:horelia_cliente/features/notifications/ui/views/notifications_view.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_ui/horelia_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/flow_b_fixtures.dart';
import '../../../../helpers/flow_f_fixtures.dart';
import '../../../../helpers/pump_app.dart';
import '../../../../helpers/pump_routed.dart';

class _MockNotificationsViewModel extends MockCubit<NotificationsState>
    implements NotificationsViewModel;

void main() {
  late _MockNotificationsViewModel viewModel;

  setUp(() {
    viewModel = _MockNotificationsViewModel();
    when(() => viewModel.state)
        .thenReturn(NotificationsState.success(notifications));
    when(() => viewModel.load()).thenAnswer((_) async {});
    when(() => viewModel.markRead(any())).thenAnswer((_) async {});
    when(() => viewModel.markAllRead()).thenAnswer((_) async {});
    getIt
      ..registerFactory<NotificationsViewModel>(() => viewModel)
      ..registerSingleton<Clock>(fixedClock);
  });

  tearDown(getIt.reset);

  Future<void> tapText(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text));
    await tester.pumpAndSettle();
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
  }

  testWidgets('loads on opening and shows the skeleton meanwhile', (
    tester,
  ) async {
    when(() => viewModel.state).thenReturn(const NotificationsState.loading());
    await tester.pumpRouted(const NotificationsView());

    verify(() => viewModel.load()).called(1);
    expect(find.text(l10n.notificationsLabel), findsOneWidget);
    expect(find.byType(HSkeleton), findsWidgets);
    await tester.pump(HoreliaMotion.loadingDelay);
    expect(find.bySemanticsLabel(l10n.loading), findsOneWidget);
    expect(find.text(l10n.notificationsMarkAllRead), findsNothing);
  });

  testWidgets('groups by when each one came, with the dot on the unread', (
    tester,
  ) async {
    await tester.pumpRouted(const NotificationsView());

    expect(find.text(l10n.notificationsToday), findsOneWidget);
    expect(find.text(l10n.notificationsThisWeek), findsOneWidget);
    expect(find.text(l10n.notificationsEarlier), findsNothing);
    expect(find.byType(HListGroup), findsNWidgets(2));
    expect(find.text('Há 10 min'), findsOneWidget);
    expect(find.text('Há 1 h'), findsOneWidget);
    expect(find.text('Segunda, 16:00'), findsOneWidget);
    expect(find.text('Terça, 18:30'), findsOneWidget);
    expect(find.text('Domingo, 10:00'), findsOneWidget);
    final unread = tester
        .widgetList<HNotificationRow>(find.byType(HNotificationRow))
        .map((row) => row.unread);
    expect(unread, [true, true, false, false, false]);
    expect(find.byIcon(HoreliaIcons.success), findsOneWidget);
    expect(find.byIcon(HoreliaIcons.waitlist), findsOneWidget);
    expect(find.byIcon(HoreliaIcons.notification), findsOneWidget);
    expect(find.byIcon(HoreliaIcons.review), findsOneWidget);
    expect(find.byIcon(HoreliaIcons.time), findsOneWidget);
  });

  testWidgets('"marcar como lidas" shows only with something unread', (
    tester,
  ) async {
    await tester.pumpRouted(const NotificationsView());

    await tester.tap(find.text(l10n.notificationsMarkAllRead));
    verify(() => viewModel.markAllRead()).called(1);

    when(() => viewModel.state).thenReturn(
      NotificationsState.success([
        for (final item in notifications) item.copyWith(read: true),
      ]),
    );
    await tester.pumpRouted(const NotificationsView());
    expect(find.text(l10n.notificationsMarkAllRead), findsNothing);
  });

  testWidgets('an appointment opens its details and is marked as read', (
    tester,
  ) async {
    await tester.pumpRouted(const NotificationsView());

    await tapText(tester, 'Horário confirmado');

    verify(() => viewModel.markRead('confirmed')).called(1);
    expect(routeShown('appointment a1'), findsOneWidget);
  });

  testWidgets('a reminder opens its appointment and a review its rating', (
    tester,
  ) async {
    await tester.pumpRouted(const NotificationsView());
    await tapText(tester, 'Lembrete do seu horário');
    expect(routeShown('appointment a0'), findsOneWidget);

    final router = await tester.pumpRouted(const NotificationsView());
    await tapText(tester, 'Como foi?');
    expect(routeShown('review a0'), findsOneWidget);
    // The measure of spec 007 tells the notice from a link.
    expect(router.state.uri.queryParameters['from'], 'notification');
  });

  group('the notices of spec 007', () {
    NotificationItem replied({String? slug = 'studio-bela-flor'}) =>
        notifications.first.copyWith(
          id: 'replied',
          kind: NotificationKind.reviewReply,
          title: 'Resposta do salão',
          body: 'Studio Bela Flor respondeu à sua avaliação.',
          placeSlug: slug,
          appointmentId: 'a0',
        );

    testWidgets('the reply opens the reviews of the place, marked read', (
      tester,
    ) async {
      when(() => viewModel.state)
          .thenReturn(NotificationsState.success([replied()]));
      final router = await tester.pumpRouted(const NotificationsView());

      expect(find.byIcon(HoreliaIcons.chat), findsOneWidget);
      await tapText(tester, 'Resposta do salão');

      verify(() => viewModel.markRead('replied')).called(1);
      expect(routeShown('place studio-bela-flor'), findsOneWidget);
      expect(router.state.uri.queryParameters['tab'], 'reviews');
    });

    testWidgets('a reply without its place stays on the list', (tester) async {
      when(() => viewModel.state)
          .thenReturn(NotificationsState.success([replied(slug: null)]));
      await tester.pumpRouted(const NotificationsView());

      await tapText(tester, 'Resposta do salão');

      expect(find.text('Resposta do salão'), findsOneWidget);
      expect(routeShown('place studio-bela-flor'), findsNothing);
    });

    testWidgets('the invitation has the icon of a review', (tester) async {
      await tester.pumpRouted(const NotificationsView());

      expect(find.byIcon(HoreliaIcons.review), findsOneWidget);
    });
  });

  testWidgets('without the appointment, they open the list where it is', (
    tester,
  ) async {
    when(() => viewModel.state).thenReturn(
      NotificationsState.success([
        for (final item in notifications) item.copyWith(appointmentId: null),
      ]),
    );
    for (final (title, past) in [
      ('Horário confirmado', null),
      ('Lembrete do seu horário', null),
      ('Como foi?', 'true'),
    ]) {
      final router = await tester.pumpRouted(const NotificationsView());

      await tapText(tester, title);

      expect(router.uri.path, '/appointments', reason: title);
      expect(router.uri.queryParameters['past'], past, reason: title);
    }
  });

  testWidgets('a time that opened is answered on its button', (tester) async {
    await tester.pumpRouted(const NotificationsView());

    // The row itself does not answer, only the button.
    await tester.tap(find.text('Abriu uma vaga'));
    await tester.pumpAndSettle();
    expect(find.byType(NotificationsView), findsOneWidget);
    verifyNever(() => viewModel.markRead(any()));

    await tapText(tester, l10n.notificationWaitlistAction);

    verify(() => viewModel.markRead('waitlist')).called(1);
    expect(routeShown('place espaco-dalia'), findsOneWidget);
  });

  testWidgets('a care reminder opens the place', (tester) async {
    await tester.pumpRouted(const NotificationsView());

    await tapText(tester, 'Hora de cuidar dos cílios');

    expect(routeShown('place atelie-iris'), findsOneWidget);
  });

  testWidgets('one without a place stays on the list', (tester) async {
    when(() => viewModel.state).thenReturn(
      NotificationsState.success([
        notifications.last.copyWith(placeSlug: null),
      ]),
    );
    await tester.pumpRouted(const NotificationsView());

    await tapText(tester, 'Hora de cuidar dos cílios');

    verify(() => viewModel.markRead('care')).called(1);
    expect(find.byType(NotificationsView), findsOneWidget);
  });

  testWidgets('older ones go under "antes", with the date', (tester) async {
    when(() => viewModel.state).thenReturn(
      NotificationsState.success([
        notifications.last.copyWith(
          sentAt: ZonedDateTime.local(
            EstablishmentTimeZone.saoPaulo,
            2026,
            11,
            3,
            9,
            5,
          ),
        ),
      ]),
    );
    await tester.pumpRouted(const NotificationsView());

    expect(find.text(l10n.notificationsEarlier), findsOneWidget);
    expect(find.text(l10n.notificationsToday), findsNothing);
    expect(find.text('03/11, 09:05'), findsOneWidget);
  });

  testWidgets('empty, it offers to choose what to receive', (tester) async {
    when(() => viewModel.state).thenReturn(const NotificationsState.empty());
    await tester.pumpRouted(const NotificationsView());

    expect(find.text(l10n.notificationsEmptyTitle), findsOneWidget);
    await tapText(tester, l10n.notificationsEmptyAction);
    expect(routeShown('notification-preferences'), findsOneWidget);
  });

  testWidgets('a guest is invited to sign in', (tester) async {
    when(() => viewModel.state).thenReturn(const NotificationsState.guest());
    await tester.pumpRouted(const NotificationsView());

    expect(find.text(l10n.notificationsGuestTitle), findsOneWidget);
    await tapText(tester, l10n.signInOrCreate);
    expect(routeShown('sign-in'), findsOneWidget);
  });

  testWidgets('back signed in, the guest gets the list again (rule 16)', (
    tester,
  ) async {
    when(() => viewModel.state).thenReturn(const NotificationsState.guest());
    final router = await tester.pumpRouted(const NotificationsView());
    await tapText(tester, l10n.signInOrCreate);
    verify(() => viewModel.load()).called(1);

    router.pop();
    await tester.pumpAndSettle();

    expect(find.byType(NotificationsView), findsOneWidget);
    verify(() => viewModel.load()).called(1);
  });

  testWidgets('offers a retry when it fails', (tester) async {
    when(() => viewModel.state)
        .thenReturn(const NotificationsState.failure(ServerFailure()));
    await tester.pumpRouted(const NotificationsView());

    expect(find.text(l10n.errorGenericTitle), findsOneWidget);
    await tester.tap(find.text(l10n.tryAgain));
    verify(() => viewModel.load()).called(2);
  });

  testWidgets('back goes to Início when there is nothing under it', (
    tester,
  ) async {
    final router = await tester.pumpRouted(const NotificationsView());

    await tester.tap(find.byIcon(HoreliaIcons.back));
    await tester.pumpAndSettle();

    expect(router.uri.path, '/home');
  });

  group('when each one came', () {
    ZonedDateTime at(int day, int hour, [int minute = 0]) =>
        ZonedDateTime.local(
          EstablishmentTimeZone.saoPaulo,
          2026,
          11,
          day,
          hour,
          minute,
        );

    test('today counts minutes, then hours', () {
      expect(formatNotificationTime(l10n, at(20, 10), nowUtc), 'Agora');
      // A clock a little ahead is still "now".
      expect(formatNotificationTime(l10n, at(20, 10, 2), nowUtc), 'Agora');
      expect(formatNotificationTime(l10n, at(20, 9, 59), nowUtc), 'Há 1 min');
      expect(formatNotificationTime(l10n, at(20, 9, 1), nowUtc), 'Há 59 min');
      expect(formatNotificationTime(l10n, at(20, 9), nowUtc), 'Há 1 h');
      expect(formatNotificationTime(l10n, at(20, 0, 30), nowUtc), 'Há 9 h');
    });

    test('the last six days say the weekday; before that, the date', () {
      expect(
        formatNotificationTime(l10n, at(19, 23, 50), nowUtc),
        'Quinta, 23:50',
      );
      expect(formatNotificationTime(l10n, at(14, 8), nowUtc), 'Sábado, 08:00');
      expect(formatNotificationTime(l10n, at(13, 8), nowUtc), '13/11, 08:00');
    });

    test('the groups follow the day of the place, not the hours elapsed', () {
      expect(
        notificationPeriod(at(20, 0, 1), nowUtc),
        NotificationPeriod.today,
      );
      expect(
        notificationPeriod(at(19, 23, 59), nowUtc),
        NotificationPeriod.thisWeek,
      );
      expect(
        notificationPeriod(at(14, 0), nowUtc),
        NotificationPeriod.thisWeek,
      );
      expect(
        notificationPeriod(at(13, 23, 59), nowUtc),
        NotificationPeriod.earlier,
      );
    });
  });

  group('spec 005', () {
    final offer = notifications[1].copyWith(hasOffer: true);
    final open = WaitlistOfferOpen(
      slug: 'espaco-dalia',
      serviceCodes: const ['escova'],
      day: ZonedDateTime.local(EstablishmentTimeZone.saoPaulo, 2026, 11, 21),
    );

    testWidgets('"Quero a vaga" opens the booking on the day of the time', (
      tester,
    ) async {
      when(() => viewModel.state)
          .thenReturn(NotificationsState.success([offer]));
      when(() => viewModel.takeOffer(offer)).thenAnswer((_) async => open);
      await tester.pumpRouted(const NotificationsView());

      await tapText(tester, l10n.notificationWaitlistAction);

      verify(() => viewModel.markRead(offer.id)).called(1);
      final day = Uri.encodeQueryComponent('2026-11-21T03:00:00.000Z');
      expect(routeShown('book services=escova&day=$day'), findsOneWidget);
    });

    group('while the time is read (rule 13)', () {
      setUp(() {
        registerFallbackValue(offer);
        when(() => viewModel.state).thenReturn(
          NotificationsState.success([
            notifications.first,
            offer,
          ], openingId: offer.id),
        );
      });

      testWidgets('back, the gesture and the top arrow stay', (tester) async {
        final router = await tester.pumpRouted(const NotificationsView());
        router.go('/home');
        await tester.pumpAndSettle();
        unawaited(router.push<void>('/start'));
        await tester.pumpAndSettle();

        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        await tester.tap(find.byIcon(HoreliaIcons.back));
        await tester.pumpAndSettle();

        expect(routeShown('home'), findsNothing);
        expect(find.byType(NotificationsView), findsOneWidget);
      });

      testWidgets('"Quero a vaga" and the other rows are off', (tester) async {
        await tester.pumpRouted(const NotificationsView());

        await tapText(tester, l10n.notificationWaitlistAction);
        await tapText(tester, 'Horário confirmado');

        verifyNever(() => viewModel.takeOffer(any()));
        verifyNever(() => viewModel.markRead(any()));
        expect(routeShown('appointment a1'), findsNothing);
        expect(find.byType(NotificationsView), findsOneWidget);
      });
    });

    testWidgets('a time that is no longer hers stays with why', (tester) async {
      when(() => viewModel.state)
          .thenReturn(NotificationsState.success([offer], offerExpired: true));
      when(() => viewModel.takeOffer(offer)).thenAnswer((_) async => null);
      await tester.pumpRouted(const NotificationsView());

      expect(
        find.textContaining(
          l10n.notificationOfferExpiredLead,
          findRichText: true,
        ),
        findsOneWidget,
      );
      await tapText(tester, l10n.notificationWaitlistAction);
      expect(find.byType(NotificationsView), findsOneWidget);
    });

    testWidgets('a time that did not load says so', (tester) async {
      when(() => viewModel.state).thenReturn(
        NotificationsState.success([
          offer,
        ], offerFailure: const NetworkFailure()),
      );
      await tester.pumpRouted(const NotificationsView());

      expect(
        find.textContaining(l10n.errorOfflineTitle, findRichText: true),
        findsOneWidget,
      );
    });

    testWidgets('a cancellation by the place opens the appointment', (
      tester,
    ) async {
      final cancelled = NotificationItem(
        id: 'c1',
        kind: NotificationKind.appointmentCancelledByEstablishment,
        title: 'Horário cancelado',
        body: 'Studio Bela Flor cancelou o seu horário de sexta.',
        sentAt: notifications.first.sentAt,
        appointmentId: 'a1',
      );
      when(() => viewModel.state)
          .thenReturn(NotificationsState.success([cancelled]));
      await tester.pumpRouted(const NotificationsView());

      expect(find.byIcon(HoreliaIcons.calendar), findsOneWidget);
      await tapText(tester, 'Horário cancelado');

      expect(routeShown('appointment a1'), findsOneWidget);
    });

    testWidgets('a cancellation with no appointment opens the past', (
      tester,
    ) async {
      final cancelled = NotificationItem(
        id: 'c1',
        kind: NotificationKind.appointmentCancelledByEstablishment,
        title: 'Horário cancelado',
        body: 'Studio Bela Flor cancelou o seu horário de sexta.',
        sentAt: notifications.first.sentAt,
      );
      when(() => viewModel.state)
          .thenReturn(NotificationsState.success([cancelled]));
      final router = await tester.pumpRouted(const NotificationsView());

      await tapText(tester, 'Horário cancelado');

      expect(router.uri.path, '/appointments');
      expect(router.uri.queryParameters['past'], 'true');
    });
  });

  group('the notices of spec 008', () {
    NotificationItem notice(
      NotificationKind kind, {
      String? appointmentId,
      String? mergeRequestId,
    }) => NotificationItem(
      id: kind.name,
      kind: kind,
      title: 'Título ${kind.name}',
      body: 'Texto do salão.',
      sentAt: notifications.first.sentAt,
      appointmentId: appointmentId,
      mergeRequestId: mergeRequestId,
    );

    for (final (kind, icon) in [
      (
        NotificationKind.appointmentBookedByEstablishment,
        HoreliaIcons.calendarAdd,
      ),
      (
        NotificationKind.appointmentRescheduledByEstablishment,
        HoreliaIcons.refresh,
      ),
    ]) {
      testWidgets('${kind.name} opens the appointment', (tester) async {
        when(() => viewModel.state).thenReturn(
          NotificationsState.success([notice(kind, appointmentId: 'a1')]),
        );
        await tester.pumpRouted(const NotificationsView());

        expect(find.byIcon(icon), findsOneWidget);
        await tapText(tester, 'Título ${kind.name}');

        expect(routeShown('appointment a1'), findsOneWidget);
        verify(() => viewModel.markRead(kind.name)).called(1);
      });

      testWidgets('${kind.name} with no appointment opens the list', (
        tester,
      ) async {
        when(() => viewModel.state)
            .thenReturn(NotificationsState.success([notice(kind)]));
        final router = await tester.pumpRouted(const NotificationsView());

        await tapText(tester, 'Título ${kind.name}');

        expect(router.uri.path, '/appointments');
        expect(router.uri.queryParameters['past'], isNull);
      });
    }

    testWidgets('the request of a salon opens CLI-47 over the list', (
      tester,
    ) async {
      const kind = NotificationKind.clientMergeRequest;
      when(() => viewModel.state).thenReturn(
        NotificationsState.success([notice(kind, mergeRequestId: 'r1')]),
      );
      await tester.pumpRouted(const NotificationsView());

      expect(find.byIcon(HoreliaIcons.document), findsOneWidget);
      await tapText(tester, 'Título ${kind.name}');

      expect(routeShown('merge-request r1 notifications'), findsOneWidget);
    });

    testWidgets('a request with no id opens nothing', (tester) async {
      const kind = NotificationKind.clientMergeRequest;
      when(() => viewModel.state)
          .thenReturn(NotificationsState.success([notice(kind)]));
      final router = await tester.pumpRouted(const NotificationsView());

      await tapText(tester, 'Título ${kind.name}');

      expect(router.uri.path, '/start');
      expect(find.byType(NotificationsView), findsOneWidget);
    });
  });
}
