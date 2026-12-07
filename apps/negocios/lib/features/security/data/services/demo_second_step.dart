import 'package:horelia_auth/horelia_auth.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/security/data/services/second_step_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// The authenticator app of the demonstration: one factor in memory, no
/// call to the Auth. Until the function `second-step` is published.
class DemoMfaService implements MfaService {
  DemoMfaService({this._clock = const SystemClock()});

  final Clock _clock;
  final List<MfaFactor> _factors = [];
  int _next = 0;

  /// Confirms [factorId] (the demonstration of the first code).
  void confirmFactor(String factorId) {
    final index = _factors.indexWhere((factor) => factor.id == factorId);
    if (index < 0) return;
    final factor = _factors[index];
    _factors[index] = MfaFactor(
      id: factor.id,
      status: MfaFactorStatus.verified,
      createdAt: factor.createdAt,
      friendlyName: factor.friendlyName,
    );
  }

  /// Removes every factor (the demonstration of a recovery).
  void removeAll() => _factors.clear();

  @override
  Future<Result<MfaEnrollment>> enroll({String? friendlyName}) async {
    final id = 'demo-factor-${_next++}';
    _factors.add(
      MfaFactor(
        id: id,
        status: MfaFactorStatus.unverified,
        createdAt: _clock.nowUtc(),
        friendlyName: friendlyName,
      ),
    );
    return Success(
      MfaEnrollment(
        factorId: id,
        qrCode: demoQr,
        secret: 'JBSWY3DPEHPK3PXP',
        uri: 'otpauth://totp/Horelia:demo?secret=JBSWY3DPEHPK3PXP',
      ),
    );
  }

  @override
  Future<Result<MfaChallenge>> challenge(String factorId) async => Success(
    MfaChallenge(
      id: 'demo-challenge',
      expiresAt: _clock.nowUtc().add(const Duration(minutes: 5)),
    ),
  );

  @override
  Future<Result<void>> verify({
    required String factorId,
    required String challengeId,
    required String code,
  }) async => const Success(null);

  @override
  Future<Result<List<MfaFactor>>> factors() async =>
      Success(List.unmodifiable(_factors));

  @override
  Future<Result<void>> unenroll(String factorId) async {
    _factors.removeWhere((factor) => factor.id == factorId);
    return const Success(null);
  }

  /// A plain square as the QR of the demonstration.
  static const String demoQr =
      'data:image/svg+xml;utf8,<svg xmlns="http://www.w3.org/2000/svg" '
      'width="168" height="168"><rect width="168" height="168" '
      'fill="%23FFFDFB"/><rect x="24" y="24" width="120" height="120" '
      'fill="%2345243A"/></svg>';
}

/// The function `second-step` of the demonstration, answered as the
/// contract says: `123456` is the code of the app, five wrong codes in a
/// row lock for 15 minutes, and the 10 recovery codes work once each.
class DemoSecondStepService implements SecondStepService {
  DemoSecondStepService(this._mfa, {this._clock = const SystemClock()});

  final DemoMfaService _mfa;
  final Clock _clock;
  int _failures = 0;
  DateTime? _lockedUntil;
  final Set<String> _used = {};

  /// The code of the app in the demonstration.
  static const String appCode = '123456';

  /// The recovery codes of the demonstration.
  static const List<String> codes = [
    '7KQ2-M9XD',
    'H4TP-2WZN',
    'R8LC-6VJA',
    'B3NF-Q7YE',
    'W5GD-K2PS',
    'T9XH-4MRB',
    'C6JV-8ZLQ',
    'P2YA-N5FK',
    'E7SM-3HDW',
    'L4RB-9GTC',
  ];

  FunctionException _refusal(String code) => FunctionException(
    status: 409,
    details: {'code': code, 'locked_until': _lockedUntil?.toIso8601String()},
  );

  void _checkLock() {
    final until = _lockedUntil;
    if (until != null && _clock.nowUtc().isBefore(until)) {
      throw _refusal('second_step_locked');
    }
  }

  void _fail() {
    _failures++;
    if (_failures >= 5) {
      _lockedUntil = _clock.nowUtc().add(const Duration(minutes: 15));
      _failures = 0;
      throw _refusal('second_step_locked');
    }
    throw _refusal('second_step_invalid');
  }

  @override
  Future<Object?> verify({
    required String factorId,
    required String code,
  }) async {
    _checkLock();
    if (code != appCode) _fail();
    _failures = 0;
    _mfa.confirmFactor(factorId);
    return {
      'session': {'access_token': 'demo', 'refresh_token': 'demo'},
    };
  }

  @override
  Future<Object?> recover(String code) async {
    _checkLock();
    final normalized = code.trim().toUpperCase();
    if (!codes.contains(normalized) || _used.contains(normalized)) _fail();
    _used.add(normalized);
    _mfa.removeAll();
    return <String, Object?>{};
  }

  @override
  Future<Object?> createRecoveryCodes() async {
    _used.clear();
    return codes;
  }

  /// The demonstration keeps the session it has.
  @override
  Future<void> adoptSession(Object? session) async {}
}
