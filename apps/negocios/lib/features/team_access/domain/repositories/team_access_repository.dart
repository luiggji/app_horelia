import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/access/domain/entities/membership.dart';
import 'package:horelia_negocios/features/team_access/domain/entities/team_access.dart';

/// The team access of a salon (spec 010, US-102, US-103, US-109): only the
/// owner, every rule in the database (FR-017, FR-018).
abstract interface class TeamAccessRepository {
  Future<Result<List<TeamAccessEntry>>> list(String establishmentId);

  /// Invites to [role]; by e-mail when [email] is given, by link otherwise.
  /// A professional always points at a record ([staffMemberId], FR-059).
  Future<Result<InviteResult>> invite(
    String establishmentId, {
    required MembershipRole role,
    String? email,
    String? staffMemberId,
  });

  Future<Result<InviteResult>> resend(String invitationId);

  Future<Result<void>> cancel(String invitationId);

  Future<Result<void>> confirm(String invitationId);

  Future<Result<void>> decline(String invitationId);

  Future<Result<void>> changeRole(String membershipId, MembershipRole role);

  Future<Result<void>> deactivate(String membershipId);

  Future<Result<void>> reactivate(String membershipId);

  /// She leaves the salon; the only owner is refused with `last_owner`.
  Future<Result<void>> leave(String establishmentId);
}
