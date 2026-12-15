import 'package:flutter/material.dart';
import 'package:horelia_cliente/app/l10n/failure_messages.dart';
import 'package:horelia_cliente/features/auth/domain/services/entry_check.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// A short error under a form, with the warning icon (CLI-04 erro). Read
/// aloud as soon as it shows up.
class FormMessage extends StatelessWidget {
  const FormMessage({required this.message, super.key});

  /// What [failure] means for a sign-in step.
  FormMessage.failure(AppLocalizations l10n, AppFailure failure, {Key? key})
    : this(message: authFailureText(l10n, failure), key: key);

  final String message;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    return Semantics(
      liveRegion: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: HoreliaSpacing.s8,
        children: [
          // 16 icon on the 20 line of the text.
          Padding(
            padding: EdgeInsets.only(
              top: HoreliaSpacing.onFirstLine(
                HoreliaSizes.iconSm,
                HoreliaTextStyles.body,
              ),
            ),
            child: ExcludeSemantics(
              child: Icon(
                HoreliaIcons.warning,
                size: HoreliaSizes.iconSm,
                color: colors.error,
              ),
            ),
          ),
          Expanded(
            child: Text(
              message,
              style: HoreliaTextStyles.body.copyWith(
                color: colors.error,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The text of a failure while signing in: too many attempts, a way in
/// this device does not have and the entry check (spec 010) get their own
/// wording; the rest uses the general one.
String authFailureText(AppLocalizations l10n, AppFailure failure) =>
    switch (failure) {
      _ when EntryCheckCodes.isFailure(failure) => l10n.entryCheckFailed,
      ConflictFailure(code: ConflictCodes.rateLimited) =>
        l10n.codeTooManyAttempts,
      ConflictFailure(code: ConflictCodes.providerUnavailable) =>
        l10n.signInGoogleUnavailable,
      _ => failureMessage(l10n, failure).title,
    };
