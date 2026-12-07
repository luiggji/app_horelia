import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/di/injector.dart';
import 'package:horelia_negocios/app/l10n/failure_messages.dart';
import 'package:horelia_negocios/app/l10n/formatters.dart';
import 'package:horelia_negocios/app/router/app_router.dart';
import 'package:horelia_negocios/features/access/domain/entities/membership.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/agenda_actions.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_agenda.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_appointment.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_date.dart';
import 'package:horelia_negocios/features/agenda/domain/repositories/salon_agenda_repository.dart';
import 'package:horelia_negocios/features/agenda/ui/agenda_presenter.dart';
import 'package:horelia_negocios/features/agenda/ui/view_models/agenda_state.dart';
import 'package:horelia_negocios/features/agenda/ui/view_models/agenda_view_model.dart';
import 'package:horelia_negocios/features/agenda/ui/view_models/block_time_state.dart';
import 'package:horelia_negocios/features/agenda/ui/view_models/block_time_view_model.dart';
import 'package:horelia_negocios/features/agenda/ui/view_models/cancel_by_salon_state.dart';
import 'package:horelia_negocios/features/agenda/ui/view_models/cancel_by_salon_view_model.dart';
import 'package:horelia_negocios/features/agenda/ui/view_models/release_block_state.dart';
import 'package:horelia_negocios/features/agenda/ui/view_models/release_block_view_model.dart';
import 'package:horelia_negocios/features/agenda/ui/view_models/salon_appointment_state.dart';
import 'package:horelia_negocios/features/agenda/ui/view_models/salon_appointment_view_model.dart';
import 'package:horelia_negocios/features/salon_booking/ui/widgets/reschedule_panel.dart';
import 'package:horelia_negocios/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';
import 'package:url_launcher/url_launcher.dart';

/// What the side panel (or the phone sheet) shows.
sealed class AgendaPanel {
  const AgendaPanel();
}

/// The detail of an appointment (NGW-04).
@immutable
final class AppointmentPanelRequest extends AgendaPanel {
  const AppointmentPanelRequest(this.appointmentId);

  final String appointmentId;

  @override
  bool operator ==(Object other) =>
      other is AppointmentPanelRequest && other.appointmentId == appointmentId;

  @override
  int get hashCode => appointmentId.hashCode;
}

/// "Bloquear horário", starting on [date] and [staffMemberId].
@immutable
final class BlockPanelRequest extends AgendaPanel {
  const BlockPanelRequest(this.date, this.staffMemberId);

  final SalonDate date;
  final String? staffMemberId;

  @override
  bool operator ==(Object other) =>
      other is BlockPanelRequest &&
      other.date == date &&
      other.staffMemberId == staffMemberId;

  @override
  int get hashCode => Object.hash(date, staffMemberId);
}

/// A block of the agenda, with "Liberar horário".
@immutable
final class BlockDetailRequest extends AgendaPanel {
  const BlockDetailRequest(this.block);

  final BlockEntry block;

  @override
  bool operator ==(Object other) =>
      other is BlockDetailRequest && other.block.blockId == block.blockId;

  @override
  int get hashCode => block.blockId.hashCode;
}

/// "Remarcar horário" (spec 008, NGW-26) of [appointmentId].
@immutable
final class ReschedulePanelRequest extends AgendaPanel {
  const ReschedulePanelRequest(this.appointmentId);

  final String appointmentId;

  @override
  bool operator ==(Object other) =>
      other is ReschedulePanelRequest && other.appointmentId == appointmentId;

  @override
  int get hashCode => Object.hash('reschedule', appointmentId);
}

/// One line for the refusals of the salon's functions (rpc-salao.md).
String salonFailureLine(AppLocalizations l10n, AppFailure failure) =>
    switch (failure) {
      ConflictFailure(code: SalonConflictCodes.reasonRequired) =>
        l10n.cancelReasonRequired,
      ConflictFailure(code: SalonConflictCodes.reasonTooLong) =>
        l10n.cancelReasonTooLong,
      ConflictFailure(code: SalonConflictCodes.blockInPast) => l10n.blockInPast,
      ConflictFailure(code: SalonConflictCodes.invalidPeriod) =>
        l10n.blockInvalidPeriod,
      ConflictFailure(code: SalonConflictCodes.appointmentNotStarted) =>
        l10n.closeNotStarted,
      ConflictFailure(code: SalonConflictCodes.noShowTooEarly) =>
        l10n.closeTooEarly,
      ConflictFailure(code: SalonConflictCodes.correctionWindowPassed) =>
        l10n.closeWindowPassed,
      ConflictFailure(code: SalonConflictCodes.invalidStatusTransition) ||
      ConflictFailure(
        code: SalonConflictCodes.invalidAppointmentStatus,
      ) => l10n.closeInvalid,
      _ => failureLine(l10n, failure),
    };

/// Why a cancellation was refused, once the appointment was read again
/// (T150): each status the client or the salon left it in has its own line.
String cancelRefusalLine(AppLocalizations l10n, CancelRefusal refusal) =>
    switch (refusal) {
      CancelRefusal.alreadyStarted => l10n.cancelAlreadyStarted,
      CancelRefusal.cancelledByClient => l10n.cancelAlreadyCancelledByClient,
      CancelRefusal.cancelledBySalon => l10n.cancelAlreadyCancelledBySalon,
      CancelRefusal.completed => l10n.cancelAlreadyCompleted,
      CancelRefusal.noShow => l10n.cancelAlreadyNoShow,
    };

/// While an action is on its way, back, the scrim and dragging the phone
/// sheet down do not close the panel until it answers (rule 13). The sheet's
/// own drag closes it without asking PopScope, so a drag that starts on it is
/// taken here.
class _HoldWhileSending extends StatelessWidget {
  const _HoldWhileSending({required this.sending, required this.child});

  final bool sending;
  final Widget child;

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !sending,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onVerticalDragStart: sending ? (_) {} : null,
      child: child,
    ),
  );
}

/// The panel of [panel], in the side panel ([wide]) or in a phone sheet.
class AgendaPanelView extends StatelessWidget {
  const AgendaPanelView({
    required this.panel,
    required this.establishmentId,
    required this.wide,
    required this.onClose,
    required this.onOpen,
    super.key,
  });

  final AgendaPanel panel;
  final String establishmentId;
  final bool wide;
  final VoidCallback onClose;
  final void Function(AgendaPanel panel) onOpen;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AgendaViewModel>().state;
    final (agenda, offline) = switch (state) {
      AgendaSuccess(:final agenda, :final offlineSince) ||
      AgendaEmpty(
        :final agenda,
        :final offlineSince,
      ) => (agenda, offlineSince != null),
      _ => (null, false),
    };
    final actionsOff =
        offline || (agenda?.establishment.status.readOnly ?? false);
    void done() {
      unawaited(context.read<AgendaViewModel>().refresh());
      onClose();
    }

    return switch (panel) {
      AppointmentPanelRequest(:final appointmentId) => BlocProvider(
        create: (_) {
          final viewModel = getIt<SalonAppointmentViewModel>(
            param1: establishmentId,
            param2: appointmentId,
          );
          unawaited(viewModel.load(viewer: agenda?.viewer));
          return viewModel;
        },
        // Opened by a link, the agenda (and so the viewer) may come later.
        child: BlocListener<AgendaViewModel, AgendaState>(
          listener: (context, state) {
            if (state
                case AgendaSuccess(:final agenda) ||
                    AgendaEmpty(:final agenda)) {
              context.read<SalonAppointmentViewModel>().follow(agenda.viewer);
            }
          },
          child: _AppointmentPanel(
            appointmentId: appointmentId,
            wide: wide,
            actionsOff: actionsOff,
            onClose: onClose,
            onDone: done,
            onChanged: () =>
                unawaited(context.read<AgendaViewModel>().refresh()),
            onReschedule: () => onOpen(ReschedulePanelRequest(appointmentId)),
          ),
        ),
      ),
      BlockPanelRequest(:final date, :final staffMemberId)
          when agenda != null =>
        BlocProvider(
          create: (_) => getIt<BlockTimeViewModel>(
            param1: BlockTimeArgs(
              establishmentId: establishmentId,
              zone: agenda.zone,
              initial: context.read<AgendaViewModel>().blockFormFor(
                date,
                staffMemberId,
              ),
            ),
          ),
          child: _BlockPanel(
            agenda: agenda,
            wide: wide,
            actionsOff: actionsOff,
            onClose: onClose,
            onDone: done,
          ),
        ),
      BlockDetailRequest(:final block) when agenda != null => BlocProvider(
        create: (_) => getIt<ReleaseBlockViewModel>(param1: block.blockId),
        child: _BlockDetailPanel(
          block: block,
          agenda: agenda,
          wide: wide,
          actionsOff: actionsOff,
          onClose: onClose,
          onDone: done,
        ),
      ),
      ReschedulePanelRequest(:final appointmentId) => ReschedulePanel(
        establishmentId: establishmentId,
        appointmentId: appointmentId,
        wide: wide,
        onClose: onClose,
        onBack: () => onOpen(AppointmentPanelRequest(appointmentId)),
        onDone: () {
          unawaited(context.read<AgendaViewModel>().refresh());
          onOpen(AppointmentPanelRequest(appointmentId));
        },
      ),
      _ => const SizedBox.shrink(),
    };
  }
}

// ---------------------------------------------------------------------------
// The detail of an appointment.

enum _Mode { detail, cancel, confirmComplete, confirmNoShow }

class _AppointmentPanel extends StatefulWidget {
  const _AppointmentPanel({
    required this.appointmentId,
    required this.wide,
    required this.actionsOff,
    required this.onClose,
    required this.onDone,
    required this.onChanged,
    required this.onReschedule,
  });

  final String appointmentId;
  final bool wide;
  final bool actionsOff;
  final VoidCallback onClose;
  final VoidCallback onDone;

  /// Opens "Remarcar horário" (spec 008).
  final VoidCallback onReschedule;

  /// The appointment changed without this panel closing: the agenda behind
  /// is read again.
  final VoidCallback onChanged;

  @override
  State<_AppointmentPanel> createState() => _AppointmentPanelState();
}

class _AppointmentPanelState extends State<_AppointmentPanel> {
  _Mode _mode = _Mode.detail;

  /// Back on the detail because the cancellation was refused: the client or
  /// someone of the salon acted first.
  CancelRefusal? _refusal;

  void _setMode(_Mode mode) => setState(() {
    _mode = mode;
    _refusal = null;
  });

  /// A refused cancellation, explained by [current]: the detail and the
  /// agenda show it; already cancelled, the panel goes back to the detail,
  /// which is how a cancelled appointment is shown.
  void _refused(CancelRefusal refusal, SalonAppointment current) {
    context.read<SalonAppointmentViewModel>().show(current);
    widget.onChanged();
    if (refusal.leavesTheSheet) {
      setState(() {
        _mode = _Mode.detail;
        _refusal = refusal;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = context.watch<SalonAppointmentViewModel>().state;
    switch (state) {
      case SalonAppointmentLoading():
        return HSidePanel(
          title: l10n.detailTitle,
          closeLabel: l10n.detailClose,
          wide: widget.wide,
          onClose: widget.onClose,
          child: HSidePanelSkeleton(semanticLabel: l10n.detailLoading),
        );
      case SalonAppointmentNotFound():
        return HSidePanel(
          title: l10n.detailTitle,
          closeLabel: l10n.detailClose,
          wide: widget.wide,
          onClose: widget.onClose,
          child: HStateView(
            icon: HoreliaIcons.search,
            title: l10n.detailNotFoundTitle,
            message: l10n.detailNotFoundMessage,
          ),
        );
      case SalonAppointmentFailure(:final failure):
        final message = failureMessage(l10n, failure);
        return HSidePanel(
          title: l10n.detailTitle,
          closeLabel: l10n.detailClose,
          wide: widget.wide,
          onClose: widget.onClose,
          child: HStateView(
            icon: message.icon,
            title: message.title,
            message: message.message,
            actionLabel: l10n.retry,
            onAction: () => context.read<SalonAppointmentViewModel>().load(),
          ),
        );
      case SalonAppointmentSuccess():
        return switch (_mode) {
          _Mode.detail => _detail(context, state),
          _Mode.cancel => BlocProvider(
            create: (_) =>
                getIt<CancelBySalonViewModel>(param1: widget.appointmentId),
            child: _CancelPanel(
              appointment: state.appointment,
              wide: widget.wide,
              actionsOff: widget.actionsOff,
              onBack: () => _setMode(_Mode.detail),
              onClose: widget.onClose,
              onDone: widget.onDone,
              onRefused: _refused,
            ),
          ),
          _Mode.confirmComplete || _Mode.confirmNoShow => _ConfirmClosePanel(
            state: state,
            outcome: _mode == _Mode.confirmNoShow
                ? CloseOutcome.noShow
                : CloseOutcome.completed,
            wide: widget.wide,
            actionsOff: widget.actionsOff,
            onBack: () => _setMode(_Mode.detail),
            onDone: widget.onDone,
          ),
        };
    }
  }

  Widget _detail(BuildContext context, SalonAppointmentSuccess state) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final appointment = state.appointment;
    final actions = appointment.actions;
    final off = widget.actionsOff;
    final busy = state.closing != null;
    final footer = <Widget>[
      if (_refusal case final CancelRefusal refusal) ...[
        HAlert(message: cancelRefusalLine(l10n, refusal), announce: true),
        const SizedBox(height: HoreliaSpacing.s12),
      ],
      if (state.closeFailure case final AppFailure failure) ...[
        HAlert(
          message: salonFailureLine(l10n, failure),
          tone: HAlertTone.error,
          announce: true,
        ),
        const SizedBox(height: HoreliaSpacing.s12),
      ],
      if (off && actions.any) ...[
        Text(
          l10n.detailOfflineActions,
          textAlign: TextAlign.center,
          style: HoreliaTextStyles.caption.copyWith(color: colors.muted),
        ),
        const SizedBox(height: HoreliaSpacing.s8),
      ],
      if (actions.canComplete || actions.canMarkNoShow)
        Flex(
          // Side by side; one over the other with large text, so the labels
          // stay whole.
          direction: HoreliaTextScale.isLarge(context)
              ? Axis.vertical
              : Axis.horizontal,
          crossAxisAlignment: HoreliaTextScale.isLarge(context)
              ? CrossAxisAlignment.stretch
              : CrossAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          spacing: HoreliaSpacing.s12,
          children: [
            if (actions.canMarkNoShow)
              _FlexChild(
                child: HButton.outline(
                  label: l10n.detailNoShow,
                  onPressed: off || busy
                      ? null
                      : () => _setMode(_Mode.confirmNoShow),
                ),
              ),
            if (actions.canComplete)
              _FlexChild(
                child: HButton.primary(
                  label: l10n.detailComplete,
                  onPressed: off || busy
                      ? null
                      : () => _setMode(_Mode.confirmComplete),
                ),
              ),
          ],
        )
      else if (actions.canCorrect)
        HButton.outline(
          label: appointment.status == AppointmentStatus.noShow
              ? l10n.detailCorrectCompleted
              : l10n.detailCorrectNoShow,
          onPressed: off || busy
              ? null
              : () => _setMode(
                  appointment.status == AppointmentStatus.noShow
                      ? _Mode.confirmComplete
                      : _Mode.confirmNoShow,
                ),
        ),
      if (actions.canReschedule) ...[
        HButton.outline(
          label: l10n.detailReschedule,
          leadingIcon: HoreliaIcons.refresh,
          onPressed: off || busy ? null : widget.onReschedule,
        ),
        const SizedBox(height: HoreliaSpacing.s8),
      ],
      if (actions.canCancel) ...[
        HButton.outline(
          label: l10n.detailCancel,
          danger: true,
          onPressed: off || busy ? null : () => _setMode(_Mode.cancel),
        ),
        const SizedBox(height: HoreliaSpacing.s8),
        Text(
          l10n.detailActionsLater,
          textAlign: TextAlign.center,
          style: HoreliaTextStyles.caption.copyWith(color: colors.muted),
        ),
      ],
    ];
    return HSidePanel(
      title: l10n.detailTitle,
      closeLabel: l10n.detailClose,
      wide: widget.wide,
      onClose: busy ? null : widget.onClose,
      footer: footer.isEmpty
          ? null
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: footer,
            ),
      child: AppointmentDetailContent(
        appointment: appointment,
        today: context.read<AgendaViewModel>().today,
      ),
    );
  }
}

/// The body of NGW-04: the client and the discreet WhatsApp link, the
/// situation and the marks, the day, the services, the note and the
/// history.
class AppointmentDetailContent extends StatelessWidget {
  const AppointmentDetailContent({
    required this.appointment,
    required this.today,
    super.key,
  });

  final SalonAppointment appointment;

  /// Today in the salon, for "Hoje" and "Ontem" in the history.
  final SalonDate today;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final zone = appointment.zone;
    final name = appointment.client.name ?? l10n.clientDeleted;
    final whatsapp = appointment.client.whatsappE164;
    final date = SalonDate.of(appointment.startsAt, zone);
    final tags = <Widget>[
      if (appointment.status.isOpen &&
          appointment.attendance == Attendance.confirmed)
        HTag(
          label: l10n.attendanceConfirmed,
          tone: HTagTone.success,
          icon: HoreliaIcons.success,
        )
      else if (appointment.status.isOpen &&
          appointment.attendance == Attendance.noAnswer)
        HTag(
          label: l10n.attendanceNoAnswer,
          tone: HTagTone.warning,
          icon: HoreliaIcons.waitlist,
        )
      else
        HTag(
          label: _status(l10n, appointment.status),
          tone: appointment.status.isOpen ? HTagTone.success : HTagTone.neutral,
        ),
      if (!appointment.client.hasApp && appointment.client.name != null)
        HTag(label: l10n.clientNoApp),
      if (appointment.source == BookingSource.establishment)
        HTag(label: l10n.agendaBySalon),
      if (appointment.fitIn)
        HTag(label: l10n.agendaFitIn, icon: HoreliaIcons.time),
      for (final flag in appointment.flags)
        HTag(
          label: _mark(l10n, flag),
          tone: flag.needsAttention ? HTagTone.warning : HTagTone.neutral,
        ),
    ];
    final ended =
        appointment.actions.canComplete &&
        appointment.flags.contains(AppointmentFlag.unclosed);
    final overline = HoreliaTextStyles.overline.copyWith(color: colors.muted);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          spacing: HoreliaSpacing.s16,
          children: [
            Container(
              width: 48,
              height: 48,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: colors.babyPink,
                shape: BoxShape.circle,
              ),
              child: ExcludeSemantics(
                child: Padding(
                  padding: const EdgeInsets.all(HoreliaSpacing.s4),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      initialsOf(name),
                      style: HoreliaTextStyles.label.copyWith(
                        color: colors.plum,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (appointment.actions.canOpenRecord &&
                      appointment.clientId != null)
                    _RecordLink(
                      name: name,
                      onPressed: () => ClientRoute(
                        establishmentId: appointment.establishmentId,
                        clientId: appointment.clientId!,
                      ).go(context),
                    )
                  else
                    Semantics(
                      header: true,
                      child: Text(
                        name,
                        style: HoreliaTextStyles.titleMd.copyWith(
                          color: colors.plum,
                        ),
                      ),
                    ),
                  if (whatsapp != null)
                    Semantics(
                      label: l10n.detailWhatsappSemantic(name),
                      button: true,
                      excludeSemantics: true,
                      onTap: () => _openWhatsapp(whatsapp),
                      child: HLink(
                        label: l10n.detailWhatsapp,
                        icon: HoreliaIcons.chat,
                        onPressed: () => _openWhatsapp(whatsapp),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: HoreliaSpacing.s16),
        Wrap(
          spacing: HoreliaSpacing.s8,
          runSpacing: HoreliaSpacing.s8,
          children: tags,
        ),
        if (appointment.source == BookingSource.establishment) ...[
          const SizedBox(height: HoreliaSpacing.s8),
          Text(switch (appointment.bookedByName) {
            final String who when who.isNotEmpty => l10n.detailBookedBy(who),
            _ => l10n.detailBookedBySalon,
          }, style: HoreliaTextStyles.caption.copyWith(color: colors.muted)),
        ],
        const SizedBox(height: HoreliaSpacing.s16),
        Text(formatLongDay(l10n, date).toUpperCase(), style: overline),
        const SizedBox(height: HoreliaSpacing.s4),
        Text(
          l10n.detailTimeRange(
            formatInstant(appointment.startsAt, zone),
            formatInstant(appointment.endsAt, zone),
          ),
          style: HoreliaTextStyles.titleMd.copyWith(color: colors.plum),
        ),
        const SizedBox(height: HoreliaSpacing.s12),
        for (final service in appointment.services) ...[
          Divider(height: HoreliaSpacing.s16, color: colors.line),
          Text(
            [
              service.serviceName,
              ?service.variantName,
              ...service.addonNames,
            ].join(' · '),
            style: HoreliaTextStyles.body.copyWith(
              color: colors.ink,
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            l10n.detailServiceWith(
              service.staffName,
              formatInstant(service.startsAt, zone),
              formatInstant(service.endsAt, zone),
            ),
            style: HoreliaTextStyles.caption.copyWith(color: colors.muted),
          ),
        ],
        if (appointment.services.any(
          (service) => service.bufferMinutes > 0,
        )) ...[
          Divider(height: HoreliaSpacing.s16, color: colors.line),
          Row(
            spacing: HoreliaSpacing.s8,
            children: [
              Icon(
                HoreliaIcons.time,
                size: HoreliaSizes.iconSm,
                color: colors.muted,
              ),
              Expanded(
                child: Text(
                  l10n.detailBuffer(appointment.services.first.bufferMinutes),
                  style: HoreliaTextStyles.caption.copyWith(
                    color: colors.muted,
                  ),
                ),
              ),
            ],
          ),
        ],
        if (ended) ...[
          const SizedBox(height: HoreliaSpacing.s16),
          HAlert(
            tone: HAlertTone.warning,
            lead: l10n.detailEnded,
            message: l10n.detailEndedExplain,
          ),
        ],
        if (appointment.note case final String note when note.isNotEmpty) ...[
          const SizedBox(height: HoreliaSpacing.s24),
          Text(l10n.detailNote.toUpperCase(), style: overline),
          const SizedBox(height: HoreliaSpacing.s8),
          _Quote(text: '“$note”'),
        ],
        if (appointment.staffNote case final String staffNote
            when staffNote.isNotEmpty) ...[
          const SizedBox(height: HoreliaSpacing.s24),
          Text(l10n.detailStaffNote.toUpperCase(), style: overline),
          const SizedBox(height: HoreliaSpacing.s8),
          _Quote(text: staffNote, hint: l10n.detailStaffNoteHint),
        ],
        if (appointment.clientReason case final String reason
            when reason.isNotEmpty) ...[
          const SizedBox(height: HoreliaSpacing.s24),
          Text(l10n.detailClientReason.toUpperCase(), style: overline),
          const SizedBox(height: HoreliaSpacing.s8),
          _Quote(text: reason),
        ],
        if (appointment.history.isNotEmpty) ...[
          const SizedBox(height: HoreliaSpacing.s24),
          Text(l10n.detailHistory.toUpperCase(), style: overline),
          const SizedBox(height: HoreliaSpacing.s8),
          for (final (index, item) in appointment.history.indexed)
            _HistoryRow(
              item: item,
              zone: zone,
              today: today,
              first: index == 0,
            ),
        ],
      ],
    );
  }

  static String _status(AppLocalizations l10n, AppointmentStatus status) =>
      switch (status) {
        AppointmentStatus.confirmed ||
        AppointmentStatus.attendanceConfirmed => l10n.statusConfirmed,
        AppointmentStatus.completed => l10n.statusCompleted,
        AppointmentStatus.noShow => l10n.statusNoShow,
        AppointmentStatus.cancelledByClient => l10n.statusCancelledByClient,
        AppointmentStatus.cancelledByEstablishment =>
          l10n.statusCancelledByEstablishment,
      };

  static String _mark(AppLocalizations l10n, AppointmentFlag flag) =>
      switch (flag) {
        AppointmentFlag.unclosed => l10n.markUnclosed,
        AppointmentFlag.outsideSchedule => l10n.markOutsideSchedule,
        AppointmentFlag.staffInactive => l10n.markStaffInactive,
        AppointmentFlag.serviceUnavailable => l10n.markServiceUnavailable,
        AppointmentFlag.staffServiceRemoved => l10n.markStaffServiceRemoved,
        AppointmentFlag.lateCancel => l10n.markLateCancel,
        AppointmentFlag.lateReschedule => l10n.markLateReschedule,
        AppointmentFlag.autoClosed => l10n.markAutoClosed,
        AppointmentFlag.accountDeleted => l10n.markAccountDeleted,
      };
}

class _Quote extends StatelessWidget {
  const _Quote({required this.text, this.hint});

  final String text;

  /// A line under the text, such as "Só a equipe vê".
  final String? hint;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    final body = Text(
      text,
      style: HoreliaTextStyles.body.copyWith(color: colors.ink),
    );
    return Container(
      padding: const EdgeInsets.all(HoreliaSpacing.s16),
      decoration: BoxDecoration(
        color: colors.offWhite,
        borderRadius: HoreliaRadii.fieldRadius,
        border: Border.all(color: colors.line),
      ),
      child: hint == null
          ? body
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: HoreliaSpacing.s4,
              children: [
                body,
                Text(
                  hint!,
                  style: HoreliaTextStyles.caption.copyWith(
                    color: colors.muted,
                  ),
                ),
              ],
            ),
    );
  }
}

/// The name of the client as a link to her record (spec 008, NGW-25),
/// when the server says she sees it (`can_open_record`).
class _RecordLink extends StatelessWidget {
  const _RecordLink({required this.name, required this.onPressed});

  final String name;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    return Semantics(
      header: true,
      link: true,
      label: l10n.detailOpenRecordSemantic(name),
      excludeSemantics: true,
      onTap: onPressed,
      child: InkWell(
        onTap: onPressed,
        borderRadius: HoreliaRadii.fieldRadius,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: HoreliaSizes.touchTarget,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: HoreliaSpacing.s4,
            children: [
              Flexible(
                child: Text(
                  name,
                  style: HoreliaTextStyles.titleMd.copyWith(color: colors.plum),
                ),
              ),
              Icon(
                HoreliaIcons.open,
                size: HoreliaSizes.iconSm,
                color: colors.plum,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HistoryRow extends StatelessWidget {
  const _HistoryRow({
    required this.item,
    required this.zone,
    required this.today,
    required this.first,
  });

  final AgendaHistoryItem item;
  final EstablishmentTimeZone zone;
  final SalonDate today;
  final bool first;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final who = switch (item.actor) {
      HistoryActor.system => l10n.historySystem,
      HistoryActor.client => item.actorName ?? l10n.historyClient,
      _ => item.actorName ?? l10n.historySystem,
    };
    final late = '${item.late}';
    final what = switch (item.action) {
      HistoryAction.booked => l10n.historyBooked(who),
      HistoryAction.rescheduled => l10n.historyRescheduled(who, late),
      HistoryAction.attendanceConfirmed => l10n.historyAttendance(who),
      HistoryAction.cancelledByClient => l10n.historyCancelledByClient(
        who,
        late,
      ),
      HistoryAction.cancelledByEstablishment =>
        l10n.historyCancelledByEstablishment(who),
      HistoryAction.completed => l10n.historyCompleted(who),
      HistoryAction.noShow => l10n.historyNoShow(who),
      HistoryAction.corrected => l10n.historyCorrected(who),
      HistoryAction.other => l10n.historyOther(who),
      HistoryAction.bookedByEstablishment => l10n.historyBookedByEstablishment(
        who,
      ),
      HistoryAction.fitIn => l10n.historyFitIn(who),
      HistoryAction.rescheduledByEstablishment =>
        l10n.historyRescheduledByEstablishment(who),
    };
    final when = l10n.historyWhen(
      formatRelativeShort(l10n, SalonDate.of(item.at, zone), today),
      formatInstant(item.at, zone),
    );
    final reason = item.reason;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: HoreliaSpacing.s6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: HoreliaSpacing.s12,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: HoreliaSpacing.s6),
            child: Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: first ? colors.plum : colors.taupe,
                shape: BoxShape.circle,
              ),
            ),
          ),
          Expanded(
            child: Text(
              [
                '$when · $what',
                if (reason != null && reason.isNotEmpty)
                  l10n.historyCancelReason(reason),
              ].join('\n'),
              style: HoreliaTextStyles.body.copyWith(color: colors.ink),
            ),
          ),
        ],
      ),
    );
  }
}

/// The summary of the appointment on top of the sheets.
class _AppointmentSummary extends StatelessWidget {
  const _AppointmentSummary({required this.appointment});

  final SalonAppointment appointment;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final zone = appointment.zone;
    final name = appointment.client.name ?? l10n.clientDeleted;
    final date = SalonDate.of(appointment.startsAt, zone);
    final names = [
      for (final service in appointment.services) service.serviceName,
    ];
    final services = names.length < 2
        ? names.join()
        : l10n.listAnd(
            names.sublist(0, names.length - 1).join(', '),
            names.last,
          );
    return Container(
      padding: const EdgeInsets.all(HoreliaSpacing.s14),
      decoration: BoxDecoration(
        color: colors.offWhite,
        borderRadius: HoreliaRadii.fieldRadius,
        border: Border.all(color: colors.line),
      ),
      child: Row(
        spacing: HoreliaSpacing.s12,
        children: [
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: colors.babyPink,
              shape: BoxShape.circle,
            ),
            child: ExcludeSemantics(
              child: Padding(
                padding: const EdgeInsets.all(HoreliaSpacing.s4),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    initialsOf(name),
                    style: HoreliaTextStyles.caption.copyWith(
                      color: colors.plum,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: HoreliaTextStyles.body.copyWith(
                    color: colors.ink,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  [
                    formatLongDay(l10n, date),
                    l10n.detailTimeRange(
                      formatInstant(appointment.startsAt, zone),
                      formatInstant(appointment.endsAt, zone),
                    ),
                    services,
                  ].join(' · '),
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
  }
}

/// "A cliente faltou?" and "Concluir o atendimento?".
class _ConfirmClosePanel extends StatelessWidget {
  const _ConfirmClosePanel({
    required this.state,
    required this.outcome,
    required this.wide,
    required this.actionsOff,
    required this.onBack,
    required this.onDone,
  });

  final SalonAppointmentSuccess state;
  final CloseOutcome outcome;
  final bool wide;
  final bool actionsOff;
  final VoidCallback onBack;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final noShow = outcome == CloseOutcome.noShow;
    final sending = state.closing != null;
    return _HoldWhileSending(
      sending: sending,
      child: HSidePanel(
        title: noShow ? l10n.noShowTitle : l10n.completeTitle,
        closeLabel: l10n.back,
        wide: wide,
        onClose: sending ? null : onBack,
        footer: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (state.closeFailure case final AppFailure failure) ...[
              HAlert(
                message: salonFailureLine(l10n, failure),
                tone: HAlertTone.error,
                announce: true,
              ),
              const SizedBox(height: HoreliaSpacing.s12),
            ],
            HButton.primary(
              label: noShow ? l10n.noShowConfirm : l10n.completeConfirm,
              loading: sending,
              onPressed: sending || actionsOff
                  ? null
                  : () async {
                      final ok = await context
                          .read<SalonAppointmentViewModel>()
                          .finish(outcome);
                      if (ok) onDone();
                    },
            ),
            HButton.text(label: l10n.back, onPressed: sending ? null : onBack),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: HoreliaSpacing.s16,
          children: [
            _AppointmentSummary(appointment: state.appointment),
            Text(
              noShow ? l10n.noShowMessage : l10n.completeMessage,
              style: HoreliaTextStyles.bodyLg.copyWith(color: colors.ink),
            ),
          ],
        ),
      ),
    );
  }
}

/// "Cancelar horário" with the reason (FR-025).
class _CancelPanel extends StatefulWidget {
  const _CancelPanel({
    required this.appointment,
    required this.wide,
    required this.actionsOff,
    required this.onBack,
    required this.onClose,
    required this.onDone,
    required this.onRefused,
  });

  final SalonAppointment appointment;
  final bool wide;
  final bool actionsOff;
  final VoidCallback onBack;
  final VoidCallback onClose;
  final VoidCallback onDone;
  final void Function(CancelRefusal refusal, SalonAppointment current)
  onRefused;

  @override
  State<_CancelPanel> createState() => _CancelPanelState();
}

class _CancelPanelState extends State<_CancelPanel> {
  final TextEditingController _reason = TextEditingController();

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    return BlocConsumer<CancelBySalonViewModel, CancelBySalonState>(
      listener: (context, state) {
        switch (state) {
          case CancelDone():
            widget.onDone();
          case CancelEditing(:final refusal?, :final current?):
            widget.onRefused(refusal, current);
          case _:
        }
      },
      builder: (context, state) {
        final viewModel = context.read<CancelBySalonViewModel>();
        final sending = state is CancelSending;
        final failure = switch (state) {
          CancelEditing(:final failure) => failure,
          _ => null,
        };
        final fieldError = switch (failure) {
          ConflictFailure(code: SalonConflictCodes.reasonRequired) =>
            l10n.cancelReasonRequired,
          ConflictFailure(code: SalonConflictCodes.reasonTooLong) =>
            l10n.cancelReasonTooLong,
          _ =>
            viewModel.reason.length > CancelBySalonViewModel.maxLength
                ? l10n.cancelReasonTooLong
                : null,
        };
        final otherFailure = fieldError == null ? failure : null;
        return _HoldWhileSending(
          sending: sending,
          child: HSidePanel(
            title: l10n.cancelTitle,
            closeLabel: l10n.back,
            wide: widget.wide,
            onClose: sending ? null : widget.onBack,
            footer: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                HButton.primary(
                  label: l10n.cancelConfirm,
                  danger: true,
                  loading: sending,
                  onPressed: sending || widget.actionsOff
                      ? null
                      : viewModel.submit,
                ),
                HButton.text(
                  label: l10n.cancelKeep,
                  onPressed: sending ? null : widget.onBack,
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _AppointmentSummary(appointment: widget.appointment),
                const SizedBox(height: HoreliaSpacing.s20),
                HTextField(
                  label: l10n.cancelReasonLabel,
                  controller: _reason,
                  maxLines: 4,
                  enabled: !sending,
                  autofocus: true,
                  textCapitalization: TextCapitalization.sentences,
                  helperText: l10n.cancelReasonHelp,
                  errorText: fieldError,
                  onChanged: viewModel.edit,
                ),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: Text(
                    l10n.textCounter(
                      viewModel.reason.length,
                      CancelBySalonViewModel.maxLength,
                    ),
                    style: HoreliaTextStyles.caption.copyWith(
                      color: colors.muted,
                    ),
                  ),
                ),
                const SizedBox(height: HoreliaSpacing.s12),
                if (otherFailure != null) ...[
                  HAlert(
                    message:
                        otherFailure is ConflictFailure &&
                            otherFailure.code ==
                                SalonConflictCodes.invalidAppointmentStatus
                        ? l10n.cancelAlreadyStarted
                        : salonFailureLine(l10n, otherFailure),
                    tone: HAlertTone.error,
                    announce: true,
                  ),
                  const SizedBox(height: HoreliaSpacing.s12),
                ],
                HAlert(message: l10n.cancelNotice),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// Blocks.

/// "Bloquear horário": the professional, the day, the start and the end,
/// and the note for the team.
class _BlockPanel extends StatefulWidget {
  const _BlockPanel({
    required this.agenda,
    required this.wide,
    required this.actionsOff,
    required this.onClose,
    required this.onDone,
  });

  final SalonAgenda agenda;
  final bool wide;
  final bool actionsOff;
  final VoidCallback onClose;
  final VoidCallback onDone;

  @override
  State<_BlockPanel> createState() => _BlockPanelState();
}

class _BlockPanelState extends State<_BlockPanel> {
  final TextEditingController _note = TextEditingController();

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final presenter = AgendaPresenter(l10n, widget.agenda);
    final tomorrow = context.read<AgendaViewModel>().today.plusDays(1);
    return BlocConsumer<BlockTimeViewModel, BlockTimeState>(
      listener: (context, state) {
        if (state is BlockDone) widget.onDone();
      },
      builder: (context, state) {
        final viewModel = context.read<BlockTimeViewModel>();
        final form = viewModel.form;
        if (form == null) return const SizedBox.shrink();
        final sending = state is BlockSending;
        final (conflicts, failure) = switch (state) {
          BlockEditing(:final conflicts, :final failure) => (
            conflicts,
            failure,
          ),
          _ => (const <AgendaConflictItem>[], null),
        };
        final staffChoices =
            widget.agenda.viewer.role == MembershipRole.professional
            ? widget.agenda.staff
                  .where(
                    (staff) => staff.id == widget.agenda.viewer.staffMemberId,
                  )
                  .toList()
            : widget.agenda.staff;
        final endError = form.endMinute <= form.startMinute
            ? l10n.blockEndBeforeStart
            : null;
        return _HoldWhileSending(
          sending: sending,
          child: HSidePanel(
            title: l10n.blockTitle,
            closeLabel: l10n.detailClose,
            wide: widget.wide,
            onClose: sending ? null : widget.onClose,
            footer: HButton.primary(
              label: l10n.blockSubmit,
              loading: sending,
              onPressed: sending || widget.actionsOff || !viewModel.canSend
                  ? null
                  : viewModel.submit,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.blockMessage,
                  style: HoreliaTextStyles.body.copyWith(color: colors.muted),
                ),
                const SizedBox(height: HoreliaSpacing.s16),
                _FieldLabel(l10n.blockProfessional),
                _PickerField<String>(
                  label: l10n.blockProfessional,
                  icon: HoreliaIcons.team,
                  text: form.staffMemberId == null
                      ? l10n.chooseProfessional
                      : presenter.staffName(form.staffMemberId!),
                  enabled: !sending && staffChoices.length > 1,
                  options: [
                    for (final staff in staffChoices)
                      (staff.id, staff.displayName),
                  ],
                  onSelected: (id) => viewModel.edit(
                    (form) => form.copyWith(staffMemberId: id),
                  ),
                ),
                const SizedBox(height: HoreliaSpacing.s16),
                _FieldLabel(l10n.blockDay),
                Row(
                  spacing: HoreliaSpacing.s8,
                  children: [
                    HRoundButton(
                      icon: HoreliaIcons.previous,
                      label: l10n.previousDay,
                      onPressed: sending
                          ? null
                          : () => viewModel.edit(
                              (form) =>
                                  form.copyWith(date: form.date.plusDays(-1)),
                            ),
                    ),
                    Expanded(
                      child: _Box(
                        icon: HoreliaIcons.calendar,
                        // Tomorrow says so: after 23:45 the form opens on
                        // the next day of the salon (T149).
                        text: form.date == tomorrow
                            ? l10n.blockDayTomorrow(
                                formatLongDay(l10n, form.date).toLowerCase(),
                              )
                            : formatLongDay(l10n, form.date),
                      ),
                    ),
                    HRoundButton(
                      icon: HoreliaIcons.open,
                      label: l10n.nextDay,
                      onPressed: sending
                          ? null
                          : () => viewModel.edit(
                              (form) =>
                                  form.copyWith(date: form.date.plusDays(1)),
                            ),
                    ),
                  ],
                ),
                const SizedBox(height: HoreliaSpacing.s16),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: HoreliaSpacing.s12,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _FieldLabel(l10n.blockStart),
                          _PickerField<int>(
                            label: l10n.blockStart,
                            icon: HoreliaIcons.time,
                            text: formatMinute(form.startMinute),
                            enabled: !sending,
                            options: [
                              for (var m = 0; m < 24 * 60; m += 15)
                                (m, formatMinute(m)),
                            ],
                            onSelected: (minute) => viewModel.edit(
                              (form) => form.copyWith(startMinute: minute),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _FieldLabel(l10n.blockEnd),
                          _PickerField<int>(
                            label: l10n.blockEnd,
                            icon: HoreliaIcons.time,
                            text: formatMinute(form.endMinute),
                            enabled: !sending,
                            options: [
                              for (var m = 15; m <= 24 * 60; m += 15)
                                (m, formatMinute(m)),
                            ],
                            onSelected: (minute) => viewModel.edit(
                              (form) => form.copyWith(endMinute: minute),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (endError != null) ...[
                  const SizedBox(height: HoreliaSpacing.s8),
                  Text(
                    endError,
                    style: HoreliaTextStyles.caption.copyWith(
                      color: colors.error,
                    ),
                  ),
                ],
                if (conflicts.isNotEmpty) ...[
                  const SizedBox(height: HoreliaSpacing.s16),
                  HAlert(
                    tone: HAlertTone.error,
                    announce: true,
                    lead: conflicts.any((item) => item.kind == 'appointment')
                        ? l10n.blockConflictTitle
                        : l10n.blockConflictOccupiedTitle,
                    message: [
                      for (final item in conflicts)
                        _conflictLine(l10n, presenter, item),
                      if (conflicts.any((item) => item.kind == 'appointment'))
                        l10n.blockConflictHelp
                      else
                        l10n.blockConflictOccupiedHelp,
                    ].join(' '),
                  ),
                ],
                if (failure != null) ...[
                  const SizedBox(height: HoreliaSpacing.s16),
                  HAlert(
                    tone: HAlertTone.error,
                    announce: true,
                    message:
                        failure is ConflictFailure &&
                            failure.code == SalonConflictCodes.reasonTooLong
                        ? l10n.blockNoteTooLong
                        : salonFailureLine(l10n, failure),
                  ),
                ],
                const SizedBox(height: HoreliaSpacing.s16),
                HTextField(
                  label: l10n.blockNote,
                  controller: _note,
                  enabled: !sending,
                  textCapitalization: TextCapitalization.sentences,
                  helperText: l10n.blockNoteHelp,
                  errorText: form.note.length > BlockTimeViewModel.maxNoteLength
                      ? l10n.blockNoteTooLong
                      : null,
                  onChanged: (value) =>
                      viewModel.edit((form) => form.copyWith(note: value)),
                ),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: Text(
                    l10n.textCounter(
                      form.note.length,
                      BlockTimeViewModel.maxNoteLength,
                    ),
                    style: HoreliaTextStyles.caption.copyWith(
                      color: colors.muted,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: HoreliaSpacing.s8),
    child: ExcludeSemantics(
      child: Text(
        text,
        style: HoreliaTextStyles.body.copyWith(
          color: HoreliaColors.of(context).ink,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
  );
}

class _Box extends StatelessWidget {
  const _Box({required this.icon, required this.text, this.trailing});

  final IconData icon;
  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    return Container(
      constraints: const BoxConstraints(minHeight: HoreliaSizes.control),
      padding: const EdgeInsets.symmetric(horizontal: HoreliaSpacing.s16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: HoreliaRadii.fieldRadius,
        border: Border.all(color: colors.taupe),
      ),
      child: Row(
        spacing: HoreliaSpacing.s12,
        children: [
          Icon(icon, size: HoreliaSizes.iconMd, color: colors.plum),
          Expanded(
            child: Text(
              text,
              style: HoreliaTextStyles.bodyLg.copyWith(color: colors.ink),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

class _PickerField<T> extends StatefulWidget {
  const _PickerField({
    required this.label,
    required this.icon,
    required this.text,
    required this.options,
    required this.onSelected,
    required this.enabled,
  });

  final String label;
  final IconData icon;
  final String text;
  final List<(T, String)> options;
  final ValueChanged<T> onSelected;
  final bool enabled;

  @override
  State<_PickerField<T>> createState() => _PickerFieldState<T>();
}

class _PickerFieldState<T> extends State<_PickerField<T>> {
  // The screen reader opens the same menu as a tap (its own label hides
  // the menu button's action).
  final GlobalKey<PopupMenuButtonState<T>> _menu = GlobalKey();

  String get label => widget.label;
  IconData get icon => widget.icon;
  String get text => widget.text;
  List<(T, String)> get options => widget.options;
  ValueChanged<T> get onSelected => widget.onSelected;
  bool get enabled => widget.enabled;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    return Semantics(
      button: true,
      enabled: enabled,
      label: '$label: $text',
      excludeSemantics: true,
      onTap: enabled ? () => _menu.currentState?.showButtonMenu() : null,
      child: PopupMenuButton<T>(
        key: _menu,
        enabled: enabled,
        tooltip: label,
        position: PopupMenuPosition.under,
        color: colors.surface,
        constraints: const BoxConstraints(maxHeight: 320),
        onSelected: onSelected,
        itemBuilder: (context) => [
          for (final (value, name) in options)
            PopupMenuItem<T>(value: value, child: Text(name)),
        ],
        child: _Box(
          icon: icon,
          text: text,
          trailing: Icon(
            HoreliaIcons.expand,
            size: HoreliaSizes.iconSm,
            color: colors.plum,
          ),
        ),
      ),
    );
  }
}

/// A block of the agenda, with "Liberar horário".
class _BlockDetailPanel extends StatelessWidget {
  const _BlockDetailPanel({
    required this.block,
    required this.agenda,
    required this.wide,
    required this.actionsOff,
    required this.onClose,
    required this.onDone,
  });

  final BlockEntry block;
  final SalonAgenda agenda;
  final bool wide;
  final bool actionsOff;
  final VoidCallback onClose;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final presenter = AgendaPresenter(l10n, agenda);
    return BlocConsumer<ReleaseBlockViewModel, ReleaseBlockState>(
      listener: (context, state) {
        if (state is ReleaseGone) {
          // Someone released or removed it first: the agenda is read again
          // without it, with why (T149, like cancelling in T150).
          HToast.show(context, message: l10n.blockGone);
        }
        if (state is ReleaseDone || state is ReleaseGone) onDone();
      },
      builder: (context, state) {
        final sending = state is ReleaseSending;
        final failure = switch (state) {
          ReleaseIdle(:final failure) => failure,
          _ => null,
        };
        return _HoldWhileSending(
          sending: sending,
          child: HSidePanel(
            title: l10n.blockDetailTitle,
            closeLabel: l10n.detailClose,
            wide: wide,
            onClose: sending ? null : onClose,
            footer: HButton.outline(
              label: l10n.blockRelease,
              loading: sending,
              onPressed: sending || actionsOff
                  ? null
                  : context.read<ReleaseBlockViewModel>().release,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: HoreliaSpacing.s12,
              children: [
                Text(
                  presenter.staffName(block.staffMemberId),
                  style: HoreliaTextStyles.label.copyWith(color: colors.ink),
                ),
                Text(
                  [
                    formatLongDay(
                      l10n,
                      SalonDate.of(block.startsAt, agenda.zone),
                    ),
                    l10n.detailTimeRange(
                      presenter.time(block.startsAt),
                      presenter.time(block.endsAt),
                    ),
                  ].join(' · '),
                  style: HoreliaTextStyles.body.copyWith(color: colors.muted),
                ),
                if (block.note case final String note when note.isNotEmpty)
                  _Quote(text: note),
                Text(
                  l10n.blockReleaseMessage,
                  style: HoreliaTextStyles.body.copyWith(color: colors.ink),
                ),
                if (failure != null)
                  HAlert(
                    message: salonFailureLine(l10n, failure),
                    tone: HAlertTone.error,
                    announce: true,
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Shares the row between the buttons; in a column (large text) each takes
/// its own height.
class _FlexChild extends StatelessWidget {
  const _FlexChild({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      HoreliaTextScale.isLarge(context) ? child : Expanded(child: child);
}

/// One commitment in the way of a block, in words: the client of an
/// appointment of this salon, a block, a time off or busy elsewhere.
String _conflictLine(
  AppLocalizations l10n,
  AgendaPresenter presenter,
  AgendaConflictItem item,
) {
  final start = presenter.time(item.startsAt);
  final end = presenter.time(item.endsAt);
  return switch ((item.kind, item.clientName)) {
    (_, final String client) => l10n.blockConflictWithClient(
      start,
      end,
      client,
    ),
    ('block', _) => l10n.blockConflictBlocked(start, end),
    ('buffer', _) => l10n.blockConflictBuffer(start, end),
    ('time_off', _) => l10n.blockConflictTimeOff(start, end),
    _ => l10n.blockConflictBusy(start, end),
  };
}

/// Opens the conversation with [whatsapp] in WhatsApp, outside the app.
void _openWhatsapp(String whatsapp) => unawaited(
  launchUrl(
    Uri.parse('https://wa.me/${whatsapp.replaceAll(RegExp(r'\D'), '')}'),
    mode: LaunchMode.externalApplication,
  ),
);
