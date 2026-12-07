import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_data/horelia_data.dart';
import 'package:horelia_negocios/features/access/domain/entities/membership.dart';
import 'package:horelia_negocios/features/team_access/data/mappers/team_access_mapper.dart';
import 'package:horelia_negocios/features/team_access/data/services/team_access_service.dart';
import 'package:horelia_negocios/features/team_access/domain/entities/team_access.dart';
import 'package:horelia_negocios/features/team_access/domain/repositories/team_access_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// [TeamAccessRepository] over a [TeamAccessService]. E-mails and tokens
/// never go to a log.
class SupabaseTeamAccessRepository implements TeamAccessRepository {
  SupabaseTeamAccessRepository(this._service);

  final TeamAccessService _service;

  /// [guardSupabase], keeping the detail of a refusal (the next plan of
  /// `staff_limit_reached`).
  static Future<Result<T>> _guard<T>(Future<T> Function() call) async {
    final result = await guardSupabase(call);
    if (result case Failure(
      failure: ConflictFailure(:final code, cause: final PostgrestException e),
    )) {
      return Failure(
        ConflictFailure(code: code, detail: e.details?.toString(), cause: e),
      );
    }
    return result;
  }

  @override
  Future<Result<List<TeamAccessEntry>>> list(String establishmentId) => _guard(
    () async =>
        TeamAccessMapper.listFromJson(await _service.list(establishmentId)),
  );

  @override
  Future<Result<InviteResult>> invite(
    String establishmentId, {
    required MembershipRole role,
    String? email,
    String? staffMemberId,
  }) => _guard(
    () async => TeamAccessMapper.inviteFromJson(
      await _service.invite(
        establishmentId,
        TeamAccessMapper.roleName(role),
        email == null || email.trim().isEmpty
            ? null
            : email.trim().toLowerCase(),
        staffMemberId,
      ),
    ),
  );

  @override
  Future<Result<InviteResult>> resend(String invitationId) => _guard(
    () async =>
        TeamAccessMapper.inviteFromJson(await _service.resend(invitationId)),
  );

  @override
  Future<Result<void>> cancel(String invitationId) =>
      _guard(() => _service.cancel(invitationId));

  @override
  Future<Result<void>> confirm(String invitationId) =>
      _guard(() => _service.confirm(invitationId));

  @override
  Future<Result<void>> decline(String invitationId) =>
      _guard(() => _service.decline(invitationId));

  @override
  Future<Result<void>> changeRole(String membershipId, MembershipRole role) =>
      _guard(
        () =>
            _service.changeRole(membershipId, TeamAccessMapper.roleName(role)),
      );

  @override
  Future<Result<void>> deactivate(String membershipId) =>
      _guard(() => _service.deactivate(membershipId));

  @override
  Future<Result<void>> reactivate(String membershipId) =>
      _guard(() => _service.reactivate(membershipId));

  @override
  Future<Result<void>> leave(String establishmentId) =>
      _guard(() => _service.leave(establishmentId));
}
