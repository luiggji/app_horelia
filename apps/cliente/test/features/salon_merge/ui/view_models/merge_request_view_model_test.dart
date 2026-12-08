import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/app/demo/demo_controller.dart';
import 'package:horelia_cliente/features/salon_merge/domain/entities/merge_request.dart';
import 'package:horelia_cliente/features/salon_merge/domain/repositories/merge_request_repository.dart';
import 'package:horelia_cliente/features/salon_merge/ui/view_models/merge_request_state.dart';
import 'package:horelia_cliente/features/salon_merge/ui/view_models/merge_request_view_model.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fake_account.dart';
import '../../../../helpers/recording_analytics.dart';

class _MockRequests extends Mock implements MergeRequestRepository;

const String _id = 'r1';

final MergeRequest pending = MergeRequest(
  id: _id,
  status: MergeRequestStatus.pending,
  establishmentId: 'e1',
  establishmentName: 'Studio Bela Flor',
  initials: 'SF',
  accentColor: 0xFFB63B64,
  completedCount: 6,
  upcomingCount: 1,
  expiresAt: ZonedDateTime.fromUtc(
    DateTime.utc(2026, 12, 9, 15),
    EstablishmentTimeZone.saoPaulo,
  ),
);

void main() {
  late _MockRequests requests;
  late RecordingAnalytics analytics;
  late DemoController demo;

  setUp(() {
    requests = _MockRequests();
    analytics = RecordingAnalytics();
    demo = DemoController(latency: Duration.zero);
    when(() => requests.get(_id)).thenAnswer((_) async => Success(pending));
  });

  tearDown(() => demo.dispose());

  MergeRequestViewModel build() => MergeRequestViewModel(
    requests,
    _id,
    auth: FakeAuthRepository(demo),
    analytics: analytics,
  );

  void answerWith(Result<MergeAnswer> result, {bool? accept}) =>
      when(() => requests.answer(_id, accept: accept ?? any(named: 'accept')))
          .thenAnswer((_) async => result);

  MergeRequest withStatus(MergeRequestStatus status) =>
      pending.copyWith(status: status);

  group('opening', () {
    blocTest<MergeRequestViewModel, MergeRequestState>(
      'a pending request waits for her answer',
      build: build,
      act: (viewModel) => viewModel.load(),
      expect: () => [
        const MergeRequestState.loading(),
        MergeRequestState.pending(request: pending),
      ],
    );

    for (final (status, expected) in [
      (
        MergeRequestStatus.accepted,
        MergeRequestState.accepted(
          request: withStatus(MergeRequestStatus.accepted),
        ),
      ),
      (
        MergeRequestStatus.declined,
        MergeRequestState.declined(
          request: withStatus(MergeRequestStatus.declined),
        ),
      ),
      (
        MergeRequestStatus.expired,
        const MergeRequestState.closed(
          reason: MergeRequestClosedReason.expired,
        ),
      ),
      (
        MergeRequestStatus.cancelled,
        const MergeRequestState.closed(
          reason: MergeRequestClosedReason.noLongerValid,
        ),
      ),
    ]) {
      blocTest<MergeRequestViewModel, MergeRequestState>(
        'a request ${status.name} says so (rule 15)',
        setUp: () =>
            when(() => requests.get(_id))
                .thenAnswer((_) async => Success(withStatus(status))),
        build: build,
        act: (viewModel) => viewModel.load(),
        expect: () => [const MergeRequestState.loading(), expected],
      );
    }

    blocTest<MergeRequestViewModel, MergeRequestState>(
      'one that is not hers or does not exist is not found',
      setUp: () =>
          when(() => requests.get(_id))
              .thenAnswer((_) async => const Failure(NotFoundFailure())),
      build: build,
      act: (viewModel) => viewModel.load(),
      expect: () => [
        const MergeRequestState.loading(),
        const MergeRequestState.closed(
          reason: MergeRequestClosedReason.notFound,
        ),
      ],
    );

    blocTest<MergeRequestViewModel, MergeRequestState>(
      'without internet it offers to try again',
      setUp: () =>
          when(() => requests.get(_id))
              .thenAnswer((_) async => const Failure(NetworkFailure())),
      build: build,
      act: (viewModel) => viewModel.load(),
      expect: () => [
        const MergeRequestState.loading(),
        const MergeRequestState.failure(NetworkFailure()),
      ],
    );

    blocTest<MergeRequestViewModel, MergeRequestState>(
      'a deleted account is invited to sign in, as a guest',
      setUp: () => when(() => requests.get(_id)).thenAnswer(
        (_) async =>
            const Failure(ConflictFailure(code: ConflictCodes.accountDeleted)),
      ),
      build: build,
      act: (viewModel) => viewModel.load(),
      expect: () => [
        const MergeRequestState.loading(),
        const MergeRequestState.guest(),
      ],
    );

    test('a guest is invited, and it loads when she comes back', () async {
      var signedIn = false;
      when(() => requests.get(_id)).thenAnswer(
        (_) async => signedIn
            ? Success(pending)
            : const Failure(UnauthenticatedFailure()),
      );
      final viewModel = build();
      await viewModel.load();
      expect(viewModel.state, const MergeRequestState.guest());

      signedIn = true;
      demo.session.value = DemoSession.signedIn;
      await pumpEventQueue();
      expect(viewModel.state, MergeRequestState.pending(request: pending));
      await viewModel.close();
    });

    test('a session that changes on the request does not reload it', () async {
      final viewModel = build();
      await viewModel.load();
      demo.session.value = DemoSession.signedIn;
      await pumpEventQueue();
      verify(() => requests.get(_id)).called(1);
      await viewModel.close();
    });
  });

  group('answering', () {
    Future<MergeRequestViewModel> opened() async {
      final viewModel = build();
      await viewModel.load();
      return viewModel;
    }

    blocTest<MergeRequestViewModel, MergeRequestState>(
      'accepting locks while it sends, then shows the history joined',
      setUp: () => answerWith(
        const Success(
          MergeAnswer(
            status: MergeRequestStatus.accepted,
            movedAppointments: 7,
          ),
        ),
        accept: true,
      ),
      build: build,
      act: (viewModel) async {
        await viewModel.load();
        await viewModel.accept();
      },
      skip: 2,
      expect: () => [
        MergeRequestState.pending(
          request: pending,
          sending: true,
          lastChoice: true,
        ),
        MergeRequestState.accepted(
          request: withStatus(MergeRequestStatus.accepted),
          justNow: true,
        ),
      ],
      verify: (_) => expect(analytics.described, [
        'merge_request_answered {accepted: true}',
      ]),
    );

    blocTest<MergeRequestViewModel, MergeRequestState>(
      '"Agora não" says nothing changed',
      setUp: () => answerWith(
        const Success(MergeAnswer(status: MergeRequestStatus.declined)),
        accept: false,
      ),
      build: build,
      act: (viewModel) async {
        await viewModel.load();
        await viewModel.decline();
      },
      skip: 2,
      expect: () => [
        MergeRequestState.pending(
          request: pending,
          sending: false,
          lastChoice: false,
        ),
        MergeRequestState.declined(
          request: withStatus(MergeRequestStatus.declined),
          justNow: true,
        ),
      ],
      verify: (_) => expect(analytics.described, [
        'merge_request_answered {accepted: false}',
      ]),
    );

    test(
      'a double tap, or the other button while it sends, sends once',
      () async {
        final answer = Completer<Result<MergeAnswer>>();
        when(() => requests.answer(_id, accept: any(named: 'accept')))
            .thenAnswer((_) => answer.future);
        final viewModel = await opened();

        final first = viewModel.accept();
        await viewModel.accept();
        await viewModel.decline();
        answer.complete(
          const Success(MergeAnswer(status: MergeRequestStatus.accepted)),
        );
        await first;

        verify(() => requests.answer(_id, accept: true)).called(1);
        verifyNever(() => requests.answer(_id, accept: false));
        await viewModel.close();
      },
    );

    blocTest<MergeRequestViewModel, MergeRequestState>(
      'a failure keeps the request and her choice, to try again (rule 13)',
      setUp: () => answerWith(const Failure(NetworkFailure())),
      build: build,
      act: (viewModel) async {
        await viewModel.load();
        await viewModel.accept();
      },
      skip: 3,
      expect: () => [
        MergeRequestState.pending(
          request: pending,
          failure: const NetworkFailure(),
          lastChoice: true,
        ),
      ],
      verify: (_) => expect(analytics.events, isEmpty),
    );

    blocTest<MergeRequestViewModel, MergeRequestState>(
      'answered on another phone shows what was answered there',
      setUp: () => answerWith(
        const Failure(
          ConflictFailure(
            code: ConflictCodes.mergeRequestAnswered,
            cause: AnsweredMergeRequest(MergeRequestStatus.declined),
          ),
        ),
      ),
      build: build,
      act: (viewModel) async {
        await viewModel.load();
        await viewModel.accept();
      },
      skip: 3,
      expect: () => [
        MergeRequestState.declined(
          request: withStatus(MergeRequestStatus.declined),
        ),
      ],
      verify: (_) => expect(analytics.events, isEmpty),
    );

    test(
      'answered elsewhere without the state reads the request again',
      () async {
        answerWith(
          const Failure(
            ConflictFailure(code: ConflictCodes.mergeRequestAnswered),
          ),
        );
        final viewModel = await opened();
        when(() => requests.get(_id)).thenAnswer(
          (_) async => Success(withStatus(MergeRequestStatus.accepted)),
        );

        await viewModel.accept();

        expect(
          viewModel.state,
          MergeRequestState.accepted(
            request: withStatus(MergeRequestStatus.accepted),
          ),
        );
        await viewModel.close();
      },
    );

    for (final (failure, expected) in [
      (
        const ConflictFailure(code: ConflictCodes.mergeRequestExpired),
        const MergeRequestState.closed(
          reason: MergeRequestClosedReason.expired,
        ),
      ),
      (
        const ConflictFailure(code: ConflictCodes.mergeNotSuggested),
        const MergeRequestState.closed(
          reason: MergeRequestClosedReason.noLongerValid,
        ),
      ),
      (
        const NotFoundFailure(),
        const MergeRequestState.closed(
          reason: MergeRequestClosedReason.notFound,
        ),
      ),
      (
        const ConflictFailure(code: ConflictCodes.accountDeleted),
        const MergeRequestState.guest(),
      ),
      (const UnauthenticatedFailure(), const MergeRequestState.guest()),
    ]) {
      blocTest<MergeRequestViewModel, MergeRequestState>(
        'refused with $failure',
        setUp: () => answerWith(Failure(failure)),
        build: build,
        act: (viewModel) async {
          await viewModel.load();
          await viewModel.accept();
        },
        skip: 3,
        expect: () => [expected],
      );
    }

    blocTest<MergeRequestViewModel, MergeRequestState>(
      'nothing is sent when there is nothing to answer',
      setUp: () => when(() => requests.get(_id)).thenAnswer(
        (_) async => Success(withStatus(MergeRequestStatus.expired)),
      ),
      build: build,
      act: (viewModel) async {
        await viewModel.load();
        await viewModel.accept();
      },
      skip: 2,
      expect: () => <MergeRequestState>[],
      verify: (_) => verifyNever(
        () => requests.answer(any(), accept: any(named: 'accept')),
      ),
    );

    test('an answer after the screen closed changes nothing', () async {
      final answer = Completer<Result<MergeAnswer>>();
      when(() => requests.answer(_id, accept: any(named: 'accept')))
          .thenAnswer((_) => answer.future);
      final viewModel = await opened();
      final sending = viewModel.accept();
      await viewModel.close();
      answer.complete(
        const Success(MergeAnswer(status: MergeRequestStatus.accepted)),
      );
      await sending;
      expect(analytics.events, isEmpty);
    });
  });
}
