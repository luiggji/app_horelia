import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/demo/demo_ids.dart';
import 'package:horelia_negocios/features/access/domain/entities/membership.dart';
import 'package:horelia_negocios/features/team/domain/entities/staff_draft.dart';
import 'package:horelia_negocios/features/team/domain/repositories/salon_team_repository.dart';
import 'package:horelia_negocios/features/team_access/data/mappers/team_access_mapper.dart';
import 'package:horelia_negocios/features/team_access/data/repositories/supabase_team_access_repository.dart';
import 'package:horelia_negocios/features/team_access/data/services/demo_team_access_service.dart';
import 'package:horelia_negocios/features/team_access/domain/entities/team_access.dart';
import 'package:horelia_negocios/features/team_access/domain/repositories/team_access_repository.dart';
import 'package:horelia_negocios/features/team_access/domain/use_cases/invite_new_professional.dart';
import 'package:horelia_negocios/features/team_access/ui/view_models/team_access_state.dart';
import 'package:horelia_negocios/features/team_access/ui/view_models/team_access_view_model.dart';
import 'package:mocktail/mocktail.dart';

class _MockTeam extends Mock implements SalonTeamRepository;

class _MockAccess extends Mock implements TeamAccessRepository;

const TeamAccessEntry _carla = TeamAccessEntry(
  displayName: 'Carla Souza',
  access: TeamAccessStatus.active,
  membershipId: 'm-carla',
  role: MembershipRole.professional,
  staffMemberId: 'carla',
);

// Spec 010, T081: the team access (FR-014 to FR-021, FR-059 to FR-062).
void main() {
  setUpAll(() {
    registerFallbackValue(const StaffDraft());
    registerFallbackValue(MembershipRole.manager);
  });

  group('TeamAccessMapper', () {
    test('a link for no record is named by who accepted it', () {
      final entries = TeamAccessMapper.listFromJson([
        {
          'role': 'manager',
          'access': 'awaiting',
          'invitation': {
            'id': 'i3',
            'email_masked': null,
            'acceptor_name': 'Renata Lopes',
            'acceptor_email': 'renata@email.com',
          },
        },
        {
          'role': 'manager',
          'access': 'awaiting',
          'invitation': {'id': 'i4', 'acceptor_email': 'sem.nome@email.com'},
        },
      ]);
      expect(entries.map((e) => e.displayName), [
        'Renata Lopes',
        'sem.nome@email.com',
      ]);
      expect(
        entries.first.invitation,
        const TeamInvitation(
          id: 'i3',
          acceptorName: 'Renata Lopes',
          acceptorEmail: 'renata@email.com',
        ),
      );
      expect(entries.first.invitation, isNot(entries.last.invitation));
    });

    test('reads the four situations and the invitation', () {
      final entries = TeamAccessMapper.listFromJson([
        {
          'display_name': 'Bianca',
          'access': 'awaiting',
          'role': 'professional',
          'staff_member_id': 's1',
          'invitation': {
            'id': 'i1',
            'expires_at': '2026-12-10T03:00:00Z',
            'email_masked': 'bi•••@email.com',
            'email_failed': true,
            'acceptor_name': 'Bianca Reis',
            'acceptor_email': 'bianca.reis@email.com',
          },
        },
        {'display_name': 'Sem situação'},
        {'access': 'none'},
        {'display_name': 'Eu', 'access': 'active', 'is_me': true},
        // An invitation by e-mail to someone with no record (migration M2).
        {
          'role': 'manager',
          'access': 'invited',
          'invitation': {
            'id': 'i2',
            'expires_at': '2026-12-14T22:09:11.944766+00:00',
            'email_failed': false,
            'email_masked': 'r***@horelia.test',
          },
          'display_name': null,
          'membership_id': null,
          'staff_member_id': null,
        },
      ]);
      expect(entries, hasLength(3));
      expect(entries.last.displayName, 'r***@horelia.test');
      expect(entries.last.role, MembershipRole.manager);
      final bianca = entries.first;
      expect(bianca.access, TeamAccessStatus.awaiting);
      expect(bianca.invitation?.emailFailed, isTrue);
      expect(bianca.invitation?.expiresAt, DateTime.utc(2026, 12, 10, 3));
      expect(bianca.invitation?.acceptorName, 'Bianca Reis');
      expect(bianca.invitation?.acceptorEmail, 'bianca.reis@email.com');
      expect(bianca.invitation.toString(), 'TeamInvitation(***)');
      expect(entries[1].isMe, isTrue);
      expect(TeamAccessMapper.listFromJson(null), isEmpty);
      for (final value in [
        'none',
        'invited',
        'awaiting',
        'active',
        'inactive',
      ]) {
        expect(TeamAccessMapper.accessOf(value), isNotNull);
      }
    });

    test('reads the invitation made', () {
      expect(
        TeamAccessMapper.inviteFromJson([
          {'invitation_id': 'i1', 'token': 't'},
        ]),
        const InviteResult(invitationId: 'i1', token: 't'),
      );
      expect(
        TeamAccessMapper.inviteFromJson({'invitation_id': 'i2'}).token,
        isNull,
      );
      expect(() => TeamAccessMapper.inviteFromJson([]), throwsFormatException);
      expect(
        const InviteResult(invitationId: 'x').toString(),
        'InviteResult(***)',
      );
      for (final role in MembershipRole.values) {
        expect(TeamAccessMapper.roleName(role), role.name);
      }
    });
  });

  group('the demonstration', () {
    late SupabaseTeamAccessRepository repository;

    setUp(
      () => repository = SupabaseTeamAccessRepository(
        DemoTeamAccessService(clock: FixedClock(DateTime.utc(2026, 12, 7))),
      ),
    );

    test('the owner reads it; the others are refused', () async {
      final entries = (await repository.list(DemoIds.belaFlor)).valueOrNull!;
      expect(
        entries.map((e) => e.access).toSet(),
        TeamAccessStatus.values.toSet()..remove(TeamAccessStatus.inactive),
      );
      expect(
        (await repository.list(DemoIds.dalia)).failureOrNull,
        isA<PermissionFailure>(),
      );
      expect((await repository.list(DemoIds.lirio)).valueOrNull, hasLength(1));
    });

    test('invite, confirm, decline, resend, cancel', () async {
      final link = await repository.invite(
        DemoIds.belaFlor,
        role: MembershipRole.manager,
      );
      expect(link.valueOrNull?.token, isNotNull);
      final email = await repository.invite(
        DemoIds.belaFlor,
        role: MembershipRole.professional,
        email: ' Ana@Email.com ',
        staffMemberId: DemoIds.anaPaula,
      );
      expect(email.valueOrNull, isNotNull);
      expect(
        (await repository.invite(
          DemoIds.belaFlor,
          role: MembershipRole.professional,
        )).failureOrNull,
        isA<ConflictFailure>().having(
          (f) => f.code,
          'code',
          'staff_member_required',
        ),
      );
      expect(await repository.confirm('i-bianca'), isA<Success<void>>());
      expect(
        await repository.resend('i-juliana'),
        isA<Success<InviteResult>>(),
      );
      final list = (await repository.list(DemoIds.belaFlor)).valueOrNull!;
      final juliana = list.firstWhere(
        (e) => e.displayName == 'Juliana Martins',
      );
      expect(
        await repository.cancel(juliana.invitation!.id),
        isA<Success<void>>(),
      );
      expect(await repository.decline('i-nada'), isA<Failure<void>>());
      final manager = list.firstWhere(
        (e) =>
            e.displayName == 'manager' ||
            e.access == TeamAccessStatus.invited && e.staffMemberId == null,
      );
      expect(
        await repository.cancel(manager.invitation!.id),
        isA<Success<void>>(),
      );
    });

    test('roles, access and leaving', () async {
      expect(
        await repository.changeRole('m-renata', MembershipRole.owner),
        isA<Success<void>>(),
      );
      expect(
        (await repository.changeRole(
          'm-marina',
          MembershipRole.manager,
        )).failureOrNull,
        isA<ConflictFailure>().having((f) => f.code, 'code', 'last_owner'),
      );
      expect(await repository.deactivate('m-carla'), isA<Success<void>>());
      expect(
        (await repository.deactivate('m-marina')).failureOrNull,
        isA<ConflictFailure>(),
      );
      expect(await repository.reactivate('m-carla'), isA<Success<void>>());
      expect(
        (await repository.leave(DemoIds.belaFlor)).failureOrNull,
        isA<ConflictFailure>().having((f) => f.code, 'code', 'last_owner'),
      );
      expect(await repository.leave(DemoIds.dalia), isA<Success<void>>());
      expect(
        (await repository.reactivate('m-x')).failureOrNull,
        isA<NotFoundFailure>(),
      );
    });
  });

  group('InviteNewProfessional', () {
    test('creates the record first, then invites linked to it', () async {
      final team = _MockTeam();
      final access = _MockAccess();
      when(() => team.save('s1', any()))
          .thenAnswer((_) async => const Success('new-staff'));
      when(
        () => access.invite(
          's1',
          role: MembershipRole.professional,
          email: 'a@b.com',
          staffMemberId: 'new-staff',
        ),
      ).thenAnswer((_) async => const Success(InviteResult(invitationId: 'i')));
      final result = await InviteNewProfessional(team, access)(
        's1',
        name: ' Duda ',
        email: 'a@b.com',
      );
      expect(result.valueOrNull?.invitationId, 'i');
      final draft =
          verify(() => team.save('s1', captureAny())).captured.single
              as StaffDraft;
      expect(draft.displayName, 'Duda');
    });

    test('the limit of the plan stops it before any invitation', () async {
      final team = _MockTeam();
      final access = _MockAccess();
      when(() => team.save('s1', any())).thenAnswer(
        (_) async =>
            const Failure(ConflictFailure(code: 'staff_limit_reached')),
      );
      final result = await InviteNewProfessional(team, access)(
        's1',
        name: 'Duda',
      );
      expect(result.failureOrNull, isA<ConflictFailure>());
      verifyZeroInteractions(access);
    });
  });

  group('TeamAccessViewModel', () {
    late _MockAccess repository;
    late _MockTeam team;

    setUp(() {
      repository = _MockAccess();
      team = _MockTeam();
      when(() => repository.list('s1'))
          .thenAnswer((_) async => const Success([_carla]));
    });

    TeamAccessViewModel build() => TeamAccessViewModel(
      repository,
      InviteNewProfessional(team, repository),
      establishmentId: 's1',
    );

    const awaiting = TeamAccessEntry(
      displayName: 'Bianca Reis',
      access: TeamAccessStatus.awaiting,
      staffMemberId: 's9',
      invitation: TeamInvitation(
        id: 'i9',
        acceptorName: 'Bianca Reis',
        acceptorEmail: 'bianca.reis@email.com',
      ),
    );

    blocTest<TeamAccessViewModel, TeamAccessState>(
      'who accepted by the link reaches the screen (US-103 scenario 5)',
      build: () {
        when(() => repository.list('s1'))
            .thenAnswer((_) async => const Success([_carla, awaiting]));
        return build();
      },
      act: (vm) => vm.load(),
      expect: () => const [
        TeamAccessState.loading(),
        TeamAccessState.ready([_carla, awaiting]),
      ],
      verify: (vm) {
        final state = vm.state as TeamAccessReady;
        expect(
          state.entries.last.invitation?.acceptorEmail,
          'bianca.reis@email.com',
        );
      },
    );

    blocTest<TeamAccessViewModel, TeamAccessState>(
      'an invitation by link keeps the link; a second action waits',
      build: () {
        when(
          () => repository.invite(
            's1',
            role: MembershipRole.manager,
            email: any(named: 'email'),
            staffMemberId: any(named: 'staffMemberId'),
          ),
        ).thenAnswer(
          (_) async =>
              const Success(InviteResult(invitationId: 'i', token: 't')),
        );
        return build();
      },
      act: (vm) async {
        await vm.load();
        final first = vm.invite(role: MembershipRole.manager);
        await vm.remove(_carla);
        await first;
      },
      expect: () => const [
        TeamAccessState.loading(),
        TeamAccessState.ready([_carla]),
        TeamAccessState.ready([_carla], busy: true),
        TeamAccessState.ready(
          [_carla],
          done: TeamDone.invitedByLink,
          link: InviteResult(invitationId: 'i', token: 't'),
        ),
      ],
    );

    blocTest<TeamAccessViewModel, TeamAccessState>(
      'a new professional is created first; a refusal says why',
      build: () {
        when(() => team.save('s1', any())).thenAnswer(
          (_) async =>
              const Failure(ConflictFailure(code: 'staff_limit_reached')),
        );
        return build();
      },
      act: (vm) async {
        await vm.load();
        await vm.invite(
          role: MembershipRole.professional,
          email: 'duda@email.com',
          newName: 'Duda',
        );
      },
      skip: 3,
      expect: () => const [
        TeamAccessState.ready([
          _carla,
        ], refusal: ConflictFailure(code: 'staff_limit_reached')),
      ],
    );

    // Audit A3: the pace of 2 minutes per e-mail and the ceiling of the day.
    blocTest<TeamAccessViewModel, TeamAccessState>(
      'an invitation sent a moment ago is refused, and nothing is read again',
      build: () {
        when(
          () => repository.invite(
            's1',
            role: MembershipRole.manager,
            email: 'julia@email.com',
            staffMemberId: any(named: 'staffMemberId'),
          ),
        ).thenAnswer(
          (_) async =>
              const Failure(ConflictFailure(code: 'invitation_sent_recently')),
        );
        return build();
      },
      act: (vm) async {
        await vm.load();
        await vm.invite(role: MembershipRole.manager, email: 'julia@email.com');
      },
      expect: () => const [
        TeamAccessState.loading(),
        TeamAccessState.ready([_carla]),
        TeamAccessState.ready([_carla], busy: true),
        TeamAccessState.ready([
          _carla,
        ], refusal: ConflictFailure(code: 'invitation_sent_recently')),
      ],
      verify: (_) => verify(() => repository.list('s1')).called(1),
    );

    blocTest<TeamAccessViewModel, TeamAccessState>(
      'sending again past the limit of the day is refused',
      build: () {
        when(() => repository.resend('i')).thenAnswer(
          (_) async =>
              const Failure(ConflictFailure(code: 'invitation_daily_limit')),
        );
        return build();
      },
      act: (vm) async {
        await vm.load();
        await vm.resend(
          const TeamAccessEntry(
            displayName: 'Bianca',
            access: TeamAccessStatus.invited,
            invitation: TeamInvitation(id: 'i'),
          ),
        );
      },
      skip: 3,
      expect: () => const [
        TeamAccessState.ready([
          _carla,
        ], refusal: ConflictFailure(code: 'invitation_daily_limit')),
      ],
      verify: (_) => verify(() => repository.list('s1')).called(1),
    );

    blocTest<TeamAccessViewModel, TeamAccessState>(
      'every action reads the list again and says what went through',
      build: () {
        when(() => repository.deactivate('m-carla'))
            .thenAnswer((_) async => const Success(null));
        when(() => repository.reactivate('m-carla'))
            .thenAnswer((_) async => const Success(null));
        when(() => repository.changeRole('m-carla', MembershipRole.manager))
            .thenAnswer((_) async => const Success(null));
        when(() => repository.confirm('i'))
            .thenAnswer((_) async => const Success(null));
        when(() => repository.decline('i'))
            .thenAnswer((_) async => const Success(null));
        when(() => repository.cancel('i'))
            .thenAnswer((_) async => const Success(null));
        when(() => repository.resend('i')).thenAnswer(
          (_) async => const Success(InviteResult(invitationId: 'j')),
        );
        return build();
      },
      act: (vm) async {
        const invited = TeamAccessEntry(
          displayName: 'Bianca',
          access: TeamAccessStatus.awaiting,
          invitation: TeamInvitation(id: 'i'),
        );
        await vm.load();
        await vm.remove(_carla);
        await vm.restore(_carla);
        await vm.changeRole(_carla, MembershipRole.manager);
        await vm.changeRole(_carla, MembershipRole.professional);
        await vm.confirm(invited);
        await vm.decline(invited);
        await vm.cancel(invited);
        await vm.resend(invited);
        await vm.cancel(_carla);
        await vm.remove(invited);
      },
      verify: (vm) {
        final state = vm.state as TeamAccessReady;
        expect(state.done, TeamDone.resent);
        expect(state.link, const InviteResult(invitationId: 'j'));
        verify(() => repository.list('s1')).called(8);
      },
    );

    blocTest<TeamAccessViewModel, TeamAccessState>(
      "the team is the owner's; a failure to read",
      build: () {
        final answers = <Result<List<TeamAccessEntry>>>[
          const Failure(PermissionFailure()),
          const Failure(NetworkFailure()),
        ];
        when(() => repository.list('s1'))
            .thenAnswer((_) async => answers.removeAt(0));
        return build();
      },
      act: (vm) async {
        await vm.load();
        await vm.load();
      },
      expect: () => const [
        TeamAccessState.loading(),
        TeamAccessState.ownerOnly(),
        TeamAccessState.loading(),
        TeamAccessState.failure(NetworkFailure()),
      ],
    );
  });
}
