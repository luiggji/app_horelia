import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/app/demo/demo_controller.dart';
import 'package:horelia_cliente/demo/demo_account.dart';
import 'package:horelia_cliente/demo/demo_appointments.dart';
import 'package:horelia_cliente/demo/demo_data.dart';
import 'package:horelia_cliente/demo/demo_places.dart';
import 'package:horelia_cliente/features/appointments/data/repositories/demo_appointments_repository.dart';
import 'package:horelia_cliente/features/auth/data/repositories/demo_auth_repository.dart';
import 'package:horelia_cliente/features/auth/domain/entities/auth_session.dart';
import 'package:horelia_cliente/features/profile/data/repositories/demo_account_repository.dart';
import 'package:horelia_cliente/features/profile/domain/entities/account.dart';
import 'package:horelia_core/horelia_core.dart';

T _valueOf<T>(Result<T> result) => (result as Success<T>).value;

void main() {
  late DemoController demo;
  late DemoAccountRepository repository;

  setUp(() {
    demo = DemoController(latency: Duration.zero)
      ..session.value = DemoSession.signedIn;
    repository = DemoAccountRepository(demo);
  });

  tearDown(() => demo.dispose());

  test('a session from the panel is the person of the V2 screens', () async {
    final account = _valueOf(await repository.getAccount());

    expect(account.name.value, DemoData.fullName);
    expect(account.phone.formatted, '(43) 99876-5432');
    expect(account.email, DemoData.email);
    expect(account.photoRef, DemoPlaces.avatar);
    expect(account.signInMethods, {
      SignInMethod.google,
      SignInMethod.emailCode,
    });
  });

  test('shows the e-mail and the method she signed in with', () async {
    final auth = DemoAuthRepository(demo);
    demo.session.value = DemoSession.none;
    final email = _valueOf(EmailAddress.parse('ana@exemplo.com'));
    await auth.requestEmailCode(email);
    await auth.verifyEmailCode(email, DemoData.signInCode);
    demo.session.value = DemoSession.signedIn;

    var account = _valueOf(await repository.getAccount());
    expect(account.email, 'ana@exemplo.com');
    expect(account.signInMethods, {SignInMethod.emailCode});

    demo.memory(DemoAccount.new).lastMethod = SignInMethod.apple;
    account = _valueOf(await repository.getAccount());
    expect(account.signInMethods, {SignInMethod.apple, SignInMethod.emailCode});
  });

  test('saves the name and the mobile number in memory', () async {
    final name = _valueOf(PersonName.parse('Marina Souza'));
    final phone = _valueOf(BrazilianMobilePhone.parse('43 99812-3456'));

    final saved = _valueOf(
      await repository.updateAccount(name: name, phone: phone),
    );

    expect(saved.name, name);
    expect(saved.phone, phone);
    expect(_valueOf(await repository.getAccount()), saved);
    // Início greets her with the same name.
    expect(demo.memory(DemoAccount.new).profile?.name, name);
  });

  test('says what the deletion undoes and deletes nothing', () async {
    final summary = _valueOf(await repository.deletionSummary());
    expect(summary.firstName, 'Marina');
    // The three Agendamentos shows as still to come.
    expect(summary.upcomingAppointments, 3);

    expect(
      await repository.deleteAccount(),
      const Success(AccountDeletion.simulated),
    );
    expect(demo.session.value, DemoSession.signedIn);
    expect(await repository.getAccount(), isA<Success<Account>>());
  });

  test('counts the appointments Agendamentos still has', () async {
    final appointments = DemoAppointmentsRepository(demo);
    addTearDown(appointments.dispose);

    await appointments.cancel(DemoAppointments.nextId, acceptLate: true);
    expect(
      _valueOf(await repository.deletionSummary()).upcomingAppointments,
      2,
    );

    demo.scenario.value = DemoScenario.empty;
    expect(
      _valueOf(await repository.deletionSummary()).upcomingAppointments,
      0,
    );
  });

  test('is only for an account', () async {
    demo.session.value = DemoSession.guest;
    const guest = UnauthenticatedFailure();
    final name = _valueOf(PersonName.parse('Marina Souza'));
    final phone = _valueOf(BrazilianMobilePhone.parse('43 99812-3456'));

    expect(await repository.getAccount(), const Failure<Account>(guest));
    expect(
      await repository.updateAccount(name: name, phone: phone),
      const Failure<Account>(guest),
    );
    expect(
      await repository.deletionSummary(),
      const Failure<AccountDeletionSummary>(guest),
    );
    expect(
      await repository.deleteAccount(),
      const Failure<AccountDeletion>(guest),
    );
    expect(demo.memory(DemoAccount.new).profile, isNull);
  });

  test('fails as the scenario says, without saving', () async {
    demo.scenario.value = DemoScenario.offline;
    const offline = NetworkFailure();
    final name = _valueOf(PersonName.parse('Marina Souza'));
    final phone = _valueOf(BrazilianMobilePhone.parse('43 99812-3456'));

    expect(await repository.getAccount(), const Failure<Account>(offline));
    expect(
      await repository.updateAccount(name: name, phone: phone),
      const Failure<Account>(offline),
    );
    expect(demo.memory(DemoAccount.new).profile, isNull);
  });
}
