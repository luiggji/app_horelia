import 'package:flutter/material.dart';
import 'package:horelia_ui/src/components/pressable.dart';
import 'package:horelia_ui/src/icons/horelia_icons.dart';
import 'package:horelia_ui/src/tokens/horelia_colors.dart';
import 'package:horelia_ui/src/tokens/horelia_radii.dart';
import 'package:horelia_ui/src/tokens/horelia_shadows.dart';
import 'package:horelia_ui/src/tokens/horelia_sizes.dart';
import 'package:horelia_ui/src/tokens/horelia_spacing.dart';
import 'package:horelia_ui/src/tokens/horelia_text_styles.dart';

/// A baby pink box that suggests something, without urgency (CLI-10, CLI-11).
///
/// With [icon] and [linkLabel] it is a reminder that opens on tap ("Seus
/// cílios estão no 18º dia" and "Ver horários"). With [action] it holds a
/// button on the right ("Entre para agendar" and "Entrar").
class HCallout extends StatelessWidget {
  /// Creates the box.
  const HCallout({
    required this.title,
    required this.message,
    this.icon,
    this.linkLabel,
    this.onPressed,
    this.action,
    super.key,
  });

  /// The subject, in plum.
  final String title;

  /// One or two short sentences.
  final String message;

  /// An icon on a light circle, on the left.
  final IconData? icon;

  /// What a tap opens, with an arrow: "Ver horários".
  final String? linkLabel;

  /// Called on tap, anywhere on the box.
  final VoidCallback? onPressed;

  /// A button on the right, usually a compact `HButton.primary`.
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    final texts = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style:
              (action == null
                      ? HoreliaTextStyles.body
                      : HoreliaTextStyles.label)
                  .copyWith(color: colors.plum, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 2),
        Text(
          message,
          style: HoreliaTextStyles.body.copyWith(color: colors.ink),
        ),
        if (linkLabel != null) ...[
          const SizedBox(height: HoreliaSpacing.s6),
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: HoreliaSpacing.s6,
            children: [
              Flexible(
                child: Text(
                  linkLabel!,
                  style: HoreliaTextStyles.body.copyWith(
                    color: colors.plum,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Icon(
                HoreliaIcons.forward,
                size: HoreliaSizes.iconSm,
                color: colors.plum,
              ),
            ],
          ),
        ],
      ],
    );
    Widget box(Set<WidgetState> states) => Container(
      padding: const EdgeInsets.all(HoreliaSpacing.s16),
      decoration: BoxDecoration(
        color: colors.babyPink,
        borderRadius: HoreliaRadii.cardRadius,
        boxShadow: states.contains(WidgetState.focused)
            ? HoreliaShadows.focusRing
            : null,
      ),
      child: Row(
        crossAxisAlignment: action == null
            ? CrossAxisAlignment.start
            : CrossAxisAlignment.center,
        spacing: HoreliaSpacing.s12,
        children: [
          if (icon != null)
            ExcludeSemantics(
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: colors.surface,
                ),
                child: Icon(
                  icon,
                  size: HoreliaSizes.iconMd,
                  color: colors.plum,
                ),
              ),
            ),
          Expanded(child: texts),
          ?action,
        ],
      ),
    );
    if (onPressed == null) return box(const {});
    return HPressable(
      onPressed: onPressed,
      builder: (context, states) => box(states),
    );
  }
}
