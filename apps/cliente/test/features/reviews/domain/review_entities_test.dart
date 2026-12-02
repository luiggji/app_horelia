import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/my_review.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/place_reviews_page.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/review_author.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/review_draft.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/review_filter.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/review_highlight.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/review_photo_draft.dart';
import 'package:horelia_core/horelia_core.dart';

void main() {
  final at = ZonedDateTime.fromUtc(
    DateTime.utc(2026, 12, 2, 15),
    EstablishmentTimeZone.saoPaulo,
  );

  group('ReviewAuthor.initialsOf', () {
    test('takes the first letter of the first and of the last word', () {
      expect(ReviewAuthor.initialsOf('Juliana M.'), 'JM');
      expect(ReviewAuthor.initialsOf('lívia de souza'), 'LS');
    });

    test('takes one letter of a single name and none of an empty one', () {
      expect(ReviewAuthor.initialsOf('Lívia'), 'L');
      expect(ReviewAuthor.initialsOf('   '), '');
    });

    test('keeps a letter with an accent whole', () {
      expect(ReviewAuthor.initialsOf('Érica Ó.'), 'ÉÓ');
    });
  });

  group('ReviewHighlight', () {
    test('reads the codes of the database, and none it does not know', () {
      expect(ReviewHighlight.fromCode('fair_price'), ReviewHighlight.fairPrice);
      expect(ReviewHighlight.fromCode('service'), ReviewHighlight.service);
      expect(ReviewHighlight.fromCode('speed'), isNull);
    });

    test('keeps the order of the screen, whatever the order chosen', () {
      expect(
        ReviewHighlight.ordered({
          ReviewHighlight.fairPrice,
          ReviewHighlight.service,
          ReviewHighlight.result,
        }),
        [
          ReviewHighlight.service,
          ReviewHighlight.result,
          ReviewHighlight.fairPrice,
        ],
      );
    });

    test('has the same values as the review_highlight type', () {
      expect(ReviewHighlight.values.map((value) => value.code), [
        'service',
        'punctuality',
        'result',
        'ambience',
        'fair_price',
      ]);
    });
  });

  group('names and initials', () {
    test('her review draws the letters from her name', () {
      final review = MyReview(
        id: 'r1',
        appointmentId: 'a1',
        status: MyReviewStatus.published,
        rating: 5,
        authorName: 'Lívia S.',
        publishedAt: at,
      );
      expect(review.authorInitials, 'LS');
    });

    test('a public review uses the letters of the answer, or the name', () {
      final review = PublicReview(
        id: 'r1',
        authorName: 'Juliana M.',
        publishedAt: at,
        rating: 5,
        initials: 'JX',
      );
      expect(review.authorInitials, 'JX');
      expect(review.copyWith(initials: null).authorInitials, 'JM');
      expect(review.copyWith(initials: ' ').authorInitials, 'JM');
    });
  });

  group('ReviewDraft', () {
    const draft = ReviewDraft(appointmentId: 'a1', requestId: 'q1');
    final photo = ReviewPhotoDraft(
      id: 'p1',
      large: Uint8List(1),
      small: Uint8List(1),
      width: 10,
      height: 10,
    );

    test('needs a rating', () {
      expect(draft.blocker, ReviewDraftBlocker.noRating);
      expect(draft.copyWith(rating: 4).blocker, isNull);
    });

    test('takes up to 500 characters after trimming', () {
      final rated = draft.copyWith(rating: 5);
      expect(rated.copyWith(body: '  ${'a' * 500}  ').blocker, isNull);
      expect(
        rated.copyWith(body: 'a' * 501).blocker,
        ReviewDraftBlocker.bodyTooLong,
      );
    });

    test('with photos, needs the statement', () {
      final withPhoto = draft.copyWith(rating: 5, photos: [photo]);
      expect(withPhoto.blocker, ReviewDraftBlocker.photoStatementMissing);
      expect(withPhoto.copyWith(photosAuthorized: true).blocker, isNull);
    });

    test('sends no text when only spaces were typed', () {
      expect(draft.copyWith(body: '   ').trimmedBody, isNull);
      expect(draft.copyWith(body: ' Amei! ').trimmedBody, 'Amei!');
    });

    test('a photo is uploaded once it has its path', () {
      expect(photo.isUploaded, isFalse);
      expect(
        photo
            .copyWith(
              uploaded: const UploadedPhoto(
                path: 'p1.jpg',
                width: 10,
                height: 10,
                byteSize: 1,
              ),
            )
            .isUploaded,
        isTrue,
      );
    });
  });

  group('the reviews of a place', () {
    test('the shares of each star', () {
      const summary = RatingSummary(
        average: 4.6,
        count: 5,
        starCounts: [3, 2, 0, 0, 0],
      );
      expect(summary.starShares, [0.6, 0.4, 0, 0, 0]);
      expect(summary.copyWith(count: 0).starShares, [0, 0, 0, 0, 0]);
    });

    test('a page says whether there is more and whether it is empty', () {
      const page = PlaceReviewsPage(
        summary: null,
        filters: [],
        reviews: [],
        totalLive: 0,
      );
      expect(page.isEmpty, isTrue);
      expect(page.hasMore, isFalse);
      expect(page.copyWith(nextCursor: 'c', totalLive: 2).hasMore, isTrue);
    });

    test('a niche filter is neither "Todas" nor "Com fotos"', () {
      expect(ReviewFilter.all.isNiche, isFalse);
      expect(ReviewFilter.photos.isNiche, isFalse);
      expect(const ReviewFilter('unhas').isNiche, isTrue);
    });
  });
}
