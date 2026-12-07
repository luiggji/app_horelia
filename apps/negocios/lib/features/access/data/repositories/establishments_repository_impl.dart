import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_data/horelia_data.dart';
import 'package:horelia_negocios/features/access/data/mappers/access_mapper.dart';
import 'package:horelia_negocios/features/access/data/mappers/establishments_mapper.dart';
import 'package:horelia_negocios/features/access/data/services/establishments_service.dart';
import 'package:horelia_negocios/features/access/domain/entities/membership.dart';
import 'package:horelia_negocios/features/access/domain/entities/salon_access.dart';
import 'package:horelia_negocios/features/access/domain/repositories/establishments_repository.dart';

/// [EstablishmentsRepository] over an [EstablishmentsService]: the real one
/// on Supabase, or the demonstration shaped by the same contract.
class EstablishmentsRepositoryImpl implements EstablishmentsRepository {
  EstablishmentsRepositoryImpl(this._service);

  final EstablishmentsService _service;

  @override
  Future<Result<MyEstablishments>> list() => guardSupabase(
    () async =>
        EstablishmentsMapper.fromJson(await _service.listMyEstablishments()),
  );

  @override
  Future<Result<String>> acceptInvitation(String invitationId) =>
      guardSupabase(() async {
        final id = await _service.acceptInvitation(invitationId);
        if (id is! String) throw const FormatException('accept_invitation');
        return id;
      });

  @override
  Future<Result<SalonAccess>> getAccess(String establishmentId) =>
      guardSupabase(
        () async => AccessMapper.accessFromJson(
          await _service.getMyAccess(establishmentId),
        ),
      );

  @override
  Future<Result<DateTime>> markSharedDevice() => guardSupabase(
    () async => AccessMapper.sharedDeviceFromJson(
      await _service.markSharedDeviceSession(),
    ),
  );
}
