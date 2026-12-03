import 'package:meta/meta.dart';

/// Why a value was rejected by a validator.
///
/// The interface maps each reason to a message through `AppLocalizations`,
/// so no user-facing text lives here.
enum ValidationReason {
  /// Nothing was typed.
  required,

  /// Shorter than the minimum length.
  tooShort,

  /// Longer than the maximum length.
  tooLong,

  /// A full name was expected, but only one word was given.
  fullNameRequired,

  /// Contains characters that are not allowed.
  invalidCharacters,

  /// Does not have the expected shape.
  invalidFormat,

  /// Has the wrong number of digits.
  invalidLength,

  /// The phone area code (DDD) does not exist in Brazil.
  unknownAreaCode,

  /// A landline was given where a mobile number is required.
  notMobile,

  /// The check digits of a CPF or CNPJ do not match.
  invalidCheckDigits,

  /// The IANA time zone name is unknown.
  unknownTimeZone,

  /// The sign-in code is wrong or has expired.
  invalidCode,
}

/// Known values of [ConflictFailure.code].
///
/// Business rules refused by a database function (RPC) arrive with their own
/// code, written in the function (ADR-0019), such as `outside_booking_window`.
abstract final class ConflictCodes {
  /// The time slot was taken a moment before (agenda exclusion, ADR-0006).
  static const String slotUnavailable = 'slot_unavailable';

  /// The record already exists (unique constraint).
  static const String alreadyExists = 'already_exists';

  /// A record this one points to does not exist anymore (foreign key).
  static const String missingReference = 'missing_reference';

  /// Too many attempts in a short time, such as asking for the sign-in code.
  static const String rateLimited = 'rate_limited';

  // Agenda and booking (spec 005), used by both apps.

  /// The establishment is not open for booking (draft, under review,
  /// suspended or closed).
  static const String establishmentUnavailable = 'establishment_unavailable';

  /// The client already has the maximum number of future bookings at the
  /// establishment.
  static const String bookingLimitReached = 'booking_limit_reached';

  /// The client has another booking at the same time, at any establishment.
  static const String clientOverlap = 'client_overlap';

  /// A chosen service was taken down while the client was choosing.
  static const String serviceUnavailable = 'service_unavailable';

  /// The chosen professional is no longer active or no longer does the
  /// service.
  static const String professionalUnavailable = 'professional_unavailable';

  /// "No preference" was chosen at an establishment that turned it off.
  static const String noPreferenceDisabled = 'no_preference_disabled';

  /// The note to the establishment is longer than allowed.
  static const String noteTooLong = 'note_too_long';

  /// The waitlist day is in the past, beyond the horizon or a closed day.
  static const String waitlistDateInvalid = 'waitlist_date_invalid';

  /// The client already has the maximum number of active waitlist entries
  /// at the establishment; the detail is the limit.
  static const String waitlistLimitReached = 'waitlist_limit_reached';

  /// A year, month or day that is null or out of range.
  static const String invalidPeriod = 'invalid_period';

  /// A block, time off or account link would overlap an active commitment.
  static const String agendaConflict = 'agenda_conflict';

  /// The account has no complete sign-up (name and phone).
  static const String profileIncomplete = 'profile_incomplete';

  // Account and access (spec 003).

  /// The account was deleted, here or on another device (spec 003, FR-024).
  static const String accountDeleted = 'account_deleted';

  /// Deleting the account needs an e-mail code checked in the last minutes
  /// (spec 003, FR-028).
  static const String reauthenticationRequired = 'reauthentication_required';

  /// She is the only active owner of an establishment that is still open, so
  /// the account cannot be deleted yet (spec 003, Q2).
  static const String soleOwner = 'sole_owner';

  /// The sign-in provider is not available on this device, such as Google
  /// without the Google services (spec 003, FR-015).
  static const String providerUnavailable = 'provider_unavailable';

  /// "Mais perto" or a distance was asked without the client's location
  /// (spec 004, contracts/public-read.md).
  static const String locationRequired = 'location_required';

  /// A filter, an order, a page or a text the public search does not take,
  /// such as a text of more than 100 characters and 8 words (spec 004).
  static const String invalidFilter = 'invalid_filter';

  // Push and notification preferences (spec 006, contracts/rpc-push.md).

  /// The code of the device is empty or longer than allowed.
  static const String invalidPushToken = 'invalid_push_token';

  /// The build of the app is of a flavor the back end does not know.
  static const String invalidPushFlavor = 'invalid_push_flavor';

  /// A notification preference the back end does not know.
  static const String invalidPreferenceKey = 'invalid_preference_key';

  /// A notification preference with no value.
  static const String invalidPreferenceValue = 'invalid_preference_value';

  // Favorites and reviews (spec 007, contracts/rpc-cliente.md).

  /// The account already keeps the most favorites allowed (500).
  static const String favoritesLimitReached = 'favorites_limit_reached';

  /// The appointment cannot be reviewed: not hers, not done, cancelled, a
  /// no-show or the establishment closed.
  static const String reviewNotAllowed = 'review_not_allowed';

  /// More than 30 days went by since the appointment was done.
  static const String reviewWindowClosed = 'review_window_closed';

  /// The appointment already has a review.
  static const String reviewAlreadyExists = 'review_already_exists';

  /// A review with photos needs the statement that whoever appears in them
  /// allowed it.
  static const String photoAuthorizationRequired =
      'photo_authorization_required';

  /// A photo of the review is not in the storage, not hers or not valid.
  static const String reviewPhotoInvalid = 'review_photo_invalid';

  /// The review is not published, so the establishment cannot reply to it
  /// or ask for its analysis.
  static const String reviewNotPublished = 'review_not_published';

  /// The review already has an open request for analysis.
  static const String reviewReportOpen = 'review_report_open';

  // Salon catalog, team and hours by the salon (spec 009, contracts/rpc.md).

  /// The change sent to the preview has an unknown kind or invalid fields.
  static const String invalidChange = 'invalid_change';

  /// The professional is deactivated, so no service can be given to her.
  static const String staffMemberInactive = 'staff_member_inactive';

  /// The professional is still active, so her data cannot be erased.
  static const String staffMemberActive = 'staff_member_active';

  /// The salon was edited in Horélia Negócios after the last import (admin
  /// tool).
  static const String salonEditedSinceImport = 'salon_edited_since_import';

  /// The establishment is closed: it can be read, never changed.
  static const String establishmentClosed = 'establishment_closed';

  /// The name of the service is empty or too long.
  static const String invalidServiceName = 'invalid_service_name';

  /// The salon already has a service with this name.
  static const String serviceNameTaken = 'service_name_taken';

  /// The price mode needs a price.
  static const String priceRequired = 'price_required';

  /// The price mode "sob avaliação" takes no price.
  static const String priceNotAllowed = 'price_not_allowed';

  /// The price is negative or too high.
  static const String invalidPrice = 'invalid_price';

  /// The duration is out of the allowed range.
  static const String invalidDuration = 'invalid_duration';

  /// A service with options needs at least two of them.
  static const String variantsTooFew = 'variants_too_few';

  /// This price mode takes no options.
  static const String variantsNotAllowed = 'variants_not_allowed';

  /// An option lacks its name, price or duration.
  static const String variantIncomplete = 'variant_incomplete';

  /// This price mode takes no add-ons.
  static const String addonsNotAllowed = 'addons_not_allowed';

  /// Too many options or add-ons.
  static const String tooManyItems = 'too_many_items';

  /// A text is longer than allowed; the detail is the field.
  static const String textTooLong = 'text_too_long';

  /// A text has a term Horélia does not allow; the detail is the field.
  static const String vetoedTerm = 'vetoed_term';

  /// The kind of service was turned off by Horélia.
  static const String serviceTypeInactive = 'service_type_inactive';

  /// The cleaning interval is out of the allowed range.
  static const String invalidBuffer = 'invalid_buffer';

  /// The maintenance cycle is out of the allowed range.
  static const String invalidMaintenanceCycle = 'invalid_maintenance_cycle';

  /// The service was deleted.
  static const String serviceDeleted = 'service_deleted';

  /// Horélia took the record down, so the salon cannot put it back.
  static const String takenDown = 'taken_down';

  /// The status cannot go from the current one to the asked one.
  static const String invalidStatusTransition = 'invalid_status_transition';

  /// The new order is not exactly the list it reorders.
  static const String invalidOrder = 'invalid_order';

  /// The display name of the professional is empty or too long.
  static const String invalidDisplayName = 'invalid_display_name';

  /// The plan allows no more active professionals; the detail is the next
  /// plan.
  static const String staffLimitReached = 'staff_limit_reached';

  /// A professional of another salon, or one that does not do the service.
  static const String staffServiceMismatch = 'staff_service_mismatch';

  /// A weekday out of 0 to 6.
  static const String invalidWeekday = 'invalid_weekday';

  /// A time range ends before it starts or after midnight; the detail is the
  /// day.
  static const String invalidTimeRange = 'invalid_time_range';

  /// Two time ranges of the same day overlap.
  static const String hoursOverlap = 'hours_overlap';

  /// A work schedule goes outside the salon's hours; the detail is the
  /// list.
  static const String workScheduleOutsideBusinessHours =
      'work_schedule_outside_business_hours';

  /// A closure ends before it starts.
  static const String invalidClosureRange = 'invalid_closure_range';

  /// A time off ends before it starts.
  static const String invalidTimeOffRange = 'invalid_time_off_range';

  /// The time off overlaps another one of the same professional.
  static const String timeOffOverlaps = 'time_off_overlaps';

  /// The professional is inactive (spec 004 time off).
  static const String staffInactive = 'staff_inactive';

  /// A booking rule out of its limits; the detail is the rule.
  static const String invalidBookingRule = 'invalid_booking_rule';

  /// The account is already linked to a professional of the salon.
  static const String accountAlreadyLinked = 'account_already_linked';
}

/// A typed failure returned inside a `Result` instead of throwing.
///
/// Repositories translate exceptions (network, Supabase, parsing) into one of
/// these subtypes. [cause] and [stackTrace] keep the original error for
/// logging and are not part of equality. `toString` never includes user data.
@immutable
sealed class AppFailure {
  /// Creates a failure, optionally keeping the original error.
  const AppFailure({this.cause, this.stackTrace});

  /// The original error, for logging only.
  final Object? cause;

  /// Where the original error was thrown, for logging only.
  final StackTrace? stackTrace;

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other.runtimeType == runtimeType;

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() => switch (this) {
    NetworkFailure() => 'NetworkFailure',
    UnauthenticatedFailure() => 'UnauthenticatedFailure',
    PermissionFailure() => 'PermissionFailure',
    NotFoundFailure() => 'NotFoundFailure',
    ConflictFailure(:final code) => 'ConflictFailure($code)',
    ValidationFailure(:final field, :final reason) =>
      'ValidationFailure($field: ${reason.name})',
    ServerFailure(:final code) => 'ServerFailure($code)',
    UnexpectedFailure() => 'UnexpectedFailure',
  };
}

/// No connection, or the request timed out.
final class NetworkFailure extends AppFailure {
  /// Creates a network failure.
  const NetworkFailure({super.cause, super.stackTrace});
}

/// There is no session, or it expired: the person needs to sign in.
final class UnauthenticatedFailure extends AppFailure {
  /// Creates an unauthenticated failure.
  const UnauthenticatedFailure({super.cause, super.stackTrace});
}

/// Signed in, but not allowed to do this (for example, blocked by RLS).
final class PermissionFailure extends AppFailure {
  /// Creates a permission failure.
  const PermissionFailure({super.cause, super.stackTrace});
}

/// The requested record does not exist or is not visible.
final class NotFoundFailure extends AppFailure {
  /// Creates a not found failure.
  const NotFoundFailure({super.cause, super.stackTrace});
}

/// The action conflicts with the current state, such as a time slot that was
/// just taken.
final class ConflictFailure extends AppFailure {
  /// Creates a conflict failure. [code] names the specific conflict, for
  /// example `slot_unavailable`.
  const ConflictFailure({
    this.code,
    this.detail,
    super.cause,
    super.stackTrace,
  });

  /// Machine-readable name of the conflict, when known.
  final String? code;

  /// What the refusal points at, when the function says it, such as the
  /// field of `vetoed_term` (`name`) or the day of `invalid_time_range`.
  /// Never user data.
  final String? detail;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ConflictFailure && other.code == code && other.detail == detail;

  @override
  int get hashCode => Object.hash(runtimeType, code, detail);
}

/// A value typed by the person was rejected.
final class ValidationFailure extends AppFailure {
  /// Creates a validation failure for [field].
  const ValidationFailure({
    required this.field,
    required this.reason,
    super.cause,
    super.stackTrace,
  });

  /// Name of the rejected field, such as `phone` or `email`.
  final String field;

  /// Why the value was rejected.
  final ValidationReason reason;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ValidationFailure &&
          other.field == field &&
          other.reason == reason;

  @override
  int get hashCode => Object.hash(runtimeType, field, reason);
}

/// The server answered with an error that has no more specific type.
final class ServerFailure extends AppFailure {
  /// Creates a server failure. [code] keeps the HTTP status or the Postgres
  /// error code, when known.
  const ServerFailure({this.code, super.cause, super.stackTrace});

  /// HTTP status or Postgres error code, when known.
  final String? code;

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is ServerFailure && other.code == code;

  @override
  int get hashCode => Object.hash(runtimeType, code);
}

/// Anything that was not expected: usually a bug.
final class UnexpectedFailure extends AppFailure {
  /// Creates an unexpected failure.
  const UnexpectedFailure({super.cause, super.stackTrace});
}
