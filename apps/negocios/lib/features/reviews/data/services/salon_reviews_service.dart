import 'package:horelia_negocios/features/reviews/domain/entities/review_photo_request.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Wraps the review functions of the salon (rpc-salao-e-admin.md, "Salão")
/// and the address of a review photo. Answers come raw; the DTOs read them.
/// No rule here.
abstract interface class SalonReviewsService {
  Future<Object?> listSalonReviews({
    required String establishmentId,
    required String filter,
    String? cursor,
  });

  Future<Object?> saveReviewReply(String reviewId, String body);

  Future<Object?> deleteReviewReply(String reviewId);

  Future<Object?> requestReviewAnalysis(
    String reviewId,
    String reason,
    String? note,
  );

  /// The public read of the place's reviews, with one review only: the
  /// summary is what matters here.
  Future<Object?> getPublicPlaceReviews(String establishmentId);

  /// How to read [path] of `review-media`; null without a session.
  ReviewPhotoRequest? photo(String path);
}

/// [SalonReviewsService] on Supabase.
class SupabaseSalonReviewsService implements SalonReviewsService {
  SupabaseSalonReviewsService(this._client);

  final SupabaseClient _client;

  /// The private bucket of the review photos (spec 007).
  static const String bucket = 'review-media';

  @override
  Future<Object?> listSalonReviews({
    required String establishmentId,
    required String filter,
    String? cursor,
  }) => _client.rpc<Object?>(
    'list_salon_reviews',
    params: {
      'p_establishment_id': establishmentId,
      'p_filter': filter,
      'p_cursor': cursor,
    },
  );

  @override
  Future<Object?> saveReviewReply(String reviewId, String body) =>
      _client.rpc<Object?>(
        'save_review_reply',
        params: {'p_review_id': reviewId, 'p_body': body},
      );

  @override
  Future<Object?> deleteReviewReply(String reviewId) => _client.rpc<Object?>(
    'delete_review_reply',
    params: {'p_review_id': reviewId},
  );

  @override
  Future<Object?> requestReviewAnalysis(
    String reviewId,
    String reason,
    String? note,
  ) => _client.rpc<Object?>(
    'request_review_analysis',
    params: {'p_review_id': reviewId, 'p_reason': reason, 'p_note': note},
  );

  @override
  Future<Object?> getPublicPlaceReviews(String establishmentId) =>
      _client.rpc<Object?>(
        'get_public_place_reviews',
        params: {'p_establishment_id': establishmentId, 'p_limit': 1},
      );

  // The bucket is private: the file opens at the "authenticated" address
  // with the publishable key and the session of who is signed in, and only
  // while the read rule of the bucket allows it. Never a signed address
  // (it outlives a take-down) and never a secret key.
  @override
  ReviewPhotoRequest? photo(String path) => photoRequest(
    storageUrl: _client.storage.url,
    publishableKey: _client.storage.headers['apikey'],
    accessToken: _client.auth.currentSession?.accessToken,
    path: path,
  );
}

/// The request for [path] of [SupabaseSalonReviewsService.bucket] at
/// [storageUrl] (`<project>/storage/v1`); null without the key, the session
/// or a plain file name.
ReviewPhotoRequest? photoRequest({
  required String storageUrl,
  required String? publishableKey,
  required String? accessToken,
  required String path,
}) {
  if (publishableKey == null || accessToken == null) return null;
  // The files are "<uuid>.jpg" at the root of the bucket; anything else
  // (a folder, a way up) is never asked for.
  if (path.isEmpty || path.contains('/') || path.contains('..')) return null;
  final base = storageUrl.endsWith('/')
      ? storageUrl.substring(0, storageUrl.length - 1)
      : storageUrl;
  return ReviewPhotoRequest(
    url: Uri.parse(
      '$base/object/authenticated/${SupabaseSalonReviewsService.bucket}/'
      '${Uri.encodeComponent(path)}',
    ),
    headers: {'apikey': publishableKey, 'Authorization': 'Bearer $accessToken'},
  );
}
