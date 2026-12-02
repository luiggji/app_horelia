import 'package:horelia_catalog_import/src/reconcile/reconciler.dart';
import 'package:horelia_catalog_import/src/remote/gateway.dart';

/// The public bucket of the review photos (spec 007, research R11).
const String reviewMediaBucket = 'review-media';

/// The private bucket of the review photos the admin took down (spec 007,
/// research R10).
const String reviewHeldBucket = 'review-held';

/// The six reasons a salon picks when it asks for an analysis (US-076,
/// scenario 1; `public.review_report_reason`), as the admin reads them.
const Map<String, String> reportReasonLabels = {
  'offensive': 'ofensa',
  'personal_data': 'dado pessoal',
  'advertising': 'propaganda',
  'inappropriate_photo': 'foto imprópria',
  'wrong_place': 'não é deste lugar',
  'other': 'outro',
};

/// The states of a request (`public.review_report_status`).
const List<String> reportStatuses = ['open', 'upheld', 'dismissed'];

/// A decision reason the database would refuse, caught before signing in.
class ReasonError implements Exception {
  /// The reason breaks the rule [code] (`reason_too_short`,
  /// `reason_too_long`).
  const ReasonError(this.code);

  /// The code of the rule, the same `private.moderation_reason` raises.
  final String code;

  @override
  String toString() => code;
}

/// The reason of a decision, trimmed: 10 to 300 characters, the rule of
/// `private.moderation_reason` (spec 004) that every review decision goes
/// through. The author reads it on her card (FR-020).
String checkDecisionReason(String reason) {
  final trimmed = reason.trim();
  if (trimmed.length < 10) throw const ReasonError('reason_too_short');
  if (trimmed.length > 300) throw const ReasonError('reason_too_long');
  return trimmed;
}

/// The admin decisions on reviews (spec 007, US-076, FR-034), through the
/// `admin_*` functions of contracts/rpc-salao-e-admin.md. No review table
/// is read directly: none has a GRANT for the API roles.
class ReviewModeration {
  /// Decisions through [gateway], signed in as the admin.
  ReviewModeration(this.gateway);

  /// The project.
  final CatalogGateway gateway;

  /// The requests in [status] (`admin_list_review_reports`), oldest first
  /// as the database orders them. Accepts the list itself or an object
  /// with `reports`.
  Future<List<Map<String, dynamic>>> reports(String status) async {
    final answer = await gateway.rpc('admin_list_review_reports', {
      'p_status': status,
    });
    final list = answer is Map ? answer['reports'] : answer;
    return [
      if (list is List)
        for (final r in list)
          if (r is Map) r.cast<String, dynamic>(),
    ];
  }

  /// Takes the review [id] down with [reason]; the open request closes as
  /// `upheld` in the database.
  Future<void> takeDownReview(String id, String reason) async {
    await gateway.rpc('admin_take_down_review', {
      'p_review_id': id,
      'p_reason': checkDecisionReason(reason),
    });
  }

  /// Brings the review [id] back; the status it got (`published`, or
  /// `replaced` when she already has another one live), when the database
  /// says it.
  Future<String?> restoreReview(String id) async {
    final answer = await gateway.rpc('admin_restore_review', {
      'p_review_id': id,
    });
    return _field(answer, 'status');
  }

  /// Takes the photo [id] down with [reason] and moves both versions to
  /// [reviewHeldBucket], so the public address stops serving it. Returns
  /// the path. A file already moved is fine.
  Future<String> takeDownPhoto(String id, String reason) async {
    final answer = await gateway.rpc('admin_take_down_review_photo', {
      'p_photo_id': id,
      'p_reason': checkDecisionReason(reason),
    });
    final path = _photoPath(answer);
    await movePhoto(
      gateway,
      path,
      from: reviewMediaBucket,
      to: reviewHeldBucket,
    );
    return path;
  }

  /// Brings the photo [id] back and moves both versions to
  /// [reviewMediaBucket]. Returns the path. A file already back is fine.
  Future<String> restorePhoto(String id) async {
    final answer = await gateway.rpc('admin_restore_review_photo', {
      'p_photo_id': id,
    });
    final path = _photoPath(answer);
    await movePhoto(
      gateway,
      path,
      from: reviewHeldBucket,
      to: reviewMediaBucket,
    );
    return path;
  }

  /// Refuses the request [reportId] with [reason]; the review stays live
  /// (US-076, scenario 4).
  Future<void> dismiss(String reportId, String reason) async {
    await gateway.rpc('admin_dismiss_review_report', {
      'p_report_id': reportId,
      'p_reason': checkDecisionReason(reason),
    });
  }

  /// The path of the photo in the answer: `path` at the top or inside
  /// `photo`. Only `<uuid>.jpg` at the root of the bucket is accepted, the
  /// name `private.can_upload_review_media` allows.
  static String _photoPath(Object? answer) {
    final path =
        _field(answer, 'path') ??
        (answer is Map ? _field(answer['photo'], 'path') : null);
    if (path == null || !_photoName.hasMatch(path)) {
      throw const RemoteError(
        'photo_path_missing',
        detail: 'o banco não devolveu o caminho da foto; nada foi movido',
      );
    }
    return path;
  }

  static final RegExp _photoName = RegExp(
    r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}\.jpg$',
  );

  static String? _field(Object? map, String key) {
    if (map is! Map) return null;
    final value = map[key];
    return value is String ? value : null;
  }
}
