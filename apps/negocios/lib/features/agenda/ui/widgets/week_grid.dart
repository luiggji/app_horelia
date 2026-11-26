import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_negocios/app/l10n/formatters.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_agenda.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_date.dart';
import 'package:horelia_negocios/features/agenda/ui/agenda_presenter.dart';
import 'package:horelia_negocios/features/agenda/ui/view_models/agenda_state.dart';
import 'package:horelia_negocios/features/agenda/ui/view_models/agenda_view_model.dart';
import 'package:horelia_negocios/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// The week as a grid of professional × day (owner's question 2,
/// recommendation): up to three times and the occupation in each cell; a
/// cell opens the day of that professional.
class WeekGrid extends StatelessWidget {
  const WeekGrid({
    required this.query,
    required this.agenda,
    required this.now,
    super.key,
  });

  final AgendaQuery query;
  final SalonAgenda agenda;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final presenter = AgendaPresenter(l10n, agenda);
    final staff = presenter.staffShown(query.staffMemberId);
    final days = [for (var i = 0; i < 7; i++) query.from.plusDays(i)];
    final today = SalonDate.of(now, agenda.zone);
    final headerHeight = MediaQuery.textScalerOf(context)
        .scale(HAgendaScale.columnHeaderHeight - 8);

    Widget cellFor(AgendaStaff person, SalonDate date) {
      final dayName = l10n.dateWeekdayLong(
        l10n.weekdayName('d${date.weekday}'),
        date.day,
        l10n.monthName('m${date.month}'),
      );
      final day = presenter.dayOf(date);
      final off = presenter.wholeDayOff(person.id, date);
      if (day == null || !day.open || off != null) {
        final label = day == null || !day.open
            ? l10n.weekClosed
            : l10n.weekDayOff;
        return HAgendaWeekCell(
          variant: HAgendaWeekCellVariant.closed,
          closedLabel: label,
          semanticLabel: l10n.weekCellClosedSemantic(
            person.displayName,
            dayName,
            label,
          ),
        );
      }
      final past = date.isBefore(today);
      final entries = agenda.entriesOf(person.id, date);
      final lines = <HAgendaWeekLine>[];
      var booked = Duration.zero;
      var count = 0;
      for (final entry in entries) {
        switch (entry) {
          case AppointmentEntry(:final status) when !status.isCancelled:
            count++;
            booked += entry.endsAt.difference(entry.startsAt);
            lines.add(
              HAgendaWeekLine(
                time: presenter.time(entry.startsAt),
                name: shortName(presenter.clientName(entry.client)),
                kind: entry.flags.contains(AppointmentFlag.unclosed)
                    ? HAgendaWeekLineKind.unclosed
                    : past || !status.isOpen
                    ? HAgendaWeekLineKind.past
                    : HAgendaWeekLineKind.booked,
              ),
            );
          case BusyElsewhereEntry():
            booked += entry.endsAt.difference(entry.startsAt);
            lines.add(
              HAgendaWeekLine(
                time: presenter.time(entry.startsAt),
                name: l10n.entryBusy,
                kind: HAgendaWeekLineKind.busy,
              ),
            );
          default:
            break;
        }
      }
      final work = day
          .workOf(person.id)
          .fold<Duration>(
            Duration.zero,
            (sum, interval) => sum + interval.length,
          );
      final occupancy = l10n.weekOccupancy(
        AgendaPresenter.hours(booked),
        AgendaPresenter.hours(work),
      );
      return HAgendaWeekCell(
        variant: past
            ? HAgendaWeekCellVariant.past
            : HAgendaWeekCellVariant.work,
        lines: lines,
        moreLabel: l10n.weekMore,
        occupancy: work == Duration.zero
            ? null
            : booked.inMinutes / work.inMinutes,
        occupancyLabel: work == Duration.zero ? null : occupancy,
        onPressed: () =>
            context.read<AgendaViewModel>().openDay(date, person.id),
        semanticLabel: l10n.weekCellSemantic(
          person.displayName,
          dayName,
          count,
          occupancy,
        ),
      );
    }

    final divider = BorderSide(color: colors.line);
    return LayoutBuilder(
      builder: (context, constraints) {
        final dayWidth =
            ((constraints.maxWidth - HAgendaScale.weekStaffColumnWidth) / 7)
                .clamp(120.0, double.infinity);
        final width = HAgendaScale.weekStaffColumnWidth + dayWidth * 7;
        final grid = SizedBox(
          width: width,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: headerHeight,
                child: Row(
                  children: [
                    const SizedBox(width: HAgendaScale.weekStaffColumnWidth),
                    for (final date in days)
                      Container(
                        width: dayWidth,
                        padding: const EdgeInsets.symmetric(
                          horizontal: HoreliaSpacing.s12,
                        ),
                        alignment: AlignmentDirectional.centerStart,
                        decoration: BoxDecoration(
                          border: Border(left: divider, bottom: divider),
                        ),
                        child: HAgendaDayHeader(
                          weekday: l10n.weekdayShort('d${date.weekday}'),
                          day: '${date.day}',
                          today: date == today,
                          semanticLabel: l10n.dayHeaderSemantic(
                            formatLongDay(l10n, date),
                            '${date == today}',
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  children: [
                    for (final person in staff)
                      SizedBox(
                        height: HAgendaScale.weekRowHeight,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Container(
                              width: HAgendaScale.weekStaffColumnWidth,
                              padding: const EdgeInsets.all(HoreliaSpacing.s12),
                              decoration: BoxDecoration(
                                border: Border(bottom: divider),
                              ),
                              child: Row(
                                spacing: HoreliaSpacing.s10,
                                children: [
                                  HAgendaAvatar(
                                    name: person.displayName,
                                    initials: initialsOf(person.displayName),
                                    size: 44,
                                  ),
                                  Expanded(
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          person.displayName,
                                          style: HoreliaTextStyles.body
                                              .copyWith(
                                                color: colors.ink,
                                                fontWeight: FontWeight.w600,
                                              ),
                                        ),
                                        Text(
                                          l10n.weekStaffAppointments(
                                            agenda.appointments
                                                .where(
                                                  (entry) =>
                                                      entry.staffMemberId ==
                                                          person.id &&
                                                      !entry.status.isCancelled,
                                                )
                                                .length,
                                          ),
                                          style: HoreliaTextStyles.caption
                                              .copyWith(color: colors.muted),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            for (final date in days)
                              Container(
                                width: dayWidth,
                                decoration: BoxDecoration(
                                  border: Border(
                                    left: divider,
                                    bottom: divider,
                                  ),
                                ),
                                child: cellFor(person, date),
                              ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
        return FocusTraversalGroup(
          child: width > constraints.maxWidth
              ? SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: grid,
                )
              : grid,
        );
      },
    );
  }
}
