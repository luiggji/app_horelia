import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/access/domain/entities/invitation.dart';

/// The invitations to a salon (spec 010, contracts/rpc.md, "Convites").
abstract interface class InvitationsRepository {
  /// The invitation sent by e-mail; an unknown id is `NotFoundFailure`.
  Future<Result<InvitationView>> get(String invitationId);

  /// The invitation of a link. The token never goes to a log.
  Future<Result<InvitationView>> getByToken(String token);

  /// Accepts the invitation sent to the e-mail of this account.
  Future<Result<InvitationAcceptance>> accept(String invitationId);

  /// Accepts the invitation of a link; the owner confirms after.
  Future<Result<InvitationAcceptance>> acceptLink(String token);
}
