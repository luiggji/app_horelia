import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/features/auth/ui/view_models/sign_in_state.dart';
import 'package:horelia_cliente/features/auth/ui/view_models/sign_in_view_model.dart';
import 'package:horelia_cliente/features/auth/ui/views/email_sign_in_view.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_ui/horelia_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/pump_app.dart';
import '../../../../helpers/pump_routed.dart';

class _MockSignInViewModel extends MockCubit<SignInState>
    implements SignInViewModel;

/// The e-mail step of the entry (CLI-03).
void main() {
  late _MockSignInViewModel viewModel;

  setUp(() {
    viewModel = _MockSignInViewModel();
    when(() => viewModel.state).thenReturn(const SignInState.initial());
    when(() => viewModel.requestCode(any())).thenAnswer((_) async {});
    getIt.registerFactory<SignInViewModel>(() => viewModel);
  });

  tearDown(getIt.reset);

  Finder emailField() => find.descendant(
    of: find.byType(HTextField),
    matching: find.byType(EditableText),
  );

  testWidgets('sends the code from the button and from the keyboard', (
    tester,
  ) async {
    await tester.pumpRouted(const EmailSignInView());

    expect(find.text(l10n.emailTitle), findsOneWidget);
    await tester.enterText(emailField(), 'marina@email.com');
    await tester.tap(find.text(l10n.signInSendCode));
    verify(() => viewModel.requestCode('marina@email.com')).called(1);

    // The tap on the button closed the keyboard: back to the field to use
    // its "send" key.
    await tester.showKeyboard(emailField());
    await tester.testTextInput.receiveAction(TextInputAction.send);
    verify(() => viewModel.requestCode('marina@email.com')).called(1);
  });

  testWidgets('while sending, the field, the button and back are off', (
    tester,
  ) async {
    when(() => viewModel.state)
        .thenReturn(const SignInState.loading(busy: SignInBusy.email));
    await tester.pumpRouted(const EmailSignInView());

    final send = tester.widget<HButton>(
      find.widgetWithText(HButton, l10n.signInSendCode),
    );
    expect(send.loading, isTrue);
    expect(tester.widget<HTextField>(find.byType(HTextField)).enabled, isFalse);
    expect(
      tester.widget<HIconButton>(find.byType(HIconButton)).onPressed,
      isNull,
    );
    expect(
      tester.widget<PopScope<Object?>>(find.byType(PopScope)).canPop,
      isFalse,
    );
  });

  for (final (reason, message) in [
    (ValidationReason.required, l10n.emailErrorRequired),
    (ValidationReason.invalidFormat, l10n.emailErrorInvalid),
  ]) {
    testWidgets('points out the e-mail (${reason.name})', (tester) async {
      when(() => viewModel.state)
          .thenReturn(SignInState.invalidEmail(reason: reason));
      await tester.pumpRouted(const EmailSignInView());

      expect(find.text(message), findsOneWidget);
      await tester.enterText(emailField(), 'm');
      verify(() => viewModel.reset()).called(1);
    });
  }

  testWidgets('a failure keeps what was typed', (tester) async {
    whenListen(
      viewModel,
      Stream.value(const SignInState.failure(failure: NetworkFailure())),
      initialState: const SignInState.initial(),
    );
    await tester.pumpRouted(const EmailSignInView());
    await tester.enterText(emailField(), 'marina@email.com');
    await tester.pumpAndSettle();

    expect(find.text(l10n.errorOfflineTitle), findsOneWidget);
    expect(find.text('marina@email.com'), findsOneWidget);
  });

  testWidgets('opens the code screen once the code is sent', (tester) async {
    whenListen(
      viewModel,
      Stream.value(const SignInState.codeSent(email: 'marina@email.com')),
      initialState: const SignInState.loading(busy: SignInBusy.email),
    );
    await tester.pumpRouted(const EmailSignInView());
    await tester.pumpAndSettle();

    expect(routeShown('code'), findsOneWidget);
    verify(() => viewModel.reset()).called(1);
  });

  testWidgets('opened alone, back goes to the entry screen', (tester) async {
    final router = await tester.pumpRouted(const EmailSignInView());

    await tester.tap(find.bySemanticsLabel(l10n.back));
    await tester.pumpAndSettle();

    expect(router.uri.path, '/sign-in');
  });

  testWidgets('a code that did not leave says so, with the e-mail kept', (
    tester,
  ) async {
    whenListen(
      viewModel,
      Stream.fromIterable(const [
        SignInState.loading(busy: SignInBusy.email),
        SignInState.codeNotSent(),
      ]),
      initialState: const SignInState.initial(),
    );
    await tester.pumpRouted(const EmailSignInView());
    await tester.enterText(find.byType(EditableText), 'marina@email.com');
    await tester.pumpAndSettle();

    expect(find.text(l10n.signInCodeNotSent), findsOneWidget);
    expect(find.text('marina@email.com'), findsOneWidget);
  });

  testWidgets('typing again clears the message', (tester) async {
    when(() => viewModel.state).thenReturn(const SignInState.codeNotSent());
    await tester.pumpRouted(const EmailSignInView());

    await tester.enterText(find.byType(EditableText), 'marina@email.co');

    verify(() => viewModel.reset()).called(1);
  });
}
