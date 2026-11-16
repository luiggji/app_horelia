import 'package:flutter/material.dart';

/// Shared touch behavior of the Horélia components.
///
/// Tracks the pressed, focused, hovered, selected and disabled states and
/// hands them to [builder]. It also answers the keyboard (Enter and Space),
/// shows the click cursor on the web and describes itself to screen readers.
/// There is no ripple: the design asks for the control to darken and come
/// back (DS-00, Movimento).
class HPressable extends StatefulWidget {
  /// Creates a pressable area. A null [onPressed] disables it.
  const HPressable({
    required this.builder,
    required this.onPressed,
    this.selected,
    this.semanticLabel,
    this.isButton = true,
    super.key,
  });

  /// Builds the visual for the current states.
  final Widget Function(BuildContext context, Set<WidgetState> states) builder;

  /// Called on tap and on keyboard activation. Null disables the control.
  final VoidCallback? onPressed;

  /// Whether the control is chosen, for chips, tabs and items.
  final bool? selected;

  /// Replaces the label read from the children, when they have no text.
  final String? semanticLabel;

  /// Whether screen readers announce it as a button.
  final bool isButton;

  @override
  State<HPressable> createState() => _HPressableState();
}

class _HPressableState extends State<HPressable> {
  bool _pressed = false;
  bool _focused = false;
  bool _hovered = false;

  bool get _enabled => widget.onPressed != null;

  void _setPressed(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  @override
  void didUpdateWidget(HPressable oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_enabled) _pressed = false;
  }

  @override
  Widget build(BuildContext context) {
    final states = <WidgetState>{
      if (!_enabled) WidgetState.disabled,
      if (_pressed) WidgetState.pressed,
      if (_focused) WidgetState.focused,
      if (_hovered) WidgetState.hovered,
      if (widget.selected ?? false) WidgetState.selected,
    };

    return MergeSemantics(
      child: Semantics(
        button: widget.isButton,
        enabled: _enabled,
        selected: widget.selected,
        label: widget.semanticLabel,
        child: FocusableActionDetector(
          enabled: _enabled,
          mouseCursor: _enabled
              ? SystemMouseCursors.click
              : SystemMouseCursors.basic,
          onShowFocusHighlight: (value) => setState(() => _focused = value),
          onShowHoverHighlight: (value) => setState(() => _hovered = value),
          actions: {
            ActivateIntent: CallbackAction<ActivateIntent>(
              onInvoke: (_) {
                widget.onPressed?.call();
                return null;
              },
            ),
          },
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: _enabled ? (_) => _setPressed(true) : null,
            onTapUp: _enabled ? (_) => _setPressed(false) : null,
            onTapCancel: _enabled ? () => _setPressed(false) : null,
            onTap: widget.onPressed,
            child: widget.builder(context, states),
          ),
        ),
      ),
    );
  }
}
