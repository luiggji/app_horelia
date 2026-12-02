import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/features/notifications/domain/entities/notification_item.dart';
import 'package:horelia_cliente/features/notifications/domain/entities/waitlist_offer.dart';
import 'package:horelia_cliente/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:horelia_cliente/features/notifications/ui/view_models/notifications_state.dart';
import 'package:horelia_cliente/features/notifications/ui/view_models/notifications_view_model.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/flow_f_fixtures.dart';

class _MockNotificationsRepository extends Mock
    implements NotificationsRepository;

void main() {
  late _MockNotificationsRepository repository;

  setUp(() {
    repository = _MockNotificationsRepository();
    when(() => repository.list())
        .thenAnswer((_) async => Success(notifications));
    when(() => repository.watchUnreadCount())
        .thenAnswer((_) => const Stream.empty());
  });

  NotificationsViewModel build() => NotificationsViewModel(repository);

  /// The list with [read] marked as read, besides the ones that already are.
  NotificationsState shown({Set<String> read = const {}}) =>
      NotificationsState.success([
        for (final item in notifications)
          if (read.contains(item.id)) item.copyWith(read: true) else item,
      ]);

  group('the notices of spec 007', () {
    final invitation = notifications.first.copyWith(
      id: 'invitation',
      kind: NotificationKind.reviewInvitation,
      appointmentId: 'a0',
    );
    final replied = notifications.first.copyWith(
      id: 'replied',
      kind: NotificationKind.reviewReply,
      placeSlug: 'studio-bela-flor',
    );

    blocTest<NotificationsViewModel, NotificationsState>(
      'are listed and counted unread like the others',
      setUp: () =>
          when(() => repository.list())
              .thenAnswer((_) async => Success([invitation, replied])),
      build: build,
      act: (viewModel) => viewModel.load(),
      expect: () => [
        const NotificationsState.loading(),
        NotificationsState.success([invitation, replied]),
      ],
      verify: (viewModel) => expect(viewModel.state.hasUnread, isTrue),
    );

    blocTest<NotificationsViewModel, NotificationsState>(
      'neither is a time to answer',
      build: build,
      seed: () => NotificationsState.success([invitation, replied]),
      act: (viewModel) async {
        expect(await viewModel.takeOfferById('replied'), isNull);
      },
      expect: () => [
        NotificationsState.success([invitation, replied], offerExpired: true),
      ],
      verify: (_) => verifyNever(() => repository.waitlistOffer(any())),
    );
  });

  test('starts before the first load, with nothing unread', () {
    final viewModel = build();
    addTearDown(viewModel.close);
    expect(viewModel.state, const NotificationsState.initial());
    expect(viewModel.state.hasUnread, isFalse);
  });

  blocTest<NotificationsViewModel, NotificationsState>(
    'loads the notifications',
    build: build,
    act: (viewModel) => viewModel.load(),
    expect: () => [const NotificationsState.loading(), shown()],
    verify: (viewModel) => expect(viewModel.state.hasUnread, isTrue),
  );

  blocTest<NotificationsViewModel, NotificationsState>(
    'is empty without notifications',
    setUp: () =>
        when(() => repository.list())
            .thenAnswer((_) async => const Success(<NotificationItem>[])),
    build: build,
    act: (viewModel) => viewModel.load(),
    expect: () => const [
      NotificationsState.loading(),
      NotificationsState.empty(),
    ],
  );

  blocTest<NotificationsViewModel, NotificationsState>(
    'invites a guest to sign in',
    setUp: () =>
        when(() => repository.list())
            .thenAnswer((_) async => const Failure(UnauthenticatedFailure())),
    build: build,
    act: (viewModel) => viewModel.load(),
    expect: () => const [
      NotificationsState.loading(),
      NotificationsState.guest(),
    ],
  );

  blocTest<NotificationsViewModel, NotificationsState>(
    'shows the failure',
    setUp: () =>
        when(() => repository.list())
            .thenAnswer((_) async => const Failure(ServerFailure())),
    build: build,
    act: (viewModel) => viewModel.load(),
    expect: () => const [
      NotificationsState.loading(),
      NotificationsState.failure(ServerFailure()),
    ],
  );

  group('reading', () {
    blocTest<NotificationsViewModel, NotificationsState>(
      'marks one as read at once',
      setUp: () =>
          when(() => repository.markRead('confirmed'))
              .thenAnswer((_) async => const Success(null)),
      build: build,
      seed: shown,
      act: (viewModel) => viewModel.markRead('confirmed'),
      expect: () => [
        shown(read: {'confirmed'}),
      ],
      verify: (viewModel) => expect(viewModel.state.hasUnread, isTrue),
    );

    blocTest<NotificationsViewModel, NotificationsState>(
      'marks all as read',
      setUp: () =>
          when(() => repository.markAllRead())
              .thenAnswer((_) async => const Success(null)),
      build: build,
      seed: shown,
      act: (viewModel) => viewModel.markAllRead(),
      expect: () => [
        shown(read: {'confirmed', 'waitlist'}),
      ],
      verify: (viewModel) => expect(viewModel.state.hasUnread, isFalse),
    );

    blocTest<NotificationsViewModel, NotificationsState>(
      'brings the dots back when it could not be saved',
      setUp: () =>
          when(() => repository.markAllRead())
              .thenAnswer((_) async => const Failure(NetworkFailure())),
      build: build,
      seed: shown,
      act: (viewModel) => viewModel.markAllRead(),
      expect: () => [
        shown(read: {'confirmed', 'waitlist'}),
        shown(),
      ],
    );

    blocTest<NotificationsViewModel, NotificationsState>(
      'saves nothing for what is already read, or without a list',
      build: build,
      act: (viewModel) async {
        await viewModel.markAllRead();
        await viewModel.load();
        await viewModel.markRead('care');
        await viewModel.markRead('unknown');
      },
      expect: () => [const NotificationsState.loading(), shown()],
      verify: (_) {
        verifyNever(() => repository.markRead(any()));
        verifyNever(() => repository.markAllRead());
      },
    );
  });

  group('"Quero a vaga" (spec 005)', () {
    final offer = notifications[1].copyWith(hasOffer: true);
    final shown = NotificationsState.success([offer]);
    final open = WaitlistOfferOpen(
      slug: 'espaco-dalia',
      serviceCodes: const ['escova'],
      day: ZonedDateTime.local(EstablishmentTimeZone.saoPaulo, 2026, 11, 21),
    );

    blocTest<NotificationsViewModel, NotificationsState>(
      'answers the time and holds a second tap meanwhile',
      setUp: () =>
          when(() => repository.waitlistOffer(offer.id))
              .thenAnswer((_) async => Success(open)),
      build: build,
      seed: () => shown,
      act: (viewModel) async {
        final first = viewModel.takeOffer(offer);
        expect(await viewModel.takeOffer(offer), isNull);
        expect(await first, open);
      },
      expect: () => [
        NotificationsState.success([offer], openingId: offer.id),
        shown,
      ],
      verify: (_) => verify(() => repository.waitlistOffer(offer.id)).called(1),
    );

    for (final (name, answer) in [
      ('expired', const Success<WaitlistOffer>(WaitlistOffer.expired())),
      ('not hers', const Failure<WaitlistOffer>(NotFoundFailure())),
    ]) {
      blocTest<NotificationsViewModel, NotificationsState>(
        'a time $name says it is no longer hers',
        setUp: () =>
            when(() => repository.waitlistOffer(offer.id))
                .thenAnswer((_) async => answer),
        build: build,
        seed: () => shown,
        act: (viewModel) async =>
            expect(await viewModel.takeOffer(offer), isNull),
        expect: () => [
          NotificationsState.success([offer], openingId: offer.id),
          NotificationsState.success([offer], offerExpired: true),
        ],
      );
    }

    blocTest<NotificationsViewModel, NotificationsState>(
      'by id, from a tap on its notification (spec 006)',
      setUp: () =>
          when(() => repository.waitlistOffer(offer.id))
              .thenAnswer((_) async => Success(open)),
      build: build,
      seed: () => shown,
      act: (viewModel) async =>
          expect(await viewModel.takeOfferById(offer.id), open),
      expect: () => [
        NotificationsState.success([offer], openingId: offer.id),
        shown,
      ],
    );

    blocTest<NotificationsViewModel, NotificationsState>(
      'by id: one not on the list, or with no time, is no longer hers',
      build: build,
      seed: () => NotificationsState.success([offer, notifications[0]]),
      act: (viewModel) async {
        expect(await viewModel.takeOfferById('gone'), isNull);
        expect(await viewModel.takeOfferById(notifications[0].id), isNull);
      },
      expect: () => [
        NotificationsState.success([
          offer,
          notifications[0],
        ], offerExpired: true),
      ],
      verify: (_) => verifyNever(() => repository.waitlistOffer(any())),
    );

    blocTest<NotificationsViewModel, NotificationsState>(
      'by id on an empty list, or before loading',
      build: build,
      seed: () => const NotificationsState.empty(),
      act: (viewModel) async {
        expect(await viewModel.takeOfferById(offer.id), isNull);
      },
      expect: () => const [NotificationsState.success([], offerExpired: true)],
    );

    blocTest<NotificationsViewModel, NotificationsState>(
      'without connection it says why',
      setUp: () =>
          when(() => repository.waitlistOffer(offer.id))
              .thenAnswer((_) async => const Failure(NetworkFailure())),
      build: build,
      seed: () => shown,
      act: (viewModel) => viewModel.takeOffer(offer),
      verify: (viewModel) => expect(
        (viewModel.state as NotificationsSuccess).offerFailure,
        isA<NetworkFailure>(),
      ),
    );

    blocTest<NotificationsViewModel, NotificationsState>(
      'reading keeps the notice of the time',
      setUp: () =>
          when(() => repository.markRead(offer.id))
              .thenAnswer((_) async => const Success(null)),
      build: build,
      seed: () => NotificationsState.success([offer], offerExpired: true),
      act: (viewModel) => viewModel.markRead(offer.id),
      verify: (viewModel) => expect(
        (viewModel.state as NotificationsSuccess).offerExpired,
        isTrue,
      ),
    );
  });

  group('live (spec 005)', () {
    late StreamController<int> counts;

    setUp(() {
      counts = StreamController<int>();
      when(() => repository.watchUnreadCount())
          .thenAnswer((_) => counts.stream);
    });

    tearDown(() => counts.close());

    blocTest<NotificationsViewModel, NotificationsState>(
      'loads again, without the loading state, when the count changes',
      build: build,
      act: (viewModel) async {
        await viewModel.load();
        counts.add(2);
        await pumpEventQueue();
        when(() => repository.list())
            .thenAnswer((_) async => Success(notifications.take(1).toList()));
        counts.add(3);
        await pumpEventQueue();
      },
      expect: () => [
        const NotificationsState.loading(),
        NotificationsState.success(notifications),
        NotificationsState.success(notifications.take(1).toList()),
      ],
    );

    blocTest<NotificationsViewModel, NotificationsState>(
      'the same count loads nothing again',
      build: build,
      act: (viewModel) async {
        await viewModel.load();
        counts
          ..add(2)
          ..add(2);
        await pumpEventQueue();
      },
      verify: (_) => verify(() => repository.list()).called(1),
    );

    blocTest<NotificationsViewModel, NotificationsState>(
      'a refresh that fails keeps the list',
      build: build,
      act: (viewModel) async {
        await viewModel.load();
        counts.add(2);
        await pumpEventQueue();
        when(() => repository.list())
            .thenAnswer((_) async => const Failure(NetworkFailure()));
        counts.add(3);
        await pumpEventQueue();
      },
      expect: () => [
        const NotificationsState.loading(),
        NotificationsState.success(notifications),
      ],
    );
  });
}
