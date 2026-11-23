import 'package:flutter/material.dart';
import 'package:horelia_ui/src/icons/horelia_icons.dart';
import 'package:horelia_ui/src/tokens/horelia_colors.dart';
import 'package:horelia_ui/src/tokens/horelia_radii.dart';
import 'package:horelia_ui/src/tokens/horelia_sizes.dart';
import 'package:horelia_ui/src/tokens/horelia_spacing.dart';
import 'package:horelia_ui/src/tokens/horelia_text_styles.dart';

/// The tone of an [HStatusNotice] (DS-06, "Avisos dentro da tela").
enum HNoticeTone {
  /// Baby pink: explains something that helps to decide or to trust.
  info,

  /// Green: something just worked, or is within what was agreed.
  success,

  /// Amber: asks for care before a decision. Not an error.
  warning,

  /// Red: an action failed, but the screen still stands.
  error,
}

/// A notice inside a screen (DS-06): a box of corner 16 with an icon, a
/// strong sentence and the explanation. The background gives the tone; the
/// icon and the words say the rest, so it never depends on color alone.
class HStatusNotice extends StatelessWidget {
  /// Creates the notice.
  const HStatusNotice({
    required this.tone,
    required this.message,
    this.lead,
    this.icon,
    this.announce = false,
    super.key,
  });

  /// The tone of the notice.
  final HNoticeTone tone;

  /// The strong sentence that opens it: "Presença confirmada."
  final String? lead;

  /// The explanation.
  final String message;

  /// Replaces the icon of the tone.
  final IconData? icon;

  /// Reads the notice aloud as soon as it shows up.
  final bool announce;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    final (background, accent, defaultIcon) = switch (tone) {
      HNoticeTone.info => (colors.babyPink, colors.plum, HoreliaIcons.locked),
      HNoticeTone.success => (
        colors.successBg,
        colors.success,
        HoreliaIcons.success,
      ),
      HNoticeTone.warning => (
        colors.warningBg,
        colors.warning,
        HoreliaIcons.warning,
      ),
      HNoticeTone.error => (colors.errorBg, colors.error, HoreliaIcons.error),
    };
    return Semantics(
      container: true,
      liveRegion: announce,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: HoreliaSpacing.s14,
          vertical: HoreliaSpacing.s12,
        ),
        decoration: BoxDecoration(
          color: background,
          borderRadius: HoreliaRadii.cardRadius,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: HoreliaSpacing.s10,
          children: [
            ExcludeSemantics(
              child: Icon(
                icon ?? defaultIcon,
                size: HoreliaSizes.iconMd,
                color: accent,
              ),
            ),
            Expanded(
              child: Text.rich(
                TextSpan(
                  children: [
                    if (lead != null)
                      TextSpan(
                        text: '$lead ',
                        style: TextStyle(
                          color: accent,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    TextSpan(text: message),
                  ],
                ),
                style: HoreliaTextStyles.body.copyWith(color: colors.ink),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
