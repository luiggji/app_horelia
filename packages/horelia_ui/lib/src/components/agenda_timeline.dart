import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:horelia_ui/src/components/agenda_layout.dart';
import 'package:horelia_ui/src/components/loaders.dart';
import 'package:horelia_ui/src/tokens/horelia_colors.dart';
import 'package:horelia_ui/src/tokens/horelia_radii.dart';
import 'package:horelia_ui/src/tokens/horelia_sizes.dart';
import 'package:horelia_ui/src/tokens/horelia_spacing.dart';
import 'package:horelia_ui/src/tokens/horelia_text_styles.dart';

/// A piece placed on the [HAgendaTimeline]: its time, in minutes from the
/// start of the salon's day, and the widget (usually an `HAgendaEntry`).
@immutable
class HAgendaSlot {
  /// Creates a placed piece.
  const HAgendaSlot({
    required this.startMinute,
    required this.endMinute,
    required this.child,
  });

  /// Minutes from midnight, in the salon's time zone.
  final int startMinute;

  /// Minutes from midnight; after [startMinute].
  final int endMinute;

  /// The piece.
  final Widget child;
}

/// A professional's column on the [HAgendaTimeline].
@immutable
class HAgendaColumn {
  /// Creates a column.
  const HAgendaColumn({
    required this.name,
    this.caption,
    this.photo,
    this.initials,
    this.ringColor,
    this.dayOffLabel,
    this.slots = const [],
  });

  /// The professional's name.
  final String name;

  /// "5 horários" or "Folga hoje".
  final String? caption;

  /// The photo, when she has one.
  final ImageProvider? photo;

  /// The initials, when there is no photo.
  final String? initials;

  /// The salon's color, for the ring of the photo.
  final Color? ringColor;

  /// "Folga · dia todo": the whole column gets the hatch and this label.
  final String? dayOffLabel;

  /// The pieces of the day.
  final List<HAgendaSlot> slots;
}

/// The day of the salon agenda, one column per professional
/// (`componentes-agenda.md`, "HAgendaTimeline").
///
/// The gutter shows the hours; the hour lines are solid and the half hours
/// dashed. Each piece takes the height of its time on the [hourHeight]
/// scale, less [HAgendaScale.entryGap]. The headers stay on top while the
/// day scrolls; with many professionals the columns scroll sideways. Below
/// [HAgendaScale.wideBreakpoint] the app shows the phone list instead.
class HAgendaTimeline extends StatefulWidget {
  /// Creates the timeline.
  const HAgendaTimeline({
    required this.columns,
    required this.hourLabel,
    this.startMinute = 9 * 60,
    this.endMinute = 18 * 60,
    this.hourHeight = HAgendaScale.hourHeightPointer,
    this.nowMinute,
    this.nowLabel,
    this.nowSemanticLabel,
    this.controller,
    super.key,
  });

  /// The professionals, in order.
  final List<HAgendaColumn> columns;

  /// The first minute shown (09:00 by default, from the salon's hours).
  final int startMinute;

  /// The last minute shown.
  final int endMinute;

  /// The height of an hour: [HAgendaScale.hourHeightPointer] with a mouse,
  /// [HAgendaScale.hourHeightTouch] with touch.
  final double hourHeight;

  /// The hour in the gutter, as "09:00", for each full hour.
  final String Function(int hour) hourLabel;

  /// Now, in minutes from midnight, when today is shown.
  final int? nowMinute;

  /// Now, as "14:20".
  final String? nowLabel;

  /// Now, as read by screen readers: "Agora, 14:20".
  final String? nowSemanticLabel;

  /// The vertical scroll, so the agenda can bring a time into view.
  final ScrollController? controller;

  @override
  State<HAgendaTimeline> createState() => _HAgendaTimelineState();
}

class _HAgendaTimelineState extends State<HAgendaTimeline> {
  final ScrollController _horizontal = ScrollController();

  @override
  void dispose() {
    _horizontal.dispose();
    super.dispose();
  }

  List<HAgendaColumn> get columns => widget.columns;
  int get startMinute => widget.startMinute;
  int get endMinute => widget.endMinute;
  double get hourHeight => widget.hourHeight;
  int? get nowMinute => widget.nowMinute;
  String? get nowLabel => widget.nowLabel;

  double _y(int minute) => (minute - startMinute) * hourHeight / 60;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    final height = _y(endMinute) + HoreliaSpacing.s8;
    return LayoutBuilder(
      builder: (context, constraints) {
        final available = constraints.maxWidth - HAgendaScale.gutterWidth;
        final columnWidth = columns.isEmpty
            ? available
            : math.max(HAgendaScale.minColumnWidth, available / columns.length);
        final gridWidth = columnWidth * math.max(columns.length, 1);
        final scrollsSideways = gridWidth > available + 0.5;

        Widget headers = Row(
          children: [
            for (final column in columns)
              SizedBox(
                width: columnWidth,
                child: _ColumnHeader(column: column),
              ),
          ],
        );
        Widget body = SizedBox(
          height: height,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _GridPainter(
                    startMinute: startMinute,
                    endMinute: endMinute,
                    hourHeight: hourHeight,
                    columnWidth: columnWidth,
                    columns: columns.length,
                    line: colors.line,
                  ),
                ),
              ),
              for (final (index, column) in columns.indexed) ...[
                if (column.dayOffLabel != null)
                  Positioned(
                    left: index * columnWidth + HoreliaSizes.strokeHairline,
                    top: 0,
                    width: columnWidth - HoreliaSizes.strokeHairline,
                    bottom: 0,
                    child: HAgendaHatch(
                      child: Align(
                        alignment: Alignment.topCenter,
                        child: Padding(
                          padding: const EdgeInsets.only(
                            top: HoreliaSpacing.s24,
                          ),
                          child: _DayOffTag(label: column.dayOffLabel!),
                        ),
                      ),
                    ),
                  ),
                for (final slot in column.slots)
                  if (slot.endMinute > startMinute &&
                      slot.startMinute < endMinute)
                    Positioned(
                      left: index * columnWidth + HoreliaSpacing.s6,
                      width: columnWidth - HoreliaSpacing.s12,
                      top: _y(math.max(slot.startMinute, startMinute)) + 1,
                      height: math.max(
                        0,
                        _y(math.min(slot.endMinute, endMinute)) -
                            _y(math.max(slot.startMinute, startMinute)) -
                            HAgendaScale.entryGap,
                      ),
                      child: slot.child,
                    ),
              ],
              if (nowMinute != null &&
                  nowMinute! >= startMinute &&
                  nowMinute! <= endMinute)
                Positioned(
                  left: -HoreliaSpacing.s4,
                  right: 0,
                  top: _y(nowMinute!) - 5,
                  height: 10,
                  child: IgnorePointer(
                    child: _NowLine(color: colors.raspberry),
                  ),
                ),
            ],
          ),
        );

        if (scrollsSideways) {
          headers = SizedBox(width: gridWidth, child: headers);
          body = SizedBox(width: gridWidth, child: body);
        }

        final gutter = SizedBox(
          width: HAgendaScale.gutterWidth,
          height: height,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              for (
                var hour = (startMinute / 60).ceil();
                hour * 60 <= endMinute;
                hour++
              )
                Positioned(
                  top: _y(hour * 60) + HoreliaSpacing.s4,
                  left: 0,
                  right: HoreliaSpacing.s8,
                  child: ExcludeSemantics(
                    child: Text(
                      widget.hourLabel(hour),
                      textAlign: TextAlign.end,
                      style: HoreliaTextStyles.caption.copyWith(
                        color: colors.muted,
                      ),
                    ),
                  ),
                ),
              if (nowMinute != null &&
                  nowLabel != null &&
                  nowMinute! >= startMinute &&
                  nowMinute! <= endMinute)
                Positioned(
                  top: _y(nowMinute!) - 11,
                  left: HoreliaSpacing.s4,
                  right: 0,
                  child: Semantics(
                    liveRegion: true,
                    label: widget.nowSemanticLabel ?? nowLabel,
                    excludeSemantics: true,
                    child: _NowPill(label: nowLabel!),
                  ),
                ),
            ],
          ),
        );

        final scaler = MediaQuery.textScalerOf(context);
        // The header grows with the text, so the name and the caption are
        // never cut.
        final headerHeight = math.max(
          HAgendaScale.columnHeaderHeight,
          scaler.scale(20) + scaler.scale(16) + HoreliaSpacing.s24,
        );
        final grid = Column(
          children: [
            SizedBox(
              height: headerHeight,
              child: Row(
                children: [
                  const SizedBox(width: HAgendaScale.gutterWidth),
                  Expanded(
                    child: scrollsSideways
                        ? _FollowingHeaders(
                            controller: _horizontal,
                            width: gridWidth,
                            child: headers,
                          )
                        : headers,
                  ),
                ],
              ),
            ),
            Divider(height: 1, thickness: 1, color: colors.line),
            Expanded(
              child: SingleChildScrollView(
                controller: widget.controller,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    gutter,
                    Expanded(
                      child: scrollsSideways
                          ? SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              controller: _horizontal,
                              child: body,
                            )
                          : body,
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
        return FocusTraversalGroup(child: grid);
      },
    );
  }
}

/// The headers of the columns, following the sideways scroll of the body.
class _FollowingHeaders extends StatelessWidget {
  const _FollowingHeaders({
    required this.controller,
    required this.width,
    required this.child,
  });

  final ScrollController controller;
  final double width;
  final Widget child;

  @override
  Widget build(BuildContext context) => ClipRect(
    child: OverflowBox(
      alignment: AlignmentDirectional.centerStart,
      minWidth: width,
      maxWidth: width,
      child: ListenableBuilder(
        listenable: controller,
        builder: (context, child) => Transform.translate(
          offset: Offset(controller.hasClients ? -controller.offset : 0, 0),
          child: child,
        ),
        child: child,
      ),
    ),
  );
}

class _ColumnHeader extends StatelessWidget {
  const _ColumnHeader({required this.column});

  final HAgendaColumn column;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    final ring = column.ringColor ?? colors.plum;
    return Container(
      decoration: BoxDecoration(
        border: BorderDirectional(start: BorderSide(color: colors.line)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: HoreliaSpacing.s8),
      child: Row(
        spacing: HoreliaSpacing.s8,
        children: [
          HAgendaAvatar(
            name: column.name,
            photo: column.photo,
            initials: column.initials,
            ringColor: ring,
          ),
          Expanded(
            child: Semantics(
              header: true,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    column.name,
                    style: HoreliaTextStyles.body.copyWith(
                      color: colors.ink,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (column.caption != null)
                    Text(
                      column.caption!,
                      style: HoreliaTextStyles.caption.copyWith(
                        color: colors.muted,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The photo of a professional, 36 with a ring of 2 in the salon's color,
/// or her initials on baby pink.
class HAgendaAvatar extends StatelessWidget {
  /// Creates the avatar.
  const HAgendaAvatar({
    required this.name,
    this.photo,
    this.initials,
    this.ringColor,
    this.size = 36,
    super.key,
  });

  /// Her name, for screen readers.
  final String name;

  /// The photo.
  final ImageProvider? photo;

  /// The initials without a photo.
  final String? initials;

  /// The ring; plum when null.
  final Color? ringColor;

  /// The outer size.
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        padding: const EdgeInsets.all(HoreliaSizes.strokeRing),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: ringColor ?? colors.plum,
            width: HoreliaSizes.strokeRing,
          ),
        ),
        child: ClipOval(
          child: photo != null
              ? Image(image: photo!, fit: BoxFit.cover)
              : ColoredBox(
                  color: colors.babyPink,
                  child: Padding(
                    padding: const EdgeInsets.all(HoreliaSpacing.s2),
                    // The initials shrink to the circle with large text,
                    // instead of being cut by it.
                    child: Center(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          initials ?? '',
                          style: HoreliaTextStyles.caption.copyWith(
                            color: colors.plum,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
        ),
      ),
    );
  }
}

class _DayOffTag extends StatelessWidget {
  const _DayOffTag({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: HoreliaSpacing.s8),
      padding: const EdgeInsets.symmetric(
        horizontal: HoreliaSpacing.s10,
        vertical: HoreliaSpacing.s2,
      ),
      decoration: BoxDecoration(
        color: colors.line,
        borderRadius: HoreliaRadii.pillRadius,
      ),
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: HoreliaTextStyles.caption.copyWith(
          color: colors.plum,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _NowLine extends StatelessWidget {
  const _NowLine({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Container(
        width: 10,
        height: 10,
        decoration: BoxDecoration(shape: BoxShape.circle, color: color),
      ),
      Expanded(child: Container(height: 2, color: color)),
    ],
  );
}

class _NowPill extends StatelessWidget {
  const _NowPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: HoreliaSpacing.s6,
        vertical: HoreliaSpacing.s2,
      ),
      decoration: BoxDecoration(
        color: colors.raspberry,
        borderRadius: HoreliaRadii.pillRadius,
      ),
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: HoreliaTextStyles.caption.copyWith(
          color: colors.white,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _GridPainter extends CustomPainter {
  const _GridPainter({
    required this.startMinute,
    required this.endMinute,
    required this.hourHeight,
    required this.columnWidth,
    required this.columns,
    required this.line,
  });

  final int startMinute;
  final int endMinute;
  final double hourHeight;
  final double columnWidth;
  final int columns;
  final Color line;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = line
      ..strokeWidth = HoreliaSizes.strokeHairline;
    for (var i = 0; i <= columns; i++) {
      final x = i * columnWidth;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (var minute = startMinute; minute <= endMinute; minute += 30) {
      final y = (minute - startMinute) * hourHeight / 60;
      if (minute % 60 == 0) {
        canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
      } else {
        const dash = 4.0;
        for (var x = 0.0; x < size.width; x += dash * 2) {
          canvas.drawLine(Offset(x, y), Offset(x + dash, y), paint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(_GridPainter oldDelegate) =>
      oldDelegate.startMinute != startMinute ||
      oldDelegate.endMinute != endMinute ||
      oldDelegate.hourHeight != hourHeight ||
      oldDelegate.columnWidth != columnWidth ||
      oldDelegate.columns != columns ||
      oldDelegate.line != line;
}

/// The loading state of the day (DS-01): the skeleton of the columns and
/// some pieces.
class HAgendaTimelineSkeleton extends StatelessWidget {
  /// Creates the skeleton.
  const HAgendaTimelineSkeleton({
    required this.semanticLabel,
    this.columns = 3,
    super.key,
  });

  /// How many columns it draws.
  final int columns;

  /// "Carregando a agenda".
  final String semanticLabel;

  static const List<List<(double, double)>> _pieces = [
    [(16, 50), (84, 34), (150, 64)],
    [(30, 64), (120, 40), (196, 50)],
    [(10, 40), (70, 70), (176, 44)],
  ];

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    return Semantics(
      label: semanticLabel,
      liveRegion: true,
      excludeSemantics: true,
      child: Column(
        children: [
          SizedBox(
            height: HAgendaScale.columnHeaderHeight,
            child: Row(
              children: [
                const SizedBox(width: HAgendaScale.gutterWidth),
                for (var i = 0; i < columns; i++)
                  const Expanded(
                    child: Padding(
                      padding: EdgeInsets.all(HoreliaSpacing.s12),
                      child: Row(
                        spacing: HoreliaSpacing.s8,
                        children: [
                          HSkeleton(
                            width: 36,
                            height: 36,
                            borderRadius: HoreliaRadii.pillRadius,
                          ),
                          Expanded(child: HSkeleton(height: 12)),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Divider(height: 1, thickness: 1, color: colors.line),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(width: HAgendaScale.gutterWidth),
                for (var i = 0; i < columns; i++)
                  Expanded(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        border: BorderDirectional(
                          start: BorderSide(color: colors.line),
                        ),
                      ),
                      child: ClipRect(
                        child: Stack(
                          children: [
                            for (final (top, height)
                                in _pieces[i % _pieces.length])
                              Positioned(
                                top: top,
                                left: HoreliaSpacing.s8,
                                right: HoreliaSpacing.s8,
                                height: height,
                                child: HSkeleton(
                                  height: height,
                                  borderRadius: HoreliaRadii.thumbRadius,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
