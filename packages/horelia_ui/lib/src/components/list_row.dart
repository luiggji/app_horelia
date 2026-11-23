import 'package:flutter/material.dart';
import 'package:horelia_ui/src/components/pressable.dart';
import 'package:horelia_ui/src/icons/horelia_icons.dart';
import 'package:horelia_ui/src/tokens/horelia_colors.dart';
import 'package:horelia_ui/src/tokens/horelia_radii.dart';
import 'package:horelia_ui/src/tokens/horelia_shadows.dart';
import 'package:horelia_ui/src/tokens/horelia_sizes.dart';
import 'package:horelia_ui/src/tokens/horelia_spacing.dart';
import 'package:horelia_ui/src/tokens/horelia_text_styles.dart';

/// A white card that holds [HListRow]s with a line between them (DS-04).
class HListGroup extends StatelessWidget {
  /// Creates the group.
  const HListGroup({required this.children, super.key});

  /// The rows.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: HoreliaRadii.cardRadius,
        boxShadow: HoreliaShadows.card,
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (index, child) in children.indexed) ...[
            if (index > 0)
              Container(
                height: HoreliaSizes.strokeHairline,
                color: colors.line,
              ),
            child,
          ],
        ],
      ),
    );
  }
}

/// A row of a list (DS-04): an icon or a small photo, a title, and what
/// helps to choose it.
///
/// On the search screen (CLI-14) [highlight] marks in bold plum the start
/// of the title that matches what was typed.
class HListRow extends StatelessWidget {
  /// Creates the row.
  const HListRow({
    required this.title,
    required this.onPressed,
    this.icon,
    this.image,
    this.highlight = 0,
    this.subtitle,
    this.trailingText,
    this.chevron = false,
    super.key,
  });

  /// The main text.
  final String title;

  /// Called on tap.
  final VoidCallback? onPressed;

  /// An icon on the left.
  final IconData? icon;

  /// A photo of 44 on the left, instead of the icon.
  final ImageProvider? image;

  /// How many characters at the start of [title] are in bold plum.
  final int highlight;

  /// A lighter second line.
  final String? subtitle;

  /// A short note on the right: "Cabelo · 8 lugares".
  final String? trailingText;

  /// Shows the arrow of "opens something".
  final bool chevron;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    final marked = highlight.clamp(0, title.length);
    return HPressable(
      onPressed: onPressed,
      builder: (context, states) => Container(
        constraints: BoxConstraints(
          minHeight: image == null
              ? HoreliaSizes.listRowTwoLines
              : HoreliaSizes.listRowTwoLines + HoreliaSpacing.s12,
        ),
        color: states.contains(WidgetState.pressed) ? colors.pressed : null,
        padding: EdgeInsetsDirectional.fromSTEB(
          image == null ? HoreliaSpacing.s16 : HoreliaSpacing.s12,
          HoreliaSpacing.s8,
          HoreliaSpacing.s12,
          HoreliaSpacing.s8,
        ),
        child: Row(
          spacing: HoreliaSpacing.s12,
          children: [
            if (image != null)
              ClipRRect(
                borderRadius: HoreliaRadii.thumbRadius,
                child: Image(
                  image: image!,
                  width: 44,
                  height: 44,
                  fit: BoxFit.cover,
                  excludeFromSemantics: true,
                ),
              )
            else if (icon != null)
              ExcludeSemantics(
                child: Icon(
                  icon,
                  size: HoreliaSizes.iconMd,
                  color: colors.muted,
                ),
              ),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: title.substring(0, marked),
                          style: TextStyle(
                            color: colors.plum,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        TextSpan(text: title.substring(marked)),
                      ],
                    ),
                    style: HoreliaTextStyles.bodyLg.copyWith(color: colors.ink),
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
            // When room is short the detail wraps at a share of the
            // screen, so the name never breaks inside a word.
            if (trailingText != null)
              ConstrainedBox(
                constraints: BoxConstraints(
                  // An unknown screen size (zero) sets no limit.
                  maxWidth: switch (MediaQuery.sizeOf(context).width) {
                    > 0 && final width => width * _trailingShare,
                    _ => double.infinity,
                  },
                ),
                child: Text(
                  trailingText!,
                  textAlign: TextAlign.end,
                  style: HoreliaTextStyles.caption.copyWith(
                    color: colors.muted,
                  ),
                ),
              ),
            if (chevron)
              ExcludeSemantics(
                child: Icon(
                  HoreliaIcons.open,
                  size: HoreliaSizes.iconMd,
                  color: colors.muted,
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// The most of the screen width the detail on the right takes.
  static const double _trailingShare = 0.35;
}
