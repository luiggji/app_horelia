import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/app/text/marked_text.dart';
import 'package:horelia_cliente/features/profile/domain/entities/account.dart';
import 'package:horelia_cliente/features/profile/ui/view_models/delete_account_state.dart';
import 'package:horelia_cliente/features/profile/ui/view_models/delete_account_view_model.dart';
import 'package:horelia_cliente/features/profile/ui/view_models/delete_confirmation_state.dart';
import 'package:horelia_cliente/features/profile/ui/view_models/delete_confirmation_view_model.dart';
import 'package:horelia_cliente/features/profile/ui/view_models/privacy_state.dart';
import 'package:horelia_cliente/features/profile/ui/view_models/privacy_view_model.dart';
import 'package:horelia_cliente/features/profile/ui/views/delete_account_view.dart';
import 'package:horelia_cliente/features/profile/ui/views/privacy_view.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_ui/horelia_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/flow_f_fixtures.dart';
import '../../../../helpers/pump_app.dart';
import '../../../../helpers/pump_routed.dart';

class _MockPrivacyViewModel extends MockCubit<PrivacyState>
    implements PrivacyViewModel;

class _MockDeleteAccountViewModel extends MockCubit<DeleteAccountState>
    implements DeleteAccountViewModel;

class _MockDeleteConfirmationViewModel
    extends MockCubit<DeleteConfirmationState>
    implements DeleteConfirmationViewModel;

void main() {
  setUpAll(() => registerFallbackValue(AccountDeletion.deleted));
  tearDown(getIt.reset);

  Future<void> tapText(WidgetTester tester, String text) async {
    await tester.scrollUntilVisible(
      find.text(text),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
  }

  group('Privacidade', () {
    late _MockPrivacyViewModel viewModel;

    setUp(() {
      viewModel = _MockPrivacyViewModel();
      when(() => viewModel.state).thenReturn(const PrivacyState.success());
      when(() => viewModel.load()).thenAnswer((_) async {});
      getIt.registerFactory<PrivacyViewModel>(() => viewModel);
    });

    testWidgets('says what Horélia keeps, at the top', (tester) async {
      await tester.pumpRouted(const PrivacyView());

      verify(() => viewModel.load()).called(1);
      expect(find.text(l10n.profilePrivacy), findsOneWidget);
      expect(
        tester.getSemantics(find.byType(HAlert)),
        isSemantics(label: '${l10n.privacyNotice} ${l10n.privacyNoticeStrong}'),
      );
      expect(find.byIcon(HoreliaIcons.privacy), findsOneWidget);
    });

    testWidgets('no news and offers line until its own spec (spec 006, Q5)', (
      tester,
    ) async {
      for (final state in const [
        PrivacyState.success(),
        PrivacyState.loading(),
        PrivacyState.failure(NetworkFailure()),
      ]) {
        when(() => viewModel.state).thenReturn(state);
        await tester.pumpRouted(const PrivacyView());

        expect(find.text('Novidades e ofertas'), findsNothing);
        expect(find.textContaining('você escolhe por onde'), findsNothing);
        expect(find.text(l10n.privacyExportTitle), findsOneWidget);
      }
    });

    testWidgets('each row opens its screen', (tester) async {
      for (final (row, route) in [
        (l10n.privacyLocationTitle, 'topic location-permission'),
        (l10n.privacyPhotosTitle, 'topic photos-permission'),
        (l10n.legalPrivacy, 'topic privacy-policy'),
        (l10n.legalTerms, 'topic terms'),
        (l10n.deleteAccountAction, 'delete-account'),
      ]) {
        await tester.pumpRouted(const PrivacyView());

        await tapText(tester, row);

        expect(routeShown(route), findsOneWidget, reason: row);
      }
    });

    testWidgets('"baixar uma cópia" asks for it, and says it was received', (
      tester,
    ) async {
      when(() => viewModel.requestDataCopy()).thenAnswer((_) async {});
      whenListen(
        viewModel,
        Stream.fromIterable(const [
          PrivacyState.success(copy: DataCopyStatus.requested),
        ]),
        initialState: const PrivacyState.success(),
      );
      await tester.pumpRouted(const PrivacyView());
      await tester.pump();

      expect(find.text(l10n.dataCopyRequested), findsOneWidget);
      verify(() => viewModel.copyAnswerShown()).called(1);

      await tapText(tester, l10n.privacyExportTitle);
      verify(() => viewModel.requestDataCopy()).called(1);
      await tester.pump(const Duration(seconds: 10));
      await tester.pumpAndSettle();
    });

    testWidgets('a failed request shows the general error', (tester) async {
      whenListen(
        viewModel,
        Stream.fromIterable(const [
          PrivacyState.success(copy: DataCopyStatus.failed),
        ]),
        initialState: const PrivacyState.success(),
      );
      await tester.pumpRouted(const PrivacyView());
      await tester.pump();

      expect(find.text(l10n.errorGenericTitle), findsOneWidget);
      await tester.pump(const Duration(seconds: 10));
      await tester.pumpAndSettle();
    });

    testWidgets('while asking, the row waits', (tester) async {
      when(
        () => viewModel.state,
      ).thenReturn(const PrivacyState.success(copy: DataCopyStatus.requesting));
      await tester.pumpRouted(const PrivacyView());

      final row = tester.widget<HSettingsRow>(
        find.widgetWithText(HSettingsRow, l10n.privacyExportTitle),
      );
      expect(row.onPressed, isNull);
    });

    testWidgets('a guest opening it by a link is invited to sign in (FR-002)', (
      tester,
    ) async {
      when(() => viewModel.state)
          .thenReturn(const PrivacyState.failure(UnauthenticatedFailure()));
      await tester.pumpRouted(const PrivacyView());

      expect(find.text(l10n.accountOnlyTitle), findsOneWidget);
      expect(find.text(l10n.privacyExportTitle), findsNothing);
      await tester.tap(find.text(l10n.signInOrCreate));
      await tester.pumpAndSettle();
      expect(routeShown('sign-in'), findsOneWidget);
    });

    testWidgets('deleting the account is the only thing in red', (
      tester,
    ) async {
      await tester.pumpRouted(const PrivacyView());
      await tester.scrollUntilVisible(
        find.text(l10n.deleteAccountAction),
        200,
        scrollable: find.byType(Scrollable).first,
      );

      final rows = tester.widgetList<HSettingsRow>(find.byType(HSettingsRow));
      expect(rows.where((row) => row.danger).map((row) => row.title), [
        l10n.deleteAccountAction,
      ]);
    });

    testWidgets('back goes to Perfil when there is nothing under it', (
      tester,
    ) async {
      final router = await tester.pumpRouted(const PrivacyView());

      await tester.tap(find.byIcon(HoreliaIcons.back));
      await tester.pumpAndSettle();

      expect(router.uri.path, '/profile');
    });
  });

  group('Excluir a sua conta', () {
    late _MockDeleteAccountViewModel viewModel;
    late _MockDeleteConfirmationViewModel confirmation;

    setUp(() {
      viewModel = _MockDeleteAccountViewModel();
      when(() => viewModel.state)
          .thenReturn(const DeleteAccountState.ready(marinaDeletion));
      when(() => viewModel.load()).thenAnswer((_) async {});
      getIt.registerFactory<DeleteAccountViewModel>(() => viewModel);
      confirmation = _MockDeleteConfirmationViewModel();
      when(
        () => confirmation.state,
      ).thenReturn(const DeleteConfirmationState.typing(secondsToResend: 45));
      when(() => confirmation.start()).thenAnswer((_) async {});
      getIt.registerFactory<DeleteConfirmationViewModel>(() => confirmation);
    });

    Finder sheetTitle() => find.text(l10n.deleteConfirmTitle);

    Future<void> markAndDelete(WidgetTester tester) async {
      await tester.tap(find.byType(HCheckbox));
      await tester.pump();
      await tester.tap(find.text(l10n.deleteAccountAction));
      await tester.pumpAndSettle();
    }

    testWidgets('loads on opening and shows the skeleton meanwhile', (
      tester,
    ) async {
      when(() => viewModel.state)
          .thenReturn(const DeleteAccountState.loading());
      await tester.pumpRouted(const DeleteAccountView());

      verify(() => viewModel.load()).called(1);
      expect(find.byType(HSkeleton), findsWidgets);
      expect(find.text(l10n.deleteAccountAction), findsNothing);
    });

    testWidgets('says what happens before asking', (tester) async {
      await tester.pumpRouted(const DeleteAccountView());

      expect(find.text(l10n.deleteAccountTitle), findsOneWidget);
      expect(find.text(l10n.deleteAccountIntro('Marina')), findsOneWidget);
      expect(
        find.text(
          'Os seus 2 horários marcados são cancelados, e os salões são '
          'avisados.',
          findRichText: true,
        ),
        findsOneWidget,
      );
      expect(
        find.text(l10n.deleteAccountData, findRichText: true),
        findsOneWidget,
      );
      // Without reviews, nothing about them (spec 007).
      expect(find.textContaining('avaliaç', findRichText: true), findsNothing);
      expect(
        find.text(l10n.deleteAccountRecords, findRichText: true),
        findsOneWidget,
      );
    });

    testWidgets('counts the appointments in the right words', (tester) async {
      for (final (count, text) in [
        (0, 'Você não tem horários marcados para cancelar.'),
        (1, 'O seu horário marcado é cancelado, e o salão é avisado.'),
      ]) {
        when(() => viewModel.state).thenReturn(
          DeleteAccountState.ready(
            AccountDeletionSummary(
              firstName: 'Marina',
              upcomingAppointments: count,
              email: 'marina@email.com',
            ),
          ),
        );
        await tester.pumpRouted(const DeleteAccountView());

        expect(find.text(text, findRichText: true), findsOneWidget);
      }
    });

    testWidgets('the red button only opens the final sheet once marked', (
      tester,
    ) async {
      await tester.pumpRouted(const DeleteAccountView());

      await tester.tap(find.text(l10n.deleteAccountAction));
      await tester.pumpAndSettle();
      expect(sheetTitle(), findsNothing);

      // Tapping the sentence marks the box too.
      await tester.tap(find.text(l10n.deleteAccountUnderstand));
      await tester.pump();
      expect(
        tester.getSemantics(find.byType(HCheckbox)),
        isSemantics(label: l10n.deleteAccountUnderstand, isChecked: true),
      );
      await tester.tap(find.byType(HCheckbox));
      await tester.pump();
      await tester.tap(find.text(l10n.deleteAccountAction));
      await tester.pumpAndSettle();
      expect(sheetTitle(), findsNothing);

      await markAndDelete(tester);
      expect(sheetTitle(), findsOneWidget);
      verify(() => confirmation.start()).called(1);
    });

    testWidgets('a double tap opens a single sheet', (tester) async {
      await tester.pumpRouted(const DeleteAccountView());
      await tester.tap(find.byType(HCheckbox));
      await tester.pump();

      final button = find.widgetWithText(HButton, l10n.deleteAccountAction);
      tester.widget<HButton>(button).onPressed!();
      tester.widget<HButton>(button).onPressed!();
      await tester.pumpAndSettle();

      expect(sheetTitle(), findsOneWidget);
      verify(() => confirmation.start()).called(1);
    });

    testWidgets('keeping the account in the sheet changes nothing', (
      tester,
    ) async {
      final router = await tester.pumpRouted(const DeleteAccountView());
      await markAndDelete(tester);

      await tester.tap(
        find.descendant(
          of: find.byType(BottomSheet),
          matching: find.text(l10n.deleteAccountKeep),
        ),
      );
      await tester.pumpAndSettle();

      expect(sheetTitle(), findsNothing);
      // Still on the screen, as it was.
      expect(router.uri.path, '/start');
      expect(find.text(l10n.deleteAccountTitle), findsOneWidget);
      verifyNever(() => viewModel.finish(any()));

      // It can be opened again.
      await tester.tap(find.text(l10n.deleteAccountAction));
      await tester.pumpAndSettle();
      expect(sheetTitle(), findsOneWidget);
    });

    testWidgets('hands how the sheet ended to the screen', (tester) async {
      whenListen(
        confirmation,
        Stream.fromIterable([
          const DeleteConfirmationState.done(AccountDeletion.deleted),
        ]),
        initialState: const DeleteConfirmationState.deleting(
          secondsToResend: 0,
        ),
      );
      await tester.pumpRouted(const DeleteAccountView());
      await markAndDelete(tester);

      expect(sheetTitle(), findsNothing);
      verify(() => viewModel.finish(AccountDeletion.deleted)).called(1);
    });

    testWidgets('a refusal from the sheet reads the summary again', (
      tester,
    ) async {
      when(() => viewModel.refused()).thenAnswer((_) async {});
      whenListen(
        confirmation,
        Stream.fromIterable([const DeleteConfirmationState.refused()]),
        initialState: const DeleteConfirmationState.deleting(
          secondsToResend: 0,
        ),
      );
      await tester.pumpRouted(const DeleteAccountView());
      await markAndDelete(tester);

      expect(sheetTitle(), findsNothing);
      verify(() => viewModel.refused()).called(1);
      verifyNever(() => viewModel.finish(any()));
    });

    testWidgets('the only owner sees the refusal with the names, and no '
        'button sends a code', (tester) async {
      when(() => viewModel.state).thenReturn(
        DeleteAccountState.blocked(
          marinaDeletion.copyWith(
            blockingEstablishments: ['Studio Bela', 'Espaço Flor'],
          ),
        ),
      );
      final router = await tester.pumpRouted(const DeleteAccountView());

      final message = l10n.deleteAccountRefusedMessage(
        'Studio Bela e Espaço Flor',
      );
      expect(
        tester.getSemantics(find.byType(HAlert)),
        isSemantics(
          label: '${l10n.deleteAccountRefusedTitle} $message',
          isLiveRegion: true,
        ),
      );
      expect(find.text(l10n.deleteAccountAction), findsNothing);
      expect(find.byType(HCheckbox), findsNothing);
      await tester.tap(find.text(l10n.deleteAccountKeep));
      await tester.pumpAndSettle();
      expect(router.uri.path, '/profile');
    });

    testWidgets('drafts to close are said before the confirmation', (
      tester,
    ) async {
      when(() => viewModel.state).thenReturn(
        DeleteAccountState.ready(
          marinaDeletion.copyWith(draftsToClose: ['Studio Novo']),
        ),
      );
      await tester.pumpRouted(const DeleteAccountView());

      expect(
        find.text(l10n.deleteAccountDraftNotice('Studio Novo')),
        findsOneWidget,
      );
      expect(find.text(l10n.deleteAccountAction), findsOneWidget);
    });

    testWidgets('with devices, says the notifications stop on all of them', (
      tester,
    ) async {
      when(() => viewModel.state).thenReturn(
        DeleteAccountState.ready(marinaDeletion.copyWith(pushDevices: 2)),
      );
      await tester.pumpRouted(const DeleteAccountView());

      expect(find.text(l10n.deleteAccountPushDevices), findsOneWidget);
    });

    testWidgets('her reviews stay without her name; photos go (spec 007)', (
      tester,
    ) async {
      for (final (reviews, photos, text) in [
        (2, 0, 'As suas 2 avaliações continuam no ar, sem o seu nome.'),
        (
          2,
          3,
          'As suas 2 avaliações continuam no ar, sem o seu nome. '
              'As 3 fotos das suas avaliações são apagadas.',
        ),
        (
          1,
          1,
          'A sua avaliação continua no ar, sem o seu nome. '
              'A foto das suas avaliações é apagada.',
        ),
        // The photos of a review off the air are erased too.
        (0, 2, 'As 2 fotos das suas avaliações são apagadas.'),
      ]) {
        when(() => viewModel.state).thenReturn(
          DeleteAccountState.ready(
            marinaDeletion.copyWith(liveReviews: reviews, reviewPhotos: photos),
          ),
        );
        await tester.pumpRouted(const DeleteAccountView());

        expect(find.text(text, findRichText: true), findsOneWidget);
      }
    });

    testWidgets('with no device, nothing about notifications', (tester) async {
      when(() => viewModel.state)
          .thenReturn(const DeleteAccountState.ready(marinaDeletion));
      await tester.pumpRouted(const DeleteAccountView());

      expect(find.text(l10n.deleteAccountPushDevices), findsNothing);
    });

    test('names are joined in Portuguese', () {
      expect(joinNames(const []), '');
      expect(joinNames(const ['A']), 'A');
      expect(joinNames(const ['A', 'B']), 'A e B');
      expect(joinNames(const ['A', 'B', 'C']), 'A, B e C');
    });

    testWidgets('deleted, goes back to the first screen of the app', (
      tester,
    ) async {
      whenListen(
        viewModel,
        Stream.fromIterable([const DeleteAccountState.deleted()]),
        initialState: const DeleteAccountState.ready(marinaDeletion),
      );
      await tester.pumpRouted(const DeleteAccountView());
      await tester.pumpAndSettle();

      expect(routeShown('sign-in'), findsOneWidget);
    });

    testWidgets('"manter minha conta" and back leave the screen', (
      tester,
    ) async {
      var router = await tester.pumpRouted(const DeleteAccountView());
      await tester.tap(find.text(l10n.deleteAccountKeep));
      await tester.pumpAndSettle();
      expect(router.uri.path, '/profile');

      router = await tester.pumpRouted(const DeleteAccountView());
      await tester.tap(find.bySemanticsLabel(l10n.back));
      await tester.pumpAndSettle();
      expect(router.uri.path, '/profile');
    });

    testWidgets('offers a retry when it fails to load', (tester) async {
      when(() => viewModel.state)
          .thenReturn(const DeleteAccountState.failure(ServerFailure()));
      await tester.pumpRouted(const DeleteAccountView());

      expect(find.text(l10n.errorGenericTitle), findsOneWidget);
      expect(find.text(l10n.deleteAccountAction), findsNothing);
      await tester.tap(find.text(l10n.tryAgain));
      verify(() => viewModel.load()).called(2);
    });
  });

  test('marked text puts in evidence what sits between asterisks', () {
    const strong = TextStyle(fontWeight: FontWeight.w600);

    final spans = markedSpans(
      'Os seus *2 horários* são *seus*.',
      strong: strong,
    );

    expect(spans.map((span) => (span as TextSpan).text), [
      'Os seus ',
      '2 horários',
      ' são ',
      'seus',
      '.',
    ]);
    expect(spans.map((span) => span.style), [null, strong, null, strong, null]);
    expect(markedSpans('Sem destaque.', strong: strong), hasLength(1));
  });
}
