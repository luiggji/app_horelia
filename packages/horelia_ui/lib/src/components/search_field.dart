import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:horelia_ui/src/components/icon_button.dart';
import 'package:horelia_ui/src/components/pressable.dart';
import 'package:horelia_ui/src/icons/horelia_icons.dart';
import 'package:horelia_ui/src/tokens/horelia_colors.dart';
import 'package:horelia_ui/src/tokens/horelia_motion.dart';
import 'package:horelia_ui/src/tokens/horelia_radii.dart';
import 'package:horelia_ui/src/tokens/horelia_shadows.dart';
import 'package:horelia_ui/src/tokens/horelia_sizes.dart';
import 'package:horelia_ui/src/tokens/horelia_spacing.dart';
import 'package:horelia_ui/src/tokens/horelia_text_styles.dart';

/// The search pill of Início and Descobrir (CLI-10, CLI-12, CLI-14): 52 high,
/// with the magnifying glass and, once there is text, a button to clear it.
///
/// [HSearchField] is typed into, on the search screen. [HSearchField.button]
/// only shows the search and opens that screen on tap.
class HSearchField extends StatefulWidget {
  /// The field of the search screen.
  const HSearchField({
    required this.hintText,
    required this.clearLabel,
    this.controller,
    this.focusNode,
    this.onChanged,
    this.onSubmitted,
    this.autofocus = false,
    this.maxLength,
    super.key,
  }) : value = null,
       onPressed = null,
       onClear = null,
       _button = false;

  /// The pill that opens the search screen. [value] is the current search,
  /// if any; [onClear] shows the clear button next to it.
  const HSearchField.button({
    required this.hintText,
    required this.onPressed,
    this.value,
    this.onClear,
    this.clearLabel = '',
    super.key,
  }) : controller = null,
       focusNode = null,
       onChanged = null,
       onSubmitted = null,
       autofocus = false,
       maxLength = null,
       _button = true;

  /// What can be searched: "Buscar serviços ou lugares".
  final String hintText;

  /// What the clear button does, for screen readers: "Limpar busca".
  final String clearLabel;

  /// Controls the typed text.
  final TextEditingController? controller;

  /// Controls the focus.
  final FocusNode? focusNode;

  /// Called at each change of the text.
  final ValueChanged<String>? onChanged;

  /// Called by the search key of the keyboard.
  final ValueChanged<String>? onSubmitted;

  /// Opens the keyboard as soon as the field shows.
  final bool autofocus;

  /// The search shown by [HSearchField.button].
  final String? value;

  /// Opens the search screen.
  final VoidCallback? onPressed;

  /// Clears the search shown by [HSearchField.button].
  final VoidCallback? onClear;

  /// The most characters it takes; what is typed beyond is not entered,
  /// and no counter shows. Null takes any length.
  final int? maxLength;

  final bool _button;

  @override
  State<HSearchField> createState() => _HSearchFieldState();
}

class _HSearchFieldState extends State<HSearchField> {
  TextEditingController? _ownController;
  FocusNode? _ownFocus;

  TextEditingController get _controller =>
      widget.controller ?? (_ownController ??= TextEditingController());
  FocusNode get _focus => widget.focusNode ?? (_ownFocus ??= FocusNode());

  @override
  void initState() {
    super.initState();
    if (!widget._button) {
      _controller.addListener(_rebuild);
      _focus.addListener(_rebuild);
    }
  }

  void _rebuild() => setState(() {});

  @override
  void dispose() {
    if (!widget._button) {
      _controller.removeListener(_rebuild);
      _focus.removeListener(_rebuild);
    }
    _ownController?.dispose();
    _ownFocus?.dispose();
    super.dispose();
  }

  void _clear() {
    _controller.clear();
    widget.onChanged?.call('');
    _focus.requestFocus();
  }

  @override
  Widget build(BuildContext context) =>
      widget._button ? _buildButton(context) : _buildField(context);

  Widget _pill(
    BuildContext context, {
    required bool focused,
    required bool hasClear,
    required Widget child,
    VoidCallback? onClear,
  }) {
    final colors = HoreliaColors.of(context);
    return AnimatedContainer(
      duration: HoreliaMotion.of(context, HoreliaMotion.stateChange),
      constraints: const BoxConstraints(minHeight: HoreliaSizes.control),
      padding: EdgeInsetsDirectional.only(
        start: 18,
        end: hasClear ? HoreliaSpacing.s4 : 18,
      ),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: HoreliaRadii.pillRadius,
        border: Border.all(
          color: focused ? colors.raspberry : colors.taupe,
          width: focused
              ? HoreliaSizes.strokeEmphasis
              : HoreliaSizes.strokeHairline,
        ),
        boxShadow: focused ? HoreliaShadows.focusRing : HoreliaShadows.card,
      ),
      child: Row(
        spacing: HoreliaSpacing.s12,
        children: [
          ExcludeSemantics(
            child: Icon(
              HoreliaIcons.search,
              size: HoreliaSizes.iconMd,
              color: colors.muted,
            ),
          ),
          Expanded(child: child),
          if (hasClear)
            HIconButton(
              icon: HoreliaIcons.close,
              label: widget.clearLabel,
              color: colors.muted,
              small: true,
              onPressed: onClear,
            ),
        ],
      ),
    );
  }

  Widget _buildField(BuildContext context) {
    final colors = HoreliaColors.of(context);
    final style = HoreliaTextStyles.bodyLg.copyWith(color: colors.ink);
    return _pill(
      context,
      focused: _focus.hasFocus,
      hasClear: _controller.text.isNotEmpty,
      onClear: _clear,
      child: TextField(
        controller: _controller,
        focusNode: _focus,
        autofocus: widget.autofocus,
        style: style,
        cursorColor: colors.raspberry,
        textInputAction: TextInputAction.search,
        keyboardType: TextInputType.text,
        onChanged: widget.onChanged,
        onSubmitted: widget.onSubmitted,
        inputFormatters: [
          if (widget.maxLength case final max?)
            LengthLimitingTextInputFormatter(max),
        ],
        decoration: InputDecoration(
          isCollapsed: true,
          border: InputBorder.none,
          // On a narrow phone with a large font the hint shrinks to fit
          // instead of losing its end.
          hint: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              widget.hintText,
              style: style.copyWith(color: colors.muted),
            ),
          ),
          contentPadding: const EdgeInsets.symmetric(
            vertical: HoreliaSpacing.s12,
          ),
        ),
      ),
    );
  }

  Widget _buildButton(BuildContext context) {
    final colors = HoreliaColors.of(context);
    final value = widget.value;
    final hasValue = value != null && value.isNotEmpty;
    // What she typed can be of any length and ends in "…"; the hint
    // shrinks to fit instead.
    final text = hasValue
        ? Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: HoreliaTextStyles.bodyLg.copyWith(color: colors.ink),
          )
        : FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              widget.hintText,
              style: HoreliaTextStyles.bodyLg.copyWith(color: colors.muted),
            ),
          );
    final clearable = hasValue && widget.onClear != null;
    // The clear button sits over the pill, outside the tap of the search.
    return Stack(
      alignment: AlignmentDirectional.centerEnd,
      children: [
        HPressable(
          onPressed: widget.onPressed,
          semanticLabel: hasValue
              ? '${widget.hintText}: $value'
              : widget.hintText,
          builder: (context, states) => _pill(
            context,
            focused: states.contains(WidgetState.focused),
            hasClear: false,
            child: Padding(
              padding: EdgeInsetsDirectional.only(
                end: clearable ? HoreliaSizes.touchTarget - 14 : 0,
              ),
              child: text,
            ),
          ),
        ),
        if (clearable)
          Padding(
            padding: const EdgeInsetsDirectional.only(end: HoreliaSpacing.s4),
            child: HIconButton(
              icon: HoreliaIcons.close,
              label: widget.clearLabel,
              color: colors.muted,
              small: true,
              onPressed: widget.onClear,
            ),
          ),
      ],
    );
  }
}
