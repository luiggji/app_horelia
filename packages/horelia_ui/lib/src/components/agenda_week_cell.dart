import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:horelia_ui/src/components/agenda_layout.dart';
import 'package:horelia_ui/src/icons/horelia_icons.dart';
import 'package:horelia_ui/src/tokens/horelia_colors.dart';
import 'package:horelia_ui/src/tokens/horelia_shadows.dart';
import 'package:horelia_ui/src/tokens/horelia_sizes.dart';
import 'package:horelia_ui/src/tokens/horelia_spacing.dart';
import 'package:horelia_ui/src/tokens/horelia_text_styles.dart';

/// The kind of a line of an [HAgendaWeekCell].
enum HAgendaWeekLineKind {
  /// An appointment to come: the dot in the salon's color.
  booked,

  /// An appointment in the past: the dot in taupe.
  past,

  /// Busy in another salon: the dot in taupe and "Ocupado".
  busy,

  /// An appointment nobody closed: the warning icon in place of the dot.
  unclosed,
}

/// One line of a week cell: "09:00 Fernanda L.".
@immutable
class HAgendaWeekLine {
  /// Creates a line.
  const HAgendaWeekLine({
    required this.time,
    required this.name,
    this.kind = HAgendaWeekLineKind.booked,
  });

  /// The start, as "09:00".
  final String time;

  /// The client in the short form ("Fernanda L."), or "Ocupado".
  final String name;

  /// What the line is.
  final HAgendaWeekLineKind kind;
}

/// The day of a week cell.
enum HAgendaWeekCellVariant {
  /// A working day.
  work,

  /// A day already gone: text in muted.
  past,

  /// The salon is closed, or the professional is off: hatch with a label.
  closed,
}

/// A professional on a day of the week (`componentes-agenda.md`,
/// "HAgendaWeekCell").
///
/// Lists up to [HAgendaScale.weekCellMaxLines] appointments and "+N
/// horários" for the rest, with the occupation at the bottom. The name keeps
/// the short form whole and wraps when it must; when the wrapped lines do
/// not fit the cell, the cell lists fewer and "+N horários" counts the ones
/// left out. The whole cell is one button that opens the day.
class HAgendaWeekCell extends StatefulWidget {
  /// Creates a cell.
  const HAgendaWeekCell({
    required this.semanticLabel,
    this.variant = HAgendaWeekCellVariant.work,
    this.lines = const [],
    this.moreLabel,
    this.occupancy,
    this.occupancyLabel,
    this.closedLabel,
    this.salonColor,
    this.onPressed,
    this.focusNode,
    super.key,
  });

  /// The day.
  final HAgendaWeekCellVariant variant;

  /// Every appointment of the day, in order; the cell decides how many fit.
  final List<HAgendaWeekLine> lines;

  /// The text for the appointments left out, as "+2 horários".
  final String Function(int count)? moreLabel;

  /// How much of the working time is booked, from 0 to 1.
  final double? occupancy;

  /// The occupation in words: "6 de 9 h ocupadas".
  final String? occupancyLabel;

  /// "Fechado" or "Folga", for [HAgendaWeekCellVariant.closed].
  final String? closedLabel;

  /// The salon's color, for the dot of an appointment to come.
  final Color? salonColor;

  /// Opens the day of this professional.
  final VoidCallback? onPressed;

  /// The focus of the cell.
  final FocusNode? focusNode;

  /// The cell as read by screen readers: "Bianca, sáb, 28, 2 horários, 3 de
  /// 9 h ocupadas. Abrir o dia".
  final String semanticLabel;

  /// How many of [lines] show in a cell of [width] by [height] at the text
  /// scale of [scaler], keeping room for the "+N" line and the occupation.
  /// Public so the agenda and the tests can tell what the cell left out.
  static int visibleLines({
    required List<HAgendaWeekLine> lines,
    required double width,
    required double height,
    required TextScaler scaler,
    required TextDirection direction,
    String? occupancyLabel,
    String Function(int count)? moreLabel,
  }) {
    if (lines.isEmpty) return 0;
    final inner = width - 2 * _padding;
    final textWidth = math.max(1, inner - _markerWidth);
    double measure(String text, TextStyle style, double maxWidth) {
      final painter = TextPainter(
        text: TextSpan(text: text, style: style),
        textDirection: direction,
        textScaler: scaler,
      )..layout(maxWidth: maxWidth);
      final height = painter.height;
      painter.dispose();
      return height;
    }

    final footer =
        (occupancyLabel == null
            ? 0
            : measure(occupancyLabel, HoreliaTextStyles.caption, inner)) +
        _barGap +
        _barHeight +
        _barGap;
    final moreHeight = measure(
      moreLabel?.call(lines.length) ?? '+0',
      HoreliaTextStyles.caption,
      inner,
    );
    var available = height - 2 * _padding - footer;
    var shown = 0;
    final cap = math.min(lines.length, HAgendaScale.weekCellMaxLines);
    for (var i = 0; i < cap; i++) {
      final line = lines[i];
      final lineHeight = measure(
        '${line.time} ${line.name}',
        HoreliaTextStyles.caption,
        textWidth.toDouble(),
      );
      final leftAfter = lines.length - (i + 1);
      final needMore = leftAfter > 0 ? moreHeight + _lineGap : 0;
      if (lineHeight + needMore > available + 0.01) break;
      available -= lineHeight + _lineGap;
      shown++;
    }
    return shown;
  }

  static const double _padding = HoreliaSpacing.s8;
  static const double _markerWidth = 14;
  static const double _lineGap = HoreliaSpacing.s4;
  static const double _barHeight = 4;
  static const double _barGap = HoreliaSpacing.s6;

  @override
  State<HAgendaWeekCell> createState() => _HAgendaWeekCellState();
}

class _HAgendaWeekCellState extends State<HAgendaWeekCell> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    Widget content;
    if (widget.variant == HAgendaWeekCellVariant.closed) {
      content = HAgendaHatch(
        child: Center(
          child: widget.closedLabel == null
              ? null
              : Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: HoreliaSpacing.s10,
                    vertical: HoreliaSpacing.s2,
                  ),
                  decoration: BoxDecoration(
                    color: colors.line,
                    borderRadius: const BorderRadius.all(Radius.circular(12)),
                  ),
                  child: Text(
                    widget.closedLabel!,
                    textAlign: TextAlign.center,
                    style: HoreliaTextStyles.caption.copyWith(
                      color: colors.plum,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
        ),
      );
    } else {
      content = LayoutBuilder(
        builder: (context, constraints) => _lines(context, colors, constraints),
      );
    }
    content = DecoratedBox(
      decoration: BoxDecoration(color: colors.surface),
      child: content,
    );
    if (_focused) {
      content = DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          border: Border.all(
            color: colors.raspberry,
            width: HoreliaSizes.strokeRing,
          ),
        ),
        child: content,
      );
    }
    if (_focused) {
      // The ring goes inwards: the grid clips the cell (prancha da semana).
      content = Stack(
        fit: StackFit.passthrough,
        children: [
          content,
          Positioned.fill(
            child: IgnorePointer(
              child: Padding(
                padding: const EdgeInsets.all(HoreliaSizes.strokeRing),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: HoreliaShadows.focusRing.first.color,
                      width: HoreliaSpacing.s4,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    }
    final onPressed = widget.onPressed;
    return Semantics(
      container: true,
      button: onPressed != null,
      label: widget.semanticLabel,
      onTap: onPressed,
      excludeSemantics: true,
      child: onPressed == null
          ? content
          : FocusableActionDetector(
              focusNode: widget.focusNode,
              mouseCursor: SystemMouseCursors.click,
              onShowFocusHighlight: (value) => setState(() => _focused = value),
              actions: {
                ActivateIntent: CallbackAction<ActivateIntent>(
                  onInvoke: (_) {
                    onPressed();
                    return null;
                  },
                ),
              },
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onPressed,
                child: content,
              ),
            ),
    );
  }

  Widget _lines(
    BuildContext context,
    HoreliaColors colors,
    BoxConstraints constraints,
  ) {
    final past = widget.variant == HAgendaWeekCellVariant.past;
    final shown = constraints.maxHeight.isFinite
        ? HAgendaWeekCell.visibleLines(
            lines: widget.lines,
            width: constraints.maxWidth,
            height: constraints.maxHeight,
            scaler: MediaQuery.textScalerOf(context),
            direction: Directionality.of(context),
            occupancyLabel: widget.occupancyLabel,
            moreLabel: widget.moreLabel,
          )
        : math.min(widget.lines.length, HAgendaScale.weekCellMaxLines);
    final more = widget.lines.length - shown;
    final textColor = past ? colors.muted : colors.ink;
    return Padding(
      padding: const EdgeInsets.all(HAgendaWeekCell._padding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: HFitColumn(
              spacing: HAgendaWeekCell._lineGap,
              keepFirst: false,
              children: [
                for (final line in widget.lines.take(shown))
                  _line(line, colors, textColor, past),
                if (more > 0 && widget.moreLabel != null)
                  Text(
                    widget.moreLabel!(more),
                    style: HoreliaTextStyles.caption.copyWith(
                      color: colors.raspberry,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
              ],
            ),
          ),
          if (widget.occupancy != null) ...[
            ClipRRect(
              borderRadius: const BorderRadius.all(Radius.circular(2)),
              child: SizedBox(
                height: HAgendaWeekCell._barHeight,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ColoredBox(color: colors.line),
                    FractionallySizedBox(
                      alignment: AlignmentDirectional.centerStart,
                      widthFactor: widget.occupancy!.clamp(0, 1),
                      child: ColoredBox(
                        color: past ? colors.taupe : colors.plum,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: HAgendaWeekCell._barGap),
          ],
          if (widget.occupancyLabel != null)
            Text(
              widget.occupancyLabel!,
              style: HoreliaTextStyles.caption.copyWith(color: colors.muted),
            ),
        ],
      ),
    );
  }

  Widget _line(
    HAgendaWeekLine line,
    HoreliaColors colors,
    Color textColor,
    bool past,
  ) {
    final style = HoreliaTextStyles.caption;
    final marker = switch (line.kind) {
      HAgendaWeekLineKind.unclosed => Icon(
        HoreliaIcons.warning,
        size: 12,
        color: colors.warning,
      ),
      _ => Container(
        width: 6,
        height: 6,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color:
              past ||
                  line.kind == HAgendaWeekLineKind.past ||
                  line.kind == HAgendaWeekLineKind.busy
              ? colors.taupe
              : widget.salonColor ?? colors.plum,
        ),
      ),
    };
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: HAgendaWeekCell._markerWidth,
          height: style.fontSize! * style.height!,
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: marker,
          ),
        ),
        Expanded(
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: line.time,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: past ? colors.muted : colors.plum,
                  ),
                ),
                const TextSpan(text: ' '),
                // The short name is kept in one piece: first name and the
                // initial never part.
                TextSpan(text: line.name.replaceAll(' ', ' ')),
              ],
            ),
            style: style.copyWith(color: textColor),
          ),
        ),
      ],
    );
  }
}

/// The header of a day in the week grid: "SEX" over the number, today with a
/// ring of 1.5 in plum, as the calendar of CLI-31.
class HAgendaDayHeader extends StatelessWidget {
  /// Creates the header.
  const HAgendaDayHeader({
    required this.weekday,
    required this.day,
    required this.semanticLabel,
    this.today = false,
    super.key,
  });

  /// "SEX", in upper case.
  final String weekday;

  /// "27".
  final String day;

  /// Whether the day is today.
  final bool today;

  /// "Sexta, 27 de novembro, hoje".
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    final number = Text(
      day,
      style: HoreliaTextStyles.label.copyWith(color: colors.ink),
    );
    return Semantics(
      header: true,
      label: semanticLabel,
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: HoreliaSpacing.s8,
        children: [
          Text(
            weekday,
            style: HoreliaTextStyles.overline.copyWith(color: colors.muted),
          ),
          if (today)
            Container(
              constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
              alignment: Alignment.center,
              padding: const EdgeInsets.all(HoreliaSpacing.s2),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: colors.plum,
                  width: HoreliaSizes.strokeEmphasis,
                ),
              ),
              child: number,
            )
          else
            number,
        ],
      ),
    );
  }
}
