import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:horelia_ui/src/components/agenda_layout.dart';
import 'package:horelia_ui/src/components/icon_button.dart';
import 'package:horelia_ui/src/components/loaders.dart';
import 'package:horelia_ui/src/icons/horelia_icons.dart';
import 'package:horelia_ui/src/tokens/horelia_colors.dart';
import 'package:horelia_ui/src/tokens/horelia_radii.dart';
import 'package:horelia_ui/src/tokens/horelia_shadows.dart';
import 'package:horelia_ui/src/tokens/horelia_sizes.dart';
import 'package:horelia_ui/src/tokens/horelia_spacing.dart';
import 'package:horelia_ui/src/tokens/horelia_text_styles.dart';

/// The panel of the detail and the actions of the salon agenda
/// (`componentes-agenda.md`, "HSidePanel").
///
/// On a wide screen ([HAgendaScale.isWide]) it is fixed to the right, 408
/// wide, with the title and the close button on top and the actions fixed
/// at the bottom; the agenda stays visible beside it. On a phone the same
/// content is the bottom sheet of DS-05: handle, corners of 28 and the
/// actions near the edge. The host places it: beside the agenda when wide,
/// in `showModalBottomSheet` otherwise.
///
/// While an action is being sent the host passes a null [onClose]: the close
/// button and Esc do nothing (flow rule 13).
class HSidePanel extends StatefulWidget {
  /// Creates the panel.
  const HSidePanel({
    required this.title,
    required this.closeLabel,
    required this.child,
    this.onClose,
    this.footer,
    this.wide,
    this.headerTitle = true,
    super.key,
  });

  /// "Detalhe do horário", "Bloquear horário".
  final String title;

  /// "Fechar o detalhe", for screen readers.
  final String closeLabel;

  /// Closes the panel; null while an action is being sent.
  final VoidCallback? onClose;

  /// The content, which scrolls.
  final Widget child;

  /// The actions, fixed at the bottom.
  final Widget? footer;

  /// Forces the wide or the phone form; null follows the screen width.
  final bool? wide;

  /// Whether the title shows in the bar on top (the wide panel of the
  /// detail) or is left to the content (a sheet whose content opens with its
  /// own title).
  final bool headerTitle;

  @override
  State<HSidePanel> createState() => _HSidePanelState();
}

class _HSidePanelState extends State<HSidePanel> {
  // The panel takes the keyboard focus when it opens, so Esc closes it
  // even when the piece that opened it had the focus.
  final FocusScopeNode _scope = FocusScopeNode(debugLabel: 'HSidePanel');

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _scope.requestFocus();
    });
  }

  @override
  void dispose() {
    _scope.dispose();
    super.dispose();
  }

  String get title => widget.title;
  String get closeLabel => widget.closeLabel;
  VoidCallback? get onClose => widget.onClose;
  Widget get child => widget.child;
  Widget? get footer => widget.footer;
  bool get headerTitle => widget.headerTitle;

  @override
  Widget build(BuildContext context) {
    final isWide = widget.wide ?? HAgendaScale.isWide(context);
    final colors = HoreliaColors.of(context);
    final close = onClose;
    final panel = isWide ? _wide(context, colors) : _sheet(context, colors);
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.escape): () => close?.call(),
      },
      child: FocusScope(
        node: _scope,
        child: Semantics(
          scopesRoute: true,
          namesRoute: true,
          label: title,
          explicitChildNodes: true,
          child: panel,
        ),
      ),
    );
  }

  // 64 high, and taller when the title wraps with large text.
  Widget _top(HoreliaColors colors, {required double start}) => ConstrainedBox(
    constraints: const BoxConstraints(minHeight: 64),
    child: Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
        start,
        HoreliaSpacing.s8,
        HoreliaSpacing.s8,
        HoreliaSpacing.s8,
      ),
      child: Row(
        children: [
          Expanded(
            child: headerTitle
                ? Semantics(
                    header: true,
                    child: Text(
                      title,
                      style: HoreliaTextStyles.label.copyWith(
                        color: colors.ink,
                      ),
                    ),
                  )
                : const SizedBox.shrink(),
          ),
          HIconButton(
            icon: HoreliaIcons.close,
            label: closeLabel,
            onPressed: onClose,
          ),
        ],
      ),
    ),
  );

  Widget _footer(HoreliaColors colors, double bottom) => Container(
    decoration: BoxDecoration(
      border: Border(top: BorderSide(color: colors.line)),
    ),
    padding: EdgeInsets.fromLTRB(
      HoreliaSpacing.s24,
      HoreliaSpacing.s12,
      HoreliaSpacing.s24,
      bottom,
    ),
    child: footer,
  );

  Widget _wide(BuildContext context, HoreliaColors colors) => Container(
    width: HAgendaScale.panelWidth,
    decoration: BoxDecoration(
      color: colors.surface,
      border: BorderDirectional(start: BorderSide(color: colors.line)),
      boxShadow: [
        for (final shadow in HoreliaShadows.card)
          shadow.copyWith(offset: Offset(-shadow.offset.dy, 0)),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _top(colors, start: HoreliaSpacing.s24),
        Divider(height: 1, thickness: 1, color: colors.line),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(HoreliaSpacing.s24),
            child: child,
          ),
        ),
        if (footer != null) _footer(colors, HoreliaSpacing.s16),
      ],
    ),
  );

  Widget _sheet(BuildContext context, HoreliaColors colors) {
    final media = MediaQuery.of(context);
    final bottom = HoreliaSpacing.bottomAction(context);
    return Padding(
      padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: HoreliaRadii.sheetRadius,
          boxShadow: HoreliaShadows.sheet,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(top: HoreliaSpacing.s10),
                decoration: BoxDecoration(
                  color: colors.taupe,
                  borderRadius: const BorderRadius.all(Radius.circular(2)),
                ),
              ),
            ),
            _top(colors, start: HoreliaSpacing.s24),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  HoreliaSpacing.s24,
                  0,
                  HoreliaSpacing.s24,
                  HoreliaSpacing.s16,
                ),
                child: child,
              ),
            ),
            if (footer != null)
              _footer(colors, bottom)
            else
              SizedBox(height: bottom),
          ],
        ),
      ),
    );
  }
}

/// The loading state of the panel (DS-01): the skeleton of the header and
/// of three rows.
class HSidePanelSkeleton extends StatelessWidget {
  /// Creates the skeleton.
  const HSidePanelSkeleton({required this.semanticLabel, super.key});

  /// "Carregando o horário".
  final String semanticLabel;

  @override
  Widget build(BuildContext context) => Semantics(
    label: semanticLabel,
    liveRegion: true,
    excludeSemantics: true,
    child: const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: HoreliaSpacing.s16,
      children: [
        Row(
          spacing: HoreliaSpacing.s12,
          children: [
            HSkeleton(
              width: HoreliaSizes.touchTarget,
              height: HoreliaSizes.touchTarget,
              borderRadius: HoreliaRadii.pillRadius,
            ),
            Expanded(child: HSkeleton(height: 20)),
          ],
        ),
        HSkeleton(height: 14),
        HSkeleton(height: 14),
        HSkeleton(width: 200, height: 14),
      ],
    ),
  );
}
