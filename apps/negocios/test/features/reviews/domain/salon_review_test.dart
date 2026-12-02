import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_negocios/features/reviews/domain/entities/review_photo_request.dart';
import 'package:horelia_negocios/features/reviews/domain/entities/salon_review.dart';
import 'package:horelia_negocios/features/reviews/domain/entities/salon_reviews_page.dart';

SalonReview _review({
  SalonReviewStatus status = SalonReviewStatus.published,
  ReviewReply? reply,
  ReviewReport? report,
  List<ReviewPhoto> photos = const [],
}) => SalonReview(
  id: 'r1',
  authorName: 'Juliana M.',
  initials: 'JM',
  publishedAt: DateTime.utc(2026, 11, 29, 18),
  rating: 5,
  status: status,
  reply: reply,
  report: report,
  photos: photos,
);

final _reply = ReviewReply(body: 'Obrigada!', updatedAt: DateTime.utc(2026));

ReviewReport _report(ReviewReportStatus status) => ReviewReport(
  id: 'p1',
  status: status,
  reason: ReviewReportReason.offensive,
);

void main() {
  group('SalonReview', () {
    test('is unanswered only on the air and without a reply', () {
      expect(_review().unanswered, isTrue);
      expect(_review(reply: _reply).unanswered, isFalse);
      expect(_review(status: SalonReviewStatus.takenDown).unanswered, isFalse);
    });

    test('asks for analysis only on the air, without an open or kept one', () {
      expect(_review().canRequestAnalysis, isTrue);
      expect(
        _review(report: _report(ReviewReportStatus.upheld)).canRequestAnalysis,
        isTrue,
      );
      expect(
        _review(report: _report(ReviewReportStatus.open)).canRequestAnalysis,
        isFalse,
      );
      expect(
        _review(report: _report(ReviewReportStatus.dismissed))
            .canRequestAnalysis,
        isFalse,
        reason: 'report_already_decided: never again for the same review',
      );
      expect(
        _review(status: SalonReviewStatus.takenDown).canRequestAnalysis,
        isFalse,
      );
    });

    test('knows a photo was taken down while the review stays', () {
      const live = ReviewPhoto(id: 'a', path: 'a.jpg', smallPath: 'a.sm.jpg');
      const down = ReviewPhoto(
        id: 'b',
        path: 'b.jpg',
        smallPath: 'b.sm.jpg',
        takenDown: true,
      );
      expect(_review(photos: [live]).hasPhotoTakenDown, isFalse);
      expect(_review(photos: [live, down]).hasPhotoTakenDown, isTrue);
      expect(
        _review(
          status: SalonReviewStatus.takenDown,
          photos: [down],
        ).hasPhotoTakenDown,
        isFalse,
      );
    });

    test('compares by value', () {
      expect(_review(), _review());
      expect(_review(reply: _reply), isNot(_review()));
    });
  });

  test('only "Outro motivo" needs a note', () {
    expect(
      [
        for (final r in ReviewReportReason.values)
          if (r.needsNote) r,
      ],
      [ReviewReportReason.other],
    );
  });

  group('SalonReviewsSummary', () {
    test('the clients see the rating from the threshold on', () {
      const below = SalonReviewsSummary(
        count: 2,
        unanswered: 1,
        publicThreshold: 3,
      );
      const above = SalonReviewsSummary(
        count: 5,
        unanswered: 1,
        publicThreshold: 3,
        average: 4.6,
      );
      expect(below.belowThreshold, isTrue);
      expect(above.belowThreshold, isFalse);
      expect(
        above.copyWith(average: null).belowThreshold,
        isTrue,
        reason: 'no average means the clients do not see one',
      );
    });
  });

  test('ReviewPhotoRequest compares the address and the headers', () {
    final a = ReviewPhotoRequest(
      url: Uri.parse('https://x/a.jpg'),
      headers: const {'apikey': 'k', 'Authorization': 'Bearer t'},
    );
    final b = ReviewPhotoRequest(
      url: Uri.parse('https://x/a.jpg'),
      headers: const {'Authorization': 'Bearer t', 'apikey': 'k'},
    );
    expect(a, b);
    expect(a.hashCode, b.hashCode);
    expect(
      a,
      isNot(
        ReviewPhotoRequest(
          url: Uri.parse('https://x/a.jpg'),
          headers: const {'apikey': 'k'},
        ),
      ),
    );
  });
}
