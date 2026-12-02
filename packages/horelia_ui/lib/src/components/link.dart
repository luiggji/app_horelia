import 'package:flutter/material.dart';
import 'package:horelia_ui/src/components/pressable.dart';
import 'package:horelia_ui/src/tokens/horelia_colors.dart';
import 'package:horelia_ui/src/tokens/horelia_sizes.dart';
import 'package:horelia_ui/src/tokens/horelia_spacing.dart';
import 'package:horelia_ui/src/tokens/horelia_text_styles.dart';

/// A text link in raspberry, 14 semibold, aligned with the text around it
/// ("Trocar e-mail", "Enviar um código novo" in CLI-04). Takes only the width
/// of its text and keeps the 48 touch height; a text shorter than 48
/// ("Entrar") sits in the middle of a 48 wide touch area (ADR-0018).
class HLink extends StatelessWidget {
  /// Creates the link.
  const HLink({
    required this.label,
    required this.onPressed,
    this.icon,
    this.danger = false,
    super.key,
  });

  /// The text.
  final String label;

  /// An optional icon before the text.
  final IconData? icon;

  /// Called on tap. Null disables it.
  final VoidCallback? onPressed;

  /// In the error color, only for links that delete ("Apagar resposta").
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    return HPressable(
      onPressed: onPressed,
      semanticLabel: label,
      builder: (context, states) {
        final color = onPressed == null
            ? colors.muted
            : danger
            ? colors.error
            : states.contains(WidgetState.pressed)
            ? colors.plum
            : colors.raspberry;
        return ConstrainedBox(
          constraints: const BoxConstraints(
            minWidth: HoreliaSizes.touchTarget,
            minHeight: HoreliaSizes.touchTarget,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: HoreliaSpacing.s8,
            children: [
              if (icon case final icon?)
                Icon(icon, size: HoreliaSizes.iconSm, color: color),
              Flexible(
                child: Text(
                  label,
                  style: HoreliaTextStyles.body.copyWith(
                    color: color,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
