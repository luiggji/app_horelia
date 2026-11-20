import 'package:flutter/material.dart';
import 'package:horelia_ui/src/components/button.dart';
import 'package:horelia_ui/src/tokens/horelia_colors.dart';
import 'package:horelia_ui/src/tokens/horelia_shadows.dart';
import 'package:horelia_ui/src/tokens/horelia_spacing.dart';
import 'package:horelia_ui/src/tokens/horelia_text_styles.dart';

/// A screen state of DS-06: empty, no results, offline or error.
///
/// All share the same layout: a 120 illustration with the [icon], a Playfair
/// 22 title, a sentence that explains why and a button with the way out. Only
/// the icon and the texts change. The screen never confuses "nothing here"
/// with "the internet is down" or "something failed".
class HStateView extends StatelessWidget {
  /// Creates a screen state.
  const HStateView({
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
    this.secondaryLabel,
    this.onSecondary,
    this.footer,
    super.key,
  });

  /// The icon in the illustration, such as `HoreliaIcons.offline`.
  final IconData icon;

  /// What is going on, such as "Você está sem conexão".
  final String title;

  /// Why, and what to do.
  final String message;

  /// The way out, as a verb: "Tentar de novo".
  final String? actionLabel;

  /// Called by the button.
  final VoidCallback? onAction;

  /// A lighter second way out, as a text button: "Limpar filtros".
  final String? secondaryLabel;

  /// Called by the second button.
  final VoidCallback? onSecondary;

  /// Something below the buttons, such as suggestions of other searches.
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(28, 28, 28, HoreliaSpacing.s32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _Illustration(icon: icon, colors: colors),
          const SizedBox(height: HoreliaSpacing.s16),
          Semantics(
            header: true,
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: HoreliaTextStyles.titleMd.copyWith(color: colors.plum),
            ),
          ),
          const SizedBox(height: HoreliaSpacing.s8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: HoreliaTextStyles.bodyLg.copyWith(color: colors.ink),
          ),
          if (actionLabel != null) ...[
            const SizedBox(height: HoreliaSpacing.s20),
            HButton.primary(label: actionLabel!, onPressed: onAction),
          ],
          if (secondaryLabel != null)
            HButton.text(label: secondaryLabel!, onPressed: onSecondary),
          if (footer != null) ...[
            const SizedBox(height: HoreliaSpacing.s8),
            footer!,
          ],
        ],
      ),
    );
  }
}

/// The DS-06 illustration: a pink halo, a white circle with the icon and three
/// small dots.
class _Illustration extends StatelessWidget {
  const _Illustration({required this.icon, required this.colors});

  final IconData icon;
  final HoreliaColors colors;

  static final List<BoxShadow> _circleShadow = [
    HoreliaShadows.css(0, 8, 24, const Color.fromRGBO(107, 59, 82, 0.12)),
  ];

  Widget _dot(double size, Color color) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
  );

  @override
  Widget build(BuildContext context) {
    final pink = colors.babyPink;
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: 120,
        child: Stack(
          children: [
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      pink,
                      pink.withValues(alpha: 0.55),
                      pink.withValues(alpha: 0),
                    ],
                    stops: const [0, 0.64, 1],
                  ),
                ),
              ),
            ),
            Positioned(
              left: 24,
              top: 24,
              child: Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: colors.surface,
                  shape: BoxShape.circle,
                  boxShadow: _circleShadow,
                ),
                child: Icon(icon, size: 34, color: colors.plum),
              ),
            ),
            Positioned(left: 10, top: 20, child: _dot(10, colors.lilac)),
            Positioned(right: 14, top: 10, child: _dot(6, colors.raspberry)),
            Positioned(right: 6, bottom: 28, child: _dot(8, colors.taupe)),
          ],
        ),
      ),
    );
  }
}
