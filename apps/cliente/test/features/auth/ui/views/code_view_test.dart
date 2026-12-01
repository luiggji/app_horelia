import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/features/auth/ui/view_models/code_state.dart';
import 'package:horelia_cliente/features/auth/ui/view_models/code_view_model.dart';
import 'package:horelia_cliente/features/auth/ui/views/code_view.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_ui/horelia_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/pump_app.dart';
import '../../../../helpers/pump_routed.dart';

class _MockCodeViewModel extends MockCubit<CodeState> implements CodeViewModel;

void main() {
  late _MockCodeViewModel viewModel;
  final email =
      (EmailAddress.parse('marina@email.com') as Success<EmailAddress>).value;
  EmailAddress? given;

  setUp(() {
    viewModel = _MockCodeViewModel();
    when(() => viewModel.state)
        .thenReturn(const CodeState.initial(secondsToResend: 45));
    when(() => viewModel.verify(any())).thenAnswer((_) async {});
    when(() => viewModel.resend()).thenAnswer((_) async {});
    getIt.registerFactoryParam<CodeViewModel, EmailAddress, void>((value, _) {
      given = value;
      return viewModel;
    });
  });

  tearDown(getIt.reset);

  Finder codeField() => find.descendant(
    of: find.byType(HCodeField),
    matching: find.byType(EditableText),
  );

  testWidgets('starts the countdown and shows where the code went', (
    tester,
  ) async {
    await tester.pumpRouted(CodeView(email: email));

    expect(given, email);
    verify(() => viewModel.start()).called(1);
    expect(
      find.textContaining('marina@email.com', findRichText: true),
      findsOneWidget,
    );
    expect(find.textContaining('0:45', findRichText: true), findsOneWidget);
    expect(find.text(l10n.codeSpamHint), findsOneWidget);
  });

  testWidgets('checks the code when the last digit is typed', (tester) async {
    await tester.pumpRouted(CodeView(email: email));

    await tester.enterText(codeField(), '12345');
    verify(() => viewModel.edit()).called(1);
    verifyNever(() => viewModel.verify(any()));

    await tester.enterText(codeField(), '123456');
    verify(() => viewModel.verify('123456')).called(1);
  });

  testWidgets('shows that it is checking', (tester) async {
    when(() => viewModel.state)
        .thenReturn(const CodeState.loading(secondsToResend: 30));
    await tester.pumpRouted(CodeView(email: email));

    expect(find.text(l10n.codeChecking), findsOneWidget);
    expect(tester.widget<HCodeField>(find.byType(HCodeField)).enabled, isFalse);
  });

  testWidgets('a wrong code shows the error and the new code link', (
    tester,
  ) async {
    when(() => viewModel.state)
        .thenReturn(const CodeState.wrongCode(secondsToResend: 20));
    await tester.pumpRouted(CodeView(email: email));

    expect(find.text(l10n.codeError), findsOneWidget);
    expect(tester.widget<HCodeField>(find.byType(HCodeField)).hasError, isTrue);

    await tester.tap(find.text(l10n.codeResend));
    verify(() => viewModel.resend()).called(1);
  });

  testWidgets('after the countdown, offers a new code', (tester) async {
    when(() => viewModel.state)
        .thenReturn(const CodeState.initial(secondsToResend: 0));
    await tester.pumpRouted(CodeView(email: email));
    await tester.enterText(codeField(), '12');

    await tester.tap(find.text(l10n.codeResend));
    await tester.pump();

    verify(() => viewModel.resend()).called(1);
    expect(tester.widget<EditableText>(codeField()).controller.text, isEmpty);
  });

  testWidgets('shows other failures above the countdown', (tester) async {
    when(() => viewModel.state).thenReturn(
      const CodeState.failure(
        failure: ConflictFailure(code: ConflictCodes.rateLimited),
        secondsToResend: 65,
      ),
    );
    await tester.pumpRouted(CodeView(email: email));

    expect(find.text(l10n.codeTooManyAttempts), findsOneWidget);
    expect(find.textContaining('1:05', findRichText: true), findsOneWidget);
  });

  // An account that already exists goes by the offer of notifications,
  // which moves on by itself when it should not show (spec 006, P1).
  for (final (needsProfile, route) in [
    (true, 'sign-up'),
    (false, 'notifications'),
  ]) {
    testWidgets('a right code goes to $route', (tester) async {
      whenListen(
        viewModel,
        Stream.value(
          CodeState.success(needsProfile: needsProfile, secondsToResend: 9),
        ),
        initialState: const CodeState.loading(secondsToResend: 9),
      );
      await tester.pumpRouted(CodeView(email: email));
      await tester.pumpAndSettle();

      expect(routeShown(route), findsOneWidget);
    });
  }

  testWidgets('"trocar e-mail" and back return to the e-mail step', (
    tester,
  ) async {
    final router = await tester.pumpRouted(CodeView(email: email));
    await tester.tap(find.text(l10n.codeChangeEmail));
    await tester.pumpAndSettle();
    expect(router.uri.path, '/sign-in/email');

    router.go('/start');
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel(l10n.back));
    await tester.pumpAndSettle();
    expect(router.uri.path, '/sign-in/email');
  });

  Iterable<PopScope<Object?>> popScopes(WidgetTester tester) => tester
      .widgetList(find.byWidgetPredicate((widget) => widget is PopScope))
      .cast<PopScope<Object?>>();

  group('while the code is checked (rule 13)', () {
    testWidgets('back, the gesture and "trocar e-mail" wait', (tester) async {
      when(() => viewModel.state)
          .thenReturn(const CodeState.loading(secondsToResend: 30));
      final router = await tester.pumpRouted(CodeView(email: email));

      expect(popScopes(tester).any((scope) => !scope.canPop), isTrue);
      await tester.tap(find.text(l10n.codeChangeEmail));
      await tester.pumpAndSettle();
      expect(router.uri.path, '/start');
      expect(
        tester.widget<HCodeField>(find.byType(HCodeField)).enabled,
        isFalse,
      );
    });

    testWidgets('once it answers, back works again', (tester) async {
      when(() => viewModel.state)
          .thenReturn(const CodeState.initial(secondsToResend: 30));
      await tester.pumpRouted(CodeView(email: email));

      expect(popScopes(tester).every((scope) => scope.canPop), isTrue);
    });
  });

  testWidgets('no connection keeps the six digits on screen', (tester) async {
    whenListen(
      viewModel,
      Stream.fromIterable(const [
        CodeState.loading(secondsToResend: 30),
        CodeState.failure(failure: NetworkFailure(), secondsToResend: 30),
      ]),
      initialState: const CodeState.initial(secondsToResend: 30),
    );
    await tester.pumpRouted(CodeView(email: email));

    await tester.enterText(codeField(), '123456');
    await tester.pumpAndSettle();

    expect(find.text(l10n.errorOfflineTitle), findsOneWidget);
    expect(tester.widget<EditableText>(codeField()).controller.text, '123456');
  });

  testWidgets('too many attempts has its own words (FR-013)', (tester) async {
    when(() => viewModel.state).thenReturn(
      const CodeState.failure(
        failure: ConflictFailure(code: ConflictCodes.rateLimited),
        secondsToResend: 30,
      ),
    );
    await tester.pumpRouted(CodeView(email: email));

    expect(find.text(l10n.codeTooManyAttempts), findsOneWidget);
  });
}
