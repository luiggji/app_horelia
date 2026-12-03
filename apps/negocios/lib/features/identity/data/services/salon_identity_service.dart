import 'package:supabase_flutter/supabase_flutter.dart';

/// Wraps the identity and photo functions (contracts/rpc.md), the update
/// of the text and color columns of `establishments` and the two reads that
/// carry the photos of the services and of the team. Answers come raw. No
/// rule here.
abstract interface class SalonIdentityService {
  Future<Object?> getSalonIdentity(String establishmentId);

  /// Updates the columns of the salon; returns the rows changed (none when
  /// the salon is not hers).
  Future<Object?> updateEstablishment(
    String establishmentId,
    Map<String, Object?> fields,
  );

  Future<Object?> suggestAccentColor(String color);

  Future<Object?> getSalonServices(String establishmentId);

  Future<Object?> getSalonTeam(String establishmentId, {String? staffMemberId});

  Future<Object?> addPhoto(String establishmentId, Map<String, Object?> photo);

  Future<void> updatePhoto(String photoId, Map<String, Object?> fields);

  Future<Object?> deletePhoto(String photoId);

  Future<void> reorderPhotos(
    String establishmentId,
    String kind,
    List<String> photoIds, {
    String? staffMemberId,
  });
}

/// [SalonIdentityService] on Supabase.
class SupabaseSalonIdentityService implements SalonIdentityService {
  SupabaseSalonIdentityService(this._client);

  final SupabaseClient _client;

  @override
  Future<Object?> getSalonIdentity(String establishmentId) =>
      _client.rpc<Object?>(
        'get_salon_identity',
        params: {'p_establishment_id': establishmentId},
      );

  @override
  Future<Object?> updateEstablishment(
    String establishmentId,
    Map<String, Object?> fields,
  ) => _client
      .from('establishments')
      .update(fields)
      .eq('id', establishmentId)
      .select('id');

  @override
  Future<Object?> suggestAccentColor(String color) =>
      _client.rpc<Object?>('suggest_accent_color', params: {'p_color': color});

  @override
  Future<Object?> getSalonServices(String establishmentId) =>
      _client.rpc<Object?>(
        'get_salon_services',
        params: {'p_establishment_id': establishmentId},
      );

  @override
  Future<Object?> getSalonTeam(
    String establishmentId, {
    String? staffMemberId,
  }) => _client.rpc<Object?>(
    'get_salon_team',
    params: {
      'p_establishment_id': establishmentId,
      'p_staff_member_id': ?staffMemberId,
    },
  );

  @override
  Future<Object?> addPhoto(
    String establishmentId,
    Map<String, Object?> photo,
  ) => _client.rpc<Object?>(
    'add_photo',
    params: {'p_establishment_id': establishmentId, 'p_photo': photo},
  );

  @override
  Future<void> updatePhoto(String photoId, Map<String, Object?> fields) =>
      _client.rpc<void>(
        'update_photo',
        params: {'p_photo_id': photoId, 'p_fields': fields},
      );

  @override
  Future<Object?> deletePhoto(String photoId) =>
      _client.rpc<Object?>('delete_photo', params: {'p_photo_id': photoId});

  @override
  Future<void> reorderPhotos(
    String establishmentId,
    String kind,
    List<String> photoIds, {
    String? staffMemberId,
  }) => _client.rpc<void>(
    'reorder_photos',
    params: {
      'p_establishment_id': establishmentId,
      'p_kind': kind,
      'p_photo_ids': photoIds,
      'p_staff_member_id': ?staffMemberId,
    },
  );
}
