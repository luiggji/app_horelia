import 'package:flutter/material.dart';
import 'package:horelia_ui/src/components/pressable.dart';
import 'package:horelia_ui/src/tokens/horelia_colors.dart';
import 'package:horelia_ui/src/tokens/horelia_radii.dart';
import 'package:horelia_ui/src/tokens/horelia_shadows.dart';
import 'package:horelia_ui/src/tokens/horelia_spacing.dart';
import 'package:horelia_ui/src/tokens/horelia_text_styles.dart';

/// A card with a square photo on the left and a few lines beside it (DS-04).
///
/// The large one (photo of 96) is the next appointment of Início: service,
/// day and time, place, and a tag in [footer]. The small one (photo of 56)
/// is "Agendar de novo", with a button in [trailing].
class HThumbCard extends StatelessWidget {
  /// Creates the card.
  const HThumbCard({
    required this.image,
    required this.title,
    this.emphasis,
    this.caption,
    this.footer,
    this.trailing,
    this.small = false,
    this.onPressed,
    this.semanticLabel,
    super.key,
  });

  /// The photo.
  final ImageProvider image;

  /// The first line, in plum: the service.
  final String title;

  /// A line in bold: day and time.
  final String? emphasis;

  /// A lighter line: the place and who attends.
  final String? caption;

  /// Below the lines, such as an `HTag`.
  final Widget? footer;

  /// On the right, such as a compact button.
  final Widget? trailing;

  /// Photo of 56 and smaller text.
  final bool small;

  /// Makes the whole card tappable.
  final VoidCallback? onPressed;

  /// Replaces the label read from the content, for tappable cards. With
  /// it, a button in [trailing] is not announced on its own.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    final photo = small ? 56.0 : 96.0;
    Widget card(Set<WidgetState> states) => Container(
      padding: EdgeInsetsDirectional.fromSTEB(
        HoreliaSpacing.s12,
        HoreliaSpacing.s12,
        trailing == null ? HoreliaSpacing.s12 : HoreliaSpacing.s8,
        HoreliaSpacing.s12,
      ),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: HoreliaRadii.cardRadius,
        boxShadow: [
          ...HoreliaShadows.card,
          if (states.contains(WidgetState.focused)) ...HoreliaShadows.focusRing,
        ],
      ),
      child: Row(
        spacing: small ? HoreliaSpacing.s12 : HoreliaSpacing.s14,
        children: [
          ClipRRect(
            borderRadius: HoreliaRadii.thumbRadius,
            child: Image(
              image: image,
              width: photo,
              height: photo,
              fit: BoxFit.cover,
              excludeFromSemantics: true,
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style:
                      (small ? HoreliaTextStyles.body : HoreliaTextStyles.label)
                          .copyWith(
                            color: colors.plum,
                            fontWeight: FontWeight.w600,
                          ),
                ),
                if (emphasis != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    emphasis!,
                    style: HoreliaTextStyles.body.copyWith(
                      color: colors.ink,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
                if (caption != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    caption!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style:
                        (small
                                ? HoreliaTextStyles.caption
                                : HoreliaTextStyles.body)
                            .copyWith(color: colors.muted),
                  ),
                ],
                if (footer != null) ...[
                  const SizedBox(height: HoreliaSpacing.s6),
                  footer!,
                ],
              ],
            ),
          ),
          ?trailing,
        ],
      ),
    );
    if (onPressed == null) return card(const {});
    return HPressable(
      onPressed: onPressed,
      semanticLabel: semanticLabel,
      builder: (context, states) => card(states),
    );
  }
}
