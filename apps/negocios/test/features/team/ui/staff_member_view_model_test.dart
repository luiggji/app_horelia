import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/salon_changes/domain/entities/hour_range.dart';
import 'package:horelia_negocios/features/salon_changes/domain/entities/schedule_change.dart';
import 'package:horelia_negocios/features/schedule/domain/entities/week_hours.dart';
import 'package:horelia_negocios/features/schedule/domain/repositories/salon_schedule_repository.dart';
import 'package:horelia_negocios/features/services/domain/repositories/salon_services_repository.dart';
import 'package:horelia_negocios/features/team/domain/entities/staff_draft.dart';
import 'package:horelia_negocios/features/team/domain/entities/staff_member.dart';
import 'package:horelia_negocios/features/team/domain/repositories/salon_team_repository.dart';
import 'package:horelia_negocios/features/team/domain/use_cases/deactivate_staff_member.dart';
import 'package:horelia_negocios/features/team/domain/use_cases/erase_staff_member_data.dart';
import 'package:horelia_negocios/features/team/ui/view_models/staff_member_state.dart';
import 'package:horelia_negocios/features/team/ui/view_models/staff_member_view_model.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/recording_analytics.dart';
import '../team_fixtures.dart';

class _MockTeam extends Mock implements SalonTeamRepository;

class _MockServices extends Mock implements SalonServicesRepository;

class _MockSchedule extends Mock implements SalonScheduleRepository;

class _MockDeactivate extends Mock implements DeactivateStaffMember;

class _MockErase extends Mock implements EraseStaffMemberData;

void main() {
  late _MockTeam repository;
  late _MockServices services;
  late _MockSchedule schedule;
  late _MockDeactivate deactivate;
  late _MockErase erase;
  late RecordingAnalytics analytics;

  setUpAll(() {
    registerFallbackValue(const StaffDraft());
    registerFallbackValue(WeekHours.closed);
  });

  void answer(SalonTeam salon, {Result<dynamic>? weekResult}) {
    when(() => repository.loadMember('e', any()))
        .thenAnswer((_) async => Success(salon));
    when(() => repository.load('e')).thenAnswer((_) async => Success(salon));
    when(() => schedule.load('e', staffMemberId: any(named: 'staffMemberId')))
        .thenAnswer((_) async => Success(week()));
  }

  setUp(() {
    repository = _MockTeam();
    services = _MockServices();
    schedule = _MockSchedule();
    deactivate = _MockDeactivate();
    erase = _MockErase();
    analytics = RecordingAnalytics();
    when(() => services.load('e'))
        .thenAnswer((_) async => Success(staffServices()));
    answer(team());
  });

  StaffMemberViewModel build({String? id = 'st1'}) => StaffMemberViewModel(
    repository,
    services,
    schedule,
    deactivate,
    erase,
    establishmentId: 'e',
    staffMemberId: id,
    analytics: analytics,
  );

  Future<StaffMemberViewModel> opened({String? id = 'st1'}) async {
    final viewModel = build(id: id);
    addTearDown(viewModel.close);
    await viewModel.open();
    return viewModel;
  }

  StaffMemberEditing editing(StaffMemberViewModel viewModel) =>
      viewModel.state as StaffMemberEditing;

  /// The work schedule typed, as it would be saved.
  List<HourRange> typed(StaffMemberViewModel viewModel) =>
      editing(viewModel).form.weekDraft?.toWeek()?.ranges ?? const [];

  group('opening', () {
    test('a saved professional, with services and week', () async {
      final viewModel = await opened();
      final form = editing(viewModel).form;
      expect(form.member, ana);
      expect(form.draft, StaffDraft.of(ana));
      expect(form.serviceIds, {'s1', 's2'});
      expect(form.services, isNotNull);
      expect(form.weekDraft?.toWeek()?.ranges, [hours(2, '09:00', '19:00')]);
      expect(form.weekInitial, WeekHours([hours(2, '09:00', '19:00')]));
      expect(form.isNew, isFalse);
      expect(form.canEdit, isTrue);
      expect(form.own, isFalse);
      expect(form.dirty, isFalse);
      expect(viewModel.dirty, isFalse);
      expect(viewModel.pendingChange, isNull);
    });

    test('of another salon: not found', () async {
      when(() => repository.loadMember('e', 'x'))
          .thenAnswer((_) async => const Failure(NotFoundFailure()));
      final viewModel = await opened(id: 'x');
      expect(
        viewModel.state,
        const StaffMemberState.failure(NotFoundFailure()),
      );
      when(() => repository.loadMember('e', 'x'))
          .thenAnswer((_) async => const Failure(NetworkFailure()));
      await viewModel.retry();
      expect((viewModel.state as StaffMemberFailure).offline, isTrue);
    });

    test('a new one needs can_edit', () async {
      answer(team(canEdit: false));
      final viewModel = await opened(id: null);
      expect(viewModel.state, const StaffMemberState.notAllowed());
    });

    test('a new one for the owner: an empty form', () async {
      final viewModel = await opened(id: null);
      final form = editing(viewModel).form;
      expect(form.isNew, isTrue);
      expect(form.draft, const StaffDraft());
      expect(form.schedule, isNull);
      expect(form.weekDraft, isNull);
      verifyNever(
        () => schedule.load(any(), staffMemberId: any(named: 'staffMemberId')),
      );
    });

    test('the week failing keeps the rest of the form', () async {
      when(() => schedule.load('e', staffMemberId: 'st1'))
          .thenAnswer((_) async => const Failure(NetworkFailure()));
      final form = editing(await opened()).form;
      expect(form.schedule, isNull);
      expect(form.weekDraft, isNull);
      expect(form.weekFailure, const NetworkFailure());
      expect(form.draft, StaffDraft.of(ana));
    });

    test('the services failing: the tab says it, the form opens', () async {
      when(() => services.load('e'))
          .thenAnswer((_) async => const Failure(ServerFailure()));
      expect(editing(await opened()).form.services, isNull);
    });
  });

  group('editing', () {
    test('the profile; a refusal of a field clears when it is typed', () async {
      final viewModel = await opened();
      viewModel
        ..setDisplayName('Ana P.')
        ..setRoleShort('Colorista')
        ..setRoleLong('Mechas')
        ..setBio('Oi');
      final form = editing(viewModel).form;
      expect(form.draft.displayName, 'Ana P.');
      expect(form.draft.roleShort, 'Colorista');
      expect(form.draft.roleLong, 'Mechas');
      expect(form.draft.bio, 'Oi');
      expect(form.profileDirty, isTrue);
      expect(viewModel.dirty, isTrue);
      viewModel.discard();
      expect(editing(viewModel).form.dirty, isFalse);
    });

    test('the professional herself: profile only, never the name', () async {
      answer(
        team(
          canEdit: false,
          staff: [
            const StaffMember(
              id: 'st1',
              displayName: 'Ana',
              isMe: true,
              canEditProfile: true,
              serviceIds: ['s1'],
            ),
          ],
        ),
      );
      final viewModel = await opened();
      expect(editing(viewModel).form.own, isTrue);
      expect(editing(viewModel).form.canEditProfile, isTrue);
      viewModel
        ..setDisplayName('Outra')
        ..toggleService('s3')
        ..sameAsSalon()
        ..setBio('Minha apresentação');
      final form = editing(viewModel).form;
      expect(form.draft.displayName, 'Ana');
      expect(form.serviceIds, {'s1'});
      expect(form.weekDirty, isFalse);
      expect(form.draft.bio, 'Minha apresentação');
      when(() => repository.updateProfile('st1', any()))
          .thenAnswer((_) async => const Success(null));
      expect((await viewModel.save()).isSuccess, isTrue);
      verify(() => repository.updateProfile('st1', any())).called(1);
      verifyNever(() => repository.save(any(), any()));
    });

    test('a colleague seen by a professional: nothing changes', () async {
      answer(
        team(
          canEdit: false,
          staff: [const StaffMember(id: 'st1', displayName: 'Ana')],
        ),
      );
      final viewModel = await opened();
      viewModel.setBio('x');
      expect(editing(viewModel).form.dirty, isFalse);
      expect(editing(viewModel).form.canEditProfile, isFalse);
    });

    test('unmarking a service asks the preview staff_services', () async {
      final viewModel = await opened();
      viewModel
        ..toggleService('s2')
        ..toggleService('s3');
      final form = editing(viewModel).form;
      expect(form.serviceIds, {'s1', 's3'});
      expect(form.removedServices, ['s2']);
      final change = viewModel.pendingChange! as StaffServicesChange;
      expect(change.staffMemberId, 'st1');
      expect(change.serviceIds.toSet(), {'s1', 's3'});
    });

    test('only marking a service needs no preview', () async {
      final viewModel = await opened();
      viewModel.toggleService('s3');
      expect(editing(viewModel).form.servicesDirty, isTrue);
      expect(viewModel.pendingChange, isNull);
    });

    test('the week: same as the salon, days, ranges', () async {
      final viewModel = await opened();
      viewModel.sameAsSalon();
      expect(typed(viewModel), [
        hours(2, '09:00', '19:00'),
        hours(6, '08:00', '14:00'),
      ]);
      final change = viewModel.pendingChange! as WorkScheduleChange;
      expect(change.staffMemberId, 'st1');
      expect(change.week, typed(viewModel));
      viewModel.setDayOn(6, on: false);
      expect(typed(viewModel), [hours(2, '09:00', '19:00')]);
      // A day the salon is closed starts at 09:00 to 18:00.
      viewModel.setDayOn(1, on: true);
      expect(typed(viewModel), contains(hours(1, '09:00', '18:00')));
      // A day turned on again brings back its ranges.
      viewModel
        ..setDayOn(1, on: false)
        ..setDayOn(6, on: true);
      expect(typed(viewModel).last, hours(6, '08:00', '14:00'));
      viewModel
        ..setRange(2, 0, end: const WallClockTime(12, 0))
        ..addRange(2);
      expect(typed(viewModel).where((l) => l.weekday == 2), [
        hours(2, '09:00', '12:00'),
        hours(2, '12:00', '13:00'),
      ]);
      viewModel.removeRange(2, 1);
      expect(typed(viewModel).where((l) => l.weekday == 2), [
        hours(2, '09:00', '12:00'),
      ]);
      // Out of range: nothing.
      viewModel
        ..removeRange(2, 5)
        ..setRange(2, 5, start: const WallClockTime(8, 0));
      expect(editing(viewModel).errors, isEmpty);
      // Back to what is saved.
      viewModel.discard();
      expect(editing(viewModel).form.weekDirty, isFalse);
      expect(typed(viewModel), [hours(2, '09:00', '19:00')]);
    });

    test('Sunday is the day 7, as the database counts', () async {
      when(() => schedule.load('e', staffMemberId: 'st1')).thenAnswer(
        (_) async => Success(
          week(
            salon: [hours(7, '09:00', '15:00')],
            schedule: [hours(7, '10:00', '14:00')],
          ),
        ),
      );
      final viewModel = await opened();
      expect(editing(viewModel).form.weekDraft!.day(7).open, isTrue);
      expect(typed(viewModel), [hours(7, '10:00', '14:00')]);
      expect(viewModel.outsideDay, isNull);
    });

    test('an inverted range is not taken and points at the week', () async {
      final viewModel = await opened();
      viewModel.setRange(2, 0, start: const WallClockTime(20, 0));
      expect(editing(viewModel).form.weekDirty, isFalse);
      expect(editing(viewModel).errors, {
        StaffField.schedule: ConflictCodes.invalidTimeRange,
      });
      // Changing the week clears it.
      viewModel.setRange(2, 0, start: const WallClockTime(10, 0));
      expect(editing(viewModel).errors, isEmpty);
    });

    test('ranges that overlap are not sent', () async {
      when(() => schedule.load('e', staffMemberId: 'st1')).thenAnswer(
        (_) async => Success(week(schedule: [hours(2, '09:00', '23:30')])),
      );
      final viewModel = await opened();
      // After 23:00 the new range starts at 09:00 again: over the first.
      viewModel.addRange(2);
      expect(editing(viewModel).form.weekDirty, isTrue);
      expect(viewModel.pendingChange, isNull);
      final result = await viewModel.save();
      expect(
        result.failureOrNull,
        const ConflictFailure(code: ConflictCodes.hoursOverlap),
      );
      expect(editing(viewModel).errors, {
        StaffField.schedule: ConflictCodes.hoursOverlap,
      });
      expect(editing(viewModel).form.weekDirty, isTrue);
      verifyNever(() => schedule.saveWorkSchedule(any(), any()));
    });

    test('a schedule out of the salon hours is not sent', () async {
      final viewModel = await opened();
      viewModel
        ..sameAsSalon()
        ..setRange(6, 0, end: const WallClockTime(16, 0));
      expect(viewModel.outsideDay, 6);
      expect(viewModel.pendingChange, isNull);
      await viewModel.save();
      expect(editing(viewModel).errors, {
        StaffField.schedule: ConflictCodes.workScheduleOutsideBusinessHours,
      });
      verifyNever(() => schedule.saveWorkSchedule(any(), any()));
      // A day the salon does not open.
      viewModel
        ..setRange(6, 0, end: const WallClockTime(14, 0))
        ..setDayOn(7, on: true);
      expect(viewModel.outsideDay, 7);
    });
  });

  group('saving', () {
    test('profile, services and week, in this order, once', () async {
      final viewModel = await opened();
      when(() => repository.save('e', any()))
          .thenAnswer((_) async => const Success('st1'));
      when(() => repository.setServices('st1', any()))
          .thenAnswer((_) async => const Success(null));
      when(() => schedule.saveWorkSchedule('st1', any()))
          .thenAnswer((_) async => const Success(null));
      viewModel
        ..setBio('Nova')
        ..toggleService('s3')
        ..sameAsSalon();
      final first = viewModel.save();
      expect(viewModel.busy, isTrue);
      expect(viewModel.dirty, isFalse);
      final second = await viewModel.save();
      expect(second.isFailure, isTrue);
      expect((await first).isSuccess, isTrue);
      final done = editing(viewModel);
      expect(done.notice, StaffNotice.saved);
      expect(done.form.dirty, isFalse);
      verifyInOrder([
        () => repository.save('e', any()),
        () => repository.setServices('st1', any()),
        () => schedule.saveWorkSchedule(
          'st1',
          WeekHours([hours(2, '09:00', '19:00'), hours(6, '08:00', '14:00')]),
        ),
      ]);
      expect(analytics.described, ['team_member_saved {created: false}']);
    });

    test('nothing changed: nothing sent', () async {
      final viewModel = await opened();
      expect((await viewModel.save()).isSuccess, isTrue);
      verifyNever(() => repository.save(any(), any()));
    });

    test('a refusal points at its field and keeps what she typed', () async {
      final viewModel = await opened();
      when(() => repository.save('e', any())).thenAnswer(
        (_) async => const Failure(
          ConflictFailure(code: 'text_too_long', detail: 'bio'),
        ),
      );
      viewModel
        ..setBio('x' * 301)
        ..toggleService('s3');
      await viewModel.save();
      final state = editing(viewModel);
      expect(state.errors, {StaffField.bio: 'text_too_long'});
      expect(state.form.draft.bio, 'x' * 301);
      expect(state.form.servicesDirty, isTrue);
      verifyNever(() => repository.setServices(any(), any()));
      // Typing in the field clears its error.
      viewModel.setBio('ok');
      expect(editing(viewModel).errors, isEmpty);
    });

    test('a step saved counts as saved when the next one fails', () async {
      final viewModel = await opened();
      when(() => repository.setServices('st1', any()))
          .thenAnswer((_) async => const Success(null));
      when(() => schedule.saveWorkSchedule('st1', any())).thenAnswer(
        (_) async => const Failure(
          ConflictFailure(
            code: 'work_schedule_outside_business_hours',
            detail:
                '[{"staff_member_id": "other", "display_name": "Bia", '
                '"weekday": 6}, {"staff_member_id": "st1", '
                '"display_name": "Ana", "weekday": 2}]',
          ),
        ),
      );
      viewModel
        ..toggleService('s3')
        ..sameAsSalon();
      await viewModel.save();
      final state = editing(viewModel);
      expect(state.form.servicesDirty, isFalse);
      expect(state.form.weekDirty, isTrue);
      expect(state.errors, {
        StaffField.schedule: 'work_schedule_outside_business_hours',
      });
      // The day of the refusal, hers (the week typed fits).
      expect(viewModel.outsideDay, 2);
    });

    test('a new one is created and opened', () async {
      final viewModel = await opened(id: null);
      when(() => repository.save('e', any()))
          .thenAnswer((_) async => const Success('new'));
      when(() => repository.setServices('new', ['s1']))
          .thenAnswer((_) async => const Success(null));
      viewModel
        ..setDisplayName('Paula')
        ..toggleService('s1');
      await viewModel.save();
      expect(viewModel.state, const StaffMemberState.created('new'));
      expect(analytics.events.single.$2, {'created': true});
    });

    test('a new one without room in the plan: the notice', () async {
      final viewModel = await opened(id: null);
      when(() => repository.save('e', any())).thenAnswer(
        (_) async =>
            const Failure(ConflictFailure(code: 'staff_limit_reached')),
      );
      viewModel.setDisplayName('Paula');
      await viewModel.save();
      expect(editing(viewModel).limit, isTrue);
      viewModel.dismissLimit();
      expect(editing(viewModel).limit, isFalse);
    });

    test('the name refused points at the name', () async {
      final viewModel = await opened();
      when(() => repository.save('e', any())).thenAnswer(
        (_) async =>
            const Failure(ConflictFailure(code: 'invalid_display_name')),
      );
      viewModel.setDisplayName('A');
      await viewModel.save();
      expect(editing(viewModel).errors.keys, [StaffField.displayName]);
    });
  });

  group('the header', () {
    test('deactivating reads her again', () async {
      final viewModel = await opened();
      when(() => deactivate('st1')).thenAnswer((_) async {
        answer(team(staff: [ana.copyInactive(), bia, ju]));
        return const Success(null);
      });
      final going = viewModel.deactivate();
      expect(viewModel.busy, isTrue);
      expect((await going).isSuccess, isTrue);
      final state = editing(viewModel);
      expect(state.form.member!.active, isFalse);
      expect(state.notice, StaffNotice.deactivated);
      expect(analytics.events.single.$2, {'active': false});
    });

    test('reactivating within the plan', () async {
      answer(team(staff: [ju]));
      final viewModel = await opened(id: 'st3');
      when(() => repository.setActive('st3', active: true))
          .thenAnswer((_) async => const Success(null));
      await viewModel.reactivate();
      expect(editing(viewModel).notice, StaffNotice.reactivated);
    });

    test('reactivating at the limit shows the notice, sends nothing', () async {
      answer(team(plan: florFull, staff: [ju]));
      final viewModel = await opened(id: 'st3');
      expect(viewModel.canActivateMore, isFalse);
      await viewModel.reactivate();
      expect(editing(viewModel).limit, isTrue);
      verifyNever(() => repository.setActive(any(), active: true));
    });

    test('the database refusing the limit: the notice', () async {
      answer(team(staff: [ju]));
      final viewModel = await opened(id: 'st3');
      when(() => repository.setActive('st3', active: true)).thenAnswer(
        (_) async =>
            const Failure(ConflictFailure(code: 'staff_limit_reached')),
      );
      await viewModel.reactivate();
      expect(editing(viewModel).limit, isTrue);
      expect(editing(viewModel).failure, isNull);
    });

    test('erasing a deactivated one, never an active one', () async {
      final active = await opened();
      expect((await active.erase()).isFailure, isTrue);
      verifyNever(() => erase(any()));

      answer(team(staff: [ju]));
      final viewModel = await opened(id: 'st3');
      when(() => erase('st3')).thenAnswer((_) async => const Success(null));
      expect((await viewModel.erase()).isSuccess, isTrue);
      expect(editing(viewModel).notice, StaffNotice.erased);
      expect(analytics.names, ['team_member_data_erased']);
    });

    test('a failed action keeps the form and says why', () async {
      answer(team(staff: [ju]));
      final viewModel = await opened(id: 'st3');
      when(() => erase('st3'))
          .thenAnswer((_) async => const Failure(NetworkFailure()));
      viewModel.setBio('digitado');
      await viewModel.erase();
      final state = editing(viewModel);
      expect(state.failure, const NetworkFailure());
      expect(state.notice, isNull);
      expect(state.form.draft.bio, 'digitado');
    });

    test('a professional never acts on the header', () async {
      answer(team(canEdit: false, staff: [ju]));
      final viewModel = await opened(id: 'st3');
      expect((await viewModel.deactivate()).isFailure, isTrue);
      await viewModel.reactivate();
      verifyNever(() => deactivate(any()));
    });
  });
}

extension on StaffMember {
  StaffMember copyInactive() => StaffMember(
    id: id,
    displayName: displayName,
    roleShort: roleShort,
    roleLong: roleLong,
    bio: bio,
    active: false,
    position: position,
    serviceIds: serviceIds,
    portfolioCount: portfolioCount,
    canEditProfile: canEditProfile,
  );
}
