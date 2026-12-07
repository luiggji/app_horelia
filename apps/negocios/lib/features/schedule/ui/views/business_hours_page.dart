import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/di/injector.dart';
import 'package:horelia_negocios/app/router/app_router.dart';
import 'package:horelia_negocios/app/widgets/salon_shell.dart';
import 'package:horelia_negocios/app/widgets/unsaved_changes_guard.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_date.dart';
import 'package:horelia_negocios/features/salon_changes/domain/entities/schedule_change.dart';
import 'package:horelia_negocios/features/salon_changes/ui/widgets/change_preview_sheet.dart';
import 'package:horelia_negocios/features/schedule/domain/entities/salon_schedule.dart';
import 'package:horelia_negocios/features/schedule/domain/entities/week_hours.dart';
import 'package:horelia_negocios/features/schedule/ui/schedule_texts.dart';
import 'package:horelia_negocios/features/schedule/ui/view_models/business_hours_state.dart';
import 'package:horelia_negocios/features/schedule/ui/view_models/business_hours_view_model.dart';
import 'package:horelia_negocios/features/schedule/ui/widgets/closure_dialog.dart';
import 'package:horelia_negocios/features/schedule/ui/widgets/schedule_widgets.dart';
import 'package:horelia_negocios/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// Width of the name of the day and its switch.
const double hoursDayLabelWidth = 180;

/// NGW-11, the hours of the salon (`NGW-11-*`): the week with its ranges
/// and closed days, saved in one go through the sheet "O que muda" when it
/// cuts schedules (choice 3B); the closures and the national holidays.
/// Every hour is in the salon's zone, written on top (R15). Only the owner
/// changes anything; the others read a summary (FR-005, FR-008).
class BusinessHoursPage extends StatelessWidget {
  const BusinessHoursPage({required this.establishmentId, super.key});

  final String establishmentId;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) {
      final viewModel = getIt<BusinessHoursViewModel>(param1: establishmentId);
      unawaited(viewModel.load());
      return viewModel;
    },
    child: _HoursScreen(establishmentId: establishmentId),
  );
}

class _HoursScreen extends StatefulWidget {
  const _HoursScreen({required this.establishmentId});

  final String establishmentId;

  @override
  State<_HoursScreen> createState() => _HoursScreenState();
}

class _HoursScreenState extends State<_HoursScreen> {
  BusinessHoursViewModel get _viewModel =>
      context.read<BusinessHoursViewModel>();

  Future<void> _save(HoursForm form) async {
    final l10n = AppLocalizations.of(context);
    final change = _viewModel.prepareSave();
    if (change == null) return;
    final zone = zoneLabel(l10n, form.schedule.zone);
    _trimmed = const [];
    final made = await showChangePreview(
      context,
      establishmentId: widget.establishmentId,
      change: change,
      commit: _viewModel.commitHours,
      zone: form.schedule.zone,
      texts: ChangePreviewTexts(
        title: l10n.hoursSaveTitle,
        intro: l10n.hoursSaveIntro(zone),
        confirmLabel: l10n.hoursSaveConfirm,
        doneTitle: l10n.hoursSavedTitle,
        directMessage: l10n.hoursSavedToast,
      ),
    );
    if (!made || !mounted) return;
    // Said after the sheet, whose own quick notice it replaces.
    HToast.show(
      context,
      message: _trimmed.isEmpty
          ? l10n.hoursSavedToast
          : l10n.hoursTrimmedToast(joinNames(l10n, _trimmed)),
    );
  }

  /// The schedules the last saving cut, said once the sheet closes.
  List<String> _trimmed = const [];

  Future<void> _addClosure(HoursForm form) async {
    final l10n = AppLocalizations.of(context);
    final draft = await showClosureDialog(context);
    if (draft == null || !mounted) return;
    final startsOn = draft.startsOn!;
    final endsOn = draft.endsOn!;
    await showChangePreview(
      context,
      establishmentId: widget.establishmentId,
      change: ClosureChange(startsOn: startsOn, endsOn: endsOn),
      commit: () => _viewModel.addClosure(
        startsOn: startsOn,
        endsOn: endsOn,
        note: draft.note,
      ),
      zone: form.schedule.zone,
      texts: ChangePreviewTexts(
        title: l10n.hoursClosurePreviewTitle(
          dayMonthShort(startsOn),
          dayMonthShort(endsOn),
        ),
        refusedTitle: l10n.hoursClosureRefusedTitle,
        confirmLabel: l10n.hoursClosureAdd,
        doneTitle: l10n.hoursClosureDoneTitle,
        directMessage: l10n.hoursClosureAddedToast,
      ),
    );
  }

  Future<void> _setHoliday(
    HoursForm form,
    HolidayOpening holiday, {
    required bool opens,
  }) async {
    final l10n = AppLocalizations.of(context);
    if (opens) {
      final opened = await _viewModel.openHoliday(holiday.id);
      if (mounted && opened.isSuccess) {
        HToast.show(
          context,
          message: l10n.hoursHolidayOpenedToast(holiday.name),
        );
      }
      return;
    }
    final date = dayMonthShort(holiday.date);
    await showChangePreview(
      context,
      establishmentId: widget.establishmentId,
      change: HolidayCloseChange(holiday.id),
      commit: () => _viewModel.closeHoliday(holiday.id),
      zone: form.schedule.zone,
      texts: ChangePreviewTexts(
        title: l10n.hoursHolidayCloseTitle(date),
        refusedTitle: l10n.hoursHolidayRefusedTitle(date),
        confirmLabel: l10n.hoursHolidayCloseConfirm,
        doneTitle: l10n.hoursHolidayDoneTitle(holiday.name),
        directMessage: l10n.hoursHolidayClosedToast(holiday.name),
      ),
    );
  }

  void _listen(BuildContext context, BusinessHoursState state) {
    if (state is! BusinessHoursEditing) return;
    final l10n = AppLocalizations.of(context);
    final failure = state.failure;
    final notice = state.notice;
    // What a sheet already said (its quick notice or its last panel) is
    // not said again.
    if (notice == HoursNotice.hoursSaved) {
      _trimmed = [for (final t in state.trimmed) t.displayName];
    }
    final message = failure != null
        ? scheduleRefusalLine(l10n, failure)
        : switch (notice) {
            HoursNotice.closureRemoved => l10n.hoursClosureRemovedToast,
            _ => null,
          };
    if (message != null) HToast.show(context, message: message);
    _viewModel.noticeShown();
  }

  @override
  Widget build(
    BuildContext context,
  ) => BlocConsumer<BusinessHoursViewModel, BusinessHoursState>(
    listener: _listen,
    listenWhen: (previous, current) =>
        current is BusinessHoursEditing &&
        (current.notice != null || current.failure != null),
    builder: (context, state) {
      final form = _viewModel.form;
      final busy = _viewModel.busy;
      return SalonShell(
        establishmentId: widget.establishmentId,
        part: SalonPart.hours,
        canEdit: form?.canEdit,
        locked: busy,
        child: UnsavedChangesGuard(
          dirty: _viewModel.dirty || state is BusinessHoursSaving,
          child: switch (state) {
            BusinessHoursLoading() => ScheduleLoading(
              label: AppLocalizations.of(context).hoursLoading,
            ),
            BusinessHoursFailure() => _HoursFailureView(state: state),
            BusinessHoursEditing() || BusinessHoursSaving() => _HoursBody(
              form: form!,
              issues: state is BusinessHoursEditing ? state.issues : const [],
              saving: state is BusinessHoursSaving,
              busy: busy,
              today: SalonDate.of(getIt<Clock>().nowUtc(), form.schedule.zone),
              onSave: () => unawaited(_save(form)),
              onAddClosure: () => unawaited(_addClosure(form)),
              onRemoveClosure: (closure) =>
                  unawaited(_viewModel.removeClosure(closure.id)),
              onHoliday: (holiday, {required opens}) =>
                  unawaited(_setHoliday(form, holiday, opens: opens)),
            ),
          },
        ),
      );
    },
  );
}

class _HoursFailureView extends StatelessWidget {
  const _HoursFailureView({required this.state});

  final BusinessHoursFailure state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // A salon she has no link to, opened by its address (rule 15,
    // FR-052): "não encontrada", with the way to her salons.
    if (state.failure case NotFoundFailure() || PermissionFailure()) {
      return ScheduleCentered(
        child: HStateView(
          icon: HoreliaIcons.search,
          title: l10n.notFoundTitle,
          message: l10n.notFoundMessage,
          actionLabel: l10n.notFoundAction,
          onAction: () => const EstablishmentsRoute(list: true).go(context),
        ),
      );
    }
    return ScheduleCentered(
      child: HStateView(
        icon: state.offline ? HoreliaIcons.offline : HoreliaIcons.error,
        title: state.offline ? l10n.errorOfflineTitle : l10n.errorGenericTitle,
        message: state.offline
            ? l10n.hoursOfflineMessage
            : l10n.errorGenericMessage,
        actionLabel: l10n.previewRetry,
        onAction: () =>
            unawaited(context.read<BusinessHoursViewModel>().retry()),
      ),
    );
  }
}

class _HoursBody extends StatelessWidget {
  const _HoursBody({
    required this.form,
    required this.issues,
    required this.saving,
    required this.busy,
    required this.today,
    required this.onSave,
    required this.onAddClosure,
    required this.onRemoveClosure,
    required this.onHoliday,
  });

  final HoursForm form;
  final List<RangeIssueAt> issues;
  final bool saving;
  final bool busy;
  final SalonDate today;
  final VoidCallback onSave;
  final VoidCallback onAddClosure;
  final ValueChanged<Closure> onRemoveClosure;
  final void Function(HolidayOpening holiday, {required bool opens}) onHoliday;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final wide = HAgendaScale.isWide(context);
    final canEdit = form.canEdit;
    final week = canEdit
        ? _WeekEditor(form: form, issues: issues, enabled: !busy)
        : _WeekSummary(schedule: form.schedule);
    final side = [
      _Closures(
        closures: form.schedule.closures,
        canEdit: canEdit,
        busy: busy,
        onAdd: onAddClosure,
        onRemove: onRemoveClosure,
      ),
      _Holidays(
        holidays: form.schedule.holidaysFrom(today),
        canEdit: canEdit,
        busy: busy,
        onChanged: onHoliday,
      ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(HoreliaSpacing.s24),
            child: Align(
              alignment: Alignment.topLeft,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: scheduleMaxWidth),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: HoreliaSpacing.s20,
                  children: [
                    ScheduleHeader(
                      title: l10n.hoursTitle,
                      zone: form.schedule.zone,
                    ),
                    if (wide)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: HoreliaSpacing.s24,
                        children: [
                          Expanded(child: week),
                          SizedBox(
                            width: scheduleSideWidth,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              spacing: HoreliaSpacing.s20,
                              children: side,
                            ),
                          ),
                        ],
                      )
                    else ...[
                      week,
                      ...side,
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
        if (canEdit)
          _SaveBar(
            dirty: form.dirty,
            issues: issues.length,
            saving: saving,
            busy: busy,
            onSave: onSave,
            onDiscard: context.read<BusinessHoursViewModel>().discard,
          ),
      ],
    );
  }
}

/// The week the owner types: each day with its switch and ranges.
class _WeekEditor extends StatelessWidget {
  const _WeekEditor({
    required this.form,
    required this.issues,
    required this.enabled,
  });

  final HoursForm form;
  final List<RangeIssueAt> issues;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    return ScheduleCard(
      title: l10n.hoursWeek,
      trailing: Text(
        l10n.hoursClientSees,
        style: HoreliaTextStyles.caption.copyWith(color: colors.muted),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (index, weekday) in Weekdays.boardOrder.indexed) ...[
            if (index > 0) Divider(height: 1, color: colors.line),
            _DayRow(
              weekday: weekday,
              day: form.draft.day(weekday),
              draft: form.draft,
              issues: [
                for (final issue in issues)
                  if (issue.weekday == weekday) issue,
              ],
              saved: form.initial.day(weekday),
              enabled: enabled,
            ),
          ],
        ],
      ),
    );
  }
}

class _DayRow extends StatelessWidget {
  const _DayRow({
    required this.weekday,
    required this.day,
    required this.draft,
    required this.issues,
    required this.saved,
    required this.enabled,
  });

  final int weekday;
  final DayDraft day;
  final HoursDraft draft;
  final List<RangeIssueAt> issues;
  final DayDraft saved;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final viewModel = context.read<BusinessHoursViewModel>();
    final wide = HAgendaScale.isWide(context);
    final name = weekdayTitle(l10n, weekday);
    final lower = weekdayLower(l10n, weekday);
    final toggle = SizedBox(
      width: wide ? hoursDayLabelWidth : null,
      child: HSwitchRow(
        label: name,
        value: day.open,
        onChanged: enabled
            ? (open) => viewModel.setOpen(weekday, open: open)
            : null,
      ),
    );
    final Widget ranges;
    if (!day.open) {
      ranges = Padding(
        padding: const EdgeInsets.symmetric(vertical: HoreliaSpacing.s14),
        child: Text(
          l10n.hoursClosed,
          style: HoreliaTextStyles.body.copyWith(color: colors.muted),
        ),
      );
    } else {
      final savedEnd = saved.open && saved.ranges.isNotEmpty
          ? saved.ranges.last.end
          : null;
      ranges = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: HoreliaSpacing.s8,
        children: [
          for (final (index, range) in day.ranges.indexed)
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: HoreliaSpacing.s8,
              runSpacing: HoreliaSpacing.s4,
              children: [
                ScheduleTimeField(
                  value: range.start,
                  enabled: enabled,
                  error: issues.any((i) => i.index == index),
                  semanticLabel: l10n.hoursRangeStart(name, index + 1),
                  onChanged: (text) => viewModel.setRange(
                    weekday,
                    index,
                    range.copyWith(start: text),
                  ),
                ),
                Text(
                  l10n.hoursRangeTo,
                  style: HoreliaTextStyles.body.copyWith(color: colors.muted),
                ),
                ScheduleTimeField(
                  value: range.end,
                  enabled: enabled,
                  error: issues.any((i) => i.index == index),
                  semanticLabel: l10n.hoursRangeEnd(name, index + 1),
                  onChanged: (text) => viewModel.setRange(
                    weekday,
                    index,
                    range.copyWith(end: text),
                  ),
                ),
                if (day.ranges.length > 1)
                  HIconButton(
                    icon: HoreliaIcons.close,
                    small: true,
                    label: l10n.hoursRemoveRange(lower, index + 1),
                    onPressed: enabled
                        ? () => viewModel.removeRange(weekday, index)
                        : null,
                  ),
                // What the day closed at before this change (as "antes:
                // 18:00" on the boards).
                if (index == day.ranges.length - 1 &&
                    savedEnd != null &&
                    savedEnd != range.end)
                  Text(
                    '${l10n.previewScheduleBefore}: $savedEnd',
                    style: HoreliaTextStyles.caption.copyWith(
                      color: colors.muted,
                    ),
                  ),
              ],
            ),
          for (final issue in issues.take(1))
            ScheduleFieldError(rangeIssueText(l10n, issue, draft)),
        ],
      );
    }
    final add = HIconButton(
      icon: HoreliaIcons.add,
      label: l10n.hoursAddRange(lower),
      onPressed: enabled ? () => viewModel.addRange(weekday) : null,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: HoreliaSpacing.s8),
      child: wide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: HoreliaSpacing.s16,
              children: [
                toggle,
                Expanded(child: ranges),
                add,
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                toggle,
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: ranges),
                    add,
                  ],
                ),
              ],
            ),
    );
  }
}

/// The week as text, for who only reads (NGW-11-Folhas, "Só consulta").
class _WeekSummary extends StatelessWidget {
  const _WeekSummary({required this.schedule});

  final SalonSchedule schedule;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final week = schedule.businessHours;
    String hours(int weekday) {
      final ranges = week.of(weekday);
      if (ranges.isEmpty) return l10n.hoursClosed;
      final parts = [
        for (final r in ranges)
          '${r.start.value} ${l10n.hoursRangeTo} ${r.end.value}',
      ];
      return joinNames(l10n, parts);
    }

    return ScheduleCard(
      title: l10n.hoursWeek,
      subtitle: l10n.hoursOnlyOwner,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (index, weekday) in Weekdays.boardOrder.indexed) ...[
            if (index > 0) Divider(height: 1, color: colors.line),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: HoreliaSpacing.s10),
              child: Row(
                spacing: HoreliaSpacing.s12,
                children: [
                  Expanded(
                    child: Text(
                      weekdayTitle(l10n, weekday),
                      style: HoreliaTextStyles.body.copyWith(color: colors.ink),
                    ),
                  ),
                  Flexible(
                    flex: 2,
                    child: Text(
                      hours(weekday),
                      textAlign: TextAlign.end,
                      style: HoreliaTextStyles.body.copyWith(
                        color: week.isOpen(weekday) ? colors.ink : colors.muted,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Closures extends StatelessWidget {
  const _Closures({
    required this.closures,
    required this.canEdit,
    required this.busy,
    required this.onAdd,
    required this.onRemove,
  });

  final List<Closure> closures;
  final bool canEdit;
  final bool busy;
  final VoidCallback onAdd;
  final ValueChanged<Closure> onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    return ScheduleCard(
      title: l10n.hoursClosures,
      subtitle: l10n.hoursClosuresHint,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: HoreliaSpacing.s4,
        children: [
          if (closures.isEmpty)
            Text(
              l10n.hoursClosuresEmpty,
              style: HoreliaTextStyles.body.copyWith(color: colors.muted),
            ),
          for (final closure in closures)
            Row(
              spacing: HoreliaSpacing.s12,
              children: [
                Icon(
                  HoreliaIcons.calendar,
                  size: HoreliaSizes.iconMd,
                  color: colors.plum,
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        closure.note ?? l10n.hoursClosureDefaultName,
                        style: HoreliaTextStyles.label.copyWith(
                          color: colors.ink,
                        ),
                      ),
                      Text(
                        closure.oneDay
                            ? dayMonthShort(closure.startsOn)
                            : l10n.hoursClosureRange(
                                dayMonthShort(closure.startsOn),
                                dayMonthShort(closure.endsOn),
                              ),
                        style: HoreliaTextStyles.caption.copyWith(
                          color: colors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                if (canEdit)
                  HIconButton(
                    icon: HoreliaIcons.delete,
                    label: l10n.hoursClosureRemove(
                      closure.note ?? l10n.hoursClosureDefaultName,
                    ),
                    onPressed: busy ? null : () => onRemove(closure),
                  ),
              ],
            ),
          if (canEdit)
            Padding(
              padding: const EdgeInsets.only(top: HoreliaSpacing.s8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: HButton.outline(
                  label: l10n.hoursClosureAdd,
                  leadingIcon: HoreliaIcons.add,
                  onPressed: busy ? null : onAdd,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Holidays extends StatelessWidget {
  const _Holidays({
    required this.holidays,
    required this.canEdit,
    required this.busy,
    required this.onChanged,
  });

  final List<HolidayOpening> holidays;
  final bool canEdit;
  final bool busy;
  final void Function(HolidayOpening holiday, {required bool opens}) onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    return ScheduleCard(
      title: l10n.hoursHolidays,
      subtitle: canEdit ? l10n.hoursHolidaysHint : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (holidays.isEmpty)
            Text(
              l10n.hoursHolidaysEmpty,
              style: HoreliaTextStyles.body.copyWith(color: colors.muted),
            ),
          for (final (index, holiday) in holidays.indexed) ...[
            if (index > 0) Divider(height: 1, color: colors.line),
            if (canEdit)
              HSwitchRow(
                label: l10n.hoursHolidayLine(
                  dayMonthShort(holiday.date),
                  holiday.name,
                  holiday.opens ? l10n.hoursOpen : l10n.hoursClosed,
                ),
                value: holiday.opens,
                onChanged: busy
                    ? null
                    : (opens) => onChanged(holiday, opens: opens),
              )
            else
              Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: HoreliaSpacing.s10,
                ),
                child: Row(
                  spacing: HoreliaSpacing.s12,
                  children: [
                    Text(
                      dayMonthShort(holiday.date),
                      style: HoreliaTextStyles.label.copyWith(
                        color: colors.ink,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        holiday.name,
                        style: HoreliaTextStyles.body.copyWith(
                          color: colors.ink,
                        ),
                      ),
                    ),
                    Text(
                      holiday.opens ? l10n.hoursOpen : l10n.hoursClosed,
                      style: HoreliaTextStyles.caption.copyWith(
                        color: colors.muted,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _SaveBar extends StatelessWidget {
  const _SaveBar({
    required this.dirty,
    required this.issues,
    required this.saving,
    required this.busy,
    required this.onSave,
    required this.onDiscard,
  });

  final bool dirty;
  final int issues;
  final bool saving;
  final bool busy;
  final VoidCallback onSave;
  final VoidCallback onDiscard;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(top: BorderSide(color: colors.line)),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          HoreliaSpacing.s20,
          HoreliaSpacing.s12,
          HoreliaSpacing.s20,
          HoreliaSpacing.bottomAction(context),
        ),
        child: Wrap(
          alignment: WrapAlignment.end,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: HoreliaSpacing.s16,
          runSpacing: HoreliaSpacing.s8,
          children: [
            if (issues > 0)
              ScheduleFieldError(l10n.hoursIssuesCount(issues))
            else if (dirty)
              Row(
                mainAxisSize: MainAxisSize.min,
                spacing: HoreliaSpacing.s6,
                children: [
                  Icon(
                    HoreliaIcons.edit,
                    size: HoreliaSizes.iconSm,
                    color: colors.muted,
                  ),
                  Text(
                    l10n.hoursUnsaved,
                    style: HoreliaTextStyles.caption.copyWith(
                      color: colors.muted,
                    ),
                  ),
                ],
              ),
            if (dirty)
              HButton.text(
                label: l10n.hoursDiscard,
                onPressed: busy ? null : onDiscard,
              ),
            HButton.primary(
              label: l10n.hoursSave,
              loading: saving,
              onPressed: busy || !dirty ? null : onSave,
            ),
          ],
        ),
      ),
    );
  }
}
