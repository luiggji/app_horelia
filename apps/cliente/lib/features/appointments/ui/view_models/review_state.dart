import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/appointment.dart';
import 'package:horelia_core/horelia_core.dart';

part 'review_state.freezed.dart';

@freezed
sealed class ReviewState with _$ReviewState {
  /// Before the appointment is known.
  const factory ReviewState.initial() = ReviewInitial;

  /// Loading the appointment.
  const factory ReviewState.loading() = ReviewLoading;

  /// Rating the visit (CLI-44).
  const factory ReviewState.success({
    required Appointment appointment,

    /// From 1 to 5; 0 while she has not picked a star.
    @Default(0) int rating,

    /// What she liked most.
    @Default(<ReviewPraise>{}) Set<ReviewPraise> praises,

    /// Sending.
    @Default(false) bool submitting,

    /// Why sending did not work.
    AppFailure? failure,
  }) = ReviewSuccess;

  /// Sent.
  const factory ReviewState.done({required Appointment appointment}) =
      ReviewDone;

  /// There is nothing to rate: the visit already has her rating, did not
  /// happen yet or was cancelled. A link or an old notification can bring
  /// her here.
  const factory ReviewState.unavailable({required Appointment appointment}) =
      ReviewUnavailable;

  /// The appointment could not load.
  const factory ReviewState.failure(AppFailure failure) = ReviewFailure;
}
