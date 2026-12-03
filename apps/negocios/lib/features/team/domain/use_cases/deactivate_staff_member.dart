import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/agenda/domain/repositories/salon_agenda_repository.dart';
import 'package:horelia_negocios/features/salon_changes/domain/entities/change_preview.dart';
import 'package:horelia_negocios/features/salon_changes/domain/entities/schedule_change.dart';
import 'package:horelia_negocios/features/salon_changes/domain/repositories/change_preview_repository.dart';
import 'package:horelia_negocios/features/team/domain/repositories/salon_team_repository.dart';

/// Deactivates a professional in three steps (spec 009, US-091 scenario 3;
/// a use case because it joins three repositories): the preview of what it
/// reaches (`staff_deactivate`), the deactivation, and the cancelling of the
/// appointments she chose to cancel afterwards. The appointments are never
/// cancelled by themselves (FR-002): they stay marked for her to decide.
class DeactivateStaffMember {
  const DeactivateStaffMember(this._team, this._previews, this._agenda);

  final SalonTeamRepository _team;
  final ChangePreviewRepository _previews;
  final SalonAgendaRepository _agenda;

  /// The change the preview is asked for.
  static StaffDeactivateChange change(String staffMemberId) =>
      StaffDeactivateChange(staffMemberId);

  /// What deactivating [staffMemberId] reaches: the appointments that stay,
  /// the time off and blocks that stop being valid, the services nobody
  /// else does.
  Future<Result<ChangePreview>> preview(
    String establishmentId,
    String staffMemberId,
  ) => _previews.preview(establishmentId, change(staffMemberId));

  /// Deactivates: the commit of the preview.
  Future<Result<void>> call(String staffMemberId) =>
      _team.setActive(staffMemberId, active: false);

  /// Cancels, with notice to the client, one appointment she chose after the
  /// deactivation.
  Future<Result<void>> cancel(String appointmentId, String reason) =>
      _agenda.cancelBySalon(appointmentId, reason);
}
