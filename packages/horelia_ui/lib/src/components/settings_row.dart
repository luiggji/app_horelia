import 'package:flutter/material.dart';
import 'package:horelia_ui/src/components/pressable.dart';
import 'package:horelia_ui/src/components/toggles.dart';
import 'package:horelia_ui/src/icons/horelia_icons.dart';
import 'package:horelia_ui/src/tokens/horelia_colors.dart';
import 'package:horelia_ui/src/tokens/horelia_sizes.dart';
import 'package:horelia_ui/src/tokens/horelia_spacing.dart';
import 'package:horelia_ui/src/tokens/horelia_text_styles.dart';

/// A row with an icon, a text and a mark of what a tap does (DS-04,
/// "Linhas"), inside an `HListGroup`. The whole row answers the tap.
///
/// With an [icon] and one line it is 52 high (CLI-60); otherwise 56, with an
/// optional second line (CLI-62, CLI-63). On the right it shows, in this
/// order: a short [trailingText] ("Versão 1.0"), a [trailing] widget such as
/// a tag, and one mark of what a tap does: a raspberry word
/// ([trailingLink]), the arrow when it opens a screen, the inclined arrow
/// when it leaves the app ([external]) or the padlock of something that
/// cannot be changed ([locked]).
///
/// [compact] is the row of a place (CLI-25) and of an appointment (CLI-41):
/// text of 14, the mark 16 from the edge, 48 high when it only informs, 52
/// when it leads somewhere and 64 with a second line.
///
/// [HSettingsRow.toggle] has a switch on the right instead.
class HSettingsRow extends StatelessWidget {
  /// A row that opens something, or only informs when [onPressed] is null.
  const HSettingsRow({
    required this.title,
    this.subtitle,
    this.icon,
    this.leading,
    this.trailingText,
    this.trailing,
    this.onPressed,
    this.external = false,
    this.locked = false,
    this.danger = false,
    this.compact = false,
    this.titleDetail,
    this.titleStrong,
    this.strongTitle = false,
    this.trailingLink,
    this.semanticLabel,
    super.key,
  }) : value = null,
       onChanged = null;

  /// A row with a switch.
  const HSettingsRow.toggle({
    required this.title,
    required bool this.value,
    required this.onChanged,
    this.subtitle,
    this.icon,
    super.key,
  }) : leading = null,
       trailingText = null,
       trailing = null,
       onPressed = null,
       external = false,
       locked = false,
       danger = false,
       compact = false,
       titleDetail = null,
       titleStrong = null,
       strongTitle = false,
       trailingLink = null,
       semanticLabel = null;

  /// The main text.
  final String title;

  /// A lighter second line.
  final String? subtitle;

  /// An icon on the left, 22 wide, in plum.
  final IconData? icon;

  /// A picture on the left instead of the icon, such as the Google mark.
  final Widget? leading;

  /// A short note on the right: "Versão 1.0".
  final String? trailingText;

  /// A widget on the right, such as an `HTag`.
  final Widget? trailing;

  /// Called on tap. Null leaves the row as information only.
  final VoidCallback? onPressed;

  /// The tap leaves the app: the arrow is the inclined one.
  final bool external;

  /// Shows the padlock: the setting is fixed. Say why in [subtitle].
  final bool locked;

  /// Red title in 600, only for what deletes ("Excluir minha conta").
  final bool danger;

  /// The row of a place or of an appointment: text of 14 and the mark 16
  /// from the edge (CLI-25, CLI-41).
  final bool compact;

  /// A lighter continuation of [title], on the same line: "no Instagram".
  final String? titleDetail;

  /// A continuation of [title] in 600, on the same line: "24 h antes".
  final String? titleStrong;

  /// Whether [title] is in 600, as in the rows of a place (CLI-25).
  final bool strongTitle;

  /// A raspberry word on the right instead of the arrow: "Alterar".
  final String? trailingLink;

  /// What a screen reader says instead of the texts of the row.
  final String? semanticLabel;

  /// On or off, in a row with a switch.
  final bool? value;

  /// Receives the new value; null turns the switch off.
  final ValueChanged<bool>? onChanged;

  static const double _leading = 22;

  // A compact row with a second line, as the WhatsApp row of CLI-25.
  static const double _compactTwoLines = 64;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    final value = this.value;
    final hasLeading = icon != null || leading != null;
    final singleLine = hasLeading && subtitle == null;
    // Rows without an icon keep their mark 16 from the edge; rows with one,
    // 12 (DS-04). Compact rows keep 16 on both sides, mark or not.
    final markInset = hasLeading || compact ? 0.0 : HoreliaSpacing.s4;
    final minHeight = compact
        ? subtitle != null
              ? _compactTwoLines
              : onPressed != null
              ? HoreliaSizes.listRow
              : HoreliaSizes.touchTarget
        : singleLine
        ? HoreliaSizes.listRow
        : HoreliaSizes.listRowTwoLines;
    final titleStyle =
        (compact
                ? HoreliaTextStyles.body
                : singleLine
                ? HoreliaTextStyles.bodyLg
                : HoreliaTextStyles.label.copyWith(fontWeight: FontWeight.w400))
            .copyWith(
              color: danger ? colors.error : colors.ink,
              fontWeight: danger || strongTitle ? FontWeight.w600 : null,
            );

    Widget mark(IconData icon, {double size = HoreliaSizes.iconMd}) =>
        ExcludeSemantics(
          child: Padding(
            padding: EdgeInsetsDirectional.only(end: markInset),
            child: Icon(icon, size: size, color: colors.muted),
          ),
        );

    Widget row(Set<WidgetState> states) => Container(
      constraints: BoxConstraints(minHeight: minHeight),
      color: states.contains(WidgetState.pressed)
          ? colors.ink.withValues(alpha: 0.04)
          : null,
      padding: EdgeInsetsDirectional.fromSTEB(
        HoreliaSpacing.s16,
        HoreliaSpacing.s8,
        compact ? HoreliaSpacing.s16 : HoreliaSpacing.s12,
        HoreliaSpacing.s8,
      ),
      child: Row(
        spacing: HoreliaSpacing.s12,
        children: [
          if (leading != null)
            ExcludeSemantics(child: leading)
          else if (icon != null)
            ExcludeSemantics(
              child: Icon(icon, size: _leading, color: colors.plum),
            ),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text.rich(
                  TextSpan(
                    text: title,
                    children: [
                      if (titleDetail != null)
                        TextSpan(
                          text: ' $titleDetail',
                          style: TextStyle(
                            color: colors.muted,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      if (titleStrong != null)
                        TextSpan(
                          text: ' $titleStrong',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                    ],
                  ),
                  maxLines: compact ? null : 3,
                  overflow: compact ? null : TextOverflow.ellipsis,
                  style: titleStyle,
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
          if (trailingText != null)
            Text(
              trailingText!,
              style: HoreliaTextStyles.body.copyWith(color: colors.muted),
            ),
          ?trailing,
          if (value != null)
            ExcludeSemantics(
              child: HSwitch(
                value: value,
                focused: states.contains(WidgetState.focused),
              ),
            )
          else if (trailingLink != null)
            Padding(
              padding: EdgeInsetsDirectional.only(end: markInset),
              child: Text(
                trailingLink!,
                style: HoreliaTextStyles.body.copyWith(
                  color: colors.raspberry,
                  fontWeight: FontWeight.w600,
                ),
              ),
            )
          else if (locked)
            mark(HoreliaIcons.locked)
          else if (onPressed != null && external)
            mark(HoreliaIcons.external, size: HoreliaSizes.iconSm)
          else if (onPressed != null)
            mark(HoreliaIcons.open),
        ],
      ),
    );

    if (value != null) {
      return HPressable(
        isButton: false,
        toggled: value,
        onPressed: onChanged == null ? null : () => onChanged!(!value),
        builder: (context, states) => row(states),
      );
    }
    if (onPressed == null) {
      return MergeSemantics(child: row(const {}));
    }
    return HPressable(
      onPressed: onPressed,
      semanticLabel: semanticLabel,
      builder: (context, states) => row(states),
    );
  }
}
