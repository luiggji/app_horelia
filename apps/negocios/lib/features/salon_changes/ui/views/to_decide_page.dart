import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/di/injector.dart';
import 'package:horelia_negocios/app/l10n/formatters.dart';
import 'package:horelia_negocios/app/l10n/salon_refusals.dart';
import 'package:horelia_negocios/app/router/app_router.dart';
import 'package:horelia_negocios/app/salon/salon_shell_view_model.dart';
import 'package:horelia_negocios/app/widgets/negocios_top_bar.dart';
import 'package:horelia_negocios/app/widgets/salon_shell.dart';
import 'package:horelia_negocios/features/access/domain/entities/membership.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_agenda.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_date.dart';
import 'package:horelia_negocios/features/agenda/domain/repositories/salon_agenda_repository.dart';
import 'package:horelia_negocios/features/salon_changes/domain/entities/flagged_appointment.dart';
import 'package:horelia_negocios/features/salon_changes/ui/view_models/to_decide_state.dart';
import 'package:horelia_negocios/features/salon_changes/ui/view_models/to_decide_view_model.dart';
import 'package:horelia_negocios/features/salon_changes/ui/widgets/change_preview_sheet.dart';
import 'package:horelia_negocios/features/schedule/ui/schedule_texts.dart';
import 'package:horelia_negocios/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// Widest the list grows.
const double toDecideMaxWidth = 1120;

/// Widest the sheet "Cancelar horário" grows on a wide screen.
const double toDecideSheetMaxWidth = 440;

/// Width of the column with the time, on a wide screen.
const double _timeColumnWidth = 64;

/// The order of the marks in the filter and on a row.
const List<AppointmentFlag> _flagOrder = [
  AppointmentFlag.staffInactive,
  AppointmentFlag.outsideSchedule,
  AppointmentFlag.serviceUnavailable,
  AppointmentFlag.staffServiceRemoved,
];

/// The name of a mark on a row (`V2-NGW-17-*`).
String toDecideFlagLabel(AppLocalizations l10n, AppointmentFlag flag) =>
    switch (flag) {
      AppointmentFlag.staffInactive => l10n.toDecideFlagStaffInactive,
      AppointmentFlag.outsideSchedule => l10n.toDecideFlagOutsideSchedule,
      AppointmentFlag.serviceUnavailable => l10n.toDecideFlagServiceUnavailable,
      AppointmentFlag.staffServiceRemoved =>
        l10n.toDecideFlagStaffServiceRemoved,
      _ => '',
    };

/// The name of a mark in the filter, shorter for "Não faz mais".
String _filterLabel(AppLocalizations l10n, AppointmentFlag flag) =>
    flag == AppointmentFlag.staffServiceRemoved
    ? l10n.toDecideFilterStaffServiceRemoved
    : toDecideFlagLabel(l10n, flag);

/// NGW-17, "Para decidir" (`V2-NGW-17-*`, P1-B): the future booked times a
/// change of the salon left with a mark, by day, in the salon's zone, with
/// the filter by mark, "Manter" (it leaves the list) and "Cancelar com
/// aviso" (the sheet of NGW-04, with the reason). For the owner and the
/// management; any other role, or a salon not hers, reads "não
/// encontrada". A closed salon only shows the list.
class ToDecidePage extends StatelessWidget {
  const ToDecidePage({required this.establishmentId, super.key});

  final String establishmentId;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) {
      final viewModel = getIt<ToDecideViewModel>(param1: establishmentId);
      unawaited(viewModel.load());
      return viewModel;
    },
    child: _ToDecideScreen(establishmentId: establishmentId),
  );
}

class _ToDecideScreen extends StatelessWidget {
  const _ToDecideScreen({required this.establishmentId});

  final String establishmentId;

  void _listen(BuildContext context, ToDecideState state) {
    final l10n = AppLocalizations.of(context);
    final (outcome, failure) = switch (state) {
      ToDecideSuccess(:final outcome, :final failure, :final busyId)
          when busyId == null =>
        (outcome, failure),
      ToDecideEmpty(:final outcome) => (outcome, null),
      _ => (null, null),
    };
    switch (outcome) {
      case ToDecideOutcome.kept:
        HToast.show(context, message: l10n.toDecideKept);
      case ToDecideOutcome.cancelled:
        HToast.show(context, message: l10n.toDecideCancelled);
      case ToDecideOutcome.resolvedElsewhere:
        unawaited(
          SemanticsService.sendAnnouncement(
            View.of(context),
            '${l10n.toDecideResolvedLead} ${l10n.toDecideResolvedMessage}',
            Directionality.of(context),
          ),
        );
      case null:
        // A failed "Manter" says why (a failed cancellation says it in its
        // sheet, which is still open).
        if (failure != null) {
          HToast.show(context, message: salonRefusalLine(l10n, failure));
        }
    }
  }

  @override
  Widget build(BuildContext context) =>
      BlocConsumer<ToDecideViewModel, ToDecideState>(
        listener: _listen,
        builder: (context, state) {
          final viewModel = context.read<ToDecideViewModel>();
          return SalonShell(
            establishmentId: establishmentId,
            section: NegociosSection.toDecide,
            toDecide: viewModel.total,
            locked: viewModel.busy,
            child: switch (state) {
              ToDecideLoading() => const _Loading(),
              ToDecideFailure() => _FailureView(state: state),
              ToDecideEmpty(:final outcome) => _EmptyView(
                resolvedElsewhere: outcome == ToDecideOutcome.resolvedElsewhere,
              ),
              ToDecideSuccess() => _ToDecideList(
                state: state,
                establishmentId: establishmentId,
              ),
            },
          );
        },
      );
}

class _Centered extends StatelessWidget {
  const _Centered({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(HoreliaSpacing.s20),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: child,
      ),
    ),
  );
}

class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Semantics(
      label: l10n.toDecideLoading,
      liveRegion: true,
      excludeSemantics: true,
      child: ListView(
        padding: const EdgeInsets.all(HoreliaSpacing.s24),
        children: [
          for (var i = 0; i < 3; i++)
            const Padding(
              padding: EdgeInsets.only(bottom: HoreliaSpacing.s20),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: HoreliaSpacing.s8,
                      children: [
                        HSkeleton(width: 160),
                        HSkeleton(width: 240, height: 12),
                      ],
                    ),
                  ),
                  HSkeleton(width: 96, height: 32),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _FailureView extends StatelessWidget {
  const _FailureView({required this.state});

  final ToDecideFailure state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // A salon not hers, or a role that does not decide (the professional),
    // opened by its address (rule 15): "não encontrada", with the way out.
    if (state.failure case NotFoundFailure() || PermissionFailure()) {
      return _Centered(
        child: HStateView(
          icon: HoreliaIcons.search,
          title: l10n.notFoundTitle,
          message: l10n.notFoundMessage,
          actionLabel: l10n.notFoundAction,
          onAction: () => const EstablishmentsRoute(list: true).go(context),
        ),
      );
    }
    return _Centered(
      child: HStateView(
        icon: state.offline ? HoreliaIcons.offline : HoreliaIcons.error,
        title: state.offline ? l10n.errorOfflineTitle : l10n.errorGenericTitle,
        message: state.offline
            ? l10n.toDecideOfflineMessage
            : l10n.errorGenericMessage,
        actionLabel: l10n.previewRetry,
        onAction: () => unawaited(context.read<ToDecideViewModel>().retry()),
      ),
    );
  }
}

class _EmptyView extends StatelessWidget {
  const _EmptyView({required this.resolvedElsewhere});

  final bool resolvedElsewhere;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _Centered(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: HoreliaSpacing.s16,
        children: [
          if (resolvedElsewhere) const _ResolvedElsewhere(),
          HStateView(
            icon: HoreliaIcons.selected,
            title: l10n.toDecideEmptyTitle,
            message: l10n.toDecideEmptyMessage,
          ),
        ],
      ),
    );
  }
}

/// "Este horário já foi resolvido": someone else of the salon acted first
/// and the list was read again (rule 17).
class _ResolvedElsewhere extends StatelessWidget {
  const _ResolvedElsewhere();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return HAlert(
      lead: l10n.toDecideResolvedLead,
      message: l10n.toDecideResolvedMessage,
    );
  }
}

class _ToDecideList extends StatelessWidget {
  const _ToDecideList({required this.state, required this.establishmentId});

  final ToDecideSuccess state;
  final String establishmentId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final wide = HAgendaScale.isWide(context);
    final list = state.list;
    final zone = list.zone;
    // The salon's situation, from the shell: a closed salon only reads
    // (FR-005); the database refuses anyway (`establishment_closed`).
    final closed = context.select<SalonShellViewModel, bool>(
      (shell) => shell.state?.status == EstablishmentStatus.closed,
    );
    final shown = list.withFlag(state.filter);
    final days = <SalonDate, List<FlaggedAppointment>>{};
    for (final appointment in shown) {
      days
          .putIfAbsent(SalonDate.of(appointment.startsAt, zone), () => [])
          .add(appointment);
    }
    final busy = state.busyId != null;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        wide ? HoreliaSpacing.s24 : HoreliaSpacing.s20,
        HoreliaSpacing.s24,
        wide ? HoreliaSpacing.s24 : HoreliaSpacing.s20,
        HoreliaSpacing.bottomAction(context),
      ),
      child: Align(
        alignment: AlignmentDirectional.topStart,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: toDecideMaxWidth),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                header: true,
                child: Text(
                  l10n.navToDecide,
                  style: HoreliaTextStyles.titleMd.copyWith(color: colors.plum),
                ),
              ),
              const SizedBox(height: HoreliaSpacing.s4),
              Text(
                wide ? l10n.toDecideIntro : l10n.toDecideIntroShort,
                style: HoreliaTextStyles.body.copyWith(color: colors.muted),
              ),
              const SizedBox(height: HoreliaSpacing.s4),
              Text(
                l10n.hoursTimeZone(zoneLabel(l10n, zone)),
                style: HoreliaTextStyles.caption.copyWith(color: colors.muted),
              ),
              if (state.outcome == ToDecideOutcome.resolvedElsewhere) ...[
                const SizedBox(height: HoreliaSpacing.s16),
                const _ResolvedElsewhere(),
              ],
              const SizedBox(height: HoreliaSpacing.s16),
              _Filters(list: list, selected: state.filter, enabled: !busy),
              for (final MapEntry(key: day, value: rows) in days.entries) ...[
                const SizedBox(height: HoreliaSpacing.s20),
                Semantics(
                  header: true,
                  child: Text(
                    previewDay(l10n, rows.first.startsAt, zone),
                    style: HoreliaTextStyles.label.copyWith(color: colors.ink),
                  ),
                ),
                const SizedBox(height: HoreliaSpacing.s8),
                _DayCard(
                  key: ValueKey('day-$day'),
                  establishmentId: establishmentId,
                  rows: rows,
                  zone: zone,
                  wide: wide,
                  busyId: state.busyId,
                  action: state.action,
                  actions: !closed,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// "Todos 7", then each mark the list carries, with its number.
class _Filters extends StatelessWidget {
  const _Filters({
    required this.list,
    required this.selected,
    required this.enabled,
  });

  final FlaggedAppointments list;
  final AppointmentFlag? selected;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final viewModel = context.read<ToDecideViewModel>();
    Widget chip(String label, int count, AppointmentFlag? flag) => Semantics(
      label: l10n.toDecideFilterSemantic(label, count),
      selected: selected == flag,
      button: true,
      excludeSemantics: true,
      onTap: enabled ? () => viewModel.select(flag) : null,
      child: HChip(
        label: l10n.toDecideFilterChip(label, count),
        selected: selected == flag,
        disabled: !enabled,
        onPressed: enabled ? () => viewModel.select(flag) : null,
      ),
    );
    return Semantics(
      container: true,
      label: l10n.toDecideFilterLabel,
      explicitChildNodes: true,
      child: Wrap(
        spacing: HoreliaSpacing.s8,
        runSpacing: HoreliaSpacing.s8,
        children: [
          chip(l10n.toDecideFilterAll, list.total, null),
          for (final flag in _flagOrder)
            if (list.countOf(flag) case final count when count > 0)
              chip(_filterLabel(l10n, flag), count, flag),
        ],
      ),
    );
  }
}

/// The times of one day, in a card.
class _DayCard extends StatelessWidget {
  const _DayCard({
    required this.establishmentId,
    required this.rows,
    required this.zone,
    required this.wide,
    required this.busyId,
    required this.action,
    required this.actions,
    super.key,
  });

  final String establishmentId;
  final List<FlaggedAppointment> rows;
  final EstablishmentTimeZone zone;
  final bool wide;
  final String? busyId;
  final ToDecideAction? action;

  /// False in a closed salon: the actions are hidden.
  final bool actions;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: HoreliaRadii.cardLgRadius,
        boxShadow: HoreliaShadows.card,
      ),
      child: Column(
        children: [
          for (final (index, row) in rows.indexed) ...[
            if (index > 0) Divider(height: 1, color: colors.line),
            _Row(
              key: ValueKey('to-decide-${row.appointmentId}'),
              establishmentId: establishmentId,
              appointment: row,
              zone: zone,
              wide: wide,
              busy: busyId == row.appointmentId,
              action: busyId == row.appointmentId ? action : null,
              locked: busyId != null,
              actions: actions,
            ),
          ],
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.establishmentId,
    required this.appointment,
    required this.zone,
    required this.wide,
    required this.busy,
    required this.action,
    required this.locked,
    required this.actions,
    super.key,
  });

  final String establishmentId;
  final FlaggedAppointment appointment;
  final EstablishmentTimeZone zone;
  final bool wide;

  /// This time is being kept or cancelled.
  final bool busy;
  final ToDecideAction? action;

  /// Another action is being sent: this row waits (rule 13).
  final bool locked;
  final bool actions;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final time = formatInstant(appointment.startsAt, zone);
    final services = appointment.services.join(', ');
    final detail = appointment.staffNames.isEmpty
        ? services
        : l10n.previewServiceWith(services, appointment.staffNames.join(', '));
    final marks = [
      for (final flag in _flagOrder)
        if (appointment.flags.contains(flag)) flag,
    ];
    final ink = busy ? colors.muted : colors.ink;
    final summary = Semantics(
      label: l10n.toDecideRowSemantic(
        previewDay(l10n, appointment.startsAt, zone),
        time,
        appointment.clientLabel,
        detail,
        [for (final flag in marks) toDecideFlagLabel(l10n, flag)].join(', '),
      ),
      excludeSemantics: true,
      child: wide
          ? Row(
              children: [
                SizedBox(
                  width: _timeColumnWidth,
                  child: Text(
                    time,
                    style: HoreliaTextStyles.body.copyWith(
                      color: ink,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Expanded(
                  child: _Who(
                    client: appointment.clientLabel,
                    detail: detail,
                    ink: ink,
                  ),
                ),
                _Marks(flags: marks),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: HoreliaSpacing.s4,
              children: [
                Text(
                  '$time  ${appointment.clientLabel}',
                  style: HoreliaTextStyles.body.copyWith(
                    color: ink,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  detail,
                  style: HoreliaTextStyles.caption.copyWith(
                    color: colors.muted,
                  ),
                ),
                _Marks(flags: marks),
              ],
            ),
    );
    final buttons = actions
        ? _Actions(
            establishmentId: establishmentId,
            appointment: appointment,
            zone: zone,
            busy: busy,
            action: action,
            locked: locked,
            wide: wide,
          )
        : null;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: HoreliaSpacing.s20,
        vertical: HoreliaSpacing.s12,
      ),
      child: wide
          ? Row(
              spacing: HoreliaSpacing.s16,
              children: [
                Expanded(child: summary),
                ?buttons,
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: HoreliaSpacing.s12,
              children: [summary, ?buttons],
            ),
    );
  }
}

class _Who extends StatelessWidget {
  const _Who({required this.client, required this.detail, required this.ink});

  final String client;
  final String detail;
  final Color ink;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: HoreliaSpacing.s2,
      children: [
        Text(
          client,
          style: HoreliaTextStyles.body.copyWith(
            color: ink,
            fontWeight: FontWeight.w600,
          ),
        ),
        Text(
          detail,
          style: HoreliaTextStyles.caption.copyWith(color: colors.muted),
        ),
      ],
    );
  }
}

class _Marks extends StatelessWidget {
  const _Marks({required this.flags});

  final List<AppointmentFlag> flags;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Wrap(
      spacing: HoreliaSpacing.s8,
      runSpacing: HoreliaSpacing.s4,
      children: [
        for (final flag in flags)
          HTag(label: toDecideFlagLabel(l10n, flag), tone: HTagTone.warning),
      ],
    );
  }
}

/// "Manter" and "Cancelar com aviso" of one time.
class _Actions extends StatelessWidget {
  const _Actions({
    required this.establishmentId,
    required this.appointment,
    required this.zone,
    required this.busy,
    required this.action,
    required this.locked,
    required this.wide,
  });

  final String establishmentId;
  final FlaggedAppointment appointment;
  final EstablishmentTimeZone zone;
  final bool busy;
  final ToDecideAction? action;
  final bool locked;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final viewModel = context.read<ToDecideViewModel>();
    if (busy && action == ToDecideAction.cancelling) {
      return Semantics(
        liveRegion: true,
        child: HButton.primary(
          label: l10n.toDecideCancelling,
          danger: true,
          loading: true,
          size: HButtonSize.compact,
          onPressed: null,
        ),
      );
    }
    final keeping = busy && action == ToDecideAction.keeping;
    final keep = Semantics(
      label: keeping
          ? l10n.toDecideKeeping
          : l10n.toDecideKeepSemantic(appointment.clientLabel),
      button: true,
      enabled: !locked,
      excludeSemantics: true,
      onTap: locked
          ? null
          : () => unawaited(viewModel.keep(appointment.appointmentId)),
      child: HButton.outline(
        label: l10n.toDecideKeep,
        size: HButtonSize.compact,
        loading: keeping,
        onPressed: locked
            ? null
            : () => unawaited(viewModel.keep(appointment.appointmentId)),
      ),
    );
    // "Remarcar" (spec 008, T086): the reschedule by the salon (NGW-26),
    // which checks the time again and has its own way back.
    void reschedule() => RescheduleRoute(
      establishmentId: establishmentId,
      appointmentId: appointment.appointmentId,
    ).go(context);
    final move = Semantics(
      label: l10n.previewRescheduleSemantic(appointment.clientLabel),
      button: true,
      enabled: !locked,
      excludeSemantics: true,
      onTap: locked ? null : reschedule,
      child: HButton.outline(
        label: l10n.detailReschedule,
        size: HButtonSize.compact,
        onPressed: locked ? null : reschedule,
      ),
    );
    final cancel = Semantics(
      label: l10n.previewCancelSemantic(appointment.clientLabel),
      button: true,
      enabled: !locked,
      excludeSemantics: true,
      onTap: locked ? null : () => unawaited(_openCancel(context)),
      child: HButton.outline(
        label: l10n.previewCancelWithNotice,
        size: HButtonSize.compact,
        onPressed: locked ? null : () => unawaited(_openCancel(context)),
      ),
    );
    return wide
        ? Row(
            mainAxisSize: MainAxisSize.min,
            spacing: HoreliaSpacing.s8,
            children: [keep, move, cancel],
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: HoreliaSpacing.s8,
            children: [
              Row(
                spacing: HoreliaSpacing.s8,
                children: [
                  Expanded(child: keep),
                  Expanded(child: move),
                ],
              ),
              cancel,
            ],
          );
  }

  Future<void> _openCancel(BuildContext context) => showToDecideCancel(
    context,
    viewModel: context.read<ToDecideViewModel>(),
    appointment: appointment,
    zone: zone,
  );
}

/// "Cancelar horário" for [appointment] (the sheet of NGW-04): the reason,
/// required and kept only in the history, and the neutral notice the client
/// gets. A dialog on a wide screen, a sheet from below on a phone. While it
/// sends, closing waits (rule 13); a failure keeps the reason typed.
Future<void> showToDecideCancel(
  BuildContext context, {
  required ToDecideViewModel viewModel,
  required FlaggedAppointment appointment,
  required EstablishmentTimeZone zone,
}) async {
  final colors = HoreliaColors.of(context);
  Widget sheet(BuildContext sheetContext) => BlocProvider.value(
    value: viewModel,
    child: _CancelSheet(
      appointment: appointment,
      zone: zone,
      onClose: () {
        if (ModalRoute.of(sheetContext)?.isActive ?? false) {
          Navigator.of(sheetContext).pop();
        }
      },
    ),
  );
  if (HAgendaScale.isWide(context)) {
    await showDialog<void>(
      context: context,
      barrierColor: colors.scrim,
      barrierDismissible: false,
      builder: (dialogContext) => Dialog(
        backgroundColor: colors.surface,
        shape: const RoundedRectangleBorder(
          borderRadius: HoreliaRadii.cardLgRadius,
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: toDecideSheetMaxWidth),
          child: sheet(dialogContext),
        ),
      ),
    );
  } else {
    await showModalBottomSheet<void>(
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
      builder: sheet,
    );
  }
}

class _CancelSheet extends StatefulWidget {
  const _CancelSheet({
    required this.appointment,
    required this.zone,
    required this.onClose,
  });

  final FlaggedAppointment appointment;
  final EstablishmentTimeZone zone;
  final VoidCallback onClose;

  @override
  State<_CancelSheet> createState() => _CancelSheetState();
}

class _CancelSheetState extends State<_CancelSheet> {
  final TextEditingController _reason = TextEditingController();
  AppFailure? _failure;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final viewModel = context.read<ToDecideViewModel>();
    if (viewModel.busy) return;
    final failure = await viewModel.cancel(
      widget.appointment.appointmentId,
      _reason.text,
    );
    if (!mounted) return;
    if (failure == null) {
      widget.onClose();
    } else {
      setState(() => _failure = failure);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final sending = context.select<ToDecideViewModel, bool>(
      (viewModel) => viewModel.busy,
    );
    final failure = _failure;
    final fieldError = switch (failure) {
      ConflictFailure(code: SalonConflictCodes.reasonRequired) =>
        l10n.cancelReasonRequired,
      ConflictFailure(code: SalonConflictCodes.reasonTooLong) =>
        l10n.cancelReasonTooLong,
      _ =>
        _reason.text.length > ToDecideViewModel.maxReasonLength
            ? l10n.cancelReasonTooLong
            : null,
    };
    final otherFailure = fieldError == null ? failure : null;
    final appointment = widget.appointment;
    final services = appointment.services.join(', ');
    final staff = appointment.staffNames.join(', ');
    return PopScope(
      canPop: !sending,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          HoreliaSpacing.s24,
          HoreliaSpacing.s20,
          HoreliaSpacing.s24,
          HoreliaSpacing.bottomAction(context) +
              MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        l10n.cancelTitle,
                        style: HoreliaTextStyles.titleMd.copyWith(
                          color: colors.plum,
                        ),
                      ),
                    ),
                  ),
                  HIconButton(
                    icon: HoreliaIcons.close,
                    label: l10n.previewClose,
                    onPressed: sending ? null : widget.onClose,
                  ),
                ],
              ),
              const SizedBox(height: HoreliaSpacing.s16),
              Container(
                padding: const EdgeInsets.all(HoreliaSpacing.s14),
                decoration: BoxDecoration(
                  color: colors.offWhite,
                  borderRadius: HoreliaRadii.fieldRadius,
                  border: Border.all(color: colors.line),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: HoreliaSpacing.s2,
                  children: [
                    Text(
                      appointment.clientLabel,
                      style: HoreliaTextStyles.body.copyWith(
                        color: colors.ink,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      [
                        previewDay(l10n, appointment.startsAt, widget.zone),
                        formatInstant(appointment.startsAt, widget.zone),
                        if (staff.isEmpty)
                          services
                        else
                          l10n.previewServiceWith(services, staff),
                      ].join(' · '),
                      style: HoreliaTextStyles.caption.copyWith(
                        color: colors.muted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: HoreliaSpacing.s20),
              HTextField(
                label: l10n.cancelReasonLabel,
                controller: _reason,
                maxLines: 3,
                enabled: !sending,
                autofocus: true,
                textCapitalization: TextCapitalization.sentences,
                helperText: l10n.cancelReasonHelp,
                errorText: fieldError,
                onChanged: (_) => setState(() => _failure = null),
              ),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: Text(
                  l10n.textCounter(
                    _reason.text.length,
                    ToDecideViewModel.maxReasonLength,
                  ),
                  style: HoreliaTextStyles.caption.copyWith(
                    color: colors.muted,
                  ),
                ),
              ),
              const SizedBox(height: HoreliaSpacing.s12),
              if (otherFailure != null) ...[
                HAlert(
                  message: salonRefusalLine(l10n, otherFailure),
                  tone: HAlertTone.error,
                  announce: true,
                ),
                const SizedBox(height: HoreliaSpacing.s12),
              ],
              HAlert(message: l10n.cancelNotice),
              const SizedBox(height: HoreliaSpacing.s20),
              HButton.primary(
                label: l10n.cancelConfirm,
                danger: true,
                loading: sending,
                onPressed: sending ? null : () => unawaited(_submit()),
              ),
              HButton.text(
                label: l10n.cancelKeep,
                onPressed: sending ? null : widget.onClose,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
