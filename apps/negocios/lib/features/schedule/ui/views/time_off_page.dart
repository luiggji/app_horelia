import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/di/injector.dart';
import 'package:horelia_negocios/app/l10n/formatters.dart';
import 'package:horelia_negocios/app/router/app_router.dart';
import 'package:horelia_negocios/app/widgets/salon_shell.dart';
import 'package:horelia_negocios/app/widgets/unsaved_changes_guard.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_date.dart';
import 'package:horelia_negocios/features/salon_changes/ui/widgets/change_preview_sheet.dart';
import 'package:horelia_negocios/features/schedule/domain/entities/salon_schedule.dart';
import 'package:horelia_negocios/features/schedule/domain/entities/time_off.dart';
import 'package:horelia_negocios/features/schedule/ui/schedule_texts.dart';
import 'package:horelia_negocios/features/schedule/ui/view_models/time_off_state.dart';
import 'package:horelia_negocios/features/schedule/ui/view_models/time_off_view_model.dart';
import 'package:horelia_negocios/features/schedule/ui/widgets/schedule_widgets.dart';
import 'package:horelia_negocios/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// Size of the initials of a professional in the list.
const double timeOffAvatarSize = 44;

/// Widest the list grows.
const double timeOffListMaxWidth = 720;

/// NGW-12, time off and absences (`NGW-12-*`): ahead and under way, by
/// professional; "Lançar folga" (kind, whole days or hours, internal
/// reason) asks the sheet "O que muda" for the appointments in the way;
/// cancelling one already begun ends only the rest. Who may launch and
/// cancel comes from the database (`can_manage_time_off`): the owner, the
/// manager and the professional for herself (FR-006, FR-007). Days and
/// hours in the salon's zone, written on top (R15).
class TimeOffPage extends StatelessWidget {
  const TimeOffPage({required this.establishmentId, this.staff, super.key});

  final String establishmentId;

  /// The professional of the link (`?staff=`).
  final String? staff;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) {
      final viewModel = getIt<TimeOffViewModel>(
        param1: (establishmentId: establishmentId, staff: staff),
      );
      unawaited(viewModel.load());
      return viewModel;
    },
    child: _TimeOffScreen(establishmentId: establishmentId),
  );
}

class _TimeOffScreen extends StatefulWidget {
  const _TimeOffScreen({required this.establishmentId});

  final String establishmentId;

  @override
  State<_TimeOffScreen> createState() => _TimeOffScreenState();
}

class _TimeOffScreenState extends State<_TimeOffScreen> {
  TimeOffViewModel get _viewModel => context.read<TimeOffViewModel>();

  Future<void> _submit(TimeOffSuccess state) async {
    final l10n = AppLocalizations.of(context);
    final change = _viewModel.prepare();
    final draft = state.form?.draft;
    if (change == null || draft == null) return;
    final name = state.schedule.staffById(change.staffMemberId)?.displayName;
    await showChangePreview(
      context,
      establishmentId: widget.establishmentId,
      change: change,
      commit: _viewModel.commit,
      zone: state.schedule.zone,
      texts: ChangePreviewTexts(
        title: l10n.timeOffPreviewTitle(
          timeOffKindWithArticle(l10n, draft.kind),
          name ?? '',
        ),
        refusedTitle: l10n.timeOffRefusedTitle,
        confirmLabel: l10n.timeOffSave,
        doneTitle: l10n.timeOffDoneTitle,
        directMessage: l10n.timeOffSavedToast,
      ),
    );
  }

  Future<void> _cancel(TimeOffSuccess state, TimeOff item) async {
    final l10n = AppLocalizations.of(context);
    final name = state.schedule.staffById(item.staffMemberId)?.displayName;
    final what = timeOffKindWithArticle(l10n, item.kind);
    final confirmed = await showDialog<bool>(
      context: context,
      barrierColor: HoreliaColors.of(context).scrim,
      builder: (dialogContext) => _CancelDialog(
        title: item.started
            ? l10n.timeOffEndTitle(what, name ?? '')
            : l10n.timeOffCancelTitle(what, name ?? ''),
        message: item.started
            ? l10n.timeOffEndMessage
            : l10n.timeOffCancelMessage,
        confirmLabel: item.started
            ? l10n.timeOffEndConfirm
            : l10n.timeOffCancelConfirm,
      ),
    );
    if (confirmed ?? false) await _viewModel.cancel(item.id);
  }

  void _listen(BuildContext context, TimeOffState state) {
    if (state is! TimeOffSuccess) return;
    final l10n = AppLocalizations.of(context);
    final failure = state.failure;
    // "Lançar folga" is said by the sheet.
    final message = failure != null
        ? scheduleRefusalLine(l10n, failure)
        : switch (state.notice) {
            TimeOffNotice.cancelled => l10n.timeOffCancelledToast,
            TimeOffNotice.ended => l10n.timeOffEndedToast,
            _ => null,
          };
    if (message != null) HToast.show(context, message: message);
    _viewModel.noticeShown();
  }

  @override
  Widget build(BuildContext context) =>
      BlocConsumer<TimeOffViewModel, TimeOffState>(
        listener: _listen,
        listenWhen: (previous, current) =>
            current is TimeOffSuccess &&
            (current.notice != null || current.failure != null),
        builder: (context, state) {
          final l10n = AppLocalizations.of(context);
          final shown = state is TimeOffSuccess ? state : null;
          return SalonShell(
            establishmentId: widget.establishmentId,
            part: SalonPart.timeOff,
            // The manager launches time off: here she is not "só consulta".
            canEdit: shown?.schedule.canManageTimeOff,
            locked: _viewModel.busy,
            child: UnsavedChangesGuard(
              dirty: _viewModel.dirty,
              child: switch (state) {
                TimeOffLoading() => ScheduleLoading(label: l10n.timeOffLoading),
                TimeOffFailure() => _TimeOffFailureView(state: state),
                TimeOffSuccess() => _TimeOffBody(
                  state: state,
                  onSubmit: () => unawaited(_submit(state)),
                  onCancel: (item) => unawaited(_cancel(state, item)),
                ),
              },
            ),
          );
        },
      );
}

class _TimeOffFailureView extends StatelessWidget {
  const _TimeOffFailureView({required this.state});

  final TimeOffFailure state;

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
            ? l10n.timeOffOfflineMessage
            : l10n.errorGenericMessage,
        actionLabel: l10n.previewRetry,
        onAction: () => unawaited(context.read<TimeOffViewModel>().retry()),
      ),
    );
  }
}

class _TimeOffBody extends StatelessWidget {
  const _TimeOffBody({
    required this.state,
    required this.onSubmit,
    required this.onCancel,
  });

  final TimeOffSuccess state;
  final VoidCallback onSubmit;
  final ValueChanged<TimeOff> onCancel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final viewModel = context.read<TimeOffViewModel>();
    final wide = HAgendaScale.isWide(context);
    final schedule = state.schedule;
    final form = state.form;
    final canManage = schedule.canManageTimeOff;
    final list = SingleChildScrollView(
      padding: const EdgeInsets.all(HoreliaSpacing.s24),
      child: Align(
        alignment: Alignment.topLeft,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: timeOffListMaxWidth),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: HoreliaSpacing.s20,
            children: [
              ScheduleHeader(
                title: l10n.timeOffTitle,
                zone: schedule.zone,
                action: canManage && form == null
                    ? HButton.primary(
                        label: l10n.timeOffAdd,
                        leadingIcon: HoreliaIcons.add,
                        onPressed: state.busyId == null
                            ? viewModel.openForm
                            : null,
                      )
                    : null,
              ),
              if (state.manyStaff) _Filter(state: state),
              ..._content(context),
            ],
          ),
        ),
      ),
    );
    if (form == null) return list;
    final panel = _TimeOffPanel(
      schedule: schedule,
      form: form,
      wide: wide,
      onSubmit: onSubmit,
    );
    if (!wide) return panel;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: list),
        panel,
      ],
    );
  }

  List<Widget> _content(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final viewModel = context.read<TimeOffViewModel>();
    final schedule = state.schedule;
    final canManage = schedule.canManageTimeOff;
    if (state.shown.isEmpty) {
      final filtered = state.filter == null
          ? null
          : schedule.staffById(state.filter!);
      return [
        if (filtered != null)
          HStateView(
            icon: HoreliaIcons.calendar,
            title: l10n.timeOffFilterEmptyTitle(filtered.displayName),
            message: l10n.timeOffFilterEmptyMessage,
            actionLabel: l10n.timeOffSeeAll,
            onAction: () => viewModel.setFilter(null),
          )
        else
          HStateView(
            icon: HoreliaIcons.calendar,
            title: l10n.timeOffEmptyTitle,
            message: canManage
                ? l10n.timeOffEmptyMessage
                : l10n.timeOffEmptyReadOnly,
            actionLabel: canManage && state.form == null
                ? l10n.timeOffAdd
                : null,
            onAction: canManage && state.form == null
                ? viewModel.openForm
                : null,
          ),
      ];
    }
    Widget section(String title, List<TimeOff> items) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: HoreliaSpacing.s8,
      children: [
        Semantics(
          header: true,
          child: Text(
            title,
            style: HoreliaTextStyles.titleSm.copyWith(
              color: HoreliaColors.of(context).plum,
            ),
          ),
        ),
        HCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              for (final (index, item) in items.indexed) ...[
                if (index > 0)
                  Divider(height: 1, color: HoreliaColors.of(context).line),
                _TimeOffRow(
                  item: item,
                  schedule: schedule,
                  canManage: canManage,
                  busy: state.busyId != null,
                  cancelling: state.busyId == item.id,
                  onCancel: () => onCancel(item),
                ),
              ],
            ],
          ),
        ),
      ],
    );
    return [
      if (state.underWay.isNotEmpty)
        section(l10n.timeOffUnderWay, state.underWay),
      if (state.ahead.isNotEmpty)
        section('${l10n.timeOffAhead} · ${state.ahead.length}', state.ahead),
    ];
  }
}

class _Filter extends StatelessWidget {
  const _Filter({required this.state});

  final TimeOffSuccess state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final viewModel = context.read<TimeOffViewModel>();
    final busy = state.busyId != null;
    return Wrap(
      spacing: HoreliaSpacing.s8,
      runSpacing: HoreliaSpacing.s8,
      children: [
        HChip(
          label: l10n.timeOffAll,
          selected: state.filter == null,
          disabled: busy,
          onPressed: () => viewModel.setFilter(null),
        ),
        for (final member in state.schedule.staff)
          HChip(
            label: member.displayName,
            selected: state.filter == member.staffMemberId,
            disabled: busy,
            onPressed: () => viewModel.setFilter(member.staffMemberId),
          ),
      ],
    );
  }
}

class _TimeOffRow extends StatelessWidget {
  const _TimeOffRow({
    required this.item,
    required this.schedule,
    required this.canManage,
    required this.busy,
    required this.cancelling,
    required this.onCancel,
  });

  final TimeOff item;
  final SalonSchedule schedule;
  final bool canManage;
  final bool busy;
  final bool cancelling;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final name = schedule.staffById(item.staffMemberId)?.displayName ?? '';
    final what = timeOffKindWithArticle(l10n, item.kind);
    final reason = item.reason;
    return Padding(
      padding: const EdgeInsets.all(HoreliaSpacing.s16),
      child: Row(
        spacing: HoreliaSpacing.s12,
        children: [
          ExcludeSemantics(
            child: Container(
              width: timeOffAvatarSize,
              height: timeOffAvatarSize,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: colors.babyPink,
              ),
              child: Text(
                initialsOf(name),
                style: HoreliaTextStyles.label.copyWith(color: colors.plum),
              ),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: HoreliaSpacing.s4,
              children: [
                Wrap(
                  spacing: HoreliaSpacing.s8,
                  runSpacing: HoreliaSpacing.s4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      name,
                      style: HoreliaTextStyles.label.copyWith(
                        color: colors.ink,
                      ),
                    ),
                    HTag(label: timeOffKindName(l10n, item.kind)),
                    if (item.started)
                      HTag(
                        label: l10n.timeOffUnderWay,
                        tone: HTagTone.warning,
                        icon: HoreliaIcons.time,
                      ),
                  ],
                ),
                Text(
                  timeOffWhen(l10n, item, schedule.zone),
                  style: HoreliaTextStyles.body.copyWith(color: colors.ink),
                ),
                if (reason != null)
                  Row(
                    spacing: HoreliaSpacing.s4,
                    children: [
                      Icon(
                        HoreliaIcons.locked,
                        size: HoreliaSizes.iconSm,
                        color: colors.muted,
                      ),
                      Flexible(
                        child: Text(
                          l10n.timeOffReasonLine(reason),
                          style: HoreliaTextStyles.caption.copyWith(
                            color: colors.muted,
                          ),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
          if (canManage)
            Semantics(
              label: item.started
                  ? l10n.timeOffEndSemantic(what, name)
                  : l10n.timeOffCancelSemantic(what, name),
              button: true,
              excludeSemantics: true,
              child: HButton.text(
                label: item.started ? l10n.timeOffEnd : l10n.timeOffCancel,
                loading: cancelling,
                onPressed: busy ? null : onCancel,
              ),
            ),
        ],
      ),
    );
  }
}

/// "Lançar folga": beside the list on a wide screen, in its place on a
/// phone.
class _TimeOffPanel extends StatelessWidget {
  const _TimeOffPanel({
    required this.schedule,
    required this.form,
    required this.wide,
    required this.onSubmit,
  });

  final SalonSchedule schedule;
  final TimeOffForm form;
  final bool wide;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final viewModel = context.read<TimeOffViewModel>();
    return HSidePanel(
      title: l10n.timeOffAdd,
      closeLabel: l10n.timeOffClose,
      wide: wide,
      onClose: form.saving ? null : viewModel.closeForm,
      footer: HButton.primary(
        label: l10n.timeOffSave,
        expand: true,
        loading: form.saving,
        onPressed: form.saving ? null : onSubmit,
      ),
      child: _TimeOffFields(schedule: schedule, form: form),
    );
  }
}

class _TimeOffFields extends StatelessWidget {
  const _TimeOffFields({required this.schedule, required this.form});

  final SalonSchedule schedule;
  final TimeOffForm form;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final viewModel = context.read<TimeOffViewModel>();
    final draft = form.draft;
    final issues = form.issues;
    final enabled = !form.saving;
    Widget label(String text) =>
        Text(text, style: HoreliaTextStyles.label.copyWith(color: colors.ink));
    // Another professional clears the days: the fields start again.
    final fieldsKey = '${draft.staffMemberId}-${draft.allDay}';
    String? dayError({required bool missing}) =>
        missing ? l10n.hoursDateMissing : null;
    String? rangeError() {
      if (issues.contains(TimeOffIssue.endBeforeStart)) {
        return l10n.timeOffEndBefore;
      }
      if (issues.contains(TimeOffIssue.tooLong)) return l10n.timeOffTooLong;
      return null;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: HoreliaSpacing.s16,
      children: [
        label(l10n.timeOffStaff),
        if (schedule.staff.length == 1)
          Text(
            schedule.staff.single.displayName,
            style: HoreliaTextStyles.bodyLg.copyWith(color: colors.ink),
          )
        else
          Wrap(
            spacing: HoreliaSpacing.s8,
            runSpacing: HoreliaSpacing.s8,
            children: [
              for (final member in schedule.staff)
                HChip(
                  label: member.active
                      ? member.displayName
                      : l10n.timeOffStaffInactiveOption(member.displayName),
                  selected: draft.staffMemberId == member.staffMemberId,
                  disabled: !enabled,
                  onPressed: () => viewModel.selectStaff(member.staffMemberId),
                ),
            ],
          ),
        if (issues.contains(TimeOffIssue.staffMissing))
          ScheduleFieldError(l10n.timeOffStaffMissing),
        if (issues.contains(TimeOffIssue.staffInactive))
          ScheduleFieldError(l10n.scheduleRefusalStaffInactive),
        label(l10n.timeOffKindLabel),
        Wrap(
          spacing: HoreliaSpacing.s8,
          runSpacing: HoreliaSpacing.s8,
          children: [
            for (final kind in TimeOffKind.values)
              HChip(
                label: timeOffKindName(l10n, kind),
                selected: draft.kind == kind,
                disabled: !enabled,
                onPressed: () => viewModel.edit((d) => d.copyWith(kind: kind)),
              ),
          ],
        ),
        HSwitchRow(
          label: l10n.timeOffAllDay,
          value: draft.allDay,
          onChanged: enabled
              ? (allDay) => viewModel.edit((d) => d.copyWith(allDay: allDay))
              : null,
        ),
        KeyedSubtree(
          key: ValueKey(fieldsKey),
          child: Wrap(
            spacing: HoreliaSpacing.s12,
            runSpacing: HoreliaSpacing.s12,
            children: [
              SizedBox(
                width: scheduleDateFieldWidth,
                child: _DateField(
                  label: draft.allDay ? l10n.timeOffFrom : l10n.timeOffDay,
                  initial: draft.startsOn == null
                      ? ''
                      : dateInput(draft.startsOn!),
                  enabled: enabled,
                  error: dayError(
                    missing: issues.contains(TimeOffIssue.startMissing),
                  ),
                  onChanged: (day) => viewModel.edit((d) => d.withStart(day)),
                ),
              ),
              if (draft.allDay)
                SizedBox(
                  width: scheduleDateFieldWidth,
                  child: _DateField(
                    label: l10n.timeOffTo,
                    initial: draft.endsOn == null
                        ? ''
                        : dateInput(draft.endsOn!),
                    enabled: enabled,
                    error:
                        dayError(
                          missing: issues.contains(TimeOffIssue.endMissing),
                        ) ??
                        rangeError(),
                    onChanged: (day) => viewModel.edit((d) => d.withEnd(day)),
                  ),
                )
              else ...[
                SizedBox(
                  width: scheduleDateFieldWidth,
                  child: _TextInput(
                    label: l10n.timeOffStartTime,
                    initial: draft.startTime,
                    hint: l10n.timeOffTimeHint,
                    keyboardType: TextInputType.datetime,
                    enabled: enabled,
                    onChanged: (text) =>
                        viewModel.edit((d) => d.copyWith(startTime: text)),
                    error: issues.contains(TimeOffIssue.invalidTime)
                        ? l10n.timeOffTimeInvalid
                        : null,
                  ),
                ),
                SizedBox(
                  width: scheduleDateFieldWidth,
                  child: _TextInput(
                    label: l10n.timeOffEndTime,
                    initial: draft.endTime,
                    hint: l10n.timeOffTimeHint,
                    keyboardType: TextInputType.datetime,
                    enabled: enabled,
                    onChanged: (text) =>
                        viewModel.edit((d) => d.copyWith(endTime: text)),
                    error: rangeError(),
                  ),
                ),
              ],
            ],
          ),
        ),
        _TextInput(
          label: l10n.timeOffReason,
          labelSuffix: l10n.timeOffReasonOptional,
          initial: draft.reason,
          enabled: enabled,
          multiline: true,
          onChanged: (text) => viewModel.edit((d) => d.copyWith(reason: text)),
          error: issues.contains(TimeOffIssue.reasonTooLong)
              ? l10n.timeOffReasonTooLong
              : null,
          helper: l10n.timeOffReasonNote,
        ),
      ],
    );
  }
}

/// A day typed as "24/12/2026"; [onChanged] gets null while it cannot be
/// read.
class _DateField extends StatelessWidget {
  const _DateField({
    required this.label,
    required this.initial,
    required this.enabled,
    required this.onChanged,
    this.error,
  });

  final String label;
  final String initial;
  final bool enabled;
  final String? error;
  final ValueChanged<SalonDate?> onChanged;

  @override
  Widget build(BuildContext context) => _TextInput(
    label: label,
    initial: initial,
    hint: AppLocalizations.of(context).hoursDateHint,
    icon: HoreliaIcons.calendar,
    keyboardType: TextInputType.datetime,
    enabled: enabled,
    error: error,
    onChanged: (text) => onChanged(parseDateInput(text)),
  );
}

/// A text field that keeps what she types (its own controller), starting
/// from [initial].
class _TextInput extends StatefulWidget {
  const _TextInput({
    required this.label,
    required this.initial,
    required this.enabled,
    required this.onChanged,
    this.labelSuffix,
    this.hint,
    this.helper,
    this.error,
    this.icon,
    this.keyboardType,
    this.multiline = false,
  });

  final String label;
  final String? labelSuffix;
  final String initial;
  final String? hint;
  final String? helper;
  final String? error;
  final IconData? icon;
  final TextInputType? keyboardType;
  final bool multiline;
  final bool enabled;
  final ValueChanged<String> onChanged;

  @override
  State<_TextInput> createState() => _TextInputState();
}

class _TextInputState extends State<_TextInput> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initial,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => HTextField(
    label: widget.label,
    labelSuffix: widget.labelSuffix,
    controller: _controller,
    hintText: widget.hint,
    helperText: widget.helper,
    leadingIcon: widget.icon,
    keyboardType: widget.keyboardType,
    textCapitalization: widget.multiline
        ? TextCapitalization.sentences
        : TextCapitalization.none,
    maxLines: widget.multiline ? 2 : 1,
    enabled: widget.enabled,
    errorText: widget.error,
    onChanged: widget.onChanged,
  );
}

class _CancelDialog extends StatelessWidget {
  const _CancelDialog({
    required this.title,
    required this.message,
    required this.confirmLabel,
  });

  final String title;
  final String message;
  final String confirmLabel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    return Dialog(
      backgroundColor: colors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: HoreliaRadii.cardLgRadius,
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: scheduleStateMaxWidth),
        child: Padding(
          padding: const EdgeInsets.all(HoreliaSpacing.s24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: HoreliaSpacing.s16,
            children: [
              Semantics(
                header: true,
                child: Text(
                  title,
                  style: HoreliaTextStyles.titleMd.copyWith(color: colors.plum),
                ),
              ),
              Text(
                message,
                style: HoreliaTextStyles.body.copyWith(color: colors.ink),
              ),
              HButton.primary(
                label: confirmLabel,
                expand: true,
                onPressed: () => Navigator.of(context).pop(true),
              ),
              HButton.text(
                label: l10n.timeOffBack,
                onPressed: () => Navigator.of(context).pop(false),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
