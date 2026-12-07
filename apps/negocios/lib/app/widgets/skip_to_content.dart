import 'package:flutter/material.dart';
import 'package:horelia_negocios/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// "Pular para o conteúdo" (FR-041): the first stop of the keyboard on a
/// screen of the Negócios. It is hidden until it takes the focus (by Tab),
/// shows over the top bar while focused and, pressed, takes the focus past
/// the top bar and the menu, to the first control of the screen.
///
/// Wrap the whole screen in it and the part after the menus in
/// [SkipToContent.target].
class SkipToContent extends StatefulWidget {
  const SkipToContent({required this.child, super.key});

  final Widget child;

  /// Marks [child] as the content the link takes the focus to.
  static Widget target({required Widget child}) => _SkipTarget(child: child);

  @override
  State<SkipToContent> createState() => _SkipToContentState();
}

class _SkipToContentState extends State<SkipToContent> {
  final FocusNode _content = FocusNode(
    debugLabel: 'content',
    skipTraversal: true,
  );
  bool _shown = false;

  @override
  void dispose() {
    _content.dispose();
    super.dispose();
  }

  /// Takes the focus to the first control of the content, in the order of
  /// reading (top first, then the start of the line).
  void _skip() {
    final candidates = _content.traversalDescendants.toList()
      ..sort((a, b) {
        final byTop = a.rect.top.compareTo(b.rect.top);
        return byTop != 0 ? byTop : a.rect.left.compareTo(b.rect.left);
      });
    (candidates.isEmpty ? _content : candidates.first).requestFocus();
  }

  @override
  Widget build(BuildContext context) => _SkipScope(
    node: _content,
    child: Stack(
      children: [
        Positioned.fill(child: widget.child),
        PositionedDirectional(
          top: HoreliaSpacing.s8,
          start: HoreliaSpacing.s8,
          child: Focus(
            canRequestFocus: false,
            skipTraversal: true,
            onFocusChange: (focused) => setState(() => _shown = focused),
            child: IgnorePointer(
              ignoring: !_shown,
              child: Opacity(
                opacity: _shown ? 1 : 0,
                child: HButton.primary(
                  label: AppLocalizations.of(context).skipToContent,
                  onPressed: _skip,
                  expand: false,
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

class _SkipScope extends InheritedWidget {
  const _SkipScope({required this.node, required super.child});

  final FocusNode node;

  @override
  bool updateShouldNotify(_SkipScope oldWidget) => node != oldWidget.node;
}

class _SkipTarget extends StatelessWidget {
  const _SkipTarget({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<_SkipScope>();
    if (scope == null) return child;
    return Focus(focusNode: scope.node, child: child);
  }
}
