import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/demo/demo_ids.dart';
import 'package:horelia_negocios/features/access/domain/entities/membership.dart';
import 'package:horelia_negocios/features/services/data/mappers/salon_services_mapper.dart';
import 'package:horelia_negocios/features/services/data/models/salon_services_dto.dart';
import 'package:horelia_negocios/features/services/data/repositories/supabase_salon_services_repository.dart';
import 'package:horelia_negocios/features/services/data/services/demo_salon_services_service.dart';
import 'package:horelia_negocios/features/services/data/services/salon_services_service.dart';
import 'package:horelia_negocios/features/services/domain/entities/salon_service.dart';
import 'package:horelia_negocios/features/services/domain/entities/service_draft.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../services_fixtures.dart';

class _MockService extends Mock implements SalonServicesService;

void main() {
  group('SalonServicesMapper', () {
    test('reads the answer of the contract', () {
      final services = SalonServicesMapper.services(
        SalonServicesDto.fromJson(salonServicesAnswer),
      );
      expect(services.canEdit, isTrue);
      expect(services.status, EstablishmentStatus.approved);
      expect(services.zone, EstablishmentTimeZone.saoPaulo);
      expect(services.categories, hasLength(1));
      final [escova, progressiva, coloracao] = services.all;
      expect(escova.name, 'Escova modelada');
      expect(escova.serviceType, const ServiceType(id: 't1', name: 'Escova'));
      expect(escova.price, const Money.fromCents(7000));
      expect(escova.duration, const Duration(minutes: 50));
      expect(escova.hasPhoto, isTrue);
      expect(escova.staff.single.displayName, 'Ana');
      expect(escova.warnings, {ServiceWarning.noSchedule});
      expect(escova.visibleToClient, isTrue);
      expect(progressiva.status, ServiceStatus.paused);
      expect(progressiva.takenDown?.reason, 'motivo longo');
      expect(progressiva.takenDown?.at, DateTime.utc(2026, 11, 30, 15));
      expect(progressiva.priceMode, PriceMode.onEvaluation);
      expect(progressiva.price, isNull);
      expect(progressiva.warnings, {ServiceWarning.noStaff});
      expect(progressiva.visibleToClient, isFalse);
      expect(coloracao.priceMode, PriceMode.from);
      expect(coloracao.price, const Money.fromCents(18000));
      expect(coloracao.description, 'Cor');
      expect(coloracao.preparationNote, 'Cabelo seco');
      expect(coloracao.optionsTitle, 'Comprimento');
      expect(coloracao.buffer, const Duration(minutes: 10));
      expect(coloracao.maintenanceCycleDays, 45);
      expect(coloracao.variants.single.name, 'Curto');
      expect(coloracao.addons.single.price, const Money.fromCents(4000));
    });

    test('an odd answer reads as no services, in São Paulo time', () {
      final services = SalonServicesMapper.services(
        SalonServicesDto.fromJson({
          'establishment': {'timezone': 'Nowhere/City', 'status': 'x'},
        }),
      );
      expect(services.isEmpty, isTrue);
      expect(services.canEdit, isFalse);
      expect(services.status, isNull);
      expect(services.zone, EstablishmentTimeZone.saoPaulo);
    });

    test('every situation of the salon', () {
      for (final (code, status) in [
        ('draft', EstablishmentStatus.draft),
        ('pending_review', EstablishmentStatus.pendingReview),
        ('suspended', EstablishmentStatus.suspended),
        ('closed', EstablishmentStatus.closed),
      ]) {
        expect(
          SalonServicesMapper.services(
            SalonServicesDto.fromJson({
              'establishment': {'status': code},
            }),
          ).status,
          status,
        );
      }
    });

    test('the draft goes as save_service takes it', () {
      expect(
        SalonServicesMapper.draft(
          const ServiceDraft(
            id: 's',
            serviceTypeId: 't',
            name: ' Escova ',
            price: Money.fromCents(7000),
            duration: Duration(minutes: 50),
            description: '  ',
            preparationNote: 'Cabelo seco',
            buffer: Duration(minutes: 10),
            maintenanceCycleDays: 30,
            addons: [
              ServiceItem(
                name: 'Tonalizante',
                price: Money.fromCents(500),
                duration: Duration(minutes: 20),
              ),
            ],
          ),
        ),
        {
          'id': 's',
          'service_type_id': 't',
          'name': 'Escova',
          'description': null,
          'preparation_note': 'Cabelo seco',
          'price_mode': 'fixed',
          'price_cents': 7000,
          'duration_minutes': 50,
          'options_title': null,
          'buffer_after_minutes': 10,
          'maintenance_cycle_days': 30,
          'variants': <Object>[],
          'addons': [
            {
              'id': null,
              'name': 'Tonalizante',
              'duration_minutes': 20,
              'price_cents': 500,
            },
          ],
        },
      );
    });

    test('with options, the price and duration are the options', () {
      final json = SalonServicesMapper.draft(
        const ServiceDraft(
          priceMode: PriceMode.from,
          price: Money.fromCents(1),
          duration: Duration(minutes: 1),
          optionsTitle: 'Comprimento',
          variants: [ServiceItem(id: 'v', name: 'Curto')],
        ),
      );
      expect(json.containsKey('id'), isFalse);
      expect(json['price_mode'], 'from');
      expect(json['price_cents'], isNull);
      expect(json['duration_minutes'], isNull);
      expect(json['options_title'], 'Comprimento');
      expect(
        SalonServicesMapper.priceModeCode(PriceMode.onEvaluation),
        'on_evaluation',
      );
      expect(SalonServicesMapper.statusCode(ServiceStatus.paused), 'paused');
    });

    test('niches, kinds and team from their rows', () {
      expect(
        SalonServicesMapper.niches([
          {'id': 'n', 'name': 'Cabelo', 'code': 'cabelo'},
          {'name': 'sem id'},
        ]),
        [const Niche(id: 'n', name: 'Cabelo', code: 'cabelo')],
      );
      expect(
        SalonServicesMapper.serviceTypes([
          {'id': 't', 'name': 'Escova'},
          'x',
        ]),
        [const ServiceType(id: 't', name: 'Escova')],
      );
      expect(
        SalonServicesMapper.team({
          'staff': [
            {
              'id': 'a',
              'display_name': 'Ana',
              'role_short': 'Cabeleireira',
              'active': false,
            },
            {'id': 'b'},
          ],
        }),
        [
          const ServiceStaff(
            id: 'a',
            displayName: 'Ana',
            roleShort: 'Cabeleireira',
            active: false,
          ),
        ],
      );
    });
  });

  group('SupabaseSalonServicesRepository', () {
    late _MockService service;
    late SupabaseSalonServicesRepository repository;

    setUp(() {
      service = _MockService();
      repository = SupabaseSalonServicesRepository(service);
    });

    test('a refusal keeps the field it points at', () async {
      when(() => service.saveService(any(), any())).thenThrow(
        const PostgrestException(
          message: 'vetoed_term',
          code: 'P0001',
          details: 'description',
        ),
      );
      final result = await repository.save('e', const ServiceDraft());
      expect(
        result.failureOrNull,
        const ConflictFailure(code: 'vetoed_term', detail: 'description'),
      );
    });

    test('a refusal without detail stays as it is', () async {
      when(() => service.saveService(any(), any())).thenThrow(
        const PostgrestException(message: 'price_required', code: 'P0001'),
      );
      expect(
        (await repository.save('e', const ServiceDraft())).failureOrNull,
        const ConflictFailure(code: 'price_required'),
      );
    });

    test('save returns the id; anything else is an error', () async {
      when(() => service.saveService(any(), any()))
          .thenAnswer((_) async => 'id');
      expect(
        (await repository.save('e', const ServiceDraft())).valueOrNull,
        'id',
      );
      when(() => service.saveService(any(), any())).thenAnswer((_) async => 42);
      expect(
        (await repository.save('e', const ServiceDraft())).isFailure,
        isTrue,
      );
    });

    test('a service not in the answer is not found', () async {
      when(() => service.getSalonServices('e', serviceId: 'gone'))
          .thenAnswer((_) async => salonServicesAnswer);
      expect(
        (await repository.loadService('e', 'gone')).failureOrNull,
        isA<NotFoundFailure>(),
      );
      when(() => service.getSalonServices('e', serviceId: 's1'))
          .thenAnswer((_) async => salonServicesAnswer);
      expect(
        (await repository.loadService('e', 's1')).valueOrNull?.byId('s1'),
        isNotNull,
      );
    });

    test('one service asked comes as `service`, with its niche', () async {
      final category = (salonServicesAnswer['categories']! as List).first;
      final niche = (category as Map<String, Object?>)['niche'];
      final escova = (category['services']! as List).first as Map;
      when(() => service.getSalonServices('e', serviceId: 's1')).thenAnswer(
        (_) async => {
          'establishment': salonServicesAnswer['establishment'],
          'can_edit': true,
          'service': {...escova, 'niche': niche},
        },
      );
      final services = (await repository.loadService('e', 's1')).valueOrNull;
      expect(services?.categories.single.niche.name, 'Cabelo');
      expect(services?.byId('s1')?.name, 'Escova modelada');
      expect(services?.byId('s1')?.nicheId, 'n1');
    });

    test('the writes call their functions', () async {
      when(() => service.setServiceStatus(any(), any()))
          .thenAnswer((_) async {});
      when(() => service.reorderServices(any(), any(), any()))
          .thenAnswer((_) async {});
      when(() => service.reorderNiches(any(), any())).thenAnswer((_) async {});
      when(() => service.setServiceStaff(any(), any()))
          .thenAnswer((_) async {});
      await repository.setStatus('s', ServiceStatus.paused);
      await repository.delete('s');
      await repository.reorder('e', 'n', ['a', 'b']);
      await repository.reorderCategories('e', ['n']);
      await repository.setStaff('s', ['st']);
      verify(() => service.setServiceStatus('s', 'paused')).called(1);
      verify(() => service.setServiceStatus('s', 'deleted')).called(1);
      verify(() => service.reorderServices('e', 'n', ['a', 'b'])).called(1);
      verify(() => service.reorderNiches('e', ['n'])).called(1);
      verify(() => service.setServiceStaff('s', ['st'])).called(1);
    });
  });

  group('the demonstration', () {
    late SupabaseSalonServicesRepository repository;

    setUp(
      () => repository = SupabaseSalonServicesRepository(
        DemoSalonServicesService(),
      ),
    );

    test(
      'Bela Flor edits; Dália only consults; others are not found',
      () async {
        final bela = (await repository.load(DemoIds.belaFlor)).valueOrNull!;
        expect(bela.canEdit, isTrue);
        expect(bela.all, hasLength(7));
        expect(bela.byId(DemoIds.progressiva)?.warnings, {
          ServiceWarning.noStaff,
        });
        expect(bela.byId(DemoIds.alongamento)?.takenDown, isNotNull);
        expect(
          (await repository.load(DemoIds.dalia)).valueOrNull?.canEdit,
          isFalse,
        );
        expect(
          (await repository.load(DemoIds.primavera)).valueOrNull?.isEmpty,
          isTrue,
        );
        expect(
          (await repository.load('x')).failureOrNull,
          isA<NotFoundFailure>(),
        );
      },
    );

    test('creates, renames, refuses and deletes', () async {
      final types = (await repository.serviceTypes(DemoIds.nicheHair))
          .valueOrNull!;
      expect(types, isNotEmpty);
      expect((await repository.niches()).valueOrNull, hasLength(2));
      expect(
        (await repository.team(DemoIds.belaFlor)).valueOrNull,
        hasLength(4),
      );
      final draft = ServiceDraft(
        serviceTypeId: types.first.id,
        name: 'Escova curta',
        price: const Money.fromCents(5000),
        duration: const Duration(minutes: 30),
        addons: const [ServiceItem(name: 'Óleo', price: Money.fromCents(100))],
      );
      final id = (await repository.save(DemoIds.belaFlor, draft)).valueOrNull!;
      expect(
        (await repository.save(DemoIds.belaFlor, draft)).failureOrNull,
        const ConflictFailure(code: 'service_name_taken'),
      );
      expect(
        (await repository.save(
          DemoIds.belaFlor,
          draft.copyWith(name: 'x'),
        )).failureOrNull,
        const ConflictFailure(code: 'invalid_service_name'),
      );
      expect(
        (await repository.save(
          DemoIds.belaFlor,
          draft.copyWith(name: 'Outra', price: null),
        )).failureOrNull,
        const ConflictFailure(code: 'price_required'),
      );
      expect(
        (await repository.save(
          DemoIds.belaFlor,
          draft.copyWith(name: 'Outra', priceMode: PriceMode.onEvaluation),
        )).failureOrNull,
        const ConflictFailure(code: 'price_not_allowed'),
      );
      expect(
        (await repository.save(
          DemoIds.belaFlor,
          draft.copyWith(
            name: 'Outra',
            variants: const [ServiceItem(name: 'a')],
          ),
        )).failureOrNull,
        const ConflictFailure(code: 'variants_too_few'),
      );
      expect(
        (await repository.save(DemoIds.dalia, draft)).failureOrNull,
        isA<PermissionFailure>(),
      );
      expect(
        (await repository.save(
          DemoIds.belaFlor,
          const ServiceDraft(name: 'Sem tipo'),
        )).failureOrNull,
        const ConflictFailure(code: 'service_type_inactive'),
      );
      final renamed = ServiceDraft(
        id: id,
        serviceTypeId: (await repository.serviceTypes(DemoIds.nicheNails))
            .valueOrNull!
            .first
            .id,
        name: 'Agora unhas',
        price: const Money.fromCents(5000),
      );
      expect(
        (await repository.save(DemoIds.belaFlor, renamed)).valueOrNull,
        id,
      );
      final after = (await repository.load(DemoIds.belaFlor)).valueOrNull!;
      expect(after.categoryOf(id)?.niche.id, DemoIds.nicheNails);
      expect(
        (await repository.setStaff(id, [DemoIds.juliana])).failureOrNull,
        const ConflictFailure(code: 'staff_member_inactive'),
      );
      expect(
        (await repository.setStaff(id, [DemoIds.bianca])).isSuccess,
        isTrue,
      );
      expect((await repository.delete(id)).isSuccess, isTrue);
      expect(
        (await repository.setStatus(id, ServiceStatus.active)).failureOrNull,
        const ConflictFailure(code: 'service_deleted'),
      );
      expect(
        (await repository.save(DemoIds.belaFlor, renamed)).failureOrNull,
        const ConflictFailure(code: 'service_deleted'),
      );
      expect(
        (await repository.setStaff(id, const [])).failureOrNull,
        const ConflictFailure(code: 'service_deleted'),
      );
    });

    test('pauses, reactivates and refuses the one taken down', () async {
      await repository.setStatus(DemoIds.escova, ServiceStatus.paused);
      expect(
        (await repository.load(DemoIds.belaFlor)).valueOrNull!
            .byId(DemoIds.escova)
            ?.status,
        ServiceStatus.paused,
      );
      expect(
        (await repository.setStatus(
          DemoIds.alongamento,
          ServiceStatus.active,
        )).failureOrNull,
        const ConflictFailure(code: 'taken_down'),
      );
    });

    test('reorders services and categories; a wrong list is refused', () async {
      final ids = [
        DemoIds.corte,
        DemoIds.escova,
        DemoIds.coloracao,
        DemoIds.progressiva,
        DemoIds.hidratacao,
      ];
      await repository.reorder(DemoIds.belaFlor, DemoIds.nicheHair, ids);
      final bela = (await repository.load(DemoIds.belaFlor)).valueOrNull!;
      expect(bela.categories.first.services.first.id, DemoIds.corte);
      expect(
        (await repository.reorder(
          DemoIds.belaFlor,
          DemoIds.nicheHair,
          ids.sublist(1),
        )).failureOrNull,
        const ConflictFailure(code: 'invalid_order'),
      );
      await repository.reorderCategories(DemoIds.belaFlor, [
        DemoIds.nicheNails,
        DemoIds.nicheHair,
      ]);
      expect(
        (await repository.load(DemoIds.belaFlor))
            .valueOrNull!
            .categories
            .first
            .niche
            .id,
        DemoIds.nicheNails,
      );
      expect(
        (await repository.reorderCategories(DemoIds.belaFlor, [
          DemoIds.nicheNails,
        ])).failureOrNull,
        const ConflictFailure(code: 'invalid_order'),
      );
    });
  });

  test('fixtures build services', () {
    expect(salon().all, hasLength(4));
  });
}
