import 'package:flutter/widgets.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// What an error screen says for a failure: icon, title and message.
typedef FailureMessage = ({IconData icon, String title, String message});

/// The general wording for [failure] (DS-06): no connection, or anything
/// else.
FailureMessage failureMessage(AppLocalizations l10n, AppFailure failure) =>
    switch (failure) {
      NetworkFailure() => (
        icon: HoreliaIcons.offline,
        title: l10n.errorOfflineTitle,
        message: l10n.errorOfflineMessage,
      ),
      _ => (
        icon: HoreliaIcons.error,
        title: l10n.errorGenericTitle,
        message: l10n.errorGenericMessage,
      ),
    };

/// Refusals of the database that the app tells apart and `ConflictCodes` of
/// `horelia_core` does not list (spec 005, T148). They move to the package
/// when the client app needs them too.
abstract final class NegociosConflictCodes {
  /// The salon was closed while its agenda was open (spec 001); every change
  /// to it is refused from then on.
  static const String establishmentClosed = 'establishment_closed';

  /// The invitation passed its expiry date (`accept_invitation`).
  static const String invitationExpired = 'invitation_expired';

  /// The invitation was accepted, declined or replaced meanwhile.
  static const String invitationNotPending = 'invitation_not_pending';

  /// Whoever sent the invitation no longer owns the salon.
  static const String invitationRevoked = 'invitation_revoked';

  /// The code of the authenticator app already opened a session
  /// (`second-step`, finding M2 of the audit): she waits for the next one.
  static const String codeAlreadyUsed = 'code_already_used';

  /// The authenticator app is not the factor of record of her account
  /// (`second-step`): only a recovery code or Horélia changes it.
  static const String factorNotRegistered = 'factor_not_registered';
}

/// One line for a failure under a field or in a notice.
String failureLine(AppLocalizations l10n, AppFailure failure) =>
    switch (failure) {
      NetworkFailure() => l10n.errorOfflineMessage,
      ConflictFailure(code: ConflictCodes.rateLimited) => l10n.errorRateLimited,
      PermissionFailure() => l10n.forbiddenAction,
      ConflictFailure(code: ConflictCodes.establishmentUnavailable) =>
        l10n.readOnlyAction,
      ConflictFailure(code: NegociosConflictCodes.establishmentClosed) =>
        l10n.establishmentClosedAction,
      // Spec 010: the second step locked with no time in the answer.
      ConflictFailure(code: ConflictCodes.secondStepLocked) =>
        l10n.secondStepLockedNoTime,
      ConflictFailure(code: NegociosConflictCodes.codeAlreadyUsed) =>
        l10n.secondStepCodeAlreadyUsed,
      ConflictFailure(code: NegociosConflictCodes.factorNotRegistered) =>
        l10n.secondStepFactorNotRegistered,
      // The second step on a session born before the reset of the factor.
      ConflictFailure(code: ConflictCodes.sessionEnded) =>
        l10n.sessionEndedNotice,
      _ => l10n.errorGenericMessage,
    };

/// One line for a refused invitation (NGW-02): expired, no longer valid, no
/// connection, or anything else (FR-068).
String invitationFailureLine(AppLocalizations l10n, AppFailure failure) =>
    switch (failure) {
      ConflictFailure(code: NegociosConflictCodes.invitationExpired) =>
        l10n.invitationExpired,
      NotFoundFailure() ||
      ConflictFailure(code: NegociosConflictCodes.invitationNotPending) ||
      ConflictFailure(
        code: NegociosConflictCodes.invitationRevoked,
      ) => l10n.invitationGone,
      ConflictFailure(code: NegociosConflictCodes.establishmentClosed) =>
        l10n.invitationEstablishmentClosed,
      NetworkFailure() => failureLine(l10n, failure),
      _ => l10n.invitationFailed,
    };

/// One line for a refusal when the salon books, fits in, reschedules or
/// takes care of a client record (spec 008, FR-032): the database decides,
/// the screen only says why (rule 17). Anything not listed falls back to
/// [failureLine].
String salonBookingRefusalLine(AppLocalizations l10n, AppFailure failure) {
  if (failure is! ConflictFailure) return failureLine(l10n, failure);
  return switch (failure.code) {
    ConflictCodes.outsideHours => l10n.bookRefusalOutsideHours,
    ConflictCodes.startInPast => l10n.bookRefusalStartInPast,
    ConflictCodes.invalidLocalTime => l10n.bookRefusalInvalidLocalTime,
    ConflictCodes.professionalRequired => l10n.bookRefusalProfessionalRequired,
    ConflictCodes.clientOverlap => l10n.bookRefusalClientOverlap,
    ConflictCodes.clientUnavailable => l10n.bookRefusalClientUnavailable,
    ConflictCodes.phoneInUse => l10n.bookRefusalPhoneInUse,
    ConflictCodes.invalidClientName => l10n.bookRefusalInvalidClientName,
    ConflictCodes.invalidPhone => l10n.bookRefusalInvalidPhone,
    ConflictCodes.noteTooLong => l10n.bookRefusalNoteTooLong,
    ConflictCodes.noteChanged => l10n.bookRefusalNoteChanged,
    ConflictCodes.clientHasAccount => l10n.bookRefusalClientHasAccount,
    ConflictCodes.mergeNotSuggested => l10n.bookRefusalMergeNotSuggested,
    ConflictCodes.mergeRequestOpen => l10n.bookRefusalMergeRequestOpen,
    ConflictCodes.mergeRequestTooSoon => l10n.bookRefusalMergeRequestTooSoon,
    ConflictCodes.slotUnavailable => l10n.bookRefusalSlotUnavailable,
    ConflictCodes.serviceUnavailable => l10n.bookRefusalServiceUnavailable,
    ConflictCodes.invalidServiceChoice => l10n.bookRefusalInvalidServiceChoice,
    ConflictCodes.professionalUnavailable =>
      l10n.bookRefusalProfessionalUnavailable,
    ConflictCodes.invalidPeriod => l10n.bookRefusalInvalidPeriod,
    ConflictCodes.invalidAppointmentStatus =>
      l10n.bookRefusalInvalidAppointmentStatus,
    ConflictCodes.agendaConflict => l10n.bookRefusalAgendaConflict,
    _ => failureLine(l10n, failure),
  };
}
