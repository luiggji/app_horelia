import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/demo/demo_ids.dart';
import 'package:horelia_negocios/features/access/domain/entities/membership.dart';
import 'package:horelia_negocios/features/onboarding/data/mappers/onboarding_mapper.dart';
import 'package:horelia_negocios/features/onboarding/data/repositories/supabase_onboarding_repository.dart';
import 'package:horelia_negocios/features/onboarding/data/services/onboarding_service.dart';
import 'package:horelia_negocios/features/onboarding/domain/entities/onboarding.dart';
import 'package:horelia_negocios/features/onboarding/domain/repositories/onboarding_repository.dart';
import 'package:horelia_negocios/features/onboarding/ui/view_models/onboarding_view_model.dart';
import 'package:horelia_negocios/features/onboarding/ui/view_models/onboarding_view_state.dart';
import 'package:mocktail/mocktail.dart';

class _MockRepository extends Mock implements OnboardingRepository;

const OnboardingState _draft = OnboardingState(
  status: EstablishmentStatus.draft,
  required: [
    Requirement(group: RequirementGroup.registration, key: 'name', done: true),
    Requirement(
      group: RequirementGroup.registration,
      key: 'address',
      done: false,
    ),
  ],
  recommended: [Recommendation(item: RecommendedItem.inviteTeam)],
);

// Spec 010, T077: the first steps from the database (FR-008 to FR-013).
void main() {
  setUpAll(() => registerFallbackValue(RecommendedItem.install));

  group('OnboardingMapper', () {
    test('reads the owner list', () {
      final state = OnboardingMapper.fromJson({
        'status': 'draft',
        'required': {
          'registration': [
            {'key': 'name', 'done': true},
            {'key': 'address', 'done': false},
            {'done': true},
          ],
          'catalog': [
            {'key': 'service', 'done': true},
          ],
          'hours': null,
        },
        'recommended': [
          {'item': 'invite_team', 'done': true},
          {'item': 'install', 'skipped': true},
          {'item': 'other'},
        ],
        'return_reason': 'A capa mostra outro salão.',
        'submitted_at': '2026-12-03T12:00:00Z',
        'listed': true,
      });
      expect(state.full, isTrue);
      expect(state.required, hasLength(3));
      expect(state.missing, ['address']);
      expect(state.ready, isFalse);
      expect(state.isDone('address'), isFalse);
      expect(state.isDone('cover'), isTrue);
      expect(state.returned, isTrue);
      expect(state.recommended, const [
        Recommendation(item: RecommendedItem.inviteTeam, done: true),
        Recommendation(item: RecommendedItem.install, skipped: true),
      ]);
      expect(state.submittedAt, DateTime.utc(2026, 12, 3, 12));
      expect(state.listed, isTrue);
      expect(state.hashCode, isNonZero);
    });

    test('the shape of the follow-up: no point among the items', () {
      // get_onboarding_state after the follow-up of the database (P1-A).
      final state = OnboardingMapper.fromJson({
        'listed': false,
        'status': 'draft',
        'missing': ['document', 'service'],
        'required': {
          'hours': [
            {'key': 'business_hours', 'done': true},
          ],
          'catalog': [
            {'key': 'service', 'done': false},
          ],
          'identity': [
            {'key': 'cover', 'done': true},
            {'key': 'accent_color', 'done': true},
          ],
          'registration': [
            {'key': 'name', 'done': true},
            {'key': 'document', 'done': false},
            {'key': 'address', 'done': true},
            {'key': 'whatsapp', 'done': true},
            {'key': 'contact_email', 'done': true},
            {'key': 'timezone', 'done': true},
          ],
        },
        'approved_at': null,
        'recommended': [
          {'done': false, 'item': 'invite_team', 'skipped': false},
          {'done': false, 'item': 'web_notifications', 'skipped': false},
          {'done': false, 'item': 'install', 'skipped': true},
          {'done': false, 'item': 'agenda_rules', 'skipped': false},
        ],
        'has_location': false,
        'submitted_at': null,
        'required_done': 8,
        'return_reason': null,
        'required_total': 10,
      });
      expect(state.required, hasLength(10));
      expect(state.missing, ['document', 'service']);
      expect(state.hasLocation, isFalse);
      expect(state.recommended, hasLength(4));
      expect(
        OnboardingMapper.fromJson({
          'status': 'draft',
          'required': <String, Object?>{},
        }).hasLocation,
        isTrue,
      );
      expect(
        OnboardingState.missingOf(
          'document,address,whatsapp,contact_email,service,business_hours,'
          'cover,accent_color',
        ),
        hasLength(8),
      );
    });

    test('the team gets only the status', () {
      final state = OnboardingMapper.fromJson({'status': 'draft'});
      expect(state.full, isFalse);
      expect(
        state,
        const OnboardingState(status: EstablishmentStatus.draft, full: false),
      );
    });

    test('names and keys', () {
      for (final item in RecommendedItem.values) {
        expect(OnboardingMapper.itemOf(OnboardingMapper.nameOf(item)), item);
      }
      expect(OnboardingState.missingOf('document,address'), [
        'document',
        'address',
      ]);
      expect(OnboardingState.missingOf('["cover"]'), ['cover']);
      expect(OnboardingState.missingOf(null), isEmpty);
    });
  });

  group('the demonstration', () {
    test('submits after the registration, and skips only for her', () async {
      final service = DemoOnboardingService(
        clock: FixedClock(DateTime.utc(2026, 12, 7)),
      );
      final repository = SupabaseOnboardingRepository(service);
      final first = (await repository.state(DemoIds.lirio)).valueOrNull!;
      expect(first.missing, ['document', 'address', 'cover']);
      final refused = await repository.submit(DemoIds.lirio);
      expect(
        refused.failureOrNull,
        isA<ConflictFailure>()
            .having((f) => f.code, 'code', 'establishment_incomplete')
            .having((f) => f.detail, 'detail', 'document,address,cover'),
      );
      await repository.skip(DemoIds.lirio, RecommendedItem.install);
      expect(
        (await repository.state(DemoIds.lirio)).valueOrNull!.recommended
            .firstWhere((r) => r.item == RecommendedItem.install)
            .skipped,
        isTrue,
      );
      await repository.skip(
        DemoIds.lirio,
        RecommendedItem.install,
        skip: false,
      );
      service.fillRegistration();
      expect(await repository.submit(DemoIds.lirio), isA<Success<void>>());
      final after = (await repository.state(DemoIds.lirio)).valueOrNull!;
      expect(after.status, EstablishmentStatus.pendingReview);
      expect(after.ready, isTrue);
    });
  });

  group('OnboardingViewModel', () {
    late _MockRepository repository;
    setUp(() => repository = _MockRepository());

    blocTest<OnboardingViewModel, OnboardingViewState>(
      'loads, and a refused submission says what is missing',
      build: () {
        when(() => repository.state('s1'))
            .thenAnswer((_) async => const Success(_draft));
        when(() => repository.submit('s1')).thenAnswer(
          (_) async => const Failure(
            ConflictFailure(
              code: 'establishment_incomplete',
              detail: 'address',
            ),
          ),
        );
        return OnboardingViewModel(repository, establishmentId: 's1');
      },
      act: (vm) async {
        await vm.load();
        await vm.submit();
      },
      expect: () => const [
        OnboardingViewState.loading(),
        OnboardingViewState.ready(_draft),
        OnboardingViewState.ready(_draft, submitting: true),
        OnboardingViewState.ready(
          _draft,
          refusal: ConflictFailure(
            code: 'establishment_incomplete',
            detail: 'address',
          ),
          stillMissing: ['address'],
        ),
      ],
    );

    blocTest<OnboardingViewModel, OnboardingViewState>(
      'a submission that goes reads the list quietly; a skip too',
      build: () {
        var reads = 0;
        when(() => repository.state('s1')).thenAnswer(
          (_) async => reads++ == 0
              ? const Success(_draft)
              : const Success(
                  OnboardingState(status: EstablishmentStatus.pendingReview),
                ),
        );
        when(() => repository.submit('s1'))
            .thenAnswer((_) async => const Success(null));
        when(() => repository.skip('s1', any(), skip: any(named: 'skip')))
            .thenAnswer((_) async => const Failure(NetworkFailure()));
        return OnboardingViewModel(repository, establishmentId: 's1');
      },
      act: (vm) async {
        await vm.load();
        await vm.skip(RecommendedItem.install);
        await vm.submit();
        await vm.load(quiet: true);
      },
      expect: () => const [
        OnboardingViewState.loading(),
        OnboardingViewState.ready(_draft),
        OnboardingViewState.ready(_draft, refusal: NetworkFailure()),
        OnboardingViewState.ready(_draft, submitting: true),
        OnboardingViewState.ready(
          OnboardingState(status: EstablishmentStatus.pendingReview),
        ),
      ],
    );

    blocTest<OnboardingViewModel, OnboardingViewState>(
      'a read that fails; actions wait for a list',
      build: () {
        when(() => repository.state('s1'))
            .thenAnswer((_) async => const Failure(NetworkFailure()));
        return OnboardingViewModel(repository, establishmentId: 's1');
      },
      act: (vm) async {
        await vm.submit();
        await vm.skip(RecommendedItem.install);
        await vm.load();
      },
      expect: () => const [
        OnboardingViewState.loading(),
        OnboardingViewState.failure(NetworkFailure()),
      ],
    );
  });
}
