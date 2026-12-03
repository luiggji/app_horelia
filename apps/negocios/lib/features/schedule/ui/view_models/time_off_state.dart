import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/schedule/domain/entities/salon_schedule.dart';
import 'package:horelia_negocios/features/schedule/domain/entities/time_off.dart';

part 'time_off_state.freezed.dart';

/// What a finished action of NGW-12 says once, in a quick notice.
enum TimeOffNotice { saved, cancelled, ended }

/// "Lançar folga", open beside the list.
@freezed
abstract class TimeOffForm with _$TimeOffForm {
  const factory TimeOffForm({
    required TimeOffDraft draft,
    @Default({}) Set<TimeOffIssue> issues,
    @Default(false) bool saving,
  }) = _TimeOffForm;
}

/// NGW-12, time off and absences.
@freezed
sealed class TimeOffState with _$TimeOffState {
  const factory TimeOffState.loading() = TimeOffLoading;

  /// Could not read; offline told apart from an error (FR-050).
  const factory TimeOffState.failure(AppFailure failure) = TimeOffFailure;

  /// The time off of the salon (or hers, for a professional). [filter]: one
  /// professional, or everyone. [form]: "Lançar folga" open. [busyId]: the
  /// absence being cancelled, which locks the list (rule 13). [failure]:
  /// the last cancellation failed. [notice]: what the last action did.
  const factory TimeOffState.success(
    SalonSchedule schedule, {
    String? filter,
    TimeOffForm? form,
    String? busyId,
    AppFailure? failure,
    TimeOffNotice? notice,
  }) = TimeOffSuccess;
}

/// What the screen reads of a [TimeOffSuccess].
extension TimeOffSuccessX on TimeOffSuccess {
  /// The absences shown, by the filter.
  List<TimeOff> get shown => schedule.timeOffOf(filter);

  /// Under way first, then the ones ahead.
  List<TimeOff> get underWay => [
    for (final item in shown)
      if (item.started) item,
  ];

  List<TimeOff> get ahead => [
    for (final item in shown)
      if (!item.started) item,
  ];

  /// More than one professional to choose: the filter and the field show.
  bool get manyStaff => schedule.staff.length > 1;
}

/// The failure says there is no connection.
extension TimeOffFailureX on TimeOffFailure {
  bool get offline => failure is NetworkFailure;
}
