import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/schedule/domain/repositories/salon_schedule_repository.dart';
import 'package:horelia_negocios/features/team/domain/entities/staff_draft.dart';
import 'package:horelia_negocios/features/team/domain/entities/staff_member.dart';
import 'package:horelia_negocios/features/team/domain/repositories/salon_team_repository.dart';
import 'package:horelia_negocios/features/team/domain/use_cases/deactivate_staff_member.dart';
import 'package:horelia_negocios/features/team/ui/view_models/team_state.dart';
import 'package:horelia_negocios/features/team/ui/view_models/team_view_model.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/recording_analytics.dart';
import '../team_fixtures.dart';

class _MockRepository extends Mock implements SalonTeamRepository;

class _MockSchedule extends Mock implements SalonScheduleRepository;

class _MockDeactivate extends Mock implements DeactivateStaffMember;

const _rita = StaffMember(id: 'st4', displayName: 'Rita', active: false);

const _limit = ConflictFailure(code: 'staff_limit_reached', detail: 'buque');

void main() {
  late _MockRepository repository;
  late _MockSchedule schedule;
  late _MockDeactivate deactivate;
  late RecordingAnalytics analytics;
  final salon = team();
  final full = team(plan: florFull);

  setUpAll(() => registerFallbackValue(const StaffDraft()));

  setUp(() {
    repository = _MockRepository();
    schedule = _MockSchedule();
    deactivate = _MockDeactivate();
    analytics = RecordingAnalytics();
    when(() => repository.load('e')).thenAnswer((_) async => Success(salon));
  });

  TeamViewModel build() => TeamViewModel(
    repository,
    deactivate,
    schedule,
    establishmentId: 'e',
    currentName: () => 'Marina Alves',
    analytics: analytics,
  );

  blocTest<TeamViewModel, TeamState>(
    'loads the team',
    build: build,
    act: (viewModel) => viewModel.load(),
    expect: () => [const TeamState.loading(), TeamState.success(salon)],
  );

  final empty = team(staff: const []);

  blocTest<TeamViewModel, TeamState>(
    'nobody in the team is empty',
    setUp: () =>
        when(() => repository.load('e'))
            .thenAnswer((_) async => Success(empty)),
    build: build,
    act: (viewModel) => viewModel.load(),
    expect: () => [const TeamState.loading(), TeamState.empty(empty)],
  );

  blocTest<TeamViewModel, TeamState>(
    'offline told apart, and retry',
    setUp: () =>
        when(() => repository.load('e'))
            .thenAnswer((_) async => const Failure(NetworkFailure())),
    build: build,
    act: (viewModel) async {
      await viewModel.load();
      expect((viewModel.state as TeamFailure).offline, isTrue);
      when(() => repository.load('e'))
          .thenAnswer((_) async => const Failure(ServerFailure()));
      await viewModel.retry();
      expect((viewModel.state as TeamFailure).offline, isFalse);
    },
    expect: () => [
      const TeamState.loading(),
      const TeamState.failure(NetworkFailure()),
      const TeamState.loading(),
      const TeamState.failure(ServerFailure()),
    ],
  );

  group('the plan', () {
    blocTest<TeamViewModel, TeamState>(
      '"2 de 3": adding opens the form',
      build: build,
      seed: () => TeamState.success(salon),
      act: (viewModel) {
        expect(viewModel.canActivateMore, isTrue);
        expect(viewModel.tryAdd(), isTrue);
      },
      expect: () => <TeamState>[],
    );

    blocTest<TeamViewModel, TeamState>(
      '"3 de 3": adding shows the notice of the next plan, then hides it',
      build: build,
      seed: () => TeamState.success(full),
      act: (viewModel) {
        expect(viewModel.canActivateMore, isFalse);
        expect(viewModel.tryAdd(), isFalse);
        viewModel.dismissLimit();
      },
      expect: () => [
        TeamState.success(full, limit: true),
        TeamState.success(full),
      ],
    );

    final fourOfThree = team(
      plan: const PlanUsage(
        code: 'flor',
        name: 'Flor',
        activeStaff: 4,
        maxActiveStaff: 3,
      ),
    );

    blocTest<TeamViewModel, TeamState>(
      '"4 de 3": reactivating and "Eu também atendo" send nothing',
      build: build,
      seed: () => TeamState.success(fourOfThree),
      act: (viewModel) async {
        await viewModel.reactivate('st3');
        viewModel.dismissLimit();
        await viewModel.addMe();
      },
      expect: () => [
        TeamState.success(fourOfThree, limit: true),
        TeamState.success(fourOfThree),
        TeamState.success(fourOfThree, limit: true),
      ],
      verify: (_) {
        verifyNever(() => repository.setActive(any(), active: true));
        verifyNever(() => repository.addMe(any(), any()));
      },
    );

    blocTest<TeamViewModel, TeamState>(
      'the database refuses staff_limit_reached: the notice, no error',
      setUp: () =>
          when(() => repository.setActive('st3', active: true))
              .thenAnswer((_) async => const Failure(_limit)),
      build: build,
      seed: () => TeamState.success(salon),
      act: (viewModel) => viewModel.reactivate('st3'),
      expect: () => [
        TeamState.success(salon, busyId: 'st3'),
        TeamState.success(salon, limit: true),
      ],
    );
  });

  blocTest<TeamViewModel, TeamState>(
    'reactivating locks, then reads the team again',
    setUp: () =>
        when(() => repository.setActive('st3', active: true))
            .thenAnswer((_) async => const Success(null)),
    build: build,
    seed: () => TeamState.success(salon),
    act: (viewModel) async {
      final going = viewModel.reactivate('st3');
      expect(viewModel.busy, isTrue);
      // One action at a time.
      await viewModel.reactivate('st3');
      expect(viewModel.tryAdd(), isFalse);
      await going;
    },
    expect: () => [
      TeamState.success(salon, busyId: 'st3'),
      TeamState.success(salon),
    ],
    verify: (_) {
      verify(() => repository.setActive('st3', active: true)).called(1);
      expect(analytics.names, ['team_member_active_changed']);
      expect(analytics.events.single.$2, {'active': true});
    },
  );

  blocTest<TeamViewModel, TeamState>(
    'deactivating is the commit of the preview',
    setUp: () =>
        when(() => deactivate('st1'))
            .thenAnswer((_) async => const Success(null)),
    build: build,
    seed: () => TeamState.success(salon),
    act: (viewModel) async =>
        expect((await viewModel.deactivate('st1')).isSuccess, isTrue),
    expect: () => [
      TeamState.success(salon, busyId: 'st1'),
      TeamState.success(salon),
    ],
    verify: (_) => expect(analytics.events.single.$2, {'active': false}),
  );

  blocTest<TeamViewModel, TeamState>(
    'a failed action keeps the team with the failure; a failed reread too',
    setUp: () {
      when(() => deactivate('st1'))
          .thenAnswer((_) async => const Failure(NetworkFailure()));
      when(() => repository.load('e'))
          .thenAnswer((_) async => const Failure(NetworkFailure()));
    },
    build: build,
    seed: () => TeamState.success(salon),
    act: (viewModel) => viewModel.deactivate('st1'),
    expect: () => [
      TeamState.success(salon, busyId: 'st1'),
      TeamState.success(salon, failure: const NetworkFailure()),
    ],
    verify: (_) => expect(analytics.names, isEmpty),
  );

  blocTest<TeamViewModel, TeamState>(
    '"Eu também atendo" sends the name of the account',
    setUp: () =>
        when(() => repository.addMe('e', any()))
            .thenAnswer((_) async => const Success('me')),
    build: build,
    seed: () => TeamState.empty(empty),
    act: (viewModel) => viewModel.addMe(),
    expect: () => [
      TeamState.success(empty, busyId: 'me'),
      TeamState.success(salon),
    ],
    verify: (_) {
      final draft =
          verify(() => repository.addMe('e', captureAny())).captured.single
              as StaffDraft;
      expect(draft.displayName, 'Marina Alves');
      expect(analytics.names, ['team_member_saved']);
    },
  );

  group('moving', () {
    blocTest<TeamViewModel, TeamState>(
      'up among the active ones, the whole team in the new order',
      setUp: () =>
          when(() => repository.reorder('e', any()))
              .thenAnswer((_) async => const Success(null)),
      build: build,
      seed: () => TeamState.success(salon),
      act: (viewModel) => viewModel.move('st2', -1),
      expect: () => [
        TeamState.success(salon, busyId: 'st2'),
        TeamState.success(salon, moved: (name: 'Bianca', position: 1)),
      ],
      verify: (_) =>
          verify(() => repository.reorder('e', ['st2', 'st1', 'st3']))
              .called(1),
    );

    blocTest<TeamViewModel, TeamState>(
      'a deactivated one moves among the deactivated',
      setUp: () =>
          when(() => repository.reorder('e', any()))
              .thenAnswer((_) async => const Success(null)),
      build: build,
      seed: () => TeamState.success(team(staff: [ana, ju, _rita])),
      act: (viewModel) => viewModel.move('st4', -1),
      skip: 1,
      verify: (_) =>
          verify(() => repository.reorder('e', ['st1', 'st4', 'st3']))
              .called(1),
    );

    blocTest<TeamViewModel, TeamState>(
      'the first never goes up, nobody unknown moves',
      build: build,
      seed: () => TeamState.success(salon),
      act: (viewModel) async {
        await viewModel.move('st1', -1);
        await viewModel.move('nobody', 1);
        await viewModel.move('st3', 1);
      },
      expect: () => <TeamState>[],
    );

    blocTest<TeamViewModel, TeamState>(
      'a refused order says why, without the announcement',
      setUp: () => when(() => repository.reorder('e', any())).thenAnswer(
        (_) async => const Failure(ConflictFailure(code: 'invalid_order')),
      ),
      build: build,
      seed: () => TeamState.success(salon),
      act: (viewModel) => viewModel.move('st1', 1),
      expect: () => [
        TeamState.success(salon, busyId: 'st1'),
        TeamState.success(
          salon,
          failure: const ConflictFailure(code: 'invalid_order'),
        ),
      ],
    );
  });

  test('the zone comes from the schedule, São Paulo when it fails', () async {
    final manaus = EstablishmentTimeZone.parse('America/Manaus').valueOrNull!;
    when(() => schedule.load('e', staffMemberId: 'st1'))
        .thenAnswer((_) async => Success(week(zone: manaus)));
    when(() => schedule.load('e', staffMemberId: 'st2'))
        .thenAnswer((_) async => const Failure(NetworkFailure()));
    final viewModel = build();
    expect(await viewModel.zoneOf('st1'), manaus);
    expect(await viewModel.zoneOf('st2'), EstablishmentTimeZone.saoPaulo);
    await viewModel.close();
  });

  test('without a team, nothing happens', () async {
    final viewModel = build();
    expect(viewModel.tryAdd(), isFalse);
    expect(viewModel.busy, isFalse);
    expect((await viewModel.deactivate('st1')).isFailure, isTrue);
    await viewModel.reactivate('st1');
    await viewModel.addMe();
    await viewModel.move('st1', 1);
    viewModel.dismissLimit();
    expect(viewModel.state, const TeamState.loading());
    await viewModel.close();
  });
}
