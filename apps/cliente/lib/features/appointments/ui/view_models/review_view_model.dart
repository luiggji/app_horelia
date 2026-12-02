import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_auth/horelia_auth.dart';
import 'package:horelia_cliente/app/observability/analytics.dart';
import 'package:horelia_cliente/features/appointments/ui/view_models/review_state.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/review_context.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/review_draft.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/review_highlight.dart';
import 'package:horelia_cliente/features/reviews/domain/repositories/reviews_repository.dart';
import 'package:horelia_cliente/features/reviews/domain/use_cases/submit_review.dart';
import 'package:horelia_core/horelia_core.dart';

/// Reviewing a visit that happened (CLI-44; spec 007, US-072). It opens by
/// itself from a link (rule 15): the database says whether the visit can
/// be reviewed, and the screen shows each case. The rating is of the place,
/// never of a professional.
class ReviewViewModel extends Cubit<ReviewState> {
  ReviewViewModel(
    this._reviews,
    this._submit,
    this._appointmentId, {
    required String Function() newRequestId,
    AuthRepository? auth,
    this._analytics = const DisabledAnalytics(),
    this._origin = ReviewOrigin.link,
  }) : _requestId = newRequestId(),
       super(const ReviewState.initial()) {
    // A guest signs in and comes back: it loads again (rule 16). Only from
    // the invitation, so a session refresh never wipes what she wrote.
    _session = auth?.watchSession().listen((_) {
      if (state is ReviewGuest) unawaited(load());
    });
  }

  final ReviewsRepository _reviews;
  final SubmitReview _submit;
  final String _appointmentId;
  final Analytics _analytics;
  final ReviewOrigin _origin;
  StreamSubscription<AuthSession>? _session;

  /// Chosen once, when the screen opens: a double tap and trying again land
  /// on the same review (rule 13).
  final String _requestId;

  bool _opened = false;

  /// What she had written when the send found her session over: the form
  /// takes it back once she signs in again (rule 13 and 16).
  ReviewDraft? _keptDraft;

  @override
  Future<void> close() async {
    await _session?.cancel();
    await super.close();
  }

  /// Asks whether the visit can be reviewed, also to try again.
  Future<void> load() async {
    emit(const ReviewState.loading());
    final result = await _reviews.context(_appointmentId);
    if (isClosed) return;
    switch (result) {
      case Success(:final value):
        emit(_opening(value));
        if (!_opened) {
          _opened = true;
          unawaited(
            _analytics.track(
              'review_opened',
              properties: {'from': _origin.name},
            ),
          );
        }
      case Failure(failure: UnauthenticatedFailure()):
        emit(const ReviewState.guest());
      case Failure(failure: NotFoundFailure()):
        emit(
          const ReviewState.unavailable(
            reason: ReviewUnavailableReason.notFound,
          ),
        );
      case Failure(:final failure):
        emit(ReviewState.failure(failure));
    }
  }

  ReviewState _opening(ReviewContext context) => switch (context.state) {
    ReviewContextState.canReview => ReviewState.success(
      context: context,
      draft: _takeKeptDraft(context.appointmentId),
    ),
    ReviewContextState.reviewed => switch (context.review) {
      final review? => ReviewState.reviewed(context: context, review: review),
      null => ReviewState.unavailable(
        reason: ReviewUnavailableReason.notAllowed,
        context: context,
      ),
    },
    ReviewContextState.notYet => ReviewState.unavailable(
      reason: ReviewUnavailableReason.notYet,
      context: context,
    ),
    ReviewContextState.notAllowed => ReviewState.unavailable(
      reason: ReviewUnavailableReason.notAllowed,
      context: context,
    ),
    ReviewContextState.windowClosed => ReviewState.unavailable(
      reason: ReviewUnavailableReason.windowClosed,
      context: context,
    ),
  };

  ReviewDraft _takeKeptDraft(String appointmentId) {
    final kept = _keptDraft;
    _keptDraft = null;
    return kept != null && kept.appointmentId == appointmentId
        ? kept
        : ReviewDraft(appointmentId: appointmentId, requestId: _requestId);
  }

  /// The form, when it can still change.
  ReviewSuccess? get _editable {
    final current = state;
    return current is ReviewSuccess && !current.submitting ? current : null;
  }

  void _edit(ReviewDraft Function(ReviewDraft draft) change) {
    final current = _editable;
    if (current == null) return;
    emit(current.copyWith(draft: change(current.draft)));
  }

  /// Picks the rating, from 1 to 5.
  void setRating(int rating) {
    if (rating < 1 || rating > 5) return;
    _edit((draft) => draft.copyWith(rating: rating));
  }

  /// Marks or unmarks something she liked.
  void toggleHighlight(ReviewHighlight highlight) => _edit((draft) {
    final chosen = {...draft.highlights};
    if (!chosen.remove(highlight)) chosen.add(highlight);
    return draft.copyWith(highlights: chosen);
  });

  /// What she wrote, as she types it.
  void setBody(String body) => _edit((draft) => draft.copyWith(body: body));

  /// "Tenho autorização de quem aparece nestas fotos".
  void setPhotosAuthorized({required bool authorized}) =>
      _edit((draft) => draft.copyWith(photosAuthorized: authorized));

  /// Sends the review. Locked while it goes; a double tap sends once; a
  /// failure keeps everything with the notice (rule 13).
  Future<void> submit() async {
    final before = _editable;
    if (before == null || before.draft.blocker != null) return;
    emit(before.copyWith(submitting: true, failure: null));
    final outcome = await _submit(
      before.draft,
      onPhoto: (id, step) {
        final now = state;
        if (isClosed || now is! ReviewSuccess) return;
        emit(now.copyWith(photos: {...now.photos, id: step}));
      },
    );
    if (isClosed) return;
    final now = state;
    final current = now is ReviewSuccess ? now : before;
    final draft = outcome.draft;
    switch (outcome.result) {
      case Success(value: final review):
        unawaited(
          _analytics.track(
            'review_submitted',
            properties: {
              'rating': review.rating,
              'highlight_count': draft.highlights.length,
              'has_text': draft.trimmedBody != null,
              'photo_count': draft.photos.length,
            },
          ),
        );
        emit(ReviewState.done(review: review));
      case Failure(:final failure):
        unawaited(
          _analytics.track(
            'review_failed',
            properties: {'code': _code(failure)},
          ),
        );
        switch (failure) {
          case ConflictFailure(code: ConflictCodes.reviewNotAllowed):
            emit(
              ReviewState.unavailable(
                reason: ReviewUnavailableReason.noLongerAllowed,
                context: current.context,
              ),
            );
          case ConflictFailure(code: ConflictCodes.reviewWindowClosed):
            emit(
              ReviewState.unavailable(
                reason: ReviewUnavailableReason.windowClosed,
                context: current.context,
              ),
            );
          case NotFoundFailure():
            emit(
              const ReviewState.unavailable(
                reason: ReviewUnavailableReason.notFound,
              ),
            );
          // Reviewed meanwhile, on another phone: show that review.
          case ConflictFailure(code: ConflictCodes.reviewAlreadyExists):
            await load();
          // The session is over (it expired, or the account was deleted
          // elsewhere and the app already signed out): the same road as
          // opening it as a guest, with what she wrote kept for the return.
          case UnauthenticatedFailure():
          case ConflictFailure(code: ConflictCodes.accountDeleted):
            _keptDraft = draft;
            emit(const ReviewState.guest());
          default:
            emit(
              current.copyWith(
                draft: draft,
                submitting: false,
                failure: failure,
              ),
            );
        }
    }
  }

  /// Deletes her review, once she confirmed. The visit then shows again as
  /// the database says: the form while within the 30 days.
  Future<void> deleteReview() async {
    final before = state;
    if (before is! ReviewReviewed || before.deleting) return;
    emit(before.copyWith(deleting: true, failure: null));
    final result = await _reviews.delete(before.review.id);
    if (isClosed) return;
    switch (result) {
      case Success():
        unawaited(_analytics.track('review_deleted'));
        await load();
      case Failure(failure: NotFoundFailure()):
        await load();
      case Failure(:final failure):
        emit(before.copyWith(failure: failure));
    }
  }

  /// The code of a failure for the measure, never with personal data.
  static String _code(AppFailure failure) => switch (failure) {
    ConflictFailure(:final code) => code ?? 'conflict',
    NetworkFailure() => 'network',
    UnauthenticatedFailure() => 'unauthenticated',
    PermissionFailure() => 'permission',
    NotFoundFailure() => 'not_found',
    ValidationFailure() => 'validation',
    ServerFailure() => 'server',
    UnexpectedFailure() => 'unexpected',
  };
}
