import 'package:horelia_catalog_import/src/remote/gateway.dart';

/// The private bucket of the review photos (spec 007). Nothing is moved
/// out of it: a photo taken down stops being served by the read policy
/// `public.can_read_review_media`, both versions at once.
const String reviewMediaBucket = 'review-media';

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

/// The reason of the entry the system opens when the salon marks "faltou"
/// after the review was published; no salon picks it.
const String systemReportReason = 'no_show_after_review';

/// The label of [reason], the six of US-076 or the one of the system.
String reportReasonLabel(String reason) => reason == systemReportReason
    ? 'faltou depois da avaliação (entrada do sistema)'
    : reportReasonLabels[reason] ?? reason;

/// The states of a request (`public.review_report_status`).
const List<String> reportStatuses = ['open', 'upheld', 'dismissed'];

/// The refusals of the review functions, as the admin reads them.
const Map<String, String> reviewRefusals = {
  'forbidden': 'esta conta não é admin da Horélia',
  'not_found': 'o id não existe',
  'review_not_published': 'a avaliação não está no ar',
  'review_not_taken_down': 'a avaliação não está tirada do ar',
  'report_not_open': 'o pedido já foi decidido',
  'reason_required': 'falta o motivo',
  'reason_too_short': 'o motivo precisa ter 10 caracteres ou mais',
  'reason_too_long': 'o motivo pode ter no máximo 300 caracteres',
  'report_already_decided':
      'o salão já teve um pedido recusado sobre esta avaliação e não pede '
      'de novo',
  'invalid_request':
      'pedido inválido (o motivo "faltou depois da avaliação" é só do '
      'sistema; "outro" pede um recado de 10 a 300 caracteres)',
};

/// A decision reason the database would refuse, caught before signing in.
class ReasonError implements Exception {
  /// The reason breaks the rule [code] (`reason_too_short`,
  /// `reason_too_long`).
  const ReasonError(this.code);

  /// The code of the rule.
  final String code;

  @override
  String toString() => code;
}

/// The reason of a decision, trimmed: 10 to 300 characters, the rule of
/// `private.moderation_reason` (spec 004) and of the reason columns of
/// spec 007. The author reads it on her card (FR-020). Characters are
/// counted as `char_length` does in the database (code points): an emoji
/// is one character, not the two UTF-16 units of `String.length`.
String checkDecisionReason(String reason) {
  final trimmed = reason.trim();
  final characters = trimmed.runes.length;
  if (characters < 10) throw const ReasonError('reason_too_short');
  if (characters > 300) throw const ReasonError('reason_too_long');
  return trimmed;
}

/// An answer that does not have the shape of the contract.
RemoteError _shape(String what) => RemoteError(
  'unexpected_answer',
  detail: 'o banco respondeu $what fora do formato do contrato',
);

Map<String, dynamic> _object(Object? value, String what) {
  if (value is Map) return value.cast<String, dynamic>();
  throw _shape(what);
}

String _string(Map<String, dynamic> map, String key, String what) {
  final value = map[key];
  if (value is String) return value;
  throw _shape(what);
}

String? _optional(Map<String, dynamic> map, String key) {
  final value = map[key];
  return value is String ? value : null;
}

/// A photo of a review: `path` and `small_path` in the private bucket, and
/// whether it is taken down.
class ReviewPhoto {
  /// A photo.
  const ReviewPhoto({
    required this.id,
    required this.path,
    required this.smallPath,
    required this.takenDown,
  });

  /// A photo of an admin answer (`private.review_photos_json`, or the
  /// answer of the photo functions).
  factory ReviewPhoto.fromJson(Object? json) {
    final map = _object(json, 'uma foto');
    return ReviewPhoto(
      id: _string(map, 'id', 'uma foto'),
      path: _string(map, 'path', 'uma foto'),
      smallPath: _string(map, 'small_path', 'uma foto'),
      takenDown: map['taken_down'] == true,
    );
  }

  /// The id.
  final String id;

  /// The large version in [reviewMediaBucket].
  final String path;

  /// The small version in [reviewMediaBucket].
  final String smallPath;

  /// Whether the read policy closes it.
  final bool takenDown;
}

/// The review a request is about.
class ReportedReview {
  /// A review.
  const ReportedReview({
    required this.id,
    required this.status,
    required this.rating,
    required this.body,
    required this.authorName,
    required this.publishedAt,
    required this.photos,
  });

  /// The `review` of `admin_list_review_reports`.
  factory ReportedReview.fromJson(Object? json) {
    final map = _object(json, 'uma avaliação');
    return ReportedReview(
      id: _string(map, 'id', 'uma avaliação'),
      status: _string(map, 'status', 'uma avaliação'),
      rating: map['rating'] is int ? map['rating'] as int : null,
      body: _optional(map, 'body'),
      authorName: _optional(map, 'author_name'),
      publishedAt: _optional(map, 'published_at'),
      photos: [
        for (final p in (map['photos'] as List? ?? const []))
          ReviewPhoto.fromJson(p),
      ],
    );
  }

  /// The id.
  final String id;

  /// `published`, `taken_down`, `replaced`, `cancelled_no_show`...
  final String status;

  /// 1 to 5.
  final int? rating;

  /// The text, if any.
  final String? body;

  /// The name she signs with.
  final String? authorName;

  /// When it went live.
  final String? publishedAt;

  /// The photos, taken down or not.
  final List<ReviewPhoto> photos;
}

/// A request for analysis as the admin reads it
/// (`admin_list_review_reports`).
class ReviewReport {
  /// A request.
  const ReviewReport({
    required this.id,
    required this.establishmentId,
    required this.establishmentSlug,
    required this.establishmentName,
    required this.reason,
    required this.source,
    required this.note,
    required this.status,
    required this.createdAt,
    required this.decidedAt,
    required this.decisionReason,
    required this.review,
  });

  /// One item of `admin_list_review_reports`.
  factory ReviewReport.fromJson(Object? json) {
    final map = _object(json, 'um pedido');
    final salon = _object(map['establishment'], 'o salão de um pedido');
    final source = _string(map, 'source', 'um pedido');
    if (source != 'salon' && source != 'system') throw _shape('um pedido');
    return ReviewReport(
      id: _string(map, 'id', 'um pedido'),
      establishmentId: _string(salon, 'id', 'o salão de um pedido'),
      establishmentSlug: _optional(salon, 'slug'),
      establishmentName: _optional(salon, 'name'),
      reason: _string(map, 'reason', 'um pedido'),
      source: source,
      note: _optional(map, 'note'),
      status: _string(map, 'status', 'um pedido'),
      createdAt: _optional(map, 'created_at'),
      decidedAt: _optional(map, 'decided_at'),
      decisionReason: _optional(map, 'decision_reason'),
      review: map['review'] == null
          ? null
          : ReportedReview.fromJson(map['review']),
    );
  }

  /// The id.
  final String id;

  /// The salon.
  final String establishmentId;

  /// Its slug.
  final String? establishmentSlug;

  /// Its name.
  final String? establishmentName;

  /// One of [reportReasonLabels], or [systemReportReason].
  final String reason;

  /// `salon` (the owner or a manager asked) or `system` (the entry
  /// [systemReportReason], with no one who asked).
  final String source;

  /// Whether the system opened it.
  bool get bySystem => source == 'system';

  /// The note of the salon.
  final String? note;

  /// One of [reportStatuses].
  final String status;

  /// When it was opened.
  final String? createdAt;

  /// When it was decided.
  final String? decidedAt;

  /// The reason of the decision.
  final String? decisionReason;

  /// The review, or null when the author deleted it.
  final ReportedReview? review;
}

/// The review after a decision, in the salon's shape
/// (`private.review_json(..., 'salon')`).
class ReviewDecision {
  /// A review after a decision.
  const ReviewDecision({
    required this.id,
    required this.status,
    required this.takenDownReason,
    required this.reportId,
    required this.reportStatus,
    required this.replyPublic,
    required this.replyNotPublicReason,
  });

  /// The answer of `admin_take_down_review` and `admin_restore_review`.
  factory ReviewDecision.fromJson(Object? json) {
    final map = _object(json, 'a avaliação');
    final report = map['report'] is Map
        ? _object(map['report'], 'o pedido')
        : null;
    final reply = map['reply'] is Map
        ? _object(map['reply'], 'a resposta')
        : null;
    return ReviewDecision(
      id: _string(map, 'id', 'a avaliação'),
      status: _string(map, 'status', 'a avaliação'),
      takenDownReason: _optional(map, 'taken_down_reason'),
      reportId: report == null ? null : _optional(report, 'id'),
      reportStatus: report == null ? null : _optional(report, 'status'),
      replyPublic: reply == null ? null : reply['public'] == true,
      replyNotPublicReason: reply == null
          ? null
          : _optional(reply, 'not_public_reason'),
    );
  }

  /// The id.
  final String id;

  /// `taken_down`, `published` or `replaced`.
  final String status;

  /// The reason the author reads, while taken down.
  final String? takenDownReason;

  /// The request of the salon the salon sees (never the system's entry).
  final String? reportId;

  /// Its status.
  final String? reportStatus;

  /// Whether the salon's reply shows to the public; null without a reply.
  final bool? replyPublic;

  /// Why not (`author_account_deleted`).
  final String? replyNotPublicReason;
}

/// A request after `admin_dismiss_review_report`.
class DismissedReport {
  /// A dismissed request.
  const DismissedReport({
    required this.id,
    required this.status,
    required this.reason,
  });

  /// The answer `{ "report": { id, status, reason, ... } }`.
  factory DismissedReport.fromJson(Object? json) {
    final report = _object(_object(json, 'o pedido')['report'], 'o pedido');
    return DismissedReport(
      id: _string(report, 'id', 'o pedido'),
      status: _string(report, 'status', 'o pedido'),
      reason: _string(report, 'reason', 'o pedido'),
    );
  }

  /// The id.
  final String id;

  /// `dismissed`.
  final String status;

  /// The reason; [systemReportReason] when it was the system's entry.
  final String reason;

  /// Whether it was the system's entry.
  bool get bySystem => reason == systemReportReason;
}

/// The admin decisions on reviews (spec 007, US-076, FR-034), through the
/// `admin_*` functions of contracts/rpc-salao-e-admin.md. No review table
/// is read directly and no file is moved: the photos sit in the private
/// bucket [reviewMediaBucket] and the read policy follows the database.
class ReviewModeration {
  /// Decisions through [gateway], signed in as the admin.
  ReviewModeration(this.gateway);

  /// The project.
  final CatalogGateway gateway;

  /// The requests in [status] (`admin_list_review_reports`), oldest first
  /// as the database orders them.
  Future<List<ReviewReport>> reports(String status) async {
    final answer = await gateway.rpc('admin_list_review_reports', {
      'p_status': status,
    });
    if (answer is! List) throw _shape('a lista de pedidos');
    return [for (final r in answer) ReviewReport.fromJson(r)];
  }

  /// Takes the review [id] down with [reason]; the open request of the
  /// salon closes as `upheld` in the database.
  Future<ReviewDecision> takeDownReview(String id, String reason) async {
    final answer = await gateway.rpc('admin_take_down_review', {
      'p_review_id': id,
      'p_reason': checkDecisionReason(reason),
    });
    return ReviewDecision.fromJson(answer);
  }

  /// Brings the review [id] back: `published`, or `replaced` when she
  /// already has another one live. The decision of the request stays.
  Future<ReviewDecision> restoreReview(String id) async {
    final answer = await gateway.rpc('admin_restore_review', {
      'p_review_id': id,
    });
    return ReviewDecision.fromJson(answer);
  }

  /// Takes the photo [id] down with [reason]; the open request of the
  /// salon closes as `upheld` (the system's entry does not).
  Future<ReviewPhoto> takeDownPhoto(String id, String reason) async {
    final answer = await gateway.rpc('admin_take_down_review_photo', {
      'p_photo_id': id,
      'p_reason': checkDecisionReason(reason),
    });
    return ReviewPhoto.fromJson(answer);
  }

  /// Brings the photo [id] back.
  Future<ReviewPhoto> restorePhoto(String id) async {
    final answer = await gateway.rpc('admin_restore_review_photo', {
      'p_photo_id': id,
    });
    return ReviewPhoto.fromJson(answer);
  }

  /// Refuses the request (or the system's entry) [reportId] with
  /// [reason]; the review stays as it is (US-076, scenario 4).
  Future<DismissedReport> dismiss(String reportId, String reason) async {
    final answer = await gateway.rpc('admin_dismiss_review_report', {
      'p_report_id': reportId,
      'p_reason': checkDecisionReason(reason),
    });
    return DismissedReport.fromJson(answer);
  }
}
