import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/appointment_summary.dart';
import 'package:horelia_cliente/features/appointments/ui/view_models/appointments_state.dart';
import 'package:horelia_cliente/features/appointments/ui/view_models/appointments_view_model.dart';
import 'package:horelia_cliente/features/appointments/ui/views/appointments_view.dart';
import 'package:horelia_cliente/features/appointments/ui/widgets/appointment_pieces.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/my_review.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_ui/horelia_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/flow_e_fixtures.dart';
import '../../../../helpers/pump_app.dart';
import '../../../../helpers/pump_routed.dart';

class _MockViewModel extends MockCubit<AppointmentsState>
    implements AppointmentsViewModel;

void main() {
  late _MockViewModel viewModel;

  const upcoming = AppointmentsTab.upcoming;
  const past = AppointmentsTab.past;

  void show(AppointmentsState state) =>
      when(() => viewModel.state).thenReturn(state);

  setUp(() {
    registerFallbackValue(upcoming);
    viewModel = _MockViewModel();
    show(AppointmentsState.success(tab: upcoming, upcoming: upcomingList));
    when(() => viewModel.load()).thenAnswer((_) async {});
    when(() => viewModel.selectTab(any())).thenAnswer((_) async {});
    when(() => viewModel.confirmAttendance(any())).thenAnswer((_) async {});
    when(() => viewModel.leaveWaitlist(any())).thenAnswer((_) async => null);
    getIt.registerFactoryParam<AppointmentsViewModel, AppointmentsTab, void>(
      (_, _) => viewModel,
    );
  });

  tearDown(getIt.reset);

  testWidgets('loads on opening and shows the skeleton meanwhile', (
    tester,
  ) async {
    show(const AppointmentsState.loading(tab: upcoming));
    await tester.pumpRouted(const AppointmentsView());

    verify(() => viewModel.load()).called(1);
    expect(find.byType(HSkeleton), findsNWidgets(2));
    await tester.pump(HoreliaMotion.loadingDelay);
    expect(find.bySemanticsLabel(l10n.loading), findsOneWidget);
    expect(find.text(l10n.tabAppointments), findsOneWidget);
  });

  testWidgets('invites a guest to sign in', (tester) async {
    show(const AppointmentsState.guest(tab: upcoming));
    await tester.pumpRouted(const AppointmentsView());

    expect(find.text(l10n.appointmentsGuestTitle), findsOneWidget);
    await tester.tap(find.text(l10n.signInOrCreate));
    await tester.pumpAndSettle();

    expect(routeShown('sign-in'), findsOneWidget);
  });

  testWidgets('offers a retry when it fails', (tester) async {
    show(
      const AppointmentsState.failure(tab: upcoming, failure: NetworkFailure()),
    );
    await tester.pumpRouted(const AppointmentsView());

    expect(find.text(l10n.errorOfflineTitle), findsOneWidget);
    await tester.tap(find.text(l10n.tryAgain));

    verify(() => viewModel.load()).called(2);
  });

  testWidgets('with nothing booked, leads to Descobrir', (tester) async {
    show(const AppointmentsState.empty(tab: upcoming));
    final router = await tester.pumpRouted(const AppointmentsView());

    expect(find.text(l10n.appointmentsEmptyTitle), findsOneWidget);
    expect(find.text(l10n.appointmentsEmptyMessage), findsOneWidget);
    await tester.tap(find.text(l10n.appointmentsEmptyAction));
    await tester.pumpAndSettle();

    expect(router.uri.path, '/discover');
  });

  testWidgets('says the past is empty in its own words', (tester) async {
    show(const AppointmentsState.empty(tab: past));
    await tester.pumpRouted(const AppointmentsView(tab: past));

    expect(find.text(l10n.appointmentsPastEmptyTitle), findsOneWidget);
    expect(find.text(l10n.appointmentsEmptyTitle), findsNothing);
  });

  group('what is to come', () {
    testWidgets('shows each appointment with its day, place and status', (
      tester,
    ) async {
      await tester.pumpRouted(const AppointmentsView());

      expect(find.byType(HAppointmentCard), findsNWidgets(2));
      expect(find.text('SEX'), findsOneWidget);
      expect(find.text('13'), findsOneWidget);
      expect(find.text('Studio Bela Flor'), findsOneWidget);
      expect(find.text('Escova modelada · Manicure em gel'), findsNWidgets(2));
      expect(find.text(l10n.statusConfirmed), findsNWidgets(2));
      // Only the appointment the place asked about has the question.
      expect(find.text(l10n.appointmentAttendanceQuestion), findsOneWidget);
      expect(
        find.bySemanticsLabel(
          l10n.appointmentCardLabel(
            'Sexta, 13 de novembro',
            '15:00',
            'Studio Bela Flor',
            'Escova modelada e Manicure em gel',
            l10n.statusConfirmed,
          ),
        ),
        findsOneWidget,
      );
    });

    testWidgets('opens an appointment', (tester) async {
      await tester.pumpRouted(const AppointmentsView());

      await tester.tap(find.text('Studio Bela Flor'));
      await tester.pumpAndSettle();

      expect(routeShown('appointment friday'), findsOneWidget);
    });

    testWidgets('confirms her presence from the card', (tester) async {
      await tester.pumpRouted(const AppointmentsView());

      await tester.tap(find.text(l10n.appointmentConfirmAttendance));

      verify(() => viewModel.confirmAttendance(friday.id)).called(1);
    });

    testWidgets('shows the ring while it confirms and why it failed', (
      tester,
    ) async {
      show(
        AppointmentsState.success(
          tab: upcoming,
          upcoming: upcomingList,
          confirmingId: friday.id,
          actionFailure: const ServerFailure(),
        ),
      );
      await tester.pumpRouted(const AppointmentsView());

      expect(find.text(l10n.appointmentConfirmingAttendance), findsOneWidget);
      expect(find.byType(HRing), findsOneWidget);
      expect(
        find.textContaining(l10n.appointmentAttendanceFailedLead),
        findsOneWidget,
      );
    });

    testWidgets('shows the day she is on the waitlist for', (tester) async {
      await tester.pumpRouted(const AppointmentsView());

      expect(find.text(l10n.appointmentsWaitlistTitle), findsOneWidget);
      expect(find.text('Espaço Dália · Limpeza de pele'), findsOneWidget);
      expect(find.text('Sáb, 14 nov · manhã ou tarde'), findsOneWidget);
    });

    testWidgets('says who she waits for, when she chose someone', (
      tester,
    ) async {
      show(
        AppointmentsState.success(
          tab: upcoming,
          upcoming: upcomingList.copyWith(
            waitlist: [saturday.copyWith(professionalName: 'Lívia')],
          ),
        ),
      );
      await tester.pumpRouted(const AppointmentsView());

      expect(
        find.text('Sáb, 14 nov · manhã ou tarde · com Lívia'),
        findsOneWidget,
      );
    });

    testWidgets('leaving the waitlist asks first', (tester) async {
      await tester.pumpRouted(const AppointmentsView());

      await tester.tap(
        find.bySemanticsLabel(l10n.waitlistLeaveLabel('Espaço Dália')),
      );
      await tester.pumpAndSettle();
      expect(find.text(l10n.waitlistLeaveTitle), findsOneWidget);
      expect(
        find.text(
          l10n.waitlistLeaveMessage(
            'Limpeza de pele',
            'Espaço Dália',
            'sáb, 14 nov',
          ),
        ),
        findsOneWidget,
      );

      // The main action keeps her on the list.
      await tester.tap(find.text(l10n.waitlistStay));
      await tester.pumpAndSettle();
      verifyNever(() => viewModel.leaveWaitlist(any()));

      await tester.tap(
        find.bySemanticsLabel(l10n.waitlistLeaveLabel('Espaço Dália')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.waitlistLeaveConfirm));
      await tester.pumpAndSettle();
      verify(() => viewModel.leaveWaitlist(saturday.id)).called(1);
      expect(find.text(l10n.waitlistLeaveTitle), findsNothing);
    });

    testWidgets('says when leaving the waitlist did not work', (tester) async {
      when(() => viewModel.leaveWaitlist(any()))
          .thenAnswer((_) async => const NetworkFailure());
      await tester.pumpRouted(const Scaffold(body: AppointmentsView()));

      await tester.tap(
        find.bySemanticsLabel(l10n.waitlistLeaveLabel('Espaço Dália')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.waitlistLeaveConfirm));
      await tester.pumpAndSettle();

      expect(find.textContaining(l10n.waitlistLeaveFailedLead), findsOneWidget);
    });
  });

  group('while it leaves the waitlist (rule 13)', () {
    setUp(
      () => show(
        AppointmentsState.success(
          tab: upcoming,
          upcoming: upcomingList,
          leavingId: saturday.id,
        ),
      ),
    );

    testWidgets('"Sair da lista" does not ask again', (tester) async {
      await tester.pumpRouted(const AppointmentsView());

      await tester.tap(
        find.bySemanticsLabel(l10n.waitlistLeaveLabel('Espaço Dália')),
      );
      await tester.pumpAndSettle();

      expect(find.text(l10n.waitlistLeaveTitle), findsNothing);
      verifyNever(() => viewModel.leaveWaitlist(any()));
    });

    testWidgets('back does not leave the screen', (tester) async {
      final router = await tester.pumpRouted(const AppointmentsView());
      router.go('/home');
      await tester.pumpAndSettle();
      unawaited(router.push<void>('/start'));
      await tester.pumpAndSettle();

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(routeShown('home'), findsNothing);
      expect(find.text(l10n.tabAppointments), findsOneWidget);
    });
  });

  group('what is over', () {
    setUp(() => show(AppointmentsState.success(tab: past, past: pastList)));

    testWidgets('shows the date, who attended and the price', (tester) async {
      await tester.pumpRouted(const AppointmentsView(tab: past));

      expect(find.byType(HPastAppointmentCard), findsNWidgets(3));
      expect(find.text('2 de nov.'), findsOneWidget);
      expect(find.text('19 de out.'), findsOneWidget);
      expect(
        find.text(
          l10n.appointmentWithPrice(
            'Ana Paula e Bianca',
            const Money.fromReais(145).format(),
          ),
        ),
        findsNWidgets(3),
      );
      expect(find.text(l10n.appointmentStatusCancelledByYou), findsOneWidget);
      // One to rate, one already rated.
      expect(find.text(l10n.appointmentReview), findsOneWidget);
      expect(
        find.bySemanticsLabel(l10n.appointmentReviewedLabel(5)),
        findsOneWidget,
      );
    });

    testWidgets('books again at the place', (tester) async {
      await tester.pumpRouted(const AppointmentsView(tab: past));

      await tester.tap(find.text(l10n.appointmentBookAgain).first);
      await tester.pumpAndSettle();

      expect(routeShown('place studio-bela-flor'), findsOneWidget);
    });

    testWidgets('opens the review of a visit', (tester) async {
      await tester.pumpRouted(const AppointmentsView(tab: past));

      await tester.tap(find.text(l10n.appointmentReview));
      await tester.pumpAndSettle();

      expect(routeShown('review done'), findsOneWidget);
    });
  });

  testWidgets('the other list is another address', (tester) async {
    final router = await tester.pumpRouted(const AppointmentsView());

    await tester.tap(find.text(l10n.appointmentsPast));
    await tester.pumpAndSettle();

    expect(router.uri.path, '/appointments');
    expect(router.uri.queryParameters['past'], 'true');
  });

  testWidgets('follows the list the address asks for', (tester) async {
    final chosen = <AppointmentsTab>[];
    Widget content(AppointmentsTab tab) => MaterialApp(
      theme: HoreliaTheme.light(),
      locale: const Locale('pt', 'BR'),
      supportedLocales: const [Locale('pt', 'BR')],
      localizationsDelegates: appLocalizationsDelegates,
      home: Scaffold(
        body: BlocProvider<AppointmentsViewModel>.value(
          value: viewModel,
          child: AppointmentsContent(
            tab: tab,
            onTabSelected: chosen.add,
            loadOnOpen: false,
          ),
        ),
      ),
    );

    await tester.pumpWidget(content(upcoming));
    verifyNever(() => viewModel.load());

    await tester.tap(find.text(l10n.appointmentsPast));
    expect(chosen, [past]);

    await tester.pumpWidget(content(past));
    verify(() => viewModel.selectTab(past)).called(1);
  });

  testWidgets('the past says how each one ended (spec 005)', (tester) async {
    show(
      AppointmentsState.success(
        tab: past,
        past: [
          // The database says none of them can be reviewed.
          done.copyWith(
            id: 'p1',
            status: AppointmentStatus.noShow,
            canReview: false,
          ),
          done.copyWith(
            id: 'p2',
            status: AppointmentStatus.cancelledByEstablishment,
            canReview: false,
          ),
          done.copyWith(
            id: 'p3',
            status: AppointmentStatus.awaitingClose,
            canReview: false,
          ),
        ],
      ),
    );
    await tester.pumpRouted(const AppointmentsView(tab: past));

    expect(find.text(l10n.appointmentStatusNoShow), findsOneWidget);
    expect(find.text(l10n.appointmentStatusCancelledByPlace), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text(l10n.appointmentStatusAwaitingClose),
      200,
    );
    expect(find.text(l10n.appointmentStatusAwaitingClose), findsOneWidget);
    // None of them can be rated.
    expect(find.text(l10n.appointmentReview), findsNothing);
  });

  testWidgets('the past shows her review in each situation (spec 007)', (
    tester,
  ) async {
    MyReviewSummary summary(MyReviewStatus status) => MyReviewSummary(
      id: 'r-${status.name}',
      status: status,
      rating: 3,
      publishedAt: november(3, 10),
      takenDownReason: 'Tinha o telefone de outra pessoa.',
      replacedByPublishedAt: november(9, 10),
    );
    show(
      AppointmentsState.success(
        tab: past,
        past: [
          done,
          done.copyWith(
            id: 'p1',
            canReview: false,
            rating: 3,
            review: summary(MyReviewStatus.published),
          ),
          done.copyWith(
            id: 'p2',
            canReview: false,
            review: summary(MyReviewStatus.replaced),
          ),
          done.copyWith(
            id: 'p3',
            canReview: false,
            review: summary(MyReviewStatus.takenDown),
          ),
          done.copyWith(
            id: 'p4',
            status: AppointmentStatus.noShow,
            canReview: false,
            review: summary(MyReviewStatus.cancelledNoShow),
          ),
        ],
      ),
    );
    await tester.pumpRouted(const AppointmentsView(tab: past));

    // Only the first can be reviewed, as the database says.
    expect(find.text(l10n.appointmentReview), findsOneWidget);
    expect(find.bySemanticsLabel(l10n.appointmentReviewedLabel(3)), findsOne);
    for (final text in [
      l10n.reviewReplaced('9 de nov.'),
      l10n.reviewTakenDown('Tinha o telefone de outra pessoa.'),
      l10n.appointmentStatusNoShow,
    ]) {
      await tester.scrollUntilVisible(find.text(text), 200);
      expect(find.text(text), findsOneWidget);
    }
    // A missed visit says nothing of the review.
    expect(
      appointmentReviewNote(
        l10n,
        HoreliaColors.light,
        done.copyWith(review: summary(MyReviewStatus.cancelledNoShow)),
      ),
      isNull,
    );
  });

  group('booked by the salon (spec 008)', () {
    Widget large(Widget child) => Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: const TextScaler.linear(2)),
        child: child,
      ),
    );

    final bySalon = upcomingList.copyWith(
      appointments: [
        upcomingList.appointments.first.copyWith(bookedByEstablishment: true),
        ...upcomingList.appointments.skip(1),
      ],
    );

    testWidgets('only its card carries the tag, read aloud with it', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      show(AppointmentsState.success(tab: upcoming, upcoming: bySalon));
      await tester.pumpRouted(const AppointmentsView());

      expect(find.text(l10n.appointmentBySalon), findsOneWidget);
      expect(find.text(l10n.statusConfirmed), findsNWidgets(2));
      expect(
        find.bySemanticsLabel(
          l10n.appointmentCardBySalonLabel(
            l10n.appointmentCardLabel(
              'Sexta, 13 de novembro',
              '15:00',
              'Studio Bela Flor',
              'Escova modelada e Manicure em gel',
              l10n.statusConfirmed,
            ),
          ),
        ),
        findsOneWidget,
      );
      semantics.dispose();
    });

    testWidgets('the card fits with the text at 200%', (tester) async {
      show(AppointmentsState.success(tab: upcoming, upcoming: bySalon));
      await tester.pumpRouted(large(const AppointmentsView()));

      expect(find.text(l10n.appointmentBySalon), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a past visit the salon booked keeps the tag', (tester) async {
      show(
        AppointmentsState.success(
          tab: past,
          past: [
            pastList.first.copyWith(bookedByEstablishment: true),
            ...pastList.skip(1),
          ],
        ),
      );
      await tester.pumpRouted(large(const AppointmentsView(tab: past)));

      expect(find.text(l10n.appointmentBySalon), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('none of hers carries it', (tester) async {
      await tester.pumpRouted(const AppointmentsView());

      expect(find.text(l10n.appointmentBySalon), findsNothing);
    });
  });
}
