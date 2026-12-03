import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/services/domain/entities/salon_service.dart';
import 'package:horelia_negocios/features/services/domain/entities/service_draft.dart';
import 'package:horelia_negocios/features/services/domain/repositories/salon_services_repository.dart';
import 'package:horelia_negocios/features/services/domain/use_cases/save_service_with_staff.dart';
import 'package:horelia_negocios/features/services/ui/view_models/service_form_state.dart';
import 'package:horelia_negocios/features/services/ui/view_models/service_form_view_model.dart';
import 'package:mocktail/mocktail.dart';

import '../services_fixtures.dart';

class _MockRepository extends Mock implements SalonServicesRepository;

const _types = [ServiceType(id: 't1', name: 'Escova')];
const _nailTypes = [ServiceType(id: 't9', name: 'Manicure')];
const _inactive = ServiceStaff(
  id: 'st3',
  displayName: 'Juliana',
  active: false,
);

void main() {
  late _MockRepository repository;
  final services = salon();

  setUpAll(() {
    registerFallbackValue(const ServiceDraft());
    registerFallbackValue(ServiceStatus.active);
  });

  setUp(() {
    repository = _MockRepository();
    when(() => repository.load('e')).thenAnswer((_) async => Success(services));
    when(() => repository.loadService('e', 's1'))
        .thenAnswer((_) async => Success(services));
    when(() => repository.niches())
        .thenAnswer((_) async => const Success([hair, nails]));
    when(() => repository.team('e'))
        .thenAnswer((_) async => const Success([ana, bia, _inactive]));
    when(() => repository.serviceTypes('n1'))
        .thenAnswer((_) async => const Success(_types));
    when(() => repository.serviceTypes('n2'))
        .thenAnswer((_) async => const Success(_nailTypes));
    when(() => repository.save(any(), any()))
        .thenAnswer((_) async => const Success('s1'));
    when(() => repository.setStaff(any(), any()))
        .thenAnswer((_) async => const Success(null));
  });

  ServiceFormViewModel build({String? serviceId = 's1'}) =>
      ServiceFormViewModel(
        repository,
        SaveServiceWithStaff(repository),
        establishmentId: 'e',
        serviceId: serviceId,
      );

  Future<ServiceFormViewModel> opened({String? serviceId = 's1'}) async {
    final viewModel = build(serviceId: serviceId);
    await viewModel.open();
    return viewModel;
  }

  test('opens a saved service with its kinds and the active team', () async {
    final viewModel = await opened();
    final form = viewModel.form!;
    expect(form.saved?.id, 's1');
    expect(form.draft, ServiceDraft.of(services.byId('s1')!));
    expect(form.types, _types);
    expect(form.team, [ana, bia]);
    expect(form.dirty, isFalse);
    expect(form.isNew, isFalse);
    expect(form.canEdit, isTrue);
    expect(viewModel.dirty, isFalse);
    expect(viewModel.priceChange, isNull);
  });

  test('opens a new service empty', () async {
    final viewModel = await opened(serviceId: null);
    expect(viewModel.form!.isNew, isTrue);
    expect(viewModel.form!.types, isEmpty);
    verify(() => repository.load('e')).called(1);
  });

  blocTest<ServiceFormViewModel, ServiceFormState>(
    'a new service without can_edit goes back to the list',
    setUp: () =>
        when(() => repository.load('e'))
            .thenAnswer((_) async => Success(salon(canEdit: false))),
    build: () => build(serviceId: null),
    act: (viewModel) => viewModel.open(),
    expect: () => const [
      ServiceFormState.loading(),
      ServiceFormState.notAllowed(),
    ],
  );

  blocTest<ServiceFormViewModel, ServiceFormState>(
    'a service deleted or of another salon is not found; retry',
    setUp: () =>
        when(() => repository.loadService('e', 's1'))
            .thenAnswer((_) async => const Failure(NotFoundFailure())),
    build: build,
    act: (viewModel) => viewModel.retry(),
    expect: () => const [
      ServiceFormState.loading(),
      ServiceFormState.failure(NotFoundFailure()),
    ],
  );

  test('a read-only form does not change', () async {
    when(() => repository.loadService('e', 's1'))
        .thenAnswer((_) async => Success(salon(canEdit: false)));
    final viewModel = await opened();
    final before = viewModel.state;
    viewModel.setName('Outro');
    expect(viewModel.state, before);
    await viewModel.setNiche('n2');
    expect(viewModel.state, before);
    expect((await viewModel.commit()).isFailure, isTrue);
  });

  test('each field changes the draft and dirties the form', () async {
    final viewModel = await opened();
    viewModel
      ..setName('Escova nova')
      ..setType('t1')
      ..setPrice(const Money.fromCents(8000))
      ..setDuration(const Duration(minutes: 60))
      ..setOptionsTitle('Comprimento')
      ..setDescription('Descrição')
      ..setPreparationNote('Antes')
      ..setBuffer(const Duration(minutes: 10))
      ..setMaintenanceCycle(30)
      ..addVariant()
      ..updateVariant(0, const ServiceItem(name: 'Curto'))
      ..addVariant()
      ..removeVariant(1)
      ..addAddon()
      ..updateAddon(0, const ServiceItem(name: 'Óleo'))
      ..addAddon()
      ..removeAddon(1)
      ..toggleStaff('st2')
      ..toggleStaff('st1');
    final draft = viewModel.form!.draft;
    expect(draft.name, 'Escova nova');
    expect(draft.price, const Money.fromCents(8000));
    expect(draft.duration, const Duration(minutes: 60));
    expect(draft.optionsTitle, 'Comprimento');
    expect(draft.description, 'Descrição');
    expect(draft.preparationNote, 'Antes');
    expect(draft.buffer, const Duration(minutes: 10));
    expect(draft.maintenanceCycleDays, 30);
    expect(draft.variants, [const ServiceItem(name: 'Curto')]);
    expect(draft.addons, [const ServiceItem(name: 'Óleo')]);
    expect(draft.staffIds, {'st2'});
    expect(viewModel.dirty, isTrue);
    viewModel.setPriceMode(PriceMode.onEvaluation);
    expect(viewModel.form!.draft.price, isNull);
    viewModel.discard();
    expect(viewModel.dirty, isFalse);
  });

  test('changing the niche clears the kind and reads the new kinds', () async {
    final viewModel = await opened();
    final typesCompleter = Completer<Result<List<ServiceType>>>();
    when(() => repository.serviceTypes('n2'))
        .thenAnswer((_) => typesCompleter.future);
    final changing = viewModel.setNiche('n2');
    expect(viewModel.form!.draft.serviceTypeId, isNull);
    expect(viewModel.form!.typesLoading, isTrue);
    expect(viewModel.form!.types, isEmpty);
    typesCompleter.complete(const Success(_nailTypes));
    await changing;
    expect(viewModel.form!.types, _nailTypes);
    expect(viewModel.form!.typesLoading, isFalse);
    // The same niche again does nothing.
    await viewModel.setNiche('n2');
    verify(() => repository.serviceTypes('n2')).called(1);
  });

  test('a late answer of the niche before is dropped (rule 14)', () async {
    final viewModel = await opened();
    final slow = Completer<Result<List<ServiceType>>>();
    when(() => repository.serviceTypes('n2')).thenAnswer((_) => slow.future);
    final first = viewModel.setNiche('n2');
    await viewModel.setNiche('n1');
    slow.complete(const Success(_nailTypes));
    await first;
    expect(viewModel.form!.draft.nicheId, 'n1');
    expect(viewModel.form!.types, _types);
  });

  test('a price change asks the preview first', () async {
    final viewModel = await opened();
    viewModel.setPrice(const Money.fromCents(9000));
    expect(viewModel.priceChange?.price, const Money.fromCents(9000));
  });

  blocTest<ServiceFormViewModel, ServiceFormState>(
    'saving locks and a double tap saves once',
    build: build,
    act: (viewModel) async {
      await viewModel.open();
      viewModel.setName('Escova nova');
      final saving = viewModel.commit();
      expect(viewModel.busy, isTrue);
      expect((await viewModel.commit()).isFailure, isTrue);
      expect((await saving).isSuccess, isTrue);
    },
    skip: 3,
    expect: () => [
      isA<ServiceFormSaving>(),
      const ServiceFormState.saved(serviceId: 's1', created: false),
    ],
    verify: (_) => verify(() => repository.save('e', any())).called(1),
  );

  blocTest<ServiceFormViewModel, ServiceFormState>(
    'a new service is created with who does it',
    build: () => build(serviceId: null),
    act: (viewModel) async {
      await viewModel.open();
      viewModel
        ..setName('Nova')
        ..toggleStaff('st1');
      await viewModel.commit();
    },
    verify: (viewModel) {
      expect(
        viewModel.state,
        const ServiceFormState.saved(serviceId: 's1', created: true),
      );
      verify(() => repository.setStaff('s1', ['st1'])).called(1);
    },
  );

  for (final (code, detail, field) in [
    (ConflictCodes.serviceNameTaken, null, ServiceField.name),
    (ConflictCodes.priceRequired, null, ServiceField.price),
    (ConflictCodes.invalidDuration, null, ServiceField.duration),
    (ConflictCodes.variantsTooFew, null, ServiceField.variants),
    (ConflictCodes.addonsNotAllowed, null, ServiceField.addons),
    (ConflictCodes.serviceTypeInactive, null, ServiceField.type),
    (ConflictCodes.invalidBuffer, null, ServiceField.buffer),
    (
      ConflictCodes.invalidMaintenanceCycle,
      null,
      ServiceField.maintenanceCycle,
    ),
    (ConflictCodes.vetoedTerm, 'name', ServiceField.name),
    (ConflictCodes.vetoedTerm, 'description', ServiceField.description),
    (
      ConflictCodes.textTooLong,
      'preparation_note',
      ServiceField.preparationNote,
    ),
    (ConflictCodes.textTooLong, 'options_title', ServiceField.optionsTitle),
    (ConflictCodes.textTooLong, 'variants', ServiceField.variants),
    (ConflictCodes.textTooLong, 'addons', ServiceField.addons),
  ]) {
    test('$code ($detail) points at ${field.name}, the form intact', () async {
      when(() => repository.save(any(), any())).thenAnswer(
        (_) async => Failure(ConflictFailure(code: code, detail: detail)),
      );
      final viewModel = await opened();
      viewModel.setName('Digitado');
      expect((await viewModel.commit()).isFailure, isTrue);
      final state = viewModel.state as ServiceFormEditing;
      expect(state.errors, {field: code});
      expect(state.failure, isNull);
      expect(state.form.draft.name, 'Digitado');
      // Typing in the field clears its error.
      switch (field) {
        case ServiceField.name:
          viewModel.setName('x');
        case _:
          return;
      }
      expect((viewModel.state as ServiceFormEditing).errors, isEmpty);
    });
  }

  test('a refusal without a field shows as a notice', () async {
    when(() => repository.save(any(), any()))
        .thenAnswer((_) async => const Failure(NetworkFailure()));
    final viewModel = await opened();
    await viewModel.commit();
    final state = viewModel.state as ServiceFormEditing;
    expect(state.errors, isEmpty);
    expect(state.failure, const NetworkFailure());
    expect(
      ServiceFormViewModel.fieldOf(
        const ConflictFailure(code: ConflictCodes.vetoedTerm, detail: 'x'),
      ),
      isNull,
    );
  });

  test('"quem faz" refused keeps the id: trying again updates', () async {
    when(() => repository.save(any(), any()))
        .thenAnswer((_) async => const Success('created'));
    when(() => repository.setStaff(any(), any())).thenAnswer(
      (_) async => const Failure(
        ConflictFailure(code: ConflictCodes.staffMemberInactive),
      ),
    );
    final viewModel = await opened(serviceId: null);
    viewModel
      ..setName('Nova')
      ..toggleStaff('st1');
    await viewModel.commit();
    final state = viewModel.state as ServiceFormEditing;
    expect(state.errors, {
      ServiceField.staff: ConflictCodes.staffMemberInactive,
    });
    expect(state.form.draft.id, 'created');
  });

  group('status', () {
    setUp(() {
      when(() => repository.setStatus(any(), any()))
          .thenAnswer((_) async => const Success(null));
      when(() => repository.delete(any()))
          .thenAnswer((_) async => const Success(null));
    });

    test('pause and reactivate update the status on screen', () async {
      final viewModel = await opened();
      expect((await viewModel.pause()).isSuccess, isTrue);
      expect(viewModel.form!.saved!.status, ServiceStatus.paused);
      expect((await viewModel.reactivate()).isSuccess, isTrue);
      expect(viewModel.form!.saved!.status, ServiceStatus.active);
    });

    test('delete leaves the form', () async {
      final viewModel = await opened();
      expect((await viewModel.delete()).isSuccess, isTrue);
      expect(viewModel.state, const ServiceFormState.deleted());
    });

    test('a refusal keeps the form with the reason', () async {
      when(() => repository.setStatus(any(), any())).thenAnswer(
        (_) async =>
            const Failure(ConflictFailure(code: ConflictCodes.takenDown)),
      );
      final viewModel = await opened();
      await viewModel.reactivate();
      expect(
        (viewModel.state as ServiceFormEditing).failure,
        const ConflictFailure(code: ConflictCodes.takenDown),
      );
    });

    test('a new service has no status to change', () async {
      final viewModel = await opened(serviceId: null);
      expect((await viewModel.pause()).isFailure, isTrue);
    });
  });

  test('closing while it opens drops the answer', () async {
    final slow = Completer<Result<SalonServices>>();
    when(() => repository.loadService('e', 's1'))
        .thenAnswer((_) => slow.future);
    final viewModel = build();
    final opening = viewModel.open();
    await viewModel.close();
    slow.complete(Success(services));
    await opening;
    expect(viewModel.state, const ServiceFormState.loading());
  });
}
