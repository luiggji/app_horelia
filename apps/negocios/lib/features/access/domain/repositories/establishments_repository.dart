import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/access/domain/entities/membership.dart';
import 'package:horelia_negocios/features/access/domain/entities/salon_access.dart';

/// The salons of the account (NGW-02; rpc-salao.md, "Entrar e escolher o
/// salão").
abstract interface class EstablishmentsRepository {
  /// The salons she belongs to and the invitations waiting for her.
  Future<Result<MyEstablishments>> list();

  /// Accepts [invitationId] (spec 001, `accept_invitation`) and returns the
  /// id of the membership she got; the salon is the new one in [list].
  Future<Result<String>> acceptInvitation(String invitationId);

  /// What the database says about her in [establishmentId]
  /// (`get_my_access`, spec 010); a salon she is not part of is
  /// `NotFoundFailure`.
  Future<Result<SalonAccess>> getAccess(String establishmentId);

  /// Marks the session of this tab as the salon computer's
  /// (`mark_shared_device_session`): it ends in 8 hours (FR-028).
  Future<Result<DateTime>> markSharedDevice();
}
