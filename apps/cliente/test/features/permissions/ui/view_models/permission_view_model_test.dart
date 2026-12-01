import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/features/permissions/domain/entities/permission_kind.dart';
import 'package:horelia_cliente/features/permissions/domain/repositories/permissions_repository.dart';
import 'package:horelia_cliente/features/permissions/ui/view_models/permission_state.dart';
import 'package:horelia_cliente/features/permissions/ui/view_models/permission_view_model.dart';
import 'package:horelia_cliente/features/push/domain/entities/notification_offer.dart';
import 'package:horelia_cliente/features/push/domain/use_cases/answer_notification_offer.dart';
import 'package:horelia_cliente/features/push/domain/use_cases/should_offer_notifications.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/recording_analytics.dart';

class _MockPermissionsRepository extends Mock implements PermissionsRepository;

class _MockShouldOffer extends Mock implements ShouldOfferNotifications;

class _MockAnswer extends Mock implements AnswerNotificationOffer;

void main() {
  late _MockPermissionsRepository permissions;

  setUpAll(() => registerFallbackValue(PermissionKind.location));
  setUp(() {
    permissions = _MockPermissionsRepository();
    when(() => permissions.decline(any()))
        .thenAnswer((_) async => const Success(null));
  });

  PermissionViewModel build() =>
      PermissionViewModel(permissions, kind: PermissionKind.location);

  test('starts explaining the permission', () {
    final viewModel = build();
    expect(viewModel.state, const PermissionState.initial());
    expect(viewModel.kind, PermissionKind.location);
  });

  for (final answer in <Result<bool>>[
    const Success(true),
    const Success(false),
    const Failure(NetworkFailure()),
  ]) {
    blocTest<PermissionViewModel, PermissionState>(
      'asks the phone and goes on whatever the answer ($answer)',
      setUp: () =>
          when(() => permissions.request(PermissionKind.location))
              .thenAnswer((_) async => answer),
      build: build,
      act: (viewModel) => viewModel.allow(),
      expect: () => const [
        PermissionState.loading(),
        PermissionState.success(),
      ],
    );
  }

  blocTest<PermissionViewModel, PermissionState>(
    '"agora não" goes on without asking, and is not offered again',
    build: build,
    act: (viewModel) => viewModel.skip(),
    expect: () => const [PermissionState.success()],
    verify: (_) {
      verifyNever(() => permissions.request(any()));
      verify(() => permissions.decline(PermissionKind.location)).called(1);
    },
  );

  group('the notifications (spec 006)', () {
    late _MockShouldOffer shouldOffer;
    late _MockAnswer answer;
    late RecordingAnalytics analytics;

    setUpAll(() => registerFallbackValue(OfferMoment.signUp));

    setUp(() {
      shouldOffer = _MockShouldOffer();
      answer = _MockAnswer();
      analytics = RecordingAnalytics();
      when(
        () => shouldOffer(any(), entryHasCaller: any(named: 'entryHasCaller')),
      ).thenAnswer((_) async => true);
      when(() => answer.allow()).thenAnswer((_) async => OfferAnswer.granted);
      when(() => answer.later(any()))
          .thenAnswer((_) async => OfferAnswer.later);
    });

    PermissionViewModel notifications({
      OfferMoment moment = OfferMoment.signUp,
    }) => PermissionViewModel(
      permissions,
      kind: PermissionKind.notifications,
      moment: moment,
      shouldOffer: shouldOffer,
      answer: answer,
      analytics: analytics,
    );

    for (final offered in [true, false]) {
      blocTest<PermissionViewModel, PermissionState>(
        offered ? 'offers when it should' : 'moves on when it should not',
        setUp: () => when(
          () =>
              shouldOffer(any(), entryHasCaller: any(named: 'entryHasCaller')),
        ).thenAnswer((_) async => offered),
        build: () => notifications(moment: OfferMoment.signIn),
        act: (viewModel) => viewModel.check(entryHasCaller: true),
        expect: () => [
          const PermissionState.checking(),
          if (offered)
            const PermissionState.initial()
          else
            const PermissionState.success(),
        ],
        verify: (_) =>
            verify(() => shouldOffer(OfferMoment.signIn, entryHasCaller: true))
                .called(1),
      );
    }

    blocTest<PermissionViewModel, PermissionState>(
      '"Ativar notificações": one request, locked until the answer',
      build: notifications,
      act: (viewModel) async {
        final first = viewModel.allow();
        await viewModel.allow();
        viewModel.skip();
        await first;
        await viewModel.allow();
      },
      expect: () => const [
        PermissionState.loading(),
        PermissionState.success(),
      ],
      verify: (_) {
        verify(() => answer.allow()).called(1);
        verifyNever(() => answer.later(any()));
        verifyNever(() => permissions.request(any()));
        expect(analytics.described, [
          'notification_permission_answered {moment: sign_up, answer: granted}',
        ]);
      },
    );

    blocTest<PermissionViewModel, PermissionState>(
      'a refusal on the phone is answered as denied',
      setUp: () =>
          when(() => answer.allow())
              .thenAnswer((_) async => OfferAnswer.denied),
      build: () => notifications(moment: OfferMoment.booked),
      act: (viewModel) => viewModel.allow(),
      verify: (_) => expect(analytics.described, [
        'notification_permission_answered {moment: booked, answer: denied}',
      ]),
    );

    blocTest<PermissionViewModel, PermissionState>(
      '"Agora não" keeps the answer of the moment, without asking',
      build: () => notifications(moment: OfferMoment.signIn),
      act: (viewModel) async {
        viewModel.skip();
        await pumpEventQueue();
      },
      expect: () => const [PermissionState.success()],
      verify: (_) {
        verify(() => answer.later(OfferMoment.signIn)).called(1);
        verifyNever(() => answer.allow());
        verifyNever(() => permissions.decline(any()));
        expect(analytics.described, [
          'notification_permission_answered {moment: sign_in, answer: later}',
        ]);
      },
    );

    blocTest<PermissionViewModel, PermissionState>(
      'the location never asks whether to offer',
      build: build,
      act: (viewModel) => viewModel.check(),
      expect: () => <PermissionState>[],
    );
  });
}
