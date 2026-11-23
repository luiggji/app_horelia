import 'package:flutter/material.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// "Reenviar código em 0:45", then the link to send a new one (CLI-04). The
/// same countdown confirms the deletion of the account (FR-028).
class ResendCode extends StatelessWidget {
  const ResendCode({required this.seconds, required this.onResend, super.key});

  /// Seconds left before a new code can be asked.
  final int seconds;

  /// Sends a new code; null while nothing can be asked, such as while the
  /// account is being deleted.
  final VoidCallback? onResend;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    if (seconds <= 0) {
      return Align(
        alignment: AlignmentDirectional.centerStart,
        child: HLink(
          label: l10n.codeResend,
          icon: HoreliaIcons.refresh,
          onPressed: onResend,
        ),
      );
    }
    final time =
        '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';
    return Row(
      spacing: HoreliaSpacing.s8,
      children: [
        ExcludeSemantics(
          child: Icon(
            HoreliaIcons.time,
            size: HoreliaSizes.iconSm,
            color: colors.muted,
          ),
        ),
        Expanded(
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(text: '${l10n.codeResendIn} '),
                TextSpan(
                  text: time,
                  style: TextStyle(
                    color: colors.ink,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            style: HoreliaTextStyles.body.copyWith(
              color: colors.muted,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}
