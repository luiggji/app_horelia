import 'package:flutter/material.dart';
import 'package:horelia_ui/src/components/pressable.dart';
import 'package:horelia_ui/src/components/toggles.dart';
import 'package:horelia_ui/src/icons/horelia_icons.dart';
import 'package:horelia_ui/src/tokens/horelia_colors.dart';
import 'package:horelia_ui/src/tokens/horelia_sizes.dart';
import 'package:horelia_ui/src/tokens/horelia_spacing.dart';
import 'package:horelia_ui/src/tokens/horelia_text_styles.dart';

/// A row of a profile, preferences or privacy screen (DS-04, "Linhas"),
/// inside an `HListGroup`. The whole row answers the tap.
///
/// With an [icon] and one line it is 52 high (CLI-60); otherwise 56, with an
/// optional second line (CLI-62, CLI-63). On the right it shows, in this
/// order: a short [trailingText] ("Versão 1.0"), a [trailing] widget such as
/// a tag, and one mark of what a tap does: the arrow when it opens a screen,
/// the inclined arrow when it leaves the app ([external]) or the padlock of
/// something that cannot be changed ([locked]).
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
       danger = false;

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

  /// On or off, in a row with a switch.
  final bool? value;

  /// Receives the new value; null turns the switch off.
  final ValueChanged<bool>? onChanged;

  static const double _leading = 22;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    final value = this.value;
    final hasLeading = icon != null || leading != null;
    final singleLine = hasLeading && subtitle == null;
    // Rows without an icon keep their mark 16 from the edge; rows with one,
    // 12 (DS-04).
    final markInset = hasLeading ? 0.0 : HoreliaSpacing.s4;

    Widget mark(IconData icon, {double size = HoreliaSizes.iconMd}) =>
        ExcludeSemantics(
          child: Padding(
            padding: EdgeInsetsDirectional.only(end: markInset),
            child: Icon(icon, size: size, color: colors.muted),
          ),
        );

    Widget row(Set<WidgetState> states) => Container(
      constraints: BoxConstraints(
        minHeight: singleLine
            ? HoreliaSizes.listRow
            : HoreliaSizes.listRowTwoLines,
      ),
      color: states.contains(WidgetState.pressed)
          ? colors.ink.withValues(alpha: 0.04)
          : null,
      padding: const EdgeInsetsDirectional.fromSTEB(
        HoreliaSpacing.s16,
        HoreliaSpacing.s8,
        HoreliaSpacing.s12,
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
                Text(
                  title,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style:
                      (singleLine
                              ? HoreliaTextStyles.bodyLg
                              : HoreliaTextStyles.label.copyWith(
                                  fontWeight: FontWeight.w400,
                                ))
                          .copyWith(
                            color: danger ? colors.error : colors.ink,
                            fontWeight: danger ? FontWeight.w600 : null,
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
      builder: (context, states) => row(states),
    );
  }
}
