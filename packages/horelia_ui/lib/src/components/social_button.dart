import 'package:flutter/material.dart';
import 'package:horelia_ui/src/components/loaders.dart';
import 'package:horelia_ui/src/components/pressable.dart';
import 'package:horelia_ui/src/tokens/horelia_colors.dart';
import 'package:horelia_ui/src/tokens/horelia_radii.dart';
import 'package:horelia_ui/src/tokens/horelia_shadows.dart';
import 'package:horelia_ui/src/tokens/horelia_sizes.dart';
import 'package:horelia_ui/src/tokens/horelia_spacing.dart';
import 'package:horelia_ui/src/tokens/horelia_text_styles.dart';

/// Who the [HSocialButton] signs in with.
enum HSocialProvider {
  /// Google, with its four-colour mark.
  google,

  /// Apple, with its mark in black. Shown only on the iPhone (ADR-0011).
  apple,
}

/// A sign-in button of CLI-03: light pill with the provider's mark as the
/// provider asks it to be shown, the label in ink and an optional badge on the
/// border (such as "Último acesso").
class HSocialButton extends StatelessWidget {
  /// Creates the button.
  const HSocialButton({
    required this.provider,
    required this.label,
    required this.onPressed,
    this.badge,
    this.loading = false,
    super.key,
  });

  /// The provider of the mark.
  final HSocialProvider provider;

  /// Such as "Continuar com Google".
  final String label;

  /// Null turns the button off.
  final VoidCallback? onPressed;

  /// A short tag on the top border, such as "Último acesso".
  final String? badge;

  /// Shows the ring and ignores taps while signing in.
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    final enabled = onPressed != null && !loading;
    final button = HPressable(
      onPressed: enabled ? onPressed : null,
      builder: (context, states) {
        final pressed = states.contains(WidgetState.pressed);
        return AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          constraints: const BoxConstraints(minHeight: HoreliaSizes.control),
          padding: const EdgeInsets.symmetric(horizontal: HoreliaSpacing.s20),
          decoration: BoxDecoration(
            color: pressed ? colors.offWhite : colors.surface,
            borderRadius: HoreliaRadii.pillRadius,
            border: Border.all(color: pressed ? colors.taupe : colors.line),
            boxShadow: [
              if (states.contains(WidgetState.focused))
                ...HoreliaShadows.focusRing,
              if (!pressed) ...HoreliaShadows.soft,
            ],
          ),
          child: Opacity(
            opacity: onPressed == null ? 0.5 : 1,
            child: Row(
              spacing: HoreliaSpacing.s12,
              children: [
                _Mark(provider: provider),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: HoreliaSpacing.s12,
                    ),
                    child: Text(
                      label,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: HoreliaTextStyles.button.copyWith(
                        color: colors.ink,
                      ),
                    ),
                  ),
                ),
                if (loading) const HRing(),
              ],
            ),
          ),
        );
      },
    );
    if (badge == null) return button;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        button,
        Positioned(
          top: -11,
          right: 18,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
            decoration: BoxDecoration(
              color: colors.babyPink,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: colors.offWhite, width: 2),
            ),
            child: Text(
              badge!,
              style: HoreliaTextStyles.caption.copyWith(
                color: colors.plum,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Mark extends StatelessWidget {
  const _Mark({required this.provider});

  final HSocialProvider provider;

  @override
  Widget build(BuildContext context) => switch (provider) {
    HSocialProvider.google => Image.asset(
      'assets/brand/google_g.png',
      package: 'horelia_ui',
      width: HoreliaSizes.iconMd,
      height: HoreliaSizes.iconMd,
      excludeFromSemantics: true,
    ),
    HSocialProvider.apple => Image.asset(
      'assets/brand/apple_mark.png',
      package: 'horelia_ui',
      width: 18,
      height: 22,
      excludeFromSemantics: true,
    ),
  };
}
