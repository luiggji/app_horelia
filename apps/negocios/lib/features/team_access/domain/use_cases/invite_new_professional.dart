import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/access/domain/entities/membership.dart';
import 'package:horelia_negocios/features/team/domain/entities/staff_draft.dart';
import 'package:horelia_negocios/features/team/domain/repositories/salon_team_repository.dart';
import 'package:horelia_negocios/features/team_access/domain/entities/team_access.dart';
import 'package:horelia_negocios/features/team_access/domain/repositories/team_access_repository.dart';

/// "Convidar como profissional nova" (FR-059): the record is created by
/// the rule of spec 009 (`save_staff_member`, with the limit of the plan)
/// and only then invited, linked to it.
class InviteNewProfessional {
  InviteNewProfessional(this._team, this._access);

  final SalonTeamRepository _team;
  final TeamAccessRepository _access;

  Future<Result<InviteResult>> call(
    String establishmentId, {
    required String name,
    String? email,
  }) async {
    final created = await _team.save(
      establishmentId,
      StaffDraft(displayName: name.trim()),
    );
    return switch (created) {
      Success(:final value) => await _access.invite(
        establishmentId,
        role: MembershipRole.professional,
        email: email,
        staffMemberId: value,
      ),
      Failure(:final failure) => Failure(failure),
    };
  }
}
