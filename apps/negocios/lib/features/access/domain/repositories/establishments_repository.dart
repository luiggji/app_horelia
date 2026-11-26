import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/access/domain/entities/membership.dart';

/// The salons of the account (NGW-02; rpc-salao.md, "Entrar e escolher o
/// salão").
abstract interface class EstablishmentsRepository {
  /// The salons she belongs to and the invitations waiting for her.
  Future<Result<MyEstablishments>> list();

  /// Accepts [invitationId] (spec 001, `accept_invitation`) and returns the
  /// id of the salon she joined.
  Future<Result<String>> acceptInvitation(String invitationId);
}
