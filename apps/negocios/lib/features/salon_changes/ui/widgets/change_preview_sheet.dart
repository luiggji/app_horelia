import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/di/injector.dart';
import 'package:horelia_negocios/app/l10n/formatters.dart';
import 'package:horelia_negocios/app/l10n/salon_refusals.dart';
import 'package:horelia_negocios/app/router/app_router.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_date.dart';
import 'package:horelia_negocios/features/agenda/domain/repositories/salon_agenda_repository.dart';
import 'package:horelia_negocios/features/agenda/ui/view_models/cancel_by_salon_state.dart';
import 'package:horelia_negocios/features/agenda/ui/view_models/cancel_by_salon_view_model.dart';
import 'package:horelia_negocios/features/salon_changes/domain/entities/change_preview.dart';
import 'package:horelia_negocios/features/salon_changes/domain/entities/hour_range.dart';
import 'package:horelia_negocios/features/salon_changes/domain/entities/schedule_change.dart';
import 'package:horelia_negocios/features/salon_changes/ui/view_models/change_preview_state.dart';
import 'package:horelia_negocios/features/salon_changes/ui/view_models/change_preview_view_model.dart';
import 'package:horelia_negocios/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// The words of one use of the sheet, from the feature that opens it.
@immutable
class ChangePreviewTexts {
  const ChangePreviewTexts({
    required this.title,
    required this.confirmLabel,
    required this.doneTitle,
    required this.directMessage,
    this.intro,
    this.refusedTitle,
    this.danger = false,
  });

  /// "Pausar Escova modelada?"
  final String title;

  /// What the change does, under the title.
  final String? intro;

  /// "Pausar serviço".
  final String confirmLabel;

  /// Title when the change will be refused ("Não dá para fechar nesses
  /// dias"); [title] when null.
  final String? refusedTitle;

  /// "Escova modelada está pausada", over the appointments to decide.
  final String doneTitle;

  /// The quick notice when it reached nothing and was made directly.
  final String directMessage;

  /// The confirmation in red, as "Desativar" (question 7 of the boards).
  final bool danger;
}

/// The widest the sheet grows on a wide screen.
const double changePreviewMaxWidth = 640;

/// Asks the preview of [change] and, unless it reaches nothing, shows the
/// sheet "O que muda" (NGW-16): a dialog on a wide screen, a sheet from the
/// bottom on a phone. [commit] makes the change on "Confirmar". True when
/// the change was made; reaching nothing, the quick notice
/// [ChangePreviewTexts.directMessage] says so.
Future<bool> showChangePreview(
  BuildContext context, {
  required String establishmentId,
  required ScheduleChange change,
  required CommitChange commit,
  required ChangePreviewTexts texts,
  required EstablishmentTimeZone zone,
}) async {
  final viewModel = getIt<ChangePreviewViewModel>(
    param1: (establishmentId: establishmentId, change: change, commit: commit),
  );
  unawaited(viewModel.open());
  final colors = HoreliaColors.of(context);
  Widget sheet(BuildContext sheetContext, {required bool wide}) =>
      BlocProvider.value(
        value: viewModel,
        child: ChangePreviewSheet(
          establishmentId: establishmentId,
          texts: texts,
          zone: zone,
          wide: wide,
          // The screen below may have left meanwhile (a deleted service
          // goes back to its list), taking the sheet with it.
          onClose: (made) {
            if (ModalRoute.of(sheetContext)?.isActive ?? false) {
              Navigator.of(sheetContext).pop(made);
            }
          },
        ),
      );
  final bool? made;
  if (HAgendaScale.isWide(context)) {
    made = await showDialog<bool>(
      context: context,
      barrierColor: colors.scrim,
      builder: (dialogContext) => Dialog(
        backgroundColor: colors.surface,
        shape: const RoundedRectangleBorder(
          borderRadius: HoreliaRadii.cardLgRadius,
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: changePreviewMaxWidth),
          child: sheet(dialogContext, wide: true),
        ),
      ),
    );
  } else {
    made = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      enableDrag: false,
      useSafeArea: true,
      backgroundColor: colors.surface,
      barrierColor: colors.scrim,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(HoreliaRadii.sheet),
        ),
      ),
      builder: (sheetContext) => sheet(sheetContext, wide: false),
    );
  }
  final direct =
      viewModel.state is ChangePreviewDone &&
      (viewModel.state as ChangePreviewDone).direct;
  await viewModel.close();
  if (direct && context.mounted) {
    HToast.show(context, message: texts.directMessage);
  }
  return made ?? false;
}

/// "Ter, 09/12" in the salon's calendar.
String previewDay(
  AppLocalizations l10n,
  DateTime instant,
  EstablishmentTimeZone zone,
) {
  final date = SalonDate.of(instant, zone);
  final short = l10n.weekdayShort('d${date.weekday}');
  final weekday = short.isEmpty
      ? short
      : short[0] + short.substring(1).toLowerCase();
  return l10n.previewDay(
    weekday,
    date.day.toString().padLeft(2, '0'),
    date.month.toString().padLeft(2, '0'),
  );
}

/// The content of the sheet "O que muda", following its ViewModel. Closing
/// (the X, Esc, "Voltar") waits while the change is being made (rule 13).
class ChangePreviewSheet extends StatefulWidget {
  const ChangePreviewSheet({
    required this.establishmentId,
    required this.texts,
    required this.zone,
    required this.wide,
    required this.onClose,
    super.key,
  });

  final String establishmentId;
  final ChangePreviewTexts texts;
  final EstablishmentTimeZone zone;
  final bool wide;

  /// Closes with whether the change was made.
  final ValueChanged<bool> onClose;

  @override
  State<ChangePreviewSheet> createState() => _ChangePreviewSheetState();
}

class _ChangePreviewSheetState extends State<ChangePreviewSheet> {
  bool _closing = false;

  /// Made directly, or made with nothing left to decide: the sheet has
  /// nothing more to show. Also when it was so before the sheet was built.
  void _closeWhenDone(ChangePreviewState state) {
    if (_closing) return;
    if (state case ChangePreviewDone(:final direct, :final preview)
        when direct || preview.appointments.isEmpty) {
      _closing = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.onClose(true);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final texts = widget.texts;
    final zone = widget.zone;
    final wide = widget.wide;
    final establishmentId = widget.establishmentId;
    final onClose = widget.onClose;
    return BlocBuilder<ChangePreviewViewModel, ChangePreviewState>(
      builder: (context, state) {
        _closeWhenDone(state);
        final busy = state is ChangePreviewConfirming;
        return PopScope(
          canPop: !busy,
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              wide ? HoreliaSpacing.s24 : HoreliaSpacing.s20,
              HoreliaSpacing.s20,
              wide ? HoreliaSpacing.s24 : HoreliaSpacing.s20,
              wide ? HoreliaSpacing.s24 : HoreliaSpacing.bottomAction(context),
            ),
            child: switch (state) {
              // Reaching nothing it is made at once: the sheet only waits.
              ChangePreviewLoading() ||
              ChangePreviewConfirming(
                preview: ChangePreview(reachesNothing: true),
              ) ||
              ChangePreviewDone(direct: true) => const _Loading(),
              ChangePreviewFailure() => _PreviewFailure(
                state: state,
                onClose: () => onClose(false),
              ),
              ChangePreviewReady(:final preview) ||
              ChangePreviewConfirming(:final preview) => _Ready(
                preview: preview,
                state: state,
                texts: texts,
                zone: zone,
                establishmentId: establishmentId,
                onClose: () => onClose(false),
              ),
              ChangePreviewDone(:final preview) => _Done(
                preview: preview,
                texts: texts,
                zone: zone,
                establishmentId: establishmentId,
                wide: wide,
                onClose: () => onClose(true),
              ),
            },
          ),
        );
      },
    );
  }
}

class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: HoreliaSpacing.s32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: HoreliaSpacing.s16,
        children: [
          HBrandLoader(size: 56, semanticLabel: l10n.previewLoading),
          ExcludeSemantics(
            child: Text(
              l10n.previewLoading,
              style: HoreliaTextStyles.body.copyWith(
                color: HoreliaColors.of(context).muted,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PreviewFailure extends StatelessWidget {
  const _PreviewFailure({required this.state, required this.onClose});

  final ChangePreviewFailure state;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SingleChildScrollView(
      child: HStateView(
        icon: state.offline ? HoreliaIcons.offline : HoreliaIcons.error,
        title: state.offline
            ? l10n.errorOfflineTitle
            : l10n.previewFailureTitle,
        message: state.offline
            ? l10n.errorOfflineMessage
            : l10n.previewFailureMessage,
        actionLabel: l10n.previewRetry,
        onAction: () =>
            unawaited(context.read<ChangePreviewViewModel>().retry()),
        secondaryLabel: l10n.previewBack,
        onSecondary: onClose,
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.title, required this.onClose});

  final String title;

  /// Null while the change is being made.
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Semantics(
            header: true,
            child: Text(
              title,
              style: HoreliaTextStyles.titleLg.copyWith(color: colors.plum),
            ),
          ),
        ),
        HIconButton(
          icon: HoreliaIcons.close,
          label: l10n.previewCloseSemantic,
          disabled: onClose == null,
          onPressed: onClose ?? () {},
        ),
      ],
    );
  }
}

class _Ready extends StatelessWidget {
  const _Ready({
    required this.preview,
    required this.state,
    required this.texts,
    required this.zone,
    required this.establishmentId,
    required this.onClose,
  });

  final ChangePreview preview;
  final ChangePreviewState state;
  final ChangePreviewTexts texts;
  final EstablishmentTimeZone zone;
  final String establishmentId;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final busy = state is ChangePreviewConfirming;
    final ready = state is ChangePreviewReady
        ? state as ChangePreviewReady
        : null;
    final failure = ready?.failure;
    final refused = preview.refused;
    void seeAgenda() =>
        AgendaRoute(establishmentId: establishmentId).go(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Header(
          title: refused ? (texts.refusedTitle ?? texts.title) : texts.title,
          onClose: busy ? null : onClose,
        ),
        Flexible(
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(top: HoreliaSpacing.s12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: HoreliaSpacing.s16,
              children: [
                if (ready?.changedMeanwhile ?? false)
                  HAlert(
                    tone: HAlertTone.warning,
                    lead: l10n.agendaConflictChanged,
                    message: l10n.agendaConflictChangedHint,
                    announce: true,
                  ),
                if (texts.intro != null && !refused)
                  Text(
                    texts.intro!,
                    style: HoreliaTextStyles.body.copyWith(color: colors.ink),
                  ),
                for (final line in preview.lines)
                  if (line case RefusalLine(:final code))
                    Text(
                      salonRefusalLine(l10n, ConflictFailure(code: code)),
                      style: HoreliaTextStyles.body.copyWith(color: colors.ink),
                    )
                  else if (line case BlockingAppointmentsLine())
                    Text(
                      l10n.agendaConflictRefusal,
                      style: HoreliaTextStyles.body.copyWith(color: colors.ink),
                    ),
                // A price change only says how many (FR-012).
                if (preview.appointmentsCount > 0 &&
                    preview.kind != ChangeKind.serviceUpdate)
                  _AppointmentsBox(
                    preview: preview,
                    zone: zone,
                    onSeeAgenda: busy ? null : seeAgenda,
                  ),
                for (final line in preview.lines) ?_otherLine(context, line),
                if (preview.schedules.isNotEmpty) _Schedules(preview: preview),
                if (!refused &&
                    preview.appointments.isNotEmpty &&
                    preview.kind != ChangeKind.serviceUpdate)
                  HAlert(message: l10n.previewKeptNote),
                if (failure != null)
                  HAlert(
                    tone: HAlertTone.error,
                    message: salonRefusalLine(l10n, failure),
                    announce: true,
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: HoreliaSpacing.s20),
        if (refused) ...[
          HButton.primary(
            label: l10n.previewUnderstood,
            expand: true,
            onPressed: onClose,
          ),
          const SizedBox(height: HoreliaSpacing.s8),
          HButton.text(
            label: l10n.previewSeeAgenda,
            leadingIcon: HoreliaIcons.external,
            expand: true,
            onPressed: seeAgenda,
          ),
        ] else ...[
          HButton.primary(
            label: texts.confirmLabel,
            expand: true,
            danger: texts.danger,
            loading: busy,
            onPressed: busy
                ? null
                : () => unawaited(
                    context.read<ChangePreviewViewModel>().confirm(),
                  ),
          ),
          const SizedBox(height: HoreliaSpacing.s8),
          HButton.text(
            label: l10n.previewBack,
            expand: true,
            onPressed: busy ? null : onClose,
          ),
        ],
      ],
    );
  }

  Widget? _otherLine(BuildContext context, PreviewLine line) {
    final l10n = AppLocalizations.of(context);
    final style = HoreliaTextStyles.body.copyWith(
      color: HoreliaColors.of(context).ink,
    );
    return switch (line) {
      KeptPriceLine(:final count) => Text(
        l10n.servicePriceChangePreview(count),
        style: style,
      ),
      ReleasedLine(:final count) => Text(
        l10n.previewReleased(count),
        style: style,
      ),
      ServicesWithoutStaffLine(:final names) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: HoreliaSpacing.s4,
        children: [
          for (final name in names)
            Text(l10n.staffNobodyElse(name), style: style),
        ],
      ),
      TrimmedSchedulesLine(:final names) => Text(
        l10n.previewTrimmed(names.join(', ')),
        style: style,
      ),
      _ => null,
    };
  }
}

/// The number and the list of the appointments reached, with "e mais 12"
/// leading to the agenda.
class _AppointmentsBox extends StatelessWidget {
  const _AppointmentsBox({
    required this.preview,
    required this.zone,
    required this.onSeeAgenda,
    this.trailing,
  });

  final ChangePreview preview;
  final EstablishmentTimeZone zone;
  final VoidCallback? onSeeAgenda;

  /// What goes at the end of each row, after the change is made.
  final Widget Function(AffectedAppointment appointment)? trailing;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final count = preview.appointmentsCount;
    final headline = switch (preview.kind) {
      ChangeKind.serviceUpdate => null,
      _ when preview.blocking => l10n.previewBlockingAppointments(count),
      _ => l10n.previewKeptAppointments(count),
    };
    return Container(
      decoration: BoxDecoration(
        borderRadius: HoreliaRadii.cardRadius,
        border: Border.all(color: colors.line),
      ),
      padding: const EdgeInsets.all(HoreliaSpacing.s16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (headline != null && trailing == null)
            Semantics(
              label: '$count $headline',
              excludeSemantics: true,
              child: Row(
                spacing: HoreliaSpacing.s12,
                children: [
                  Text(
                    '$count',
                    style: HoreliaTextStyles.titleLg.copyWith(
                      color: colors.plum,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      headline,
                      style: HoreliaTextStyles.label.copyWith(
                        color: colors.ink,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          for (final (index, appointment) in preview.appointments.indexed) ...[
            if (index > 0 || (headline != null && trailing == null))
              Divider(height: HoreliaSpacing.s20, color: colors.line),
            _AppointmentRow(
              appointment: appointment,
              zone: zone,
              trailing: trailing?.call(appointment),
            ),
          ],
          if (preview.notListed > 0) ...[
            const SizedBox(height: HoreliaSpacing.s8),
            Align(
              alignment: Alignment.centerLeft,
              child: HButton.text(
                label:
                    '${l10n.previewMore(preview.notListed)} · '
                    '${l10n.previewSeeAgenda}',
                onPressed: onSeeAgenda,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _AppointmentRow extends StatelessWidget {
  const _AppointmentRow({
    required this.appointment,
    required this.zone,
    this.trailing,
  });

  final AffectedAppointment appointment;
  final EstablishmentTimeZone zone;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final day = previewDay(l10n, appointment.startsAt, zone);
    final time = formatInstant(appointment.startsAt, zone);
    final services = appointment.services.join(', ');
    final when = Semantics(
      label: l10n.previewAppointmentSemantic(
        day,
        time,
        appointment.clientLabel,
        services,
        appointment.staffDisplayName,
      ),
      excludeSemantics: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: HoreliaSpacing.s16,
        children: [
          SizedBox(
            width: 96,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  day,
                  style: HoreliaTextStyles.label.copyWith(color: colors.ink),
                ),
                Text(
                  time,
                  style: HoreliaTextStyles.caption.copyWith(
                    color: colors.muted,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  appointment.clientLabel,
                  style: HoreliaTextStyles.label.copyWith(color: colors.ink),
                ),
                Text(
                  l10n.previewServiceWith(
                    services,
                    appointment.staffDisplayName,
                  ),
                  style: HoreliaTextStyles.caption.copyWith(
                    color: colors.muted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
    if (trailing == null) return when;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: HoreliaSpacing.s8,
      children: [when, trailing!],
    );
  }
}

/// Work schedules before and after (choice 3B).
class _Schedules extends StatelessWidget {
  const _Schedules({required this.preview});

  final ChangePreview preview;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    String line(HourRange range) {
      final day = l10n.weekdayShort('d${range.weekday}');
      return '$day ${range.range.start.value}–${range.range.end.value}';
    }

    String week(List<HourRange> ranges) => ranges.map(line).join(' · ');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: HoreliaSpacing.s12,
      children: [
        for (final schedule in preview.schedules)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                schedule.displayName,
                style: HoreliaTextStyles.label.copyWith(color: colors.ink),
              ),
              Text(
                '${l10n.previewScheduleBefore}: ${week(schedule.before)}',
                style: HoreliaTextStyles.caption.copyWith(color: colors.muted),
              ),
              Text(
                '${l10n.previewScheduleAfter}: ${week(schedule.after)}',
                style: HoreliaTextStyles.caption.copyWith(color: colors.ink),
              ),
            ],
          ),
      ],
    );
  }
}

/// After confirming: each appointment reached with "Cancelar com aviso",
/// and the way to "Para decidir".
class _Done extends StatelessWidget {
  const _Done({
    required this.preview,
    required this.texts,
    required this.zone,
    required this.establishmentId,
    required this.wide,
    required this.onClose,
  });

  final ChangePreview preview;
  final ChangePreviewTexts texts;
  final EstablishmentTimeZone zone;
  final String establishmentId;
  final bool wide;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Header(title: texts.doneTitle, onClose: onClose),
        Flexible(
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(top: HoreliaSpacing.s12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: HoreliaSpacing.s16,
              children: [
                Text(
                  l10n.previewDoneIntro,
                  style: HoreliaTextStyles.body.copyWith(color: colors.ink),
                ),
                _AppointmentsBox(
                  preview: preview,
                  zone: zone,
                  onSeeAgenda: () =>
                      AgendaRoute(establishmentId: establishmentId).go(context),
                  trailing: (appointment) => _CancelWithNotice(
                    key: ValueKey('cancel-${appointment.appointmentId}'),
                    establishmentId: establishmentId,
                    appointment: appointment,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: HoreliaSpacing.s20),
        Wrap(
          alignment: WrapAlignment.end,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: HoreliaSpacing.s16,
          runSpacing: HoreliaSpacing.s8,
          children: [
            HButton.text(
              label: l10n.previewSeeToDecide,
              onPressed: () =>
                  ToDecideRoute(establishmentId: establishmentId).go(context),
            ),
            HButton.primary(label: l10n.previewClose, onPressed: onClose),
          ],
        ),
      ],
    );
  }
}

/// "Remarcar" (spec 008, T086), which goes to the reschedule by the salon
/// (NGW-26), and "Cancelar com aviso" of one appointment, with the reason
/// the agenda asks for (spec 005, FR-025), by the cancellation of the agenda.
class _CancelWithNotice extends StatefulWidget {
  const _CancelWithNotice({
    required this.establishmentId,
    required this.appointment,
    super.key,
  });

  final String establishmentId;
  final AffectedAppointment appointment;

  @override
  State<_CancelWithNotice> createState() => _CancelWithNoticeState();
}

class _CancelWithNoticeState extends State<_CancelWithNotice> {
  CancelBySalonViewModel? _viewModel;
  final TextEditingController _reason = TextEditingController();

  @override
  void dispose() {
    unawaited(_viewModel?.close());
    _reason.dispose();
    super.dispose();
  }

  void _open() => setState(
    () => _viewModel = getIt<CancelBySalonViewModel>(
      param1: widget.appointment.appointmentId,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final viewModel = _viewModel;
    if (viewModel == null) {
      void reschedule() => RescheduleRoute(
        establishmentId: widget.establishmentId,
        appointmentId: widget.appointment.appointmentId,
      ).go(context);
      return Wrap(
        alignment: WrapAlignment.end,
        spacing: HoreliaSpacing.s8,
        runSpacing: HoreliaSpacing.s8,
        children: [
          Semantics(
            label: l10n.previewRescheduleSemantic(
              widget.appointment.clientLabel,
            ),
            button: true,
            excludeSemantics: true,
            onTap: reschedule,
            child: HButton.outline(
              label: l10n.detailReschedule,
              size: HButtonSize.compact,
              onPressed: reschedule,
            ),
          ),
          Semantics(
            label: l10n.previewCancelSemantic(widget.appointment.clientLabel),
            button: true,
            excludeSemantics: true,
            onTap: _open,
            child: HButton.outline(
              label: l10n.previewCancelWithNotice,
              size: HButtonSize.compact,
              onPressed: _open,
            ),
          ),
        ],
      );
    }
    return BlocBuilder<CancelBySalonViewModel, CancelBySalonState>(
      bloc: viewModel,
      builder: (context, state) => switch (state) {
        CancelDone() => Align(
          alignment: Alignment.centerRight,
          child: HTag(
            label: l10n.previewCancelled,
            tone: HTagTone.neutral,
            icon: HoreliaIcons.selected,
          ),
        ),
        CancelEditing() || CancelSending() => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: HoreliaSpacing.s8,
          children: [
            HTextField(
              label: l10n.cancelReasonLabel,
              helperText: l10n.cancelReasonHelp,
              controller: _reason,
              enabled: state is CancelEditing,
              onChanged: viewModel.edit,
              errorText: switch (state) {
                CancelEditing(:final failure?) =>
                  failure is ConflictFailure &&
                          failure.code == SalonConflictCodes.reasonRequired
                      ? l10n.cancelReasonRequired
                      : salonRefusalLine(l10n, failure),
                _ => null,
              },
            ),
            Align(
              alignment: Alignment.centerRight,
              child: HButton.primary(
                label: l10n.cancelConfirm,
                danger: true,
                size: HButtonSize.compact,
                loading: state is CancelSending,
                onPressed: state is CancelSending
                    ? null
                    : () => unawaited(viewModel.submit()),
              ),
            ),
          ],
        ),
      },
    );
  }
}
