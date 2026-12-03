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
