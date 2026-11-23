import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:horelia_ui/src/components/icon_button.dart';
import 'package:horelia_ui/src/components/pressable.dart';
import 'package:horelia_ui/src/icons/horelia_icons.dart';
import 'package:horelia_ui/src/tokens/horelia_colors.dart';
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

  /// The name under the icon, always shown.
  final String label;
}

/// The navigation bar of DS-05: five tabs, always with icon and name. The
/// active one is raspberry in 600; the others are muted. It stays fixed while
/// the screen scrolls and keeps the system gesture area free below.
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
    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(top: BorderSide(color: colors.line)),
      ),
      padding: EdgeInsets.only(
        left: HoreliaSpacing.s12,
        right: HoreliaSpacing.s12,
        bottom: MediaQuery.paddingOf(context).bottom,
      ),
      child: Semantics(
        container: true,
        explicitChildNodes: true,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Each tab takes the width of its name, as in DS-05: the flex is
            // the natural width, so when the names fit nobody is cut, and
            // when they do not (very large text) all shrink alike.
            for (var i = 0; i < items.length; i++)
              Flexible(
                flex: (_naturalWidth(context, items[i]) * 10).round(),
                child: _NavTab(
                  item: items[i],
                  active: i == currentIndex,
                  onPressed: () => onSelected(i),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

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
  final width = math.max(52, painter.width + 4).toDouble();
  painter.dispose();
  return width;
}

class _NavTab extends StatelessWidget {
  const _NavTab({
    required this.item,
    required this.active,
    required this.onPressed,
  });

  final HNavItem item;
  final bool active;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    final color = active ? colors.raspberry : colors.muted;
    return HPressable(
      onPressed: onPressed,
      selected: active,
      builder: (context, states) => Container(
        constraints: const BoxConstraints(
          minWidth: 52,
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
    final bottom =
        HoreliaSpacing.bottomAction(context, min: HoreliaSpacing.s12) +
        keyboard;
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

  @override
  Size get preferredSize => const Size.fromHeight(HoreliaSizes.topBar);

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
    child: Row(
      spacing: HoreliaSpacing.s12,
      children: [
        Expanded(
          child: Semantics(
            header: true,
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: HoreliaTextStyles.titleLg.copyWith(color: colors.plum),
            ),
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
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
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
