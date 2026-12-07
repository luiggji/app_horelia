import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_negocios/app/l10n/formatters.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_agenda.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_date.dart';
import 'package:horelia_negocios/features/agenda/ui/agenda_presenter.dart';
import 'package:horelia_negocios/features/agenda/ui/view_models/agenda_state.dart';
import 'package:horelia_negocios/features/agenda/ui/view_models/agenda_view_model.dart';
import 'package:horelia_negocios/features/agenda/ui/widgets/agenda_states.dart';
import 'package:horelia_negocios/features/agenda/ui/widgets/agenda_toolbar.dart';
import 'package:horelia_negocios/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// The day on a phone (`V2-NGW-03-Agenda-celular`): the day, the strip of
/// the week, the professional, the unclosed notice and the list by
/// professional. The phone shows the day; the week strip changes the day.
class PhoneAgenda extends StatelessWidget {
  const PhoneAgenda({
    required this.query,
    required this.agenda,
    required this.now,
    required this.empty,
    required this.notices,
    required this.actionsOff,
    required this.onOpenAppointment,
    required this.onOpenBlock,
    required this.onBlockTime,
    required this.onBook,
    this.selectedAppointmentId,
    super.key,
  });

  final AgendaQuery query;
  final SalonAgenda agenda;
  final DateTime now;
  final bool empty;
  final List<Widget> notices;
  final bool actionsOff;
  final String? selectedAppointmentId;
  final void Function(String appointmentId) onOpenAppointment;
  final void Function(BlockEntry block) onOpenBlock;
  final VoidCallback onBlockTime;

  /// Opens "Marcar" (spec 008).
  final VoidCallback onBook;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final viewModel = context.read<AgendaViewModel>();
    final presenter = AgendaPresenter(l10n, agenda);
    final date = query.date;
    final today = SalonDate.of(now, agenda.zone);
    final staff = presenter.staffShown(query.staffMemberId);
    final sections = <Widget>[];
    for (final person in staff) {
      final entries = agenda.entriesOf(person.id, date);
      final off = presenter.wholeDayOff(person.id, date);
      if (entries.isEmpty && off == null) continue;
      sections.add(
        _StaffSection(
          person: person,
          entries: entries,
          dayOff: off,
          presenter: presenter,
          nowMinute: date == today ? minuteOfDay(now, agenda.zone) : null,
          selectedAppointmentId: selectedAppointmentId,
          onOpenAppointment: onOpenAppointment,
          onOpenBlock: onOpenBlock,
        ),
      );
    }
    return ListView(
      padding: EdgeInsets.fromLTRB(
        HoreliaSpacing.s16,
        HoreliaSpacing.s16,
        HoreliaSpacing.s16,
        HoreliaSpacing.bottomAction(context),
      ),
      children: [
        Row(
          children: [
            Expanded(
              child: Semantics(
                header: true,
                liveRegion: true,
                child: Text(
                  formatLongDay(l10n, date),
                  style: HoreliaTextStyles.titleMd.copyWith(color: colors.plum),
                ),
              ),
            ),
            HButton.outline(
              label: l10n.todayButton,
              size: HButtonSize.compact,
              onPressed: viewModel.goToToday,
            ),
          ],
        ),
        const SizedBox(height: HoreliaSpacing.s12),
        _WeekStrip(selected: date, today: today),
        if (agenda.viewer.seesEveryone) ...[
          const SizedBox(height: HoreliaSpacing.s12),
          _StaffChips(agenda: agenda, selected: query.staffMemberId),
        ],
        for (final notice in notices) ...[
          const SizedBox(height: HoreliaSpacing.s12),
          notice,
        ],
        if (agenda.unclosed.isNotEmpty) ...[
          const SizedBox(height: HoreliaSpacing.s12),
          Semantics(
            button: true,
            label:
                '${l10n.unclosedBanner(agenda.unclosed.length)} '
                '${l10n.unclosedBannerAction}',
            excludeSemantics: true,
            onTap: () => onOpenAppointment(agenda.unclosed.first.appointmentId),
            child: InkWell(
              borderRadius: HoreliaRadii.cardRadius,
              onTap: () =>
                  onOpenAppointment(agenda.unclosed.first.appointmentId),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: HoreliaSizes.touchTarget,
                ),
                child: HAlert(
                  tone: HAlertTone.warning,
                  lead: l10n.unclosedBanner(agenda.unclosed.length),
                  message: l10n.unclosedBannerAction,
                ),
              ),
            ),
          ),
        ],
        const SizedBox(height: HoreliaSpacing.s12),
        Wrap(
          alignment: WrapAlignment.end,
          spacing: HoreliaSpacing.s12,
          runSpacing: HoreliaSpacing.s12,
          children: [
            HButton.outline(
              label: l10n.blockTimeButton,
              size: HButtonSize.compact,
              onPressed: actionsOff ? null : onBlockTime,
            ),
            BookButton(onPressed: actionsOff ? null : onBook),
          ],
        ),
        if (empty || sections.isEmpty)
          AgendaEmptyView(
            week: false,
            onSeeWeek: () => viewModel.goTo(date.plusDays(1)),
          )
        else
          ...sections,
      ],
    );
  }
}

class _WeekStrip extends StatelessWidget {
  const _WeekStrip({required this.selected, required this.today});

  final SalonDate selected;
  final SalonDate today;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final start = selected.startOfWeek;
    return Row(
      children: [
        for (var i = 0; i < 7; i++)
          Expanded(
            child: Builder(
              builder: (context) {
                final date = start.plusDays(i);
                final chosen = date == selected;
                final past = date.isBefore(today);
                final color = chosen
                    ? colors.white
                    : past
                    ? colors.muted
                    : colors.ink;
                return Semantics(
                  button: true,
                  selected: chosen,
                  label: formatLongDay(l10n, date),
                  excludeSemantics: true,
                  onTap: () => context.read<AgendaViewModel>().goTo(date),
                  child: InkWell(
                    borderRadius: HoreliaRadii.pillRadius,
                    onTap: () => context.read<AgendaViewModel>().goTo(date),
                    child: Container(
                      constraints: const BoxConstraints(
                        minHeight: 56,
                        minWidth: HoreliaSizes.touchTarget,
                      ),
                      margin: const EdgeInsets.symmetric(
                        horizontal: HoreliaSpacing.s2,
                      ),
                      padding: const EdgeInsets.symmetric(
                        vertical: HoreliaSpacing.s6,
                      ),
                      decoration: BoxDecoration(
                        color: chosen ? colors.raspberry : null,
                        borderRadius: HoreliaRadii.pillRadius,
                        boxShadow: chosen ? HoreliaShadows.action : null,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            l10n.weekdayLetter('d${date.weekday}'),
                            style: HoreliaTextStyles.caption.copyWith(
                              color: color,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            '${date.day}',
                            style: HoreliaTextStyles.headline.copyWith(
                              color: color,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}

class _StaffChips extends StatelessWidget {
  const _StaffChips({required this.agenda, required this.selected});

  final SalonAgenda agenda;
  final String? selected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final viewModel = context.read<AgendaViewModel>();
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        spacing: HoreliaSpacing.s8,
        children: [
          HChip(
            label: l10n.allShort,
            selected: selected == null,
            onPressed: () => viewModel.setStaff(null),
          ),
          for (final staff in agenda.staff)
            HChip(
              label: staff.displayName,
              selected: selected == staff.id,
              onPressed: () => viewModel.setStaff(staff.id),
            ),
        ],
      ),
    );
  }
}

class _StaffSection extends StatelessWidget {
  const _StaffSection({
    required this.person,
    required this.entries,
    required this.dayOff,
    required this.presenter,
    required this.nowMinute,
    required this.selectedAppointmentId,
    required this.onOpenAppointment,
    required this.onOpenBlock,
  });

  final AgendaStaff person;
  final List<AgendaEntry> entries;
  final TimeOffEntry? dayOff;
  final AgendaPresenter presenter;
  final int? nowMinute;
  final String? selectedAppointmentId;
  final void Function(String appointmentId) onOpenAppointment;
  final void Function(BlockEntry block) onOpenBlock;

  @override
  Widget build(BuildContext context) {
    final l10n = presenter.l10n;
    final colors = HoreliaColors.of(context);
    final count = entries
        .whereType<AppointmentEntry>()
        .where((entry) => !entry.status.isCancelled)
        .length;
    final rows = <Widget>[];
    var nowShown = nowMinute == null;
    for (final entry in entries) {
      if (entry == dayOff) continue;
      final start = minuteOfDay(entry.startsAt, presenter.zone);
      if (!nowShown && start > nowMinute!) {
        rows.add(_NowRow(minute: nowMinute!));
        nowShown = true;
      }
      rows.add(
        _EntryRow(
          entry: entry,
          presenter: presenter,
          child: presenter.entryWidget(
            entry,
            inList: true,
            selectedAppointmentId: selectedAppointmentId,
            onAppointment: (item) => onOpenAppointment(item.appointmentId),
            onBlock: onOpenBlock,
          ),
        ),
      );
    }
    if (!nowShown) rows.add(_NowRow(minute: nowMinute!));
    return Padding(
      padding: const EdgeInsets.only(top: HoreliaSpacing.s24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            spacing: HoreliaSpacing.s8,
            children: [
              HAgendaAvatar(
                name: person.displayName,
                initials: initialsOf(person.displayName),
              ),
              Flexible(
                child: Semantics(
                  header: true,
                  child: Text(
                    person.displayName,
                    style: HoreliaTextStyles.label.copyWith(color: colors.ink),
                  ),
                ),
              ),
              Text(
                dayOff == null
                    ? l10n.columnAppointments(count)
                    : l10n.dayOffWholeDay(presenter.timeOffLabel(dayOff!.kind)),
                style: HoreliaTextStyles.caption.copyWith(color: colors.muted),
              ),
            ],
          ),
          const SizedBox(height: HoreliaSpacing.s8),
          ...rows,
        ],
      ),
    );
  }
}

class _EntryRow extends StatelessWidget {
  const _EntryRow({
    required this.entry,
    required this.presenter,
    required this.child,
  });

  final AgendaEntry entry;
  final AgendaPresenter presenter;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    final buffer = entry is BufferEntry;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: HoreliaSpacing.s4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: HoreliaSpacing.s8,
        children: [
          SizedBox(
            // "09:00" whole, also with large text.
            width: MediaQuery.textScalerOf(context).scale(44) + 8,
            child: ExcludeSemantics(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    presenter.time(entry.startsAt),
                    style: buffer
                        ? HoreliaTextStyles.caption.copyWith(
                            color: colors.muted,
                          )
                        : HoreliaTextStyles.body.copyWith(
                            color: colors.ink,
                            fontWeight: FontWeight.w600,
                          ),
                  ),
                  if (!buffer)
                    Text(
                      presenter.time(entry.endsAt),
                      style: HoreliaTextStyles.caption.copyWith(
                        color: colors.muted,
                      ),
                    ),
                ],
              ),
            ),
          ),
          Expanded(child: buffer ? SizedBox(height: 20, child: child) : child),
        ],
      ),
    );
  }
}

class _NowRow extends StatelessWidget {
  const _NowRow({required this.minute});

  final int minute;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    final l10n = AppLocalizations.of(context);
    final label = formatMinute(minute);
    return Semantics(
      label: l10n.nowSemantic(label),
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: HoreliaSpacing.s8),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: HoreliaSpacing.s8,
                vertical: HoreliaSpacing.s2,
              ),
              decoration: BoxDecoration(
                color: colors.raspberry,
                borderRadius: HoreliaRadii.pillRadius,
              ),
              child: Text(
                label,
                style: HoreliaTextStyles.caption.copyWith(
                  color: colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Expanded(child: Container(height: 2, color: colors.raspberry)),
          ],
        ),
      ),
    );
  }
}
