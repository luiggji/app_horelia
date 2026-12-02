import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/demo/demo_ids.dart';
import 'package:horelia_negocios/features/access/data/services/establishments_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// The salons of the demonstration, answered exactly as
/// `list_my_establishments` (rpc-salao.md), until the function is in the
/// cloud project. Accepting the invitation moves it to the salons.
class DemoEstablishmentsService implements EstablishmentsService {
  DemoEstablishmentsService({this._clock = const SystemClock()});

  final Clock _clock;
  bool _accepted = false;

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
    ],
    'invitations': [
      if (!_accepted)
        {
          'id': DemoIds.irisInvitation,
          'establishment_name': 'Ateliê Íris',
          'role': 'professional',
          'expires_at': _clock
              .nowUtc()
              .add(const Duration(days: 5))
              .toIso8601String(),
        },
    ],
  };

  @override
  Future<Object?> acceptInvitation(String invitationId) async {
    if (invitationId != DemoIds.irisInvitation) {
      throw const PostgrestException(message: 'not_found', code: 'P0002');
    }
    _accepted = true;
    return DemoIds.irisInvitation;
  }
}
