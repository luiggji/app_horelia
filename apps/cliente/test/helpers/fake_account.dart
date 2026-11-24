import 'dart:async';

import 'package:get_it/get_it.dart';
import 'package:horelia_cliente/app/demo/demo_controller.dart';
import 'package:horelia_cliente/demo/demo_appointments.dart';
import 'package:horelia_cliente/demo/demo_data.dart';
import 'package:horelia_cliente/demo/demo_places.dart';
import 'package:horelia_cliente/features/auth/domain/entities/auth_session.dart';
import 'package:horelia_cliente/features/auth/domain/entities/client_profile.dart';
import 'package:horelia_cliente/features/auth/domain/entities/sign_in_outcome.dart';
import 'package:horelia_cliente/features/auth/domain/repositories/auth_repository.dart';
import 'package:horelia_cliente/features/auth/domain/repositories/profile_repository.dart';
import 'package:horelia_cliente/features/profile/domain/entities/account.dart';
import 'package:horelia_cliente/features/profile/domain/repositories/account_repository.dart';
import 'package:horelia_core/horelia_core.dart';

/// The account repositories of the app tests: in memory, driven by
/// [DemoController.session], as the demonstration was before spec 003 put
/// the real account in every build. The code [DemoData.signInCode] works;
/// any other is wrong. Google and Apple go straight through.
///
/// Registered by [registerFakeAccount] in place of the Supabase ones.
void registerFakeAccount(GetIt getIt) {
  getIt
    ..registerLazySingleton<AuthRepository>(
      () => FakeAuthRepository(getIt<DemoController>()),
    )
    ..registerLazySingleton<ProfileRepository>(
      () => FakeProfileRepository(getIt<DemoController>()),
    )
    ..registerLazySingleton<AccountRepository>(
      () => FakeAccountRepository(getIt<DemoController>()),
    );
}

/// The account in memory: how she signed in, the e-mail that got the code
/// and the profile, shared by the three fakes.
class FakeAccountMemory {
  SignInMethod? lastMethod;
  String? email;
  ClientProfile? profile;

  /// Signed in, with the sign-up still to fill.
  bool signUpOpen = false;
}

/// [AuthRepository] of the demonstration (spec 002): nothing leaves the
/// device. The code `123456` works; any other is wrong. Google and Apple go
/// straight through.
class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository(this._demo);

  final DemoController _demo;

  FakeAccountMemory get _account => _demo.memory(FakeAccountMemory.new);

  AuthSession get _session => switch (_demo.session.value) {
    DemoSession.none ||
    DemoSession.guest when _account.signUpOpen => AuthSession.needsProfile,
    DemoSession.none => AuthSession.none,
    DemoSession.guest => AuthSession.guest,
    DemoSession.signedIn => AuthSession.signedIn,
  };

  @override
  Future<Result<AuthSession>> currentSession() => _demo.respond(() => _session);

  @override
  Stream<AuthSession> watchSession() {
    late final StreamController<AuthSession> changes;
    void forward() => changes.add(_session);
    changes = StreamController<AuthSession>.broadcast(
      onListen: () => _demo.session.addListener(forward),
      onCancel: () => _demo.session.removeListener(forward),
    );
    return changes.stream;
  }

  @override
  Stream<void> sessionEnded() => const Stream.empty();

  @override
  String? currentAccountId() =>
      _demo.session.value == DemoSession.signedIn ? 'demo-account' : null;

  @override
  Future<Result<void>> signOut() =>
      _demo.respond(() => _demo.session.value = DemoSession.none);

  @override
  Future<Result<void>> abandonSignUp() async {
    _account.signUpOpen = false;
    _demo.session.value = DemoSession.none;
    return const Success(null);
  }

  @override
  Future<Result<SignInMethod?>> lastSignInMethod() =>
      _demo.respond(() => _account.lastMethod);

  @override
  Future<Result<SignInOutcome>> signInWithGoogle() =>
      _signIn(SignInMethod.google);

  @override
  Future<Result<SignInOutcome>> signInWithApple() =>
      _signIn(SignInMethod.apple);

  Future<Result<SignInOutcome>> _signIn(SignInMethod method) =>
      _demo.respond(() {
        _account.lastMethod = method;
        return _completeSignIn();
      });

  @override
  Future<Result<void>> requestEmailCode(EmailAddress email) =>
      _demo.respond(() => _account.email = email.value);

  @override
  Future<Result<SignInOutcome>> verifyEmailCode(
    EmailAddress email,
    String code,
  ) async {
    final checked = await _demo.respond(() => code == DemoData.signInCode);
    return switch (checked) {
      Success(value: true) => Success(() {
        _account.lastMethod = SignInMethod.emailCode;
        return _completeSignIn();
      }()),
      Success() => const Failure(
        ValidationFailure(field: 'code', reason: ValidationReason.invalidCode),
      ),
      Failure(:final failure) => Failure(failure),
    };
  }

  /// Signed in when the profile already exists; otherwise the sign-up comes
  /// next.
  SignInOutcome _completeSignIn() {
    if (_account.profile == null) {
      _account.signUpOpen = true;
      return SignInOutcome.needsProfile;
    }
    _demo.session.value = DemoSession.signedIn;
    return SignInOutcome.signedIn;
  }

  /// Going on as a guest asks nothing of a server, so it is instant and
  /// works in every scenario of the panel: no wait, no loading ring on the
  /// entry screen.
  @override
  Future<Result<void>> continueAsGuest() async {
    _demo.session.value = DemoSession.guest;
    return const Success(null);
  }
}

/// [ProfileRepository] of the demonstration: keeps the profile in memory and
/// completes the sign-in.
class FakeProfileRepository implements ProfileRepository {
  FakeProfileRepository(this._demo);

  final DemoController _demo;

  FakeAccountMemory get _account => _demo.memory(FakeAccountMemory.new);

  @override
  Future<Result<ClientProfileDraft>> getProfile() => _demo.respond(() {
    final profile = _account.profile;
    return profile == null
        ? ClientProfileDraft.empty
        : ClientProfileDraft(
            name: profile.name.value,
            phone: profile.phone.formatted,
          );
  });

  @override
  Future<Result<ClientProfile>> saveProfile(ClientProfile profile) =>
      _demo.respond(() {
        _account
          ..profile = profile
          ..signUpOpen = false;
        _demo
          ..accountProfile = profile
          ..session.value = DemoSession.signedIn;
        return profile;
      });
}

/// [AccountRepository] of the demonstration: the account in memory that the
/// sign-in and the sign-up filled, or the person of the V2 screens when the
/// session came from the demonstration panel. The code that confirms the
/// deletion is `123456`, as at the sign-in; even then nothing is deleted.
class FakeAccountRepository implements AccountRepository {
  FakeAccountRepository(this._demo);

  final DemoController _demo;

  /// How many appointments she still has ahead: the ones Agendamentos
  /// shows, read from the same memory.
  int get _upcomingAppointments => _demo.scenario.value == DemoScenario.empty
      ? 0
      : _demo
            .memory(() => DemoAppointments(_demo.clock.nowUtc()))
            .upcoming
            .length;

  FakeAccountMemory get _memory => _demo.memory(FakeAccountMemory.new);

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
    _demo.accountProfile = _memory.profile;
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
  Future<Result<DataCopyRequest>> requestDataCopy() async => _withAccount(
    await _demo.respond(
      () => DataCopyRequest(requestedAt: _demo.clock.nowUtc()),
    ),
  );

  @override
  Future<Result<AccountDeletion>> deleteAccount({required String code}) async {
    final checked = _withAccount(
      await _demo.respond(() => code == DemoData.signInCode),
    );
    return switch (checked) {
      Success(value: true) => Success(() {
        _memory
          ..profile = null
          ..lastMethod = null
          ..email = null;
        _demo
          ..accountProfile = null
          ..session.value = DemoSession.none;
        return AccountDeletion.deleted;
      }()),
      Success() => const Failure(
        ValidationFailure(field: 'code', reason: ValidationReason.invalidCode),
      ),
      Failure(:final failure) => Failure(failure),
    };
  }
}
