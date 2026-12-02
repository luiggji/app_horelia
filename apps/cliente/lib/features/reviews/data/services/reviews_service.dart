import 'dart:typed_data';

import 'package:horelia_cliente/features/establishment/data/services/public_catalog_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Puts one file in the bucket `review-media`.
typedef ReviewMediaUpload = Future<void> Function(String path, Uint8List bytes);

/// The review functions of the database for the client and the bucket of
/// their photos (spec 007, contracts/rpc-cliente.md): it only wraps them;
/// the repository reads the answers and turns the errors into failures
/// (`guardSupabase`, ADR-0019).
class ReviewsService {
  /// The service over [_rpc] and [_upload]; tests pass fakes.
  ReviewsService(this._rpc, {required this._upload, required this._accountId});

  /// The service over the Supabase client.
  factory ReviewsService.supabase(SupabaseClient client) => ReviewsService(
    (function, params) => client.rpc<Object?>(function, params: params),
    upload: (path, bytes) => client.storage
        .from(bucket)
        .uploadBinary(
          path,
          bytes,
          fileOptions: const FileOptions(contentType: 'image/jpeg'),
        ),
    accountId: () => client.auth.currentUser?.id,
  );

  /// The bucket of the photos of the reviews (private; data-model.md).
  static const String bucket = 'review-media';

  final CatalogRpc _rpc;
  final ReviewMediaUpload _upload;
  final String? Function() _accountId;

  /// The account of the session; null for a guest.
  String? get accountId => _accountId();

  /// `get_review_context`.
  Future<Object?> context(String appointmentId) =>
      _rpc('get_review_context', {'p_appointment_id': appointmentId});

  /// `submit_review`. [photos] in the order they show, each as
  /// `{path, width, height, byte_size}`.
  Future<Object?> submit({
    required String appointmentId,
    required int rating,
    required List<String> highlights,
    required String? body,
    required List<Map<String, Object>> photos,
    required bool photosAuthorized,
    required String requestId,
  }) => _rpc('submit_review', {
    'p_appointment_id': appointmentId,
    'p_rating': rating,
    'p_highlights': highlights,
    'p_body': body,
    'p_photos': photos,
    'p_photos_authorized': photosAuthorized,
    'p_request_id': requestId,
  });

  /// `delete_my_review`.
  Future<Object?> delete(String reviewId) =>
      _rpc('delete_my_review', {'p_review_id': reviewId});

  /// `get_public_place_reviews`, for guests too.
  Future<Object?> placeReviews(
    String placeId, {
    required String filter,
    required String? cursor,
    required int limit,
  }) => _rpc('get_public_place_reviews', {
    'p_establishment_id': placeId,
    'p_filter': filter,
    'p_cursor': cursor,
    'p_limit': limit,
  });

  /// Puts [bytes] at [path] of the bucket, as JPEG.
  Future<void> upload(String path, Uint8List bytes) => _upload(path, bytes);
}
