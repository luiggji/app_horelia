import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/demo/demo_ids.dart';
import 'package:horelia_negocios/features/team/data/mappers/salon_team_mapper.dart';
import 'package:horelia_negocios/features/team/data/models/salon_team_dto.dart';
import 'package:horelia_negocios/features/team/data/repositories/supabase_salon_team_repository.dart';
import 'package:horelia_negocios/features/team/data/services/demo_salon_team_service.dart';
import 'package:horelia_negocios/features/team/data/services/salon_team_service.dart';
import 'package:horelia_negocios/features/team/domain/entities/staff_draft.dart';
import 'package:horelia_negocios/features/team/domain/entities/staff_member.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../team_fixtures.dart';

class _MockService extends Mock implements SalonTeamService;

PostgrestException _refusal(String code, {String? detail}) =>
    PostgrestException(message: code, code: 'P0001', details: detail);

void main() {
  group('mapper', () {
    test('the team in the order of position, odd rows left out', () {
      final salon = SalonTeamMapper.team(
        SalonTeamDto.fromJson(salonTeamAnswer),
      );
      expect(salon.canEdit, isTrue);
      expect(salon.canManageTimeOff, isTrue);
      expect(salon.plan, florFull);
      expect(salon.staff.map((m) => m.displayName), ['Lívia', 'Ana', 'Paula']);
      final paula = salon.byId('f103')!;
      expect(paula.access, StaffAccess.linked);
      expect(
        paula.photo,
        const StaffPhoto(path: 'p.jpg', smallPath: 'p.sm.jpg'),
      );
      expect(paula.serviceIds, ['s104', 's105']);
      expect(paula.roleLong, 'Manicure e nail designer');
      expect(paula.canEditProfile, isTrue);
      expect(salon.me?.displayName, 'Lívia');
      final erased = salon.byId('f102')!;
      expect(erased.active, isFalse);
      expect(erased.access, StaffAccess.none);
      expect(erased.dataErasedAt, DateTime.utc(2026, 1, 12, 15));
      expect(erased.bio, isNull);
    });

    test('one record comes as an object', () {
      final salon = SalonTeamMapper.team(
        SalonTeamDto.fromJson(salonTeamMemberAnswer),
      );
      expect(salon.staff.single.access, StaffAccess.noAccess);
      expect(salon.staff.single.portfolioCount, 0);
    });

    test('an answer without plan, without staff', () {
      final salon = SalonTeamMapper.team(SalonTeamDto.fromJson(const {}));
      expect(salon.plan, isNull);
      expect(salon.isEmpty, isTrue);
      expect(salon.canEdit, isFalse);
      // A plan without the next one, the largest.
      final plan = SalonTeamMapper.plan(
        PlanUsageDto.fromJson(const {
          'code': 'jardim',
          'name': 'Jardim',
          'active_staff': 7,
          'max_active_staff': null,
          'next': null,
        }),
      );
      expect(plan?.maxActiveStaff, isNull);
      expect(plan?.next, isNull);
      expect(SalonTeamMapper.plan(PlanUsageDto.fromJson(const {})), isNull);
    });

    test('the draft and the profile, trimmed, without the name for her', () {
      const draft = StaffDraft(
        id: 'f1',
        displayName: '  Paula ',
        roleShort: ' Manicure ',
        bio: '   ',
      );
      expect(SalonTeamMapper.draft(draft), {
        'id': 'f1',
        'display_name': 'Paula',
        'role_short': 'Manicure',
        'role_long': null,
        'bio': null,
      });
      expect(
        SalonTeamMapper.draft(const StaffDraft(displayName: 'Ana')),
        isNot(contains('id')),
      );
      expect(SalonTeamMapper.profile(draft), {
        'role_short': 'Manicure',
        'role_long': null,
        'bio': null,
      });
    });

    test('the files of erase_staff_member_data', () {
      expect(SalonTeamMapper.paths(['a.jpg', 'a.sm.jpg']), [
        'a.jpg',
        'a.sm.jpg',
      ]);
      expect(SalonTeamMapper.paths(null), isEmpty);
    });

    test('the week of one professional in the salon zone', () {
      final value = SalonTeamMapper.week(salonScheduleAnswer, 'f103');
      expect(value.zone.name, 'America/Manaus');
      expect(value.canEdit, isTrue);
      expect(value.businessHours, [
        hours(1, '09:00', '12:00'),
        hours(1, '13:00', '19:00'),
        hours(6, '08:00', '14:00'),
      ]);
      expect(value.workSchedule, [hours(6, '08:00', '12:00')]);
      final none = SalonTeamMapper.week(const {'timezone': 'Nowhere/X'}, 'x');
      expect(none.zone, EstablishmentTimeZone.saoPaulo);
      expect(none.workSchedule, isEmpty);
      expect(
        SalonTeamMapper.week(const {}, 'x').zone,
        EstablishmentTimeZone.saoPaulo,
      );
    });
  });

  group('repository', () {
    late _MockService service;
    late SupabaseSalonTeamRepository repository;

    setUp(() {
      service = _MockService();
      repository = SupabaseSalonTeamRepository(service);
    });

    test('load and loadMember', () async {
      when(() => service.getSalonTeam('e'))
          .thenAnswer((_) async => salonTeamAnswer);
      when(() => service.getSalonTeam('e', staffMemberId: 'f103'))
          .thenAnswer((_) async => salonTeamMemberAnswer);
      when(() => service.getSalonTeam('e', staffMemberId: 'other'))
          .thenAnswer((_) async => salonTeamMemberAnswer);
      expect((await repository.load('e')).valueOrNull?.staff, hasLength(3));
      expect(
        (await repository.loadMember('e', 'f103')).valueOrNull?.byId('f103'),
        isNotNull,
      );
      // Of another salon: not in the answer.
      expect(
        (await repository.loadMember('e', 'other')).failureOrNull,
        isA<NotFoundFailure>(),
      );
    });

    test('a refusal keeps the detail of the database', () async {
      when(() => service.saveStaffMember('e', any()))
          .thenThrow(_refusal('text_too_long', detail: 'bio'));
      final result = await repository.save(
        'e',
        const StaffDraft(displayName: 'Paula'),
      );
      expect(
        result.failureOrNull,
        const ConflictFailure(code: 'text_too_long', detail: 'bio'),
      );
      when(() => service.setStaffMemberActive('f', active: true))
          .thenThrow(_refusal('staff_limit_reached', detail: 'buque'));
      expect(
        (await repository.setActive('f', active: true)).failureOrNull,
        const ConflictFailure(code: 'staff_limit_reached', detail: 'buque'),
      );
      when(() => service.eraseStaffMemberData('f'))
          .thenThrow(_refusal('staff_member_active'));
      expect(
        (await repository.eraseData('f')).failureOrNull,
        const ConflictFailure(code: 'staff_member_active'),
      );
    });

    test('the writes go to their functions', () async {
      when(() => service.saveStaffMember('e', any()))
          .thenAnswer((_) async => 'new');
      when(() => service.addMeAsStaffMember('e', any()))
          .thenAnswer((_) async => 'me');
      when(() => service.updateStaffProfile('f', any()))
          .thenAnswer((_) async {});
      when(() => service.setStaffServices('f', ['s1']))
          .thenAnswer((_) async {});
      when(() => service.reorderStaffMembers('e', ['b', 'a']))
          .thenAnswer((_) async {});
      when(() => service.eraseStaffMemberData('f'))
          .thenAnswer((_) async => ['x.jpg']);
      when(() => service.removeFiles(['x.jpg'])).thenAnswer((_) async {});
      const draft = StaffDraft(displayName: 'Paula');
      expect((await repository.save('e', draft)).valueOrNull, 'new');
      expect((await repository.addMe('e', draft)).valueOrNull, 'me');
      expect((await repository.updateProfile('f', draft)).isSuccess, isTrue);
      expect((await repository.setServices('f', ['s1'])).isSuccess, isTrue);
      expect((await repository.reorder('e', ['b', 'a'])).isSuccess, isTrue);
      expect((await repository.eraseData('f')).valueOrNull, ['x.jpg']);
      expect((await repository.removeFiles(['x.jpg'])).isSuccess, isTrue);
      // An id that is not text.
      when(() => service.saveStaffMember('e', any()))
          .thenAnswer((_) async => 42);
      expect((await repository.save('e', draft)).isFailure, isTrue);
    });

    test('the schedule source reads and saves the week', () async {
      final source = SupabaseStaffScheduleSource(service);
      when(() => service.getSalonSchedule('e', staffMemberId: 'f103'))
          .thenAnswer((_) async => salonScheduleAnswer);
      when(() => service.setWorkSchedule('f103', any()))
          .thenAnswer((_) async {});
      final value = (await source.load('e', 'f103')).valueOrNull!;
      expect(value.workSchedule, [hours(6, '08:00', '12:00')]);
      expect(
        (await source.save('f103', [hours(6, '08:00', '12:00')])).isSuccess,
        isTrue,
      );
      verify(
        () => service.setWorkSchedule('f103', [
          {'weekday': 6, 'starts_at': '08:00', 'ends_at': '12:00'},
        ]),
      ).called(1);
    });
  });

  group('demonstration', () {
    late SupabaseSalonTeamRepository repository;
    late SupabaseStaffScheduleSource schedule;

    setUp(() {
      final service = DemoSalonTeamService();
      repository = SupabaseSalonTeamRepository(service);
      schedule = SupabaseStaffScheduleSource(service);
    });

    test('Bela Flor: the owner, plan Flor full', () async {
      final salon = (await repository.load(DemoIds.belaFlor)).valueOrNull!;
      expect(salon.canEdit, isTrue);
      expect(salon.plan?.full, isTrue);
      expect(salon.inactive.single.displayName, 'Juliana');
      // A new one does not fit; reactivating neither.
      expect(
        (await repository.save(
          DemoIds.belaFlor,
          const StaffDraft(displayName: 'Paula'),
        )).failureOrNull,
        const ConflictFailure(code: 'staff_limit_reached'),
      );
      expect(
        (await repository.setActive(
          DemoIds.juliana,
          active: true,
        )).failureOrNull,
        const ConflictFailure(code: 'staff_limit_reached', detail: 'buque'),
      );
      // Deactivating frees a place.
      await repository.setActive(DemoIds.carla, active: false);
      final id = (await repository.save(
        DemoIds.belaFlor,
        const StaffDraft(displayName: 'Paula', roleShort: 'Manicure'),
      )).valueOrNull!;
      expect(
        (await repository.loadMember(
          DemoIds.belaFlor,
          id,
        )).valueOrNull?.byId(id)?.roleShort,
        'Manicure',
      );
    });

    test('Bela Flor: edit, services, order, add me, erase', () async {
      await repository.save(
        DemoIds.belaFlor,
        StaffDraft.of(
          const StaffMember(id: DemoIds.bianca, displayName: 'Bianca'),
        ).copyWith(bio: 'Nova'),
      );
      await repository.setServices(DemoIds.bianca, [DemoIds.manicure]);
      await repository.updateProfile(
        DemoIds.bianca,
        const StaffDraft(roleShort: 'Nail designer'),
      );
      var salon = (await repository.load(DemoIds.belaFlor)).valueOrNull!;
      final bianca = salon.byId(DemoIds.bianca)!;
      expect(bianca.serviceIds, [DemoIds.manicure]);
      expect(bianca.roleShort, 'Nail designer');
      final ids = [for (final m in salon.staff) m.id].reversed.toList();
      expect(
        (await repository.reorder(DemoIds.belaFlor, ids)).isSuccess,
        isTrue,
      );
      expect(
        (await repository.reorder(
          DemoIds.belaFlor,
          ids.sublist(1),
        )).failureOrNull,
        const ConflictFailure(code: 'invalid_order'),
      );
      expect(
        (await repository.eraseData(DemoIds.anaPaula)).failureOrNull,
        const ConflictFailure(code: 'staff_member_active'),
      );
      expect(
        (await repository.eraseData(DemoIds.juliana)).valueOrNull,
        isEmpty,
      );
      expect(
        (await repository.eraseData(DemoIds.juliana)).valueOrNull,
        isEmpty,
      );
      salon = (await repository.load(DemoIds.belaFlor)).valueOrNull!;
      expect(salon.byId(DemoIds.juliana)!.dataErased, isTrue);
      expect((await repository.removeFiles(['x'])).isSuccess, isTrue);
      await repository.setActive(DemoIds.carla, active: false);
      expect(
        (await repository.addMe(
          DemoIds.belaFlor,
          const StaffDraft(displayName: 'Marina'),
        )).isSuccess,
        isTrue,
      );
      expect(
        (await repository.addMe(
          DemoIds.belaFlor,
          const StaffDraft(displayName: 'Marina'),
        )).failureOrNull,
        const ConflictFailure(code: 'account_already_linked'),
      );
      expect(
        (await repository.save(
          DemoIds.belaFlor,
          const StaffDraft(displayName: 'A'),
        )).failureOrNull,
        const ConflictFailure(code: 'invalid_display_name'),
      );
      expect(
        (await repository.save(
          DemoIds.belaFlor,
          StaffDraft(displayName: 'Ana', bio: 'x' * 301),
        )).failureOrNull,
        const ConflictFailure(code: 'text_too_long', detail: 'bio'),
      );
    });

    test('Dália: a professional sees her own record only', () async {
      final salon = (await repository.load(DemoIds.dalia)).valueOrNull!;
      expect(salon.canEdit, isFalse);
      expect(salon.me?.id, DemoIds.bianca);
      expect(salon.byId(DemoIds.anaPaula)!.bio, isNull);
      expect(
        (await repository.save(
          DemoIds.dalia,
          const StaffDraft(displayName: 'X'),
        )).failureOrNull,
        isA<PermissionFailure>(),
      );
      expect(
        (await repository.load('other')).failureOrNull,
        isA<NotFoundFailure>(),
      );
      expect(
        (await repository.loadMember(DemoIds.belaFlor, 'nobody')).failureOrNull,
        isA<NotFoundFailure>(),
      );
    });

    test('the week, as the salon hours until saved', () async {
      final before = (await schedule.load(
        DemoIds.belaFlor,
        DemoIds.bianca,
      )).valueOrNull!;
      expect(before.workSchedule, before.businessHours);
      await schedule.save(DemoIds.bianca, [hours(2, '10:00', '12:00')]);
      final after = (await schedule.load(
        DemoIds.belaFlor,
        DemoIds.bianca,
      )).valueOrNull!;
      expect(after.workSchedule, [hours(2, '10:00', '12:00')]);
    });
  });
}
