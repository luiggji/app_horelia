import 'package:flutter/material.dart';
import 'package:horelia_ui/src/components/agenda_layout.dart';
import 'package:horelia_ui/src/components/dashed.dart';
import 'package:horelia_ui/src/icons/horelia_icons.dart';
import 'package:horelia_ui/src/tokens/horelia_colors.dart';
import 'package:horelia_ui/src/tokens/horelia_motion.dart';
import 'package:horelia_ui/src/tokens/horelia_radii.dart';
import 'package:horelia_ui/src/tokens/horelia_shadows.dart';
import 'package:horelia_ui/src/tokens/horelia_sizes.dart';
import 'package:horelia_ui/src/tokens/horelia_spacing.dart';
import 'package:horelia_ui/src/tokens/horelia_text_styles.dart';

/// What an [HAgendaEntry] shows (`componentes-agenda.md`, "HAgendaEntry").
enum HAgendaEntryKind {
  /// A booked appointment still to happen: white, with the salon's color.
  booked,

  /// An appointment already attended: off-white, with a taupe edge.
  attended,

  /// An appointment that started and nobody closed: the warning edge.
  unclosed,

  /// The client did not come: as attended, with no edge.
  noShow,

  /// A cancelled appointment: no fill, dashed taupe border.
  cancelled,

  /// The cleaning time after a service: hatch, not tappable.
  buffer,

  /// Time blocked in the agenda: a padlock and "Bloqueado".
  block,

  /// A time off of spec 004 ("Folga", "Férias", "Ausência"): hatch with the
  /// label.
  timeOff,

  /// Busy in another salon: no detail at all, not tappable.
  busyElsewhere,
}

/// The answer to "Você vem?" shown in the corner of an appointment.
enum HAgendaAttendance {
  /// Not asked: no icon.
  none,

  /// She confirmed: a check in a circle, in success.
  confirmed,

  /// No answer yet: an hourglass, in warning.
  noAnswer,
}

/// A mark inside an entry or in the detail: what the salon has to decide
/// ([attention]) or what happened (neutral).
@immutable
class HAgendaMark {
  /// Creates a mark.
  const HAgendaMark(this.label, {this.attention = false});

  /// The text, such as "Sem fechar".
  final String label;

  /// Amber when the salon has to decide something; neutral otherwise.
  final bool attention;

  @override
  bool operator ==(Object other) =>
      other is HAgendaMark &&
      other.label == label &&
      other.attention == attention;

  @override
  int get hashCode => Object.hash(label, attention);
}

/// One piece of the salon agenda (`componentes-agenda.md`).
///
/// On the timeline the parent gives it the height of its time; in the phone
/// list it takes at least [HAgendaScale.listEntryMinHeight]. The name and
/// the detail wrap and are never cut with an ellipsis: when they do not fit
/// the height, whole lines leave from the bottom (the marks, then the
/// detail), and the name always stays ([HFitColumn]). What was left out is
/// still in [semanticLabel] and in the detail.
class HAgendaEntry extends StatelessWidget {
  /// Creates an entry.
  const HAgendaEntry({
    required this.kind,
    required this.title,
    required this.semanticLabel,
    this.detail,
    this.marks = const [],
    this.attendance = HAgendaAttendance.none,
    this.salonColor,
    this.selected = false,
    this.onPressed,
    this.focusNode,
    this.inList = false,
    super.key,
  });

  /// What the piece is.
  final HAgendaEntryKind kind;

  /// The first line: the client's name, "Bloqueado", "Limpeza", "Ocupado" or
  /// the time off label.
  final String title;

  /// The second line: "15:00 · Escova modelada", the note of a block, or
  /// "11:00 · em outro lugar".
  final String? detail;

  /// The marks, in the order they are read.
  final List<HAgendaMark> marks;

  /// The answer to "Você vem?".
  final HAgendaAttendance attendance;

  /// The salon's color: only the edge of a booked appointment (DS-02,
  /// option B). Raspberry stands in when the salon has none.
  final Color? salonColor;

  /// The detail of this appointment is open: raspberry border and the
  /// action shadow, on every piece of the same appointment.
  final bool selected;

  /// Opens the detail. Null for pieces that cannot be tapped (cleaning,
  /// busy elsewhere).
  final VoidCallback? onPressed;

  /// The focus of the piece, so the agenda can give it back when the panel
  /// closes.
  final FocusNode? focusNode;

  /// In the phone list: at least 56 high and as tall as the text needs.
  final bool inList;

  /// The whole piece as read by screen readers: "15:00 a 15:45, Maria
  /// Souza, escova modelada com Ana Paula, presença confirmada".
  final String semanticLabel;

  bool get _appointment => switch (kind) {
    HAgendaEntryKind.booked ||
    HAgendaEntryKind.attended ||
    HAgendaEntryKind.unclosed ||
    HAgendaEntryKind.noShow ||
    HAgendaEntryKind.cancelled => true,
    _ => false,
  };

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    final piece = switch (kind) {
      HAgendaEntryKind.buffer => _buffer(colors),
      HAgendaEntryKind.timeOff => _timeOff(colors),
      _ => _box(context, colors),
    };
    final constrained = inList
        ? ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: HAgendaScale.listEntryMinHeight,
            ),
            child: piece,
          )
        : piece;
    final tappable = onPressed != null;
    return Semantics(
      container: true,
      button: tappable,
      selected: _appointment ? selected : null,
      label: semanticLabel,
      onTap: onPressed,
      excludeSemantics: true,
      child: tappable
          ? _Tappable(
              focusNode: focusNode,
              onPressed: onPressed!,
              radius: HoreliaRadii.thumbRadius,
              child: constrained,
            )
          : constrained,
    );
  }

  Widget _buffer(HoreliaColors colors) => HAgendaHatch(
    borderRadius: const BorderRadius.all(Radius.circular(8)),
    child: Align(
      alignment: AlignmentDirectional.topStart,
      child: Container(
        margin: const EdgeInsetsDirectional.only(start: HoreliaSpacing.s6),
        padding: const EdgeInsets.symmetric(horizontal: HoreliaSpacing.s4),
        color: colors.surface,
        child: Text(
          title,
          style: HoreliaTextStyles.caption.copyWith(color: colors.muted),
        ),
      ),
    ),
  );

  Widget _timeOff(HoreliaColors colors) => HAgendaHatch(
    borderRadius: HoreliaRadii.thumbRadius,
    child: Padding(
      padding: const EdgeInsets.all(HoreliaSpacing.s8),
      child: HFitColumn(
        spacing: HoreliaSpacing.s4,
        children: [
          Align(
            alignment: AlignmentDirectional.topStart,
            child: _MarkPill(label: title, attention: false, colors: colors),
          ),
          if (detail != null)
            Text(
              detail!,
              style: HoreliaTextStyles.caption.copyWith(color: colors.ink),
            ),
        ],
      ),
    ),
  );

  Widget _box(BuildContext context, HoreliaColors colors) {
    final edge = switch (kind) {
      HAgendaEntryKind.booked => salonColor ?? colors.raspberry,
      HAgendaEntryKind.attended => colors.taupe,
      HAgendaEntryKind.unclosed => colors.warning,
      _ => null,
    };
    final background = switch (kind) {
      HAgendaEntryKind.booked || HAgendaEntryKind.unclosed => colors.white,
      HAgendaEntryKind.attended ||
      HAgendaEntryKind.noShow ||
      HAgendaEntryKind.busyElsewhere => colors.offWhite,
      HAgendaEntryKind.block => colors.line,
      _ => null,
    };
    final dashed =
        kind == HAgendaEntryKind.cancelled ||
        kind == HAgendaEntryKind.busyElsewhere;
    final titleStyle = switch (kind) {
      HAgendaEntryKind.booked ||
      HAgendaEntryKind.unclosed => HoreliaTextStyles.body.copyWith(
        color: colors.ink,
        fontWeight: FontWeight.w600,
      ),
      HAgendaEntryKind.cancelled => HoreliaTextStyles.body.copyWith(
        color: colors.muted,
        fontWeight: FontWeight.w500,
      ),
      _ => HoreliaTextStyles.body.copyWith(
        color: colors.plum,
        fontWeight: kind == HAgendaEntryKind.block
            ? FontWeight.w600
            : FontWeight.w500,
      ),
    };
    final detailStyle = HoreliaTextStyles.caption.copyWith(
      color: kind == HAgendaEntryKind.block ? colors.ink : colors.muted,
    );

    Widget content = LayoutBuilder(
      builder: (context, constraints) {
        final short =
            !inList &&
            constraints.maxHeight.isFinite &&
            constraints.maxHeight <
                HAgendaScale.shortEntryHeight - 2 * HoreliaSpacing.s8;
        final marksRow = marks.isEmpty
            ? null
            : Wrap(
                spacing: HoreliaSpacing.s4,
                runSpacing: HoreliaSpacing.s4,
                children: [
                  for (final mark in marks)
                    _MarkPill(
                      label: mark.label,
                      attention: mark.attention,
                      colors: colors,
                    ),
                ],
              );
        final detailText = detail == null
            ? null
            : Text(detail!, style: detailStyle);
        return HFitColumn(
          spacing: HoreliaSpacing.s2,
          children: [
            _TitleLine(
              title: title,
              style: titleStyle,
              leading: kind == HAgendaEntryKind.block
                  ? HoreliaIcons.locked
                  : null,
              trailing: _attendanceIcon(colors),
            ),
            // A short piece with a mark shows the mark in place of the
            // second line; otherwise the detail comes first.
            if (short && marksRow != null) ...[
              Padding(
                padding: const EdgeInsets.only(top: HoreliaSpacing.s2),
                child: marksRow,
              ),
              ?detailText,
            ] else ...[
              ?detailText,
              if (marksRow != null)
                Padding(
                  padding: const EdgeInsets.only(top: HoreliaSpacing.s4),
                  child: marksRow,
                ),
            ],
          ],
        );
      },
    );

    content = Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
        edge == null ? HoreliaSpacing.s12 : HoreliaSpacing.s10 + 4,
        HoreliaSpacing.s8,
        HoreliaSpacing.s8,
        HoreliaSpacing.s8,
      ),
      child: content,
    );

    if (edge != null) {
      // The edge follows the height of the piece, fixed (timeline) or as
      // tall as the text (list).
      content = Stack(
        fit: StackFit.passthrough,
        children: [
          content,
          PositionedDirectional(
            start: 0,
            top: 0,
            bottom: 0,
            width: 4,
            child: ColoredBox(color: edge),
          ),
        ],
      );
    }

    final borderColor = selected ? colors.raspberry : colors.line;
    final borderWidth = selected
        ? HoreliaSizes.strokeEmphasis
        : HoreliaSizes.strokeHairline;
    if (dashed && !selected) {
      return DecoratedBox(
        decoration: BoxDecoration(
          color: background,
          borderRadius: HoreliaRadii.thumbRadius,
        ),
        child: HDashedBox(
          color: colors.taupe,
          strokeWidth: HoreliaSizes.strokeHairline,
          borderRadius: HoreliaRadii.thumbRadius,
          child: content,
        ),
      );
    }
    return AnimatedContainer(
      duration: HoreliaMotion.of(context, HoreliaMotion.stateChange),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: background,
        borderRadius: HoreliaRadii.thumbRadius,
        border: kind == HAgendaEntryKind.block && !selected
            ? null
            : Border.all(color: borderColor, width: borderWidth),
        boxShadow: selected ? HoreliaShadows.action : null,
      ),
      child: content,
    );
  }

  Widget? _attendanceIcon(HoreliaColors colors) {
    if (kind == HAgendaEntryKind.attended) {
      return Icon(
        HoreliaIcons.selected,
        size: HoreliaSizes.iconSm,
        color: colors.muted,
      );
    }
    if (kind != HAgendaEntryKind.booked && kind != HAgendaEntryKind.unclosed) {
      return null;
    }
    return switch (attendance) {
      HAgendaAttendance.none => null,
      HAgendaAttendance.confirmed => Icon(
        HoreliaIcons.success,
        size: HoreliaSizes.iconSm,
        color: colors.success,
      ),
      HAgendaAttendance.noAnswer => Icon(
        HoreliaIcons.waitlist,
        size: HoreliaSizes.iconSm,
        color: colors.warning,
      ),
    };
  }
}

/// The name, wrapping, with an optional icon before it (the padlock of a
/// block) and after it (presence).
class _TitleLine extends StatelessWidget {
  const _TitleLine({
    required this.title,
    required this.style,
    this.leading,
    this.trailing,
  });

  final String title;
  final TextStyle style;
  final IconData? leading;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    final iconTop = HoreliaSpacing.onFirstLine(HoreliaSizes.iconSm, style);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: HoreliaSpacing.s6,
      children: [
        if (leading != null)
          Padding(
            padding: EdgeInsets.only(top: iconTop),
            child: Icon(leading, size: HoreliaSizes.iconSm, color: colors.plum),
          ),
        Expanded(child: Text(title, style: style)),
        if (trailing != null)
          Padding(
            padding: EdgeInsets.only(top: iconTop),
            child: trailing,
          ),
      ],
    );
  }
}

/// A mark of 20 inside a piece: amber when the salon decides, neutral
/// otherwise. The text wraps; it is never cut.
class _MarkPill extends StatelessWidget {
  const _MarkPill({
    required this.label,
    required this.attention,
    required this.colors,
  });

  final String label;
  final bool attention;
  final HoreliaColors colors;

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minHeight: 20),
    padding: const EdgeInsets.symmetric(
      horizontal: HoreliaSpacing.s8,
      vertical: HoreliaSpacing.s2,
    ),
    decoration: BoxDecoration(
      color: attention ? colors.warningBg : colors.line,
      borderRadius: const BorderRadius.all(Radius.circular(10)),
    ),
    child: Text(
      label,
      style: HoreliaTextStyles.caption.copyWith(
        color: attention ? colors.warning : colors.plum,
        fontWeight: FontWeight.w600,
      ),
    ),
  );
}

/// The tap and the keyboard focus of a piece: Enter or Space opens it, and
/// the focus ring shows around it.
class _Tappable extends StatefulWidget {
  const _Tappable({
    required this.onPressed,
    required this.child,
    required this.radius,
    this.focusNode,
  });

  final VoidCallback onPressed;
  final Widget child;
  final BorderRadius radius;
  final FocusNode? focusNode;

  @override
  State<_Tappable> createState() => _TappableState();
}

class _TappableState extends State<_Tappable> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) => FocusableActionDetector(
    focusNode: widget.focusNode,
    mouseCursor: SystemMouseCursors.click,
    onShowFocusHighlight: (value) => setState(() => _focused = value),
    actions: {
      ActivateIntent: CallbackAction<ActivateIntent>(
        onInvoke: (_) {
          widget.onPressed();
          return null;
        },
      ),
    },
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.onPressed,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: widget.radius,
          boxShadow: _focused ? HoreliaShadows.focusRing : null,
        ),
        child: widget.child,
      ),
    ),
  );
}
