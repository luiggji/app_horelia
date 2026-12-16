import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/features/profile/ui/view_models/sign_out_everywhere_state.dart';
import 'package:horelia_cliente/features/profile/ui/view_models/sign_out_everywhere_view_model.dart';
import 'package:horelia_cliente/features/profile/ui/widgets/sign_out_everywhere_sheet.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_ui/horelia_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/pump_app.dart';

class _MockViewModel extends MockCubit<SignOutEverywhereState>
    implements SignOutEverywhereViewModel;

/// The confirmation of "Sair de todos os lugares" (spec 010, FR-029).
void main() {
  late _MockViewModel viewModel;
  SignOutEverywhereOutcome? outcome;
  var closed = false;

  setUp(() {
    viewModel = _MockViewModel();
    outcome = null;
    closed = false;
    when(() => viewModel.state)
        .thenReturn(const SignOutEverywhereState.initial());
    when(() => viewModel.confirm()).thenAnswer((_) async {});
    getIt.registerFactory<SignOutEverywhereViewModel>(() => viewModel);
  });

  tearDown(getIt.reset);

  Future<void> open(WidgetTester tester) async {
    await tester.pumpApp(
      Builder(
        builder: (context) => Center(
          child: TextButton(
            onPressed: () async {
              outcome = await showSignOutEverywhere(context);
              closed = true;
            },
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  HButton button(WidgetTester tester, String label) =>
      tester.widget<HButton>(find.widgetWithText(HButton, label));

  testWidgets('says what happens, with the hour of the client app', (
    tester,
  ) async {
    await open(tester);

    expect(find.text(l10n.signOutEverywhereTitle), findsOneWidget);
    expect(find.text(l10n.signOutEverywhereMessage), findsOneWidget);
    expect(l10n.signOutEverywhereMessage, contains('até 1 hora'));
    expect(find.text(l10n.signOutEverywhereKeep), findsOneWidget);
    expect(button(tester, l10n.signOutEverywhereConfirm).danger, isTrue);
  });

  testWidgets('"Continuar conectada" closes it with nothing done', (
    tester,
  ) async {
    await open(tester);

    await tester.tap(find.text(l10n.signOutEverywhereKeep));
    await tester.pumpAndSettle();

    expect(closed, isTrue);
    expect(outcome, isNull);
    verifyNever(() => viewModel.confirm());
  });

  testWidgets('"Sair de todos" asks the view model', (tester) async {
    await open(tester);

    await tester.tap(find.text(l10n.signOutEverywhereConfirm));
    await tester.pump();

    verify(() => viewModel.confirm()).called(1);
  });

  testWidgets('while leaving, nothing closes it (rule 13)', (tester) async {
    await open(tester);
    when(() => viewModel.state)
        .thenReturn(const SignOutEverywhereState.leaving());
    whenListen(
      viewModel,
      Stream.value(const SignOutEverywhereState.leaving()),
      initialState: const SignOutEverywhereState.leaving(),
    );
    // Opened again over the leaving state.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    final leaving = button(tester, l10n.signOutEverywhereLeaving);
    expect(leaving.loading, isTrue);
    expect(leaving.onPressed, isNull);
    expect(button(tester, l10n.signOutEverywhereKeep).onPressed, isNull);

    // Back, the scrim and pulling it down wait.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    await tester.drag(
      find.text(l10n.signOutEverywhereTitle),
      const Offset(0, 500),
    );
    await tester.pumpAndSettle();
    expect(find.text(l10n.signOutEverywhereTitle), findsOneWidget);
  });

  testWidgets('a failure keeps the sheet, with the message', (tester) async {
    whenListen(
      viewModel,
      Stream.value(const SignOutEverywhereState.failure(NetworkFailure())),
      initialState: const SignOutEverywhereState.initial(),
    );
    await open(tester);

    expect(find.text(l10n.signOutEverywhereFailed), findsOneWidget);
    // An error notice, as the failed deletion (CLI-64).
    expect(
      find.ancestor(
        of: find.text(l10n.signOutEverywhereFailed),
        matching: find.byWidgetPredicate(
          (widget) => widget is HAlert && widget.tone == HAlertTone.error,
        ),
      ),
      findsOneWidget,
    );
    expect(button(tester, l10n.signOutEverywhereConfirm).onPressed, isNotNull);
  });

  testWidgets('done, it closes with how it ended', (tester) async {
    whenListen(
      viewModel,
      Stream.value(const SignOutEverywhereState.done(othersEnded: true)),
      initialState: const SignOutEverywhereState.initial(),
    );
    await open(tester);

    expect(closed, isTrue);
    expect(outcome, SignOutEverywhereOutcome.signedOut);
  });

  testWidgets('only here: it closes saying so', (tester) async {
    whenListen(
      viewModel,
      Stream.value(const SignOutEverywhereState.done(othersEnded: false)),
      initialState: const SignOutEverywhereState.initial(),
    );
    await open(tester);

    expect(outcome, SignOutEverywhereOutcome.onlyHere);
  });
}
