import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/features/auth/domain/entities/client_profile.dart';
import 'package:horelia_cliente/features/auth/ui/view_models/sign_up_state.dart';
import 'package:horelia_cliente/features/auth/ui/view_models/sign_up_view_model.dart';
import 'package:horelia_cliente/features/auth/ui/views/sign_up_view.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_ui/horelia_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/pump_app.dart';
import '../../../../helpers/pump_routed.dart';

class _MockSignUpViewModel extends MockCubit<SignUpState>
    implements SignUpViewModel;

void main() {
  late _MockSignUpViewModel viewModel;

  setUp(() {
    viewModel = _MockSignUpViewModel();
    when(() => viewModel.state).thenReturn(const SignUpState.initial());
    when(
      () => viewModel.submit(
        name: any(named: 'name'),
        phone: any(named: 'phone'),
      ),
    ).thenAnswer((_) async {});
    when(() => viewModel.load()).thenAnswer((_) async {});
    when(() => viewModel.leave()).thenAnswer((_) async {});
    getIt.registerFactory<SignUpViewModel>(() => viewModel);
  });

  tearDown(getIt.reset);

  Finder field(String label) => find.descendant(
    of: find.widgetWithText(HTextField, label),
    matching: find.byType(EditableText),
  );

  testWidgets('sends what was typed', (tester) async {
    await tester.pumpRouted(const SignUpView());

    await tester.enterText(field(l10n.nameLabel), 'Marina Souza');
    verify(() => viewModel.nameChanged('Marina Souza')).called(1);
    await tester.enterText(field(l10n.phoneLabel), '43998765432');
    expect(find.text('(43) 99876-5432'), findsOneWidget);

    await tester.tap(find.text(l10n.signUpSubmit));

    verify(
      () => viewModel.submit(name: 'Marina Souza', phone: '(43) 99876-5432'),
    ).called(1);
  });

  testWidgets('asks for the name and the mobile only: no box to mark', (
    tester,
  ) async {
    await tester.pumpRouted(const SignUpView());

    expect(find.byType(HTextField), findsNWidgets(2));
    expect(find.byType(HCheckbox), findsNothing);
    expect(find.text(l10n.signUpPrivacy), findsOneWidget);
    expect(
      tester
          .widget<HButton>(find.widgetWithText(HButton, l10n.signUpSubmit))
          .onPressed,
      isNotNull,
    );
  });

  for (final (reason, message) in [
    (ValidationReason.required, l10n.nameErrorRequired),
    (ValidationReason.fullNameRequired, l10n.nameErrorFull),
    (ValidationReason.tooLong, l10n.nameErrorTooLong),
    (ValidationReason.invalidCharacters, l10n.nameErrorInvalid),
  ]) {
    testWidgets('explains the name error (${reason.name})', (tester) async {
      when(() => viewModel.state)
          .thenReturn(SignUpState.initial(nameError: reason));
      await tester.pumpRouted(const SignUpView());

      expect(find.text(message), findsOneWidget);
    });
  }

  for (final (reason, message) in [
    (ValidationReason.required, l10n.phoneErrorRequired),
    (ValidationReason.unknownAreaCode, l10n.phoneErrorInvalid),
  ]) {
    testWidgets('explains the phone error (${reason.name})', (tester) async {
      when(() => viewModel.state)
          .thenReturn(SignUpState.initial(phoneError: reason));
      await tester.pumpRouted(const SignUpView());

      expect(find.text(message), findsOneWidget);
    });
  }

  testWidgets('waits with the button turning and the form off', (tester) async {
    when(() => viewModel.state).thenReturn(const SignUpState.loading());
    await tester.pumpRouted(const SignUpView());

    final submit = tester.widget<HButton>(
      find.widgetWithText(HButton, l10n.signUpSubmit),
    );
    expect(submit.loading, isTrue);
    for (final input in tester.widgetList<HTextField>(
      find.byType(HTextField),
    )) {
      expect(input.enabled, isFalse);
    }
  });

  testWidgets('shows a failure to save', (tester) async {
    when(() => viewModel.state)
        .thenReturn(const SignUpState.failure(ServerFailure()));
    await tester.pumpRouted(const SignUpView());

    expect(find.text(l10n.errorGenericTitle), findsOneWidget);
  });

  testWidgets('once saved, asks for the location', (tester) async {
    whenListen(
      viewModel,
      Stream.value(const SignUpState.success()),
      initialState: const SignUpState.loading(),
    );
    final router = await tester.pumpRouted(const SignUpView());
    await tester.pumpAndSettle();

    expect(router.uri.path, '/permissions/location');
  });

  testWidgets('back ends the session, by the button or the gesture', (
    tester,
  ) async {
    await tester.pumpRouted(const SignUpView());

    await tester.tap(find.bySemanticsLabel(l10n.back));
    await tester.pump();
    verify(() => viewModel.leave()).called(1);

    final navigator = tester.state<NavigatorState>(find.byType(Navigator).last);
    await navigator.maybePop();
    await tester.pump();
    verify(() => viewModel.leave()).called(1);
  });

  testWidgets('once the session ended, goes to the sign-in', (tester) async {
    whenListen(
      viewModel,
      Stream.value(const SignUpState.left()),
      initialState: const SignUpState.leaving(),
    );
    final router = await tester.pumpRouted(const SignUpView());
    await tester.pumpAndSettle();

    expect(router.uri.path, '/sign-in');
  });

  testWidgets('loads the draft and fills the form once', (tester) async {
    whenListen(
      viewModel,
      Stream.value(
        const SignUpState.initial(
          draft: ClientProfileDraft(name: 'Marina', phone: '(43) 99876-5432'),
          nameError: ValidationReason.fullNameRequired,
        ),
      ),
      initialState: const SignUpState.initial(),
    );
    await tester.pumpRouted(const SignUpView());
    await tester.pumpAndSettle();

    verify(() => viewModel.load()).called(1);
    expect(find.text('Marina'), findsOneWidget);
    expect(find.text('(43) 99876-5432'), findsOneWidget);
    expect(find.text(l10n.nameErrorFull), findsOneWidget);
  });

  testWidgets('opened with no session, goes to the sign-in', (tester) async {
    whenListen(
      viewModel,
      Stream.value(const SignUpState.noSession()),
      initialState: const SignUpState.initial(),
    );
    final router = await tester.pumpRouted(const SignUpView());
    await tester.pumpAndSettle();

    expect(router.uri.path, '/sign-in');
  });

  testWidgets('opened with the sign-up done, goes to Início', (tester) async {
    whenListen(
      viewModel,
      Stream.value(const SignUpState.alreadyComplete()),
      initialState: const SignUpState.initial(),
    );
    final router = await tester.pumpRouted(const SignUpView());
    await tester.pumpAndSettle();

    expect(router.uri.path, '/home');
  });

  testWidgets('while saving, back, the gesture and the fields wait', (
    tester,
  ) async {
    when(() => viewModel.state).thenReturn(const SignUpState.loading());
    await tester.pumpRouted(const SignUpView());

    final navigator = tester.state<NavigatorState>(find.byType(Navigator).last);
    await navigator.maybePop();
    await tester.pump();

    verifyNever(() => viewModel.leave());
    for (final field in tester.widgetList<HTextField>(
      find.byType(HTextField),
    )) {
      expect(field.enabled, isFalse);
    }
  });

  testWidgets('a failure keeps the name and the mobile typed', (tester) async {
    whenListen(
      viewModel,
      Stream.fromIterable(const [
        SignUpState.loading(),
        SignUpState.failure(NetworkFailure()),
      ]),
      initialState: const SignUpState.initial(),
    );
    await tester.pumpRouted(const SignUpView());
    await tester.enterText(field(l10n.nameLabel), 'Marina Souza');
    await tester.pumpAndSettle();

    expect(find.text('Marina Souza'), findsOneWidget);
    expect(find.text(l10n.errorOfflineTitle), findsOneWidget);
  });
}
