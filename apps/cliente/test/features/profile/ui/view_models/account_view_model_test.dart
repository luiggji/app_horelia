import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/features/profile/domain/repositories/account_repository.dart';
import 'package:horelia_cliente/features/profile/ui/view_models/account_state.dart';
import 'package:horelia_cliente/features/profile/ui/view_models/account_view_model.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/flow_f_fixtures.dart';

class _MockAccountRepository extends Mock implements AccountRepository;

T _parsed<T>(Result<T> result) => (result as Success<T>).value;

void main() {
  late _MockAccountRepository accounts;
  final newName = _parsed(PersonName.parse('Marina Alves Souza'));
  final newPhone = _parsed(BrazilianMobilePhone.parse('43 99700-1122'));
  final renamed = marina.copyWith(name: newName, phone: newPhone);

  setUpAll(() {
    registerFallbackValue(newName);
    registerFallbackValue(newPhone);
  });

  setUp(() {
    accounts = _MockAccountRepository();
    when(() => accounts.getAccount()).thenAnswer((_) async => Success(marina));
    when(
      () => accounts.updateAccount(
        name: any(named: 'name'),
        phone: any(named: 'phone'),
      ),
    ).thenAnswer((_) async => Success(renamed));
  });

  AccountViewModel build() => AccountViewModel(accounts);

  test('starts before the first load', () {
    final viewModel = build();
    addTearDown(viewModel.close);
    expect(viewModel.state, const AccountState.initial());
  });

  blocTest<AccountViewModel, AccountState>(
    'loads the account into the form',
    build: build,
    act: (viewModel) => viewModel.load(),
    expect: () => [const AccountState.loading(), AccountState.form(marina)],
  );

  blocTest<AccountViewModel, AccountState>(
    'shows the failure',
    setUp: () =>
        when(() => accounts.getAccount())
            .thenAnswer((_) async => const Failure(ServerFailure())),
    build: build,
    act: (viewModel) => viewModel.load(),
    expect: () => const [
      AccountState.loading(),
      AccountState.failure(ServerFailure()),
    ],
  );

  blocTest<AccountViewModel, AccountState>(
    'saves a valid name and number',
    build: build,
    seed: () => AccountState.form(marina),
    act: (viewModel) => viewModel.submit(
      name: ' Marina  Alves Souza ',
      phone: '(43) 99700-1122',
    ),
    expect: () => [
      AccountState.form(marina, saving: true),
      AccountState.saved(renamed),
    ],
    verify: (_) =>
        verify(() => accounts.updateAccount(name: newName, phone: newPhone))
            .called(1),
  );

  blocTest<AccountViewModel, AccountState>(
    'says what is wrong with each field, saving nothing',
    build: build,
    seed: () => AccountState.form(marina),
    act: (viewModel) async {
      await viewModel.submit(name: 'Marina', phone: '');
      await viewModel.submit(name: 'Marina Souza', phone: '43 3521-0000');
      await viewModel.submit(name: '', phone: '43 99700-1122');
    },
    expect: () => [
      AccountState.form(
        marina,
        nameError: ValidationReason.fullNameRequired,
        phoneError: ValidationReason.required,
      ),
      AccountState.form(marina, phoneError: ValidationReason.notMobile),
      AccountState.form(marina, nameError: ValidationReason.required),
    ],
    verify: (_) => verifyNever(
      () => accounts.updateAccount(
        name: any(named: 'name'),
        phone: any(named: 'phone'),
      ),
    ),
  );

  blocTest<AccountViewModel, AccountState>(
    'keeps the form and says so when saving fails',
    setUp: () => when(
      () => accounts.updateAccount(
        name: any(named: 'name'),
        phone: any(named: 'phone'),
      ),
    ).thenAnswer((_) async => const Failure(NetworkFailure())),
    build: build,
    seed: () => AccountState.form(marina),
    act: (viewModel) =>
        viewModel.submit(name: 'Marina Alves Souza', phone: '43 99700-1122'),
    expect: () => [
      AccountState.form(marina, saving: true),
      AccountState.form(marina, saveFailure: const NetworkFailure()),
    ],
  );

  blocTest<AccountViewModel, AccountState>(
    'waits for the form, and saves once at a time',
    build: build,
    act: (viewModel) async {
      await viewModel.submit(name: 'Marina Souza', phone: '43 99700-1122');
      viewModel.emit(AccountState.form(marina, saving: true));
      await viewModel.submit(name: 'Marina Souza', phone: '43 99700-1122');
    },
    expect: () => [AccountState.form(marina, saving: true)],
    verify: (_) => verifyNever(
      () => accounts.updateAccount(
        name: any(named: 'name'),
        phone: any(named: 'phone'),
      ),
    ),
  );

  for (final (field, expected) in [
    (PersonName.field, (ValidationReason.invalidCharacters, null)),
    (BrazilianMobilePhone.field, (null, ValidationReason.invalidCharacters)),
  ]) {
    test('a refusal of the database for $field goes to the field', () async {
      when(
        () => accounts.updateAccount(
          name: any(named: 'name'),
          phone: any(named: 'phone'),
        ),
      ).thenAnswer(
        (_) async => Failure(
          ValidationFailure(
            field: field,
            reason: ValidationReason.invalidCharacters,
          ),
        ),
      );
      final viewModel = AccountViewModel(accounts);
      addTearDown(viewModel.close);
      await viewModel.load();

      await viewModel.submit(name: 'Ana Souza', phone: '(43) 99999-8888');

      final state = viewModel.state as AccountForm;
      expect((state.nameError, state.phoneError), expected);
      expect(state.saveFailure, isNull);
      expect(state.saving, isFalse);
    });
  }
}
