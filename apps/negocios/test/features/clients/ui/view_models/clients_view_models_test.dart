import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/access/domain/entities/membership.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_agenda.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_date.dart';
import 'package:horelia_negocios/features/agenda/domain/repositories/salon_agenda_repository.dart';
import 'package:horelia_negocios/features/clients/domain/entities/salon_client.dart';
import 'package:horelia_negocios/features/clients/domain/use_cases/load_clients_page.dart';
import 'package:horelia_negocios/features/clients/domain/use_cases/save_client_note.dart';
import 'package:horelia_negocios/features/clients/ui/view_models/client_note_view_model.dart';
import 'package:horelia_negocios/features/clients/ui/view_models/client_record_view_model.dart';
import 'package:horelia_negocios/features/clients/ui/view_models/clients_view_model.dart';
import 'package:horelia_negocios/features/clients/ui/view_models/edit_client_view_model.dart';
import 'package:horelia_negocios/features/clients/ui/view_models/erase_client_view_model.dart';
import 'package:horelia_negocios/features/clients/ui/view_models/merge_view_model.dart';

import 'package:mocktail/mocktail.dart';

import '../../../../helpers/recording_analytics.dart';
import '../../fake_clients_repository.dart';
import '../../record_fixtures.dart';

const _livia = SalonClient(id: 'c1', name: 'Lívia', hasApp: true);
const _cida = SalonClient(id: 'c2', name: 'Dona Cida', hasApp: false);
const _cursor = ClientsCursor(clientId: 'c2');

final _note = ClientNote(
  body: 'Prefere esmalte claro.',
  updatedAt: DateTime.utc(2026, 11, 12, 14, 5),
  updatedByName: 'Marina',
);

class _MockAgenda extends Mock implements SalonAgendaRepository;

class _MockAgendaData extends Mock implements SalonAgenda;

void main() {
  final manaus = EstablishmentTimeZone.parse('America/Manaus').valueOrNull!;
  late FakeClientsRepository repository;
  late _MockAgenda agenda;
  late RecordingAnalytics analytics;

  setUp(() {
    repository = FakeClientsRepository();
    analytics = RecordingAnalytics();
    agenda = _MockAgenda();
    final data = _MockAgendaData();
    when(() => data.establishment).thenReturn(
      AgendaEstablishment(
        id: 'e1',
        name: 'Studio Bela Flor',
        zone: manaus,
        status: EstablishmentStatus.approved,
      ),
    );
    when(
      () => agenda.agenda(
        establishmentId: any(named: 'establishmentId'),
        from: any(named: 'from'),
        view: any(named: 'view'),
        staffMemberId: any(named: 'staffMemberId'),
      ),
    ).thenAnswer((_) async => Success(data));
  });

  setUpAll(() {
    registerFallbackValue(const SalonDate(2026, 11, 27));
    registerFallbackValue(AgendaView.day);
  });

  group('ClientsViewModel', () {
    ClientsViewModel build() => ClientsViewModel(
      LoadClientsPage(clients: repository, agenda: agenda),
      establishmentId: 'e1',
      debounce: Duration.zero,
    );

    blocTest<ClientsViewModel, ClientsState>(
      'loading, then the list with its next page',
      setUp: () => repository.listResult = const Success(
        ClientsPage(items: [_livia], next: _cursor),
      ),
      build: build,
      act: (viewModel) => viewModel.open(),
      expect: () => [
        const ClientsState.loading(),
        ClientsState.success(items: [_livia], next: _cursor, zone: manaus),
      ],
    );

    blocTest<ClientsViewModel, ClientsState>(
      'no record: empty; offline: the failure',
      build: build,
      act: (viewModel) async {
        await viewModel.open(query: 'zz');
        repository.listResult = const Failure(NetworkFailure());
        await viewModel.retry();
      },
      expect: () => [
        const ClientsState.loading(query: 'zz'),
        const ClientsState.empty(query: 'zz'),
        const ClientsState.loading(query: 'zz'),
        const ClientsState.failure(NetworkFailure(), query: 'zz'),
      ],
      verify: (_) => expect(repository.lastQuery, 'zz'),
    );

    test('the search waits for two letters', () async {
      repository.listResult = const Success(ClientsPage(items: [_cida]));
      final viewModel = build();
      await viewModel.open();
      repository.calls.clear();
      viewModel.search('c');
      await Future<void>.delayed(const Duration(milliseconds: 5));
      expect(repository.calls, isEmpty);
      viewModel.search('ci');
      await Future<void>.delayed(const Duration(milliseconds: 5));
      expect(repository.lastQuery, 'ci');
      viewModel.search('');
      await Future<void>.delayed(const Duration(milliseconds: 5));
      expect(repository.lastQuery, isNull);
      await viewModel.close();
    });

    test('the next page is added; its failure keeps the list', () async {
      repository.listResult = const Success(
        ClientsPage(items: [_livia], next: _cursor),
      );
      final viewModel = build();
      await viewModel.open();
      repository.listResult = const Success(ClientsPage(items: [_cida]));
      await viewModel.loadMore();
      var state = viewModel.state as ClientsSuccess;
      expect(state.items, [_livia, _cida]);
      expect(state.next, isNull);
      expect(repository.lastCursor, _cursor);
      await viewModel.loadMore();
      expect(repository.calls.where((c) => c == 'list'), hasLength(2));
      // A failure of a next page.
      repository.listResult = const Success(
        ClientsPage(items: [_livia], next: _cursor),
      );
      await viewModel.open();
      repository.listResult = const Failure(NetworkFailure());
      await viewModel.loadMore();
      state = viewModel.state as ClientsSuccess;
      expect(state.items, [_livia]);
      expect(state.moreFailure, const NetworkFailure());
    });
  });

  group('ClientRecordViewModel', () {
    ClientRecordViewModel build() =>
        ClientRecordViewModel(repository, clientId: 'c2', analytics: analytics);

    blocTest<ClientRecordViewModel, ClientRecordState>(
      'loading, then the record, counted once',
      setUp: () =>
          repository.recordResult = Success(ClientRecordFound(cidaRecord())),
      build: build,
      act: (viewModel) async {
        await viewModel.load();
        await viewModel.refresh();
      },
      expect: () => [
        const ClientRecordState.loading(),
        isA<ClientRecordSuccess>().having(
          (s) => s.appointments,
          'history',
          hasLength(2),
        ),
      ],
      verify: (_) => expect(analytics.names, ['client_record_opened']),
    );

    blocTest<ClientRecordViewModel, ClientRecordState>(
      'merged: the record it went to',
      setUp: () =>
          repository.recordResult = const Success(ClientRecordMerged('c3')),
      build: build,
      act: (viewModel) => viewModel.load(),
      skip: 1,
      expect: () => [const ClientRecordState.merged('c3')],
    );

    for (final failure in [
      const NotFoundFailure(),
      const ConflictFailure(code: ConflictCodes.clientUnavailable),
    ]) {
      blocTest<ClientRecordViewModel, ClientRecordState>(
        '$failure: not found',
        setUp: () => repository.recordResult = Failure(failure),
        build: build,
        act: (viewModel) => viewModel.load(),
        skip: 1,
        expect: () => [const ClientRecordState.notFound()],
      );
    }

    blocTest<ClientRecordViewModel, ClientRecordState>(
      'offline: the failure',
      setUp: () => repository.recordResult = const Failure(NetworkFailure()),
      build: build,
      act: (viewModel) => viewModel.load(),
      skip: 1,
      expect: () => [const ClientRecordState.failure(NetworkFailure())],
    );

    test('the history a page at a time', () async {
      repository.recordResult = Success(
        ClientRecordFound(cidaRecord(nextBefore: DateTime.utc(2026, 11))),
      );
      final viewModel = build();
      await viewModel.load();
      repository.recordResult = Success(
        ClientRecordFound(
          cidaRecord(
            appointments: [appointmentAt('a3', DateTime.utc(2026, 10, 2))],
          ),
        ),
      );
      await viewModel.loadMore();
      final state = viewModel.state as ClientRecordSuccess;
      expect(state.appointments.map((a) => a.appointmentId), [
        'a1',
        'a2',
        'a3',
      ]);
      expect(state.nextBefore, isNull);
      await viewModel.loadMore();
      expect(repository.calls, hasLength(2));
    });

    test('a page that fails keeps the history', () async {
      repository.recordResult = Success(
        ClientRecordFound(cidaRecord(nextBefore: DateTime.utc(2026, 11))),
      );
      final viewModel = build();
      await viewModel.load();
      repository.recordResult = const Failure(NetworkFailure());
      await viewModel.loadMore();
      final state = viewModel.state as ClientRecordSuccess;
      expect(state.moreFailure, const NetworkFailure());
      expect(state.appointments, hasLength(2));
      repository.recordResult = const Success(ClientRecordMerged('c3'));
      await viewModel.loadMore();
      expect((viewModel.state as ClientRecordSuccess).nextBefore, isNull);
    });
  });

  group('ClientNoteViewModel', () {
    ClientNoteViewModel build({ClientNote? initial}) => ClientNoteViewModel(
      SaveClientNote(repository),
      clientId: 'c2',
      analytics: analytics,
      initial: initial,
    );

    test('saves over the version read, with the event', () async {
      final saved = ClientNote(
        body: 'Nova',
        updatedAt: DateTime.utc(2026, 12, 3, 14),
      );
      repository.noteResult = Success(NoteSaved(saved));
      final viewModel = build(initial: _note)..edit('Nova');
      expect(viewModel.state.dirty, isTrue);
      final sending = viewModel.save();
      expect(viewModel.state.saving, isTrue);
      viewModel.edit('outro');
      expect(viewModel.state.text, 'Nova');
      await sending;
      expect(repository.lastExpected, _note.updatedAt);
      expect(viewModel.state.saved, isTrue);
      expect(viewModel.state.read, saved);
      expect(viewModel.state.dirty, isFalse);
      expect(analytics.names, ['client_note_saved']);
    });

    test('changed meanwhile: hers stays, theirs beside it', () async {
      final theirs = ClientNote(
        body: 'Vem de bicicleta.',
        updatedAt: DateTime.utc(2026, 12, 3, 13, 58),
        updatedByName: 'Renata',
      );
      repository.noteResult = Success(NoteChanged(theirs));
      final viewModel = build(initial: _note)..edit('Meu texto');
      await viewModel.save();
      expect(viewModel.state.changed, theirs);
      expect(viewModel.state.text, 'Meu texto');
      // "Salvar o meu" sends over the version she now saw.
      repository.noteResult = const Success(NoteSaved(null));
      await viewModel.keepMine();
      expect(repository.lastExpected, theirs.updatedAt);
    });

    test('"Ficar com o dela" takes the other version', () async {
      final theirs = ClientNote(
        body: 'Vem de bicicleta.',
        updatedAt: DateTime.utc(2026, 12, 3, 13, 58),
      );
      repository.noteResult = Success(NoteChanged(theirs));
      final viewModel = build()..edit('Meu');
      await viewModel.save();
      viewModel.keepTheirs();
      expect(viewModel.state.text, 'Vem de bicicleta.');
      expect(viewModel.state.read, theirs);
      expect(viewModel.state.changed, isNull);
      viewModel.keepTheirs();
      await viewModel.keepMine();
      expect(repository.calls, ['note']);
    });

    test('a failure keeps the text; too long is not sent; undo', () async {
      repository.noteResult = const Failure(NetworkFailure());
      final viewModel = build(initial: _note)..edit('Meu');
      await viewModel.save();
      expect(viewModel.state.failure, const NetworkFailure());
      expect(viewModel.state.text, 'Meu');
      viewModel.edit('a' * 501);
      expect(viewModel.state.tooLong, isTrue);
      expect(viewModel.state.canSave, isFalse);
      await viewModel.save();
      expect(repository.calls, ['note']);
      viewModel.undo();
      expect(viewModel.state.text, _note.body);
    });

    test('a newer note of the record comes when nothing is typed', () {
      final viewModel = build(initial: _note)..reset(null);
      expect(viewModel.state.read, isNull);
      expect(viewModel.state.text, isEmpty);
      viewModel
        ..edit('Meu')
        ..reset(_note);
      expect(viewModel.state.text, 'Meu');
    });
  });

  group('EditClientViewModel', () {
    EditClientViewModel build() => EditClientViewModel(
      repository,
      clientId: 'c2',
      name: 'Dona Cida',
      phoneE164: '+5543988887777',
    );

    test('starts with the record; another country by the phone', () {
      expect(build().state.foreign, isFalse);
      final foreign = EditClientViewModel(
        repository,
        clientId: 'c5',
        name: 'Ana',
        phoneE164: '+351912345678',
      );
      expect(foreign.state.foreign, isTrue);
    });

    test('corrected', () async {
      repository.updateResult = const Success(
        ContactUpdated(
          ClientContact(id: 'c2', name: 'Aparecida', hasApp: false),
        ),
      );
      final viewModel = build()..editName('Aparecida');
      await viewModel.save();
      expect(viewModel.state.done?.name, 'Aparecida');
      expect(repository.lastName, 'Aparecida');
      expect(repository.lastPhone, '+5543988887777');
    });

    test('errors under the fields, before sending', () async {
      final viewModel = build()..editName(' ');
      await viewModel.save();
      expect(viewModel.state.nameError, isNotNull);
      viewModel
        ..editName('Cida')
        ..editPhone('12');
      await viewModel.save();
      expect(viewModel.state.phoneError, isNotNull);
      viewModel.setForeign(foreign: true);
      expect(viewModel.state.phoneError, isNull);
      expect(repository.calls, isEmpty);
    });

    test('the phone in another record says whose', () async {
      repository.updateResult = const Success(
        ContactPhoneInUse(clientId: 'c1', name: 'Fernanda Lima'),
      );
      final viewModel = build()..editPhone('43991342208');
      await viewModel.save();
      expect(viewModel.state.phoneInUseBy, 'Fernanda Lima');
      expect(viewModel.state.phone, '43991342208');
      viewModel.editPhone('43991342209');
      expect(viewModel.state.phoneInUseBy, isNull);
    });

    test('the refusals of the database, and the others', () async {
      final viewModel = build();
      repository.updateResult = const Failure(
        ConflictFailure(code: ConflictCodes.invalidClientName),
      );
      await viewModel.save();
      expect(viewModel.state.nameError, isNotNull);
      repository.updateResult = const Failure(
        ConflictFailure(code: ConflictCodes.invalidPhone),
      );
      await viewModel.save();
      expect(viewModel.state.phoneError, isNotNull);
      repository.updateResult = const Failure(
        ConflictFailure(code: ConflictCodes.clientHasAccount),
      );
      await viewModel.save();
      expect(
        viewModel.state.failure,
        const ConflictFailure(code: ConflictCodes.clientHasAccount),
      );
    });
  });

  group('MergeViewModel', () {
    MergeViewModel build() => MergeViewModel(repository, analytics: analytics);

    blocTest<MergeViewModel, MergeRequestState>(
      'asked: waiting for her, with the event',
      setUp: () => repository.mergeResult = Success(
        MergeState(
          status: ClientMergeStatus.pending,
          expiresAt: DateTime.utc(2026, 12, 10, 14),
        ),
      ),
      build: build,
      act: (viewModel) =>
          viewModel.request(unlinkedClientId: 'c2', linkedClientId: 'c3'),
      expect: () => [
        const MergeRequestState.sending(),
        isA<MergeDone>().having(
          (s) => s.merge.status,
          'status',
          ClientMergeStatus.pending,
        ),
      ],
      verify: (_) => expect(analytics.names, ['client_merge_requested']),
    );

    blocTest<MergeViewModel, MergeRequestState>(
      'too soon: the date of the next request',
      setUp: () => repository.mergeResult = const Failure(
        ConflictFailure(
          code: ConflictCodes.mergeRequestTooSoon,
          detail: '2027-01-02T12:00:00.000Z',
        ),
      ),
      build: build,
      act: (viewModel) =>
          viewModel.request(unlinkedClientId: 'c2', linkedClientId: 'c3'),
      skip: 1,
      expect: () => [
        MergeRequestState.failure(
          const ConflictFailure(
            code: ConflictCodes.mergeRequestTooSoon,
            detail: '2027-01-02T12:00:00.000Z',
          ),
          date: DateTime.utc(2027, 1, 2, 12),
        ),
      ],
    );

    test('offline, a second tap, and back to the question', () async {
      repository.mergeResult = const Failure(NetworkFailure());
      final viewModel = build();
      final first = viewModel.request(
        unlinkedClientId: 'c2',
        linkedClientId: 'c3',
      );
      await viewModel.request(unlinkedClientId: 'c2', linkedClientId: 'c3');
      await first;
      expect(repository.calls, ['merge']);
      expect(
        viewModel.state,
        const MergeRequestState.failure(NetworkFailure()),
      );
      viewModel.reset();
      expect(viewModel.state, const MergeRequestState.idle());
    });
  });

  group('EraseClientViewModel', () {
    blocTest<EraseClientViewModel, EraseClientState>(
      'erased, with the appointments cancelled',
      setUp: () => repository.eraseResult = const Success(1),
      build: () => EraseClientViewModel(repository, clientId: 'c2'),
      act: (viewModel) => viewModel.erase(),
      expect: () => [
        const EraseClientState.sending(),
        const EraseClientState.done(1),
      ],
    );

    test('a refusal keeps the dialog; a second tap does nothing', () async {
      repository.eraseResult = const Failure(
        ConflictFailure(code: ConflictCodes.clientHasAccount),
      );
      final viewModel = EraseClientViewModel(repository, clientId: 'c2');
      final first = viewModel.erase();
      await viewModel.erase();
      await first;
      expect(repository.calls, ['erase']);
      expect(viewModel.state, isA<EraseFailure>());
      viewModel.reset();
      expect(viewModel.state, const EraseClientState.idle());
    });
  });
}
