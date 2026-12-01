import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/app/widgets/failure_view.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/appointment_summary.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/waitlist_item.dart';
import 'package:horelia_cliente/features/appointments/ui/view_models/appointment_detail_state.dart';
import 'package:horelia_cliente/features/appointments/ui/view_models/appointment_detail_view_model.dart';
import 'package:horelia_cliente/features/booking/booking_di.dart';
import 'package:horelia_cliente/features/booking/ui/view_models/waitlist_state.dart';
import 'package:horelia_cliente/features/booking/ui/view_models/waitlist_view_model.dart';
import 'package:horelia_cliente/features/booking/ui/views/booking_done_view.dart';
import 'package:horelia_cliente/features/booking/ui/views/waitlist_view.dart';
import 'package:horelia_cliente/features/permissions/domain/entities/permission_kind.dart';
import 'package:horelia_cliente/features/permissions/ui/view_models/permission_state.dart';
import 'package:horelia_cliente/features/permissions/ui/view_models/permission_view_model.dart';
import 'package:horelia_cliente/features/push/domain/entities/notification_offer.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_ui/horelia_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/flow_c_fixtures.dart';
import '../../../../helpers/flow_d_fixtures.dart';
import '../../../../helpers/flow_e_fixtures.dart';
import '../../../../helpers/pump_app.dart';
import '../../../../helpers/pump_routed.dart';

class _Detail extends MockCubit<AppointmentDetailState>
    implements AppointmentDetailViewModel;

class _Waitlist extends MockCubit<WaitlistState> implements WaitlistViewModel;

class _Permission extends MockCubit<PermissionState>
    implements PermissionViewModel;

void main() {
  const offline = NetworkFailure();

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  tearDown(getIt.reset);

  group('the result of a booking (CLI-35)', () {
    late _Detail viewModel;
    late _Permission permission;
    late PermissionKind? askedKind;
    late OfferMoment? askedMoment;
    final booked = appointmentAt(november(13, 15), id: 'novo');

    void show(AppointmentDetailState state) =>
        when(() => viewModel.state).thenReturn(state);

    setUp(() {
      viewModel = _Detail();
      permission = _Permission();
      askedKind = null;
      askedMoment = null;
      show(AppointmentDetailState.success(appointment: booked));
      when(() => viewModel.load()).thenAnswer((_) async {});
      when(() => viewModel.addToCalendar(any()))
          .thenAnswer((_) async => CalendarAdd.opened);
      // She answered the notifications before: nothing is asked.
      when(() => permission.state).thenReturn(const PermissionState.success());
      when(() => permission.check(entryHasCaller: any(named: 'entryHasCaller')))
          .thenAnswer((_) async {});
      when(() => permission.allow()).thenAnswer((_) async {});
      getIt
        ..registerFactoryParam<AppointmentDetailViewModel, String, void>(
          (_, _) => viewModel,
        )
        ..registerFactoryParam<
          PermissionViewModel,
          PermissionKind,
          OfferMoment?
        >((kind, moment) {
          askedKind = kind;
          askedMoment = moment;
          return permission;
        });
    });

    Future<GoRouter> open(WidgetTester tester) =>
        tester.pumpRouted(const BookingDoneView(id: 'novo'));

    testWidgets('loads the appointment and waits for it', (tester) async {
      show(const AppointmentDetailState.loading());
      await open(tester);

      verify(() => viewModel.load()).called(1);
      // A quick answer shows nothing; a slow one, the shape of the result.
      expect(find.bySemanticsLabel(l10n.loading), findsNothing);
      await tester.pump(HoreliaMotion.loadingDelay);
      expect(find.bySemanticsLabel(l10n.loading), findsOneWidget);
      expect(find.byType(HSkeleton), findsWidgets);
      expect(find.byType(HBrandLoader), findsNothing);
    });

    testWidgets('offers to try again, or the list when it is not hers', (
      tester,
    ) async {
      show(const AppointmentDetailState.failure(offline));
      await open(tester);
      clearInteractions(viewModel);
      await tap(tester, find.text(l10n.tryAgain));
      verify(() => viewModel.load()).called(1);

      show(const AppointmentDetailState.failure(NotFoundFailure()));
      await tester.pumpWidget(const SizedBox());
      final router = await open(tester);
      expect(find.text(l10n.appointmentNotFoundTitle), findsOneWidget);
      await tap(tester, find.text(l10n.appointmentsSeeMine));
      expect(router.uri.path, '/appointments');
    });

    testWidgets('says the time is booked, with the ticket and the reminder', (
      tester,
    ) async {
      final router = await open(tester);

      expect(find.text(l10n.bookingDoneTitle), findsOneWidget);
      expect(
        find.text(l10n.bookingDoneMessage('Studio Bela Flor')),
        findsOneWidget,
      );
      expect(find.text('13 de novembro'), findsOneWidget);
      expect(
        find.bySemanticsLabel(l10n.appointmentReminderLabel('24 h antes')),
        findsOneWidget,
      );

      await tap(tester, find.text(l10n.bookingAddToCalendar));
      verify(() => viewModel.addToCalendar(any())).called(1);

      await tap(tester, find.text(l10n.appointmentReminderChange));
      expect(routeShown('reminder novo'), findsOneWidget);
      router.pop();
      await tester.pumpAndSettle();

      await tap(tester, find.text(l10n.appointmentDirections));
      expect(routeShown('place ${booked.place.slug}'), findsOneWidget);
    });

    testWidgets('says who attends as the agenda assigned, with no preference', (
      tester,
    ) async {
      // She booked "sem preferência"; the agenda chose Juliana (spec 005).
      show(
        AppointmentDetailState.success(
          appointment: booked.copyWith(
            services: [
              for (final service in booked.services)
                service.copyWith(professionalName: 'Juliana'),
            ],
          ),
        ),
      );
      await open(tester);

      expect(find.textContaining('Juliana', findRichText: true), findsWidgets);
      expect(
        find.textContaining('Ana Paula', findRichText: true),
        findsNothing,
      );
    });

    for (final status in [
      AppointmentStatus.attendanceConfirmed,
      AppointmentStatus.completed,
      AppointmentStatus.cancelledByClient,
      AppointmentStatus.cancelledByEstablishment,
      AppointmentStatus.noShow,
      AppointmentStatus.awaitingClose,
    ]) {
      testWidgets('opens an appointment that is ${status.name} on its screen', (
        tester,
      ) async {
        whenListen(
          viewModel,
          Stream.value(
            AppointmentDetailState.success(
              appointment: booked.copyWith(status: status),
            ),
          ),
          initialState: const AppointmentDetailState.loading(),
        );
        final router = await open(tester);
        await tester.pumpAndSettle();

        expect(find.text(l10n.bookingDoneTitle), findsNothing);
        expect(routeShown('appointment novo'), findsOneWidget);
        // In place of the result: back does not return to it.
        expect(router.canPop(), isFalse);
      });
    }

    testWidgets('invites a guest to sign in and loads again after', (
      tester,
    ) async {
      show(const AppointmentDetailState.failure(UnauthenticatedFailure()));
      final router = await open(tester);
      clearInteractions(viewModel);

      expect(find.byType(AccountOnlyView), findsOneWidget);
      expect(find.text(l10n.appointmentNotFoundTitle), findsNothing);
      await tap(tester, find.text(l10n.signInOrCreate));
      expect(routeShown('sign-in'), findsOneWidget);
      router.pop();
      await tester.pumpAndSettle();

      verify(() => viewModel.load()).called(1);
    });

    testWidgets('asks for notifications once when she never answered', (
      tester,
    ) async {
      when(() => permission.state).thenReturn(const PermissionState.initial());
      await open(tester);

      verify(() => permission.check()).called(1);
      expect(askedKind, PermissionKind.notifications);
      expect(askedMoment, OfferMoment.booked);
      expect(find.text(l10n.bookingDoneTitle), findsOneWidget);
      expect(find.text(l10n.notificationsTitle), findsOneWidget);
      expect(find.byType(HNotificationsIllustration), findsOneWidget);

      await tap(tester, find.text(l10n.notNow));
      await tap(tester, find.text(l10n.notificationsAllow));
      verify(() => permission.skip()).called(1);
      verify(() => permission.allow()).called(1);
    });

    testWidgets('asks nothing once notifications were answered', (
      tester,
    ) async {
      await open(tester);

      expect(find.text(l10n.bookingDoneTitle), findsOneWidget);
      expect(find.text(l10n.notificationsTitle), findsNothing);
    });

    testWidgets('leads to Agendamentos and to Início', (tester) async {
      var router = await open(tester);
      await tap(tester, find.text(l10n.appointmentsSeeMine));
      expect(router.uri.path, '/appointments');

      await tester.pumpWidget(const SizedBox());
      router = await open(tester);
      await tap(tester, find.text(l10n.backToHome));
      expect(router.uri.path, '/home');
    });

    testWidgets('"Pôr no calendário" that cannot open says so (FR-071)', (
      tester,
    ) async {
      when(() => viewModel.addToCalendar(any()))
          .thenAnswer((_) async => CalendarAdd.unavailable);
      await open(tester);

      await tap(tester, find.text(l10n.bookingAddToCalendar));

      expect(find.text(l10n.calendarUnavailable), findsOneWidget);
    });

    testWidgets('no "Pôr no calendário" when it cannot be added', (
      tester,
    ) async {
      show(
        AppointmentDetailState.success(
          appointment: booked,
          canAddToCalendar: false,
        ),
      );
      await open(tester);

      expect(find.text(l10n.bookingAddToCalendar), findsNothing);
      expect(find.text(l10n.appointmentDirections), findsOneWidget);
    });
  });

  group('the waitlist (CLI-36)', () {
    late _Waitlist viewModel;
    late WaitlistArgs? args;

    void show(WaitlistState state) =>
        when(() => viewModel.state).thenReturn(state);

    setUp(() {
      registerFallbackValue(november(14));
      viewModel = _Waitlist();
      args = null;
      show(waitlistOfSaturday);
      when(() => viewModel.load()).thenAnswer((_) async {});
      when(() => viewModel.join()).thenAnswer((_) async => WaitlistJoin.failed);
      getIt.registerFactoryParam<WaitlistViewModel, WaitlistArgs, void>((
        given,
        _,
      ) {
        args = given;
        return viewModel;
      });
    });

    Future<GoRouter> open(WidgetTester tester) => tester.pumpRouted(
      WaitlistView(
        slug: belaFlor.slug,
        services: const ['escova', 'manicure'],
        dayUtc: november(14).utc,
      ),
    );

    testWidgets('loads what the link brings and waits for it', (tester) async {
      show(const WaitlistState.loading());
      await open(tester);

      verify(() => viewModel.load()).called(1);
      expect(args?.slug, belaFlor.slug);
      expect(args?.serviceCodes, ['escova', 'manicure']);
      expect(args?.dayUtc, november(14).utc);
      await tester.pump(HoreliaMotion.loadingDelay);
      expect(find.bySemanticsLabel(l10n.loading), findsOneWidget);
      expect(find.byType(HSkeleton), findsWidgets);
      expect(find.byType(HBrandLoader), findsNothing);
    });

    testWidgets('offers to try again, or Descobrir when the place is gone', (
      tester,
    ) async {
      show(const WaitlistState.failure(offline));
      await open(tester);
      clearInteractions(viewModel);
      await tap(tester, find.text(l10n.tryAgain));
      verify(() => viewModel.load()).called(1);

      show(const WaitlistState.failure(NotFoundFailure()));
      await tester.pumpWidget(const SizedBox());
      final router = await open(tester);
      await tap(tester, find.text(l10n.bookingSeePlaces));
      expect(router.uri.path, '/discover');
    });

    testWidgets('marks days and parts of the day and joins', (tester) async {
      await open(tester);

      expect(find.text(l10n.waitlistTitle), findsOneWidget);
      expect(find.text('Escova modelada e Manicure em gel'), findsOneWidget);
      expect(
        tester.widget<HChip>(find.widgetWithText(HChip, 'Sáb, 14')).selected,
        isTrue,
      );

      await tap(tester, find.widgetWithText(HChip, 'Seg, 16'));
      await tap(
        tester,
        find.widgetWithText(HChip, l10n.periodTitle('evening')),
      );
      await tap(tester, find.widgetWithText(HButton, l10n.waitlistJoin));

      verify(() => viewModel.toggleDay(november(16))).called(1);
      verify(() => viewModel.togglePeriod(DayPart.evening)).called(1);
      verify(() => viewModel.join()).called(1);
    });

    testWidgets('asks for a day and a part of the day before joining', (
      tester,
    ) async {
      show(waitlistOfSaturday.copyWith(periods: const []));
      await open(tester);

      expect(find.text(l10n.waitlistNeedsChoice), findsOneWidget);
      expect(tester.widget<HButton>(find.byType(HButton)).onPressed, isNull);
    });

    testWidgets('shows why joining did not work, and the button busy', (
      tester,
    ) async {
      show(waitlistOfSaturday.copyWith(failure: offline, submitting: true));
      await open(tester);
      // At the end of the list, right above the action bar.
      await tester.ensureVisible(
        find.textContaining(
          l10n.errorOfflineTitle,
          findRichText: true,
          skipOffstage: false,
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.textContaining(l10n.errorOfflineTitle, findRichText: true),
        findsOneWidget,
      );
      expect(tester.widget<HButton>(find.byType(HButton)).loading, isTrue);
    });

    testWidgets('sends a guest to sign in over the list', (tester) async {
      when(() => viewModel.join())
          .thenAnswer((_) async => WaitlistJoin.needsSignIn);
      await open(tester);

      await tap(tester, find.widgetWithText(HButton, l10n.waitlistJoin));

      expect(routeShown('sign-in'), findsOneWidget);
    });

    testWidgets('goes to Agendamentos once on the list', (tester) async {
      whenListen(
        viewModel,
        Stream<WaitlistState>.value(const WaitlistState.done()),
        initialState: waitlistOfSaturday,
      );
      final router = await open(tester);
      await tester.pumpAndSettle();

      expect(router.uri.path, '/appointments');
    });

    testWidgets('goes back to the place when opened by a link', (tester) async {
      final router = await open(tester);

      await tap(tester, find.byTooltip(l10n.back));

      expect(router.uri.path, '/places/${belaFlor.slug}');
    });
  });
}
