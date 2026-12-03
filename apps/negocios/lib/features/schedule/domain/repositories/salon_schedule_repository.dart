import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_date.dart';
import 'package:horelia_negocios/features/schedule/domain/entities/salon_schedule.dart';
import 'package:horelia_negocios/features/schedule/domain/entities/time_off.dart';
import 'package:horelia_negocios/features/schedule/domain/entities/week_hours.dart';

/// The hours, schedules, closures, holidays and time off of a salon (spec
/// 009, US-092 and US-093; contracts/rpc.md). The database decides every
/// rule; a refusal comes as `ConflictFailure(code, detail)`, a record
/// gone or of another salon as `NotFoundFailure`.
abstract interface class SalonScheduleRepository {
  /// Everything of the salon (`get_salon_schedule`); with [staffMemberId],
  /// only that professional's schedule and time off.
  Future<Result<SalonSchedule>> load(
    String establishmentId, {
    String? staffMemberId,
  });

  /// The new hours of the salon (`update_business_hours`). With [trim], the
  /// schedules that go beyond them are cut in the same saving (choice 3B);
  /// without, they refuse `work_schedule_outside_business_hours`. Returns
  /// the schedules cut.
  Future<Result<List<TrimmedSchedule>>> saveBusinessHours(
    String establishmentId,
    WeekHours week, {
    bool trim = false,
  });

  /// The work schedule of a professional (`set_work_schedule`), inside the
  /// hours of the salon (spec 004, FR-024).
  Future<Result<void>> saveWorkSchedule(String staffMemberId, WeekHours week);

  /// A closure (`add_establishment_closure`); returns its id. Over a booked
  /// appointment: `agenda_conflict`.
  Future<Result<String>> addClosure(
    String establishmentId, {
    required SalonDate startsOn,
    required SalonDate endsOn,
    String? note,
  });

  /// Takes a closure out (`remove_establishment_closure`).
  Future<Result<void>> removeClosure(String closureId);

  /// Opens or closes on a national holiday (`set_holiday_opening`). Closing
  /// over a booked appointment: `agenda_conflict`.
  Future<Result<void>> setHolidayOpening(
    String establishmentId,
    String holidayId, {
    required bool opens,
  });

  /// An absence (`create_time_off`); returns its id.
  Future<Result<String>> createTimeOff(TimeOffRequest request);

  /// Cancels an absence (`cancel_time_off`).
  Future<Result<void>> cancelTimeOff(String timeOffId);
}
