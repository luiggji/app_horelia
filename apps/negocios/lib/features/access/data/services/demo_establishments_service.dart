import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/demo/demo_ids.dart';
import 'package:horelia_negocios/features/access/data/services/establishments_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// The salons of the demonstration, answered exactly as
/// `list_my_establishments` and `get_my_access` (rpc-salao.md; spec 010,
/// contracts/rpc.md), until the functions are in the cloud project.
/// Accepting an invitation moves it to the salons; the owner invitation of
/// Horélia, opened by its address (`/invite/<id>`, spec 010), opens a salon
/// in draft whose terms wait for her.
class DemoEstablishmentsService implements EstablishmentsService {
  DemoEstablishmentsService({this._clock = const SystemClock()});

  final Clock _clock;
  bool _accepted = false;
  bool _ownerAccepted = false;
  bool _termsAccepted = false;

  /// The demonstration of `accept_invitation` for the owner invitation of
  /// Horélia (spec 010).
  void joinAsOwner() => _ownerAccepted = true;

  /// The demonstration of `accept_establishment_terms` (spec 010).
  void acceptTerms() => _termsAccepted = true;

  @override
  Future<Object?> listMyEstablishments() async => {
    'establishments': [
      {
        'id': DemoIds.belaFlor,
        'name': 'Studio Bela Flor',
        'status': 'approved',
        'role': 'owner',
        'staff_member_id': null,
        'accent_color': '#5B7F68',
        'second_step_needed': false,
      },
      {
        'id': DemoIds.dalia,
        'name': 'Espaço Dália',
        'status': 'approved',
        'role': 'professional',
        'staff_member_id': DemoIds.bianca,
        'accent_color': '#8A4E7D',
      },
      {
        'id': DemoIds.primavera,
        'name': 'Salão Primavera',
        'status': 'closed',
        'role': 'manager',
        'staff_member_id': null,
      },
      if (_accepted)
        {
          'id': DemoIds.irisInvitation,
          'name': 'Ateliê Íris',
          'status': 'approved',
          'role': 'professional',
          'staff_member_id': DemoIds.carla,
        },
      if (_ownerAccepted)
        {
          'id': DemoIds.lirio,
          'name': 'Clínica Lírio',
          'status': 'draft',
          'role': 'owner',
          'staff_member_id': null,
          'accent_color': '#7A5C8E',
        },
    ],
    'invitations': [
      if (!_accepted)
        {
          'id': DemoIds.irisInvitation,
          'establishment_name': 'Ateliê Íris',
          'role': 'professional',
          'expires_at': _in(const Duration(days: 5)),
        },
    ],
  };

  String _in(Duration duration) =>
      _clock.nowUtc().add(duration).toIso8601String();

  @override
  Future<Object?> acceptInvitation(String invitationId) async {
    // As the database: the id of the membership, never the salon.
    if (invitationId == DemoIds.lirioInvitation) {
      joinAsOwner();
      return 'b1e0c62a-4f0a-4c39-9a51-00000000a001';
    }
    if (invitationId != DemoIds.irisInvitation) {
      throw const PostgrestException(message: 'not_found', code: 'P0002');
    }
    _accepted = true;
    return 'b1e0c62a-4f0a-4c39-9a51-00000000a002';
  }

  @override
  Future<Object?> getMyAccess(String establishmentId) async {
    final list = await listMyEstablishments();
    final salons = (list! as Map)['establishments'] as List<Object?>;
    for (final salon in salons.cast<Map<String, Object?>>()) {
      if (salon['id'] != establishmentId) continue;
      final draftOwner = salon['id'] == DemoIds.lirio;
      return {
        'role': salon['role'],
        'active': true,
        'staff_member_id': salon['staff_member_id'],
        'second_step': 'ok',
        'session': 'ok',
        'client': 'ok',
        'min_build': 0,
        'terms': draftOwner && !_termsAccepted ? 'accept' : 'ok',
        'terms_version': draftOwner ? '2026-12-01' : null,
        'privacy_version': draftOwner ? '2026-12-01' : null,
        'change_summary': <String>[],
        'establishment_status': salon['status'],
        'suspension_reason': null,
      };
    }
    throw const PostgrestException(message: 'not_found', code: 'P0002');
  }

  @override
  Future<Object?> markSharedDeviceSession() async => {
    'expires_at': _in(const Duration(hours: 8)),
  };
}
