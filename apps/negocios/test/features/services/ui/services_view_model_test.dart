import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/services/domain/entities/salon_service.dart';
import 'package:horelia_negocios/features/services/domain/repositories/salon_services_repository.dart';
import 'package:horelia_negocios/features/services/ui/view_models/services_state.dart';
import 'package:horelia_negocios/features/services/ui/view_models/services_view_model.dart';
import 'package:mocktail/mocktail.dart';

import '../services_fixtures.dart';

class _MockRepository extends Mock implements SalonServicesRepository;

void main() {
  late _MockRepository repository;
  final services = salon();

  setUp(() {
    repository = _MockRepository();
    when(() => repository.load('e')).thenAnswer((_) async => Success(services));
  });

  ServicesViewModel build() =>
      ServicesViewModel(repository, establishmentId: 'e');

  blocTest<ServicesViewModel, ServicesState>(
    'loads the services',
    build: build,
    act: (viewModel) => viewModel.load(),
    expect: () => [
      const ServicesState.loading(),
      ServicesState.success(services),
    ],
  );

  final empty = salon(categories: const []);

  blocTest<ServicesViewModel, ServicesState>(
    'a salon without services is empty',
    setUp: () =>
        when(() => repository.load('e'))
            .thenAnswer((_) async => Success(empty)),
    build: build,
    act: (viewModel) => viewModel.load(),
    expect: () => [const ServicesState.loading(), ServicesState.empty(empty)],
  );

  blocTest<ServicesViewModel, ServicesState>(
    'offline told apart, and retry',
    setUp: () =>
        when(() => repository.load('e'))
            .thenAnswer((_) async => const Failure(NetworkFailure())),
    build: build,
    act: (viewModel) async {
      await viewModel.load();
      expect((viewModel.state as ServicesFailure).offline, isTrue);
      when(() => repository.load('e'))
          .thenAnswer((_) async => const Failure(ServerFailure()));
      await viewModel.retry();
      expect((viewModel.state as ServicesFailure).offline, isFalse);
    },
    expect: () => [
      const ServicesState.loading(),
      const ServicesState.failure(NetworkFailure()),
      const ServicesState.loading(),
      const ServicesState.failure(ServerFailure()),
    ],
  );

  blocTest<ServicesViewModel, ServicesState>(
    'pausing locks, then reads the list again',
    setUp: () =>
        when(() => repository.setStatus('s1', ServiceStatus.paused))
            .thenAnswer((_) async => const Success(null)),
    build: build,
    seed: () => ServicesState.success(services),
    act: (viewModel) async {
      final pausing = viewModel.pause('s1');
      expect(viewModel.busy, isTrue);
      // One action at a time.
      expect((await viewModel.delete('s2')).isFailure, isTrue);
      expect((await pausing).isSuccess, isTrue);
    },
    expect: () => [
      ServicesState.success(services, busyId: 's1'),
      ServicesState.success(services),
    ],
    verify: (_) => verifyNever(() => repository.delete(any())),
  );

  blocTest<ServicesViewModel, ServicesState>(
    'a refused action keeps the list with the reason',
    setUp: () => when(() => repository.delete('s1')).thenAnswer(
      (_) async =>
          const Failure(ConflictFailure(code: ConflictCodes.serviceDeleted)),
    ),
    build: build,
    seed: () => ServicesState.success(services),
    act: (viewModel) => viewModel.delete('s1'),
    expect: () => [
      ServicesState.success(services, busyId: 's1'),
      ServicesState.success(
        services,
        failure: const ConflictFailure(code: ConflictCodes.serviceDeleted),
      ),
    ],
  );

  blocTest<ServicesViewModel, ServicesState>(
    'reactivating a service taken down is refused (FR-015)',
    setUp: () => when(() => repository.setStatus('s1', ServiceStatus.active))
        .thenAnswer(
          (_) async =>
              const Failure(ConflictFailure(code: ConflictCodes.takenDown)),
        ),
    build: build,
    seed: () => ServicesState.success(services),
    act: (viewModel) => viewModel.reactivate('s1'),
    verify: (viewModel) => expect(
      (viewModel.state as ServicesSuccess).failure,
      const ConflictFailure(code: ConflictCodes.takenDown),
    ),
  );

  blocTest<ServicesViewModel, ServicesState>(
    'reading again after an action fails keeps what is on screen',
    setUp: () {
      when(() => repository.setStatus('s1', ServiceStatus.paused))
          .thenAnswer((_) async => const Success(null));
      when(() => repository.load('e'))
          .thenAnswer((_) async => const Failure(NetworkFailure()));
    },
    build: build,
    seed: () => ServicesState.success(services),
    act: (viewModel) => viewModel.pause('s1'),
    expect: () => [
      ServicesState.success(services, busyId: 's1'),
      ServicesState.success(services, failure: const NetworkFailure()),
    ],
  );

  blocTest<ServicesViewModel, ServicesState>(
    'moves a service up and tells where it went',
    setUp: () =>
        when(() => repository.reorder('e', 'n1', ['s2', 's1', 's3']))
            .thenAnswer((_) async => const Success(null)),
    build: build,
    seed: () => ServicesState.success(services),
    act: (viewModel) => viewModel.move('s2', -1),
    expect: () => [
      ServicesState.success(services, busyId: 's2'),
      ServicesState.success(
        services,
        moved: (name: 'Corte', position: 1, category: 'Cabelo'),
      ),
    ],
  );

  blocTest<ServicesViewModel, ServicesState>(
    'moving past the ends or an unknown service does nothing',
    build: build,
    seed: () => ServicesState.success(services),
    act: (viewModel) async {
      await viewModel.move('s1', -1);
      await viewModel.move('s3', 1);
      await viewModel.move('zz', 1);
      await viewModel.moveCategory('n1', -1);
      await viewModel.moveCategory('zz', 1);
    },
    expect: () => const <ServicesState>[],
  );

  blocTest<ServicesViewModel, ServicesState>(
    'a refused order reads the list again with the reason',
    setUp: () => when(() => repository.reorder(any(), any(), any())).thenAnswer(
      (_) async =>
          const Failure(ConflictFailure(code: ConflictCodes.invalidOrder)),
    ),
    build: build,
    seed: () => ServicesState.success(services),
    act: (viewModel) => viewModel.move('s1', 1),
    expect: () => [
      ServicesState.success(services, busyId: 's1'),
      ServicesState.success(
        services,
        failure: const ConflictFailure(code: ConflictCodes.invalidOrder),
      ),
    ],
  );

  blocTest<ServicesViewModel, ServicesState>(
    'moves a category down',
    setUp: () =>
        when(() => repository.reorderCategories('e', ['n2', 'n1']))
            .thenAnswer((_) async => const Success(null)),
    build: build,
    seed: () => ServicesState.success(services),
    act: (viewModel) => viewModel.moveCategory('n1', 1),
    expect: () => [
      ServicesState.success(services, busyId: 'n1'),
      ServicesState.success(services),
    ],
  );

  blocTest<ServicesViewModel, ServicesState>(
    'nothing to act on while loading',
    build: build,
    act: (viewModel) async {
      expect((await viewModel.pause('s1')).isFailure, isTrue);
      await viewModel.move('s1', 1);
      await viewModel.moveCategory('n1', 1);
      expect(viewModel.busy, isFalse);
    },
    expect: () => const <ServicesState>[],
  );
}
