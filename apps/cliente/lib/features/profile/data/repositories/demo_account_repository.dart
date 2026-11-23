import 'package:horelia_cliente/app/demo/demo_controller.dart';
import 'package:horelia_cliente/demo/demo_account.dart';
import 'package:horelia_cliente/demo/demo_appointments.dart';
import 'package:horelia_cliente/demo/demo_data.dart';
import 'package:horelia_cliente/demo/demo_places.dart';
import 'package:horelia_cliente/features/auth/domain/entities/auth_session.dart';
import 'package:horelia_cliente/features/auth/domain/entities/client_profile.dart';
import 'package:horelia_cliente/features/profile/domain/entities/account.dart';
import 'package:horelia_cliente/features/profile/domain/repositories/account_repository.dart';
import 'package:horelia_core/horelia_core.dart';

/// [AccountRepository] of the demonstration: the account in memory that the
/// sign-in and the sign-up filled, or the person of the V2 screens when the
/// session came from the demonstration panel. The code that confirms the
/// deletion is `123456`, as at the sign-in; even then nothing is deleted.
class DemoAccountRepository implements AccountRepository {
  DemoAccountRepository(this._demo);

  final DemoController _demo;

  /// How many appointments she still has ahead: the ones Agendamentos
  /// shows, read from the same memory.
  int get _upcomingAppointments => _demo.scenario.value == DemoScenario.empty
      ? 0
      : _demo
            .memory(() => DemoAppointments(_demo.clock.nowUtc()))
            .upcoming
            .length;

  DemoAccount get _memory => _demo.memory(DemoAccount.new);

  bool get _signedIn => _demo.session.value == DemoSession.signedIn;

  Result<T> _withAccount<T>(Result<T> answer) =>
      answer is Success<T> && !_signedIn
      ? const Failure(UnauthenticatedFailure())
      : answer;

  T _parsed<T>(Result<T> result) => (result as Success<T>).value;

  Account get _account {
    final profile = _memory.profile;
    final method = _memory.lastMethod;
    return Account(
      name: profile?.name ?? _parsed(PersonName.parse(DemoData.fullName)),
      phone:
          profile?.phone ?? _parsed(BrazilianMobilePhone.parse(DemoData.phone)),
      email: _memory.email ?? DemoData.email,
      photoRef: DemoPlaces.avatar,
      // The code by e-mail always works for the e-mail of the account.
      signInMethods: {
        // A session started from the panel shows the two of CLI-61.
        if (method == null) SignInMethod.google,
        if (method != null && method != SignInMethod.emailCode) method,
        SignInMethod.emailCode,
      },
    );
  }

  @override
  Future<Result<Account>> getAccount() async =>
      _withAccount(await _demo.respond(() => _account));

  @override
  Future<Result<Account>> updateAccount({
    required PersonName name,
    required BrazilianMobilePhone phone,
  }) async {
    final answer = _withAccount(await _demo.respond(() {}));
    if (answer case Failure(:final failure)) return Failure(failure);
    _memory.profile = ClientProfile(name: name, phone: phone);
    return Success(_account);
  }

  @override
  Future<Result<AccountDeletionSummary>> deletionSummary() async =>
      _withAccount(
        await _demo.respond(
          () => AccountDeletionSummary(
            firstName: _account.name.firstName,
            upcomingAppointments: _upcomingAppointments,
            email: _account.email,
          ),
        ),
      );

  @override
  Future<Result<void>> requestDeletionCode() async =>
      _withAccount(await _demo.respond(() {}));

  @override
  Future<Result<AccountDeletion>> deleteAccount({required String code}) async {
    final checked = _withAccount(
      await _demo.respond(() => code == DemoData.signInCode),
    );
    return switch (checked) {
      Success(value: true) => const Success(AccountDeletion.simulated),
      Success() => const Failure(
        ValidationFailure(field: 'code', reason: ValidationReason.invalidCode),
      ),
      Failure(:final failure) => Failure(failure),
    };
  }
}
