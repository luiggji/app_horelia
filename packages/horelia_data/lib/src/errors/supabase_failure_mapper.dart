import 'dart:async';

import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_data/src/errors/socket_error.dart';
import 'package:horelia_data/src/session/account_refusals.dart';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

/// Runs a Supabase call and returns its value, or the [AppFailure] of the
/// error it threw. Repositories use this so nothing reaches the use cases as
/// an exception (CLAUDE.md, section 6).
///
/// A call refused with `account_deleted` first goes to the session through
/// [AccountRefusals], which ends it once and tells the app (spec 003,
/// FR-024). Only then does it return, as [UnauthenticatedFailure]: the
/// screen gets the failure with the session already ended and shows its
/// invitation where the account is needed.
Future<Result<T>> guardSupabase<T>(FutureOr<T> Function() body) async {
  final result = await Result.guard(body, onError: mapSupabaseError);
  return switch (result) {
    Failure(:final failure) => Failure(await AccountRefusals.report(failure)),
    Success() => result,
  };
}

/// Translates an error of the Supabase clients (or of the network under them)
/// into an [AppFailure], keeping the original error and stack trace for
/// logging. The full table is in ADR-0019.
AppFailure mapSupabaseError(Object error, StackTrace stackTrace) {
  final failure = switch (error) {
    TimeoutException() || http.ClientException() => NetworkFailure(
      cause: error,
      stackTrace: stackTrace,
    ),
    _ when isSocketError(error) => NetworkFailure(
      cause: error,
      stackTrace: stackTrace,
    ),
    AuthException() => _auth(error, stackTrace),
    PostgrestException() => _postgrest(error, stackTrace),
    FunctionException() => _function(error, stackTrace),
    StorageException() => _storage(error, stackTrace),
    _ => UnexpectedFailure(cause: error, stackTrace: stackTrace),
  };
  return failure;
}

const Set<String> _sessionCodes = {
  'session_not_found',
  'session_expired',
  'refresh_token_not_found',
  'refresh_token_already_used',
  'bad_jwt',
  'invalid_jwt',
  'no_authorization',
};

// The e-mail service refused to send (the address is not allowed before the
// domain, or the e-mail sign-in is off): our failure, not hers (research R18).
const Set<String> _emailNotSentCodes = {
  'email_address_not_authorized',
  'email_provider_disabled',
};

const Set<String> _rateLimitCodes = {
  'over_request_rate_limit',
  'over_email_send_rate_limit',
  'over_sms_send_rate_limit',
};

AppFailure _auth(AuthException error, StackTrace stackTrace) {
  final code = error.code;
  if (error is AuthRetryableFetchException) {
    return NetworkFailure(cause: error, stackTrace: stackTrace);
  }
  if (_emailNotSentCodes.contains(code)) {
    return ServerFailure(code: code, cause: error, stackTrace: stackTrace);
  }
  // A code asked for an e-mail with no account, when the sign-up is off for
  // that call (deleting the account, spec 003).
  if (code == 'otp_disabled') {
    return UnauthenticatedFailure(cause: error, stackTrace: stackTrace);
  }
  if (error is AuthSessionMissingException ||
      _sessionCodes.contains(code) ||
      error.statusCode == '401') {
    return UnauthenticatedFailure(cause: error, stackTrace: stackTrace);
  }
  // A wrong or expired e-mail code, or a wrong code of the authenticator
  // app (the second step, spec 010, ADR-0038).
  if (code == 'otp_expired' || code == 'mfa_verification_failed') {
    return ValidationFailure(
      field: 'code',
      reason: ValidationReason.invalidCode,
      cause: error,
      stackTrace: stackTrace,
    );
  }
  if (code == 'email_address_invalid') {
    return ValidationFailure(
      field: 'email',
      reason: ValidationReason.invalidFormat,
      cause: error,
      stackTrace: stackTrace,
    );
  }
  if (_rateLimitCodes.contains(code) || error.statusCode == '429') {
    return ConflictFailure(
      code: ConflictCodes.rateLimited,
      cause: error,
      stackTrace: stackTrace,
    );
  }
  if (code == 'user_banned' || error.statusCode == '403') {
    return PermissionFailure(cause: error, stackTrace: stackTrace);
  }
  return ServerFailure(
    code: code ?? error.statusCode,
    cause: error,
    stackTrace: stackTrace,
  );
}

AppFailure _postgrest(PostgrestException error, StackTrace stackTrace) {
  ConflictFailure conflict(String? code) =>
      ConflictFailure(code: code, cause: error, stackTrace: stackTrace);

  return switch (error.code) {
    // Overlapping agenda blocks (ADR-0006).
    '23P01' => conflict(ConflictCodes.slotUnavailable),
    '23505' => conflict(ConflictCodes.alreadyExists),
    '23503' => conflict(ConflictCodes.missingReference),
    // A business rule refused by an RPC: RAISE EXCEPTION '<code>' with the
    // default SQLSTATE P0001 (ADR-0019).
    'P0001' => conflict(error.message.trim().isEmpty ? null : error.message),
    '42501' => PermissionFailure(cause: error, stackTrace: stackTrace),
    'PGRST116' ||
    'P0002' => NotFoundFailure(cause: error, stackTrace: stackTrace),
    'PGRST301' ||
    'PGRST302' => UnauthenticatedFailure(cause: error, stackTrace: stackTrace),
    _ => ServerFailure(code: error.code, cause: error, stackTrace: stackTrace),
  };
}

AppFailure _function(FunctionException error, StackTrace stackTrace) {
  final details = error.details;
  final detailCode = details is Map ? details['code']?.toString() : null;
  return switch (error.status) {
    401 => UnauthenticatedFailure(cause: error, stackTrace: stackTrace),
    403 => PermissionFailure(cause: error, stackTrace: stackTrace),
    404 => NotFoundFailure(cause: error, stackTrace: stackTrace),
    409 => ConflictFailure(
      code: detailCode,
      cause: error,
      stackTrace: stackTrace,
    ),
    429 => ConflictFailure(
      code: ConflictCodes.rateLimited,
      cause: error,
      stackTrace: stackTrace,
    ),
    _ => ServerFailure(
      code: '${error.status}',
      cause: error,
      stackTrace: stackTrace,
    ),
  };
}

AppFailure _storage(StorageException error, StackTrace stackTrace) =>
    switch (error.statusCode) {
      '401' => UnauthenticatedFailure(cause: error, stackTrace: stackTrace),
      '403' => PermissionFailure(cause: error, stackTrace: stackTrace),
      '404' => NotFoundFailure(cause: error, stackTrace: stackTrace),
      '409' => ConflictFailure(
        code: ConflictCodes.alreadyExists,
        cause: error,
        stackTrace: stackTrace,
      ),
      _ => ServerFailure(
        code: error.statusCode,
        cause: error,
        stackTrace: stackTrace,
      ),
    };
