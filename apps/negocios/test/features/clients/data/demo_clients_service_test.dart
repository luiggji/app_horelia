import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/demo/demo_ids.dart';
import 'package:horelia_negocios/features/clients/data/repositories/supabase_clients_repository.dart';
import 'package:horelia_negocios/features/clients/data/services/demo_clients_service.dart';
import 'package:horelia_negocios/features/clients/domain/entities/salon_client.dart';

class _Clock implements Clock {
  _Clock(this.now);

  DateTime now;

  @override
  DateTime nowUtc() => now;
}

T _value<T>(Result<T> result) => (result as Success<T>).value;

// The demonstration answers as the functions of spec 008 do, through the
// real repository.
void main() {
  late SupabaseClientsRepository repository;
  final clock = _Clock(DateTime.utc(2026, 12, 7, 15));

  setUp(() {
    repository = SupabaseClientsRepository(DemoClientsService(clock: clock));
  });

  test('lists the most recent visit first and pages', () async {
    final first = _value(await repository.list(DemoIds.belaFlor, limit: 4));
    expect(first.items, hasLength(4));
    expect(first.isLast, isFalse);
    final rest = _value(
      await repository.list(DemoIds.belaFlor, cursor: first.next, limit: 50),
    );
    expect(rest.isLast, isTrue);
    final all = [...first.items, ...rest.items];
    expect(all.map((c) => c.id).toSet(), hasLength(all.length));
    expect(all.last.lastVisitAt, isNull);
  });

  test('searches without accents, by name or phone digits', () async {
    final byName = _value(
      await repository.list(DemoIds.belaFlor, query: 'debora'),
    );
    expect(byName.items.single.name, 'Débora Nunes');
    final byPhone = _value(
      await repository.list(DemoIds.belaFlor, query: '8888-7777'),
    );
    expect(byPhone.items.single.name, 'Dona Cida');
    final one = _value(await repository.list(DemoIds.belaFlor, query: 'd'));
    expect(one.items.length, greaterThan(2));
  });

  test('another salon is not found', () async {
    expect(
      await repository.list(DemoIds.dalia),
      const Failure<ClientsPage>(NotFoundFailure()),
    );
  });

  test('the duplicate pair is marked and can be merged once', () async {
    final page = _value(
      await repository.list(DemoIds.belaFlor, query: 'aparecida'),
    );
    expect(page.items, hasLength(2));
    expect(page.items.every((c) => c.possibleDuplicate), isTrue);
    final unlinked = page.items.firstWhere((c) => !c.hasApp);
    final linked = page.items.firstWhere((c) => c.hasApp);
    final record = (_value(
      await repository.record(unlinked.id),
    ) as ClientRecordFound).record;
    expect(record.merge?.status, ClientMergeStatus.suggested);
    expect(record.actions.canRequestMerge, isTrue);
    final merge = _value(
      await repository.requestMerge(
        unlinkedClientId: unlinked.id,
        linkedClientId: linked.id,
      ),
    );
    expect(merge.status, ClientMergeStatus.pending);
    final again = await repository.requestMerge(
      unlinkedClientId: unlinked.id,
      linkedClientId: linked.id,
    );
    expect(
      ((again as Failure).failure as ConflictFailure).code,
      ConflictCodes.mergeRequestOpen,
    );
    final wrong = await repository.requestMerge(
      unlinkedClientId: linked.id,
      linkedClientId: unlinked.id,
    );
    expect(
      ((wrong as Failure).failure as ConflictFailure).code,
      ConflictCodes.mergeNotSuggested,
    );
  });

  test('a new client, then the same phone finds her', () async {
    final created = _value(
      await repository.create(
        DemoIds.belaFlor,
        fullName: 'Joana Dias',
        phoneE164: '+5543911112222',
      ),
    );
    expect(created.existing, isFalse);
    final again = _value(
      await repository.create(
        DemoIds.belaFlor,
        fullName: 'Outra',
        phoneE164: '+5543911112222',
      ),
    );
    expect(again.existing, isTrue);
    expect(again.contact.id, created.contact.id);
    final bad = await repository.create(
      DemoIds.belaFlor,
      fullName: ' ',
      phoneE164: '+5543911112222',
    );
    expect(
      ((bad as Failure).failure as ConflictFailure).code,
      ConflictCodes.invalidClientName,
    );
    final badPhone = await repository.create(
      DemoIds.belaFlor,
      fullName: 'Joana',
      phoneE164: '123',
    );
    expect(
      ((badPhone as Failure).failure as ConflictFailure).code,
      ConflictCodes.invalidPhone,
    );
  });

  test('the note keeps its version and refuses a stale one', () async {
    final cida = _value(
      await repository.list(DemoIds.belaFlor, query: 'dona cida'),
    ).items.single;
    final record =
        (_value(await repository.record(cida.id)) as ClientRecordFound).record;
    final saved = _value(
      await repository.saveNote(
        cida.id,
        body: 'Nova',
        expected: record.note!.updatedAt,
      ),
    );
    expect((saved as NoteSaved).note?.body, 'Nova');
    final stale = _value(
      await repository.saveNote(
        cida.id,
        body: 'Outra',
        expected: record.note!.updatedAt.subtract(const Duration(days: 1)),
      ),
    );
    expect((stale as NoteChanged).current?.body, 'Nova');
    final erased = _value(
      await repository.saveNote(
        cida.id,
        body: '',
        expected: saved.note!.updatedAt,
      ),
    );
    expect((erased as NoteSaved).note, isNull);
  });

  test('correcting to a phone in use, then erasing', () async {
    final cida = _value(
      await repository.list(DemoIds.belaFlor, query: 'dona cida'),
    ).items.single;
    final inUse = _value(
      await repository.updateContact(
        cida.id,
        fullName: 'Dona Cida',
        phoneE164: '+5543999990101',
      ),
    );
    expect((inUse as ContactPhoneInUse).name, 'Fernanda Lima');
    final updated = _value(
      await repository.updateContact(
        cida.id,
        fullName: 'Aparecida Lima',
        phoneE164: '+5543955554444',
      ),
    );
    expect((updated as ContactUpdated).contact.name, 'Aparecida Lima');
    expect(await repository.erase(cida.id), const Success(0));
    expect(
      await repository.record(cida.id),
      const Failure<ClientRecordRead>(
        ConflictFailure(code: ConflictCodes.clientUnavailable),
      ),
    );
    final fernanda = _value(
      await repository.list(DemoIds.belaFlor, query: 'fernanda'),
    ).items.single;
    expect(
      ((await repository.erase(fernanda.id) as Failure).failure
              as ConflictFailure)
          .code,
      ConflictCodes.clientHasAccount,
    );
  });

  test('an unknown record is not found', () async {
    expect(
      await repository.record('nope'),
      const Failure<ClientRecordRead>(NotFoundFailure()),
    );
  });
}
