import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/appointment.dart';
import 'package:horelia_cliente/features/appointments/ui/view_models/reminder_state.dart';
import 'package:horelia_cliente/features/appointments/ui/view_models/reminder_view_model.dart';
import 'package:horelia_cliente/features/appointments/ui/views/reminder_view.dart';
import 'package:horelia_cliente/features/notifications/domain/entities/notification_preferences.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_ui/horelia_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/flow_e_fixtures.dart';
import '../../../../helpers/pump_app.dart';
import '../../../../helpers/pump_routed.dart';

class _MockViewModel extends MockCubit<ReminderState>
    implements ReminderViewModel;

void main() {
  late _MockViewModel viewModel;

  void show(ReminderState state) =>
      when(() => viewModel.state).thenReturn(state);

  setUp(() {
    registerFallbackValue(ReminderLead.hours24);
    viewModel = _MockViewModel();
    show(
      ReminderState.success(appointment: friday, lead: ReminderLead.hours24),
    );
    when(() => viewModel.load()).thenAnswer((_) async {});
    when(() => viewModel.save()).thenAnswer((_) async {});
    getIt.registerFactoryParam<ReminderViewModel, String, Appointment?>(
      (_, _) => viewModel,
    );
  });

  tearDown(getIt.reset);

  Future<GoRouter> open(WidgetTester tester) => tester.pumpRouted(
    Scaffold(
      body: Align(
        alignment: Alignment.bottomCenter,
        child: ReminderView(id: friday.id, appointment: friday),
      ),
    ),
  );

  testWidgets('shows the skeleton while the appointment loads', (tester) async {
    show(const ReminderState.loading());
    await open(tester);

    verify(() => viewModel.load()).called(1);
    await tester.pump(HoreliaMotion.loadingDelay);
    expect(find.bySemanticsLabel(l10n.loading), findsOneWidget);
    expect(find.byType(HSkeleton), findsWidgets);
    expect(find.byType(HLoadingView), findsNothing);
  });

  testWidgets('offers a retry when it fails', (tester) async {
    show(const ReminderState.failure(ServerFailure()));
    await open(tester);

    expect(find.text(l10n.errorGenericTitle), findsOneWidget);
    await tester.tap(find.text(l10n.tryAgain));

    verify(() => viewModel.load()).called(2);
  });

  testWidgets('offers the four times, with the current one marked', (
    tester,
  ) async {
    await open(tester);

    expect(find.text(l10n.reminderTitle), findsOneWidget);
    expect(
      find.text(l10n.reminderFor('sexta, 13 de novembro', '15:00')),
      findsOneWidget,
    );
    for (final lead in ReminderLead.values) {
      expect(find.text(l10n.reminderLead(lead.name)), findsOneWidget);
    }
    expect(
      tester.getSemantics(find.text(l10n.reminderLead('hours24'))),
      isSemantics(label: l10n.reminderLead('hours24'), isChecked: true),
    );
    expect(find.text(l10n.reminderChannels), findsOneWidget);
  });

  testWidgets('picks another time and saves', (tester) async {
    await open(tester);

    await tester.tap(find.text(l10n.reminderLead('hours2')));
    verify(() => viewModel.select(ReminderLead.hours2)).called(1);

    await tester.tap(find.text(l10n.save));
    verify(() => viewModel.save()).called(1);
  });

  testWidgets('shows the ring while it saves and why it failed', (
    tester,
  ) async {
    show(
      ReminderState.success(
        appointment: friday,
        lead: ReminderLead.hours6,
        submitting: true,
        failure: const ServerFailure(),
      ),
    );
    await open(tester);

    expect(find.text(l10n.saving), findsOneWidget);
    expect(find.textContaining(l10n.reminderFailedLead), findsOneWidget);
    // The choices are off while it saves.
    await tester.tap(find.text(l10n.reminderLead('hours2')));
    verifyNever(() => viewModel.select(any()));
  });

  testWidgets('once saved, goes back to the appointment', (tester) async {
    whenListen(
      viewModel,
      Stream.value(ReminderState.done(appointment: friday)),
      initialState: ReminderState.success(
        appointment: friday,
        lead: ReminderLead.hours24,
      ),
    );
    final router = await open(tester);
    await tester.pumpAndSettle();

    expect(router.uri.path, '/appointments/friday');
  });

  /// The sheet over another screen, as the appointment opens it.
  Future<GoRouter> openOverHome(WidgetTester tester) async {
    final router = await open(tester);
    router.go('/home');
    await tester.pumpAndSettle();
    unawaited(router.push<void>('/start'));
    await tester.pumpAndSettle();
    return router;
  }

  testWidgets('holds the sheet while it saves (rule 13)', (tester) async {
    show(
      ReminderState.success(
        appointment: friday,
        lead: ReminderLead.hours2,
        submitting: true,
      ),
    );
    final router = await openOverHome(tester);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.text(l10n.saving), findsOneWidget);
    expect(routeShown('home'), findsNothing);
    expect(router.canPop(), isTrue);
  });

  testWidgets('back without saving closes it and saves nothing', (
    tester,
  ) async {
    await openOverHome(tester);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(routeShown('home'), findsOneWidget);
    verifyNever(() => viewModel.save());
  });

  group('opened by a link, with no screen below (rule 15)', () {
    testWidgets('"Fechar" leads to the appointment', (tester) async {
      final router = await open(tester);

      await tester.tap(find.text(l10n.close));
      await tester.pumpAndSettle();

      expect(router.uri.path, '/appointments/friday');
      expect(routeShown('appointment friday'), findsOneWidget);
      verifyNever(() => viewModel.save());
    });

    testWidgets('"Fechar" is off while it saves (rule 13)', (tester) async {
      show(
        ReminderState.success(
          appointment: friday,
          lead: ReminderLead.hours2,
          submitting: true,
        ),
      );
      final router = await open(tester);

      expect(find.text(l10n.close), findsOneWidget);
      await tester.tap(find.text(l10n.close));
      await tester.pumpAndSettle();

      expect(router.uri.path, '/start');
      expect(find.text(l10n.saving), findsOneWidget);
    });

    testWidgets('when it did not load, "Fechar" leads to the list', (
      tester,
    ) async {
      show(const ReminderState.failure(ServerFailure()));
      final router = await open(tester);

      await tester.tap(find.text(l10n.close));
      await tester.pumpAndSettle();

      expect(router.uri.path, '/appointments');
    });

    testWidgets('an unknown or foreign appointment keeps its own way out', (
      tester,
    ) async {
      show(const ReminderState.failure(NotFoundFailure()));
      final router = await open(tester);

      expect(find.text(l10n.appointmentNotFoundTitle), findsOneWidget);
      expect(find.text(l10n.close), findsNothing);
      await tester.tap(find.text(l10n.appointmentsSeeMine));
      await tester.pumpAndSettle();

      expect(router.uri.path, '/appointments');
    });
  });

  testWidgets('over the appointment, no "Fechar": back closes it', (
    tester,
  ) async {
    await openOverHome(tester);

    expect(find.text(l10n.reminderTitle), findsOneWidget);
    expect(find.text(l10n.close), findsNothing);
  });

  testWidgets('over the appointment, a failure shows no "Fechar"', (
    tester,
  ) async {
    show(const ReminderState.failure(ServerFailure()));
    await openOverHome(tester);

    expect(find.text(l10n.tryAgain), findsOneWidget);
    expect(find.text(l10n.close), findsNothing);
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
                builder: (_) => BlocProvider<ReminderViewModel>.value(
                  value: viewModel,
                  child: ReminderContent(id: friday.id),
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

    testWidgets('stays while it saves', (tester) async {
      show(
        ReminderState.success(
          appointment: friday,
          lead: ReminderLead.hours2,
          submitting: true,
        ),
      );
      await openSheet(tester);

      await tester.drag(find.text(l10n.reminderTitle), const Offset(0, 600));
      await tester.pumpAndSettle();

      expect(find.text(l10n.saving), findsOneWidget);
    });

    testWidgets('closes otherwise', (tester) async {
      await openSheet(tester);

      await tester.drag(find.text(l10n.reminderTitle), const Offset(0, 600));
      await tester.pumpAndSettle();

      expect(find.text(l10n.reminderTitle), findsNothing);
    });
  });

  testWidgets('says the day and the time in the zone of the place', (
    tester,
  ) async {
    // 23:30 of Friday in São Paulo is already Saturday in UTC.
    final lateFriday = appointmentAt(november(13, 23, 30));
    expect(lateFriday.start.utc.weekday, DateTime.saturday);
    show(
      ReminderState.success(
        appointment: lateFriday,
        lead: ReminderLead.hours24,
      ),
    );
    await open(tester);

    expect(
      find.text(l10n.reminderFor('sexta, 13 de novembro', '23:30')),
      findsOneWidget,
    );
  });
}
