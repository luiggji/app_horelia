import 'package:flutter/material.dart';
import 'package:horelia_ui/src/components/loaders.dart';
import 'package:horelia_ui/src/components/pressable.dart';
import 'package:horelia_ui/src/tokens/horelia_colors.dart';
import 'package:horelia_ui/src/tokens/horelia_motion.dart';
import 'package:horelia_ui/src/tokens/horelia_radii.dart';
import 'package:horelia_ui/src/tokens/horelia_shadows.dart';
import 'package:horelia_ui/src/tokens/horelia_sizes.dart';
import 'package:horelia_ui/src/tokens/horelia_spacing.dart';
import 'package:horelia_ui/src/tokens/horelia_text_styles.dart';

/// The look of an [HButton] (DS-03).
enum HButtonVariant {
  /// Raspberry pill: the one main action of the screen.
  primary,

  /// Pill with a 1.5 raspberry border: the second action.
  outline,

  /// Text only: a light action, with a 48 touch area.
  text,
}

/// The height of an [HButton].
enum HButtonSize {
  /// 52 high with 16 text. Text buttons use 16 text in action bars.
  regular,

  /// 44 high with 14 text, inside cards and rows. Default for text buttons.
  compact,
}

/// The button of the Horélia apps (DS-03): main, outline and text, each with
/// a red version for actions that cancel or delete ([danger]).
///
/// States: resting, pressed (darker, smaller shadow), disabled (null
/// [onPressed]) and [loading] (a ring and the text of what is happening; the
/// size stays the same and a second tap is ignored).
class HButton extends StatelessWidget {
  /// Creates a button of any [variant].
  const HButton({
    required this.label,
    required this.onPressed,
    this.variant = HButtonVariant.primary,
    this.size,
    this.danger = false,
    this.loading = false,
    this.trailingIcon,
    this.leadingIcon,
    this.expand,
    super.key,
  });

  /// The main action of the screen.
  const HButton.primary({
    required this.label,
    required this.onPressed,
    this.size,
    this.danger = false,
    this.loading = false,
    this.trailingIcon,
    this.leadingIcon,
    this.expand,
    super.key,
  }) : variant = HButtonVariant.primary;

  /// The second action of the screen.
  const HButton.outline({
    required this.label,
    required this.onPressed,
    this.size,
    this.danger = false,
    this.loading = false,
    this.trailingIcon,
    this.leadingIcon,
    this.expand,
    super.key,
  }) : variant = HButtonVariant.outline;

  /// A light action. Use [trailingIcon] with `HoreliaIcons.external` when it
  /// opens something outside the app.
  const HButton.text({
    required this.label,
    required this.onPressed,
    this.size,
    this.danger = false,
    this.loading = false,
    this.trailingIcon,
    this.leadingIcon,
    this.expand,
    super.key,
  }) : variant = HButtonVariant.text;

  /// What happens when tapped, as a verb: "Confirmar agendamento", never "OK".
  /// While [loading], what is happening: "Confirmando…".
  final String label;

  /// Called on tap. Null shows the disabled state.
  final VoidCallback? onPressed;

  /// The look of the button.
  final HButtonVariant variant;

  /// The height; defaults to regular, or compact for text buttons.
  final HButtonSize? size;

  /// Red version, only for actions that cancel or delete.
  final bool danger;

  /// Shows the ring and ignores taps.
  final bool loading;

  /// An icon after the text, such as the arrow of "sai do app".
  final IconData? trailingIcon;

  /// An icon before the text, such as the arrow of "Responder" (NGW-05).
  /// The loading ring takes its place while [loading].
  final IconData? leadingIcon;

  /// Whether it fills the width. Defaults to true for regular main and
  /// outline buttons, false otherwise.
  final bool? expand;

  HButtonSize get _size =>
      size ??
      (variant == HButtonVariant.text
          ? HButtonSize.compact
          : HButtonSize.regular);

  bool get _expand =>
      expand ??
      (variant != HButtonVariant.text && _size == HButtonSize.regular);

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    final compact = _size == HButtonSize.compact;
    final textStyle = compact
        ? HoreliaTextStyles.body.copyWith(fontWeight: FontWeight.w600)
        : HoreliaTextStyles.button;

    return HPressable(
      onPressed: loading ? () {} : onPressed,
      builder: (context, states) {
        final style = _ButtonStyle.resolve(
          colors: colors,
          variant: variant,
          danger: danger,
          pressed: states.contains(WidgetState.pressed) && !loading,
          disabled: onPressed == null && !loading,
          focused: states.contains(WidgetState.focused),
        );
        final height = variant == HButtonVariant.text
            ? HoreliaSizes.touchTarget
            : (compact ? HoreliaSizes.controlCompact : HoreliaSizes.control);
        final padding = switch (variant) {
          HButtonVariant.primary => compact ? 18.0 : HoreliaSpacing.s24,
          HButtonVariant.outline => compact ? 18.0 : HoreliaSpacing.s20,
          HButtonVariant.text => 0.0,
        };

        final content = Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: loading ? HoreliaSpacing.s10 : HoreliaSpacing.s6,
          children: [
            if (loading)
              HRing(
                size: HRing.inButton,
                color: style.foreground,
                trackColor: style.ringTrack,
              )
            else if (leadingIcon != null)
              Icon(
                leadingIcon,
                size: HoreliaSizes.iconSm,
                color: style.foreground,
              ),
            Flexible(
              // With very large text the label wraps instead of being cut,
              // so the button never hides what it does.
              child: Text(
                label,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: textStyle.copyWith(color: style.foreground),
              ),
            ),
            if (trailingIcon != null && !loading)
              Icon(
                trailingIcon,
                size: HoreliaSizes.iconSm,
                color: style.foreground,
              ),
          ],
        );

        final button = AnimatedContainer(
          duration: HoreliaMotion.of(context, HoreliaMotion.tap),
          width: _expand ? double.infinity : null,
          constraints: BoxConstraints(
            minHeight: height,
            minWidth: HoreliaSizes.touchTarget,
          ),
          padding: EdgeInsets.symmetric(horizontal: padding),
          decoration: BoxDecoration(
            color: style.background,
            borderRadius: HoreliaRadii.pillRadius,
            border: style.border,
            boxShadow: style.shadow,
          ),
          // Centered, without growing taller than the content needs.
          child: Center(
            widthFactor: _expand ? null : 1,
            heightFactor: 1,
            child: content,
          ),
        );
        // A compact button is drawn 44 high; the invisible margin completes
        // the 48 touch area (ADR-0018).
        return height < HoreliaSizes.touchTarget
            ? Padding(
                padding: EdgeInsets.symmetric(
                  vertical: (HoreliaSizes.touchTarget - height) / 2,
                ),
                child: button,
              )
            : button;
      },
    );
  }
}

/// Colors, border and shadow of a button in one state.
class _ButtonStyle {
  const _ButtonStyle({
    required this.foreground,
    required this.ringTrack,
    this.background,
    this.border,
    this.shadow,
  });

  factory _ButtonStyle.resolve({
    required HoreliaColors colors,
    required HButtonVariant variant,
    required bool danger,
    required bool pressed,
    required bool disabled,
    required bool focused,
  }) {
    final accent = danger ? colors.error : colors.raspberry;
    final accentPressed = danger
        ? Color.alphaBlend(colors.ink.withValues(alpha: 0.18), colors.error)
        : colors.raspberryPressed;
    final focusRing = focused ? HoreliaShadows.focusRing : <BoxShadow>[];

    switch (variant) {
      case HButtonVariant.primary:
        if (disabled) {
          return _ButtonStyle(
            background: colors.line,
            foreground: colors.muted,
            ringTrack: colors.line,
          );
        }
        final restShadow = danger ? _dangerShadow : HoreliaShadows.action;
        return _ButtonStyle(
          background: pressed ? accentPressed : accent,
          foreground: colors.white,
          ringTrack: colors.white.withValues(alpha: 0.35),
          shadow: [...(pressed ? _pressedShadow : restShadow), ...focusRing],
        );
      case HButtonVariant.outline:
        final color = disabled
            ? colors.line
            : (pressed ? accentPressed : accent);
        return _ButtonStyle(
          background: pressed ? accent.withValues(alpha: 0.06) : null,
          foreground: disabled ? colors.muted : color,
          ringTrack: danger ? colors.errorBg : colors.babyPink,
          border: Border.all(color: color, width: HoreliaSizes.strokeEmphasis),
          shadow: focusRing,
        );
      case HButtonVariant.text:
        return _ButtonStyle(
          foreground: disabled
              ? colors.muted
              : (pressed ? accentPressed : accent),
          ringTrack: danger ? colors.errorBg : colors.babyPink,
          shadow: focusRing,
        );
    }
  }

  // DS-03: "Principal · tocado" shrinks the shadow; "Apagar · cheio" uses a
  // red one.
  static final List<BoxShadow> _pressedShadow = [
    HoreliaShadows.css(0, 4, 10, const Color.fromRGBO(182, 59, 100, 0.24)),
  ];
  static final List<BoxShadow> _dangerShadow = [
    HoreliaShadows.css(0, 8, 20, const Color.fromRGBO(163, 38, 46, 0.22)),
  ];

  final Color? background;
  final Color foreground;
  final Color ringTrack;
  final BoxBorder? border;
  final List<BoxShadow>? shadow;
}
