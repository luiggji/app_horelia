import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/observability/analytics.dart';
import 'package:horelia_negocios/features/salon_changes/domain/entities/schedule_change.dart';
import 'package:horelia_negocios/features/schedule/domain/entities/salon_schedule.dart';
import 'package:horelia_negocios/features/schedule/domain/entities/time_off.dart';
import 'package:horelia_negocios/features/schedule/domain/repositories/salon_schedule_repository.dart';
import 'package:horelia_negocios/features/schedule/ui/view_models/time_off_state.dart';

/// NGW-12 (FR-029, FR-030): the time off ahead and under way, by
/// professional; "Lançar folga" checks what it can, asks the sheet "O que
/// muda" (NGW-16) for the appointments in the way and saves on its
/// confirmation; cancelling one already begun ends only the rest. Who may
/// do it comes from the database (`can_manage_time_off`, FR-006, FR-007).
class TimeOffViewModel extends Cubit<TimeOffState> {
  TimeOffViewModel(
    this._repository, {
    required this.establishmentId,
    this.initialStaff,
    this._analytics = const DisabledAnalytics(),
  }) : super(const TimeOffState.loading());

  final SalonScheduleRepository _repository;
  final Analytics _analytics;
  final String establishmentId;

  /// The professional of the link (`?staff=`), when she is of the salon.
  final String? initialStaff;

  TimeOffSuccess? get _shown => switch (state) {
    final TimeOffSuccess shown => shown,
    _ => null,
  };

  /// Something is being sent: the other actions wait (rule 13).
  bool get busy {
    final shown = _shown;
    return shown != null &&
        (shown.busyId != null || (shown.form?.saving ?? false));
  }

  /// "Lançar folga" has something typed.
  bool get dirty {
    final form = _shown?.form;
    if (form == null) return false;
    return form.draft != _blank(_shown!);
  }

  Future<void> load() async {
    emit(const TimeOffState.loading());
    final result = await _repository.load(establishmentId);
    if (isClosed) return;
    emit(switch (result) {
      Success(:final value) => TimeOffState.success(
        value,
        filter: value.staffById(initialStaff ?? '') == null
            ? null
            : initialStaff,
      ),
      Failure(:final failure) => TimeOffState.failure(failure),
    });
  }

  Future<void> retry() => load();

  /// One professional, or everyone (null).
  void setFilter(String? staffMemberId) {
    final shown = _shown;
    if (shown == null || busy) return;
    emit(shown.copyWith(filter: staffMemberId));
  }

  /// The draft a new form starts with: the professional of the filter, or
  /// the only one there is.
  static TimeOffDraft _blank(TimeOffSuccess shown) {
    final only = shown.schedule.staff.length == 1
        ? shown.schedule.staff.single.staffMemberId
        : null;
    return TimeOffDraft(staffMemberId: shown.filter ?? only);
  }

  /// Opens "Lançar folga" (only for who may, FR-008).
  void openForm() {
    final shown = _shown;
    if (shown == null || busy || !shown.schedule.canManageTimeOff) return;
    final draft = _blank(shown);
    emit(
      shown.copyWith(
        form: TimeOffForm(draft: draft, issues: _staffIssue(shown, draft)),
      ),
    );
  }

  /// Closes "Lançar folga".
  void closeForm() {
    final shown = _shown;
    if (shown == null || busy) return;
    emit(shown.copyWith(form: null));
  }

  /// A professional no longer active is said at once (FR-021).
  static Set<TimeOffIssue> _staffIssue(
    TimeOffSuccess shown,
    TimeOffDraft draft,
  ) {
    final staff = draft.staffMemberId;
    final member = staff == null ? null : shown.schedule.staffById(staff);
    return {if (member != null && !member.active) TimeOffIssue.staffInactive};
  }

  Set<String> _activeIds(SalonSchedule schedule) => {
    for (final member in schedule.activeStaff) member.staffMemberId,
  };

  /// Changes what is typed; once pointed at, the issues follow it.
  void edit(TimeOffDraft Function(TimeOffDraft draft) change) {
    final shown = _shown;
    final form = shown?.form;
    if (shown == null || form == null || form.saving) return;
    final draft = change(form.draft);
    final issues = form.issues.difference({TimeOffIssue.staffInactive}).isEmpty
        ? _staffIssue(shown, draft)
        : draft.issues(
            shown.schedule.zone,
            activeStaff: _activeIds(shown.schedule),
          );
    emit(
      shown.copyWith(
        form: form.copyWith(draft: draft, issues: issues),
      ),
    );
  }

  /// Another professional: the days chosen before are cleared (rule 14).
  void selectStaff(String? staffMemberId) =>
      edit((draft) => draft.forStaff(staffMemberId));

  /// Checks the form before asking the preview. Null, with the issues
  /// pointed at, while something is missing or wrong.
  TimeOffChange? prepare() {
    final shown = _shown;
    final form = shown?.form;
    if (shown == null || form == null || form.saving) return null;
    final request = form.draft.toRequest(
      shown.schedule.zone,
      activeStaff: _activeIds(shown.schedule),
    );
    if (request == null) {
      emit(
        shown.copyWith(
          form: form.copyWith(
            issues: form.draft.issues(
              shown.schedule.zone,
              activeStaff: _activeIds(shown.schedule),
            ),
          ),
        ),
      );
      return null;
    }
    return TimeOffChange(
      staffMemberId: request.staffMemberId,
      startsAt: request.startsAt,
      endsAt: request.endsAt,
    );
  }

  /// Saves the absence typed: the commit of the sheet. A refusal keeps
  /// everything typed (rule 13) and points at its field.
  Future<Result<void>> commit() async {
    final shown = _shown;
    final form = shown?.form;
    if (shown == null || form == null || busy) {
      return const Failure(UnexpectedFailure());
    }
    final request = form.draft.toRequest(
      shown.schedule.zone,
      activeStaff: _activeIds(shown.schedule),
    );
    if (request == null) return const Failure(UnexpectedFailure());
    emit(shown.copyWith(form: form.copyWith(saving: true)));
    final saved = await _repository.createTimeOff(request);
    if (isClosed) return saved;
    switch (saved) {
      case Failure(:final failure):
        final code = failure is ConflictFailure ? failure.code : null;
        emit(
          shown.copyWith(
            form: form.copyWith(
              issues: {
                ...form.issues,
                if (code == ConflictCodes.staffInactive)
                  TimeOffIssue.staffInactive,
                if (code == ConflictCodes.invalidTimeOffRange)
                  TimeOffIssue.endBeforeStart,
              },
            ),
          ),
        );
        return saved;
      case Success():
        await _analytics.track(
          'time_off_saved',
          properties: {
            'kind': _kindEvent(request.kind),
            'all_day': request.allDay,
          },
        );
        await _reload(shown, notice: TimeOffNotice.saved);
        return const Success(null);
    }
  }

  Future<void> _reload(
    TimeOffSuccess before, {
    TimeOffNotice? notice,
    AppFailure? failure,
  }) async {
    final read = await _repository.load(establishmentId);
    if (isClosed) return;
    emit(
      TimeOffState.success(
        read.valueOrNull ?? before.schedule,
        filter: before.filter,
        notice: notice,
        failure: failure ?? read.failureOrNull,
      ),
    );
  }

  /// Cancels [timeOffId]; one already begun ends only the rest (FR-030).
  Future<void> cancel(String timeOffId) async {
    final shown = _shown;
    if (shown == null || busy || !shown.schedule.canManageTimeOff) return;
    final item = shown.schedule.timeOff
        .where((t) => t.id == timeOffId)
        .firstOrNull;
    if (item == null) return;
    emit(shown.copyWith(busyId: timeOffId, form: null));
    final result = await _repository.cancelTimeOff(timeOffId);
    if (isClosed) return;
    await _reload(
      shown,
      notice: result.isSuccess
          ? (item.started ? TimeOffNotice.ended : TimeOffNotice.cancelled)
          : null,
      failure: result.failureOrNull,
    );
  }

  /// The kind as an event property: a fixed short name (ADR-0023).
  static String _kindEvent(TimeOffKind kind) => switch (kind) {
    TimeOffKind.dayOff => 'day_off',
    TimeOffKind.vacation => 'vacation',
    TimeOffKind.block => 'block',
    TimeOffKind.other => 'other',
  };

  /// The notice was shown: it is not said again.
  void noticeShown() {
    final shown = _shown;
    if (shown != null && (shown.notice != null || shown.failure != null)) {
      emit(shown.copyWith(notice: null, failure: null));
    }
  }
}
