import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:horelia_ui/src/components/icon_button.dart';
import 'package:horelia_ui/src/components/pressable.dart';
import 'package:horelia_ui/src/icons/horelia_icons.dart';
import 'package:horelia_ui/src/tokens/horelia_colors.dart';
import 'package:horelia_ui/src/tokens/horelia_radii.dart';
import 'package:horelia_ui/src/tokens/horelia_shadows.dart';
import 'package:horelia_ui/src/tokens/horelia_sizes.dart';
import 'package:horelia_ui/src/tokens/horelia_spacing.dart';
import 'package:horelia_ui/src/tokens/horelia_text_styles.dart';

/// One tab of the [HBottomNavBar].
@immutable
class HNavItem {
  /// Creates a tab.
  const HNavItem({required this.icon, required this.label});

  /// The icon, 24 wide.
  final IconData icon;

  /// The name under the icon. When the names of the bar no longer fit
  /// (very large text), it is said by screen readers and shown on a long
  /// press instead.
  final String label;
}

/// The navigation bar of DS-05: five tabs with icon and name. The active one
/// is raspberry in 600; the others are muted. It stays fixed while the screen
/// scrolls and keeps the system gesture area free below.
///
/// A name is never cut: when the names no longer fit in full (very large
/// text), every tab shows only its icon, keeps its name for screen readers
/// and in a tooltip on a long press, and the active one gets a raspberry
/// mark under the icon, which the bold name gave before (T052).
class HBottomNavBar extends StatelessWidget {
  /// Creates the navigation bar.
  const HBottomNavBar({
    required this.items,
    required this.currentIndex,
    required this.onSelected,
    super.key,
  });

  /// The tabs, in order.
  final List<HNavItem> items;

  /// The active tab.
  final int currentIndex;

  /// Called with the index of the tapped tab.
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    // Each tab takes the width of its name, as in DS-05. When the names do
    // not fit (very large text), only the icons are shown. On a screen too
    // narrow even for them, all shrink alike, but none below the touch
    // target. The bar spans the screen (no LayoutBuilder, so it also works
    // where intrinsic sizes are asked, as in golden tables); without a known
    // screen size the names are shown, as designed.
    final natural = [for (final item in items) _naturalWidth(context, item)];
    final screen = MediaQuery.sizeOf(context).width;
    final iconsOnly =
        screen > 0 &&
        natural.fold<double>(0, (total, width) => total + width) >
            screen - 2 * HoreliaSpacing.s12;
    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(top: BorderSide(color: colors.line)),
      ),
      // The names of the tabs sit where an action would end: right above
      // the system bar, 16 from the edge where there is none
      // (HoreliaSpacing.bottomAction). The room the tabs keep under their
      // names counts toward it.
      padding: EdgeInsets.only(
        left: HoreliaSpacing.s12,
        right: HoreliaSpacing.s12,
        bottom: HoreliaSpacing.bottomGap(
          context,
          air: _airUnderNames(context, iconsOnly: iconsOnly),
        ),
      ),
      child: Semantics(
        container: true,
        explicitChildNodes: true,
        child: _TabRow(
          naturalWidths: iconsOnly
              ? [for (final _ in items) _tabMinWidth]
              : natural,
          children: [
            for (var i = 0; i < items.length; i++)
              _NavTab(
                item: items[i],
                active: i == currentIndex,
                iconOnly: iconsOnly,
                onPressed: () => onSelected(i),
              ),
          ],
        ),
      ),
    );
  }
}

/// The room a tab keeps under what is seen of it: the tab is
/// [HoreliaSizes.bottomBar] tall, with the icon and the name (or the mark of
/// the active tab, [iconsOnly]) in its middle.
double _airUnderNames(BuildContext context, {required bool iconsOnly}) {
  final style = HoreliaTextStyles.caption;
  final below = iconsOnly
      ? HoreliaSizes.strokeProgress
      : MediaQuery.textScalerOf(context).scale(style.fontSize!) * style.height!;
  final content = HoreliaSizes.iconLg + HoreliaSpacing.s4 + below;
  return math.max(0, (HoreliaSizes.bottomBar - content) / 2);
}

/// The room of each tab in [available]. When the names fit, each tab may
/// take its share of the bar and keeps the width of its name (`tight` is
/// false). When they do not, all shrink by the same factor, but none below
/// the touch target (ADR-0018), and the tabs fill the bar.
({List<double> widths, bool tight}) _tabWidths(
  List<double> natural,
  double available,
) {
  const minimum = HoreliaSizes.touchTarget;
  double sum(Iterable<double> widths) =>
      widths.fold(0, (total, width) => total + width);
  final total = sum(natural);
  if (!available.isFinite) return (widths: natural, tight: false);
  final proportional = [for (final width in natural) width * available / total];
  if (total <= available) return (widths: proportional, tight: false);
  if (natural.length * minimum > available) {
    return (widths: proportional, tight: true);
  }
  final atMinimum = <int>{};
  while (true) {
    final free = [
      for (var i = 0; i < natural.length; i++)
        if (!atMinimum.contains(i)) i,
    ];
    final scale =
        (available - atMinimum.length * minimum) /
        sum(free.map((i) => natural[i]));
    final tooNarrow = [
      for (final i in free)
        if (natural[i] * scale < minimum) i,
    ];
    if (tooNarrow.isEmpty) {
      return (
        widths: [
          for (var i = 0; i < natural.length; i++)
            if (atMinimum.contains(i)) minimum else natural[i] * scale,
        ],
        tight: true,
      );
    }
    atMinimum.addAll(tooNarrow);
  }
}

/// The row of tabs: like a `Row` with `spaceBetween` and each tab in a
/// `Flexible` of its natural width, but a tab never gets less than the touch
/// target while another one still has room to give.
class _TabRow extends MultiChildRenderObjectWidget {
  const _TabRow({required this.naturalWidths, required super.children});

  /// The width each tab needs to show its name in full.
  final List<double> naturalWidths;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderTabRow(naturalWidths);

  @override
  void updateRenderObject(BuildContext context, _RenderTabRow renderObject) {
    renderObject.naturalWidths = naturalWidths;
  }
}

class _TabParentData extends ContainerBoxParentData<RenderBox>;

class _RenderTabRow extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _TabParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _TabParentData> {
  _RenderTabRow(this._naturalWidths);

  List<double> _naturalWidths;
  List<double> get naturalWidths => _naturalWidths;
  set naturalWidths(List<double> value) {
    if (listEquals(value, _naturalWidths)) return;
    _naturalWidths = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _TabParentData) {
      child.parentData = _TabParentData();
    }
  }

  List<BoxConstraints> _childConstraints(BoxConstraints constraints) {
    final (:widths, :tight) = _tabWidths(_naturalWidths, constraints.maxWidth);
    return [
      for (final width in widths)
        BoxConstraints(
          minWidth: tight ? width : 0,
          maxWidth: width,
          maxHeight: constraints.maxHeight,
        ),
    ];
  }

  Size _size(BoxConstraints constraints, Iterable<Size> children) =>
      constraints.constrain(
        Size(
          constraints.hasBoundedWidth
              ? constraints.maxWidth
              : children.fold(0, (width, child) => width + child.width),
          children.fold(0, (height, child) => math.max(height, child.height)),
        ),
      );

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final childConstraints = _childConstraints(constraints);
    return _size(constraints, [
      for (final (i, child) in getChildrenAsList().indexed)
        child.getDryLayout(childConstraints[i]),
    ]);
  }

  @override
  void performLayout() {
    final children = getChildrenAsList();
    final childConstraints = _childConstraints(constraints);
    for (final (i, child) in children.indexed) {
      child.layout(childConstraints[i], parentUsesSize: true);
    }
    size = _size(constraints, children.map((child) => child.size));
    final used = children.fold<double>(
      0,
      (width, child) => width + child.size.width,
    );
    final between = children.length < 2
        ? 0.0
        : math.max(0, size.width - used) / (children.length - 1);
    var x = 0.0;
    for (final child in children) {
      (child.parentData! as _TabParentData).offset = Offset(
        x,
        (size.height - child.size.height) / 2,
      );
      x += child.size.width + between;
    }
  }

  @override
  double computeMinIntrinsicWidth(double height) => getChildrenAsList().fold(
    0,
    (width, child) => width + child.getMinIntrinsicWidth(height),
  );

  @override
  double computeMaxIntrinsicWidth(double height) => getChildrenAsList().fold(
    0,
    (width, child) => width + child.getMaxIntrinsicWidth(height),
  );

  double _intrinsicHeight(
    double width,
    double Function(RenderBox child, double width) childHeight,
  ) {
    final (:widths, tight: _) = _tabWidths(_naturalWidths, width);
    return getChildrenAsList().indexed.fold(
      0,
      (height, entry) =>
          math.max(height, childHeight(entry.$2, widths[entry.$1])),
    );
  }

  @override
  double computeMinIntrinsicHeight(double width) => _intrinsicHeight(
    width,
    (child, width) => child.getMinIntrinsicHeight(width),
  );

  @override
  double computeMaxIntrinsicHeight(double width) => _intrinsicHeight(
    width,
    (child, width) => child.getMaxIntrinsicHeight(width),
  );

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) =>
      defaultComputeDistanceToHighestActualBaseline(baseline);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);
}

/// The narrowest a tab is drawn, beyond its touch target.
const double _tabMinWidth = 52;

/// The width of a tab when its name is shown in full.
double _naturalWidth(BuildContext context, HNavItem item) {
  final painter = TextPainter(
    text: TextSpan(
      text: item.label,
      style: HoreliaTextStyles.caption.copyWith(
        fontWeight: FontWeight.w600,
        letterSpacing: -0.1,
      ),
    ),
    textScaler: MediaQuery.textScalerOf(context),
    textDirection: TextDirection.ltr,
    maxLines: 1,
  )..layout();
  final width = math.max(_tabMinWidth, painter.width + 4);
  painter.dispose();
  return width;
}

class _NavTab extends StatelessWidget {
  const _NavTab({
    required this.item,
    required this.active,
    required this.iconOnly,
    required this.onPressed,
  });

  final HNavItem item;
  final bool active;

  /// Only the icon: the names of the bar do not fit.
  final bool iconOnly;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    final color = active ? colors.raspberry : colors.muted;
    if (iconOnly) {
      return Tooltip(
        message: item.label,
        triggerMode: TooltipTriggerMode.longPress,
        excludeFromSemantics: true,
        preferBelow: false,
        decoration: BoxDecoration(
          color: colors.plum,
          borderRadius: HoreliaRadii.thumbRadius,
        ),
        textStyle: HoreliaTextStyles.caption.copyWith(
          color: colors.surface,
          fontWeight: FontWeight.w600,
        ),
        child: HPressable(
          onPressed: onPressed,
          selected: active,
          semanticLabel: item.label,
          builder: (context, states) => Container(
            constraints: const BoxConstraints(
              minWidth: _tabMinWidth,
              minHeight: HoreliaSizes.bottomBar,
            ),
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.all(
                Radius.circular(HoreliaSpacing.s12),
              ),
              boxShadow: states.contains(WidgetState.focused)
                  ? HoreliaShadows.focusRing
                  : null,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: HoreliaSpacing.s4,
              children: [
                Icon(item.icon, size: HoreliaSizes.iconLg, color: color),
                // In place of the bold name: the active tab is not told by
                // its color alone.
                Container(
                  width: HoreliaSpacing.s16,
                  height: HoreliaSizes.strokeProgress,
                  decoration: BoxDecoration(
                    color: active ? colors.raspberry : null,
                    borderRadius: HoreliaRadii.pillRadius,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }
    return HPressable(
      onPressed: onPressed,
      selected: active,
      builder: (context, states) => Container(
        constraints: const BoxConstraints(
          minWidth: _tabMinWidth,
          minHeight: HoreliaSizes.bottomBar,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 2),
        decoration: BoxDecoration(
          borderRadius: const BorderRadius.all(
            Radius.circular(HoreliaSpacing.s12),
          ),
          boxShadow: states.contains(WidgetState.focused)
              ? HoreliaShadows.focusRing
              : null,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: HoreliaSpacing.s4,
          children: [
            Icon(item.icon, size: HoreliaSizes.iconLg, color: color),
            Text(
              item.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: HoreliaTextStyles.caption.copyWith(
                color: color,
                fontWeight: active ? FontWeight.w600 : FontWeight.w500,
                letterSpacing: -0.1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The action bar of DS-05: holds the main button of a flow step, alone or
/// with a summary or a second action on the left. It replaces the navigation
/// bar; the two never appear together.
///
/// It rides above the keyboard: as `Scaffold.bottomNavigationBar` it would
/// stay behind it, and on a screen with a text field the button could not be
/// reached (the iPhone has no key to close a phone pad).
class HActionBar extends StatelessWidget {
  /// Creates the action bar. Wrap children in [Expanded] to share the width.
  const HActionBar({required this.children, super.key});

  /// The content, 16 apart, such as a summary and an `HButton.primary`.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    // Zero where something above already made room for the keyboard, as
    // the body of a Scaffold does.
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    final bottom = HoreliaSpacing.bottomAction(context) + keyboard;
    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(top: BorderSide(color: colors.line)),
        boxShadow: HoreliaShadows.bar,
      ),
      padding: EdgeInsets.fromLTRB(
        HoreliaSpacing.s20,
        HoreliaSpacing.s12,
        HoreliaSpacing.s20,
        bottom,
      ),
      child: Row(spacing: HoreliaSpacing.s16, children: children),
    );
  }
}

/// The top bars of DS-05 used across the app.
///
/// [HTopBar.inner] has the back button and a Montserrat 16 title, with room
/// for a tag or up to two actions on the right. [HTopBar.tab] has only the
/// Playfair 28 title of the tab, with an optional control on the same line.
///
/// A title that does not fit wraps to the next line and the bar grows, never
/// shrinking the text ([HWrapText]). A tab title that leaves no room for its
/// control puts the control on a line of its own, under the title.
class HTopBar extends StatelessWidget implements PreferredSizeWidget {
  /// The bar of an inner screen or flow step.
  const HTopBar.inner({
    required this.title,
    this.onBack,
    this.actions = const [],
    super.key,
  }) : trailing = null,
       _tab = false;

  /// The bar of a tab: Início, Agendamentos, Descobrir, Favoritos, Perfil.
  const HTopBar.tab({required this.title, this.trailing, super.key})
    : onBack = null,
      actions = const [],
      _tab = true;

  /// The title of the screen.
  final String title;

  /// Shows the back button; the label comes from the app's localizations.
  final VoidCallback? onBack;

  /// Up to two actions or a tag, on the right of an inner bar.
  final List<Widget> actions;

  /// A control on the right of a tab title, such as the list or map toggle.
  final Widget? trailing;

  final bool _tab;

  /// The most a bar may grow to with a title that wraps. A `Scaffold`
  /// takes [preferredSize] as that limit; the bar itself is 56 high
  /// ([HoreliaSizes.topBar]) while its title fits one line.
  static const double maxHeight = 4 * HoreliaSizes.topBar;

  @override
  Size get preferredSize => const Size.fromHeight(maxHeight);

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    final bar = _tab ? _tabBar(colors) : _innerBar(context, colors);
    return SafeArea(
      bottom: false,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: HoreliaSizes.topBar),
        child: bar,
      ),
    );
  }

  Widget _tabBar(HoreliaColors colors) => Padding(
    padding: const EdgeInsets.symmetric(
      horizontal: HoreliaSpacing.s20,
      vertical: HoreliaSpacing.s10,
    ),
    // The control goes to the line below when the title leaves no room.
    child: Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: HoreliaSpacing.s12,
      runSpacing: HoreliaSpacing.s4,
      children: [
        Semantics(
          header: true,
          child: HWrapText(
            title,
            style: HoreliaTextStyles.titleLg.copyWith(color: colors.plum),
          ),
        ),
        ?trailing,
      ],
    ),
  );

  Widget _innerBar(BuildContext context, HoreliaColors colors) {
    final endsWithButton = actions.isNotEmpty && actions.last is HIconButton;
    return Padding(
      padding: EdgeInsets.only(
        left: onBack == null ? HoreliaSpacing.s20 : HoreliaSpacing.s8,
        right: actions.isEmpty || endsWithButton
            ? HoreliaSpacing.s8
            : HoreliaSpacing.s20,
      ),
      child: Row(
        spacing: HoreliaSpacing.s4,
        children: [
          if (onBack != null)
            HIconButton(
              icon: HoreliaIcons.back,
              label: MaterialLocalizations.of(context).backButtonTooltip,
              onPressed: onBack,
            ),
          Expanded(
            child: Semantics(
              header: true,
              child: HWrapText(
                title,
                style: HoreliaTextStyles.bodyLg.copyWith(
                  color: colors.plum,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          ...actions,
        ],
      ),
    );
  }
}

/// A title that wraps to the next line when it does not fit, the rule for
/// every title of the app (no text cut with "…").
///
/// It shrinks only when a single word is wider than the whole line, as a
/// long name in a very large font would be, just enough for that word to
/// fit: a word is never broken in two.
class HWrapText extends StatelessWidget {
  /// Creates the title.
  const HWrapText(this.text, {required this.style, super.key});

  /// The text.
  final String text;

  /// Its style.
  final TextStyle style;

  @override
  Widget build(BuildContext context) =>
      _FitLongestWord(child: Text(text, style: style));
}

/// Lays its text out at the width it is given, scaled down only as much as
/// its longest word needs to fit the line.
class _FitLongestWord extends SingleChildRenderObjectWidget {
  const _FitLongestWord({required super.child});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderFitLongestWord(textDirection: Directionality.of(context));

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderFitLongestWord renderObject,
  ) {
    renderObject.textDirection = Directionality.of(context);
  }
}

class _RenderFitLongestWord extends RenderProxyBox {
  _RenderFitLongestWord({required this._textDirection});

  TextDirection get textDirection => _textDirection;
  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsLayout();
  }

  double _scale = 1;

  /// How much the text shrinks so its longest word fits [width].
  double _scaleFor(double width) {
    final child = this.child;
    if (child == null || !width.isFinite) return 1;
    final word = child.getMinIntrinsicWidth(double.infinity);
    return word > width && word > 0 ? width / word : 1;
  }

  @override
  double computeMinIntrinsicWidth(double height) => 0;

  @override
  double computeMinIntrinsicHeight(double width) {
    final scale = _scaleFor(width);
    return (child?.getMinIntrinsicHeight(width / scale) ?? 0) * scale;
  }

  @override
  double computeMaxIntrinsicHeight(double width) {
    final scale = _scaleFor(width);
    return (child?.getMaxIntrinsicHeight(width / scale) ?? 0) * scale;
  }

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) {
    final child = this.child;
    if (child == null) return constraints.smallest;
    final scale = _scaleFor(constraints.maxWidth);
    final size = child.getDryLayout(
      BoxConstraints(maxWidth: constraints.maxWidth / scale),
    );
    return constraints.constrain(size * scale);
  }

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = constraints.smallest;
      return;
    }
    _scale = _scaleFor(constraints.maxWidth);
    child.layout(
      BoxConstraints(maxWidth: constraints.maxWidth / _scale),
      parentUsesSize: true,
    );
    size = constraints.constrain(child.size * _scale);
  }

  /// Where the scaled text starts: at the start of the line.
  Offset get _offset => textDirection == TextDirection.rtl
      ? Offset(size.width - child!.size.width * _scale, 0)
      : Offset.zero;

  Matrix4 get _transform => Matrix4.identity()
    ..translateByDouble(_offset.dx, _offset.dy, 0, 1)
    ..scaleByDouble(_scale, _scale, 1, 1);

  @override
  void paint(PaintingContext context, Offset offset) {
    final child = this.child;
    if (child == null) return;
    if (_scale == 1 && _offset == Offset.zero) {
      layer = null;
      context.paintChild(child, offset);
      return;
    }
    layer = context.pushTransform(
      needsCompositing,
      offset,
      _transform,
      (context, offset) => context.paintChild(child, offset),
      oldLayer: layer is TransformLayer ? layer! as TransformLayer : null,
    );
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    final child = this.child;
    if (child == null) return false;
    return result.addWithPaintTransform(
      transform: _transform,
      position: position,
      hitTest: (result, position) => child.hitTest(result, position: position),
    );
  }

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) {
    transform.multiply(_transform);
  }

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) {
    final distance = child?.getDistanceToActualBaseline(baseline);
    return distance == null ? null : distance * _scale;
  }
}
