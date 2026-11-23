import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/app/di/injector.dart';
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
        adult: any(named: 'adult'),
      ),
    ).thenAnswer((_) async {});
    getIt.registerFactory<SignUpViewModel>(() => viewModel);
  });

  tearDown(getIt.reset);

  Finder field(String label) => find.descendant(
    of: find.widgetWithText(HTextField, label),
    matching: find.byType(EditableText),
  );

  testWidgets('sends what was typed and marked', (tester) async {
    await tester.pumpRouted(const SignUpView());

    await tester.enterText(field(l10n.nameLabel), 'Marina Souza');
    verify(() => viewModel.nameChanged('Marina Souza')).called(1);
    await tester.enterText(field(l10n.phoneLabel), '43998765432');
    expect(find.text('(43) 99876-5432'), findsOneWidget);

    await tester.tap(find.byType(HCheckbox));
    await tester.pump();
    await tester.tap(find.text(l10n.signUpSubmit));

    verify(
      () => viewModel.submit(
        name: 'Marina Souza',
        phone: '(43) 99876-5432',
        adult: true,
      ),
    ).called(1);
  });

  testWidgets('asks only for the age and terms, not for marketing', (
    tester,
  ) async {
    await tester.pumpRouted(const SignUpView());

    expect(find.byType(HCheckbox), findsOneWidget);
    expect(find.bySemanticsLabel(l10n.signUpAdultLabel), findsOneWidget);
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

  testWidgets('asks for the age and terms confirmation', (tester) async {
    when(() => viewModel.state)
        .thenReturn(const SignUpState.initial(adultMissing: true));
    await tester.pumpRouted(const SignUpView());

    expect(find.text(l10n.signUpAdultRequired), findsOneWidget);
  });

  testWidgets('waits with the button turning and the form off', (tester) async {
    when(() => viewModel.state).thenReturn(const SignUpState.loading());
    await tester.pumpRouted(const SignUpView());

    final submit = tester.widget<HButton>(
      find.widgetWithText(HButton, l10n.signUpSubmit),
    );
    expect(submit.loading, isTrue);
    expect(
      tester.widget<HCheckbox>(find.byType(HCheckbox).first).onChanged,
      isNull,
    );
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

  testWidgets('back returns to the sign-in', (tester) async {
    final router = await tester.pumpRouted(const SignUpView());

    await tester.tap(find.bySemanticsLabel(l10n.back));
    await tester.pumpAndSettle();

    expect(router.uri.path, '/sign-in');
  });
}
