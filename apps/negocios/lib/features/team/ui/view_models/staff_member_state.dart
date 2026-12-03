import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/schedule/domain/entities/salon_schedule.dart';
import 'package:horelia_negocios/features/schedule/domain/entities/week_hours.dart';
import 'package:horelia_negocios/features/services/domain/entities/salon_service.dart';
import 'package:horelia_negocios/features/team/domain/entities/staff_draft.dart';
import 'package:horelia_negocios/features/team/domain/entities/staff_member.dart';

part 'staff_member_state.freezed.dart';

/// The fields of NGW-10 a refusal can point at.
enum StaffField { displayName, roleShort, roleLong, bio, services, schedule }

/// What NGW-10 holds: the team (with what she may change), the professional
/// as saved (null when new), what she typed, the salon's services and the
/// work schedule beside the salon's hours.
@freezed
abstract class StaffForm with _$StaffForm {
  const factory StaffForm({
    required SalonTeam team,
    required StaffDraft draft,
    required StaffDraft initial,
    StaffMember? member,
    @Default({}) Set<String> serviceIds,
    @Default({}) Set<String> initialServiceIds,
    SalonServices? services,

    /// The salon's hours and zone and her work schedule, as
    /// `get_salon_schedule` reads them (only hers); null until read.
    SalonSchedule? schedule,

    /// The work schedule as typed, and as saved.
    HoursDraft? weekDraft,
    WeekHours? weekInitial,

    /// The work schedule could not be read; the rest of the form works.
    AppFailure? weekFailure,
  }) = _StaffForm;

  const StaffForm._();

  bool get isNew => member == null;

  /// The owner: services, work schedule, deactivating and erasing.
  bool get canEdit => team.canEdit;

  /// The public profile: the owner, or the professional herself
  /// (`can_edit_profile`, FR-007).
  bool get canEditProfile => team.canEdit || (member?.canEditProfile ?? false);

  /// The professional looking at her own record without being the owner:
  /// only the profile and her time off (FR-007).
  bool get own => !team.canEdit && (member?.isMe ?? false);

  bool get profileDirty => draft != initial;

  bool get servicesDirty =>
      serviceIds.length != initialServiceIds.length ||
      !serviceIds.containsAll(initialServiceIds);

  /// The salon's zone (São Paulo until the schedule is read).
  EstablishmentTimeZone get zone =>
      schedule?.zone ?? EstablishmentTimeZone.saoPaulo;

  /// The hours of the salon the work schedule has to fit.
  WeekHours get salonHours => schedule?.businessHours ?? WeekHours.closed;

  bool get weekDirty {
    final typed = weekDraft;
    return typed != null &&
        typed != HoursDraft.of(weekInitial ?? WeekHours.closed);
  }

  /// She changed something not saved yet.
  bool get dirty => profileDirty || servicesDirty || weekDirty;

  /// The services she stops doing with this save.
  List<String> get removedServices => [
    for (final id in initialServiceIds)
      if (!serviceIds.contains(id)) id,
  ];
}

/// What happened after an action of the header: the screen tells it once.
enum StaffNotice { deactivated, reactivated, erased, saved }

/// NGW-10, a professional (new or saved).
@freezed
sealed class StaffMemberState with _$StaffMemberState {
  const factory StaffMemberState.loading() = StaffMemberLoading;

  /// Could not open: offline, an error, or a professional of another salon
  /// (`NotFoundFailure`).
  const factory StaffMemberState.failure(AppFailure failure) =
      StaffMemberFailure;

  /// A new professional without `can_edit`: back to the team.
  const factory StaffMemberState.notAllowed() = StaffMemberNotAllowed;

  /// Editing. [errors]: the fields a refusal points at; [failure]: the
  /// refusal or failure of the last action, with everything typed kept
  /// (rule 13); [limit]: reactivating did not fit the plan; [notice]: what
  /// the last action of the header did.
  const factory StaffMemberState.editing(
    StaffForm form, {
    @Default({}) Map<StaffField, String> errors,
    AppFailure? failure,
    @Default(false) bool limit,
    StaffNotice? notice,
  }) = StaffMemberEditing;

  /// Saving, deactivating, reactivating or erasing: the form is locked
  /// (rule 13).
  const factory StaffMemberState.saving(StaffForm form) = StaffMemberSaving;

  /// A new professional was created: the screen opens her record.
  const factory StaffMemberState.created(String staffMemberId) =
      StaffMemberCreated;
}

/// The failure says there is no connection.
extension StaffMemberFailureX on StaffMemberFailure {
  bool get offline => failure is NetworkFailure;
}
