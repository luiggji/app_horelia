import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/features/profile/ui/view_models/account_state.dart';
import 'package:horelia_cliente/features/profile/ui/view_models/account_view_model.dart';
import 'package:horelia_cliente/features/profile/ui/view_models/sign_out_everywhere_state.dart';
import 'package:horelia_cliente/features/profile/ui/view_models/sign_out_everywhere_view_model.dart';
import 'package:horelia_cliente/features/profile/ui/views/account_view.dart';
import 'package:horelia_ui/horelia_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/flow_f_fixtures.dart';
import '../../../../helpers/pump_app.dart';
import '../../../../helpers/pump_routed.dart';

class _MockAccountViewModel extends MockCubit<AccountState>
    implements AccountViewModel;

class _MockSignOutEverywhereViewModel extends MockCubit<SignOutEverywhereState>
    implements SignOutEverywhereViewModel;

/// "Sair de todos os lugares" in Meus dados (spec 010, FR-029).
void main() {
  late _MockAccountViewModel account;
  late _MockSignOutEverywhereViewModel signOut;

  setUp(() {
    account = _MockAccountViewModel();
    signOut = _MockSignOutEverywhereViewModel();
    when(() => account.state).thenReturn(AccountState.form(marina));
    when(() => account.load()).thenAnswer((_) async {});
    when(() => signOut.state)
        .thenReturn(const SignOutEverywhereState.initial());
    when(() => signOut.confirm()).thenAnswer((_) async {});
    getIt
      ..registerFactory<AccountViewModel>(() => account)
      ..registerFactory<SignOutEverywhereViewModel>(() => signOut);
  });

  tearDown(getIt.reset);

  Finder row() =>
      find.widgetWithText(HSettingsRow, l10n.signOutEverywhereAction);

  Future<void> openSheet(WidgetTester tester) async {
    await tester.ensureVisible(row());
    await tester.pumpAndSettle();
    await tester.tap(row());
    await tester.pumpAndSettle();
  }

  testWidgets('at the end of Meus dados, under Segurança', (tester) async {
    await tester.pumpRouted(const AccountView());
    await tester.ensureVisible(row());
    await tester.pumpAndSettle();

    expect(find.text(l10n.accountSecurity), findsOneWidget);
    expect(find.text(l10n.signOutEverywhereSubtitle), findsOneWidget);
  });

  testWidgets('asks first; kept, she stays on Meus dados', (tester) async {
    final router = await tester.pumpRouted(const AccountView());
    await openSheet(tester);

    expect(find.text(l10n.signOutEverywhereTitle), findsOneWidget);
    await tester.tap(find.text(l10n.signOutEverywhereKeep));
    await tester.pumpAndSettle();

    expect(find.text(l10n.signOutEverywhereTitle), findsNothing);
    expect(router.uri.path, '/start');
  });

  testWidgets('done, the entry screen with nothing under it', (tester) async {
    whenListen(
      signOut,
      Stream.value(const SignOutEverywhereState.done(othersEnded: true)),
      initialState: const SignOutEverywhereState.initial(),
    );
    final router = await tester.pumpRouted(const AccountView());
    await openSheet(tester);

    expect(routeShown('sign-in'), findsOneWidget);
    expect(router.uri.path, '/sign-in');
    expect(router.canPop(), isFalse);
    expect(find.text(l10n.signOutEverywhereOnlyHere), findsNothing);
  });

  testWidgets('only this phone out: the entry screen says so', (tester) async {
    whenListen(
      signOut,
      Stream.value(const SignOutEverywhereState.done(othersEnded: false)),
      initialState: const SignOutEverywhereState.initial(),
    );
    await tester.pumpRouted(const AccountView());
    await openSheet(tester);

    expect(routeShown('sign-in'), findsOneWidget);
    expect(find.text(l10n.signOutEverywhereOnlyHere), findsOneWidget);
  });

  testWidgets('while saving, it waits', (tester) async {
    when(() => account.state)
        .thenReturn(AccountState.form(marina, saving: true));
    await tester.pumpRouted(const AccountView());
    await tester.ensureVisible(row());
    await tester.pumpAndSettle();

    expect(tester.widget<HSettingsRow>(row()).onPressed, isNull);
  });
}
