import 'package:horelia_negocios/demo/demo_ids.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Wraps `get_establishment_registration`,
/// `save_establishment_registration` and `set_establishment_listed`.
abstract interface class RegistrationService {
  Future<Object?> get(String establishmentId);

  Future<Object?> save(
    String establishmentId,
    Map<String, Object?> public,
    Map<String, Object?> private,
    String requestId,
  );

  Future<Object?> setListed(String establishmentId, {required bool listed});
}

/// [RegistrationService] on Supabase.
class SupabaseRegistrationService implements RegistrationService {
  SupabaseRegistrationService(this._client);

  final SupabaseClient _client;

  @override
  Future<Object?> get(String establishmentId) => _client.rpc<Object?>(
    'get_establishment_registration',
    params: {'p_establishment_id': establishmentId},
  );

  @override
  Future<Object?> save(
    String establishmentId,
    Map<String, Object?> public,
    Map<String, Object?> private,
    String requestId,
  ) => _client.rpc<Object?>(
    'save_establishment_registration',
    params: {
      'p_establishment_id': establishmentId,
      'p_public': public,
      'p_private': private,
      'p_request_id': requestId,
    },
  );

  @override
  Future<Object?> setListed(String establishmentId, {required bool listed}) =>
      _client.rpc<Object?>(
        'set_establishment_listed',
        params: {'p_establishment_id': establishmentId, 'p_listed': listed},
      );
}

/// The registration of the demonstration: Studio Bela Flor (owner,
/// approved), Salão Primavera (management reads) and Espaço Dália (the
/// professional is refused). Saving Clínica Lírio tells the first steps.
class DemoRegistrationService implements RegistrationService {
  DemoRegistrationService({this.onSaved});

  /// The demonstration of the first steps: the registration is done.
  final void Function()? onSaved;

  final Map<String, Map<String, Object?>> _public = {
    DemoIds.belaFlor: {
      'name': 'Studio Bela Flor',
      'kind': 'salon',
      'slug': 'studio-bela-flor',
      'timezone': 'America/Sao_Paulo',
      'whatsapp_e164': '+5543999012233',
      'postal_code': '86430-000',
      'street': 'Rua das Acácias',
      'street_number': '120',
      'district': 'Centro',
      'city': 'Santo Antônio da Platina',
      'state': 'PR',
      'latitude': -23.293,
      'longitude': -50.0795,
      'listed': true,
      'status': 'approved',
    },
    DemoIds.primavera: {
      'name': 'Salão Primavera',
      'whatsapp_e164': '+5543998887766',
      'street': 'Avenida Oliveira Motta',
      'street_number': '455',
      'district': 'Centro',
      'city': 'Santo Antônio da Platina',
      'state': 'PR',
    },
    DemoIds.lirio: {
      'name': 'Clínica Lírio',
      'kind': 'clinic',
      'slug': 'clinica-lirio',
      'timezone': 'America/Sao_Paulo',
      'whatsapp_e164': '+5543997776655',
      'latitude': null,
      'longitude': null,
      'listed': false,
      'status': 'draft',
    },
  };

  final Map<String, Map<String, Object?>> _private = {
    DemoIds.belaFlor: {
      'document_type': 'cnpj',
      'document_number': '12345678000190',
      'contact_email': 'contato@belaflor.com.br',
    },
    DemoIds.lirio: {'contact_email': 'marina@clinicalirio.com.br'},
  };

  static const PostgrestException _forbidden = PostgrestException(
    message: 'forbidden',
    code: '42501',
  );

  @override
  Future<Object?> get(String establishmentId) async {
    if (establishmentId == DemoIds.dalia) throw _forbidden;
    final public = _public[establishmentId];
    if (public == null) {
      throw const PostgrestException(message: 'not_found', code: 'P0002');
    }
    // The flat shape of `private.registration_json`: the management gets
    // the name, the address and the WhatsApp only.
    final owner = establishmentId != DemoIds.primavera;
    return {
      'establishment_id': establishmentId,
      ...public,
      if (owner) ...{
        'document_type': null,
        'document_number': null,
        'contact_email': null,
        ...?_private[establishmentId],
        'missing_requirements': <String>[],
      },
    };
  }

  @override
  Future<Object?> save(
    String establishmentId,
    Map<String, Object?> public,
    Map<String, Object?> private,
    String requestId,
  ) async {
    if (establishmentId == DemoIds.primavera ||
        establishmentId == DemoIds.dalia) {
      throw _forbidden;
    }
    final slug = public['slug'];
    if (slug == 'horelia' || slug == 'admin') {
      throw const PostgrestException(message: 'slug_reserved', code: 'P0001');
    }
    final document = '${private['document_number'] ?? ''}';
    if (document.length != 11 && document.length != 14) {
      throw const PostgrestException(
        message: 'invalid_document',
        code: 'P0001',
      );
    }
    final current = _public[establishmentId] ?? {};
    _public[establishmentId] = {...current, ...public};
    _private[establishmentId] = private;
    if (establishmentId == DemoIds.lirio) onSaved?.call();
    return await get(establishmentId);
  }

  @override
  Future<Object?> setListed(
    String establishmentId, {
    required bool listed,
  }) async {
    final public = _public[establishmentId];
    if (public?['status'] != 'approved') {
      throw const PostgrestException(
        message: 'establishment_not_approved',
        code: 'P0001',
      );
    }
    public!['listed'] = listed;
    return null;
  }
}
