import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_negocios/features/access/domain/entities/membership.dart';
import 'package:horelia_negocios/features/reviews/domain/entities/salon_review.dart';

part 'salon_reviews_page.freezed.dart';

/// "Todas" or "Sem resposta" (on the air and without a reply).
enum ReviewFilter { all, unanswered }

/// The rating of the salon and its counts. [count] and [unanswered] always
/// come, so the owner understands why the clients do not see the rating yet.
@freezed
abstract class SalonReviewsSummary with _$SalonReviewsSummary {
  const factory SalonReviewsSummary({
    required int count,
    required int unanswered,
    required int publicThreshold,

    /// Null while [count] is below [publicThreshold] (the rule of the 3
    /// reviews, answer 5).
    double? average,
  }) = _SalonReviewsSummary;

  const SalonReviewsSummary._();

  /// The clients do not see the rating yet.
  bool get belowThreshold => average == null || count < publicThreshold;
}

/// One page of the salon's reviews, the newest first (FR-029).
@freezed
abstract class SalonReviewsPage with _$SalonReviewsPage {
  const factory SalonReviewsPage({
    required MembershipRole role,

    /// Only the owner and the manager reply and ask for analysis (answer 6).
    required bool canReply,
    required SalonReviewsSummary summary,
    @Default(<SalonReview>[]) List<SalonReview> reviews,
    String? nextCursor,
  }) = _SalonReviewsPage;
}
