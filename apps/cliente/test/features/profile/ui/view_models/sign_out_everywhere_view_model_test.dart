import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_auth/horelia_auth.dart';
import 'package:horelia_cliente/features/profile/ui/view_models/sign_out_everywhere_state.dart';
import 'package:horelia_cliente/features/profile/ui/view_models/sign_out_everywhere_view_model.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/recording_analytics.dart';

class _MockAuthRepository extends Mock implements AuthRepository;

/// "Sair de todos os lugares" (spec 010, FR-029).
void main() {
  late _MockAuthRepository auth;
  late RecordingAnalytics analytics;
  late int calls;
  late Result<void> answer;

  setUp(() {
    auth = _MockAuthRepository();
    analytics = RecordingAnalytics();
    calls = 0;
    answer = const Success(null);
    when(() => auth.currentSession())
        .thenAnswer((_) async => const Success(AuthSession.signedIn));
  });

  SignOutEverywhereViewModel build({Completer<Result<void>>? waiting}) =>
      SignOutEverywhereViewModel(
        auth,
        signOut: () async {
          calls++;
          return waiting == null ? answer : await waiting.future;
        },
        analytics: analytics,
      );

  test('starts waiting for her answer', () {
    expect(build().state, const SignOutEverywhereState.initial());
  });

  blocTest<SignOutEverywhereViewModel, SignOutEverywhereState>(
    'ends every session; the entry screen comes next',
    build: build,
    act: (viewModel) => viewModel.confirm(),
    expect: () => const [
      SignOutEverywhereState.leaving(),
      SignOutEverywhereState.done(othersEnded: true),
    ],
    verify: (_) {
      expect(calls, 1);
      expect(analytics.names, ['signed_out_everywhere']);
    },
  );

  blocTest<SignOutEverywhereViewModel, SignOutEverywhereState>(
    'without the server nothing changes and the sheet stays (rule 13)',
    setUp: () => answer = const Failure(NetworkFailure()),
    build: build,
    act: (viewModel) => viewModel.confirm(),
    expect: () => const [
      SignOutEverywhereState.leaving(),
      SignOutEverywhereState.failure(NetworkFailure()),
    ],
    verify: (_) => expect(analytics.names, isEmpty),
  );

  blocTest<SignOutEverywhereViewModel, SignOutEverywhereState>(
    'after a failure, she can try again',
    setUp: () => answer = const Failure(NetworkFailure()),
    build: build,
    act: (viewModel) async {
      await viewModel.confirm();
      answer = const Success(null);
      await viewModel.confirm();
    },
    expect: () => const [
      SignOutEverywhereState.leaving(),
      SignOutEverywhereState.failure(NetworkFailure()),
      SignOutEverywhereState.leaving(),
      SignOutEverywhereState.done(othersEnded: true),
    ],
  );

  blocTest<SignOutEverywhereViewModel, SignOutEverywhereState>(
    'this phone out but not the others: done, saying so',
    setUp: () {
      answer = const Failure(ServerFailure());
      when(() => auth.currentSession())
          .thenAnswer((_) async => const Success(AuthSession.none));
    },
    build: build,
    act: (viewModel) => viewModel.confirm(),
    expect: () => const [
      SignOutEverywhereState.leaving(),
      SignOutEverywhereState.done(othersEnded: false),
    ],
  );

  blocTest<SignOutEverywhereViewModel, SignOutEverywhereState>(
    'a session that cannot be read counts as still here',
    setUp: () {
      answer = const Failure(ServerFailure());
      when(() => auth.currentSession())
          .thenAnswer((_) async => const Failure(UnexpectedFailure()));
    },
    build: build,
    act: (viewModel) => viewModel.confirm(),
    expect: () => const [
      SignOutEverywhereState.leaving(),
      SignOutEverywhereState.failure(ServerFailure()),
    ],
  );

  blocTest<SignOutEverywhereViewModel, SignOutEverywhereState>(
    'a second tap while leaving, or after, does nothing (rule 13)',
    build: () => build(waiting: Completer<Result<void>>()),
    act: (viewModel) async {
      unawaited(viewModel.confirm());
      await viewModel.confirm();
      expect(calls, 1);
    },
    expect: () => const [SignOutEverywhereState.leaving()],
  );

  blocTest<SignOutEverywhereViewModel, SignOutEverywhereState>(
    'done, a new tap does nothing',
    build: build,
    seed: () => const SignOutEverywhereState.done(othersEnded: true),
    act: (viewModel) => viewModel.confirm(),
    expect: () => const <SignOutEverywhereState>[],
    verify: (_) => expect(calls, 0),
  );

  blocTest<SignOutEverywhereViewModel, SignOutEverywhereState>(
    'closed while leaving: nothing more',
    build: () {
      final waiting = Completer<Result<void>>();
      addTearDown(() => waiting.complete(const Success(null)));
      return build(waiting: waiting);
    },
    act: (viewModel) async {
      unawaited(viewModel.confirm());
      await viewModel.close();
    },
    expect: () => const [SignOutEverywhereState.leaving()],
  );
}
