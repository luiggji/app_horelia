import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/clients/domain/entities/salon_client.dart';
import 'package:horelia_negocios/features/clients/domain/use_cases/create_or_find_client.dart';
import 'package:horelia_negocios/features/salon_booking/ui/view_models/client_picker_view_model.dart';

import '../../../clients/fake_clients_repository.dart';

const _livia = SalonClient(
  id: 'c1',
  name: 'Lívia Martins',
  whatsappE164: '+5543998124407',
  hasApp: true,
);

const _cida = ClientContact(
  id: 'c2',
  name: 'Dona Cida',
  whatsappE164: '+5543988887777',
  hasApp: false,
);

void main() {
  late FakeClientsRepository clients;

  setUp(() => clients = FakeClientsRepository());

  ClientPickerViewModel build() => ClientPickerViewModel(
    clients,
    CreateOrFindClient(clients),
    establishmentId: 'e1',
    debounce: Duration.zero,
  );

  blocTest<ClientPickerViewModel, ClientPickerState>(
    'opens with the most recent clients',
    setUp: () =>
        clients.listResult = const Success(ClientsPage(items: [_livia])),
    build: build,
    act: (viewModel) => viewModel.open(),
    expect: () => [
      const ClientPickerState(),
      const ClientPickerState(
        status: ClientSearchStatus.success,
        results: [_livia],
      ),
    ],
    verify: (_) => expect(clients.lastQuery, isNull),
  );

  blocTest<ClientPickerViewModel, ClientPickerState>(
    'no client: empty; offline: the failure, to try again',
    build: build,
    act: (viewModel) async {
      await viewModel.open();
      clients.listResult = const Failure(NetworkFailure());
      await viewModel.retry();
    },
    expect: () => [
      const ClientPickerState(),
      const ClientPickerState(status: ClientSearchStatus.empty),
      const ClientPickerState(),
      const ClientPickerState(
        status: ClientSearchStatus.failure,
        failure: NetworkFailure(),
      ),
    ],
  );

  test('searches from two letters, after the wait', () async {
    final viewModel = build()..search('l');
    await Future<void>.delayed(const Duration(milliseconds: 5));
    expect(clients.calls, isEmpty);
    viewModel.search('li');
    await Future<void>.delayed(const Duration(milliseconds: 5));
    expect(clients.lastQuery, 'li');
    // Back to one letter: the recent clients again.
    viewModel.search('l');
    await Future<void>.delayed(const Duration(milliseconds: 5));
    expect(clients.lastQuery, isNull);
    expect(clients.calls, hasLength(2));
    await viewModel.close();
  });

  blocTest<ClientPickerViewModel, ClientPickerState>(
    'choosing a client gives her to the booking, once',
    build: build,
    act: (viewModel) => viewModel
      ..choose(_livia)
      ..taken(),
    verify: (viewModel) => expect(viewModel.state.chosen, isNull),
    expect: () => [
      isA<ClientPickerState>().having(
        (s) => s.chosen?.contact.name,
        'chosen',
        'Lívia Martins',
      ),
      isA<ClientPickerState>().having((s) => s.chosen, 'taken', isNull),
    ],
  );

  group('"Cliente nova"', () {
    test('the search becomes the name or the phone', () {
      final byName = build()
        ..search('Dona Cida')
        ..startNew();
      expect(byName.state.name, 'Dona Cida');
      expect(byName.state.phone, isEmpty);
      final byPhone = build()
        ..search('(43) 98888')
        ..startNew();
      expect(byPhone.state.phone, '(43) 98888');
      expect(byPhone.state.name, isEmpty);
      expect(byPhone.state.creating, isTrue);
    });

    blocTest<ClientPickerViewModel, ClientPickerState>(
      'made: given to the booking as new',
      setUp: () => clients.createResult = const Success(
        ClientChoice(contact: _cida, existing: false),
      ),
      build: build,
      act: (viewModel) =>
          (viewModel
                ..startNew()
                ..editName('Dona Cida')
                ..editPhone('43 98888-7777'))
              .create(),
      skip: 3,
      expect: () => [
        isA<ClientPickerState>().having((s) => s.submitting, 'sending', true),
        isA<ClientPickerState>()
            .having((s) => s.submitting, 'sending', false)
            .having((s) => s.creating, 'creating', false)
            .having((s) => s.chosen?.existing, 'new', false),
      ],
      verify: (_) => expect(clients.lastPhone, '+5543988887777'),
    );

    blocTest<ClientPickerViewModel, ClientPickerState>(
      'the phone is in a record: "Usar esta ficha"',
      setUp: () => clients.createResult = const Success(
        ClientChoice(contact: _cida, existing: true),
      ),
      build: build,
      act: (viewModel) async {
        viewModel
          ..startNew()
          ..editName('Cida')
          ..editPhone('43988887777');
        await viewModel.create();
        expect(viewModel.state.existing?.contact.name, 'Dona Cida');
        expect(viewModel.state.creating, isTrue);
        viewModel.useExisting();
      },
      verify: (viewModel) {
        expect(viewModel.state.chosen?.contact.id, 'c2');
        expect(viewModel.state.existing, isNull);
        expect(viewModel.state.creating, isFalse);
      },
    );

    test('errors stay under the field, with what was typed', () async {
      final viewModel = build()
        ..startNew()
        ..editPhone('123');
      await viewModel.create();
      expect(viewModel.state.nameError, ValidationReason.required);
      viewModel.editName('Dona Cida');
      expect(viewModel.state.nameError, isNull);
      await viewModel.create();
      expect(viewModel.state.phoneError, isNotNull);
      expect(viewModel.state.phone, '123');
      expect(viewModel.state.name, 'Dona Cida');
      viewModel.setForeign(foreign: true);
      expect(viewModel.state.phoneError, isNull);
      expect(viewModel.state.foreign, isTrue);
    });

    test('the refusals of the database go under their field', () async {
      final viewModel = build()
        ..startNew()
        ..editName('Dona Cida')
        ..editPhone('43988887777');
      clients.createResult = const Failure(
        ConflictFailure(code: ConflictCodes.invalidClientName),
      );
      await viewModel.create();
      expect(viewModel.state.nameError, ValidationReason.invalidFormat);
      clients.createResult = const Failure(
        ConflictFailure(code: ConflictCodes.invalidPhone),
      );
      await viewModel.create();
      expect(viewModel.state.phoneError, ValidationReason.invalidFormat);
      clients.createResult = const Failure(NetworkFailure());
      await viewModel.create();
      expect(viewModel.state.createFailure, const NetworkFailure());
      expect(viewModel.state.name, 'Dona Cida');
    });

    test('while it sends, nothing changes; closing keeps the text', () async {
      clients.createResult = const Success(
        ClientChoice(contact: _cida, existing: false),
      );
      final viewModel = build()
        ..startNew()
        ..editName('Dona Cida')
        ..editPhone('43988887777');
      final sending = viewModel.create();
      viewModel
        ..editName('outro')
        ..editPhone('1')
        ..setForeign(foreign: true)
        ..cancelNew();
      expect(viewModel.state.name, 'Dona Cida');
      expect(viewModel.state.creating, isTrue);
      await viewModel.create();
      await sending;
      expect(clients.calls.where((c) => c == 'create'), hasLength(1));
      final again = build()
        ..startNew()
        ..editName('Ana')
        ..cancelNew();
      expect(again.state.creating, isFalse);
      expect(again.state.name, 'Ana');
      again.useExisting();
      expect(again.state.chosen, isNull);
    });
  });
}
