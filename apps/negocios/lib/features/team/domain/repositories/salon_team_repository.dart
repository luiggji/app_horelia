import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/team/domain/entities/staff_draft.dart';
import 'package:horelia_negocios/features/team/domain/entities/staff_member.dart';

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
