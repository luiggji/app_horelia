// The review answers of the database (supabase/tests/fixtures/rpc, written
// by supabase/tests/fixtures/generate.sh on the seed) read by the real DTOs
// and the mapper.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/features/reviews/data/mappers/review_mapper.dart';
import 'package:horelia_cliente/features/reviews/data/models/review_models.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/my_review.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/review_context.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/review_filter.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/review_highlight.dart';

const String _fixtures = '../../supabase/tests/fixtures/rpc';

Object? _fixture(String name) =>
    jsonDecode(File('$_fixtures/$name.json').readAsStringSync());

const ReviewMapper _mapper = ReviewMapper(
  catalogMediaUrl: _catalog,
  reviewMediaUrl: _review,
);

String _catalog(String path) => 'https://catalog.test/$path';
String _review(String path) => 'https://review.test/$path';

void main() {
  group('get_review_context', () {
    test('a visit she can review', () {
      final context = _mapper.context(
        ReviewContextDto.read(_fixture('get_review_context')),
      );
      expect(context.state, ReviewContextState.canReview);
      expect(context.appointmentId, '1fed3483-728a-4a29-aab7-ecf8f9618fd0');
      expect(context.place.name, 'Studio Bela Flor');
      expect(context.place.initials, 'SF');
      expect(context.place.accentColor, 0xFFB63B64);
      expect(context.place.logoUrl, isNull);
      expect(context.services, ['Esmaltação em gel']);
      expect(context.review, isNull);
      // The end of the 30th day in the zone of the place: midnight there.
      final deadline = context.deadline!;
      expect(deadline.utc, DateTime.utc(2026, 12, 30, 3));
      expect((deadline.day, deadline.hour), (30, 0));
    });

    test('a visit she already reviewed, with her review', () {
      final context = _mapper.context(
        ReviewContextDto.read(_fixture('get_review_context.reviewed')),
      );
      expect(context.state, ReviewContextState.reviewed);
      final review = context.review!;
      expect(review.status, MyReviewStatus.published);
      expect(review.rating, 5);
      expect(review.authorName, 'Cliente A.');
      expect(review.authorInitials, 'CA');
      expect(review.body, 'Amei o resultado!');
      // In the order of the screen, not of the answer.
      expect(review.highlights, [
        ReviewHighlight.punctuality,
        ReviewHighlight.result,
      ]);
      expect(review.serviceNames, ['Esmaltação em gel']);
      // 02:14 UTC is still 1 December in São Paulo.
      expect((review.publishedAt.day, review.publishedAt.hour), (1, 23));
      final photo = review.photos.single;
      expect(
        photo.url,
        'https://review.test/5eed0007-0000-4000-8000-0000000000a1.jpg',
      );
      expect(
        photo.smallUrl,
        'https://review.test/5eed0007-0000-4000-8000-0000000000a1.sm.jpg',
      );
      expect((photo.width, photo.height, photo.takenDown), (1536, 2048, false));
    });

    test('reads the logo of the place from the bucket of the catalog', () {
      final json = _fixture('get_review_context')! as Map<String, dynamic>;
      (json['place'] as Map<String, dynamic>)['logo'] = {
        'id': 'l1',
        'path': 'logo.jpg',
        'small_path': 'logo.sm.jpg',
      };
      final context = _mapper.context(ReviewContextDto.read(json));
      expect(context.place.logoUrl, 'https://catalog.test/logo.sm.jpg');
    });

    test('every state of the database', () {
      for (final (value, state) in [
        ('can_review', ReviewContextState.canReview),
        ('reviewed', ReviewContextState.reviewed),
        ('not_yet', ReviewContextState.notYet),
        ('not_allowed', ReviewContextState.notAllowed),
        ('window_closed', ReviewContextState.windowClosed),
      ]) {
        expect(ReviewMapper.contextState(value), state);
      }
      expect(() => ReviewMapper.contextState('maybe'), throwsFormatException);
    });
  });

  group('submit_review', () {
    test('the review just published', () {
      final review = _mapper.myReview(
        AuthorReviewDto.read(_fixture('submit_review')),
        ReviewMapper.zone('America/Sao_Paulo'),
      );
      expect(review.id, 'bd603970-d49b-4d3b-a72f-983244b2a62e');
      expect(review.status, MyReviewStatus.published);
      expect(review.storePromptEligible, isTrue);
      expect(review.replacedReviewId, isNull);
      expect(review.reply, isNull);
    });

    test('every situation of a review', () {
      for (final (value, status) in [
        ('published', MyReviewStatus.published),
        ('replaced', MyReviewStatus.replaced),
        ('cancelled_no_show', MyReviewStatus.cancelledNoShow),
        ('taken_down', MyReviewStatus.takenDown),
      ]) {
        expect(ReviewMapper.status(value), status);
      }
      expect(() => ReviewMapper.status('hidden'), throwsFormatException);
    });
  });

  test('delete_my_review', () {
    final dto = DeletedReviewDto.read(_fixture('delete_my_review'));
    expect(dto.canReview, isTrue);
    expect(dto.appointmentId, '1fed3483-728a-4a29-aab7-ecf8f9618fd0');
  });

  group('get_public_place_reviews', () {
    test('a place with 3 or more: the rating, the bars and the highlights', () {
      final page = _mapper.placeReviews(
        PlaceReviewsDto.read(_fixture('get_public_place_reviews')),
      );
      final summary = page.summary!;
      expect(summary.average, 4.6);
      expect(summary.count, 5);
      expect(summary.starCounts, [3, 2, 0, 0, 0]);
      expect(summary.topHighlights.map((item) => item.highlight), [
        ReviewHighlight.punctuality,
        ReviewHighlight.result,
        ReviewHighlight.service,
      ]);
      expect(page.totalLive, 5);
      expect(page.hasMore, isFalse);
      expect(page.accentColor, 0xFFB63B64);
      expect(page.filters.map((option) => option.filter), [
        ReviewFilter.all,
        ReviewFilter.photos,
        const ReviewFilter('cabelo'),
        const ReviewFilter('unhas'),
      ]);
      expect(page.filters[3].name, 'Unhas');
      expect(page.filters[3].count, 3);

      final withReply = page.reviews[1];
      expect(withReply.authorName, 'Juliana M.');
      expect(withReply.authorInitials, 'JM');
      expect(withReply.reply!.establishmentName, 'Studio Bela Flor');
      expect(withReply.reply!.body, 'Obrigada pelo carinho, Juliana!');
      expect(withReply.reply!.edited, isFalse);
      expect(withReply.photos.single.id, isNull);
      expect(
        withReply.photos.single.smallUrl,
        'https://review.test/5eed0007-0000-4000-8000-0000000000f1.sm.jpg',
      );
      // 23:00 UTC of 23 November is 20:00 in São Paulo.
      expect(page.reviews.last.publishedAt.hour, 20);
      expect(page.reviews.last.highlights, [
        ReviewHighlight.punctuality,
        ReviewHighlight.fairPrice,
      ]);
    });

    test('a place with 2: no rating, the reviews and their number', () {
      final page = _mapper.placeReviews(
        PlaceReviewsDto.read(_fixture('get_public_place_reviews.few')),
      );
      expect(page.summary, isNull);
      expect(page.totalLive, 2);
      expect(page.reviews, hasLength(2));
      expect(page.reviews.last.body, isNull);
      expect(page.accentColor, isNull);
    });

    test('a place with none', () {
      final page = _mapper.placeReviews(
        PlaceReviewsDto.read(_fixture('get_public_place_reviews.empty')),
      );
      expect(page.summary, isNull);
      expect(page.isEmpty, isTrue);
      expect(page.reviews, isEmpty);
    });

    test('a highlight this build does not know is left out', () {
      final json =
          _fixture('get_public_place_reviews')! as Map<String, dynamic>;
      ((json['reviews'] as List).first as Map<String, dynamic>)['highlights'] =
          ['speed', 'result'];
      final page = _mapper.placeReviews(PlaceReviewsDto.read(json));
      expect(page.reviews.first.highlights, [ReviewHighlight.result]);
    });

    test('an answer without its zone breaks the contract', () {
      final json = _fixture('get_public_place_reviews')! as Map<String, dynamic>
        ..remove('timezone');
      expect(() => PlaceReviewsDto.read(json), throwsFormatException);
    });
  });
}
