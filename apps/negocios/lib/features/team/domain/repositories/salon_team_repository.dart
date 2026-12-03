import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/salon_changes/domain/entities/hour_range.dart';
import 'package:horelia_negocios/features/team/domain/entities/staff_draft.dart';
import 'package:horelia_negocios/features/team/domain/entities/staff_member.dart';
import 'package:horelia_negocios/features/team/domain/entities/staff_week.dart';

/// The team of a salon (spec 009, US-091 and US-098; contracts/rpc.md).
/// Every refusal comes as `ConflictFailure(code, detail)`.
abstract interface class SalonTeamRepository {
  /// The team in its order, with the plan and what she may change
  /// (`get_salon_team`).
  Future<Result<SalonTeam>> load(String establishmentId);

  /// The team with [staffMemberId] read whole. A professional of another
  /// salon, or none: `NotFoundFailure`.
  Future<Result<SalonTeam>> loadMember(
    String establishmentId,
    String staffMemberId,
  );

  /// Creates or updates a professional (`save_staff_member`, the owner);
  /// returns her id. `staff_limit_reached` when a new one does not fit.
  Future<Result<String>> save(String establishmentId, StaffDraft draft);

  /// The specialties and the presentation (`update_staff_profile`: the
  /// owner or the professional herself).
  Future<Result<void>> updateProfile(String staffMemberId, StaffDraft draft);

  /// Deactivates or reactivates (`set_staff_member_active`).
  Future<Result<void>> setActive(String staffMemberId, {required bool active});

  /// The services she does (`set_staff_services`).
  Future<Result<void>> setServices(
    String staffMemberId,
    List<String> serviceIds,
  );

  /// The new order of the whole team (`reorder_staff_members`).
  Future<Result<void>> reorder(
    String establishmentId,
    List<String> staffMemberIds,
  );

  /// "Eu também atendo": a record linked to the owner's account
  /// (`add_me_as_staff_member`); returns its id.
  Future<Result<String>> addMe(String establishmentId, StaffDraft draft);

  /// Erases her personal data (`erase_staff_member_data`, only a
  /// deactivated one); returns the files to remove from the storage.
  Future<Result<List<String>>> eraseData(String staffMemberId);

  /// Removes [paths] from `catalog-media`.
  Future<Result<void>> removeFiles(List<String> paths);
}

/// The work schedule of a professional (`get_salon_schedule` and
/// `set_work_schedule`). The repository of the hours is of the feature
/// `schedule` (T064, T065); NGW-10 only needs these two calls.
abstract interface class StaffScheduleSource {
  /// The salon's hours and the work schedule of [staffMemberId].
  Future<Result<StaffWeek>> load(String establishmentId, String staffMemberId);

  /// Saves the work schedule. Refusals: `invalid_time_range` (detail: the
  /// day), `hours_overlap`, `work_schedule_outside_business_hours`.
  Future<Result<void>> save(String staffMemberId, List<HourRange> week);
}
