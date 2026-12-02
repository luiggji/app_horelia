import 'package:horelia_cliente/features/reviews/domain/entities/place_reviews_page.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/review_filter.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/review_highlight.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/review_photo.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/review_reply.dart';
import 'package:horelia_core/horelia_core.dart';

/// Pages of the reviews of a place (CLI-24, spec 007) for the tests of the
/// tab: the board's "Juliana M.", a plain one and the summaries.

final ZonedDateTime _nov2 = ZonedDateTime.fromUtc(
  DateTime.utc(2026, 11, 2, 13),
  EstablishmentTimeZone.saoPaulo,
);

/// With highlights, two photos and the reply of the salon.
final PublicReview juliana = PublicReview(
  id: 'review-juliana',
  authorName: 'Juliana M.',
  publishedAt: _nov2,
  rating: 5,
  serviceNames: const ['Manicure em gel'],
  highlights: const [ReviewHighlight.result, ReviewHighlight.punctuality],
  body: 'A Bianca é muito caprichosa. O esmalte durou três semanas sem lascar.',
  photos: const [
    ReviewPhoto(
      url: 'https://storage.test/object/authenticated/review-media/a.jpg',
      smallUrl:
          'https://storage.test/object/authenticated/review-media/a.sm.jpg',
      width: 1536,
      height: 2048,
    ),
    ReviewPhoto(
      url: 'https://storage.test/object/authenticated/review-media/b.jpg',
      smallUrl:
          'https://storage.test/object/authenticated/review-media/b.sm.jpg',
      width: 1536,
      height: 2048,
    ),
  ],
  reply: ReviewReply(
    body: 'Obrigada pelo carinho, Juliana! Esperamos você de novo.',
    establishmentName: 'Studio Bela Flor',
    updatedAt: _nov2.add(const Duration(days: 1)),
  ),
);

/// Only the stars and one highlight, no text.
final PublicReview renata = PublicReview(
  id: 'review-renata',
  authorName: 'Renata A.',
  publishedAt: _nov2.add(const Duration(days: -5)),
  rating: 4,
  serviceNames: const ['Esmaltação'],
  highlights: const [ReviewHighlight.result],
);

/// A review of [index], for long lists.
PublicReview reviewNumber(int index) => PublicReview(
  id: 'review-$index',
  authorName: 'Cliente $index.',
  publishedAt: _nov2.add(Duration(days: -index)),
  rating: 5,
  body: 'Avaliação $index',
);

/// 128 reviews, 4.9, with the highlights of the board.
const RatingSummary boardSummary = RatingSummary(
  average: 4.9,
  count: 128,
  starCounts: [110, 13, 4, 1, 0],
  topHighlights: [
    HighlightCount(highlight: ReviewHighlight.punctuality, count: 32),
    HighlightCount(highlight: ReviewHighlight.result, count: 28),
    HighlightCount(highlight: ReviewHighlight.service, count: 25),
  ],
);

/// "Todas", "Com fotos", "Cabelo" and "Unhas".
const List<ReviewFilterOption> boardFilters = [
  ReviewFilterOption(filter: ReviewFilter.all, count: 128),
  ReviewFilterOption(filter: ReviewFilter.photos, count: 40),
  ReviewFilterOption(filter: ReviewFilter('cabelo'), count: 0, name: 'Cabelo'),
  ReviewFilterOption(filter: ReviewFilter('unhas'), count: 90, name: 'Unhas'),
];

/// The first page of the board: 128 reviews, more to come.
final PlaceReviewsPage boardPage = PlaceReviewsPage(
  summary: boardSummary,
  filters: boardFilters,
  reviews: [juliana, renata],
  totalLive: 128,
  nextCursor: 'cursor-2',
  accentColor: 0xFF5E7D63,
);

/// Two reviews only: no average, bars or highlights.
final PlaceReviewsPage fewPage = PlaceReviewsPage(
  summary: null,
  filters: const [
    ReviewFilterOption(filter: ReviewFilter.all, count: 2),
    ReviewFilterOption(filter: ReviewFilter.photos, count: 1),
    ReviewFilterOption(filter: ReviewFilter('unhas'), count: 2, name: 'Unhas'),
  ],
  reviews: [juliana, renata],
  totalLive: 2,
);

/// A place with no review on the air.
const PlaceReviewsPage emptyPage = PlaceReviewsPage(
  summary: null,
  filters: [
    ReviewFilterOption(filter: ReviewFilter.all, count: 0),
    ReviewFilterOption(filter: ReviewFilter.photos, count: 0),
  ],
  reviews: [],
  totalLive: 0,
);
