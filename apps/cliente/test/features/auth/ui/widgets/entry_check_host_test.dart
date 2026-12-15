import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/features/auth/domain/services/entry_check.dart';
import 'package:horelia_cliente/features/auth/ui/view_models/sign_in_state.dart';
import 'package:horelia_cliente/features/auth/ui/view_models/sign_in_view_model.dart';
import 'package:horelia_cliente/features/auth/ui/views/email_sign_in_view.dart';
import 'package:horelia_cliente/features/auth/ui/widgets/entry_check_host.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_ui/horelia_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fake_entry_check.dart';
import '../../../../helpers/pump_app.dart';
import '../../../../helpers/pump_routed.dart';

class _MockSignInViewModel extends MockCubit<SignInState>
    implements SignInViewModel;

const Key _frame = Key('entry-check-frame');

/// The entry check on the e-mail step (spec 010, FR-030): "Conferindo…",
/// the page out of sight, and the challenge in an accessible sheet.
void main() {
  late _MockSignInViewModel viewModel;
  late FakeEntryCheck check;

  setUp(() {
    viewModel = _MockSignInViewModel();
    check = FakeEntryCheck();
    when(() => viewModel.state).thenReturn(const SignInState.initial());
    when(() => viewModel.requestCode(any())).thenAnswer((_) async {});
    getIt
      ..registerFactory<SignInViewModel>(() => viewModel)
      ..registerSingleton<EntryCheck>(check)
      ..registerSingleton<EntryCheckFrameBuilder>(
        (_) => const SizedBox.expand(key: _frame),
      );
  });

  tearDown(() async {
    await getIt.reset();
    await check.dispose();
  });

  testWidgets('"Conferindo…" on the button while it checks, all off', (
    tester,
  ) async {
    when(() => viewModel.state)
        .thenReturn(const SignInState.loading(busy: SignInBusy.checking));
    await tester.pumpRouted(const EmailSignInView());

    final send = tester.widget<HButton>(find.byType(HButton));
    expect(send.label, l10n.entryCheckChecking);
    expect(send.loading, isTrue);
    expect(send.onPressed, isNull);
    expect(tester.widget<HTextField>(find.byType(HTextField)).enabled, isFalse);
  });

  testWidgets('a check that failed says so under the field', (tester) async {
    when(() => viewModel.state).thenReturn(
      const SignInState.failure(
        failure: ConflictFailure(code: EntryCheckCodes.failed),
      ),
    );
    await tester.pumpRouted(const EmailSignInView());

    expect(find.text(l10n.entryCheckFailed), findsOneWidget);
    expect(
      l10n.entryCheckFailed,
      'Não conseguimos confirmar agora. Tente de novo em instantes.',
    );
  });

  testWidgets('the Auth refusing the token says the same', (tester) async {
    when(() => viewModel.state).thenReturn(
      const SignInState.failure(
        failure: ServerFailure(code: EntryCheckCodes.refusedByServer),
      ),
    );
    await tester.pumpRouted(const EmailSignInView());

    expect(find.text(l10n.entryCheckFailed), findsOneWidget);
  });

  testWidgets('the page stays in a 1 × 1 frame, out of the screen reader', (
    tester,
  ) async {
    await tester.pumpRouted(const EmailSignInView());
    expect(find.byKey(_frame), findsNothing);

    check.moveTo(EntryCheckStage.invisible);
    await tester.pumpAndSettle();

    expect(find.byKey(_frame), findsOneWidget);
    expect(tester.getSize(find.byKey(_frame)), const Size(1, 1));
    expect(
      find.ancestor(
        of: find.byKey(_frame),
        matching: find.byType(ExcludeSemantics),
      ),
      findsWidgets,
    );

    check.moveTo(EntryCheckStage.idle);
    await tester.pumpAndSettle();
    expect(find.byKey(_frame), findsNothing);
  });

  testWidgets('a challenge opens in a sheet, which closes when it ends', (
    tester,
  ) async {
    await tester.pumpRouted(const EmailSignInView());

    check
      ..moveTo(EntryCheckStage.invisible)
      ..moveTo(EntryCheckStage.challenge);
    await tester.pumpAndSettle();

    expect(find.text(l10n.entryCheckTitle), findsOneWidget);
    expect(find.text(l10n.entryCheckMessage), findsOneWidget);
    expect(find.byKey(_frame), findsOneWidget);
    expect(find.bySemanticsLabel(l10n.entryCheckFrameLabel), findsOneWidget);
    expect(
      tester.getSize(find.byKey(_frame)).height,
      EntryCheckSheet.frameHeight,
    );

    check.answer(const Success('token'));
    await tester.pumpAndSettle();

    expect(find.text(l10n.entryCheckTitle), findsNothing);
    expect(check.cancelled, isFalse);
  });

  testWidgets('"Cancelar" on the challenge gives up the request', (
    tester,
  ) async {
    await tester.pumpRouted(const EmailSignInView());
    check.moveTo(EntryCheckStage.challenge);
    await tester.pumpAndSettle();

    await tester.tap(find.text(l10n.entryCheckCancel));
    await tester.pumpAndSettle();

    expect(check.cancelled, isTrue);
    expect(find.text(l10n.entryCheckTitle), findsNothing);
  });

  testWidgets('without the check in the build, nothing of it shows', (
    tester,
  ) async {
    await getIt.unregister<EntryCheck>();
    getIt.registerSingleton<EntryCheck>(const NoEntryCheck());
    await tester.pumpRouted(const EmailSignInView());

    expect(find.byKey(_frame), findsNothing);
    expect(
      tester.widget<HButton>(find.byType(HButton)).label,
      l10n.signInSendCode,
    );
  });
}
