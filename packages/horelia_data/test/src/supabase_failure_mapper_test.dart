import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_data/horelia_data.dart';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

AppFailure map(Object error) => mapSupabaseError(error, StackTrace.current);

PostgrestException postgrest(String? code, [String message = 'erro']) =>
    PostgrestException(message: message, code: code);

void main() {
  group('mapSupabaseError', () {
    test('network problems become NetworkFailure', () {
      for (final error in <Object>[
        const SocketException('Connection refused'),
        TimeoutException('slow'),
        http.ClientException('Failed to fetch'),
        AuthRetryableFetchException(message: 'offline'),
      ]) {
        expect(map(error), isA<NetworkFailure>(), reason: '$error');
      }
    });

    test('keeps the original error and stack trace', () {
      const error = SocketException('Connection refused');
      final stackTrace = StackTrace.current;

      final failure = mapSupabaseError(error, stackTrace);

      expect(failure.cause, same(error));
      expect(failure.stackTrace, same(stackTrace));
    });

    group('auth', () {
      test('a missing or expired session asks to sign in again', () {
        for (final error in <Object>[
          AuthSessionMissingException(),
          const AuthApiException('expired', code: 'session_expired'),
          const AuthApiException('gone', code: 'session_not_found'),
          const AuthApiException('used', code: 'refresh_token_already_used'),
          const AuthApiException('missing', code: 'refresh_token_not_found'),
          const AuthApiException('jwt', code: 'bad_jwt'),
          AuthInvalidJwtException('invalid'),
          const AuthApiException('no auth', code: 'no_authorization'),
          const AuthApiException('401', statusCode: '401'),
        ]) {
          expect(map(error), isA<UnauthenticatedFailure>(), reason: '$error');
        }
      });

      test('a wrong or expired sign-in code is a validation of the code', () {
        expect(
          map(const AuthApiException('expired', code: 'otp_expired')),
          const ValidationFailure(
            field: 'code',
            reason: ValidationReason.invalidCode,
          ),
        );
      });

      test('a wrong code of the authenticator app is a validation too', () {
        expect(
          map(
            const AuthApiException(
              'wrong',
              statusCode: '422',
              code: 'mfa_verification_failed',
            ),
          ),
          const ValidationFailure(
            field: 'code',
            reason: ValidationReason.invalidCode,
          ),
        );
      });

      test('an invalid e-mail is a validation of the e-mail', () {
        expect(
          map(const AuthApiException('bad', code: 'email_address_invalid')),
          const ValidationFailure(
            field: 'email',
            reason: ValidationReason.invalidFormat,
          ),
        );
      });

      test('too many attempts is a rate limit conflict', () {
        for (final error in [
          const AuthApiException(
            'slow down',
            code: 'over_email_send_rate_limit',
          ),
          const AuthApiException('slow down', code: 'over_request_rate_limit'),
          const AuthApiException('slow down', statusCode: '429'),
        ]) {
          expect(
            map(error),
            const ConflictFailure(code: ConflictCodes.rateLimited),
          );
        }
      });

      test('a banned or forbidden user has no permission', () {
        expect(
          map(const AuthApiException('banned', code: 'user_banned')),
          isA<PermissionFailure>(),
        );
        expect(
          map(const AuthApiException('forbidden', statusCode: '403')),
          isA<PermissionFailure>(),
        );
      });

      test('an e-mail the service refused to send is our failure', () {
        for (final code in [
          'email_address_not_authorized',
          'email_provider_disabled',
        ]) {
          expect(
            map(AuthApiException('x', code: code, statusCode: '403')),
            ServerFailure(code: code),
            reason: code,
          );
        }
      });

      test('a code for an e-mail with no account asks to sign in', () {
        expect(
          map(
            const AuthApiException(
              'x',
              code: 'otp_disabled',
              statusCode: '422',
            ),
          ),
          isA<UnauthenticatedFailure>(),
        );
      });

      test('other auth errors keep their code', () {
        expect(
          map(const AuthApiException('x', code: 'validation_failed')),
          const ServerFailure(code: 'validation_failed'),
        );
        expect(
          map(const AuthApiException('x', statusCode: '500')),
          const ServerFailure(code: '500'),
        );
      });
    });

    group('database (PostgREST)', () {
      test('overlapping agenda blocks mean the slot was taken', () {
        expect(
          map(postgrest('23P01')),
          const ConflictFailure(code: ConflictCodes.slotUnavailable),
        );
      });

      test('constraint conflicts have their own codes', () {
        expect(
          map(postgrest('23505')),
          const ConflictFailure(code: ConflictCodes.alreadyExists),
        );
        expect(
          map(postgrest('23503')),
          const ConflictFailure(code: ConflictCodes.missingReference),
        );
      });

      test('a business rule refused by an RPC carries its code', () {
        expect(
          map(postgrest('P0001', 'outside_booking_window')),
          const ConflictFailure(code: 'outside_booking_window'),
        );
        expect(map(postgrest('P0001', ' ')), const ConflictFailure());
      });

      test('the account refusals of spec 003 arrive as conflicts', () {
        for (final code in [
          ConflictCodes.accountDeleted,
          ConflictCodes.reauthenticationRequired,
          ConflictCodes.soleOwner,
        ]) {
          expect(
            map(postgrest('P0001', code)),
            ConflictFailure(code: code),
            reason: code,
          );
        }
      });

      test('RLS and GRANT denials are permission failures', () {
        expect(map(postgrest('42501')), isA<PermissionFailure>());
      });

      test('no row found is NotFoundFailure', () {
        expect(map(postgrest('PGRST116')), isA<NotFoundFailure>());
        expect(map(postgrest('P0002')), isA<NotFoundFailure>());
      });

      test('an expired token at the database asks to sign in again', () {
        expect(map(postgrest('PGRST301')), isA<UnauthenticatedFailure>());
        expect(map(postgrest('PGRST302')), isA<UnauthenticatedFailure>());
      });

      test('anything else is a server failure with the code', () {
        expect(map(postgrest('22P02')), const ServerFailure(code: '22P02'));
        expect(map(postgrest(null)), const ServerFailure());
      });
    });

    group('edge functions', () {
      FunctionException function(int status, [Object? details]) =>
          FunctionException(status: status, details: details);

      test('map the HTTP status', () {
        expect(map(function(401)), isA<UnauthenticatedFailure>());
        expect(map(function(403)), isA<PermissionFailure>());
        expect(map(function(404)), isA<NotFoundFailure>());
        expect(
          map(function(409, {'code': 'already_confirmed'})),
          const ConflictFailure(code: 'already_confirmed'),
        );
        expect(map(function(409, 'plain text')), const ConflictFailure());
        expect(
          map(function(429)),
          const ConflictFailure(code: ConflictCodes.rateLimited),
        );
        expect(map(function(500)), const ServerFailure(code: '500'));
      });
    });

    group('storage', () {
      StorageException storage(String? status) =>
          StorageException('erro', statusCode: status);

      test('map the HTTP status', () {
        expect(map(storage('401')), isA<UnauthenticatedFailure>());
        expect(map(storage('403')), isA<PermissionFailure>());
        expect(map(storage('404')), isA<NotFoundFailure>());
        expect(
          map(storage('409')),
          const ConflictFailure(code: ConflictCodes.alreadyExists),
        );
        expect(map(storage('500')), const ServerFailure(code: '500'));
      });
    });

    test('anything unknown is an unexpected failure', () {
      expect(map(const FormatException('bad json')), isA<UnexpectedFailure>());
      expect(map(StateError('bug')), isA<UnexpectedFailure>());
    });
  });

  group('guardSupabase', () {
    test('wraps the value of a successful call', () async {
      expect(await guardSupabase(() async => 42), const Success(42));
    });

    test('turns a Supabase error into its failure', () async {
      final result = await guardSupabase<int>(() => throw postgrest('23P01'));

      expect(
        result,
        const Failure<int>(
          ConflictFailure(code: ConflictCodes.slotUnavailable),
        ),
      );
    });
  });
}
