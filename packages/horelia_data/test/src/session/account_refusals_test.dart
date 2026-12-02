import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_data/horelia_data.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const AppFailure _deleted = ConflictFailure(code: ConflictCodes.accountDeleted);

PostgrestException _raised(String code) =>
    PostgrestException(message: code, code: 'P0001');

void main() {
  late List<AppFailure> handed;

  Future<bool> handler(AppFailure failure) async {
    handed.add(failure);
    return true;
  }

  setUp(() {
    handed = [];
    AccountRefusals.register(handler);
  });

  tearDown(() => AccountRefusals.unregister(handler));

  group('AccountRefusals', () {
    test('only account_deleted refuses the account', () {
      expect(AccountRefusals.refuses(_deleted), isTrue);
      expect(
        AccountRefusals.refuses(const UnauthenticatedFailure(cause: _deleted)),
        isTrue,
      );
      for (final failure in <AppFailure>[
        const UnauthenticatedFailure(cause: NetworkFailure()),
        const ConflictFailure(code: ConflictCodes.slotUnavailable),
        const ConflictFailure(),
        const UnauthenticatedFailure(),
        const PermissionFailure(),
        const NetworkFailure(),
      ]) {
        expect(AccountRefusals.refuses(failure), isFalse, reason: '$failure');
      }
    });

    test('report hands a refusal and ignores the rest', () async {
      expect(
        await AccountRefusals.report(const NetworkFailure()),
        const NetworkFailure(),
      );
      final returned = await AccountRefusals.report(_deleted);

      expect(handed, [_deleted]);
      expect(returned, isA<UnauthenticatedFailure>());
      expect(returned.cause, _deleted);
    });

    test('a session that did not end keeps the refusal as it is', () async {
      Future<bool> kept(AppFailure _) async => false;
      AccountRefusals.register(kept);
      addTearDown(() => AccountRefusals.unregister(kept));

      expect(await AccountRefusals.report(_deleted), _deleted);
    });

    test('a handler that throws does not break the call', () async {
      Future<bool> broken(AppFailure _) async => throw StateError('bug');
      AccountRefusals.register(broken);
      addTearDown(() => AccountRefusals.unregister(broken));

      expect(await AccountRefusals.report(_deleted), _deleted);
    });

    test('unregister keeps a handler registered after it', () async {
      Future<bool> other(AppFailure failure) async => true;
      AccountRefusals.register(other);
      addTearDown(() => AccountRefusals.unregister(other));

      AccountRefusals.unregister(handler);

      expect(AccountRefusals.hasHandler, isTrue);
    });

    test('without a handler nothing happens', () async {
      AccountRefusals.unregister(handler);

      expect(AccountRefusals.hasHandler, isFalse);
      expect(await AccountRefusals.report(_deleted), _deleted);
      expect(handed, isEmpty);
    });
  });

  group('guardSupabase hands the refused account to the session', () {
    test('a call refused with account_deleted, before it returns', () async {
      final ended = Completer<void>();
      Future<bool> slow(AppFailure _) async {
        await Future<void>.delayed(Duration.zero);
        ended.complete();
        return true;
      }

      AccountRefusals.register(slow);
      addTearDown(() => AccountRefusals.unregister(slow));

      final result = await guardSupabase<int>(
        () => throw _raised('account_deleted'),
      );

      // As "no account", so the screen shows its invitation (FR-024).
      expect(result.failureOrNull, isA<UnauthenticatedFailure>());
      expect(result.failureOrNull?.cause, _deleted);
      expect(ended.isCompleted, isTrue);
    });

    test('several at once are each handed (the session ends once)', () async {
      await Future.wait([
        for (var i = 0; i < 3; i++)
          guardSupabase<int>(() => throw _raised('account_deleted')),
      ]);

      expect(handed, [_deleted, _deleted, _deleted]);
    });

    test('another refusal, an answer or a network error is not', () async {
      await guardSupabase<int>(() => throw _raised('slot_unavailable'));
      await guardSupabase<int>(
        () => throw const PostgrestException(message: 'jwt', code: 'PGRST301'),
      );
      await guardSupabase<int>(() => throw TimeoutException('slow'));
      await guardSupabase(() async => 42);

      expect(handed, isEmpty);
    });
  });
}
