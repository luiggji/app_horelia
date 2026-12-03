import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/salon_changes/domain/entities/schedule_change.dart';
import 'package:horelia_negocios/features/services/domain/entities/salon_service.dart';
import 'package:horelia_negocios/features/services/domain/entities/service_draft.dart';
import 'package:horelia_negocios/features/services/domain/repositories/salon_services_repository.dart';
import 'package:horelia_negocios/features/services/domain/use_cases/save_service_with_staff.dart';
import 'package:mocktail/mocktail.dart';

import '../services_fixtures.dart';

class _MockRepository extends Mock implements SalonServicesRepository;

void main() {
  setUpAll(() => registerFallbackValue(const ServiceDraft()));

  group('SalonServices', () {
    test('finds services and their category, and counts what shows', () {
      final services = salon(
        categories: [
          ServiceCategory(
            niche: hair,
            services: [
              service('a'),
              service('b', status: ServiceStatus.paused),
              service('c', staff: const []).copyWarnings(),
              service('d', takenDown: const TakenDown(reason: 'x')),
            ],
          ),
        ],
      );
      expect(services.all, hasLength(4));
      expect(services.isEmpty, isFalse);
      expect(services.visibleCount, 1);
      expect(services.byId('b')?.status, ServiceStatus.paused);
      expect(services.byId('zz'), isNull);
      expect(services.categoryOf('c')?.niche, hair);
      expect(services.categoryOf('zz'), isNull);
    });
  });

  group('ServiceDraft', () {
    test('of a service holds what is saved', () {
      final saved = service(
        's',
        variants: const [ServiceItem(id: 'v', name: 'Curto')],
        staff: const [ana, bia],
      );
      final draft = ServiceDraft.of(saved);
      expect(draft.id, 's');
      expect(draft.isNew, isFalse);
      expect(draft.nicheId, 'n1');
      expect(draft.serviceTypeId, 't1');
      expect(draft.price, const Money.fromCents(7000));
      expect(draft.staffIds, {'st1', 'st2'});
      expect(draft, ServiceDraft.of(saved));
      expect(draft.hashCode, ServiceDraft.of(saved).hashCode);
    });

    test('copyWith changes only what is given, nulls included', () {
      const draft = ServiceDraft(
        nicheId: 'n1',
        serviceTypeId: 't1',
        price: Money.fromCents(100),
        duration: Duration(minutes: 10),
        maintenanceCycleDays: 30,
      );
      final changed = draft.copyWith(serviceTypeId: null, name: 'X');
      expect(changed.serviceTypeId, isNull);
      expect(changed.nicheId, 'n1');
      expect(changed.name, 'X');
      expect(draft.copyWith(price: null).price, isNull);
      expect(draft.copyWith(duration: null).duration, isNull);
      expect(
        draft.copyWith(maintenanceCycleDays: null).maintenanceCycleDays,
        isNull,
      );
      expect(draft.copyWith(), draft);
      expect(draft.isNew, isTrue);
      expect(
        draft.copyWith(variants: const [ServiceItem(name: 'a')]),
        isNot(draft),
      );
      expect(draft.copyWith(staffIds: {'x'}), isNot(draft));
    });

    test('items compare by value', () {
      const item = ServiceItem(id: 'i', name: 'Curto');
      expect(item.copyWith(name: 'Longo').name, 'Longo');
      expect(item.copyWith(), item);
      expect(item.hashCode, const ServiceItem(id: 'i', name: 'Curto').hashCode);
      expect(hair.hashCode, const Niche(id: 'n1', name: 'Cabelo').hashCode);
      expect(
        const ServiceType(id: 't', name: 'E'),
        const ServiceType(id: 't', name: 'E'),
      );
      expect(
        const ServiceType(id: 't', name: 'E').hashCode,
        const ServiceType(id: 't', name: 'E').hashCode,
      );
      expect(const TakenDown(reason: 'r'), const TakenDown(reason: 'r'));
      expect(
        const TakenDown(reason: 'r').hashCode,
        const TakenDown(reason: 'r').hashCode,
      );
      expect(
        ana.hashCode,
        const ServiceStaff(id: 'st1', displayName: 'Ana').hashCode,
      );
    });
  });

  group('SaveServiceWithStaff.priceChange', () {
    const useCase = SaveServiceWithStaff(_NoRepository());

    test('a new service never asks the preview', () {
      expect(
        useCase.priceChange(
          null,
          const ServiceDraft(price: Money.fromCents(1)),
        ),
        isNull,
      );
    });

    test('only the price, only the duration, nothing', () {
      final saved = service('s');
      final draft = ServiceDraft.of(saved);
      expect(useCase.priceChange(saved, draft), isNull);
      expect(useCase.priceChange(saved, draft.copyWith(name: 'Novo')), isNull);
      final price = useCase.priceChange(
        saved,
        draft.copyWith(price: const Money.fromCents(8000)),
      )!;
      expect(price.serviceId, 's');
      expect(price.price, const Money.fromCents(8000));
      expect(price.duration, isNull);
      final duration = useCase.priceChange(
        saved,
        draft.copyWith(duration: const Duration(minutes: 60)),
      )!;
      expect(duration.price, isNull);
      expect(duration.duration, const Duration(minutes: 60));
    });

    test('options and add-ons that changed, never the new ones', () {
      final saved = service(
        's',
        variants: const [
          ServiceItem(
            id: 'v',
            name: 'Curto',
            price: Money.fromCents(100),
            duration: Duration(minutes: 30),
          ),
        ],
        addons: const [
          ServiceItem(id: 'a', name: 'Tonalizante', price: Money.fromCents(50)),
        ],
      );
      final draft = ServiceDraft.of(saved).copyWith(
        variants: [
          saved.variants.first.copyWith(price: const Money.fromCents(200)),
          const ServiceItem(name: 'Novo', price: Money.fromCents(1)),
        ],
        addons: [
          saved.addons.first.copyWith(duration: const Duration(minutes: 5)),
        ],
      );
      final change = useCase.priceChange(saved, draft)!;
      expect(change.variants, [
        const ServiceItemChange(id: 'v', price: Money.fromCents(200)),
      ]);
      expect(change.addons, [
        const ServiceItemChange(id: 'a', duration: Duration(minutes: 5)),
      ]);
    });
  });

  group('SaveServiceWithStaff', () {
    late _MockRepository repository;
    late SaveServiceWithStaff useCase;

    setUp(() {
      repository = _MockRepository();
      useCase = SaveServiceWithStaff(repository);
      when(() => repository.save(any(), any()))
          .thenAnswer((_) async => const Success('new'));
      when(() => repository.setStaff(any(), any()))
          .thenAnswer((_) async => const Success(null));
    });

    test('a new service: saved first, then who does it', () async {
      final result = await useCase(
        'e',
        const ServiceDraft(name: 'X', staffIds: {'st1'}),
      );
      expect(result.valueOrNull?.id, 'new');
      expect(result.valueOrNull?.staffFailure, isNull);
      verifyInOrder([
        () => repository.save('e', any()),
        () => repository.setStaff('new', ['st1']),
      ]);
    });

    test('a new service without anyone marked skips "quem faz"', () async {
      await useCase('e', const ServiceDraft(name: 'X'));
      verifyNever(() => repository.setStaff(any(), any()));
    });

    test('the same people: "quem faz" is not sent again', () async {
      final saved = service('s');
      await useCase('e', ServiceDraft.of(saved), saved: saved);
      verifyNever(() => repository.setStaff(any(), any()));
    });

    test('the service refused: nothing else is sent', () async {
      when(() => repository.save(any(), any())).thenAnswer(
        (_) async => const Failure(
          ConflictFailure(code: ConflictCodes.serviceNameTaken),
        ),
      );
      final result = await useCase('e', const ServiceDraft(staffIds: {'st1'}));
      expect(
        result.failureOrNull,
        const ConflictFailure(code: ConflictCodes.serviceNameTaken),
      );
      verifyNever(() => repository.setStaff(any(), any()));
    });

    test('"quem faz" refused: the id stays with the failure', () async {
      when(() => repository.setStaff(any(), any())).thenAnswer(
        (_) async => const Failure(
          ConflictFailure(code: ConflictCodes.staffMemberInactive),
        ),
      );
      final saved = service('s');
      final result = await useCase(
        'e',
        ServiceDraft.of(saved).copyWith(staffIds: {'st2'}),
        saved: saved,
      );
      expect(result.valueOrNull?.id, 'new');
      expect(
        result.valueOrNull?.staffFailure,
        const ConflictFailure(code: ConflictCodes.staffMemberInactive),
      );
    });
  });
}

extension on SalonService {
  SalonService copyWarnings() => SalonService(
    id: id,
    name: name,
    nicheId: nicheId,
    staff: staff,
    warnings: const {ServiceWarning.noStaff},
  );
}

class _NoRepository implements SalonServicesRepository {
  const _NoRepository();

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}
