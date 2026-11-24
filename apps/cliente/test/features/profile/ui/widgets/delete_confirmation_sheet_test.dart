import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/features/auth/ui/widgets/form_message.dart';
import 'package:horelia_cliente/features/profile/domain/entities/account.dart';
import 'package:horelia_cliente/features/profile/ui/view_models/delete_confirmation_state.dart';
import 'package:horelia_cliente/features/profile/ui/view_models/delete_confirmation_view_model.dart';
import 'package:horelia_cliente/features/profile/ui/widgets/delete_confirmation_sheet.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_ui/horelia_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/flow_f_fixtures.dart';
import '../../../../helpers/pump_app.dart';

class _MockDeleteConfirmationViewModel
    extends MockCubit<DeleteConfirmationState>
    implements DeleteConfirmationViewModel;

void main() {
  late _MockDeleteConfirmationViewModel viewModel;

  /// What the sheet answered, once it closed.
  late List<DeleteConfirmationOutcome?> answers;

  setUp(() {
    answers = [];
    viewModel = _MockDeleteConfirmationViewModel();
    when(() => viewModel.state)
        .thenReturn(const DeleteConfirmationState.typing(secondsToResend: 45));
    when(() => viewModel.start()).thenAnswer((_) async {});
    when(() => viewModel.resend()).thenAnswer((_) async {});
    when(() => viewModel.confirm(any())).thenAnswer((_) async {});
    getIt.registerFactory<DeleteConfirmationViewModel>(() => viewModel);
  });

  tearDown(getIt.reset);

  Finder title() => find.text(l10n.deleteConfirmTitle);
  Finder code() => find.byType(EditableText);
  Finder deleteButton() =>
      find.widgetWithText(HButton, l10n.deleteConfirmAction);

  /// The screen under the sheet, with a button that opens it.
  Future<void> open(WidgetTester tester) async {
    await tester.pumpApp(
      Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: TextButton(
              onPressed: () async => answers.add(
                await showDeleteConfirmation(context, marinaDeletion),
              ),
              child: const Text('excluir'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('excluir'));
    await tester.pumpAndSettle();
  }

  testWidgets('says what happens and where the code went, and sends it', (
    tester,
  ) async {
    await open(tester);

    verify(() => viewModel.start()).called(1);
    expect(title(), findsOneWidget);
    expect(find.text(l10n.deleteConfirmMessage(2)), findsOneWidget);
    expect(
      find.text(
        '${l10n.deleteConfirmCodeSentTo} marina@email.com.',
        findRichText: true,
      ),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel(l10n.codeFieldLabel), findsOneWidget);
    // The main action is the safe one; the red one is the outline.
    final keep = tester.widget<HButton>(
      find.widgetWithText(HButton, l10n.deleteAccountKeep),
    );
    final delete = tester.widget<HButton>(deleteButton());
    expect(keep.variant, HButtonVariant.primary);
    expect((delete.variant, delete.danger), (HButtonVariant.outline, true));
  });

  testWidgets('counts the appointments in the right words', (tester) async {
    expect(
      l10n.deleteConfirmMessage(0),
      'Os seus dados são apagados e não podem ser recuperados.',
    );
    expect(
      l10n.deleteConfirmMessage(1),
      'O seu horário marcado é cancelado, e os seus dados não podem ser '
      'recuperados.',
    );
    expect(
      l10n.deleteConfirmMessage(3),
      'Os seus 3 horários marcados são cancelados, e os seus dados não '
      'podem ser recuperados.',
    );
  });

  testWidgets('says the code is on its way', (tester) async {
    when(() => viewModel.state)
        .thenReturn(const DeleteConfirmationState.sending());
    await open(tester);

    expect(find.text(l10n.deleteConfirmSending), findsOneWidget);
    expect(find.byType(HRing), findsOneWidget);
    await tester.enterText(code(), '123456');
    await tester.pump();
    expect(tester.widget<HButton>(deleteButton()).onPressed, isNull);
  });

  testWidgets('counts down to a new code', (tester) async {
    await open(tester);

    expect(
      find.text('${l10n.codeResendIn} 0:45', findRichText: true),
      findsOneWidget,
    );
    expect(find.text(l10n.codeResend), findsNothing);
  });

  testWidgets('then offers a new one, which empties the field', (tester) async {
    when(() => viewModel.state)
        .thenReturn(const DeleteConfirmationState.typing(secondsToResend: 0));
    await open(tester);
    await tester.enterText(code(), '482');

    await tester.tap(find.text(l10n.codeResend));
    await tester.pump();

    verify(() => viewModel.resend()).called(1);
    // The code of before stops working, so the field starts empty again.
    expect(tester.widget<EditableText>(code()).controller.text, isEmpty);
  });

  testWidgets('"Sim, excluir" waits for the six digits', (tester) async {
    await open(tester);

    expect(tester.widget<HButton>(deleteButton()).onPressed, isNull);
    await tester.enterText(code(), '12345');
    await tester.pump();
    expect(tester.widget<HButton>(deleteButton()).onPressed, isNull);
    verify(() => viewModel.edit()).called(1);

    await tester.enterText(code(), '123456');
    await tester.pump();
    await tester.tap(deleteButton());

    verify(() => viewModel.confirm('123456')).called(1);
  });

  testWidgets('a wrong or expired code shows the error under the field', (
    tester,
  ) async {
    when(
      () => viewModel.state,
    ).thenReturn(const DeleteConfirmationState.wrongCode(secondsToResend: 30));
    await open(tester);

    expect(tester.widget<HCodeField>(find.byType(HCodeField)).hasError, true);
    expect(
      tester.getSemantics(find.text(l10n.codeError)),
      isSemantics(label: l10n.codeError, isLiveRegion: true),
    );
    // As on the code screen, a new code is at hand at once.
    await tester.tap(find.text(l10n.codeResend));
    verify(() => viewModel.resend()).called(1);
  });

  testWidgets('says when the code could not be sent', (tester) async {
    when(() => viewModel.state).thenReturn(
      const DeleteConfirmationState.failure(
        failure: NetworkFailure(),
        secondsToResend: 0,
      ),
    );
    await open(tester);

    expect(
      find.text(authFailureText(l10n, const NetworkFailure())),
      findsOneWidget,
    );
    expect(find.text(l10n.codeResend), findsOneWidget);
  });

  testWidgets('a failed deletion keeps her on the sheet with the code', (
    tester,
  ) async {
    whenListen(
      viewModel,
      Stream.fromIterable([
        const DeleteConfirmationState.deleting(secondsToResend: 20),
        const DeleteConfirmationState.deleteFailed(
          failure: NetworkFailure(),
          secondsToResend: 20,
        ),
      ]),
      initialState: const DeleteConfirmationState.typing(secondsToResend: 20),
    );
    await open(tester);
    await tester.enterText(code(), '123456');
    await tester.pumpAndSettle();

    expect(title(), findsOneWidget);
    expect(
      tester.getSemantics(find.byType(HAlert)),
      isSemantics(
        label:
            '${l10n.deleteAccountFailedLead} '
            '${l10n.deleteAccountFailedMessage}',
        isLiveRegion: true,
      ),
    );
    expect(tester.widget<EditableText>(code()).controller.text, '123456');
    await tester.tap(deleteButton());
    verify(() => viewModel.confirm('123456')).called(1);
  });

  testWidgets('while deleting, nothing closes the sheet or repeats', (
    tester,
  ) async {
    when(() => viewModel.state)
        .thenReturn(const DeleteConfirmationState.deleting(secondsToResend: 0));
    await open(tester);

    expect(find.text(l10n.deleteAccountDeleting), findsOneWidget);
    expect(tester.widget<HCodeField>(find.byType(HCodeField)).enabled, false);
    expect(
      tester
          .widget<HLink>(find.widgetWithText(HLink, l10n.codeResend))
          .onPressed,
      isNull,
    );

    await tester.tap(find.text(l10n.deleteAccountDeleting));
    await tester.tap(find.text(l10n.deleteAccountKeep));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(20, 20));
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.drag(title(), const Offset(0, 600));
    await tester.pumpAndSettle();

    expect(title(), findsOneWidget);
    expect(answers, isEmpty);
    verifyNever(() => viewModel.confirm(any()));
  });

  testWidgets('"Manter minha conta" closes it without changing anything', (
    tester,
  ) async {
    await open(tester);
    await tester.enterText(code(), '123456');

    await tester.tap(find.text(l10n.deleteAccountKeep));
    await tester.pumpAndSettle();

    expect(title(), findsNothing);
    expect(answers, [null]);
    verifyNever(() => viewModel.confirm(any()));
  });

  testWidgets('closes by back, outside or pulling it down', (tester) async {
    for (final close in <Future<void> Function()>[
      () => tester.binding.handlePopRoute(),
      () => tester.tapAt(const Offset(20, 20)),
      () => tester.drag(title(), const Offset(0, 600)),
    ]) {
      await open(tester);
      await close();
      await tester.pumpAndSettle();

      expect(title(), findsNothing);
    }
    expect(answers, [null, null, null]);
  });

  testWidgets('closes with how the deletion ended', (tester) async {
    whenListen(
      viewModel,
      Stream.fromIterable([
        const DeleteConfirmationState.done(AccountDeletion.deleted),
      ]),
      initialState: const DeleteConfirmationState.deleting(secondsToResend: 0),
    );
    await open(tester);

    expect(title(), findsNothing);
    expect(answers, [DeleteConfirmationOutcome.deleted]);
  });

  testWidgets('an expired code says so, with a new code at hand', (
    tester,
  ) async {
    when(
      () => viewModel.state,
    ).thenReturn(const DeleteConfirmationState.codeExpired(secondsToResend: 0));
    await open(tester);

    expect(find.text(l10n.deleteConfirmCodeExpired), findsOneWidget);
    await tester.tap(find.text(l10n.codeResend));
    await tester.pump();
    verify(() => viewModel.resend()).called(1);
  });

  testWidgets('a refusal closes the sheet with its outcome', (tester) async {
    whenListen(
      viewModel,
      Stream.fromIterable([const DeleteConfirmationState.refused()]),
      initialState: const DeleteConfirmationState.deleting(secondsToResend: 0),
    );
    await open(tester);

    expect(title(), findsNothing);
    expect(answers, [DeleteConfirmationOutcome.refused]);
  });
}
