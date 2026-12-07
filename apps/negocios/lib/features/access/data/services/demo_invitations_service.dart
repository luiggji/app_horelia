import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/demo/demo_ids.dart';
import 'package:horelia_negocios/features/access/data/services/demo_establishments_service.dart';
import 'package:horelia_negocios/features/access/data/services/invitations_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// The invitations of the demonstration, answered exactly as
/// `get_invitation`, `get_invitation_by_token`, `accept_invitation` and
/// `accept_invitation_link` (spec 010, contracts/rpc.md).
class DemoInvitationsService implements InvitationsService {
  DemoInvitationsService(this._salons, {this._clock = const SystemClock()});

  final DemoEstablishmentsService _salons;
  final Clock _clock;
  bool _ownerUsed = false;
  bool _linkUsed = false;

  static const PostgrestException _notFound = PostgrestException(
    message: 'not_found',
    code: 'P0002',
  );

  String _day(Duration from) {
    final local = _clock.nowUtc().add(from).subtract(const Duration(hours: 3));
    final month = '${local.month}'.padLeft(2, '0');
    final day = '${local.day}'.padLeft(2, '0');
    return '${local.year}-$month-$day';
  }

  @override
  Future<Object?> getInvitation(String invitationId) async =>
      switch (invitationId) {
        DemoIds.lirioInvitation when _ownerUsed => {
          'state': 'used',
          'establishment_name': 'Clínica Lírio',
          'establishment_id': DemoIds.lirio,
          'already_member': true,
        },
        DemoIds.lirioInvitation => {
          'state': 'pending',
          'establishment_name': 'Clínica Lírio',
          'role': 'owner',
          'expires_at': _clock
              .nowUtc()
              .add(const Duration(days: 3))
              .toIso8601String(),
          'expires_on_local': _day(const Duration(days: 3)),
          'invited_by_name': null,
          'email_masked': 'ma•••@clinicalirio.com.br',
        },
        DemoIds.expiredInvitation => {
          'state': 'expired',
          'establishment_name': 'Studio Bela Flor',
        },
        _ => throw _notFound,
      };

  @override
  Future<Object?> getInvitationByToken(String token) async {
    if (token != DemoIds.linkToken) throw _notFound;
    if (_linkUsed) {
      return {'state': 'used', 'establishment_name': 'Espaço Dália'};
    }
    return {
      'state': 'pending',
      'establishment_name': 'Espaço Dália',
      'role': 'professional',
      'expires_at': _clock
          .nowUtc()
          .add(const Duration(days: 6))
          .toIso8601String(),
      'expires_on_local': _day(const Duration(days: 6)),
      'invited_by_name': 'Débora Lima',
      'email_masked': null,
    };
  }

  @override
  Future<Object?> acceptInvitation(String invitationId) async {
    if (invitationId != DemoIds.lirioInvitation) {
      return await _salons.acceptInvitation(invitationId);
    }
    if (_ownerUsed) {
      throw const PostgrestException(
        message: 'invitation_not_pending',
        code: 'P0001',
      );
    }
    _ownerUsed = true;
    return await _salons.acceptInvitation(invitationId);
  }

  @override
  Future<Object?> acceptInvitationLink(String token) async {
    if (token != DemoIds.linkToken) throw _notFound;
    if (_linkUsed) {
      throw const PostgrestException(
        message: 'invitation_not_pending',
        code: 'P0001',
      );
    }
    _linkUsed = true;
    return DemoIds.linkToken;
  }
}
