import 'package:flutter/material.dart';
import 'package:horelia_ui/src/components/pressable.dart';
import 'package:horelia_ui/src/icons/horelia_icons.dart';
import 'package:horelia_ui/src/tokens/horelia_colors.dart';
import 'package:horelia_ui/src/tokens/horelia_radii.dart';
import 'package:horelia_ui/src/tokens/horelia_sizes.dart';
import 'package:horelia_ui/src/tokens/horelia_spacing.dart';
import 'package:horelia_ui/src/tokens/horelia_text_styles.dart';

/// A row that tells something about a place (CLI-25): an icon and a sentence,
/// with an optional lighter line below. With [onPressed] it leads somewhere,
/// and [external] adds the tilted arrow of what leaves the app (DS-04). Put
/// the rows of one subject inside an `HListGroup`.
class HInfoRow extends StatelessWidget {
  /// Creates the row.
  const HInfoRow({
    required this.title,
    this.icon,
    this.titleDetail,
    this.subtitle,
    this.onPressed,
    this.external = false,
    this.strong,
    super.key,
  });

  /// The sentence: "Tirar uma dúvida pelo WhatsApp".
  final String title;

  /// An icon on the left.
  final IconData? icon;

  /// A lighter continuation of [title], on the same line: "no Instagram".
  final String? titleDetail;

  /// A lighter second line: "Para agendar, use o app."
  final String? subtitle;

  /// Called on tap; null leaves the row as plain information.
  final VoidCallback? onPressed;

  /// Shows the arrow of "opens outside the app".
  final bool external;

  /// Whether [title] is in 600. Defaults to true for rows that lead
  /// somewhere or have a second line.
  final bool? strong;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    final bold = strong ?? (onPressed != null || subtitle != null);
    Widget row(Set<WidgetState> states) => Container(
      constraints: BoxConstraints(
        minHeight: subtitle != null
            ? 64
            : onPressed != null
            ? HoreliaSizes.listRow
            : HoreliaSizes.touchTarget,
      ),
      color: states.contains(WidgetState.pressed)
          ? colors.ink.withValues(alpha: 0.04)
          : null,
      padding: const EdgeInsets.symmetric(
        horizontal: HoreliaSpacing.s16,
        vertical: HoreliaSpacing.s8,
      ),
      child: Row(
        spacing: HoreliaSpacing.s12,
        children: [
          if (icon != null)
            ExcludeSemantics(
              child: Icon(icon, size: HoreliaSizes.iconMd, color: colors.plum),
            ),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(text: title),
                      if (titleDetail != null)
                        TextSpan(
                          text: ' $titleDetail',
                          style: TextStyle(
                            color: colors.muted,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                    ],
                  ),
                  style: HoreliaTextStyles.body.copyWith(
                    color: colors.ink,
                    fontWeight: bold ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    style: HoreliaTextStyles.caption.copyWith(
                      color: colors.muted,
                    ),
                  ),
              ],
            ),
          ),
          if (external)
            ExcludeSemantics(
              child: Icon(
                HoreliaIcons.external,
                size: HoreliaSizes.iconSm,
                color: colors.muted,
              ),
            ),
        ],
      ),
    );
    if (onPressed == null) return row(const {});
    return HPressable(
      onPressed: onPressed,
      builder: (context, states) => row(states),
    );
  }
}

/// Something a place offers (CLI-25): an icon and a word in a light pill, as
/// "Wi-Fi" or "Estacionamento". It only informs; to choose, use `HChip`.
class HInfoPill extends StatelessWidget {
  /// Creates the pill.
  const HInfoPill({required this.label, this.icon, super.key});

  /// The word.
  final String label;

  /// A small icon before it.
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    return Container(
      constraints: const BoxConstraints(minHeight: 36),
      padding: EdgeInsetsDirectional.only(
        start: icon == null ? HoreliaSpacing.s14 : HoreliaSpacing.s10,
        end: HoreliaSpacing.s14,
      ),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: HoreliaRadii.pillRadius,
        border: Border.all(color: colors.line),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: HoreliaSpacing.s6,
        children: [
          if (icon != null)
            ExcludeSemantics(
              child: Icon(icon, size: HoreliaSizes.iconSm, color: colors.ink),
            ),
          Flexible(
            child: Text(
              label,
              style: HoreliaTextStyles.body.copyWith(
                color: colors.ink,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A short note in a baby pink box (CLI-21): an icon and one sentence that
/// starts with a few words in bold, as "Antes de vir: venha com o cabelo
/// lavado."
class HInlineNote extends StatelessWidget {
  /// Creates the note.
  const HInlineNote({
    required this.text,
    this.lead,
    this.icon = HoreliaIcons.info,
    super.key,
  });

  /// The start in bold plum: "Antes de vir:".
  final String? lead;

  /// The sentence.
  final String text;

  /// The icon on the left.
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: HoreliaSpacing.s14,
        vertical: HoreliaSpacing.s12,
      ),
      decoration: BoxDecoration(
        color: colors.babyPink,
        borderRadius: HoreliaRadii.cardRadius,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: HoreliaSpacing.s10,
        children: [
          ExcludeSemantics(
            child: Icon(icon, size: HoreliaSizes.iconMd, color: colors.plum),
          ),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  if (lead != null)
                    TextSpan(
                      text: '$lead ',
                      style: TextStyle(
                        color: colors.plum,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  TextSpan(text: text),
                ],
              ),
              style: HoreliaTextStyles.body.copyWith(color: colors.ink),
            ),
          ),
        ],
      ),
    );
  }
}
