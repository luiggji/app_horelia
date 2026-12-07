import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_data/horelia_data.dart';
import 'package:horelia_negocios/features/access/data/mappers/access_mapper.dart';
import 'package:horelia_negocios/features/access/data/services/invitations_service.dart';
import 'package:horelia_negocios/features/access/domain/entities/invitation.dart';
import 'package:horelia_negocios/features/access/domain/repositories/invitations_repository.dart';

/// [InvitationsRepository] over an [InvitationsService].
class InvitationsRepositoryImpl implements InvitationsRepository {
  InvitationsRepositoryImpl(this._service);

  final InvitationsService _service;

  @override
  Future<Result<InvitationView>> get(String invitationId) => guardSupabase(
    () async => AccessMapper.invitationFromJson(
      await _service.getInvitation(invitationId),
    ),
  );

  @override
  Future<Result<InvitationView>> getByToken(String token) => guardSupabase(
    () async => AccessMapper.invitationFromJson(
      await _service.getInvitationByToken(token),
    ),
  );

  @override
  Future<Result<InvitationAcceptance>> accept(String invitationId) =>
      guardSupabase(
        () async => AccessMapper.acceptanceFromJson(
          await _service.acceptInvitation(invitationId),
        ),
      );

  @override
  Future<Result<InvitationAcceptance>> acceptLink(String token) =>
      guardSupabase(
        () async => AccessMapper.linkAcceptanceFromJson(
          await _service.acceptInvitationLink(token),
        ),
      );
}
