import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/agenda/domain/repositories/salon_agenda_repository.dart';
import 'package:horelia_negocios/features/salon_changes/domain/entities/change_preview.dart';
import 'package:horelia_negocios/features/salon_changes/domain/entities/schedule_change.dart';
import 'package:horelia_negocios/features/salon_changes/domain/repositories/change_preview_repository.dart';
import 'package:horelia_negocios/features/team/domain/entities/staff_draft.dart';
import 'package:horelia_negocios/features/team/domain/entities/staff_member.dart';
import 'package:horelia_negocios/features/team/domain/entities/staff_week.dart';
import 'package:horelia_negocios/features/team/domain/repositories/salon_team_repository.dart';
import 'package:horelia_negocios/features/team/domain/use_cases/deactivate_staff_member.dart';
import 'package:horelia_negocios/features/team/domain/use_cases/erase_staff_member_data.dart';
import 'package:mocktail/mocktail.dart';

import '../team_fixtures.dart';

class _MockTeam extends Mock implements SalonTeamRepository;

class _MockPreviews extends Mock implements ChangePreviewRepository;

class _MockAgenda extends Mock implements SalonAgendaRepository;

void main() {
  setUpAll(() => registerFallbackValue(const StaffDeactivateChange('x')));

  group('PlanUsage', () {
    test('full at the limit and over it, never without a limit', () {
      expect(florRoom.full, isFalse);
      expect(florFull.full, isTrue);
      expect(florFull.over, isFalse);
      const fourOfThree = PlanUsage(
        code: 'flor',
        name: 'Flor',
        activeStaff: 4,
        maxActiveStaff: 3,
      );
      expect(fourOfThree.full, isTrue);
      expect(fourOfThree.over, isTrue);
      const jardim = PlanUsage(code: 'jardim', name: 'Jardim', activeStaff: 9);
      expect(jardim.full, isFalse);
      expect(jardim.over, isFalse);
    });

    test('equality', () {
      expect(
        florFull,
        const PlanUsage(
          code: 'flor',
          name: 'Flor',
          activeStaff: 3,
          maxActiveStaff: 3,
          next: NextPlan(code: 'buque', name: 'Buquê', maxActiveStaff: 5),
        ),
      );
      expect(florFull.hashCode, isNot(florRoom.hashCode));
      expect(florFull == florRoom, isFalse);
    });
  });

  group('SalonTeam', () {
    test('active, inactive, me and byId', () {
      final salon = team(
        staff: [
          ana,
          ju,
          const StaffMember(id: 'me', displayName: 'Marina', isMe: true),
        ],
      );
      expect(salon.active.map((m) => m.id), ['st1', 'me']);
      expect(salon.inactive.map((m) => m.id), ['st3']);
      expect(salon.me?.id, 'me');
      expect(salon.byId('st3'), ju);
      expect(salon.byId('nope'), isNull);
      expect(salon.isEmpty, isFalse);
      expect(team(staff: const []).isEmpty, isTrue);
      expect(team(staff: const []).me, isNull);
    });

    test('equality by value', () {
      expect(team(), team());
      expect(team().hashCode, team().hashCode);
      expect(team() == team(staff: const [ana]), isFalse);
      expect(team() == team(canEdit: false), isFalse);
    });
  });

  group('StaffMember', () {
    test('data erased and equality', () {
      expect(ana.dataErased, isFalse);
      final erased = StaffMember(
        id: 'x',
        displayName: 'X',
        dataErasedAt: DateTime.utc(2026),
      );
      expect(erased.dataErased, isTrue);
      expect(ana == bia, isFalse);
      expect(
        const StaffPhoto(path: 'a', smallPath: 'b'),
        const StaffPhoto(path: 'a', smallPath: 'b'),
      );
      expect(
        const StaffPhoto(path: 'a').hashCode,
        const StaffPhoto(path: 'a').hashCode,
      );
    });
  });

  group('StaffDraft', () {
    test('of a member, copyWith and equality', () {
      final draft = StaffDraft.of(ana);
      expect(draft.id, 'st1');
      expect(draft.displayName, 'Ana Paula');
      expect(draft.roleLong, 'Coloração e mechas');
      expect(StaffDraft.of(bia).bio, '');
      final changed = draft.copyWith(bio: 'Nova');
      expect(changed.bio, 'Nova');
      expect(changed.id, 'st1');
      expect(changed == draft, isFalse);
      expect(draft.copyWith(), draft);
      expect(draft.copyWith().hashCode, draft.hashCode);
    });
  });

  test('StaffWeek.of keeps the ranges of a day, in order', () {
    final lines = [
      hours(3, '13:00', '20:00'),
      hours(1, '09:00', '12:00'),
      hours(3, '09:00', '12:00'),
    ];
    expect(StaffWeek.of(lines, 3), [
      hours(3, '09:00', '12:00'),
      hours(3, '13:00', '20:00'),
    ]);
    expect(StaffWeek.of(lines, 0), isEmpty);
  });

  group('DeactivateStaffMember', () {
    late _MockTeam repository;
    late _MockPreviews previews;
    late _MockAgenda agenda;
    late DeactivateStaffMember deactivate;

    setUp(() {
      repository = _MockTeam();
      previews = _MockPreviews();
      agenda = _MockAgenda();
      deactivate = DeactivateStaffMember(repository, previews, agenda);
    });

    test('previews, deactivates and cancels the chosen ones', () async {
      const preview = ChangePreview(
        kind: ChangeKind.staffDeactivate,
        appointmentsCount: 4,
      );
      when(() => previews.preview('e', any()))
          .thenAnswer((_) async => const Success(preview));
      when(() => repository.setActive('st1', active: false))
          .thenAnswer((_) async => const Success(null));
      when(() => agenda.cancelBySalon('a1', 'saiu'))
          .thenAnswer((_) async => const Success(null));

      expect((await deactivate.preview('e', 'st1')).valueOrNull, preview);
      final asked = verify(() => previews.preview('e', captureAny())).captured;
      expect((asked.single as StaffDeactivateChange).staffMemberId, 'st1');
      expect(
        DeactivateStaffMember.change('st1').kind,
        ChangeKind.staffDeactivate,
      );
      expect((await deactivate('st1')).isSuccess, isTrue);
      expect((await deactivate.cancel('a1', 'saiu')).isSuccess, isTrue);
    });
  });

  group('EraseStaffMemberData', () {
    late _MockTeam repository;
    final reports = <(String, AppFailure)>[];

    setUp(() {
      repository = _MockTeam();
      reports.clear();
    });

    EraseStaffMemberData build() => EraseStaffMemberData(
      repository,
      report: (code, failure) => reports.add((code, failure)),
    );

    test('erases, then removes the files', () async {
      when(() => repository.eraseData('st3'))
          .thenAnswer((_) async => const Success(['a.jpg', 'a.sm.jpg']));
      when(() => repository.removeFiles(['a.jpg', 'a.sm.jpg']))
          .thenAnswer((_) async => const Success(null));
      expect((await build()('st3')).isSuccess, isTrue);
      verify(() => repository.removeFiles(['a.jpg', 'a.sm.jpg'])).called(1);
      expect(reports, isEmpty);
    });

    test('nothing to remove: no call to the storage', () async {
      when(() => repository.eraseData('st3'))
          .thenAnswer((_) async => const Success(<String>[]));
      expect((await build()('st3')).isSuccess, isTrue);
      verifyNever(() => repository.removeFiles(any()));
    });

    test(
      'a failure of the storage does not undo; reported without paths',
      () async {
        when(() => repository.eraseData('st3'))
            .thenAnswer((_) async => const Success(['secret/path.jpg']));
        when(() => repository.removeFiles(any()))
            .thenAnswer((_) async => const Failure(NetworkFailure()));
        expect((await build()('st3')).isSuccess, isTrue);
        expect(reports.single.$1, EraseStaffMemberData.storageFailureCode);
        expect(reports.single.$1.contains('path'), isFalse);
        expect(reports.single.$2, const NetworkFailure());
      },
    );

    test('the refusal of the database comes back, nothing removed', () async {
      when(() => repository.eraseData('st1')).thenAnswer(
        (_) async =>
            const Failure(ConflictFailure(code: 'staff_member_active')),
      );
      final result = await build()('st1');
      expect(
        result.failureOrNull,
        const ConflictFailure(code: 'staff_member_active'),
      );
      verifyNever(() => repository.removeFiles(any()));
    });

    test('without a reporter, a storage failure is only swallowed', () async {
      when(() => repository.eraseData('st3'))
          .thenAnswer((_) async => const Success(['a.jpg']));
      when(() => repository.removeFiles(any()))
          .thenAnswer((_) async => const Failure(ServerFailure()));
      expect((await EraseStaffMemberData(repository)('st3')).isSuccess, isTrue);
    });
  });
}
