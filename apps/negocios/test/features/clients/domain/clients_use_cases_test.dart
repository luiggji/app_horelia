import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/clients/domain/entities/salon_client.dart';
import 'package:horelia_negocios/features/clients/domain/use_cases/create_or_find_client.dart';
import 'package:horelia_negocios/features/clients/domain/use_cases/save_client_note.dart';

import '../fake_clients_repository.dart';

const _contact = ClientContact(
  id: 'c1',
  name: 'Dona Cida',
  whatsappE164: '+5543988887777',
  hasApp: false,
);

void main() {
  group('ClientContactInput', () {
    test('cleans the name and refuses an empty or too long one', () {
      expect(
        ClientContactInput.name('  Dona   Cida '),
        const Success('Dona Cida'),
      );
      expect(
        ClientContactInput.name('   '),
        const Failure<String>(
          ValidationFailure(field: 'name', reason: ValidationReason.required),
        ),
      );
      expect(
        ClientContactInput.name('a' * 81),
        const Failure<String>(
          ValidationFailure(field: 'name', reason: ValidationReason.tooLong),
        ),
      );
      expect(ClientContactInput.name('a' * 80), isA<Success<String>>());
    });

    test('a Brazilian mobile or, from another country, the E.164', () {
      expect(
        ClientContactInput.phone('(43) 98888-7777', foreign: false),
        const Success('+5543988887777'),
      );
      expect(
        ClientContactInput.phone('+351 912 345 678', foreign: true),
        const Success('+351912345678'),
      );
      expect(
        ClientContactInput.phone('912345678', foreign: true),
        isA<Failure<String>>(),
      );
      expect(
        ClientContactInput.phone('4333334444', foreign: false),
        isA<Failure<String>>(),
      );
    });
  });

  group('CreateOrFindClient', () {
    late FakeClientsRepository repository;
    late CreateOrFindClient createOrFind;

    setUp(() {
      repository = FakeClientsRepository();
      createOrFind = CreateOrFindClient(repository);
    });

    test('sends the cleaned name and the phone in E.164', () async {
      repository.createResult = const Success(
        ClientChoice(contact: _contact, existing: false),
      );
      final result = await createOrFind(
        establishmentId: 'e1',
        name: ' Dona Cida ',
        phone: '43 98888-7777',
        foreign: false,
      );
      expect(result, isA<Success<ClientChoice>>());
      expect(repository.lastName, 'Dona Cida');
      expect(repository.lastPhone, '+5543988887777');
    });

    test('the record that has the phone comes back as existing', () async {
      repository.createResult = const Success(
        ClientChoice(contact: _contact, existing: true),
      );
      final result = await createOrFind(
        establishmentId: 'e1',
        name: 'Cida',
        phone: '43988887777',
        foreign: false,
      );
      expect((result as Success<ClientChoice>).value.existing, isTrue);
    });

    test('a professional gets the record with the name only (P3A)', () async {
      repository.createResult = const Success(
        ClientChoice(
          contact: ClientContact(id: 'c1', name: 'Dona Cida', hasApp: false),
          existing: true,
        ),
      );
      final result = await createOrFind(
        establishmentId: 'e1',
        name: 'Cida',
        phone: '43988887777',
        foreign: false,
      );
      final choice = (result as Success<ClientChoice>).value;
      expect(choice.contact.whatsappE164, isNull);
      expect(choice.contact.name, 'Dona Cida');
    });

    test('a bad name or phone is refused before it is sent', () async {
      final noName = await createOrFind(
        establishmentId: 'e1',
        name: '',
        phone: '43988887777',
        foreign: false,
      );
      final badPhone = await createOrFind(
        establishmentId: 'e1',
        name: 'Dona Cida',
        phone: '123',
        foreign: false,
      );
      expect(
        (noName as Failure).failure,
        const ValidationFailure(
          field: 'name',
          reason: ValidationReason.required,
        ),
      );
      expect((badPhone as Failure).failure, isA<ValidationFailure>());
      expect(repository.calls, isEmpty);
    });
  });

  group('SaveClientNote', () {
    late FakeClientsRepository repository;
    late SaveClientNote save;
    final read = ClientNote(
      body: 'antes',
      updatedAt: DateTime.utc(2026, 12, 3, 13, 58),
    );

    setUp(() {
      repository = FakeClientsRepository();
      save = SaveClientNote(repository);
    });

    test('sends the trimmed text and the version read', () async {
      repository.noteResult = const Success(NoteSaved(null));
      await save(clientId: 'c1', body: '  novo  ', read: read);
      expect(repository.lastBody, 'novo');
      expect(repository.lastExpected, read.updatedAt);
    });

    test('without a note read, the version is null', () async {
      repository.noteResult = const Success(NoteSaved(null));
      await save(clientId: 'c1', body: 'novo', read: null);
      expect(repository.lastExpected, isNull);
    });

    test('more than 500 letters is refused before it is sent', () async {
      final result = await save(clientId: 'c1', body: 'a' * 501, read: null);
      expect(
        (result as Failure).failure,
        const ValidationFailure(
          field: 'note',
          reason: ValidationReason.tooLong,
        ),
      );
      expect(repository.calls, isEmpty);
    });

    test('a note changed meanwhile comes back with the current one', () async {
      repository.noteResult = Success(NoteChanged(read));
      final result = await save(clientId: 'c1', body: 'meu', read: null);
      expect((result as Success).value, isA<NoteChanged>());
    });
  });
}
