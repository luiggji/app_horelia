import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_negocios/features/access/domain/entities/membership.dart';
import 'package:horelia_negocios/features/reviews/data/mappers/salon_reviews_mapper.dart';
import 'package:horelia_negocios/features/reviews/data/models/salon_reviews_dto.dart';
import 'package:horelia_negocios/features/reviews/domain/entities/place_review_stats.dart';
import 'package:horelia_negocios/features/reviews/domain/entities/salon_review.dart';
import 'package:horelia_negocios/features/reviews/domain/entities/salon_reviews_page.dart';

// The example answers of the database (spec 007, generated on the seed by
// supabase/tests/fixtures/generate.sh), read with the real DTOs and mappers.
Object? _fixture(String name) => jsonDecode(
  File('../../supabase/tests/fixtures/rpc/$name.json').readAsStringSync(),
);

void main() {
  group('list_salon_reviews (owner)', () {
    final page = SalonReviewsMapper.page(
      SalonReviewsPageDto.fromJson(_fixture('list_salon_reviews')),
    );

    test('reads the role, can_reply, the summary and every review', () {
      expect(page.role, MembershipRole.owner);
      expect(page.canReply, isTrue);
      expect(
        page.summary,
        const SalonReviewsSummary(
          count: 5,
          unanswered: 3,
          publicThreshold: 3,
          average: 4.6,
        ),
      );
      expect(page.reviews, hasLength(6));
      expect(page.nextCursor, isNull);
    });

    test('keeps the newest first, as the server sends', () {
      final dates = [for (final r in page.reviews) r.publishedAt];
      final sorted = [...dates]..sort((a, b) => b.compareTo(a));
      expect(dates, sorted);
    });

    test('reads a review with reply, photo, highlights and open request', () {
      final first = page.reviews.first;
      expect(first.authorName, 'Cliente A.');
      expect(first.initials, 'CA');
      expect(first.publishedAt.isUtc, isTrue);
      expect(first.highlights, [
        ReviewHighlight.result,
        ReviewHighlight.punctuality,
      ]);
      expect(first.serviceNames, ['Esmaltação em gel']);
      expect(first.photos.single.path, endsWith('.jpg'));
      expect(first.photos.single.smallPath, endsWith('.sm.jpg'));
      expect(first.reply?.public, isTrue);
      expect(first.reply?.notPublicReason, isNull);
      expect(first.report?.status, ReviewReportStatus.open);
      expect(first.report?.reason, ReviewReportReason.other);
      expect(first.unanswered, isFalse);
    });

    test('reads a review without text and the one taken down', () {
      expect(page.reviews[3].body, isNull);
      final down = page.reviews.last;
      expect(down.status, SalonReviewStatus.takenDown);
      expect(down.takenDownReason, 'Texto fora das regras de conteúdo');
      expect(down.unanswered, isFalse);
    });

    test('marks the unanswered as the summary counts them', () {
      expect(page.reviews.where((r) => r.unanswered), hasLength(3));
    });
  });

  test('list_salon_reviews (professional): no actions, never a request', () {
    final page = SalonReviewsMapper.page(
      SalonReviewsPageDto.fromJson(_fixture('list_salon_reviews.professional')),
    );
    expect(page.role, MembershipRole.professional);
    expect(page.canReply, isFalse);
    expect(page.reviews.every((r) => r.report == null), isTrue);
  });

  test('save_review_reply and delete_review_reply answer the review', () {
    final saved = SalonReviewsMapper.review(
      SalonReviewDto.fromJson(_fixture('save_review_reply')),
    );
    expect(saved?.reply?.body, 'Obrigada pelo carinho! Volte sempre.');
    final deleted = SalonReviewsMapper.review(
      SalonReviewDto.fromJson(_fixture('delete_review_reply')),
    );
    expect(deleted?.reply, isNull);
    expect(deleted?.unanswered, isTrue);
  });

  test('request_review_analysis answers the request', () {
    final json = _fixture('request_review_analysis')! as Map<String, dynamic>;
    final report = SalonReviewsMapper.report(
      ReviewReportDto.fromJson(json['report']),
    );
    expect(report?.status, ReviewReportStatus.open);
    expect(report?.reason, ReviewReportReason.other);
    expect(report?.createdAt, DateTime.parse('2026-12-02T02:14:40.377047Z'));
  });

  group('odd rows', () {
    Map<String, Object?> row([Map<String, Object?> extra = const {}]) => {
      'id': 'r1',
      'author_name': 'Bruna',
      'initials': 'B',
      'published_at': '2026-11-22T23:00:00+00:00',
      'rating': 4,
      'status': 'published',
      ...extra,
    };

    SalonReview? read(Map<String, Object?> json) =>
        SalonReviewsMapper.review(SalonReviewDto.fromJson(json));

    test('a status the salon never sees, or a bad rating, is left out', () {
      expect(read(row()), isNotNull);
      expect(read(row({'status': 'replaced'})), isNull);
      expect(read(row({'status': 'cancelled_no_show'})), isNull);
      expect(read(row({'rating': 0})), isNull);
      expect(read(row({'rating': '5'})), isNull);
      expect(read(row({'published_at': 'ontem'})), isNull);
      expect(read(row({'id': null})), isNull);
    });

    test('author_account_deleted: absent is false, as before the field', () {
      expect(read(row())?.authorAccountDeleted, isFalse);
      expect(
        read(row({'author_account_deleted': false}))?.authorAccountDeleted,
        isFalse,
      );
      expect(
        read(row({'author_account_deleted': true}))?.authorAccountDeleted,
        isTrue,
      );
      expect(
        read(row({'author_account_deleted': 'yes'}))?.authorAccountDeleted,
        isFalse,
      );
    });

    test('the entry the system opens never reaches the salon', () {
      final review = read(
        row({
          'report': {
            'id': 'p',
            'status': 'open',
            'reason': 'no_show_after_review',
          },
        }),
      );
      expect(review?.report, isNull);
    });

    test('a reply off the air says why', () {
      final review = read(
        row({
          'reply': {
            'body': 'Obrigada!',
            'updated_at': '2026-11-23T10:00:00+00:00',
            'edited': true,
            'public': false,
            'not_public_reason': 'author_account_deleted',
          },
        }),
      );
      expect(review?.reply?.public, isFalse);
      expect(review?.reply?.edited, isTrue);
      expect(
        review?.reply?.notPublicReason,
        ReplyNotPublicReason.authorAccountDeleted,
      );
      final other = read(
        row({
          'reply': {
            'body': 'Obrigada!',
            'updated_at': '2026-11-23T10:00:00+00:00',
            'public': false,
            'not_public_reason': 'something_new',
          },
        }),
      );
      expect(other?.reply?.notPublicReason, ReplyNotPublicReason.other);
    });

    test('unknown highlights and photos without a path are skipped', () {
      final review = read(
        row({
          'highlights': ['result', 'glitter'],
          'photos': [
            {'id': 'a', 'path': 'a.jpg'},
            {'id': 'b'},
          ],
          'body': '   ',
          'taken_down_reason': 'só quando tirada do ar',
        }),
      );
      expect(review?.highlights, [ReviewHighlight.result]);
      expect(review?.photos.single.smallPath, 'a.jpg');
      expect(review?.body, isNull);
      expect(review?.takenDownReason, isNull);
    });

    test('an empty answer reads as an empty page of a professional', () {
      final page = SalonReviewsMapper.page(SalonReviewsPageDto.fromJson(null));
      expect(page.role, MembershipRole.professional);
      expect(page.canReply, isFalse);
      expect(page.reviews, isEmpty);
      expect(page.summary.publicThreshold, 3);
    });
  });

  test('every reason and filter has its name in the database', () {
    expect(
      [
        for (final r in ReviewReportReason.values)
          SalonReviewsMapper.reasonCode(r),
      ],
      [
        'offensive',
        'personal_data',
        'advertising',
        'inappropriate_photo',
        'wrong_place',
        'other',
      ],
    );
    for (final reason in ReviewReportReason.values) {
      expect(
        SalonReviewsMapper.reasonOf(SalonReviewsMapper.reasonCode(reason)),
        reason,
      );
    }
    expect(SalonReviewsMapper.filterCode(ReviewFilter.all), 'all');
    expect(
      SalonReviewsMapper.filterCode(ReviewFilter.unanswered),
      'unanswered',
    );
    expect(
      SalonReviewsMapper.reportStatusOf('dismissed'),
      ReviewReportStatus.dismissed,
    );
    expect(
      SalonReviewsMapper.reportStatusOf('upheld'),
      ReviewReportStatus.upheld,
    );
    expect(SalonReviewsMapper.reportStatusOf('x'), isNull);
    expect(
      SalonReviewsMapper.highlightOf('fair_price'),
      ReviewHighlight.fairPrice,
    );
    expect(
      SalonReviewsMapper.highlightOf('ambience'),
      ReviewHighlight.ambience,
    );
    expect(SalonReviewsMapper.highlightOf('service'), ReviewHighlight.service);
  });

  group('get_public_place_reviews (the public numbers)', () {
    PlaceReviewStats read(String name) =>
        SalonReviewsMapper.stats(PlaceReviewStatsDto.fromJson(_fixture(name)));

    test('reads the stars, the highlights and the zone', () {
      final stats = read('get_public_place_reviews');
      expect(stats.starCounts, [3, 2, 0, 0, 0]);
      expect(stats.topHighlights, const [
        HighlightCount(highlight: ReviewHighlight.punctuality, count: 3),
        HighlightCount(highlight: ReviewHighlight.result, count: 3),
        HighlightCount(highlight: ReviewHighlight.service, count: 1),
      ]);
      expect(stats.zone?.name, 'America/Sao_Paulo');
    });

    test('below the threshold there are no numbers, only the zone', () {
      for (final name in [
        'get_public_place_reviews.few',
        'get_public_place_reviews.empty',
      ]) {
        final stats = read(name);
        expect(stats.starCounts, isNull);
        expect(stats.topHighlights, isEmpty);
        expect(stats.zone, isNotNull);
      }
    });

    test('odd counts, highlights and zones are left out', () {
      final stats = SalonReviewsMapper.stats(
        PlaceReviewStatsDto.fromJson({
          'summary': {
            'star_counts': [1, 2],
            'top_highlights': [
              {'code': 'glitter', 'count': 9},
              {'count': 2},
            ],
          },
          'timezone': 'Mars/Olympus',
        }),
      );
      expect(stats, const PlaceReviewStats());
    });
  });
}
