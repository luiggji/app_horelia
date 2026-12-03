import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/observability/analytics.dart';
import 'package:horelia_negocios/features/salon_changes/domain/entities/schedule_change.dart';
import 'package:horelia_negocios/features/schedule/domain/entities/salon_schedule.dart';
import 'package:horelia_negocios/features/schedule/domain/entities/schedule_refusal.dart';
import 'package:horelia_negocios/features/schedule/domain/entities/week_hours.dart';
import 'package:horelia_negocios/features/schedule/domain/repositories/salon_schedule_repository.dart';
import 'package:horelia_negocios/features/services/domain/entities/salon_service.dart';
import 'package:horelia_negocios/features/services/domain/repositories/salon_services_repository.dart';
import 'package:horelia_negocios/features/team/domain/entities/staff_draft.dart';
import 'package:horelia_negocios/features/team/domain/entities/staff_member.dart';
import 'package:horelia_negocios/features/team/domain/repositories/salon_team_repository.dart';
import 'package:horelia_negocios/features/team/domain/use_cases/deactivate_staff_member.dart';
import 'package:horelia_negocios/features/team/domain/use_cases/erase_staff_member_data.dart';
import 'package:horelia_negocios/features/team/ui/view_models/staff_member_state.dart';

/// NGW-10 (FR-016 to FR-026, FR-042, FR-043): the public profile, the
/// services she does and the work schedule of one professional, in one
/// form; deactivating (by the preview sheet), reactivating within the plan
/// and erasing the personal data of a deactivated one. Saving locks the
/// form and a double tap saves once; a refusal points at its field and
/// keeps what she typed (rule 13). The database decides every rule
/// (rule 17): the form only anticipates an inverted or overlapping range
/// and a work schedule out of the salon's hours.
class StaffMemberViewModel extends Cubit<StaffMemberState> {
  StaffMemberViewModel(
    this._team,
    this._services,
    this._schedule,
    this._deactivate,
    this._erase, {
    required this.establishmentId,
    this.staffMemberId,
    this._analytics = const DisabledAnalytics(),
  }) : super(const StaffMemberState.loading());

  final SalonTeamRepository _team;
  final SalonServicesRepository _services;
  final SalonScheduleRepository _schedule;
  final DeactivateStaffMember _deactivate;
  final EraseStaffMemberData _erase;
  final Analytics _analytics;
  final String establishmentId;

  /// Null for a new professional.
  final String? staffMemberId;

  StaffForm? get form => switch (state) {
    StaffMemberEditing(:final form) || StaffMemberSaving(:final form) => form,
    _ => null,
  };

  /// Something is being sent: the form, leaving and the menu wait.
  bool get busy => state is StaffMemberSaving;

  /// She has changes not saved (the guard asks before leaving).
  bool get dirty => state is StaffMemberEditing && (form?.dirty ?? false);

  /// The change to preview before saving, or null: the services she stops
  /// doing (`staff_services`, FR-023) first, then a new work schedule
  /// (`work_schedule`, FR-026). A new professional has nothing booked.
  ScheduleChange? get pendingChange {
    final current = form;
    final member = current?.member;
    if (current == null || member == null) return null;
    if (current.removedServices.isNotEmpty) {
      return StaffServicesChange(
        staffMemberId: member.id,
        serviceIds: current.serviceIds.toList(),
      );
    }
    if (current.weekDirty) {
      final week = current.weekDraft?.toWeek();
      if (week == null || _weekProblem(current) != null) return null;
      return WorkScheduleChange(staffMemberId: member.id, week: week.ranges);
    }
    return null;
  }

  /// Why the typed work schedule would be refused, as the code the database
  /// would answer, or null: a range wrong or overlapping (`invalid_time_range`,
  /// `hours_overlap`) or a day out of the salon's hours
  /// (`work_schedule_outside_business_hours`). Only anticipates the refusal.
  static String? _weekProblem(StaffForm form) {
    final draft = form.weekDraft;
    if (draft == null) return null;
    final issues = draft.issues();
    if (issues.isNotEmpty) {
      return issues.any((at) => at.issue == RangeIssue.overlaps)
          ? ConflictCodes.hoursOverlap
          : ConflictCodes.invalidTimeRange;
    }
    final week = draft.toWeek();
    if (week != null && week.daysOutside(form.salonHours).isNotEmpty) {
      return ConflictCodes.workScheduleOutsideBusinessHours;
    }
    return null;
  }

  /// The first day the work schedule goes beyond the salon's hours: of the
  /// week typed, or else of the last refusal of the database (its detail),
  /// for "no sábado o salão fecha às 18:00". Null when there is none.
  int? get outsideDay {
    final current = form;
    if (current == null) return null;
    final week = current.weekDraft?.toWeek();
    final typed = week?.daysOutside(current.salonHours) ?? const <int>[];
    if (typed.isNotEmpty) return typed.first;
    final failure = switch (state) {
      StaffMemberEditing(:final failure) => failure,
      _ => null,
    };
    if (failure == null) return null;
    for (final day in ScheduleRefusal.outsideDays(failure)) {
      if (day.staffMemberId == current.member?.id) return day.weekday;
    }
    return null;
  }

  Future<void> open() async {
    emit(const StaffMemberState.loading());
    final id = staffMemberId;
    final (read, services) = await (
      id == null
          ? _team.load(establishmentId)
          : _team.loadMember(establishmentId, id),
      _services.load(establishmentId),
    ).wait;
    if (isClosed) return;
    if (read case Failure(:final failure)) {
      emit(StaffMemberState.failure(failure));
      return;
    }
    final team = read.valueOrNull!;
    if (id == null && !team.canEdit) {
      emit(const StaffMemberState.notAllowed());
      return;
    }
    final member = id == null ? null : team.byId(id);
    final week = member == null
        ? null
        : await _schedule.load(establishmentId, staffMemberId: member.id);
    if (isClosed) return;
    emit(
      StaffMemberState.editing(
        _form(team, member, services.valueOrNull, week, null),
      ),
    );
  }

  Future<void> retry() => open();

  /// A form for [member] as saved; with [keep], what she typed and did not
  /// save stays.
  StaffForm _form(
    SalonTeam team,
    StaffMember? member,
    SalonServices? services,
    Result<SalonSchedule>? week,
    StaffForm? keep,
  ) {
    final draft = member == null ? const StaffDraft() : StaffDraft.of(member);
    final serviceIds = {...?member?.serviceIds};
    final read = week?.valueOrNull;
    // A failed reading keeps what was read before.
    final schedule = read ?? keep?.schedule;
    final saved = read == null
        ? keep?.weekInitial
        : read.staffById(member?.id ?? '')?.week ?? WeekHours.closed;
    return StaffForm(
      team: team,
      member: member,
      draft: keep != null && keep.profileDirty ? keep.draft : draft,
      initial: draft,
      serviceIds: keep != null && keep.servicesDirty
          ? keep.serviceIds
          : serviceIds,
      initialServiceIds: serviceIds,
      services: services ?? keep?.services,
      schedule: schedule,
      weekDraft: keep != null && keep.weekDirty
          ? keep.weekDraft
          : saved == null
          ? null
          : HoursDraft.of(saved),
      weekInitial: saved,
      weekFailure: week?.failureOrNull,
    );
  }

  /// Reads the professional again after an action of the header, keeping
  /// what she typed.
  Future<void> _reload(
    StaffForm current, {
    AppFailure? failure,
    bool limit = false,
    StaffNotice? notice,
  }) async {
    final member = current.member;
    if (member == null) return;
    final (read, week) = await (
      _team.loadMember(establishmentId, member.id),
      _schedule.load(establishmentId, staffMemberId: member.id),
    ).wait;
    if (isClosed) return;
    final team = read.valueOrNull;
    emit(
      StaffMemberState.editing(
        team == null
            ? current
            : _form(team, team.byId(member.id), null, week, current),
        failure: failure ?? read.failureOrNull,
        limit: limit,
        notice: failure == null ? notice : null,
      ),
    );
  }

  /// Applies [change] to the form, clearing the errors of [fields].
  void _edit(
    StaffForm Function(StaffForm form) change, {
    Set<StaffField> fields = const {},
    bool profile = false,
  }) {
    final current = state;
    if (current is! StaffMemberEditing) return;
    final allowed = profile
        ? current.form.canEditProfile
        : current.form.canEdit;
    if (!allowed) return;
    emit(
      current.copyWith(
        form: change(current.form),
        errors: {
          for (final MapEntry(:key, :value) in current.errors.entries)
            if (!fields.contains(key)) key: value,
        },
        failure: null,
        notice: null,
      ),
    );
  }

  /// The name the client sees: only the owner changes it.
  void setDisplayName(String value) {
    if (!(form?.canEdit ?? false)) return;
    _edit(
      (f) => f.copyWith(draft: f.draft.copyWith(displayName: value)),
      fields: {StaffField.displayName},
      profile: true,
    );
  }

  void setRoleShort(String value) => _edit(
    (f) => f.copyWith(draft: f.draft.copyWith(roleShort: value)),
    fields: {StaffField.roleShort},
    profile: true,
  );

  void setRoleLong(String value) => _edit(
    (f) => f.copyWith(draft: f.draft.copyWith(roleLong: value)),
    fields: {StaffField.roleLong},
    profile: true,
  );

  void setBio(String value) => _edit(
    (f) => f.copyWith(draft: f.draft.copyWith(bio: value)),
    fields: {StaffField.bio},
    profile: true,
  );

  /// Marks or unmarks a service she does.
  void toggleService(String serviceId) => _edit((f) {
    final ids = {...f.serviceIds};
    if (!ids.remove(serviceId)) ids.add(serviceId);
    return f.copyWith(serviceIds: ids);
  }, fields: {StaffField.services});

  void _setWeek(HoursDraft Function(HoursDraft week, StaffForm form) change) =>
      _edit((f) {
        final week = f.weekDraft;
        return week == null ? f : f.copyWith(weekDraft: change(week, f));
      }, fields: {StaffField.schedule});

  /// "Igual ao horário do salão" (FR-026).
  void sameAsSalon() => _setWeek((_, f) => HoursDraft.of(f.salonHours));

  /// Works or not on [weekday]. A day turned on brings back the ranges it
  /// had; one without any starts with the salon's ranges of that day, or
  /// 09:00 to 18:00 when the salon is closed then.
  void setDayOn(int weekday, {required bool on}) => _setWeek((week, f) {
    final salon = f.salonHours.of(weekday);
    if (on && week.day(weekday).ranges.isEmpty && salon.isNotEmpty) {
      return HoursDraft({
        ...week.days,
        weekday: DayDraft(
          open: true,
          ranges: [for (final range in salon) RangeDraft.of(range)],
        ),
      });
    }
    return week.setOpen(weekday, open: on);
  });

  /// A new start or end of the range [index] of [weekday]. An inverted
  /// range is not taken: it points at the schedule (the database would
  /// refuse `invalid_time_range`).
  void setRange(
    int weekday,
    int index, {
    WallClockTime? start,
    WallClockTime? end,
  }) {
    final current = state;
    if (current is! StaffMemberEditing || !current.form.canEdit) return;
    final week = current.form.weekDraft;
    if (week == null) return;
    final day = week.day(weekday).ranges;
    if (index < 0 || index >= day.length) return;
    final range = day[index].copyWith(start: start?.value, end: end?.value);
    if (range.issue != null) {
      emit(
        current.copyWith(
          errors: {
            ...current.errors,
            StaffField.schedule: ConflictCodes.invalidTimeRange,
          },
        ),
      );
      return;
    }
    _setWeek((week, _) => week.setRange(weekday, index, range));
  }

  /// One more range on [weekday], after the last one.
  void addRange(int weekday) => _setWeek((week, _) => week.addRange(weekday));

  /// Takes out the range [index] of [weekday]; the last one is a day off.
  void removeRange(int weekday, int index) =>
      _setWeek((week, _) => week.removeRange(weekday, index));

  /// Back to what is saved.
  void discard() {
    final current = state;
    if (current is! StaffMemberEditing) return;
    final f = current.form;
    emit(
      StaffMemberState.editing(
        f.copyWith(
          draft: f.initial,
          serviceIds: f.initialServiceIds,
          weekDraft: switch (f.weekInitial) {
            final saved? => HoursDraft.of(saved),
            null => null,
          },
        ),
      ),
    );
  }

  static StaffField? _fieldOf(AppFailure failure) {
    if (failure is! ConflictFailure) return null;
    return switch (failure.code) {
      ConflictCodes.invalidDisplayName => StaffField.displayName,
      ConflictCodes.textTooLong ||
      ConflictCodes.vetoedTerm => switch (failure.detail) {
        'display_name' => StaffField.displayName,
        'role_short' => StaffField.roleShort,
        'role_long' => StaffField.roleLong,
        'bio' => StaffField.bio,
        _ => null,
      },
      ConflictCodes.staffServiceMismatch => StaffField.services,
      ConflictCodes.invalidWeekday ||
      ConflictCodes.invalidTimeRange ||
      ConflictCodes.hoursOverlap ||
      ConflictCodes.workScheduleOutsideBusinessHours => StaffField.schedule,
      _ => null,
    };
  }

  /// Saves what changed, in this order: the profile, the services, the work
  /// schedule; once (rule 13). A refusal stops there with its field and
  /// keeps what she typed; the steps already saved count as saved. The
  /// commit of the preview sheet when [pendingChange] is not null.
  Future<Result<void>> save() async {
    final current = state;
    if (current is! StaffMemberEditing) {
      return const Failure(UnexpectedFailure());
    }
    var f = current.form;
    if (!f.dirty && !f.isNew) return const Success(null);
    final problem = f.weekDirty && f.canEdit ? _weekProblem(f) : null;
    if (problem != null) {
      // Nothing is sent: the database would refuse it the same way.
      final failure = ConflictFailure(code: problem);
      emit(
        current.copyWith(
          errors: {...current.errors, StaffField.schedule: problem},
          failure: failure,
          notice: null,
        ),
      );
      return Failure(failure);
    }
    emit(StaffMemberState.saving(f));
    AppFailure? failed;
    var id = f.member?.id;

    if (f.profileDirty || f.isNew) {
      final Result<Object?> result = f.canEdit
          ? await _team.save(establishmentId, f.draft)
          : await _team.updateProfile(id!, f.draft);
      if (isClosed) return const Failure(UnexpectedFailure());
      switch (result) {
        case Success(:final value):
          if (value is String) id = value;
          f = f.copyWith(initial: f.draft);
        case Failure(:final failure):
          failed = failure;
      }
    }
    if (failed == null && f.servicesDirty && id != null && f.canEdit) {
      final result = await _team.setServices(id, f.serviceIds.toList());
      if (isClosed) return result;
      switch (result) {
        case Success():
          f = f.copyWith(initialServiceIds: f.serviceIds);
        case Failure(:final failure):
          failed = failure;
      }
    }
    if (failed == null && f.weekDirty && id != null && f.canEdit) {
      final week = f.weekDraft?.toWeek() ?? WeekHours.closed;
      final result = await _schedule.saveWorkSchedule(id, week);
      if (isClosed) return result;
      switch (result) {
        case Success():
          f = f.copyWith(weekInitial: week, weekDraft: HoursDraft.of(week));
        case Failure(:final failure):
          failed = failure;
      }
    }

    if (failed != null) {
      final field = _fieldOf(failed);
      emit(
        StaffMemberState.editing(
          f,
          errors: {
            if (field != null && failed is ConflictFailure)
              field: failed.code ?? '',
          },
          failure: failed,
          limit:
              failed is ConflictFailure &&
              failed.code == ConflictCodes.staffLimitReached,
        ),
      );
      return Failure(failed);
    }
    await _analytics.track(
      'team_member_saved',
      properties: {'created': f.isNew},
    );
    if (isClosed) return const Success(null);
    if (f.isNew && id != null) {
      emit(StaffMemberState.created(id));
    } else {
      emit(StaffMemberState.editing(f, notice: StaffNotice.saved));
    }
    return const Success(null);
  }

  /// The plan has room for one more active professional, as the database
  /// counted it. The database still refuses.
  bool get canActivateMore {
    final plan = form?.team.plan;
    return plan == null || !plan.full;
  }

  Future<Result<void>> _headerAction(
    Future<Result<void>> Function(StaffMember member) act, {
    required StaffNotice notice,
  }) async {
    final current = state;
    if (current is! StaffMemberEditing || !current.form.canEdit) {
      return const Failure(UnexpectedFailure());
    }
    final member = current.form.member;
    if (member == null) return const Failure(UnexpectedFailure());
    emit(StaffMemberState.saving(current.form));
    final result = await act(member);
    if (isClosed) return result;
    final failure = result.failureOrNull;
    await _reload(
      current.form,
      failure:
          failure is ConflictFailure &&
              failure.code == ConflictCodes.staffLimitReached
          ? null
          : failure,
      limit:
          failure is ConflictFailure &&
          failure.code == ConflictCodes.staffLimitReached,
      notice: notice,
    );
    return result;
  }

  /// Deactivates: the commit of the preview sheet (`staff_deactivate`).
  Future<Result<void>> deactivate() async {
    final result = await _headerAction(
      (member) => _deactivate(member.id),
      notice: StaffNotice.deactivated,
    );
    if (result.isSuccess) {
      await _analytics.track(
        'team_member_active_changed',
        properties: {'active': false},
      );
    }
    return result;
  }

  /// Reactivates with the work schedule and services she had (FR-022);
  /// without room in the plan, the notice with the next plan shows.
  Future<void> reactivate() async {
    final current = state;
    if (current is! StaffMemberEditing || !current.form.canEdit) return;
    if (!canActivateMore) {
      emit(current.copyWith(limit: true, notice: null));
      return;
    }
    final result = await _headerAction(
      (member) => _team.setActive(member.id, active: true),
      notice: StaffNotice.reactivated,
    );
    if (result.isSuccess) {
      await _analytics.track(
        'team_member_active_changed',
        properties: {'active': true},
      );
    }
  }

  /// Hides the notice of the plan.
  void dismissLimit() {
    final current = state;
    if (current is StaffMemberEditing && current.limit) {
      emit(current.copyWith(limit: false));
    }
  }

  /// Erases the photo, specialties, presentation and portfolio of a
  /// deactivated professional, for good (US-098). An active one never gets
  /// here: the option is hidden and the database refuses.
  Future<Result<void>> erase() async {
    final member = form?.member;
    if (member == null || member.active) {
      return const Failure(UnexpectedFailure());
    }
    final result = await _headerAction(
      (member) => _erase(member.id),
      notice: StaffNotice.erased,
    );
    if (result.isSuccess) await _analytics.track('team_member_data_erased');
    return result;
  }
}
