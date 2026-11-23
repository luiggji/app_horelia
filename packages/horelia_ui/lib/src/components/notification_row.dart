import 'package:flutter/material.dart';
import 'package:horelia_ui/src/components/button.dart';
import 'package:horelia_ui/src/components/pressable.dart';
import 'package:horelia_ui/src/tokens/horelia_colors.dart';
import 'package:horelia_ui/src/tokens/horelia_sizes.dart';
import 'package:horelia_ui/src/tokens/horelia_spacing.dart';
import 'package:horelia_ui/src/tokens/horelia_text_styles.dart';

/// A notification in a list (DS-04, CLI-51), inside an `HListGroup`: the
/// icon of its kind in a baby pink circle, the title, a sentence and when it
/// came.
///
/// One that was not read yet has the raspberry dot ([unread]); say it in
/// [unreadLabel] too, as color alone tells nothing to a screen reader. When
/// it asks for an answer, the button comes inside ([actionLabel]) and only
/// the button answers the tap; otherwise the whole row opens its subject.
class HNotificationRow extends StatelessWidget {
  /// Creates the row.
  const HNotificationRow({
    required this.icon,
    required this.title,
    required this.message,
    required this.time,
    this.unread = false,
    this.unreadLabel,
    this.onPressed,
    this.actionLabel,
    this.onAction,
    super.key,
  });

  /// The icon of the kind of notification.
  final IconData icon;

  /// The subject, in plum: "Horário confirmado".
  final String title;

  /// One or two sentences.
  final String message;

  /// When it came: "Há 10 min".
  final String time;

  /// Not read yet: shows the dot.
  final bool unread;

  /// What screen readers say before an unread one: "Não lida".
  final String? unreadLabel;

  /// Opens what the notification is about. Ignored with [actionLabel].
  final VoidCallback? onPressed;

  /// The answer it asks for: "Quero a vaga".
  final String? actionLabel;

  /// Called by the button.
  final VoidCallback? onAction;

  static const double _badge = 40;
  static const double _dot = 8;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    final timeText = Text(
      time,
      style: HoreliaTextStyles.caption.copyWith(color: colors.muted),
    );

    Widget row(Set<WidgetState> states) => Stack(
      children: [
        Container(
          color: states.contains(WidgetState.pressed)
              ? colors.ink.withValues(alpha: 0.04)
              : null,
          padding: const EdgeInsets.symmetric(
            horizontal: HoreliaSpacing.s16,
            vertical: HoreliaSpacing.s14,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: HoreliaSpacing.s12,
            children: [
              ExcludeSemantics(
                child: Container(
                  width: _badge,
                  height: _badge,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: colors.babyPink,
                  ),
                  child: Icon(
                    icon,
                    size: HoreliaSizes.iconMd,
                    color: colors.plum,
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  // Room for the dot in the corner.
                  padding: EdgeInsetsDirectional.only(
                    end: unread ? HoreliaSpacing.s16 : 0,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: HoreliaTextStyles.body.copyWith(
                          color: colors.plum,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        message,
                        style: HoreliaTextStyles.body.copyWith(
                          color: colors.ink,
                        ),
                      ),
                      if (actionLabel == null) ...[
                        const SizedBox(height: HoreliaSpacing.s4),
                        timeText,
                      ] else ...[
                        const SizedBox(height: HoreliaSpacing.s6),
                        Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: HoreliaSpacing.s12,
                          children: [
                            HButton.outline(
                              label: actionLabel!,
                              size: HButtonSize.compact,
                              expand: false,
                              onPressed: onAction,
                            ),
                            timeText,
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        if (unread)
          PositionedDirectional(
            end: HoreliaSpacing.s14,
            top: 18,
            child: Semantics(
              label: unreadLabel,
              child: Container(
                width: _dot,
                height: _dot,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: colors.raspberry,
                ),
              ),
            ),
          ),
      ],
    );

    // With a button inside, the button is the only thing that answers, and
    // screen readers reach it on its own.
    if (actionLabel != null) {
      return Semantics(container: true, child: row(const {}));
    }
    if (onPressed == null) return MergeSemantics(child: row(const {}));
    return HPressable(
      onPressed: onPressed,
      builder: (context, states) => row(states),
    );
  }
}
