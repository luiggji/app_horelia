import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:horelia_negocios/app/l10n/formatters.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_agenda.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_date.dart';
import 'package:horelia_negocios/features/agenda/ui/agenda_presenter.dart';
import 'package:horelia_negocios/features/agenda/ui/view_models/agenda_state.dart';
import 'package:horelia_negocios/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// The day in columns by professional (wide screen, NGW-03 dia).
class DayTimeline extends StatelessWidget {
  const DayTimeline({
    required this.query,
    required this.agenda,
    required this.now,
    required this.onOpenAppointment,
    required this.onOpenBlock,
    this.selectedAppointmentId,
    super.key,
  });

  final AgendaQuery query;
  final SalonAgenda agenda;
  final DateTime now;
  final String? selectedAppointmentId;
  final void Function(String appointmentId) onOpenAppointment;
  final void Function(BlockEntry block) onOpenBlock;

  /// 66 per hour with a mouse, 96 with touch (owner's question 3,
  /// recommendation; `HAgendaScale`).
  static double hourHeight(BuildContext context) {
    final touch = switch (Theme.of(context).platform) {
      TargetPlatform.android || TargetPlatform.iOS => true,
      _ => false,
    };
    return touch || _lastPointer == PointerDeviceKind.touch
        ? HAgendaScale.hourHeightTouch
        : HAgendaScale.hourHeightPointer;
  }

  static PointerDeviceKind? _lastPointer;

  /// The last kind of pointer, so a touch screen gets the taller scale.
  // A setter would read as a field of the widget; this is a global mark.
  // ignore: use_setters_to_change_properties
  static void notePointer(PointerDeviceKind kind) => _lastPointer = kind;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final presenter = AgendaPresenter(l10n, agenda);
    final date = query.date;
    final zone = agenda.zone;
    final staff = presenter.staffShown(query.staffMemberId);
    final day = presenter.dayOf(date);

    var start = 9 * 60;
    var end = 18 * 60;
    final work = day?.work ?? const <WorkInterval>[];
    if (work.isNotEmpty) {
      start = work.map((w) => minuteOfDay(w.startsAt, zone)).reduce(math.min);
      end = work.map((w) => minuteOfDay(w.endsAt, zone)).reduce(math.max);
    }
    final columns = <HAgendaColumn>[];
    for (final person in staff) {
      final entries = agenda.entriesOf(person.id, date);
      final dayOff = presenter.wholeDayOff(person.id, date);
      for (final entry in entries) {
        if (entry is TimeOffEntry && entry == dayOff) continue;
        start = math.min(start, minuteOfDay(entry.startsAt, zone));
        final endDay = SalonDate.of(entry.endsAt, zone);
        end = math.max(
          end,
          endDay == date ? minuteOfDay(entry.endsAt, zone) : 24 * 60,
        );
      }
      final count = presenter.appointmentsOf(person.id, date).length;
      columns.add(
        HAgendaColumn(
          name: person.displayName,
          initials: initialsOf(person.displayName),
          caption: dayOff != null
              ? l10n.columnDayOff
              : l10n.columnAppointments(count),
          dayOffLabel: dayOff == null
              ? null
              : l10n.dayOffWholeDay(presenter.timeOffLabel(dayOff.kind)),
          slots: [
            for (final entry in entries)
              if (!(entry is TimeOffEntry && entry == dayOff))
                HAgendaSlot(
                  startMinute: minuteOfDay(entry.startsAt, zone),
                  endMinute: SalonDate.of(entry.endsAt, zone) == date
                      ? minuteOfDay(entry.endsAt, zone)
                      : 24 * 60,
                  child: presenter.entryWidget(
                    entry,
                    selectedAppointmentId: selectedAppointmentId,
                    onAppointment: (item) =>
                        onOpenAppointment(item.appointmentId),
                    onBlock: onOpenBlock,
                  ),
                ),
          ],
        ),
      );
    }
    start = (start ~/ 60) * 60;
    end = math.min(24 * 60, ((end + 59) ~/ 60) * 60);
    final isToday = SalonDate.of(now, zone) == date;
    final nowMinute = isToday ? minuteOfDay(now, zone) : null;
    return Listener(
      onPointerDown: (event) => DayTimeline.notePointer(event.kind),
      child: HAgendaTimeline(
        columns: columns,
        startMinute: start,
        endMinute: end,
        hourHeight: hourHeight(context),
        hourLabel: (hour) => formatMinute(hour * 60),
        nowMinute: nowMinute,
        nowLabel: nowMinute == null ? null : formatMinute(nowMinute),
        nowSemanticLabel: nowMinute == null
            ? null
            : l10n.nowSemantic(formatMinute(nowMinute)),
      ),
    );
  }
}
