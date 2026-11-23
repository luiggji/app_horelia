import 'package:flutter/material.dart';
import 'package:horelia_ui/src/components/icon_button.dart';
import 'package:horelia_ui/src/icons/horelia_icons.dart';
import 'package:horelia_ui/src/tokens/horelia_colors.dart';
import 'package:horelia_ui/src/tokens/horelia_motion.dart';
import 'package:horelia_ui/src/tokens/horelia_radii.dart';
import 'package:horelia_ui/src/tokens/horelia_shadows.dart';
import 'package:horelia_ui/src/tokens/horelia_spacing.dart';
import 'package:horelia_ui/src/tokens/horelia_text_styles.dart';

/// The bottom sheet of DS-05: to decide something without leaving the screen
/// (filters, reminder, cancel). Corners of 28 on top, a handle, a Playfair 22
/// title, a short text and the actions. The screen behind darkens (ink 46%);
/// it closes by tapping outside or pulling down.
class HBottomSheet extends StatelessWidget {
  /// Creates the sheet content. Open it with [HBottomSheet.show].
  const HBottomSheet({
    this.title,
    this.message,
    this.children = const [],
    super.key,
  });

  /// The question or subject, such as "Cancelar este horário?".
  final String? title;

  /// A short text under the title.
  final String? message;

  /// The rest: notices, choices and the buttons, with their own spacing.
  final List<Widget> children;

  /// Opens a sheet over the current screen and returns the value it was
  /// closed with. Inside a tab, [useRootNavigator] makes it cover the bottom
  /// bar too.
  ///
  /// [builder] builds a content of its own instead of [title], [message]
  /// and [children], for a sheet that changes while it is open: an
  /// [HBottomSheet] that follows a view model.
  static Future<T?> show<T>(
    BuildContext context, {
    String? title,
    String? message,
    List<Widget> children = const [],
    WidgetBuilder? builder,
    bool isDismissible = true,
    bool useRootNavigator = false,
  }) {
    final colors = HoreliaColors.of(context);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      isDismissible: isDismissible,
      enableDrag: isDismissible,
      useRootNavigator: useRootNavigator,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      elevation: 0,
      barrierColor: colors.scrim,
      sheetAnimationStyle: reduceMotion
          ? AnimationStyle.noAnimation
          : const AnimationStyle(
              duration: HoreliaMotion.sheet,
              reverseDuration: HoreliaMotion.sheet,
            ),
      builder:
          builder ??
          (context) =>
              HBottomSheet(title: title, message: message, children: children),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    final media = MediaQuery.of(context);
    final bottom = HoreliaSpacing.bottomAction(context);
    return Padding(
      padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
      child: Semantics(
        scopesRoute: true,
        namesRoute: title != null,
        label: title,
        explicitChildNodes: true,
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: HoreliaRadii.sheetRadius,
            boxShadow: HoreliaShadows.sheet,
          ),
          padding: EdgeInsets.fromLTRB(
            HoreliaSpacing.s24,
            0,
            HoreliaSpacing.s24,
            bottom,
          ),
          child: SingleChildScrollView(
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
                if (title != null) ...[
                  const SizedBox(height: 22),
                  Semantics(
                    header: true,
                    child: Text(
                      title!,
                      style: HoreliaTextStyles.titleMd.copyWith(
                        color: colors.plum,
                      ),
                    ),
                  ),
                ],
                if (message != null) ...[
                  const SizedBox(height: HoreliaSpacing.s8),
                  Text(
                    message!,
                    style: HoreliaTextStyles.bodyLg.copyWith(color: colors.ink),
                  ),
                ],
                ...children,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A bottom sheet that holds a small form, such as the filters of Descobrir
/// (CLI-13): the title with a button to close, the content, which scrolls,
/// and [footer] fixed at the bottom with the action that applies it.
class HPanelSheet extends StatelessWidget {
  /// Creates the sheet content.
  const HPanelSheet({
    required this.title,
    required this.closeLabel,
    required this.onClose,
    required this.child,
    this.footer,
    super.key,
  });

  /// The subject: "Filtros".
  final String title;

  /// What the close button does, for screen readers: "Fechar filtros".
  final String closeLabel;

  /// Called by the close button.
  final VoidCallback onClose;

  /// The form.
  final Widget child;

  /// The actions, fixed under the form.
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    final media = MediaQuery.of(context);
    final bottom = HoreliaSpacing.bottomAction(context);
    return Padding(
      padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
      child: Semantics(
        scopesRoute: true,
        namesRoute: true,
        label: title,
        explicitChildNodes: true,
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
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(
                  HoreliaSpacing.s24,
                  HoreliaSpacing.s4,
                  HoreliaSpacing.s10,
                  0,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Semantics(
                        header: true,
                        child: Text(
                          title,
                          style: HoreliaTextStyles.headline.copyWith(
                            color: colors.plum,
                          ),
                        ),
                      ),
                    ),
                    HIconButton(
                      icon: HoreliaIcons.close,
                      label: closeLabel,
                      onPressed: onClose,
                    ),
                  ],
                ),
              ),
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(
                    HoreliaSpacing.s24,
                    HoreliaSpacing.s8,
                    HoreliaSpacing.s24,
                    HoreliaSpacing.s8,
                  ),
                  child: child,
                ),
              ),
              if (footer != null)
                Container(
                  decoration: BoxDecoration(
                    border: Border(top: BorderSide(color: colors.line)),
                  ),
                  padding: EdgeInsetsDirectional.fromSTEB(
                    HoreliaSpacing.s12,
                    HoreliaSpacing.s12,
                    HoreliaSpacing.s24,
                    bottom,
                  ),
                  child: footer,
                )
              else
                SizedBox(height: bottom),
            ],
          ),
        ),
      ),
    );
  }
}
