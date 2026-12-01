import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_auth/horelia_auth.dart';
import 'package:horelia_cliente/features/push/domain/repositories/push_repository.dart';
import 'package:horelia_cliente/features/push/domain/use_cases/sign_out_and_forget_device.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:mocktail/mocktail.dart';

class _Push extends Mock implements PushRepository;

class _Auth extends Mock implements AuthRepository;

void main() {
  late _Push push;
  late _Auth auth;
  late List<String> steps;

  setUp(() {
    push = _Push();
    auth = _Auth();
    steps = [];
    when(() => push.forgetDevice()).thenAnswer((_) async {
      steps.add('forget');
      return const Success('device-1');
    });
    when(() => push.unregisterDevice(any())).thenAnswer((_) async {
      steps.add('unregister');
      return const Success(null);
    });
    when(() => auth.signOut()).thenAnswer((_) async {
      steps.add('signOut');
      return const Success(null);
    });
    when(() => push.releaseToken()).thenAnswer((_) async {
      steps.add('release');
      return const Success(null);
    });
  });

  SignOutAndForgetDevice build({
    Duration timeout = const Duration(seconds: 2),
  }) => SignOutAndForgetDevice(push, auth, unregisterTimeout: timeout);

  test('in the order of the contract (FR-020)', () async {
    expect(await build()(), isA<Success<void>>());
    expect(steps, ['forget', 'unregister', 'signOut', 'release']);
    verify(() => push.unregisterDevice('device-1')).called(1);
  });

  test(
    'offline: the phone forgets at once and the code stays pending',
    () async {
      when(() => push.unregisterDevice(any())).thenAnswer((_) async {
        steps.add('unregister');
        return const Failure(NetworkFailure());
      });
      when(() => push.releaseToken()).thenAnswer((_) async {
        steps.add('release');
        return const Failure(NetworkFailure());
      });

      expect(await build()(), isA<Success<void>>());
      expect(steps, ['forget', 'unregister', 'signOut', 'release']);
    },
  );

  test('a server that does not answer in 2 s does not hold it', () {
    fakeAsync((async) {
      when(() => push.unregisterDevice(any())).thenAnswer((_) {
        steps.add('unregister');
        return Completer<Result<void>>().future;
      });
      Result<void>? result;
      unawaited(build()().then((value) => result = value));
      async.elapse(const Duration(milliseconds: 1999));
      expect(steps, ['forget', 'unregister']);
      async.elapse(const Duration(milliseconds: 2));
      expect(result, isA<Success<void>>());
      expect(steps, ['forget', 'unregister', 'signOut', 'release']);
    });
  });

  test('no device kept: nothing to unregister', () async {
    when(() => push.forgetDevice()).thenAnswer((_) async {
      steps.add('forget');
      return const Success(null);
    });
    await build()();
    expect(steps, ['forget', 'signOut', 'release']);
  });

  test('a sign-out that fails keeps the code and says so', () async {
    when(() => auth.signOut())
        .thenAnswer((_) async => const Failure(UnexpectedFailure()));
    expect(await build()(), isA<Failure<void>>());
    verifyNever(() => push.releaseToken());
  });
}
