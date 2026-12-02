import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/demo/demo_ids.dart';
import 'package:horelia_negocios/features/reviews/data/services/salon_reviews_service.dart';
import 'package:horelia_negocios/features/reviews/domain/entities/review_photo_request.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// The reviews of the demonstration, answered exactly as the functions of
/// rpc-salao-e-admin.md, with the same refusals, until `HORELIA_REAL_DATA`
/// is on. The Studio Bela Flor is seen as the owner, the Espaço Dália as a
/// professional and the Salão Primavera has none yet.
class DemoSalonReviewsService implements SalonReviewsService {
  DemoSalonReviewsService({this._clock = const SystemClock()}) {
    _reviews = _seed(_clock.nowUtc());
  }

  final Clock _clock;
  late final List<Map<String, Object?>> _reviews;
  var _reportCount = 0;

  static const int _publicThreshold = 3;

  @override
  Future<Object?> listSalonReviews({
    required String establishmentId,
    required String filter,
    String? cursor,
  }) async {
    final role = switch (establishmentId) {
      DemoIds.belaFlor => 'owner',
      DemoIds.dalia => 'professional',
      DemoIds.primavera => 'manager',
      _ => null,
    };
    if (role == null) {
      throw const PostgrestException(message: 'forbidden', code: '42501');
    }
    if (filter != 'all' && filter != 'unanswered') {
      throw const PostgrestException(message: 'invalid_filter', code: 'P0001');
    }
    final all = establishmentId == DemoIds.primavera
        ? const <Map<String, Object?>>[]
        : _reviews;
    final professional = role == 'professional';
    bool unanswered(Map<String, Object?> review) =>
        review['status'] == 'published' && review['reply'] == null;
    final published = all.where((r) => r['status'] == 'published').toList();
    final ratings = [for (final r in published) r['rating']! as int];
    final average = ratings.isEmpty
        ? null
        : ratings.reduce((a, b) => a + b) / ratings.length;
    return {
      'role': role,
      'can_reply': !professional,
      'summary': {
        'average': published.length >= _publicThreshold
            ? (average! * 10).round() / 10
            : null,
        'count': published.length,
        'unanswered': all.where(unanswered).length,
        'public_threshold': _publicThreshold,
      },
      'reviews': [
        for (final review in all)
          if (filter == 'all' || unanswered(review))
            if (professional) Map.of(review)..remove('report') else review,
      ],
      'next_cursor': null,
    };
  }

  @override
  Future<Object?> saveReviewReply(String reviewId, String body) async {
    final review = _find(reviewId);
    if (review['status'] != 'published') {
      throw const PostgrestException(
        message: 'review_not_published',
        code: 'P0001',
      );
    }
    final clean = body.trim();
    if (clean.isEmpty || clean.length > 500) {
      throw const PostgrestException(message: 'invalid_request', code: 'P0001');
    }
    final current = review['reply'] as Map<String, Object?>?;
    if (current?['body'] != clean) {
      review['reply'] = {
        'body': clean,
        'updated_at': _clock.nowUtc().toIso8601String(),
        'edited': current != null,
        'public': true,
        'not_public_reason': null,
      };
    }
    return review;
  }

  @override
  Future<Object?> deleteReviewReply(String reviewId) async {
    final review = _find(reviewId)..['reply'] = null;
    return review;
  }

  @override
  Future<Object?> requestReviewAnalysis(
    String reviewId,
    String reason,
    String? note,
  ) async {
    final review = _find(reviewId);
    if (review['status'] != 'published') {
      throw const PostgrestException(
        message: 'review_not_published',
        code: 'P0001',
      );
    }
    final length = note?.trim().length ?? 0;
    if ((reason == 'other' && (length < 10 || length > 300)) ||
        length > 300 ||
        reason == 'no_show_after_review') {
      throw const PostgrestException(message: 'invalid_request', code: 'P0001');
    }
    final report = review['report'] as Map<String, Object?>?;
    if (report?['status'] == 'open') return {'report': report};
    if (report?['status'] == 'dismissed') {
      throw const PostgrestException(
        message: 'report_already_decided',
        code: 'P0001',
      );
    }
    final created = <String, Object?>{
      'id': 'demo-report-${++_reportCount}',
      'reason': reason,
      'status': 'open',
      'created_at': _clock.nowUtc().toIso8601String(),
      'decided_at': null,
      'decision_reason': null,
    };
    review['report'] = created;
    return {'report': created};
  }

  /// The public read: only salons open to the clients have one (the Salão
  /// Primavera is closed and answers `not_found`, as the real function).
  @override
  Future<Object?> getPublicPlaceReviews(String establishmentId) async {
    if (establishmentId != DemoIds.belaFlor &&
        establishmentId != DemoIds.dalia) {
      throw const PostgrestException(message: 'not_found', code: 'P0002');
    }
    final published = _reviews.where((r) => r['status'] == 'published');
    final stars = [
      for (var star = 5; star >= 1; star--)
        published.where((r) => r['rating'] == star).length,
    ];
    final highlights = <String, int>{};
    for (final review in published) {
      for (final code in review['highlights']! as List<String>) {
        highlights[code] = (highlights[code] ?? 0) + 1;
      }
    }
    final top = highlights.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final enough = published.length >= _publicThreshold;
    return {
      'summary': {
        'count': enough ? published.length : 0,
        'total_live': published.length,
        'star_counts': enough ? stars : null,
        'top_highlights': enough
            ? [
                for (final entry in top.take(3))
                  {'code': entry.key, 'count': entry.value},
              ]
            : null,
      },
      'timezone': 'America/Sao_Paulo',
    };
  }

  /// The demonstration has no files: the cards show the neutral image.
  @override
  ReviewPhotoRequest? photo(String path) => null;

  Map<String, Object?> _find(String reviewId) {
    for (final review in _reviews) {
      if (review['id'] == reviewId) return review;
    }
    throw const PostgrestException(message: 'not_found', code: 'P0002');
  }

  static List<Map<String, Object?>> _seed(DateTime now) {
    String daysAgo(int days, [int hour = 15]) => DateTime.utc(
      now.year,
      now.month,
      now.day - days,
      hour,
    ).toIso8601String();
    Map<String, Object?> photo(String id, {bool takenDown = false}) => {
      'id': 'demo-photo-$id',
      'path': 'demo-$id.jpg',
      'small_path': 'demo-$id.sm.jpg',
      'width': 1536,
      'height': 2048,
      'taken_down': takenDown,
    };
    Map<String, Object?> review(
      String id, {
      required String author,
      required String initials,
      required int age,
      required String service,
      required int rating,
      List<String> highlights = const [],
      String? body,
      List<Map<String, Object?>> photos = const [],
      String status = 'published',
      String? takenDownReason,
      Map<String, Object?>? reply,
      Map<String, Object?>? report,
      bool authorAccountDeleted = false,
    }) => {
      'id': 'demo-review-$id',
      'author_name': author,
      'initials': initials,
      'published_at': daysAgo(age),
      'service_names': [service],
      'rating': rating,
      'highlights': highlights,
      'body': body,
      'photos': photos,
      'status': status,
      'taken_down_reason': takenDownReason,
      'reply': reply,
      'report': report,
      'author_account_deleted': authorAccountDeleted,
    };
    return [
      review(
        'patricia',
        author: 'Patrícia G.',
        initials: 'PG',
        age: 1,
        service: 'Coloração',
        rating: 3,
        highlights: ['result'],
        body:
            'O resultado ficou lindo, mas esperei 25 minutos para ser '
            'atendida e ninguém avisou do atraso.',
      ),
      review(
        'juliana',
        author: 'Juliana M.',
        initials: 'JM',
        age: 3,
        service: 'Manicure em gel',
        rating: 5,
        highlights: ['result', 'punctuality'],
        body:
            'A Bianca é muito caprichosa. O esmalte durou três semanas sem '
            'lascar.',
        photos: [photo('juliana-1'), photo('juliana-2')],
        reply: {
          'body': 'Obrigada pelo carinho, Juliana! Esperamos você de novo.',
          'updated_at': daysAgo(2),
          'edited': false,
          'public': true,
          'not_public_reason': null,
        },
      ),
      review(
        'renata',
        author: 'Renata A.',
        initials: 'RA',
        age: 5,
        service: 'Escova',
        rating: 1,
        body: 'Péssima, a moça é uma [palavrão]. Nunca mais volto.',
        report: {
          'id': 'demo-report-renata',
          'reason': 'offensive',
          'status': 'open',
          'decided_at': null,
          'decision_reason': null,
        },
      ),
      review(
        'camila',
        author: 'Camila T.',
        initials: 'CT',
        age: 8,
        service: 'Progressiva',
        rating: 4,
        highlights: ['result'],
        body: 'Cabelo alinhado e com brilho. Voltarei para a manutenção.',
      ),
      review(
        'luana',
        author: 'Luana M.',
        initials: 'LM',
        age: 9,
        service: 'Manicure',
        rating: 2,
        body: 'Não gostei da cor e ninguém me ofereceu para refazer.',
        report: {
          'id': 'demo-report-luana',
          'reason': 'other',
          'status': 'dismissed',
          'decided_at': daysAgo(7),
          'decision_reason': 'A avaliação não fere as regras.',
        },
      ),
      review(
        'debora',
        author: 'Débora N.',
        initials: 'DN',
        age: 12,
        service: 'Design de sobrancelhas',
        rating: 1,
        body: 'Liguem para a Carla no (43) 9 0000-0000 e vejam o que ela fez.',
        status: 'taken_down',
        takenDownReason: 'Dado pessoal',
        report: {
          'id': 'demo-report-debora',
          'reason': 'personal_data',
          'status': 'upheld',
          'decided_at': daysAgo(10),
          'decision_reason': 'Dado pessoal',
        },
      ),
      review(
        'fernanda',
        author: 'Fernanda L.',
        initials: 'FL',
        age: 15,
        service: 'Escova modelada',
        rating: 5,
        highlights: ['result', 'service'],
        body: 'Amei o resultado e o atendimento da Ana Paula!',
        photos: [photo('fernanda-1'), photo('fernanda-2', takenDown: true)],
        report: {
          'id': 'demo-report-fernanda',
          'reason': 'inappropriate_photo',
          'status': 'upheld',
          'decided_at': daysAgo(13),
          'decision_reason': 'Foto imprópria',
        },
        reply: {
          'body': 'Que bom que gostou, Fernanda!',
          'updated_at': daysAgo(14),
          'edited': false,
          'public': true,
          'not_public_reason': null,
        },
      ),
      review(
        'cliente',
        author: 'Cliente da Horélia',
        authorAccountDeleted: true,
        initials: 'CH',
        age: 20,
        service: 'Corte feminino',
        rating: 5,
        highlights: ['ambience'],
        body: 'Ambiente acolhedor e corte impecável.',
        reply: {
          'body': 'Obrigada pela visita!',
          'updated_at': daysAgo(19),
          'edited': false,
          'public': false,
          'not_public_reason': 'author_account_deleted',
        },
      ),
    ];
  }
}
