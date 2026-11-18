import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/features/onboarding/ui/view_models/welcome_state.dart';
import 'package:horelia_cliente/features/onboarding/ui/view_models/welcome_view_model.dart';
import 'package:horelia_cliente/features/onboarding/ui/views/welcome_view.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_ui/horelia_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/pump_app.dart';
import '../../../../helpers/pump_routed.dart';

class _MockWelcomeViewModel extends MockCubit<WelcomeState>
    implements WelcomeViewModel;

void main() {
  late _MockWelcomeViewModel viewModel;

  setUp(() {
    viewModel = _MockWelcomeViewModel();
    when(() => viewModel.state).thenReturn(const WelcomeState.initial());
    when(() => viewModel.continueAsGuest()).thenAnswer((_) async {});
    getIt.registerFactory<WelcomeViewModel>(() => viewModel);
  });

  tearDown(getIt.reset);

  HButton button(WidgetTester tester, String label) =>
      tester.widget<HButton>(find.widgetWithText(HButton, label));

  testWidgets('shows the first photo and swipes to the others', (tester) async {
    await tester.pumpRouted(const WelcomeView());

    expect(find.text(l10n.welcomeTitle1), findsOneWidget);
    expect(find.bySemanticsLabel(l10n.welcomeStep(1, 3)), findsOneWidget);

    await tester.fling(find.byType(PageView), const Offset(-300, 0), 1000);
    await tester.pumpAndSettle();

    expect(find.text(l10n.welcomeTitle2), findsOneWidget);
    expect(find.bySemanticsLabel(l10n.welcomeStep(2, 3)), findsOneWidget);
  });

  testWidgets('"entrar ou criar conta" opens the sign-in', (tester) async {
    await tester.pumpRouted(const WelcomeView());

    await tester.tap(find.text(l10n.signInOrCreate));
    await tester.pumpAndSettle();

    expect(routeShown('sign-in'), findsOneWidget);
  });

  testWidgets('"continuar como convidada" asks the view model', (tester) async {
    await tester.pumpRouted(const WelcomeView());

    await tester.tap(find.text(l10n.continueAsGuest));

    verify(() => viewModel.continueAsGuest()).called(1);
  });

  testWidgets('waits with both buttons off', (tester) async {
    when(() => viewModel.state).thenReturn(const WelcomeState.loading());
    await tester.pumpRouted(const WelcomeView());

    expect(button(tester, l10n.signInOrCreate).onPressed, isNull);
    expect(button(tester, l10n.continueAsGuest).loading, isTrue);
  });

  testWidgets('shows the failure above the buttons', (tester) async {
    when(() => viewModel.state)
        .thenReturn(const WelcomeState.failure(NetworkFailure()));
    await tester.pumpRouted(const WelcomeView());

    expect(find.text(l10n.errorOfflineTitle), findsOneWidget);
  });

  testWidgets('goes to Início as a guest', (tester) async {
    whenListen(
      viewModel,
      Stream.value(const WelcomeState.success()),
      initialState: const WelcomeState.loading(),
    );
    final router = await tester.pumpRouted(const WelcomeView());
    await tester.pumpAndSettle();

    expect(router.uri.path, '/home');
  });
}
