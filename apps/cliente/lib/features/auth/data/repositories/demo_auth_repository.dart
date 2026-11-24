import 'dart:async';

import 'package:horelia_cliente/app/demo/demo_controller.dart';
import 'package:horelia_cliente/demo/demo_account.dart';
import 'package:horelia_cliente/demo/demo_data.dart';
import 'package:horelia_cliente/features/auth/domain/entities/auth_session.dart';
import 'package:horelia_cliente/features/auth/domain/entities/sign_in_outcome.dart';
import 'package:horelia_cliente/features/auth/domain/repositories/auth_repository.dart';
import 'package:horelia_core/horelia_core.dart';

/// [AuthRepository] of the demonstration (spec 002): nothing leaves the
/// device. The code `123456` works; any other is wrong. Google and Apple go
/// straight through.
class DemoAuthRepository implements AuthRepository {
  DemoAuthRepository(this._demo);

  final DemoController _demo;

  DemoAccount get _account => _demo.memory(DemoAccount.new);

  AuthSession get _session => switch (_demo.session.value) {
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
    if (_account.profile == null) return SignInOutcome.needsProfile;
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
