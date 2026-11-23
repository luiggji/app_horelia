import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:horelia_ui/src/icons/horelia_icons.dart';
import 'package:horelia_ui/src/tokens/horelia_colors.dart';
import 'package:horelia_ui/src/tokens/horelia_motion.dart';
import 'package:horelia_ui/src/tokens/horelia_radii.dart';
import 'package:horelia_ui/src/tokens/horelia_shadows.dart';
import 'package:horelia_ui/src/tokens/horelia_sizes.dart';
import 'package:horelia_ui/src/tokens/horelia_spacing.dart';
import 'package:horelia_ui/src/tokens/horelia_text_styles.dart';

/// The text field of DS-03: label always visible above, 52 high, corner 14.
///
/// States: empty (example in muted), focused (1.5 raspberry border and halo),
/// filled, with [errorText] (1.5 red border and the sentence below with an
/// icon, never only the color), locked ([enabled] false: off-white, line
/// border and a padlock) and with a [prefixText] such as `+55`. The typed text
/// is 16, so the iPhone does not zoom in.
class HTextField extends StatefulWidget {
  /// Creates a text field.
  const HTextField({
    required this.label,
    this.labelSuffix,
    this.controller,
    this.focusNode,
    this.hintText,
    this.helperText,
    this.errorText,
    this.leadingIcon,
    this.prefixText,
    this.enabled = true,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.autofillHints,
    this.inputFormatters,
    this.onChanged,
    this.onSubmitted,
    this.maxLines = 1,
    this.obscureText = false,
    this.autofocus = false,
    this.valid = false,
    super.key,
  });

  /// The label above the field, such as "Nome completo".
  final String label;

  /// A lighter text after the label, such as "(opcional)".
  final String? labelSuffix;

  /// Controls the typed text.
  final TextEditingController? controller;

  /// Controls the focus.
  final FocusNode? focusNode;

  /// The example shown while empty, such as "voce@email.com".
  final String? hintText;

  /// Help below the field, such as why the data is asked.
  final String? helperText;

  /// What is wrong and how to fix it. Replaces [helperText] while shown.
  final String? errorText;

  /// An icon at the start, such as the envelope of the e-mail field.
  final IconData? leadingIcon;

  /// A fixed text before the typed one, such as `+55`.
  final String? prefixText;

  /// False shows the locked state; say why in [helperText].
  final bool enabled;

  /// The keyboard to show.
  final TextInputType? keyboardType;

  /// The action key of the keyboard.
  final TextInputAction? textInputAction;

  /// Automatic capital letters.
  final TextCapitalization textCapitalization;

  /// Hints for the system autofill, such as `AutofillHints.email`.
  final Iterable<String>? autofillHints;

  /// Formatters applied while typing.
  final List<TextInputFormatter>? inputFormatters;

  /// Called on every change.
  final ValueChanged<String>? onChanged;

  /// Called by the action key.
  final ValueChanged<String>? onSubmitted;

  /// Lines of text; more than one gives the long text field of DS-03.
  final int maxLines;

  /// Hides the typed text.
  final bool obscureText;

  /// Takes the focus when shown.
  final bool autofocus;

  /// Shows the success check at the end, when the value was accepted (as the
  /// name on CLI-05). Ignored while there is an error.
  final bool valid;

  @override
  State<HTextField> createState() => _HTextFieldState();
}

class _HTextFieldState extends State<HTextField> {
  FocusNode? _ownFocus;
  FocusNode get _focus => widget.focusNode ?? (_ownFocus ??= FocusNode());

  @override
  void initState() {
    super.initState();
    _focus.addListener(_onFocus);
  }

  @override
  void didUpdateWidget(HTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      (oldWidget.focusNode ?? _ownFocus)?.removeListener(_onFocus);
      _focus.addListener(_onFocus);
    }
  }

  @override
  void dispose() {
    _focus.removeListener(_onFocus);
    _ownFocus?.dispose();
    super.dispose();
  }

  void _onFocus() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    final hasError = widget.errorText != null;
    final focused = _focus.hasFocus && widget.enabled;
    final multiline = widget.maxLines > 1;

    final border = hasError
        ? Border.all(color: colors.error, width: HoreliaSizes.strokeEmphasis)
        : focused
        ? Border.all(
            color: colors.raspberry,
            width: HoreliaSizes.strokeEmphasis,
          )
        : Border.all(color: widget.enabled ? colors.taupe : colors.line);

    final field = AnimatedContainer(
      duration: HoreliaMotion.of(context, HoreliaMotion.stateChange),
      constraints: BoxConstraints(
        minHeight: multiline ? 92 : HoreliaSizes.control,
      ),
      padding: EdgeInsets.symmetric(
        horizontal: HoreliaSpacing.s16,
        vertical: multiline ? HoreliaSpacing.s12 : 0,
      ),
      decoration: BoxDecoration(
        color: widget.enabled ? colors.surface : colors.offWhite,
        borderRadius: HoreliaRadii.fieldRadius,
        border: border,
        boxShadow: focused && !hasError ? HoreliaShadows.focusRing : null,
      ),
      child: Align(
        alignment: multiline ? Alignment.topLeft : Alignment.centerLeft,
        heightFactor: 1,
        child: Row(
          spacing: HoreliaSpacing.s12,
          children: [
            if (widget.leadingIcon != null)
              Icon(
                widget.leadingIcon,
                size: HoreliaSizes.iconMd,
                color: colors.muted,
              ),
            if (widget.prefixText != null) ...[
              ExcludeSemantics(
                child: Text(
                  widget.prefixText!,
                  style: HoreliaTextStyles.bodyLg.copyWith(
                    color: colors.ink,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              Container(width: 1, height: 24, color: colors.line),
            ],
            Expanded(
              // TextField needs a Material above it; this one is invisible,
              // so the field works anywhere, even outside a Scaffold.
              child: Material(
                type: MaterialType.transparency,
                child: TextField(
                  controller: widget.controller,
                  focusNode: _focus,
                  enabled: widget.enabled,
                  keyboardType: widget.keyboardType,
                  textInputAction: widget.textInputAction,
                  textCapitalization: widget.textCapitalization,
                  autofillHints: widget.autofillHints,
                  inputFormatters: widget.inputFormatters,
                  onChanged: widget.onChanged,
                  onSubmitted: widget.onSubmitted,
                  // A touch outside closes the keyboard. Phones do not do it
                  // on their own, and a phone pad or a field of several
                  // lines has no key that does.
                  onTapOutside: (_) => _focus.unfocus(),
                  maxLines: widget.maxLines,
                  minLines: multiline ? 2 : 1,
                  obscureText: widget.obscureText,
                  autofocus: widget.autofocus,
                  cursorColor: colors.raspberry,
                  cursorWidth: HoreliaSizes.strokeEmphasis,
                  style: HoreliaTextStyles.bodyLg.copyWith(
                    color: widget.enabled ? colors.ink : colors.muted,
                  ),
                  decoration: InputDecoration.collapsed(
                    hintText: widget.hintText,
                    hintStyle: HoreliaTextStyles.bodyLg.copyWith(
                      color: colors.muted,
                    ),
                  ),
                ),
              ),
            ),
            if (widget.valid && !hasError && widget.enabled)
              Icon(
                HoreliaIcons.success,
                size: HoreliaSizes.iconMd,
                color: colors.success,
              ),
            if (!widget.enabled)
              Icon(
                HoreliaIcons.locked,
                size: HoreliaSizes.iconMd,
                color: colors.muted,
              ),
          ],
        ),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MergeSemantics(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text.rich(
                TextSpan(
                  text: widget.label,
                  children: [
                    if (widget.labelSuffix != null)
                      TextSpan(
                        text: ' ${widget.labelSuffix}',
                        style: TextStyle(
                          color: colors.muted,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                  ],
                ),
                style: HoreliaTextStyles.body.copyWith(
                  color: colors.plum,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: HoreliaSpacing.s6),
              field,
            ],
          ),
        ),
        if (hasError)
          Padding(
            padding: const EdgeInsets.only(top: HoreliaSpacing.s8),
            child: Semantics(
              liveRegion: true,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: HoreliaSpacing.s8,
                children: [
                  // DS-03 and DS-06: the field error uses the warning
                  // triangle; the circle is for the error notice.
                  Icon(
                    HoreliaIcons.warning,
                    size: HoreliaSizes.iconMd,
                    color: colors.error,
                  ),
                  Expanded(
                    child: Text(
                      widget.errorText!,
                      style: HoreliaTextStyles.body.copyWith(
                        color: colors.error,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          )
        else if (widget.helperText != null)
          Padding(
            padding: const EdgeInsets.only(top: HoreliaSpacing.s6),
            child: Text(
              widget.helperText!,
              style: HoreliaTextStyles.body.copyWith(color: colors.muted),
            ),
          ),
      ],
    );
  }
}
