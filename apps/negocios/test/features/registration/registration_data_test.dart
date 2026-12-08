import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/demo/demo_ids.dart';
import 'package:horelia_negocios/features/registration/data/mappers/registration_mapper.dart';
import 'package:horelia_negocios/features/registration/data/repositories/supabase_registration_repository.dart';
import 'package:horelia_negocios/features/registration/data/services/registration_service.dart';
import 'package:horelia_negocios/features/registration/domain/entities/salon_registration.dart';
import 'package:horelia_negocios/features/registration/domain/repositories/registration_repository.dart';
import 'package:horelia_negocios/features/registration/ui/view_models/registration_state.dart';
import 'package:horelia_negocios/features/registration/ui/view_models/registration_view_model.dart';
import 'package:mocktail/mocktail.dart';

class _MockRepository extends Mock implements RegistrationRepository;

const RegistrationDraft _draft = RegistrationDraft(
  name: ' Clínica Lírio ',
  kind: EstablishmentKind.clinic,
  document: '123.456.789-09',
  whatsapp: '(43) 99777-6655',
  contactEmail: ' Marina@ClinicaLirio.com.br ',
  timezone: 'America/Sao_Paulo',
  slug: ' Clinica-Lirio ',
  address: SalonAddress(
    postalCode: '86430-000',
    street: 'Rua das Flores',
    number: '10',
    complement: ' ',
    district: 'Centro',
    city: 'Santo Antônio da Platina',
    state: 'pr',
  ),
);

const SalonRegistration _owner = SalonRegistration(
  name: 'Studio Bela Flor',
  approved: true,
  canEdit: true,
  private: SalonPrivateData(document: '12345678000190'),
);

// Spec 010, T079: the registration data by role (FR-055 to FR-058).
void main() {
  setUpAll(() => registerFallbackValue(_draft));

  group('RegistrationMapper', () {
    test('reads the owner and the management', () {
      // The shapes of `get_establishment_registration` (migration M3).
      final owner = RegistrationMapper.fromJson({
        'establishment_id': 's1',
        'name': 'Studio Bela Flor',
        'kind': 'home_service',
        'slug': 'studio-bela-flor',
        'timezone': 'America/Sao_Paulo',
        'whatsapp_e164': '+5543999012233',
        'postal_code': '86430000',
        'street': 'Rua das Acácias',
        'street_number': '120',
        'address_complement': null,
        'district': 'Centro',
        'city': 'Santo Antônio da Platina',
        'state': 'PR',
        'latitude': -23.293,
        'longitude': -50.0795,
        'listed': true,
        'status': 'approved',
        'document_type': 'cnpj',
        'document_number': '12345678000190',
        'contact_email': 'contato@belaflor.com.br',
        'missing_requirements': ['cover'],
      });
      expect(owner.hasLocation, isTrue);
      expect(owner.kind, EstablishmentKind.homeService);
      expect(owner.approved, isTrue);
      expect(owner.canEdit, isTrue);
      expect(owner.private?.contactEmail, 'contato@belaflor.com.br');
      expect(owner.private.toString(), 'SalonPrivateData(***)');
      expect(
        owner.address.oneLine,
        'Rua das Acácias, 120 · Centro, Santo Antônio da Platina (PR)',
      );
      final manager = RegistrationMapper.fromJson({
        'establishment_id': 's2',
        'name': 'Salão Primavera',
        'city': 'Cidade',
        'address_complement': null,
      });
      expect(manager.hasLocation, isFalse);
      expect(manager.private, isNull);
      expect(manager.canEdit, isFalse);
      expect(manager.address.oneLine, 'Cidade');
      expect(owner == manager, isFalse);
      expect(owner.hashCode, isNot(manager.hashCode));
      expect(() => RegistrationMapper.fromJson({}), throwsFormatException);
    });

    test('writes what save takes', () {
      final json = RegistrationMapper.toJson(_draft);
      expect(json.public['name'], 'Clínica Lírio');
      expect(json.public['kind'], 'clinic');
      expect(json.public['slug'], 'clinica-lirio');
      expect(json.public['whatsapp_e164'], '+5543997776655');
      expect(json.public['address_complement'], isNull);
      expect(json.public['state'], 'PR');
      expect(json.private['document_type'], 'cpf');
      expect(json.private['document_number'], '12345678909');
      expect(json.private['contact_email'], 'marina@clinicalirio.com.br');
      for (final kind in EstablishmentKind.values) {
        expect(
          RegistrationMapper.kindOf(RegistrationMapper.kindName(kind)),
          kind,
        );
      }
      expect(RegistrationMapper.whatsappOf('5543999990000'), '+5543999990000');
      expect(RegistrationMapper.whatsappOf('123'), '123');
    });

    test('each refusal points at its field', () {
      expect(fieldOfRefusal('invalid_document'), RegistrationField.document);
      expect(fieldOfRefusal('slug_reserved'), RegistrationField.slug);
      expect(fieldOfRefusal('invalid_phone'), RegistrationField.whatsapp);
      expect(fieldOfRefusal('invalid_email'), RegistrationField.contactEmail);
      expect(fieldOfRefusal('invalid_timezone'), RegistrationField.timezone);
      expect(fieldOfRefusal('invalid_address'), RegistrationField.address);
      expect(fieldOfRefusal('invalid_name'), RegistrationField.name);
      expect(fieldOfRefusal('other'), isNull);
    });
  });

  group('the demonstration', () {
    late SupabaseRegistrationRepository repository;
    var saved = 0;

    setUp(() {
      saved = 0;
      repository = SupabaseRegistrationRepository(
        DemoRegistrationService(onSaved: () => saved++),
      );
    });

    test('by role', () async {
      expect(
        (await repository.get(DemoIds.belaFlor)).valueOrNull?.canEdit,
        isTrue,
      );
      expect(
        (await repository.get(DemoIds.primavera)).valueOrNull?.private,
        isNull,
      );
      expect(
        (await repository.get(DemoIds.dalia)).failureOrNull,
        isA<PermissionFailure>(),
      );
      expect((await repository.get('x')).failureOrNull, isA<NotFoundFailure>());
    });

    test('saving, refusals and the search', () async {
      final ok = await repository.save(DemoIds.lirio, _draft, requestId: 'r');
      expect(ok.valueOrNull?.name, 'Clínica Lírio');
      expect(saved, 1);
      final bad = await repository.save(
        DemoIds.lirio,
        const RegistrationDraft(
          name: 'X',
          kind: EstablishmentKind.salon,
          document: '1',
          whatsapp: '',
          contactEmail: '',
          timezone: 'America/Sao_Paulo',
          slug: 'x',
          address: SalonAddress(),
        ),
        requestId: 'r2',
      );
      expect(
        bad.failureOrNull,
        isA<ConflictFailure>().having(
          (f) => f.code,
          'code',
          'invalid_document',
        ),
      );
      final reserved = await repository.save(
        DemoIds.lirio,
        const RegistrationDraft(
          name: 'X',
          kind: EstablishmentKind.salon,
          document: '12345678909',
          whatsapp: '',
          contactEmail: '',
          timezone: 'America/Sao_Paulo',
          slug: 'horelia',
          address: SalonAddress(),
        ),
        requestId: 'r3',
      );
      expect(
        reserved.failureOrNull,
        isA<ConflictFailure>().having((f) => f.code, 'code', 'slug_reserved'),
      );
      expect(
        (await repository.save(
          DemoIds.primavera,
          _draft,
          requestId: 'r',
        )).failureOrNull,
        isA<PermissionFailure>(),
      );
      expect(
        await repository.setListed(DemoIds.belaFlor, listed: false),
        isA<Success<void>>(),
      );
      expect(
        (await repository.get(DemoIds.belaFlor)).valueOrNull?.listed,
        isFalse,
      );
      expect(
        (await repository.setListed(DemoIds.lirio, listed: true)).failureOrNull,
        isA<ConflictFailure>(),
      );
    });
  });

  group('RegistrationViewModel', () {
    late _MockRepository repository;
    setUp(() => repository = _MockRepository());

    RegistrationViewModel build() => RegistrationViewModel(
      repository,
      establishmentId: 's1',
      newRequestId: () => 'req',
    );

    blocTest<RegistrationViewModel, RegistrationState>(
      'a refusal points at its field, then the save goes',
      build: () {
        final answers = <Result<SalonRegistration>>[
          const Failure(ConflictFailure(code: 'invalid_document')),
          const Success(_owner),
        ];
        when(() => repository.get('s1'))
            .thenAnswer((_) async => const Success(_owner));
        when(() => repository.save('s1', any(), requestId: 'req'))
            .thenAnswer((_) async => answers.removeAt(0));
        return build();
      },
      act: (vm) async {
        await vm.load();
        await vm.save(_draft);
        await vm.save(_draft);
      },
      expect: () => const [
        RegistrationState.loading(),
        RegistrationState.ready(_owner),
        RegistrationState.ready(_owner, action: RegistrationAction.saving),
        RegistrationState.ready(
          _owner,
          refusal: ConflictFailure(code: 'invalid_document'),
          field: RegistrationField.document,
        ),
        RegistrationState.ready(_owner, action: RegistrationAction.saving),
        RegistrationState.ready(_owner, saved: true),
      ],
    );

    blocTest<RegistrationViewModel, RegistrationState>(
      '"Aparecer na busca", and its refusal',
      build: () {
        final answers = <Result<void>>[
          const Success(null),
          const Failure(ConflictFailure(code: 'establishment_not_approved')),
        ];
        when(() => repository.get('s1'))
            .thenAnswer((_) async => const Success(_owner));
        when(() => repository.setListed('s1', listed: any(named: 'listed')))
            .thenAnswer((_) async => answers.removeAt(0));
        return build();
      },
      act: (vm) async {
        await vm.load();
        await vm.setListed(listed: true);
        await vm.setListed(listed: false);
      },
      skip: 2,
      expect: () => [
        const RegistrationState.ready(
          _owner,
          action: RegistrationAction.listing,
        ),
        RegistrationState.ready(_owner.copyWith(listed: true)),
        RegistrationState.ready(
          _owner.copyWith(listed: true),
          action: RegistrationAction.listing,
        ),
        RegistrationState.ready(
          _owner.copyWith(listed: true),
          refusal: const ConflictFailure(code: 'establishment_not_approved'),
        ),
      ],
    );

    blocTest<RegistrationViewModel, RegistrationState>(
      'the professional, a failure, and the management cannot save',
      build: () {
        final answers = <Result<SalonRegistration>>[
          const Failure(PermissionFailure()),
          const Failure(NetworkFailure()),
          const Success(SalonRegistration(name: 'Salão Primavera')),
        ];
        when(() => repository.get('s1'))
            .thenAnswer((_) async => answers.removeAt(0));
        return build();
      },
      act: (vm) async {
        await vm.load();
        await vm.load();
        await vm.load();
        await vm.save(_draft);
        await vm.setListed(listed: true);
      },
      expect: () => const [
        RegistrationState.loading(),
        RegistrationState.ownerOnly(),
        RegistrationState.loading(),
        RegistrationState.failure(NetworkFailure()),
        RegistrationState.loading(),
        RegistrationState.ready(SalonRegistration(name: 'Salão Primavera')),
      ],
    );
  });
}
