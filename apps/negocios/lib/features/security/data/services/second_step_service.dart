import 'dart:convert';

import 'package:supabase_flutter/supabase_flutter.dart';

/// Wraps the function `second-step` and `create_recovery_codes` (spec 010,
/// contracts/rpc.md). Answers come raw; the repository reads them.
abstract interface class SecondStepService {
  /// `POST second-step/verify {factor_id, code}`: the session at `aal2`.
  Future<Object?> verify({required String factorId, required String code});

  /// `POST second-step/recover {code}`.
  Future<Object?> recover(String code);

  /// `create_recovery_codes()`: 10 codes.
  Future<Object?> createRecoveryCodes();

  /// Takes the session the function answered in place of this one.
  Future<void> adoptSession(Object? session);
}

/// [SecondStepService] on Supabase.
class SupabaseSecondStepService implements SecondStepService {
  SupabaseSecondStepService(this._client);

  final SupabaseClient _client;

  @override
  Future<Object?> verify({
    required String factorId,
    required String code,
  }) async => (await _client.functions.invoke(
    'second-step/verify',
    body: {'factor_id': factorId, 'code': code},
  )).data;

  @override
  Future<Object?> recover(String code) async => (await _client.functions.invoke(
    'second-step/recover',
    body: {'code': code},
  )).data;

  @override
  Future<Object?> createRecoveryCodes() =>
      _client.rpc<Object?>('create_recovery_codes');

  @override
  Future<void> adoptSession(Object? session) async {
    if (session is! Map) throw const FormatException('second-step session');
    await _client.auth.recoverSession(jsonEncode(session));
  }
}
