import 'package:horelia_cliente/features/reviews/domain/entities/my_review.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/review_context.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/review_draft.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/review_highlight.dart';
import 'package:horelia_core/horelia_core.dart';

/// The appointment of the review screens in the tests.
const String reviewAppointmentId = 'appointment-manicure-anterior';

/// An instant read in São Paulo.
ZonedDateTime reviewAt(int month, int day, [int hour = 12]) =>
    ZonedDateTime.fromUtc(
      DateTime.utc(2026, month, day, hour + 3),
      EstablishmentTimeZone.saoPaulo,
    );

/// The place of the boards of CLI-44.
const ReviewPlace reviewPlace = ReviewPlace(
  id: 'place-studio-bela-flor',
  slug: 'studio-bela-flor',
  name: 'Studio Bela Flor',
  initials: 'BF',
  accentColor: 0xFF5E7A64,
);

/// A visit she can review.
final ReviewContext canReview = ReviewContext(
  appointmentId: reviewAppointmentId,
  state: ReviewContextState.canReview,
  place: reviewPlace,
  services: const ['Manicure em gel'],
  deadline: reviewAt(12, 31, 0),
);

/// Her review on the profile of the place.
final MyReview myReview = MyReview(
  id: 'review-1',
  appointmentId: reviewAppointmentId,
  status: MyReviewStatus.published,
  rating: 5,
  authorName: 'Lívia S.',
  publishedAt: reviewAt(12, 2, 16),
  highlights: const [ReviewHighlight.service, ReviewHighlight.result],
  serviceNames: const ['Manicure em gel'],
  body: 'A Bianca foi caprichosa e o esmalte durou três semanas sem lascar.',
  storePromptEligible: true,
);

/// A visit she already reviewed.
final ReviewContext reviewed = canReview.copyWith(
  state: ReviewContextState.reviewed,
  review: myReview,
);

/// The context of [state], with no review.
ReviewContext contextIn(ReviewContextState state) =>
    canReview.copyWith(state: state);

/// The draft the screen opens with.
const ReviewDraft emptyDraft = ReviewDraft(
  appointmentId: reviewAppointmentId,
  requestId: 'request-1',
);
