import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/day_availability.dart';
import 'package:horelia_cliente/features/booking/domain/entities/booking_draft.dart';
import 'package:horelia_cliente/features/booking/domain/entities/booking_outcome.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/place.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/professional.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/service.dart';
import 'package:horelia_core/horelia_core.dart';

part 'booking_state.freezed.dart';

/// Where the client is in the booking.
enum BookingStep {
  /// "Com quem?" (CLI-30), once for each service.
  professional,

  /// "Quando fica bom?" (CLI-31, and CLI-32 on a full day).
  schedule,

  /// "Confira e confirme" (CLI-33).
  review,

  /// "Esse horário acabou de ser reservado" (CLI-37).
  unavailable,
}

/// How a tap on "Confirmar agendamento" ended, for the screen to act on.
enum BookingConfirm {
  /// Booked: the state is [BookingDone].
  done,

  /// She is a guest: sign in and come back to the review.
  needsSignIn,

  /// Her sign-up is not complete: finish it and come back to the review.
  needsProfile,

  /// A choice of hers no longer holds: the state is back on the step to
  /// choose again (flow rule 14).
  choiceGone,

  /// Someone took the time first: the state shows what is closest.
  unavailable,

  /// The salon changed a price after the review: nothing was booked, and
  /// the review shows the prices of now to confirm again (spec 009, US-097).
  priceChanged,

  /// It did not work: the state carries why.
  failed,

  /// Nothing to confirm, or a confirmation is already on its way.
  ignored,
}

/// Why "Com quem?" opened again after a confirmation (CLI-30).
enum BookingNotice {
  /// The professional she chose no longer does the service.
  professionalLeft,

  /// The place turned "sem preferência" off: she chooses someone.
  noPreferenceOff,
}

/// What a tap on back did, for the screen to act on.
enum BookingBack {
  /// One step back: the screen stays.
  stepped,

  /// There is no step before: the screen closes.
  close,

  /// The booking is on its way: nothing moves until it answers.
  busy,
}

@freezed
sealed class BookingState with _$BookingState {
  /// Before the first load.
  const factory BookingState.initial() = BookingInitial;

  /// Loading the place, its services and its team.
  const factory BookingState.loading() = BookingLoading;

  /// The place could not load.
  const factory BookingState.failure(AppFailure failure) = BookingFailure;

  /// The link brought no service to book: she picks one at the place first.
  const factory BookingState.noServices({
    required String slug,

    /// The service she was booking left the place while she chose (spec
    /// 005, `service_unavailable`).
    @Default(false) bool serviceLeft,
  }) = BookingNoServices;

  /// "Agendar com {name}" brought no service: she picks one of the services
  /// of that professional, and the booking goes on with her.
  const factory BookingState.pickService({
    required Place place,
    required Professional professional,

    /// What she does at the place, in the order of the place.
    required List<Service> services,
  }) = BookingPickService;

  /// Booking, step by step.
  const factory BookingState.ready({
    required BookingDraft draft,
    required BookingStep step,

    /// Who does each service of the draft, in the same order.
    required List<List<Professional>> candidates,

    /// When the booking opened: what "Hoje" and "Amanhã" are counted from.
    required DateTime nowUtc,

    /// The service "Com quem?" is asking about.
    @Default(0) int lineIndex,

    /// The month on the calendar; null until the schedule opens.
    MonthAvailability? month,

    /// Loading or changing the month.
    @Default(false) bool monthLoading,

    /// The chosen day.
    ZonedDateTime? day,

    /// The free times of the chosen day; null while they load. Empty on a
    /// full day.
    List<ZonedDateTime>? slots,

    /// Why the free times of the chosen day did not load.
    AppFailure? slotsFailure,

    /// The free times closest to a full day or to a time that was taken.
    @Default(<ZonedDateTime>[]) List<ZonedDateTime> alternatives,

    /// The time someone else took first (CLI-37).
    ZonedDateTime? taken,

    /// The service was picked on this screen ([BookingPickService]): back
    /// from the first "Com quem?" returns to that choice.
    @Default(false) bool servicePickedHere,

    /// Booking.
    @Default(false) bool submitting,

    /// Whether "Sem preferência" is offered; the place may turn it off.
    @Default(true) bool noPreferenceAllowed,

    /// Why "Com quem?" opened again, until she chooses.
    BookingNotice? notice,

    /// Why the calendar or the booking did not work.
    AppFailure? failure,
  }) = BookingReady;

  /// Booked: the result screen takes over (CLI-35).
  const factory BookingState.done({required BookingOutcome outcome}) =
      BookingDone;
}

/// What the screens ask of a booking in the making.
extension BookingReadyDetails on BookingReady {
  /// The service "Com quem?" is asking about.
  BookingLine get line => draft.lines[lineIndex];

  /// Who can do the service "Com quem?" is asking about.
  List<Professional> get lineCandidates => candidates[lineIndex];

  /// "Continuar" on "Com quem?" can go on: someone is chosen, or "sem
  /// preferência" is offered.
  bool get lineChosen => line.professional != null || noPreferenceAllowed;

  /// The chosen day has no free time left (CLI-32).
  bool get dayIsFull => day != null && (slots?.isEmpty ?? false);

  /// Back goes to a step of the booking instead of closing it: always, but
  /// on the first "Com quem?" of a booking whose service came with the link.
  bool get hasStepBefore =>
      step != BookingStep.professional || lineIndex > 0 || servicePickedHere;
}
