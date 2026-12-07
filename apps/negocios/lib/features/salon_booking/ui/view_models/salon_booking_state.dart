import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/agenda_actions.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_appointment.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_date.dart';
import 'package:horelia_negocios/features/clients/domain/entities/salon_client.dart';
import 'package:horelia_negocios/features/salon_booking/domain/entities/booking.dart';

part 'salon_booking_state.freezed.dart';

/// The four steps of "Marcar" (NGW-20 to NGW-23).
enum BookingStep { client, services, time, review }

/// A free slot of the app, or a fit-in at any minute.
enum BookingTimeMode { free, fitIn }

/// Why a link to "Marcar" cannot open (rule 15).
enum BookingInvalidReason {
  /// `client` is not a live record she sees.
  client,

  /// `staff` is not an active professional of the salon, or not herself.
  staff,
}

/// Everything chosen so far, kept through every refusal (rule 13).
@freezed
abstract class BookingFlow with _$BookingFlow {
  const factory BookingFlow({
    required BookingCatalog catalog,
    required SalonDate today,
    required int year,
    required int month,
    @Default(BookingStep.client) BookingStep step,
    ClientContact? client,

    /// The record was made in this "Marcar" ("Cliente nova").
    @Default(false) bool newClient,
    @Default(<BookingLine>[]) List<BookingLine> lines,

    /// The professional the link asked for, chosen for each new service.
    String? presetStaffMemberId,
    @Default(BookingTimeMode.free) BookingTimeMode mode,
    MonthAvailability? monthDays,
    @Default(false) bool monthLoading,
    AppFailure? monthFailure,
    SalonDate? date,
    List<DateTime>? slots,
    @Default(false) bool slotsLoading,
    AppFailure? slotsFailure,
    DateTime? slot,

    /// The three nearest free starts after `slot_unavailable`.
    @Default(<DateTime>[]) List<DateTime> nearest,
    FitInTime? fitInTime,
    @Default('') String staffNote,

    /// The id of the request being sent; a new one after any change.
    String? requestId,
    @Default(false) bool submitting,
    AppFailure? refusal,

    /// "Marcar mesmo assim?" (`outside_hours`).
    BookingNeedsConfirmation? confirmation,

    /// What is in the way of the fit-in (`agenda_conflict`).
    @Default(<AgendaConflictItem>[]) List<AgendaConflictItem> conflict,
  }) = _BookingFlow;

  const BookingFlow._();

  /// The longest note for the team.
  static const int maxStaffNote = 300;

  /// Every service has its option chosen.
  bool get servicesReady =>
      lines.isNotEmpty && lines.every((line) => !line.needsVariant);

  /// A time is chosen: a free slot, or a day and an hour for the fit-in.
  bool get timeReady => switch (mode) {
    BookingTimeMode.free => slot != null,
    BookingTimeMode.fitIn => date != null && fitInTime != null,
  };

  bool get canReview => client != null && servicesReady && timeReady;

  bool get canSubmit =>
      canReview && !submitting && staffNote.length <= maxStaffNote;

  /// Whether [to] can be opened now: each step needs the ones before.
  bool canOpen(BookingStep to) => switch (to) {
    BookingStep.client => true,
    BookingStep.services => client != null,
    BookingStep.time => client != null && servicesReady,
    BookingStep.review => canReview,
  };

  Duration get duration =>
      lines.fold(Duration.zero, (sum, line) => sum + line.duration);

  /// The total, when every price is known.
  Money? get price {
    Money? total;
    for (final line in lines) {
      final value = line.price;
      if (value == null) return null;
      total = total == null ? value : total + value;
    }
    return total;
  }
}

/// "Marcar" for a client (US-080, US-081, US-082).
@freezed
sealed class SalonBookingState with _$SalonBookingState {
  const factory SalonBookingState.loading() = SalonBookingLoading;

  /// The salon or its services could not be read (offline or an error).
  const factory SalonBookingState.failure(AppFailure failure) =
      SalonBookingFailure;

  /// The link names a client or a professional that does not fit; the
  /// screen offers the way back to the agenda.
  const factory SalonBookingState.invalid(BookingInvalidReason reason) =
      SalonBookingInvalid;

  /// The salon has no service on the air.
  const factory SalonBookingState.empty() = SalonBookingEmpty;

  const factory SalonBookingState.ready(BookingFlow flow) = SalonBookingReady;

  /// Booked: the screen closes and opens the appointment on the agenda.
  const factory SalonBookingState.done(SalonAppointment appointment) =
      SalonBookingDone;
}
