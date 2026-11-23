import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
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
}
