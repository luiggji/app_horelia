import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/appointment.dart';
import 'package:horelia_cliente/features/appointments/domain/repositories/appointments_repository.dart';
import 'package:horelia_cliente/features/appointments/ui/view_models/review_state.dart';
import 'package:horelia_core/horelia_core.dart';

/// Rating a visit that happened (CLI-44). The rating is of the place, never
/// of a professional.
class ReviewViewModel extends Cubit<ReviewState> {
  ReviewViewModel(this._appointments, this._id, {Appointment? appointment})
    : _known = appointment,
      super(const ReviewState.initial());

  final AppointmentsRepository _appointments;
  final String _id;
  final Appointment? _known;

  /// Shows the appointment the screen before already had, or loads it.
  /// The form only opens for a visit that can be rated.
  Future<void> load() async {
    final known = _known;
    if (known != null) {
      emit(_opening(known));
      return;
    }
    emit(const ReviewState.loading());
    final result = await _appointments.get(_id);
    if (isClosed) return;
    emit(switch (result) {
      Success(:final value) => _opening(value),
      Failure(:final failure) => ReviewState.failure(failure),
    });
  }

  ReviewState _opening(Appointment appointment) => appointment.canReview
      ? ReviewState.success(appointment: appointment)
      : ReviewState.unavailable(appointment: appointment);

  /// Picks the rating, from 1 to 5.
  void setRating(int rating) {
    final current = state;
    if (current is! ReviewSuccess || current.submitting) return;
    emit(current.copyWith(rating: rating, failure: null));
  }

  /// Marks or unmarks something she liked.
  void togglePraise(ReviewPraise praise) {
    final current = state;
    if (current is! ReviewSuccess || current.submitting) return;
    final praises = {...current.praises};
    if (!praises.remove(praise)) praises.add(praise);
    emit(current.copyWith(praises: praises));
  }

  /// Sends the review, with what she wrote in [text].
  Future<void> submit({String text = ''}) async {
    final before = state;
    if (before is! ReviewSuccess || before.submitting || before.rating == 0) {
      return;
    }
    emit(before.copyWith(submitting: true, failure: null));
    final comment = text.trim();
    final result = await _appointments.review(
      _id,
      rating: before.rating,
      // In the order of the screen, whatever the order she tapped.
      praises: [
        for (final praise in ReviewPraise.values)
          if (before.praises.contains(praise)) praise,
      ],
      text: comment.isEmpty ? null : comment,
    );
    if (isClosed) return;
    emit(switch (result) {
      Success(:final value) => ReviewState.done(appointment: value),
      // It stopped being possible meanwhile (rated somewhere else): trying
      // again would never work.
      Failure(
        failure: ConflictFailure(code: AppointmentConflicts.invalidStatus),
      ) =>
        ReviewState.unavailable(appointment: before.appointment),
      Failure(:final failure) => before.copyWith(failure: failure),
    });
  }
}
