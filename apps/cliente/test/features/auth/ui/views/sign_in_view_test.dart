import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/features/auth/domain/entities/auth_session.dart';
import 'package:horelia_cliente/features/auth/ui/view_models/sign_in_state.dart';
import 'package:horelia_cliente/features/auth/ui/view_models/sign_in_view_model.dart';
import 'package:horelia_cliente/features/auth/ui/views/sign_in_view.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_ui/horelia_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/pump_app.dart';
import '../../../../helpers/pump_routed.dart';

class _MockSignInViewModel extends MockCubit<SignInState>
    implements SignInViewModel;

void main() {
  late _MockSignInViewModel viewModel;

  setUp(() {
    viewModel = _MockSignInViewModel();
    when(() => viewModel.state).thenReturn(const SignInState.initial());
    when(() => viewModel.load()).thenAnswer((_) async {});
    when(() => viewModel.signInWithGoogle()).thenAnswer((_) async {});
    when(() => viewModel.signInWithApple()).thenAnswer((_) async {});
    when(() => viewModel.requestCode(any())).thenAnswer((_) async {});
    getIt.registerFactory<SignInViewModel>(() => viewModel);
  });

  tearDown(getIt.reset);

  Finder emailField() => find.descendant(
    of: find.byType(HTextField),
    matching: find.byType(EditableText),
  );

  testWidgets('loads the last method; Apple only on the iPhone', (
    tester,
  ) async {
    await tester.pumpRouted(const SignInView());

    verify(() => viewModel.load()).called(1);
    expect(find.text(l10n.signInGoogle), findsOneWidget);
    expect(find.text(l10n.signInApple), findsNothing);
  });

  testWidgets('shows Apple on the iPhone, with the last access badge', (
    tester,
  ) async {
    when(() => viewModel.state)
        .thenReturn(const SignInState.initial(lastMethod: SignInMethod.apple));
    await tester.pumpRouted(const SignInView(showApple: true));

    final apple = tester.widget<HSocialButton>(
      find.widgetWithText(HSocialButton, l10n.signInApple),
    );
    expect(apple.badge, l10n.signInLastUsed);
    await tester.tap(find.text(l10n.signInApple));
    verify(() => viewModel.signInWithApple()).called(1);
  });

  testWidgets('Google and the code by e-mail go to the view model', (
    tester,
  ) async {
    await tester.pumpRouted(const SignInView());

    await tester.tap(find.text(l10n.signInGoogle));
    verify(() => viewModel.signInWithGoogle()).called(1);

    await tester.enterText(emailField(), 'marina@email.com');
    await tester.tap(find.text(l10n.signInSendCode));
    verify(() => viewModel.requestCode('marina@email.com')).called(1);

    // The tap on the button closed the keyboard: back to the field to use
    // its "send" key.
    await tester.showKeyboard(emailField());
    await tester.testTextInput.receiveAction(TextInputAction.send);
    verify(() => viewModel.requestCode('marina@email.com')).called(1);
  });

  testWidgets('waits with every way in turned off', (tester) async {
    when(() => viewModel.state)
        .thenReturn(const SignInState.loading(busy: SignInBusy.email));
    await tester.pumpRouted(const SignInView());

    final send = tester.widget<HButton>(
      find.widgetWithText(HButton, l10n.signInSendCode),
    );
    expect(send.loading, isTrue);
    expect(
      tester
          .widget<HSocialButton>(
            find.widgetWithText(HSocialButton, l10n.signInGoogle),
          )
          .onPressed,
      isNull,
    );
  });

  for (final (reason, message) in [
    (ValidationReason.required, l10n.emailErrorRequired),
    (ValidationReason.invalidFormat, l10n.emailErrorInvalid),
  ]) {
    testWidgets('points out the e-mail (${reason.name})', (tester) async {
      when(() => viewModel.state)
          .thenReturn(SignInState.invalidEmail(reason: reason));
      await tester.pumpRouted(const SignInView());

      expect(find.text(message), findsOneWidget);
      await tester.enterText(emailField(), 'm');
      verify(() => viewModel.reset()).called(1);
    });
  }

  testWidgets('shows a failure in place of the note', (tester) async {
    when(() => viewModel.state)
        .thenReturn(const SignInState.failure(failure: NetworkFailure()));
    await tester.pumpRouted(const SignInView());

    expect(find.text(l10n.errorOfflineTitle), findsOneWidget);
    expect(find.text(l10n.signInNoPassword), findsNothing);
  });

  testWidgets('opens the code screen once the code is sent', (tester) async {
    whenListen(
      viewModel,
      Stream.value(const SignInState.codeSent(email: 'marina@email.com')),
      initialState: const SignInState.loading(busy: SignInBusy.email),
    );
    await tester.pumpRouted(const SignInView());
    await tester.pumpAndSettle();

    expect(routeShown('code'), findsOneWidget);
    verify(() => viewModel.reset()).called(1);
  });

  for (final (needsProfile, route) in [(true, 'sign-up'), (false, 'home')]) {
    testWidgets('signed in, goes to $route', (tester) async {
      whenListen(
        viewModel,
        Stream.value(SignInState.success(needsProfile: needsProfile)),
        initialState: const SignInState.loading(busy: SignInBusy.google),
      );
      await tester.pumpRouted(const SignInView());
      await tester.pumpAndSettle();

      expect(routeShown(route), findsOneWidget);
    });
  }

  testWidgets('back goes to the welcome screens', (tester) async {
    final router = await tester.pumpRouted(const SignInView());

    await tester.tap(find.bySemanticsLabel(l10n.back));
    await tester.pumpAndSettle();

    expect(router.uri.path, '/welcome');
  });
}
