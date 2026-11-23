import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/professional.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/review.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/service.dart';
import 'package:horelia_cliente/features/establishment/domain/repositories/place_repository.dart';
import 'package:horelia_cliente/features/establishment/ui/view_models/reviews_state.dart';
import 'package:horelia_cliente/features/establishment/ui/view_models/reviews_view_model.dart';
import 'package:horelia_cliente/features/establishment/ui/view_models/services_state.dart';
import 'package:horelia_cliente/features/establishment/ui/view_models/services_view_model.dart';
import 'package:horelia_cliente/features/establishment/ui/view_models/team_state.dart';
import 'package:horelia_cliente/features/establishment/ui/view_models/team_view_model.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/flow_c_fixtures.dart';

class _MockPlaceRepository extends Mock implements PlaceRepository;

/// The ViewModels of the tabs Serviços, Equipe and Avaliações (CLI-20,
/// CLI-22, CLI-24).
void main() {
  late _MockPlaceRepository places;

  setUp(() => places = _MockPlaceRepository());

  group('ServicesViewModel', () {
    ServicesViewModel build() => ServicesViewModel(places, placeId: 'studio');

    blocTest<ServicesViewModel, ServicesState>(
      'reads the services of the place',
      setUp: () =>
          when(() => places.getServices('studio'))
              .thenAnswer((_) async => const Success(studioServices)),
      build: build,
      act: (viewModel) => viewModel.load(),
      expect: () => const [
        ServicesState.loading(),
        ServicesState.success(services: studioServices),
      ],
    );

    blocTest<ServicesViewModel, ServicesState>(
      'a place without services is empty',
      setUp: () =>
          when(() => places.getServices(any()))
              .thenAnswer((_) async => const Success(<Service>[])),
      build: build,
      act: (viewModel) => viewModel.load(),
      expect: () => const [ServicesState.loading(), ServicesState.empty()],
    );

    blocTest<ServicesViewModel, ServicesState>(
      'a failure is shown as it came',
      setUp: () =>
          when(() => places.getServices(any()))
              .thenAnswer((_) async => const Failure(NetworkFailure())),
      build: build,
      act: (viewModel) => viewModel.load(),
      expect: () => [
        const ServicesState.loading(),
        isA<ServicesFailure>().having(
          (state) => state.failure,
          'failure',
          isA<NetworkFailure>(),
        ),
      ],
    );

    blocTest<ServicesViewModel, ServicesState>(
      'shows one category, and all of them again',
      build: build,
      seed: () => const ServicesState.success(services: studioServices),
      act: (viewModel) => viewModel
        ..selectCategory('Unhas')
        ..selectCategory(null),
      expect: () => const [
        ServicesState.success(services: studioServices, category: 'Unhas'),
        ServicesState.success(services: studioServices),
      ],
    );

    test('groups the services by category, in the order they come', () {
      const all = ServicesState.success(services: studioServices);
      const nails = ServicesState.success(
        services: studioServices,
        category: 'Unhas',
      );

      /// Each group as "Category: service, service".
      List<String> written(ServicesSuccess state) => [
        for (final (name, services) in state.groups)
          '$name: ${services.map((service) => service.name).join(', ')}',
      ];

      expect((all as ServicesSuccess).categories, ['Cabelo', 'Unhas']);
      expect(written(all), [
        'Cabelo: Escova modelada, Progressiva',
        'Unhas: Manicure em gel',
      ]);
      expect(written(nails as ServicesSuccess), ['Unhas: Manicure em gel']);
    });

    test('a category is not chosen before the services are there', () {
      final viewModel = build()..selectCategory('Unhas');
      addTearDown(viewModel.close);

      expect(viewModel.state, const ServicesState.initial());
    });

    test('an answer that comes after the tab closed is dropped', () async {
      final answer = Completer<Result<List<Service>>>();
      when(() => places.getServices(any())).thenAnswer((_) => answer.future);
      final viewModel = build();

      final loading = viewModel.load();
      await viewModel.close();
      answer.complete(const Success(studioServices));
      await loading;

      expect(viewModel.state, const ServicesState.loading());
    });
  });

  group('TeamViewModel', () {
    TeamViewModel build() => TeamViewModel(places, placeId: 'studio');

    blocTest<TeamViewModel, TeamState>(
      'reads who attends at the place',
      setUp: () =>
          when(() => places.getTeam('studio'))
              .thenAnswer((_) async => Success(studioTeam)),
      build: build,
      act: (viewModel) => viewModel.load(),
      expect: () => [const TeamState.loading(), TeamState.success(studioTeam)],
    );

    blocTest<TeamViewModel, TeamState>(
      'a place that shows nobody is empty',
      setUp: () =>
          when(() => places.getTeam(any()))
              .thenAnswer((_) async => const Success(<Professional>[])),
      build: build,
      act: (viewModel) => viewModel.load(),
      expect: () => const [TeamState.loading(), TeamState.empty()],
    );

    blocTest<TeamViewModel, TeamState>(
      'a failure is shown as it came',
      setUp: () =>
          when(() => places.getTeam(any()))
              .thenAnswer((_) async => const Failure(ServerFailure())),
      build: build,
      act: (viewModel) => viewModel.load(),
      expect: () => [
        const TeamState.loading(),
        isA<TeamFailure>().having(
          (state) => state.failure,
          'failure',
          isA<ServerFailure>(),
        ),
      ],
    );

    test('an answer that comes after the tab closed is dropped', () async {
      final answer = Completer<Result<List<Professional>>>();
      when(() => places.getTeam(any())).thenAnswer((_) => answer.future);
      final viewModel = build();

      final loading = viewModel.load();
      await viewModel.close();
      answer.complete(Success(studioTeam));
      await loading;

      expect(viewModel.state, const TeamState.loading());
    });
  });

  group('ReviewsViewModel', () {
    ReviewsViewModel build() => ReviewsViewModel(places, placeId: 'studio');

    blocTest<ReviewsViewModel, ReviewsState>(
      'reads the reviews of the place',
      setUp: () =>
          when(() => places.getReviews('studio'))
              .thenAnswer((_) async => Success(studioReviews)),
      build: build,
      act: (viewModel) => viewModel.load(),
      expect: () => [
        const ReviewsState.loading(),
        ReviewsState.success(reviews: studioReviews),
      ],
    );

    blocTest<ReviewsViewModel, ReviewsState>(
      'a place nobody reviewed is empty',
      setUp: () =>
          when(() => places.getReviews(any()))
              .thenAnswer((_) async => const Success(PlaceReviews.none)),
      build: build,
      act: (viewModel) => viewModel.load(),
      expect: () => const [ReviewsState.loading(), ReviewsState.empty()],
    );

    blocTest<ReviewsViewModel, ReviewsState>(
      'a failure is shown as it came',
      setUp: () =>
          when(() => places.getReviews(any()))
              .thenAnswer((_) async => const Failure(NetworkFailure())),
      build: build,
      act: (viewModel) => viewModel.load(),
      expect: () => [
        const ReviewsState.loading(),
        isA<ReviewsFailure>().having(
          (state) => state.failure,
          'failure',
          isA<NetworkFailure>(),
        ),
      ],
    );

    blocTest<ReviewsViewModel, ReviewsState>(
      'changes the chip chosen above the reviews',
      build: build,
      seed: () => ReviewsState.success(reviews: studioReviews),
      act: (viewModel) =>
          viewModel.selectFilter(const ReviewFilter.withPhotos()),
      expect: () => [
        ReviewsState.success(
          reviews: studioReviews,
          filter: const ReviewFilter.withPhotos(),
        ),
      ],
    );

    test('each chip lets through its own reviews', () {
      ReviewsSuccess shown(ReviewFilter filter) =>
          ReviewsState.success(reviews: studioReviews, filter: filter)
              as ReviewsSuccess;

      expect(shown(const ReviewFilter.all()).visible, [
        reviewWithPhoto,
        reviewPlain,
      ]);
      expect(shown(const ReviewFilter.withPhotos()).visible, [reviewWithPhoto]);
      expect(shown(const ReviewFilter.category('Cabelo')).visible, [
        reviewPlain,
      ]);
      expect(shown(const ReviewFilter.category('Massagem')).visible, isEmpty);
    });

    test('a chip is not chosen before the reviews are there', () {
      final viewModel = build()..selectFilter(const ReviewFilter.withPhotos());
      addTearDown(viewModel.close);

      expect(viewModel.state, const ReviewsState.initial());
    });

    test('an answer that comes after the tab closed is dropped', () async {
      final answer = Completer<Result<PlaceReviews>>();
      when(() => places.getReviews(any())).thenAnswer((_) => answer.future);
      final viewModel = build();

      final loading = viewModel.load();
      await viewModel.close();
      answer.complete(Success(studioReviews));
      await loading;

      expect(viewModel.state, const ReviewsState.loading());
    });
  });
}
