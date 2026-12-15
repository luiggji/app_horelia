import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:horelia_ui/src/tokens/horelia_colors.dart';
import 'package:horelia_ui/src/tokens/horelia_radii.dart';
import 'package:horelia_ui/src/tokens/horelia_shadows.dart';
import 'package:horelia_ui/src/tokens/horelia_sizes.dart';
import 'package:horelia_ui/src/tokens/horelia_text_styles.dart';

/// The code field of CLI-04: one box per digit. The box of the next digit
/// shows the raspberry border, the focus halo and a blinking caret; with an
/// error every box turns red. Typing, pasting and the phone's code suggestion
/// all fill it at once.
class HCodeField extends StatefulWidget {
  /// Creates the field. [semanticLabel] names it for screen readers, such as
  /// "Código de 6 dígitos".
  const HCodeField({
    required this.semanticLabel,
    this.length = 6,
    this.controller,
    this.focusNode,
    this.onChanged,
    this.onCompleted,
    this.hasError = false,
    this.enabled = true,
    this.autofocus = false,
    super.key,
  });

  /// What a screen reader says.
  final String semanticLabel;

  /// How many digits.
  final int length;

  /// Holds the digits; created inside when null.
  final TextEditingController? controller;

  /// Focus of the field; created inside when null.
  final FocusNode? focusNode;

  /// Every change of the digits.
  final ValueChanged<String>? onChanged;

  /// Called once all digits are in.
  final ValueChanged<String>? onCompleted;

  /// Paints every box in the error colors.
  final bool hasError;

  /// Off while checking the code.
  final bool enabled;

  /// Takes the focus when shown.
  final bool autofocus;

  @override
  State<HCodeField> createState() => _HCodeFieldState();
}

class _HCodeFieldState extends State<HCodeField>
    with SingleTickerProviderStateMixin {
  TextEditingController? _ownController;
  FocusNode? _ownFocus;
  late final AnimationController _blink = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );

  TextEditingController get _controller =>
      widget.controller ?? (_ownController ??= TextEditingController());
  FocusNode get _focus => widget.focusNode ?? (_ownFocus ??= FocusNode());

  static const double _boxWidth = 50;
  static const double _boxHeight = 60;
  static const double _gap = 8;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_changed);
    _focus.addListener(_changed);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _blink
        ..stop()
        ..value = 0;
    } else if (!_blink.isAnimating) {
      _blink.repeat();
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_changed);
    _focus.removeListener(_changed);
    _ownController?.dispose();
    _ownFocus?.dispose();
    _blink.dispose();
    super.dispose();
  }

  void _changed() => setState(() {});

  void _onChanged(String value) {
    widget.onChanged?.call(value);
    if (value.length == widget.length) widget.onCompleted?.call(value);
  }

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    final digits = _controller.text;
    final focused = _focus.hasFocus && widget.enabled;
    final active = digits.length < widget.length ? digits.length : -1;
    final digitStyle = HoreliaTextStyles.headline.copyWith(
      fontSize: 22,
      height: 28 / 22,
      color: widget.hasError ? colors.error : colors.ink,
    );

    // Boxes of 50 that shrink on narrow screens (no LayoutBuilder, so the
    // field also works where intrinsic sizes are asked, as in golden tables).
    final boxes = ExcludeSemantics(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: _gap,
        children: [
          for (var i = 0; i < widget.length; i++)
            Flexible(
              child: _Box(
                width: _boxWidth,
                height: _boxHeight,
                digit: i < digits.length ? digits[i] : null,
                active: focused && i == active && !widget.hasError,
                hasError: widget.hasError,
                colors: colors,
                style: digitStyle,
                blink: _blink,
              ),
            ),
        ],
      ),
    );
    return Stack(
      children: [
        boxes,
        Positioned.fill(
          // An invisible field over the boxes takes taps, typing, paste
          // and the code suggestion of the keyboard.
          child: Semantics(
            label: widget.semanticLabel,
            child: Opacity(
              opacity: 0,
              // Invisible, but still the text field of a screen reader:
              // without it the code cannot be typed with one on.
              alwaysIncludeSemantics: true,
              child: Material(
                type: MaterialType.transparency,
                child: TextField(
                  controller: _controller,
                  focusNode: _focus,
                  enabled: widget.enabled,
                  autofocus: widget.autofocus,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.done,
                  autofillHints: const [AutofillHints.oneTimeCode],
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(widget.length),
                  ],
                  showCursor: false,
                  enableInteractiveSelection: false,
                  onChanged: _onChanged,
                  decoration: const InputDecoration.collapsed(hintText: ''),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Box extends StatelessWidget {
  const _Box({
    required this.width,
    required this.height,
    required this.digit,
    required this.active,
    required this.hasError,
    required this.colors,
    required this.style,
    required this.blink,
  });

  final double width;
  final double height;
  final String? digit;
  final bool active;
  final bool hasError;
  final HoreliaColors colors;
  final TextStyle style;
  final Animation<double> blink;

  @override
  Widget build(BuildContext context) {
    final border = hasError
        ? Border.all(color: colors.error, width: HoreliaSizes.strokeEmphasis)
        : active
        ? Border.all(
            color: colors.raspberry,
            width: HoreliaSizes.strokeEmphasis,
          )
        : Border.all(color: digit == null ? colors.line : colors.taupe);
    return Container(
      width: width,
      height: height,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: hasError ? colors.errorBg : colors.surface,
        borderRadius: HoreliaRadii.fieldRadius,
        border: border,
        boxShadow: active ? HoreliaShadows.focusRing : null,
      ),
      child: digit != null
          ? Text(digit!, style: style)
          : active
          ? AnimatedBuilder(
              animation: blink,
              builder: (context, _) => Opacity(
                opacity: blink.value < 0.5 ? 1 : 0,
                child: Container(
                  width: 2,
                  height: 26,
                  decoration: BoxDecoration(
                    color: colors.raspberry,
                    borderRadius: BorderRadius.circular(1),
                  ),
                ),
              ),
            )
          : null,
    );
  }
}
