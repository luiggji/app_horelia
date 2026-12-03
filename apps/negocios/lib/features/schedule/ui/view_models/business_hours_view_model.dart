import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/observability/analytics.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_date.dart';
import 'package:horelia_negocios/features/salon_changes/domain/entities/schedule_change.dart';
import 'package:horelia_negocios/features/schedule/domain/entities/salon_schedule.dart';
import 'package:horelia_negocios/features/schedule/domain/entities/week_hours.dart';
import 'package:horelia_negocios/features/schedule/domain/repositories/salon_schedule_repository.dart';
import 'package:horelia_negocios/features/schedule/ui/view_models/business_hours_state.dart';

/// NGW-11 (FR-025, FR-027, FR-028): the week of the salon typed and saved
/// in one go, the closures and the national holidays. Every change that
/// reaches booked times passes by the sheet "O que muda" (NGW-16), which
/// calls the commits here; the database decides (rule 17). Only the owner
/// changes anything (`can_edit`, FR-005).
class BusinessHoursViewModel extends Cubit<BusinessHoursState> {
  BusinessHoursViewModel(
    this._repository, {
    required this.establishmentId,
    this._analytics = const DisabledAnalytics(),
  }) : super(const BusinessHoursState.loading());

  final SalonScheduleRepository _repository;
  final Analytics _analytics;
  final String establishmentId;

  HoursForm? get form => switch (state) {
    BusinessHoursEditing(:final form) ||
    BusinessHoursSaving(:final form) => form,
    _ => null,
  };

  /// Something is being sent: the other actions wait (rule 13).
  bool get busy => switch (state) {
    BusinessHoursSaving() => true,
    BusinessHoursEditing(:final busy) => busy,
    _ => false,
  };

  /// The week has changes not saved.
  bool get dirty => form?.dirty ?? false;

  Future<void> load() async {
    emit(const BusinessHoursState.loading());
    final result = await _repository.load(establishmentId);
    if (isClosed) return;
    emit(switch (result) {
      Success(:final value) => BusinessHoursState.editing(_fresh(value)),
      Failure(:final failure) => BusinessHoursState.failure(failure),
    });
  }

  Future<void> retry() => load();

  static HoursForm _fresh(SalonSchedule schedule) {
    final draft = HoursDraft.of(schedule.businessHours);
    return HoursForm(schedule: schedule, draft: draft, initial: draft);
  }

  void _edit(HoursDraft Function(HoursDraft draft) change) {
    final current = state;
    if (current is! BusinessHoursEditing ||
        current.busy ||
        !current.form.canEdit) {
      return;
    }
    final draft = change(current.form.draft);
    emit(
      BusinessHoursState.editing(
        current.form.copyWith(draft: draft),
        // Once pointed at, the issues follow what she types.
        issues: current.issues.isEmpty ? const [] : draft.issues(),
      ),
    );
  }

  void setOpen(int weekday, {required bool open}) =>
      _edit((draft) => draft.setOpen(weekday, open: open));

  void setRange(int weekday, int index, RangeDraft range) =>
      _edit((draft) => draft.setRange(weekday, index, range));

  void addRange(int weekday) => _edit((draft) => draft.addRange(weekday));

  void removeRange(int weekday, int index) =>
      _edit((draft) => draft.removeRange(weekday, index));

  /// "Descartar mudanças": back to the week as saved.
  void discard() => _edit((draft) => form!.initial);

  /// Checks the week typed before asking the preview. Null, with the
  /// [BusinessHoursEditing.issues] pointed at, when a range is wrong; null
  /// when nothing changed.
  BusinessHoursChange? prepareSave() {
    final current = state;
    if (current is! BusinessHoursEditing ||
        current.busy ||
        !current.form.canEdit ||
        !current.form.dirty) {
      return null;
    }
    final week = current.form.draft.toWeek();
    if (week == null) {
      emit(
        BusinessHoursState.editing(
          current.form,
          issues: current.form.draft.issues(),
        ),
      );
      return null;
    }
    return BusinessHoursChange(week.ranges);
  }

  /// Saves the week typed, cutting the schedules that go beyond it: the
  /// commit of the sheet, after she saw which schedules change (choice
  /// 3B). The schedules the database cut come in
  /// [BusinessHoursEditing.trimmed].
  Future<Result<void>> commitHours() async {
    final current = form;
    final week = current?.draft.toWeek();
    if (current == null || week == null || busy) {
      return const Failure(UnexpectedFailure());
    }
    emit(BusinessHoursState.saving(current));
    final saved = await _repository.saveBusinessHours(
      establishmentId,
      week,
      trim: true,
    );
    if (isClosed) return saved;
    switch (saved) {
      case Failure():
        // The sheet that called this shows the failure; nothing typed is
        // lost (rule 13).
        emit(BusinessHoursState.editing(current));
        return saved;
      case Success(value: final trimmed):
        await _track('schedule_hours_saved', {
          'trimmed': trimmed.isNotEmpty,
          'schedules': trimmed.length,
        });
        final read = await _repository.load(establishmentId);
        if (isClosed) return const Success(null);
        final schedule = read.valueOrNull;
        final draft = schedule == null
            ? current.draft
            : HoursDraft.of(schedule.businessHours);
        emit(
          BusinessHoursState.editing(
            HoursForm(
              schedule: schedule ?? current.schedule,
              draft: draft,
              initial: draft,
            ),
            notice: HoursNotice.hoursSaved,
            trimmed: trimmed,
          ),
        );
        return const Success(null);
    }
  }

  /// Runs [act] with the screen locked, then reads the salon again keeping
  /// the week typed. A failure is kept for the screen to say only when no
  /// sheet says it ([fromSheet]).
  Future<Result<T>> _act<T>(
    Future<Result<T>> Function() act, {
    required HoursNotice notice,
    bool fromSheet = false,
  }) async {
    final current = state;
    if (current is! BusinessHoursEditing || current.busy) {
      return const Failure(UnexpectedFailure());
    }
    final before = current.form;
    emit(
      BusinessHoursState.editing(before, issues: current.issues, busy: true),
    );
    final result = await act();
    if (isClosed) return result;
    final read = await _repository.load(establishmentId);
    if (isClosed) return result;
    final schedule = read.valueOrNull ?? before.schedule;
    emit(
      BusinessHoursState.editing(
        before.copyWith(schedule: schedule),
        issues: current.issues,
        failure: fromSheet ? null : result.failureOrNull,
        notice: result.isSuccess ? notice : null,
      ),
    );
    return result;
  }

  /// A closure, from [startsOn] to [endsOn]: the commit of the sheet, which
  /// showed the appointments in the way (`agenda_conflict`, FR-028).
  Future<Result<void>> addClosure({
    required SalonDate startsOn,
    required SalonDate endsOn,
    String? note,
  }) => _act(
    () => _repository.addClosure(
      establishmentId,
      startsOn: startsOn,
      endsOn: endsOn,
      note: note,
    ),
    notice: HoursNotice.closureAdded,
    fromSheet: true,
  );

  /// Takes out a closure: nothing booked is reached, so no sheet.
  Future<Result<void>> removeClosure(String closureId) => _act(
    () => _repository.removeClosure(closureId),
    notice: HoursNotice.closureRemoved,
  );

  /// Opens on a national holiday: nothing booked is reached, so no sheet.
  Future<Result<void>> openHoliday(String holidayId) => _act(
    () =>
        _repository.setHolidayOpening(establishmentId, holidayId, opens: true),
    notice: HoursNotice.holidayOpened,
  );

  /// Closes on a national holiday: the commit of the sheet, which showed
  /// the appointments in the way (`agenda_conflict`, US3 scenario 5).
  Future<Result<void>> closeHoliday(String holidayId) => _act(
    () =>
        _repository.setHolidayOpening(establishmentId, holidayId, opens: false),
    notice: HoursNotice.holidayClosed,
    fromSheet: true,
  );

  /// The notice was shown: it is not said again.
  void noticeShown() {
    final current = state;
    if (current is BusinessHoursEditing &&
        (current.notice != null || current.failure != null)) {
      emit(current.copyWith(notice: null, failure: null, trimmed: const []));
    }
  }

  Future<void> _track(String event, Map<String, Object> properties) =>
      _analytics.track(event, properties: properties);
}
