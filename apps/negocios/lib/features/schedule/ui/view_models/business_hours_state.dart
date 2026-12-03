import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/schedule/domain/entities/salon_schedule.dart';
import 'package:horelia_negocios/features/schedule/domain/entities/week_hours.dart';

part 'business_hours_state.freezed.dart';

/// What a finished action of NGW-11 says once, in a quick notice.
enum HoursNotice {
  hoursSaved,
  closureAdded,
  closureRemoved,
  holidayOpened,
  holidayClosed,
}

/// What NGW-11 holds: the salon as the database has it, the week typed and
/// the week as saved.
@freezed
abstract class HoursForm with _$HoursForm {
  const factory HoursForm({
    required SalonSchedule schedule,
    required HoursDraft draft,
    required HoursDraft initial,
  }) = _HoursForm;

  const HoursForm._();

  /// She changed the week and did not save yet.
  bool get dirty => draft != initial;

  bool get canEdit => schedule.canEdit;
}

/// NGW-11, the hours of the salon.
@freezed
sealed class BusinessHoursState with _$BusinessHoursState {
  const factory BusinessHoursState.loading() = BusinessHoursLoading;

  /// Could not read; offline told apart from an error (FR-050).
  const factory BusinessHoursState.failure(AppFailure failure) =
      BusinessHoursFailure;

  /// The salon. [issues]: the ranges to fix before saving (the rest stays
  /// typed, US3 scenario 7). [busy]: a closure or holiday being changed,
  /// which locks the screen (rule 13). [failure]: the last action failed.
  /// [notice] and [trimmed]: what the last action did, said once.
  const factory BusinessHoursState.editing(
    HoursForm form, {
    @Default([]) List<RangeIssueAt> issues,
    @Default(false) bool busy,
    AppFailure? failure,
    HoursNotice? notice,
    @Default([]) List<TrimmedSchedule> trimmed,
  }) = BusinessHoursEditing;

  /// Saving the week: everything waits (rule 13).
  const factory BusinessHoursState.saving(HoursForm form) = BusinessHoursSaving;
}

/// The failure says there is no connection.
extension BusinessHoursFailureX on BusinessHoursFailure {
  bool get offline => failure is NetworkFailure;
}
