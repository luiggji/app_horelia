import 'package:flutter/material.dart';
import 'package:horelia_ui/src/components/pressable.dart';
import 'package:horelia_ui/src/icons/horelia_icons.dart';
import 'package:horelia_ui/src/tokens/horelia_colors.dart';
import 'package:horelia_ui/src/tokens/horelia_radii.dart';
import 'package:horelia_ui/src/tokens/horelia_shadows.dart';
import 'package:horelia_ui/src/tokens/horelia_sizes.dart';
import 'package:horelia_ui/src/tokens/horelia_spacing.dart';
import 'package:horelia_ui/src/tokens/horelia_text_styles.dart';

/// The tone of an [HAlert] (DS-06, "Avisos dentro da tela").
enum HAlertTone {
  /// Baby pink: explains something that helps to decide or to trust.
  info,

  /// Green: confirms what just happened.
  success,

  /// Amber: asks for care before a decision. Not an error.
  warning,

  /// Red: an action failed, but the screen is still there.
  error,
}

/// A notice inside the screen (DS-06): a box with an icon, a strong sentence
/// and the explanation. The background gives the tone; the icon and the
/// words say the rest, so no notice depends on color alone.
///
/// The strong sentence comes first ([lead], in the color of the tone) or
/// last ([closing]), as in the privacy notice of CLI-63.
class HAlert extends StatelessWidget {
  /// Creates the notice.
  const HAlert({
    required this.message,
    this.lead,
    this.closing,
    this.tone = HAlertTone.info,
    this.icon,
    this.announce = false,
    super.key,
  });

  /// The explanation, in ink.
  final String message;

  /// A strong sentence before [message]: "Presença confirmada."
  final String? lead;

  /// A strong sentence after [message].
  final String? closing;

  /// The tone of the box.
  final HAlertTone tone;

  /// Replaces the icon of the tone.
  final IconData? icon;

  /// Reads the notice aloud as soon as it shows up, for one that answers
  /// something the person just did.
  final bool announce;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    final (background, accent, toneIcon) = switch (tone) {
      HAlertTone.info => (colors.babyPink, colors.plum, HoreliaIcons.info),
      HAlertTone.success => (
        colors.successBg,
        colors.success,
        HoreliaIcons.success,
      ),
      HAlertTone.warning => (
        colors.warningBg,
        colors.warning,
        HoreliaIcons.warning,
      ),
      HAlertTone.error => (colors.errorBg, colors.error, HoreliaIcons.error),
    };
    final strong = TextStyle(color: accent, fontWeight: FontWeight.w600);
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
                icon ?? toneIcon,
                size: HoreliaSizes.iconMd,
                color: accent,
              ),
            ),
            Expanded(
              child: Text.rich(
                TextSpan(
                  children: [
                    if (lead != null) TextSpan(text: '$lead ', style: strong),
                    TextSpan(text: message),
                    if (closing != null)
                      TextSpan(text: ' $closing', style: strong),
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

/// The quick notice of DS-06: a strip in ink that rises above the bottom bar
/// and leaves on its own after 4 seconds. Only to confirm a small action,
/// with a way back ("Desfazer") when that makes sense.
///
/// [HToast.show] presents it on the nearest `Scaffold`; the strip itself is
/// [HToastBar].
abstract final class HToast {
  /// Shows [message] for 4 seconds, replacing a strip that is still there.
  static void show(
    BuildContext context, {
    required String message,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: Colors.transparent,
          elevation: 0,
          padding: EdgeInsets.zero,
          margin: const EdgeInsets.fromLTRB(
            HoreliaSpacing.s20,
            0,
            HoreliaSpacing.s20,
            HoreliaSpacing.s12,
          ),
          content: HToastBar(
            message: message,
            actionLabel: actionLabel,
            onAction: onAction == null
                ? null
                : () {
                    messenger.hideCurrentSnackBar();
                    onAction();
                  },
          ),
        ),
      );
  }
}

/// The strip of an [HToast].
class HToastBar extends StatelessWidget {
  /// Creates the strip.
  const HToastBar({
    required this.message,
    this.actionLabel,
    this.onAction,
    super.key,
  });

  /// What happened: "Tirado dos seus favoritos".
  final String message;

  /// The way back: "Desfazer".
  final String? actionLabel;

  /// Called by the action.
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    return Container(
      constraints: const BoxConstraints(minHeight: HoreliaSizes.control),
      padding: const EdgeInsetsDirectional.only(
        start: HoreliaSpacing.s16,
        end: HoreliaSpacing.s8,
      ),
      decoration: BoxDecoration(
        color: colors.ink,
        borderRadius: HoreliaRadii.cardRadius,
        boxShadow: HoreliaShadows.float,
      ),
      child: Row(
        spacing: HoreliaSpacing.s12,
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: HoreliaSpacing.s8),
              child: Text(
                message,
                style: HoreliaTextStyles.body.copyWith(color: colors.white),
              ),
            ),
          ),
          if (actionLabel != null)
            HPressable(
              onPressed: onAction,
              builder: (context, states) => Container(
                constraints: const BoxConstraints(
                  minWidth: HoreliaSizes.touchTarget,
                  minHeight: HoreliaSizes.touchTarget,
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: HoreliaSpacing.s10,
                ),
                alignment: Alignment.center,
                child: Text(
                  actionLabel!,
                  style: HoreliaTextStyles.body.copyWith(
                    color: states.contains(WidgetState.pressed)
                        ? colors.white
                        : colors.babyPink,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
