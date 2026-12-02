import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/l10n/failure_messages.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_date.dart';
import 'package:horelia_negocios/features/reviews/domain/entities/salon_review.dart';
import 'package:horelia_negocios/features/reviews/domain/repositories/salon_reviews_repository.dart';
import 'package:horelia_negocios/l10n/gen/app_localizations.dart';

/// How NGW-05 writes the pieces of a review. Days are in the salon's time
/// zone, never the device's (CLAUDE.md, section 6, rule 7). The review
/// functions do not bring the zone; every salon of the beta is in São
/// Paulo time, the zone `horelia_core` gives to every launch city.
final EstablishmentTimeZone reviewsZone = EstablishmentTimeZone.saoPaulo;

/// "26 de nov.".
String reviewDate(AppLocalizations l10n, DateTime instant) {
  final date = SalonDate.of(instant, reviewsZone);
  return l10n.reviewsDate(date.day, l10n.monthShort('m${date.month}'));
}

/// "26 de nov. · Coloração".
String reviewMeta(AppLocalizations l10n, SalonReview review) {
  final date = reviewDate(l10n, review.publishedAt);
  if (review.serviceNames.isEmpty) return date;
  return l10n.reviewsMeta(date, review.serviceNames.join(', '));
}

/// "26 de nov. · Coloração · 3 estrelas", on top of the sheets.
String reviewMetaWithStars(AppLocalizations l10n, SalonReview review) =>
    l10n.reviewsMetaStars(
      reviewDate(l10n, review.publishedAt),
      review.serviceNames.join(', '),
      l10n.reviewsStars(review.rating),
    );

/// "Patrícia", for "A Patrícia recebe um aviso".
String firstNameOf(String author) {
  final words = author.trim().split(RegExp(r'\s+'));
  return words.isEmpty ? author : words.first;
}

String highlightLabel(AppLocalizations l10n, ReviewHighlight highlight) =>
    l10n.reviewsHighlight(highlight.name);

String reasonLabel(AppLocalizations l10n, ReviewReportReason reason) =>
    l10n.reviewsReason(reason.name);

String reasonShort(AppLocalizations l10n, ReviewReportReason reason) =>
    l10n.reviewsReasonShort(reason.name);

/// One line for a refusal of the reply or of the request.
String reviewFailureLine(AppLocalizations l10n, AppFailure failure) =>
    switch (failure) {
      ConflictFailure(code: SalonReviewCodes.reviewNotPublished) ||
      NotFoundFailure() => l10n.reviewsNotPublished,
      ConflictFailure(code: SalonReviewCodes.reportAlreadyDecided) =>
        l10n.reviewsReportAlreadyDecided,
      _ => failureLine(l10n, failure),
    };

/// Whether [failure] means the list behind is no longer true and has to be
/// read again when the sheet closes (rule 17).
bool reviewIsStale(AppFailure? failure) => switch (failure) {
  ConflictFailure(code: SalonReviewCodes.reviewNotPublished) ||
  ConflictFailure(code: SalonReviewCodes.reportAlreadyDecided) ||
  NotFoundFailure() => true,
  _ => false,
};
