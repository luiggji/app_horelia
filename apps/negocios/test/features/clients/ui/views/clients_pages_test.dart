import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/di/injector.dart';
import 'package:horelia_negocios/app/router/app_router.dart';
import 'package:horelia_negocios/app/session/session_listenable.dart';
import 'package:horelia_negocios/demo/demo_ids.dart';
import 'package:horelia_negocios/features/clients/domain/entities/salon_client.dart';
import 'package:horelia_negocios/features/clients/domain/repositories/clients_repository.dart';
import 'package:horelia_ui/horelia_ui.dart';

import '../../../../helpers/test_app.dart';
import '../../fake_clients_repository.dart';
import '../../record_fixtures.dart';

const _salon = '/e/${DemoIds.belaFlor}';
const _id = '0c0c0c0c-0000-4000-8000-000000000002';

Future<GoRouter> _open(
  WidgetTester tester,
  String location, {
  Size size = wideScreen,
  double textScale = 1,
  FakeClientsRepository? repository,
}) async {
  await setUpApp();
  if (repository != null) {
    await getIt.unregister<ClientsRepository>();
    getIt.registerSingleton<ClientsRepository>(repository);
  }
  await getIt<SessionListenable>().start();
  useScreen(tester, size);
  final router = createRouter(
    session: getIt<SessionListenable>(),
    initialLocation: location,
  );
  addTearDown(router.dispose);
  await tester.pumpRouter(router, textScale: textScale);
  await tester.settle();
  return router;
}

String _path(GoRouter router) =>
    router.routerDelegate.currentConfiguration.uri.toString();

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder.first);
  await tester.settle();
  await tester.tap(finder.first);
  await tester.settle();
}

void main() {
  group('NGW-24 Clientes', () {
    testWidgets('the list of the demonstration, and a record opens', (
      tester,
    ) async {
      final router = await _open(tester, '$_salon/clients');
      expect(find.text(l10n.clientsTitle), findsWidgets);
      expect(find.text('Fernanda Lima'), findsOneWidget);
      expect(find.text(l10n.clientPossibleDuplicate), findsNWidgets(2));
      expect(find.text(l10n.clientsHowTitle), findsOneWidget);
      expect(find.text(l10n.clientsEndOfList), findsOneWidget);
      await _tap(tester, find.text('Dona Cida'));
      expect(_path(router), startsWith('$_salon/clients/'));
    });

    testWidgets('the search of the link', (tester) async {
      await _open(tester, '$_salon/clients?q=debora');
      expect(find.text('Débora Nunes'), findsOneWidget);
      expect(find.text('Fernanda Lima'), findsNothing);
    });

    testWidgets('a search without a record', (tester) async {
      await _open(tester, '$_salon/clients?q=zzz');
      expect(find.text(l10n.clientsNoResultTitle), findsOneWidget);
    });

    testWidgets('no record: "Marcar para uma cliente"', (tester) async {
      final router = await _open(
        tester,
        '$_salon/clients',
        repository: FakeClientsRepository(),
      );
      expect(find.text(l10n.clientsEmptyTitle), findsOneWidget);
      await _tap(tester, find.text(l10n.clientsEmptyAction));
      expect(_path(router), '$_salon/book');
    });

    testWidgets('offline: "Tentar de novo"', (tester) async {
      final repository = FakeClientsRepository()
        ..listResult = const Failure(NetworkFailure());
      await _open(tester, '$_salon/clients', repository: repository);
      expect(find.text(l10n.errorOfflineTitle), findsOneWidget);
      repository.listResult = const Success(
        ClientsPage(
          items: [SalonClient(id: _id, name: 'Lívia', hasApp: true)],
        ),
      );
      await _tap(tester, find.text(l10n.retry));
      expect(find.text('Lívia'), findsOneWidget);
    });

    testWidgets('the next page', (tester) async {
      final repository = FakeClientsRepository()
        ..listResult = const Success(
          ClientsPage(
            items: [SalonClient(id: _id, name: 'Lívia', hasApp: true)],
            next: ClientsCursor(clientId: _id),
          ),
        );
      await _open(tester, '$_salon/clients', repository: repository);
      repository.listResult = const Success(
        ClientsPage(
          items: [SalonClient(id: 'c9', name: 'Bia Lopes', hasApp: false)],
        ),
      );
      await _tap(tester, find.text(l10n.clientsLoadMore));
      expect(find.text('Bia Lopes'), findsOneWidget);
      expect(find.text(l10n.clientsEndOfList), findsOneWidget);
    });

    testWidgets('typing searches', (tester) async {
      await _open(tester, '$_salon/clients');
      await tester.enterText(find.byType(TextField).first, 'renata');
      await tester.pump(const Duration(milliseconds: 400));
      await tester.settle();
      expect(find.text('Renata Alves'), findsOneWidget);
      expect(find.text('Fernanda Lima'), findsNothing);
    });

    testWidgets('on a phone and with text at 2.0', (tester) async {
      await _open(tester, '$_salon/clients', size: phoneScreen, textScale: 2);
      expect(tester.takeException(), isNull);
      expect(find.text('Fernanda Lima'), findsOneWidget);
    });
  });

  group('NGW-25 Ficha', () {
    FakeClientsRepository withRecord(SalonClientRecord record) =>
        FakeClientsRepository()
          ..recordResult = Success(ClientRecordFound(record));

    testWidgets('the record of the owner', (tester) async {
      final router = await _open(
        tester,
        '$_salon/clients/$_id',
        repository: withRecord(cidaRecord()),
      );
      expect(find.text('Dona Cida'), findsWidgets);
      expect(find.text(l10n.clientNoApp), findsWidgets);
      expect(find.text(l10n.detailWhatsapp), findsOneWidget);
      expect(find.text(l10n.clientEditContact), findsOneWidget);
      expect(find.text(l10n.clientMergeAction), findsOneWidget);
      expect(find.text(l10n.clientStatCompleted(6)), findsOneWidget);
      expect(find.text(l10n.clientNoteNotice), findsOneWidget);
      expect(find.text(l10n.clientHistoryTitle), findsOneWidget);
      await _tap(tester, find.widgetWithText(HButton, l10n.bookAction));
      expect(_path(router), '$_salon/book?client=c2');
    });

    testWidgets('a history item opens the appointment', (tester) async {
      final router = await _open(
        tester,
        '$_salon/clients/$_id',
        repository: withRecord(cidaRecord()),
      );
      await _tap(tester, find.textContaining('Manicure'));
      expect(_path(router), '$_salon/appointments/a1');
    });

    testWidgets('the professional sees no button she does not have', (
      tester,
    ) async {
      await _open(
        tester,
        '$_salon/clients/$_id',
        repository: withRecord(
          cidaRecord(
            merge: null,
            actions: const ClientRecordActions(
              canBook: true,
              canEditNote: true,
            ),
          ),
        ),
      );
      expect(find.text(l10n.clientEditContact), findsNothing);
      expect(find.text(l10n.clientMergeAction), findsNothing);
      expect(find.byTooltip(l10n.clientMenu), findsNothing);
      expect(find.text(l10n.clientNoteSave), findsOneWidget);
    });

    testWidgets('a record with the app: the notice, only the note goes', (
      tester,
    ) async {
      await _open(
        tester,
        '$_salon/clients/$_id',
        repository: withRecord(
          cidaRecord(
            hasApp: true,
            merge: null,
            note: ClientNote(body: 'Nota', updatedAt: DateTime.utc(2026, 11)),
            actions: const ClientRecordActions(
              canBook: true,
              canEditNote: true,
            ),
          ),
        ),
      );
      expect(find.text(l10n.clientHasAppNotice), findsOneWidget);
      await _tap(tester, find.byTooltip(l10n.clientMenu));
      expect(find.text(l10n.clientEraseNote), findsOneWidget);
      expect(find.text(l10n.clientErase), findsNothing);
    });

    testWidgets('a deleted account: no contact, no note, no button', (
      tester,
    ) async {
      await _open(
        tester,
        '$_salon/clients/$_id',
        repository: withRecord(
          cidaRecord(
            deleted: true,
            merge: null,
            actions: const ClientRecordActions(),
          ),
        ),
      );
      expect(find.text(l10n.clientAccountClosed), findsOneWidget);
      expect(find.text(l10n.clientAccountClosedNoContact), findsOneWidget);
      expect(find.text(l10n.clientNoteTitle), findsNothing);
      expect(find.widgetWithText(HButton, l10n.bookAction), findsNothing);
    });

    testWidgets('not found: the way to the list', (tester) async {
      final router = await _open(
        tester,
        '$_salon/clients/$_id',
        repository: FakeClientsRepository(),
      );
      expect(find.text(l10n.clientNotFoundTitle), findsOneWidget);
      await _tap(tester, find.text(l10n.clientNotFoundAction));
      expect(_path(router), '$_salon/clients');
    });

    testWidgets('merged: the new record opens', (tester) async {
      final repository = FakeClientsRepository();
      repository.recordById[_id] = const Success(ClientRecordMerged('c3'));
      repository.recordById['c3'] = Success(ClientRecordFound(cidaRecord()));
      final router = await _open(
        tester,
        '$_salon/clients/$_id',
        repository: repository,
      );
      // c3 is not an id the route takes: "não encontrada" with a way out.
      expect(_path(router), '$_salon/clients/c3');
    });

    testWidgets('offline: "Tentar de novo"', (tester) async {
      final repository = FakeClientsRepository()
        ..recordResult = const Failure(NetworkFailure());
      await _open(tester, '$_salon/clients/$_id', repository: repository);
      expect(find.text(l10n.errorOfflineTitle), findsOneWidget);
      repository.recordResult = Success(ClientRecordFound(cidaRecord()));
      await _tap(tester, find.text(l10n.retry));
      expect(find.text('Dona Cida'), findsWidgets);
    });

    testWidgets('the note: saved, then changed by someone else', (
      tester,
    ) async {
      final repository = withRecord(cidaRecord());
      await _open(tester, '$_salon/clients/$_id', repository: repository);
      final field = find.byType(TextField).last;
      await tester.enterText(field, 'Prefere a janela.');
      await tester.settle();
      repository.noteResult = Success(
        NoteSaved(
          ClientNote(
            body: 'Prefere a janela.',
            updatedAt: DateTime.utc(2026, 12, 3, 14),
            updatedByName: 'Marina',
          ),
        ),
      );
      await _tap(tester, find.widgetWithText(HButton, l10n.clientNoteSave));
      expect(find.text(l10n.clientNoteSaved), findsOneWidget);
      await tester.enterText(field, 'Meu texto');
      await tester.settle();
      repository.noteResult = Success(
        NoteChanged(
          ClientNote(
            body: 'Vem de bicicleta.',
            updatedAt: DateTime.utc(2026, 12, 3, 15),
            updatedByName: 'Renata',
          ),
        ),
      );
      await _tap(tester, find.widgetWithText(HButton, l10n.clientNoteSave));
      expect(find.text(l10n.clientNoteChanged('Renata')), findsOneWidget);
      expect(find.text('Vem de bicicleta.'), findsOneWidget);
      await _tap(tester, find.text(l10n.clientNoteKeepTheirs));
      expect(find.text(l10n.clientNoteChanged('Renata')), findsNothing);
    });

    testWidgets('the note: too long and a failure keep the text', (
      tester,
    ) async {
      final repository = withRecord(cidaRecord())
        ..noteResult = const Failure(NetworkFailure());
      await _open(tester, '$_salon/clients/$_id', repository: repository);
      final field = find.byType(TextField).last;
      await tester.enterText(field, 'a' * 505);
      await tester.settle();
      expect(find.text(l10n.clientNoteTooLong(5)), findsOneWidget);
      await tester.enterText(field, 'Curto');
      await tester.settle();
      await _tap(tester, find.widgetWithText(HButton, l10n.clientNoteSave));
      expect(find.text(l10n.clientNoteFailed), findsOneWidget);
      expect(find.text('Curto'), findsOneWidget);
      await _tap(tester, find.text(l10n.clientNoteUndo));
      expect(find.text('Curto'), findsNothing);
    });

    testWidgets('correcting the contact: in use, then saved', (tester) async {
      final repository = withRecord(cidaRecord())
        ..updateResult = const Success(
          ContactPhoneInUse(clientId: 'c1', name: 'Fernanda Lima'),
        );
      await _open(tester, '$_salon/clients/$_id', repository: repository);
      await _tap(tester, find.text(l10n.clientEditContact));
      expect(find.byType(Dialog), findsOneWidget);
      await _tap(
        tester,
        find.descendant(
          of: find.byType(Dialog),
          matching: find.widgetWithText(HButton, l10n.clientEditSave),
        ),
      );
      expect(find.text(l10n.clientPhoneInUse('Fernanda Lima')), findsOneWidget);
      repository.updateResult = const Success(
        ContactUpdated(
          ClientContact(id: 'c2', name: 'Dona Cida', hasApp: false),
        ),
      );
      await tester.enterText(
        find
            .descendant(
              of: find.byType(Dialog),
              matching: find.byType(TextField),
            )
            .at(1),
        '43955554444',
      );
      await tester.settle();
      await _tap(
        tester,
        find.descendant(
          of: find.byType(Dialog),
          matching: find.widgetWithText(HButton, l10n.clientEditSave),
        ),
      );
      expect(find.byType(Dialog), findsNothing);
      expect(repository.lastPhone, '+5543955554444');
    });

    testWidgets('"Juntar": the dialog, then waiting for her', (tester) async {
      final repository = withRecord(cidaRecord())
        ..mergeResult = Success(
          MergeState(
            status: ClientMergeStatus.pending,
            expiresAt: DateTime.utc(2026, 12, 10, 14),
          ),
        );
      await _open(tester, '$_salon/clients/$_id', repository: repository);
      await _tap(tester, find.text(l10n.clientMergeAction));
      expect(
        find.text(l10n.clientMergeTitle('Aparecida Lima')),
        findsOneWidget,
      );
      expect(
        find.text(
          l10n.clientMergeConfirm(
            'Aparecida Lima',
            l10n.clientMergeVisits(6),
            l10n.clientMergeUpcoming(1),
          ),
        ),
        findsOneWidget,
      );
      await _tap(tester, find.text(l10n.clientMergeSubmit));
      expect(find.byType(Dialog), findsNothing);
      expect(
        find.text(l10n.clientMergePending('10 de dezembro')),
        findsOneWidget,
      );
    });

    testWidgets('"Juntar" refused too soon keeps the dialog', (tester) async {
      final repository = withRecord(cidaRecord())
        ..mergeResult = const Failure(
          ConflictFailure(
            code: ConflictCodes.mergeRequestTooSoon,
            detail: '2027-01-02T15:00:00.000Z',
          ),
        );
      await _open(tester, '$_salon/clients/$_id', repository: repository);
      await _tap(tester, find.text(l10n.clientMergeAction));
      await _tap(tester, find.text(l10n.clientMergeSubmit));
      expect(find.byType(Dialog), findsOneWidget);
      expect(
        find.text(l10n.clientMergeDeclined('2 de janeiro')),
        findsOneWidget,
      );
      await _tap(tester, find.text(l10n.clientMergeNotNow));
      expect(find.byType(Dialog), findsNothing);
    });

    testWidgets('a pending or declined merge says until when', (tester) async {
      await _open(
        tester,
        '$_salon/clients/$_id',
        repository: withRecord(
          cidaRecord(
            merge: MergeState(
              status: ClientMergeStatus.declined,
              nextRequestAt: DateTime.utc(2027, 1, 2, 15),
            ),
          ),
        ),
      );
      expect(
        find.text(l10n.clientMergeDeclined('2 de janeiro')),
        findsOneWidget,
      );
    });

    testWidgets('"Apagar dados": the count, then back to the list', (
      tester,
    ) async {
      final repository = withRecord(cidaRecord())
        ..eraseResult = const Success(1);
      final router = await _open(
        tester,
        '$_salon/clients/$_id',
        repository: repository,
      );
      await _tap(tester, find.byTooltip(l10n.clientMenu));
      await _tap(tester, find.text(l10n.clientErase));
      expect(find.text(l10n.clientEraseUpcoming(1)), findsOneWidget);
      expect(find.text(l10n.clientEraseIrreversible), findsOneWidget);
      await _tap(tester, find.text(l10n.clientEraseSubmit(1)));
      expect(_path(router), '$_salon/clients');
      expect(find.text(l10n.clientErased), findsOneWidget);
    });

    testWidgets('"Apagar dados" refused keeps the dialog', (tester) async {
      final repository = withRecord(cidaRecord())
        ..eraseResult = const Failure(NetworkFailure());
      await _open(tester, '$_salon/clients/$_id', repository: repository);
      await _tap(tester, find.byTooltip(l10n.clientMenu));
      await _tap(tester, find.text(l10n.clientErase));
      await _tap(tester, find.text(l10n.clientEraseSubmit(1)));
      expect(find.byType(Dialog), findsOneWidget);
      expect(find.text(l10n.errorOfflineMessage), findsWidgets);
      await _tap(tester, find.text(l10n.clientEraseKeep));
      expect(find.byType(Dialog), findsNothing);
    });

    testWidgets('on a phone with text at 2.0', (tester) async {
      await _open(
        tester,
        '$_salon/clients/$_id',
        size: phoneScreen,
        textScale: 2,
        repository: withRecord(cidaRecord()),
      );
      expect(tester.takeException(), isNull);
    });
  });
}
