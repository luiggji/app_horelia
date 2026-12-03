import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/place.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/professional.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/service.dart';
import 'package:horelia_cliente/features/establishment/domain/repositories/place_repository.dart';
import 'package:horelia_cliente/features/establishment/ui/view_models/professional_state.dart';
import 'package:horelia_cliente/features/establishment/ui/view_models/professional_view_model.dart';
import 'package:horelia_cliente/features/establishment/ui/view_models/service_detail_state.dart';
import 'package:horelia_cliente/features/establishment/ui/view_models/service_detail_view_model.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/flow_c_fixtures.dart';

class _MockPlaceRepository extends Mock implements PlaceRepository;

/// The ViewModels of one service (CLI-21) and of one professional (CLI-23).
void main() {
  late _MockPlaceRepository places;

  setUp(() => places = _MockPlaceRepository());

  group('ServiceDetailViewModel', () {
    setUp(
      () =>
          when(() => places.getService('progressiva'))
              .thenAnswer((_) async => const Success(progressiva)),
    );

    ServiceDetailViewModel build({ServiceChoice? chosen}) =>
        ServiceDetailViewModel(
          places,
          serviceId: 'progressiva',
          chosen: chosen,
        );

    ServiceDetailViewModel atPlace(String slug) =>
        ServiceDetailViewModel(places, serviceId: 'progressiva', slug: slug);

    const untouched = ServiceChoice(service: progressiva);

    blocTest<ServiceDetailViewModel, ServiceDetailState>(
      'reads the service, with nothing chosen yet',
      build: build,
      act: (viewModel) => viewModel.load(),
      expect: () => const [
        ServiceDetailState.loading(),
        ServiceDetailState.success(choice: untouched),
      ],
    );

    blocTest<ServiceDetailViewModel, ServiceDetailState>(
      'opens as the service is in the booking, when it is there',
      build: () => build(
        chosen: const ServiceChoice(
          service: progressiva,
          optionId: 'medio',
          addOnIds: ['hidratacao'],
        ),
      ),
      act: (viewModel) => viewModel.load(),
      expect: () => const [
        ServiceDetailState.loading(),
        ServiceDetailState.success(
          choice: ServiceChoice(
            service: progressiva,
            optionId: 'medio',
            addOnIds: ['hidratacao'],
          ),
          alreadyChosen: true,
        ),
      ],
    );

    blocTest<ServiceDetailViewModel, ServiceDetailState>(
      'the choice of another service is not taken',
      build: () => build(chosen: const ServiceChoice(service: escova)),
      act: (viewModel) => viewModel.load(),
      expect: () => const [
        ServiceDetailState.loading(),
        ServiceDetailState.success(choice: untouched),
      ],
    );

    blocTest<ServiceDetailViewModel, ServiceDetailState>(
      'a service that does not exist is a failure',
      setUp: () =>
          when(() => places.getService(any()))
              .thenAnswer((_) async => const Failure(NotFoundFailure())),
      build: build,
      act: (viewModel) => viewModel.load(),
      expect: () => [
        const ServiceDetailState.loading(),
        isA<ServiceDetailFailure>().having(
          (state) => state.failure,
          'failure',
          isA<NotFoundFailure>(),
        ),
      ],
    );

    blocTest<ServiceDetailViewModel, ServiceDetailState>(
      'at the address of its own place it opens',
      setUp: () =>
          when(() => places.getPlace('studio-bela-flor'))
              .thenAnswer((_) async => Success(belaFlor)),
      build: () => atPlace('studio-bela-flor'),
      act: (viewModel) => viewModel.load(),
      expect: () => const [
        ServiceDetailState.loading(),
        ServiceDetailState.success(choice: untouched),
      ],
    );

    blocTest<ServiceDetailViewModel, ServiceDetailState>(
      'at the address of another place it does not exist there (rule 15)',
      setUp: () => when(() => places.getPlace('espaco-dalia')).thenAnswer(
        (_) async =>
            Success(belaFlor.copyWith(id: 'dalia', slug: 'espaco-dalia')),
      ),
      build: () => atPlace('espaco-dalia'),
      act: (viewModel) => viewModel.load(),
      expect: () => [
        const ServiceDetailState.loading(),
        isA<ServiceDetailFailure>().having(
          (state) => state.failure,
          'failure',
          isA<NotFoundFailure>(),
        ),
      ],
    );

    blocTest<ServiceDetailViewModel, ServiceDetailState>(
      'a place that cannot be read is the failure it gave',
      setUp: () =>
          when(() => places.getPlace('studio-bela-flor'))
              .thenAnswer((_) async => const Failure(NetworkFailure())),
      build: () => atPlace('studio-bela-flor'),
      act: (viewModel) => viewModel.load(),
      expect: () => [
        const ServiceDetailState.loading(),
        isA<ServiceDetailFailure>().having(
          (state) => state.failure,
          'failure',
          isA<NetworkFailure>(),
        ),
      ],
    );

    blocTest<ServiceDetailViewModel, ServiceDetailState>(
      'chooses one option at a time; extras go in and out',
      build: build,
      seed: () => const ServiceDetailState.success(choice: untouched),
      act: (viewModel) => viewModel
        ..selectOption('curto')
        ..selectOption('medio')
        ..toggleAddOn('hidratacao')
        ..toggleAddOn('hidratacao'),
      expect: () => const [
        ServiceDetailState.success(
          choice: ServiceChoice(service: progressiva, optionId: 'curto'),
        ),
        ServiceDetailState.success(
          choice: ServiceChoice(service: progressiva, optionId: 'medio'),
        ),
        ServiceDetailState.success(
          choice: ServiceChoice(
            service: progressiva,
            optionId: 'medio',
            addOnIds: ['hidratacao'],
          ),
        ),
        ServiceDetailState.success(
          choice: ServiceChoice(service: progressiva, optionId: 'medio'),
        ),
      ],
    );

    test('nothing is chosen before the service is there', () {
      final viewModel = build()
        ..selectOption('curto')
        ..toggleAddOn('hidratacao');
      addTearDown(viewModel.close);

      expect(viewModel.state, const ServiceDetailState.initial());
    });

    test('an answer that comes after the screen closed is dropped', () async {
      final answer = Completer<Result<Service>>();
      when(() => places.getService(any())).thenAnswer((_) => answer.future);
      final viewModel = build();

      final loading = viewModel.load();
      await viewModel.close();
      answer.complete(const Success(progressiva));
      await loading;

      expect(viewModel.state, const ServiceDetailState.loading());
    });
  });

  group('ProfessionalViewModel', () {
    setUp(() {
      when(() => places.getPlace('studio-bela-flor'))
          .thenAnswer((_) async => Success(belaFlor));
      when(() => places.getProfessional('ana'))
          .thenAnswer((_) async => Success(anaPaula));
      when(() => places.getServices('studio'))
          .thenAnswer((_) async => const Success(studioServices));
    });

    ProfessionalViewModel build() => ProfessionalViewModel(
      places,
      slug: 'studio-bela-flor',
      professionalId: 'ana',
    );

    blocTest<ProfessionalViewModel, ProfessionalState>(
      'reads her, the place she attends at and its services',
      build: build,
      act: (viewModel) => viewModel.load(),
      expect: () => [
        const ProfessionalState.loading(),
        ProfessionalState.success(
          place: belaFlor,
          professional: anaPaula,
          services: studioServices,
        ),
      ],
    );

    blocTest<ProfessionalViewModel, ProfessionalState>(
      'a place that does not open is a failure, and she is not asked for',
      setUp: () =>
          when(() => places.getPlace(any()))
              .thenAnswer((_) async => const Failure(NetworkFailure())),
      build: build,
      act: (viewModel) => viewModel.load(),
      expect: () => [
        const ProfessionalState.loading(),
        isA<ProfessionalFailure>().having(
          (state) => state.failure,
          'failure',
          isA<NetworkFailure>(),
        ),
      ],
      verify: (_) => verifyNever(() => places.getProfessional(any())),
    );

    blocTest<ProfessionalViewModel, ProfessionalState>(
      'someone who does not exist is a failure',
      setUp: () =>
          when(() => places.getProfessional(any()))
              .thenAnswer((_) async => const Failure(NotFoundFailure())),
      build: build,
      act: (viewModel) => viewModel.load(),
      expect: () => [
        const ProfessionalState.loading(),
        isA<ProfessionalFailure>().having(
          (state) => state.failure,
          'failure',
          isA<NotFoundFailure>(),
        ),
      ],
    );

    blocTest<ProfessionalViewModel, ProfessionalState>(
      'someone of another place is not found under this one',
      setUp: () => when(
        () => places.getProfessional(any()),
      ).thenAnswer((_) async => Success(anaPaula.copyWith(placeId: 'outro'))),
      build: build,
      act: (viewModel) => viewModel.load(),
      expect: () => [
        const ProfessionalState.loading(),
        isA<ProfessionalFailure>().having(
          (state) => state.failure,
          'failure',
          isA<NotFoundFailure>(),
        ),
      ],
    );

    blocTest<ProfessionalViewModel, ProfessionalState>(
      'without the services she still shows, only without the shortcuts',
      setUp: () =>
          when(() => places.getServices(any()))
              .thenAnswer((_) async => const Failure(ServerFailure())),
      build: build,
      act: (viewModel) => viewModel.load(),
      expect: () => [
        const ProfessionalState.loading(),
        ProfessionalState.success(place: belaFlor, professional: anaPaula),
      ],
    );

    test('tells the service each photo shows, when the place has it', () {
      final state = ProfessionalState.success(
        place: belaFlor,
        professional: anaPaula,
        services: studioServices,
      ) as ProfessionalSuccess;

      expect(state.serviceOf(penteado), escova);
      expect(state.serviceOf(mechas), isNull);
      expect(state.serviceOf(penteado.copyWith(serviceId: 'que-saiu')), isNull);
    });

    test('an answer that comes after the screen closed is dropped', () async {
      final place = Completer<Result<Place>>();
      when(() => places.getPlace(any())).thenAnswer((_) => place.future);
      final first = build();
      final opening = first.load();
      await first.close();
      place.complete(const Failure(ServerFailure()));
      await opening;
      expect(first.state, const ProfessionalState.loading());

      final who = Completer<Result<Professional>>();
      when(() => places.getPlace(any()))
          .thenAnswer((_) async => Success(belaFlor));
      when(() => places.getProfessional(any())).thenAnswer((_) => who.future);
      final second = build();
      final loading = second.load();
      await Future<void>.delayed(Duration.zero);
      await second.close();
      who.complete(Success(anaPaula));
      await loading;
      expect(second.state, const ProfessionalState.loading());
    });

    test('closing right after the place answers stops there', () async {
      final viewModel = build();
      when(() => places.getPlace(any())).thenAnswer((_) async {
        await viewModel.close();
        return Success(belaFlor);
      });

      await viewModel.load();

      expect(viewModel.state, const ProfessionalState.loading());
      verifyNever(() => places.getProfessional(any()));
    });
  });
}
