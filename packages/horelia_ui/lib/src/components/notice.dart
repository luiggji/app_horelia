import 'package:flutter/material.dart';
import 'package:horelia_ui/src/tokens/horelia_colors.dart';
import 'package:horelia_ui/src/tokens/horelia_radii.dart';
import 'package:horelia_ui/src/tokens/horelia_sizes.dart';
import 'package:horelia_ui/src/tokens/horelia_spacing.dart';
import 'package:horelia_ui/src/tokens/horelia_text_styles.dart';

/// A calm information box (CLI-05, the privacy note): light card with a line
/// border, an icon and a short text in muted. For warnings and errors, see the
/// notices of DS-06 when they arrive.
class HNotice extends StatelessWidget {
  /// Creates the notice.
  const HNotice({required this.icon, required this.message, super.key});

  /// Usually a padlock or an information icon.
  final IconData icon;

  /// One or two short sentences.
  final String message;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: HoreliaSpacing.s16,
        vertical: 14,
      ),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: HoreliaRadii.cardRadius,
        border: Border.all(color: colors.line),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: HoreliaSpacing.s12,
        children: [
          ExcludeSemantics(
            child: Icon(icon, size: HoreliaSizes.iconMd, color: colors.muted),
          ),
          Expanded(
            child: Text(
              message,
              style: HoreliaTextStyles.body.copyWith(color: colors.muted),
            ),
          ),
        ],
      ),
    );
  }
}

/// A line with a short text in the middle, such as "ou com o seu e-mail".
class HTextDivider extends StatelessWidget {
  /// Creates the divider.
  const HTextDivider({required this.text, super.key});

  /// The text in the middle.
  final String text;

  /// Past this width the text wraps, so the lines never vanish.
  static const double _maxTextWidth = 240;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    final line = Expanded(
      child: Container(height: HoreliaSizes.strokeHairline, color: colors.line),
    );
    return Row(
      spacing: HoreliaSpacing.s12,
      children: [
        line,
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _maxTextWidth),
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: HoreliaTextStyles.body.copyWith(color: colors.muted),
          ),
        ),
        line,
      ],
    );
  }
}
