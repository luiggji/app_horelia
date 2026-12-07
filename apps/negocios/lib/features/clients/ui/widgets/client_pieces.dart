import 'package:flutter/material.dart';
import 'package:horelia_negocios/app/l10n/formatters.dart';
import 'package:horelia_negocios/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// The initials of a client in a pink circle; "?" without a name.
class ClientInitials extends StatelessWidget {
  const ClientInitials({required this.name, this.size = 40, super.key});

  final String? name;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: colors.babyPink,
          shape: BoxShape.circle,
        ),
        padding: const EdgeInsets.all(HoreliaSpacing.s4),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            name == null ? '?' : initialsOf(name!),
            style: HoreliaTextStyles.label.copyWith(color: colors.plum),
          ),
        ),
      ),
    );
  }
}

/// "Tem o app" or "Sem app".
class ClientAppTag extends StatelessWidget {
  const ClientAppTag({required this.hasApp, super.key});

  final bool hasApp;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return HTag(
      label: hasApp ? l10n.clientHasApp : l10n.clientNoApp,
      tone: hasApp ? HTagTone.highlight : HTagTone.neutral,
    );
  }
}

/// A card of the record, with an optional title.
class ClientCard extends StatelessWidget {
  const ClientCard({
    required this.child,
    this.title,
    this.icon,
    this.padding = const EdgeInsets.all(HoreliaSpacing.s20),
    super.key,
  });

  final String? title;
  final IconData? icon;
  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: HoreliaRadii.cardRadius,
        boxShadow: HoreliaShadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (title != null) ...[
            Row(
              spacing: HoreliaSpacing.s8,
              children: [
                if (icon != null)
                  Icon(icon, size: HoreliaSizes.iconMd, color: colors.plum),
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      title!,
                      style: HoreliaTextStyles.label.copyWith(
                        color: colors.plum,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: HoreliaSpacing.s12),
          ],
          child,
        ],
      ),
    );
  }
}

/// The frame of a dialog of the record (NGW-27): the title, a close
/// button (off while it sends) and the body.
class ClientDialogFrame extends StatelessWidget {
  const ClientDialogFrame({
    required this.title,
    required this.child,
    required this.sending,
    super.key,
  });

  final String title;
  final Widget child;
  final bool sending;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    return PopScope(
      // While it sends, the dialog waits for the answer (rule 13).
      canPop: !sending,
      child: Dialog(
        backgroundColor: colors.surface,
        shape: const RoundedRectangleBorder(
          borderRadius: HoreliaRadii.cardRadius,
        ),
        insetPadding: const EdgeInsets.all(HoreliaSpacing.s16),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(HoreliaSpacing.s24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Semantics(
                        header: true,
                        child: Text(
                          title,
                          style: HoreliaTextStyles.titleMd.copyWith(
                            color: colors.plum,
                          ),
                        ),
                      ),
                    ),
                    HIconButton(
                      icon: HoreliaIcons.close,
                      label: l10n.clientDialogClose,
                      small: true,
                      onPressed: sending
                          ? null
                          : () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
                const SizedBox(height: HoreliaSpacing.s16),
                child,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
