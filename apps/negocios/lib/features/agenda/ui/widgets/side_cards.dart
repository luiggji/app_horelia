import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_negocios/app/l10n/formatters.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_agenda.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_date.dart';
import 'package:horelia_negocios/features/agenda/ui/agenda_presenter.dart';
import 'package:horelia_negocios/features/agenda/ui/view_models/legend_view_model.dart';
import 'package:horelia_negocios/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// The cards beside the day: "Ficou sem fechar" and "Como ler a agenda".
class SideCards extends StatelessWidget {
  const SideCards({
    required this.agenda,
    required this.today,
    required this.onOpenAppointment,
    super.key,
  });

  final SalonAgenda agenda;
  final SalonDate today;
  final void Function(String appointmentId) onOpenAppointment;

  @override
  Widget build(BuildContext context) {
    final legendOpen = context.watch<LegendViewModel>().state;
    final l10n = AppLocalizations.of(context);
    return ListView(
      children: [
        if (agenda.unclosed.isNotEmpty) ...[
          UnclosedCard(
            agenda: agenda,
            today: today,
            onOpenAppointment: onOpenAppointment,
          ),
          const SizedBox(height: HoreliaSpacing.s16),
        ],
        if (legendOpen)
          const LegendCard()
        else
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: HLink(
              label: l10n.legendOpen,
              icon: HoreliaIcons.help,
              onPressed: () =>
                  context.read<LegendViewModel>().setOpen(open: true),
            ),
          ),
      ],
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    return Container(
      padding: const EdgeInsets.all(HoreliaSpacing.s20),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: HoreliaRadii.cardRadius,
        boxShadow: HoreliaShadows.card,
      ),
      child: child,
    );
  }
}

/// "Ficou sem fechar": what started and nobody closed, with the way to the
/// detail. What stays open becomes completed at the end of the next day
/// (FR-054).
class UnclosedCard extends StatelessWidget {
  const UnclosedCard({
    required this.agenda,
    required this.today,
    required this.onOpenAppointment,
    super.key,
  });

  final SalonAgenda agenda;
  final SalonDate today;
  final void Function(String appointmentId) onOpenAppointment;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final presenter = AgendaPresenter(l10n, agenda);
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: HoreliaSpacing.s8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Semantics(
                header: true,
                child: Text(
                  l10n.unclosedTitle,
                  style: HoreliaTextStyles.headline.copyWith(
                    color: colors.plum,
                  ),
                ),
              ),
              HTag(label: '${agenda.unclosed.length}', tone: HTagTone.warning),
            ],
          ),
          const SizedBox(height: HoreliaSpacing.s4),
          Text(
            l10n.unclosedMessage,
            style: HoreliaTextStyles.caption.copyWith(color: colors.muted),
          ),
          for (final item in agenda.unclosed) ...[
            Divider(height: HoreliaSpacing.s24, color: colors.line),
            _UnclosedRow(
              item: item,
              presenter: presenter,
              today: today,
              onTap: () => onOpenAppointment(item.appointmentId),
            ),
          ],
        ],
      ),
    );
  }
}

class _UnclosedRow extends StatelessWidget {
  const _UnclosedRow({
    required this.item,
    required this.presenter,
    required this.today,
    required this.onTap,
  });

  final UnclosedAppointment item;
  final AgendaPresenter presenter;
  final SalonDate today;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = presenter.l10n;
    final colors = HoreliaColors.of(context);
    final services = presenter.agenda.servicesOf(item.appointmentId);
    final client =
        item.clientName ??
        (services.isEmpty ? null : presenter.clientName(services.first.client));
    final staff = item.staffMemberIds.map(presenter.staffName).join(', ');
    final service =
        item.serviceName ??
        (services.isEmpty ? null : presenter.serviceLabel(services.first));
    final detail = [?service, if (staff.isNotEmpty) staff].join(' · ');
    final day = formatRelativeShort(
      l10n,
      SalonDate.of(item.startsAt, presenter.zone),
      today,
    );
    final time = presenter.time(item.startsAt);
    return HPressable(
      semanticLabel: l10n.unclosedItemSemantic(
        day,
        time,
        client ?? staff,
        service ?? '',
      ),
      onPressed: onTap,
      builder: (context, states) => ConstrainedBox(
        constraints: const BoxConstraints(minHeight: HoreliaSizes.touchTarget),
        child: Row(
          spacing: HoreliaSpacing.s12,
          children: [
            SizedBox(
              width: 48,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    day,
                    style: HoreliaTextStyles.caption.copyWith(
                      color: colors.muted,
                    ),
                  ),
                  Text(
                    time,
                    style: HoreliaTextStyles.label.copyWith(color: colors.ink),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    client ?? staff,
                    style: HoreliaTextStyles.body.copyWith(
                      color: colors.ink,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (client != null && detail.isNotEmpty)
                    Text(
                      detail,
                      style: HoreliaTextStyles.caption.copyWith(
                        color: colors.muted,
                      ),
                    ),
                ],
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
    );
  }
}

/// "Como ler a agenda": the presence icons, the pieces and the marks. It
/// starts open; closing is remembered on this device.
class LegendCard extends StatelessWidget {
  const LegendCard({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    Widget row(Widget sample, String label) => Padding(
      padding: const EdgeInsets.symmetric(vertical: HoreliaSpacing.s4),
      child: Row(
        spacing: HoreliaSpacing.s12,
        children: [
          SizedBox(width: 28, height: 20, child: Center(child: sample)),
          Expanded(
            child: Text(
              label,
              style: HoreliaTextStyles.caption.copyWith(color: colors.ink),
            ),
          ),
        ],
      ),
    );
    Widget swatch({Color? fill, Color? edge, bool dashed = false}) {
      final box = Container(
        width: 28,
        height: 18,
        decoration: BoxDecoration(
          color: fill,
          borderRadius: const BorderRadius.all(Radius.circular(4)),
          border: dashed ? null : Border.all(color: colors.line),
        ),
        child: edge == null
            ? null
            : Align(
                alignment: AlignmentDirectional.centerStart,
                child: Container(width: 4, color: edge),
              ),
      );
      return dashed
          ? DecoratedBox(
              decoration: BoxDecoration(
                color: fill,
                borderRadius: const BorderRadius.all(Radius.circular(4)),
              ),
              child: HDashedBox(
                color: colors.taupe,
                strokeWidth: 1,
                borderRadius: const BorderRadius.all(Radius.circular(4)),
                child: const SizedBox(width: 28, height: 18),
              ),
            )
          : box;
    }

    const marks = [
      ('markUnclosed', true),
      ('markOutsideSchedule', true),
      ('markStaffInactive', true),
      ('markServiceUnavailable', true),
      ('markLateCancel', false),
      ('markLateReschedule', false),
      ('markNoShow', false),
      ('markAutoClosed', false),
      ('markAccountDeleted', false),
      ('clientNoApp', false),
      ('agendaBySalon', false),
      ('agendaFitIn', false),
    ];
    String markText(String key) => switch (key) {
      'markUnclosed' => l10n.markUnclosed,
      'markOutsideSchedule' => l10n.markOutsideSchedule,
      'markStaffInactive' => l10n.markStaffInactive,
      'markServiceUnavailable' => l10n.markServiceUnavailable,
      'markLateCancel' => l10n.markLateCancel,
      'markLateReschedule' => l10n.markLateReschedule,
      'markNoShow' => l10n.markNoShow,
      'markAutoClosed' => l10n.markAutoClosed,
      'clientNoApp' => l10n.clientNoApp,
      'agendaBySalon' => l10n.agendaBySalon,
      'agendaFitIn' => l10n.agendaFitIn,
      _ => l10n.markAccountDeleted,
    };
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    l10n.legendTitle,
                    style: HoreliaTextStyles.headline.copyWith(
                      color: colors.plum,
                    ),
                  ),
                ),
              ),
              HIconButton(
                icon: HoreliaIcons.close,
                label: l10n.legendClose,
                small: true,
                onPressed: () =>
                    context.read<LegendViewModel>().setOpen(open: false),
              ),
            ],
          ),
          row(
            Icon(HoreliaIcons.success, size: 16, color: colors.success),
            l10n.attendanceConfirmed,
          ),
          row(
            Icon(HoreliaIcons.waitlist, size: 16, color: colors.warning),
            l10n.attendanceNoAnswer,
          ),
          row(swatch(fill: colors.white, edge: colors.plum), l10n.legendBooked),
          row(
            swatch(fill: colors.offWhite, edge: colors.taupe),
            l10n.legendAttended,
          ),
          row(
            const SizedBox(
              width: 28,
              height: 18,
              child: HAgendaHatch(
                borderRadius: BorderRadius.all(Radius.circular(4)),
              ),
            ),
            l10n.legendBuffer,
          ),
          row(swatch(fill: colors.line), l10n.legendBlocked),
          row(swatch(fill: colors.offWhite, dashed: true), l10n.legendBusy),
          const SizedBox(height: HoreliaSpacing.s8),
          Text(
            l10n.legendMarks,
            style: HoreliaTextStyles.caption.copyWith(
              color: colors.muted,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: HoreliaSpacing.s6),
          Wrap(
            spacing: HoreliaSpacing.s6,
            runSpacing: HoreliaSpacing.s6,
            children: [
              for (final (key, attention) in marks)
                HTag(
                  label: markText(key),
                  tone: attention ? HTagTone.warning : HTagTone.neutral,
                ),
            ],
          ),
        ],
      ),
    );
  }
}
