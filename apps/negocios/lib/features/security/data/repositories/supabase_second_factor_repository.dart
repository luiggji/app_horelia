import 'package:horelia_auth/horelia_auth.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_data/horelia_data.dart';
import 'package:horelia_negocios/features/security/data/mappers/second_step_mapper.dart';
import 'package:horelia_negocios/features/security/data/services/second_step_service.dart';
import 'package:horelia_negocios/features/security/domain/entities/second_step.dart';
import 'package:horelia_negocios/features/security/domain/repositories/second_factor_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// [SecondFactorRepository] over the [MfaService] of `horelia_auth` and the
/// function `second-step`. The codes never go to a log.
class SupabaseSecondFactorRepository implements SecondFactorRepository {
  SupabaseSecondFactorRepository({required this._mfa, required this._service});

  final MfaService _mfa;
  final SecondStepService _service;

  /// The name of the factor in the authenticator app list.
  static const String factorName = 'Horélia Negócios';

  @override
  Future<Result<SecondStepStatus>> status() async {
    final factors = await _mfa.factors();
    return switch (factors) {
      Success(:final value) => Success(_statusOf(value)),
      Failure(:final failure) => Failure(failure),
    };
  }

  static SecondStepStatus _statusOf(List<MfaFactor> factors) {
    for (final factor in factors) {
      if (factor.isVerified) {
        return SecondStepStatus(enabled: true, since: factor.createdAt);
      }
    }
    return const SecondStepStatus(enabled: false);
  }

  @override
  Future<Result<MfaEnrollment>> enroll() async {
    final factors = await _mfa.factors();
    if (factors case Failure(:final failure)) return Failure(failure);
    // An enrollment left unfinished goes first: the Auth takes one at a
    // time with the same name.
    for (final factor in factors.valueOrNull!) {
      if (factor.isVerified) continue;
      final removed = await _mfa.unenroll(factor.id);
      if (removed case Failure(:final failure)) return Failure(failure);
    }
    return await _mfa.enroll(friendlyName: factorName);
  }

  @override
  Future<Result<void>> confirm(MfaEnrollment enrollment, String code) =>
      _verify(enrollment.factorId, code);

  @override
  Future<Result<void>> verify(String code) async {
    final factors = await _mfa.factors();
    if (factors case Failure(:final failure)) return Failure(failure);
    for (final factor in factors.valueOrNull!) {
      if (factor.isVerified) return await _verify(factor.id, code);
    }
    return const Failure(NotFoundFailure());
  }

  Future<Result<void>> _verify(String factorId, String code) async {
    final answer = await _guard(
      () => _service.verify(factorId: factorId, code: code),
    );
    return switch (answer) {
      Success(:final value) => await guardSupabase(
        () => _service.adoptSession(SecondStepMapper.sessionOf(value)),
      ),
      Failure(:final failure) => Failure(failure),
    };
  }

  @override
  Future<Result<void>> recover(String code) async {
    final answer = await _guard(() => _service.recover(code.trim()));
    return switch (answer) {
      Success() => const Success(null),
      Failure(:final failure) => Failure(failure),
    };
  }

  @override
  Future<Result<RecoveryCodes>> createRecoveryCodes() => guardSupabase(
    () async => SecondStepMapper.codesOf(await _service.createRecoveryCodes()),
  );

  /// [guardSupabase], keeping the end of a lock the function answered.
  static Future<Result<Object?>> _guard(Future<Object?> Function() call) async {
    final result = await guardSupabase(call);
    if (result case Failure(:final failure)) {
      final cause = failure.cause;
      return Failure(
        SecondStepMapper.refusalOf(
          failure,
          cause is FunctionException ? cause.details : null,
        ),
      );
    }
    return result;
  }
}
