import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/salon_changes/domain/entities/hour_range.dart';
import 'package:horelia_negocios/features/team/domain/entities/staff_week.dart';
import 'package:horelia_negocios/features/team/ui/team_texts.dart';
import 'package:horelia_negocios/features/team/ui/view_models/staff_member_state.dart';
import 'package:horelia_negocios/features/team/ui/view_models/staff_member_view_model.dart';
import 'package:horelia_negocios/features/team/ui/widgets/staff_profile_section.dart';
import 'package:horelia_negocios/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// The week in the order of the screens: Sunday (0) to Saturday (6).
const List<int> staffWeekdays = [0, 1, 2, 3, 4, 5, 6];

/// "09:00 às 19:00".
String rangeLabel(AppLocalizations l10n, HourRange line) =>
    l10n.staffRange(line.range.start.value, line.range.end.value);

/// "Jornada da semana" of NGW-10 (FR-026): the days she works, with one or
/// more ranges each, "Igual ao horário do salão", and the salon's zone
/// always written (R15). Only an inverted range is caught here; the
/// database refuses a schedule out of the salon's hours.
class StaffScheduleSection extends StatelessWidget {
  const StaffScheduleSection({
    required this.form,
    required this.errors,
    required this.busy,
    super.key,
  });

  final StaffForm form;
  final Map<StaffField, String> errors;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final viewModel = context.read<StaffMemberViewModel>();
    final week = form.week;
    final editable = form.canEdit && !busy && week != null;
    final code = errors[StaffField.schedule];
    if (week == null) {
      return StaffSection(
        title: l10n.staffScheduleSection,
        children: [
          Text(
            l10n.staffScheduleUnavailable,
            style: HoreliaTextStyles.body.copyWith(color: colors.muted),
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: HButton.text(
              label: l10n.previewRetry,
              onPressed: busy ? null : () => unawaited(viewModel.retry()),
            ),
          ),
        ],
      );
    }
    return StaffSection(
      title: l10n.staffScheduleSection,
      subtitle: l10n.staffScheduleTimeZone(zoneLabel(l10n, week.zone)),
      trailing: form.canEdit
          ? HButton.outline(
              label: l10n.staffSameAsSalon,
              size: HButtonSize.compact,
              onPressed: editable ? viewModel.sameAsSalon : null,
            )
          : null,
      errorText: code == null
          ? null
          : teamRefusalLine(l10n, ConflictFailure(code: code)),
      children: [
        for (final weekday in staffWeekdays) ...[
          if (weekday > 0) Divider(height: 1, color: colors.line),
          _DayRow(
            weekday: weekday,
            ranges: StaffWeek.of(form.weekDraft, weekday),
            enabled: editable,
          ),
        ],
      ],
    );
  }
}

class _DayRow extends StatelessWidget {
  const _DayRow({
    required this.weekday,
    required this.ranges,
    required this.enabled,
  });

  final int weekday;
  final List<HourRange> ranges;
  final bool enabled;

  Future<void> _pick(
    BuildContext context,
    int index, {
    required bool start,
  }) async {
    final viewModel = context.read<StaffMemberViewModel>();
    final current = start ? ranges[index].range.start : ranges[index].range.end;
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: current.hour, minute: current.minute),
      initialEntryMode: TimePickerEntryMode.input,
    );
    if (picked == null) return;
    final time = WallClockTime(picked.hour, picked.minute);
    viewModel.setRange(
      weekday,
      index,
      start: start ? time : null,
      end: start ? null : time,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final viewModel = context.read<StaffMemberViewModel>();
    final day = weekdayLabel(l10n, weekday);
    final on = ranges.isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: HoreliaSpacing.s8,
      children: [
        HSwitchRow(
          label: on ? day : l10n.staffDayOffOf(day),
          value: on,
          onChanged: enabled
              ? (value) => viewModel.setDayOn(weekday, on: value)
              : null,
        ),
        for (final (index, line) in ranges.indexed)
          Wrap(
            spacing: HoreliaSpacing.s8,
            runSpacing: HoreliaSpacing.s8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Semantics(
                label: l10n.staffStartOf(day, line.range.start.value),
                button: true,
                excludeSemantics: true,
                child: HButton.outline(
                  label: line.range.start.value,
                  size: HButtonSize.compact,
                  onPressed: enabled
                      ? () => unawaited(_pick(context, index, start: true))
                      : null,
                ),
              ),
              ExcludeSemantics(
                child: Text(
                  l10n.staffRangeTo,
                  style: HoreliaTextStyles.body.copyWith(color: colors.muted),
                ),
              ),
              Semantics(
                label: l10n.staffEndOf(day, line.range.end.value),
                button: true,
                excludeSemantics: true,
                child: HButton.outline(
                  label: line.range.end.value,
                  size: HButtonSize.compact,
                  onPressed: enabled
                      ? () => unawaited(_pick(context, index, start: false))
                      : null,
                ),
              ),
              if (enabled && ranges.length > 1)
                HIconButton(
                  icon: HoreliaIcons.close,
                  label: l10n.staffRemoveRange(day, rangeLabel(l10n, line)),
                  onPressed: () => viewModel.removeRange(weekday, index),
                ),
              if (enabled && index == ranges.length - 1)
                HIconButton(
                  icon: HoreliaIcons.add,
                  label: l10n.staffAddRange(day),
                  onPressed: () => viewModel.addRange(weekday),
                ),
            ],
          ),
      ],
    );
  }
}

/// "Horário do salão" beside the schedule: the work schedule has to fit it.
class SalonHoursCard extends StatelessWidget {
  const SalonHoursCard({
    required this.form,
    required this.onChangeHours,
    super.key,
  });

  final StaffForm form;
  final VoidCallback? onChangeHours;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final hours = form.week?.businessHours ?? const <HourRange>[];
    return HCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: HoreliaSpacing.s8,
        children: [
          Semantics(
            header: true,
            child: Text(
              l10n.staffSalonHoursTitle,
              style: HoreliaTextStyles.label.copyWith(color: colors.plum),
            ),
          ),
          Text(
            l10n.staffSalonHoursHint,
            style: HoreliaTextStyles.caption.copyWith(color: colors.muted),
          ),
          for (final weekday in staffWeekdays)
            MergeSemantics(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      weekdayLabel(l10n, weekday),
                      style: HoreliaTextStyles.caption.copyWith(
                        color: colors.ink,
                      ),
                    ),
                  ),
                  Text(
                    switch (StaffWeek.of(hours, weekday)) {
                      final day when day.isEmpty => l10n.staffSalonClosed,
                      final day =>
                        day.map((line) => rangeLabel(l10n, line)).join('\n'),
                    },
                    textAlign: TextAlign.end,
                    style: HoreliaTextStyles.caption.copyWith(
                      color: colors.ink,
                    ),
                  ),
                ],
              ),
            ),
          if (form.canEdit)
            Align(
              alignment: Alignment.centerLeft,
              child: HButton.text(
                label: l10n.staffChangeSalonHours,
                leadingIcon: HoreliaIcons.time,
                size: HButtonSize.compact,
                onPressed: onChangeHours,
              ),
            ),
        ],
      ),
    );
  }
}
