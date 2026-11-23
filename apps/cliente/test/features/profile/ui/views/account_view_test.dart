import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/features/auth/domain/entities/auth_session.dart';
import 'package:horelia_cliente/features/profile/ui/view_models/account_state.dart';
import 'package:horelia_cliente/features/profile/ui/view_models/account_view_model.dart';
import 'package:horelia_cliente/features/profile/ui/views/account_view.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_ui/horelia_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/flow_f_fixtures.dart';
import '../../../../helpers/pump_app.dart';
import '../../../../helpers/pump_routed.dart';

class _MockAccountViewModel extends MockCubit<AccountState>
    implements AccountViewModel;

void main() {
  late _MockAccountViewModel viewModel;

  setUp(() {
    viewModel = _MockAccountViewModel();
    when(() => viewModel.state).thenReturn(AccountState.form(marina));
    when(() => viewModel.load()).thenAnswer((_) async {});
    when(
      () => viewModel.submit(
        name: any(named: 'name'),
        phone: any(named: 'phone'),
      ),
    ).thenAnswer((_) async {});
    getIt.registerFactory<AccountViewModel>(() => viewModel);
  });

  tearDown(getIt.reset);

  String textOf(WidgetTester tester, String label) => tester
      .widget<HTextField>(find.widgetWithText(HTextField, label))
      .controller!
      .text;

  testWidgets('loads on opening and shows the skeleton meanwhile', (
    tester,
  ) async {
    when(() => viewModel.state).thenReturn(const AccountState.loading());
    await tester.pumpRouted(const AccountView());

    verify(() => viewModel.load()).called(1);
    expect(find.text(l10n.profileMyData), findsOneWidget);
    expect(find.byType(HSkeleton), findsWidgets);
    expect(find.text(l10n.save), findsNothing);
  });

  testWidgets('fills the form with the account; the e-mail is locked', (
    tester,
  ) async {
    await tester.pumpRouted(const AccountView());

    expect(textOf(tester, l10n.nameLabel), 'Marina Souza');
    expect(textOf(tester, l10n.phoneLabel), '(43) 99812-3456');
    expect(textOf(tester, l10n.emailLabel), 'marina@email.com');
    expect(
      tester
          .widget<HTextField>(find.widgetWithText(HTextField, l10n.emailLabel))
          .enabled,
      isFalse,
    );
    expect(find.text(l10n.accountPhoneHelp), findsOneWidget);
    expect(find.text(l10n.accountEmailHelp), findsOneWidget);
  });

  testWidgets('keeps "Salvar" within reach while the keyboard is open', (
    tester,
  ) async {
    // The phone pad of the iPhone has no key that closes it.
    await tester.pumpRouted(
      const MediaQuery(
        data: MediaQueryData(
          disableAnimations: true,
          viewInsets: EdgeInsets.only(bottom: 300),
        ),
        child: AccountView(),
      ),
    );

    final keyboardTop = tester.getSize(find.byType(Scaffold)).height - 300;
    expect(
      tester.getRect(find.widgetWithText(HButton, l10n.save)).bottom,
      lessThanOrEqualTo(keyboardTop),
    );
    expect(
      tester.widget<ListView>(find.byType(ListView)).keyboardDismissBehavior,
      ScrollViewKeyboardDismissBehavior.onDrag,
    );
  });

  testWidgets('fills the form once the account arrives', (tester) async {
    whenListen(
      viewModel,
      Stream.fromIterable([AccountState.form(marina)]),
      initialState: const AccountState.loading(),
    );
    await tester.pumpRouted(const AccountView());
    await tester.pumpAndSettle();

    expect(textOf(tester, l10n.nameLabel), 'Marina Souza');
  });

  testWidgets('lists the ways of signing in that are linked', (tester) async {
    await tester.pumpRouted(const AccountView());
    await tester.scrollUntilVisible(
      find.text(l10n.signInMethodName('emailCode')),
      200,
      scrollable: find.byType(Scrollable).first,
    );

    expect(find.text(l10n.accountSignInMethods), findsOneWidget);
    expect(find.text('Google'), findsOneWidget);
    expect(find.text('Código por e-mail'), findsOneWidget);
    expect(find.text('Apple'), findsNothing);
    expect(find.text(l10n.accountLinked), findsNWidgets(2));
  });

  testWidgets('shows Apple when it is the linked one, and no photo', (
    tester,
  ) async {
    when(() => viewModel.state).thenReturn(
      AccountState.form(
        marina.copyWith(
          photoRef: null,
          signInMethods: {SignInMethod.apple, SignInMethod.emailCode},
        ),
      ),
    );
    await tester.pumpRouted(const AccountView());

    expect(find.byType(HAvatar), findsNothing);
    expect(find.byType(HIconBadge), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Apple'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Apple'), findsOneWidget);
    expect(find.text('Google'), findsNothing);
  });

  testWidgets('"salvar" sends what she typed', (tester) async {
    await tester.pumpRouted(const AccountView());

    await tester.enterText(
      find.descendant(
        of: find.widgetWithText(HTextField, l10n.nameLabel),
        matching: find.byType(EditableText),
      ),
      'Marina Alves Souza',
    );
    await tester.enterText(
      find.descendant(
        of: find.widgetWithText(HTextField, l10n.phoneLabel),
        matching: find.byType(EditableText),
      ),
      '43997001122',
    );
    await tester.tap(find.text(l10n.save));

    verify(
      () => viewModel.submit(
        name: 'Marina Alves Souza',
        phone: '(43) 99700-1122',
      ),
    ).called(1);
  });

  testWidgets('says what is wrong under each field', (tester) async {
    for (final (nameError, phoneError, nameText, phoneText) in [
      (
        ValidationReason.required,
        ValidationReason.required,
        l10n.nameErrorRequired,
        l10n.phoneErrorRequired,
      ),
      (
        ValidationReason.fullNameRequired,
        ValidationReason.notMobile,
        l10n.nameErrorFull,
        l10n.phoneErrorInvalid,
      ),
      (
        ValidationReason.tooLong,
        ValidationReason.unknownAreaCode,
        l10n.nameErrorTooLong,
        l10n.phoneErrorInvalid,
      ),
      (
        ValidationReason.invalidCharacters,
        ValidationReason.invalidLength,
        l10n.nameErrorInvalid,
        l10n.phoneErrorInvalid,
      ),
    ]) {
      when(() => viewModel.state).thenReturn(
        AccountState.form(marina, nameError: nameError, phoneError: phoneError),
      );
      await tester.pumpRouted(const AccountView());

      expect(find.text(nameText), findsOneWidget);
      expect(find.text(phoneText), findsOneWidget);
      expect(find.text(l10n.accountPhoneHelp), findsNothing);
    }
  });

  testWidgets('while saving, the button waits and the fields lock', (
    tester,
  ) async {
    when(() => viewModel.state)
        .thenReturn(AccountState.form(marina, saving: true));
    await tester.pumpRouted(const AccountView());

    expect(find.text(l10n.saving), findsOneWidget);
    expect(
      tester
          .widget<HTextField>(find.widgetWithText(HTextField, l10n.nameLabel))
          .enabled,
      isFalse,
    );
    await tester.tap(find.text(l10n.saving));
    verifyNever(
      () => viewModel.submit(
        name: any(named: 'name'),
        phone: any(named: 'phone'),
      ),
    );
  });

  testWidgets('says when the account could not be saved', (tester) async {
    when(() => viewModel.state).thenReturn(
      AccountState.form(marina, saveFailure: const NetworkFailure()),
    );
    await tester.pumpRouted(const AccountView());

    expect(
      tester.getSemantics(find.byType(HAlert)),
      isSemantics(
        label: '${l10n.accountSaveFailedLead} ${l10n.accountSaveFailedMessage}',
        isLiveRegion: true,
      ),
    );
  });

  testWidgets('saved, it closes and confirms', (tester) async {
    whenListen(
      viewModel,
      Stream.fromIterable([AccountState.saved(marina)]),
      initialState: AccountState.form(marina, saving: true),
    );
    final router = await tester.pumpRouted(const AccountView());
    await tester.pumpAndSettle();

    // Nothing under it in this test, so closing goes to the profile.
    expect(router.uri.path, '/profile');
  });

  testWidgets('"trocar foto" opens its placeholder', (tester) async {
    await tester.pumpRouted(const AccountView());

    await tester.tap(find.text(l10n.accountChangePhoto));
    await tester.pumpAndSettle();

    expect(routeShown('topic change-photo'), findsOneWidget);
  });

  testWidgets('offers a retry when it fails to load', (tester) async {
    when(() => viewModel.state)
        .thenReturn(const AccountState.failure(NetworkFailure()));
    await tester.pumpRouted(const AccountView());

    expect(find.text(l10n.errorOfflineTitle), findsOneWidget);
    expect(find.text(l10n.save), findsNothing);
    await tester.tap(find.text(l10n.tryAgain));
    verify(() => viewModel.load()).called(2);
  });

  testWidgets('back goes to Perfil when there is nothing under it', (
    tester,
  ) async {
    final router = await tester.pumpRouted(const AccountView());

    await tester.tap(find.byIcon(HoreliaIcons.back));
    await tester.pumpAndSettle();

    expect(router.uri.path, '/profile');
  });
}
