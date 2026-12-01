import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/appointment.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/appointment_summary.dart';
import 'package:horelia_cliente/features/appointments/domain/repositories/appointments_repository.dart';
import 'package:horelia_cliente/features/appointments/ui/view_models/cancel_state.dart';
import 'package:horelia_cliente/features/appointments/ui/view_models/cancel_view_model.dart';
import 'package:horelia_cliente/features/appointments/ui/views/cancel_view.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_ui/horelia_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/flow_e_fixtures.dart';
import '../../../../helpers/pump_app.dart';
import '../../../../helpers/pump_routed.dart';

class _MockViewModel extends MockCubit<CancelState> implements CancelViewModel;

void main() {
  late _MockViewModel viewModel;

  void show(CancelState state) => when(() => viewModel.state).thenReturn(state);

  setUp(() {
    registerFallbackValue(CancelReason.other);
    viewModel = _MockViewModel();
    show(CancelState.success(appointment: friday, late: false));
    when(() => viewModel.load()).thenAnswer((_) async {});
    when(() => viewModel.cancel()).thenAnswer((_) async {});
    getIt
      ..registerFactoryParam<CancelViewModel, String, Appointment?>(
        (_, _) => viewModel,
      )
      ..registerSingleton<Clock>(wednesday);
  });

  tearDown(getIt.reset);

  /// The sheet at the bottom of a screen, as its route shows it.
  Future<GoRouter> open(WidgetTester tester) => tester.pumpRouted(
    Scaffold(
      body: Align(
        alignment: Alignment.bottomCenter,
        child: CancelView(id: friday.id, appointment: friday),
      ),
    ),
  );

  /// The screen over another one, as the appointment opens it.
  Future<GoRouter> openOverHome(WidgetTester tester) async {
    final router = await open(tester);
    router.go('/home');
    await tester.pumpAndSettle();
    unawaited(router.push<void>('/start'));
    await tester.pumpAndSettle();
    return router;
  }

  testWidgets('shows the skeleton while the appointment loads', (tester) async {
    show(const CancelState.loading());
    await open(tester);

    verify(() => viewModel.load()).called(1);
    await tester.pump(HoreliaMotion.loadingDelay);
    expect(find.bySemanticsLabel(l10n.loading), findsOneWidget);
    expect(find.byType(HSkeleton), findsWidgets);
    expect(find.byType(HLoadingView), findsNothing);
    expect(find.text(l10n.cancelTitle), findsNothing);
  });

  testWidgets('offers a retry, or to keep the appointment, when it fails', (
    tester,
  ) async {
    show(const CancelState.failure(NetworkFailure()));
    final router = await open(tester);

    expect(find.text(l10n.errorOfflineTitle), findsOneWidget);
    await tester.tap(find.text(l10n.tryAgain));
    verify(() => viewModel.load()).called(2);

    // Nothing behind the sheet here: keeping goes to the appointment.
    await tester.tap(find.text(l10n.cancelKeep));
    await tester.pumpAndSettle();
    expect(router.uri.path, '/appointments/friday');
  });

  group('within the notice', () {
    testWidgets('says when it is and that the slot goes back', (tester) async {
      await open(tester);

      expect(find.text(l10n.cancelTitle), findsOneWidget);
      expect(
        find.text(
          l10n.cancelWhen('Sexta, 13 de novembro', '15:00', 'Studio Bela Flor'),
        ),
        findsOneWidget,
      );
      expect(find.textContaining(l10n.cancelWithinLead), findsOneWidget);
      expect(find.byType(HChip), findsNWidgets(CancelReason.values.length));
    });

    testWidgets('picks a reason', (tester) async {
      show(
        CancelState.success(
          appointment: friday,
          late: false,
          reason: CancelReason.unforeseen,
        ),
      );
      await open(tester);

      final chosen = tester.widget<HChip>(
        find.widgetWithText(HChip, l10n.cancelReason('unforeseen')),
      );
      expect(chosen.selected, isTrue);

      await tester.tap(find.text(l10n.cancelReason('changedMind')));
      verify(() => viewModel.selectReason(CancelReason.changedMind)).called(1);
    });

    testWidgets('the main action keeps the appointment', (tester) async {
      final router = await open(tester);

      await tester.tap(find.widgetWithText(HButton, l10n.cancelKeep));
      await tester.pumpAndSettle();

      expect(router.uri.path, '/appointments/friday');
      verifyNever(() => viewModel.cancel());
    });

    testWidgets('only the red action cancels', (tester) async {
      await open(tester);

      final cancel = tester.widget<HButton>(
        find.widgetWithText(HButton, l10n.cancelConfirm),
      );
      expect(cancel.danger, isTrue);
      await tester.tap(find.text(l10n.cancelConfirm));

      verify(() => viewModel.cancel()).called(1);
    });

    testWidgets('prefers to reschedule', (tester) async {
      await open(tester);

      await tester.tap(find.text(l10n.cancelPreferReschedule));
      await tester.pumpAndSettle();

      expect(routeShown('reschedule friday'), findsOneWidget);
    });

    testWidgets('shows the ring while it cancels and why it failed', (
      tester,
    ) async {
      show(
        CancelState.success(
          appointment: friday,
          late: false,
          submitting: true,
          failure: const ServerFailure(),
        ),
      );
      await open(tester);

      expect(find.text(l10n.cancelConfirming), findsOneWidget);
      expect(find.textContaining(l10n.cancelFailedLead), findsOneWidget);
      // While it cancels the other ways out are off.
      await tester.tap(find.text(l10n.cancelPreferReschedule));
      await tester.pumpAndSettle();
      expect(routeShown('reschedule friday'), findsNothing);
    });
  });

  testWidgets('holds the reasons and "Manter" while it cancels', (
    tester,
  ) async {
    show(
      CancelState.success(
        appointment: friday,
        late: false,
        reason: CancelReason.unforeseen,
        submitting: true,
      ),
    );
    final router = await openOverHome(tester);

    await tester.tap(find.text(l10n.cancelReason('other')));
    await tester.tap(find.text(l10n.cancelKeep));
    await tester.pumpAndSettle();

    verifyNever(() => viewModel.selectReason(any()));
    expect(find.text(l10n.cancelConfirming), findsOneWidget);
    expect(router.canPop(), isTrue);
  });

  testWidgets('holds the sheet while it cancels', (tester) async {
    show(
      CancelState.success(appointment: friday, late: false, submitting: true),
    );
    final router = await openOverHome(tester);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.text(l10n.cancelConfirming), findsOneWidget);
    expect(routeShown('home'), findsNothing);
    expect(router.canPop(), isTrue);
  });

  group('dragged down, as the sheet of its route', () {
    Future<void> openSheet(WidgetTester tester) async {
      await tester.pumpApp(
        Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => showModalBottomSheet<void>(
                context: context,
                isScrollControlled: true,
                builder: (_) => BlocProvider<CancelViewModel>.value(
                  value: viewModel,
                  child: CancelContent(id: friday.id, clock: wednesday),
                ),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
    }

    testWidgets('stays while it cancels', (tester) async {
      show(
        CancelState.success(appointment: friday, late: false, submitting: true),
      );
      await openSheet(tester);

      await tester.drag(find.text(l10n.cancelTitle), const Offset(0, 600));
      await tester.pumpAndSettle();

      expect(find.text(l10n.cancelConfirming), findsOneWidget);
    });

    testWidgets('closes otherwise', (tester) async {
      await openSheet(tester);

      await tester.drag(find.text(l10n.cancelTitle), const Offset(0, 600));
      await tester.pumpAndSettle();

      expect(find.text(l10n.cancelTitle), findsNothing);
    });
  });

  group('after the notice', () {
    setUp(() => show(CancelState.success(appointment: today, late: true)));

    testWidgets('warns with the notice the place asks for', (tester) async {
      await open(tester);

      expect(find.text(l10n.cancelLateTitle(24)), findsOneWidget);
      expect(
        find.text(l10n.cancelLateWhen('hoje', '16:00', 'Studio Bela Flor')),
        findsOneWidget,
      );
      expect(find.textContaining(l10n.cancelLateLead(24)), findsOneWidget);
      expect(find.byType(HChip), findsNothing);
    });

    testWidgets('the main action is to reschedule', (tester) async {
      await open(tester);

      await tester.tap(
        find.widgetWithText(HButton, l10n.appointmentReschedule),
      );
      await tester.pumpAndSettle();

      expect(routeShown('reschedule friday'), findsOneWidget);
    });

    testWidgets('says she can reschedule once and the place is told', (
      tester,
    ) async {
      await open(tester);

      expect(
        find.text(
          '${l10n.lateRescheduleLead(24)} ${l10n.lateRescheduleMessage}',
        ),
        findsOneWidget,
      );
    });

    testWidgets('moved once already, keeping it is the main action and '
        'there is no reschedule', (tester) async {
      show(
        CancelState.success(
          appointment: today.copyWith(lateRescheduleAvailable: false),
          late: true,
          canReschedule: false,
        ),
      );
      final router = await open(tester);

      expect(find.text(l10n.appointmentReschedule), findsNothing);
      expect(find.textContaining(l10n.lateRescheduleMessage), findsNothing);
      expect(
        find.textContaining(l10n.cancelLateRescheduledMessage),
        findsOneWidget,
      );
      expect(find.widgetWithText(HButton, l10n.cancelKeep), findsOneWidget);

      await tester.tap(find.text(l10n.cancelAnyway));
      verify(() => viewModel.cancel()).called(1);
      await tester.tap(find.text(l10n.cancelKeep));
      await tester.pumpAndSettle();
      expect(router.uri.path, '/appointments/friday');
    });

    testWidgets('cancels anyway, or keeps the appointment', (tester) async {
      final router = await open(tester);

      await tester.tap(find.text(l10n.cancelAnyway));
      verify(() => viewModel.cancel()).called(1);

      await tester.tap(find.text(l10n.cancelKeep));
      await tester.pumpAndSettle();
      expect(router.uri.path, '/appointments/friday');
    });

    testWidgets('says why cancelling failed', (tester) async {
      show(
        CancelState.success(
          appointment: today,
          late: true,
          failure: const ServerFailure(),
        ),
      );
      await open(tester);

      expect(find.textContaining(l10n.cancelFailedMessage), findsOneWidget);
    });
  });

  testWidgets('once cancelled, goes to the past appointments', (tester) async {
    final cancelled = friday.copyWith(
      status: AppointmentStatus.cancelledByClient,
    );
    whenListen(
      viewModel,
      Stream.value(CancelState.done(appointment: cancelled)),
      initialState: CancelState.success(appointment: friday, late: false),
    );
    final router = await open(tester);
    await tester.pumpAndSettle();

    expect(router.uri.path, '/appointments');
    expect(router.uri.queryParameters['past'], 'true');
  });

  group('refusals of the agenda (spec 005)', () {
    testWidgets('one that started cannot be cancelled anymore', (tester) async {
      show(
        CancelState.failure(
          ConflictFailure(
            code: AppointmentConflicts.invalidStatus,
            cause: Exception('started'),
          ),
        ),
      );
      await open(tester);

      expect(find.text(l10n.cancelNotPossibleTitle), findsOneWidget);
      expect(find.text(l10n.tryAgain), findsNothing);
      expect(find.text(l10n.rescheduleSeeAppointment), findsOneWidget);
    });

    testWidgets('one that is not hers is not found', (tester) async {
      show(const CancelState.failure(NotFoundFailure()));
      final router = await open(tester);

      expect(find.text(l10n.appointmentNotFoundTitle), findsOneWidget);
      await tester.tap(find.text(l10n.appointmentsSeeMine));
      await tester.pumpAndSettle();

      expect(router.uri.path, '/appointments');
    });

    testWidgets('cancelled by the place first opens the appointment', (
      tester,
    ) async {
      whenListen(
        viewModel,
        Stream.value(
          CancelState.success(
            appointment: friday.copyWith(
              status: AppointmentStatus.cancelledByEstablishment,
            ),
            late: false,
          ),
        ),
        initialState: CancelState.success(appointment: friday, late: false),
      );
      await open(tester);
      await tester.pumpAndSettle();

      expect(routeShown('appointment ${friday.id}'), findsOneWidget);
    });
  });

  testWidgets('cancelled, it reminds her of the calendar of the phone', (
    tester,
  ) async {
    whenListen(
      viewModel,
      Stream.value(CancelState.done(appointment: friday)),
      initialState: CancelState.success(appointment: friday, late: false),
    );
    await openOverHome(tester);
    await tester.pumpAndSettle();

    expect(find.text(l10n.calendarAdjustAfterCancel), findsOneWidget);
  });
}
