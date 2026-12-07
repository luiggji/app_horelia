import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_negocios/app/l10n/formatters.dart';
import 'package:horelia_negocios/app/router/app_router.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_agenda.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_date.dart';
import 'package:horelia_negocios/features/agenda/ui/view_models/agenda_state.dart';
import 'package:horelia_negocios/features/agenda/ui/view_models/agenda_view_model.dart';
import 'package:horelia_negocios/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// The salon in the top bar, with the way back to the list of salons.
class SalonSwitcher extends StatelessWidget {
  const SalonSwitcher({required this.name, this.enabled = true, super.key});

  final String name;

  /// Off while an action of the screen is being sent (rule 13).
  final bool enabled;

  void _switch(BuildContext context) =>
      const EstablishmentsRoute(list: true).go(context);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    return Semantics(
      button: true,
      label: '$name. ${l10n.switchSalon}',
      excludeSemantics: true,
      enabled: enabled,
      onTap: enabled ? () => _switch(context) : null,
      child: InkWell(
        borderRadius: HoreliaRadii.pillRadius,
        onTap: enabled ? () => _switch(context) : null,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: HoreliaSizes.touchTarget,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: HoreliaSpacing.s8,
            children: [
              // With large text the name takes the room of the monogram.
              if (!HoreliaTextScale.isLarge(context))
                HAgendaAvatar(name: name, initials: initialsOf(name), size: 32),
              Flexible(
                child: Text(
                  name,
                  style: HoreliaTextStyles.label.copyWith(color: colors.ink),
                ),
              ),
              Icon(
                HoreliaIcons.expand,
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

/// "Ao vivo": the agenda follows the changes as they happen. Without a
/// connection it goes away (the notice says since when).
class LiveIndicator extends StatelessWidget {
  const LiveIndicator({required this.live, this.compact = false, super.key});

  final bool live;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    if (!live) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    return Semantics(
      liveRegion: true,
      label: l10n.liveSemantic,
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: HoreliaSpacing.s8,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: colors.success,
              shape: BoxShape.circle,
            ),
          ),
          if (!compact)
            Text(
              l10n.liveLabel,
              style: HoreliaTextStyles.body.copyWith(
                color: colors.success,
                fontWeight: FontWeight.w600,
              ),
            ),
        ],
      ),
    );
  }
}

/// The bar over the agenda on a wide screen: Hoje, before and after, the
/// day or the week, the unclosed in the week, Dia/Semana, the professional,
/// "Bloquear horário" and "Marcar" (spec 008).
class AgendaToolbar extends StatelessWidget {
  const AgendaToolbar({
    required this.query,
    required this.agenda,
    required this.today,
    required this.actionsOff,
    required this.onBlockTime,
    required this.onBook,
    this.onOpenUnclosed,
    this.compactActions = false,
    super.key,
  });

  final AgendaQuery query;
  final SalonAgenda agenda;
  final SalonDate today;
  final bool actionsOff;
  final VoidCallback onBlockTime;

  /// Opens "Marcar" for a client (spec 008, NGW-20).
  final VoidCallback onBook;
  final VoidCallback? onOpenUnclosed;

  /// With the side panel open, only "Bloquear horário" and "Marcar" stay on
  /// the right.
  final bool compactActions;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final viewModel = context.read<AgendaViewModel>();
    final week = query.view == AgendaView.week;
    final title = week
        ? formatWeekRange(l10n, query.from)
        : formatLongDay(l10n, query.date);
    return Wrap(
      spacing: HoreliaSpacing.s12,
      runSpacing: HoreliaSpacing.s12,
      crossAxisAlignment: WrapCrossAlignment.center,
      alignment: WrapAlignment.spaceBetween,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          spacing: HoreliaSpacing.s12,
          children: [
            HButton.outline(
              label: l10n.todayButton,
              size: HButtonSize.compact,
              onPressed: viewModel.goToToday,
            ),
            HRoundButton(
              icon: HoreliaIcons.previous,
              label: week ? l10n.previousWeek : l10n.previousDay,
              onPressed: viewModel.previous,
            ),
            HRoundButton(
              icon: HoreliaIcons.open,
              label: week ? l10n.nextWeek : l10n.nextDay,
              onPressed: viewModel.next,
            ),
            Semantics(
              header: true,
              liveRegion: true,
              child: Text(
                title,
                style: HoreliaTextStyles.titleMd.copyWith(color: colors.plum),
              ),
            ),
          ],
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          spacing: HoreliaSpacing.s12,
          children: [
            if (week && agenda.unclosed.isNotEmpty)
              Semantics(
                button: true,
                label:
                    '${l10n.unclosedChip(agenda.unclosed.length)}. '
                    '${l10n.unclosedBannerAction}',
                excludeSemantics: true,
                onTap: onOpenUnclosed,
                child: InkWell(
                  onTap: onOpenUnclosed,
                  borderRadius: HoreliaRadii.pillRadius,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      minHeight: HoreliaSizes.touchTarget,
                    ),
                    child: Center(
                      child: HTag(
                        label: l10n.unclosedChip(agenda.unclosed.length),
                        tone: HTagTone.warning,
                        icon: HoreliaIcons.warning,
                      ),
                    ),
                  ),
                ),
              ),
            if (!compactActions) ...[
              HSegmentedControl<AgendaView>(
                semanticLabel: '${l10n.viewDay} / ${l10n.viewWeek}',
                segments: [
                  HSegment(value: AgendaView.day, label: l10n.viewDay),
                  HSegment(value: AgendaView.week, label: l10n.viewWeek),
                ],
                value: query.view,
                onChanged: viewModel.setView,
              ),
              if (agenda.viewer.seesEveryone)
                StaffPicker(agenda: agenda, selected: query.staffMemberId),
            ],
            HButton.outline(
              label: l10n.blockTimeButton,
              size: HButtonSize.compact,
              leadingIcon: HoreliaIcons.locked,
              onPressed: actionsOff ? null : onBlockTime,
            ),
            BookButton(onPressed: actionsOff ? null : onBook),
          ],
        ),
      ],
    );
  }
}

/// "Marcar": the primary action of the agenda and of the record of a client
/// (spec 008). Off while offline or in a salon only to consult.
class BookButton extends StatelessWidget {
  const BookButton({required this.onPressed, super.key});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Semantics(
      label: l10n.bookActionSemantic,
      button: true,
      enabled: onPressed != null,
      excludeSemantics: true,
      onTap: onPressed,
      child: HButton.primary(
        label: l10n.bookAction,
        size: HButtonSize.compact,
        leadingIcon: HoreliaIcons.calendarAdd,
        onPressed: onPressed,
      ),
    );
  }
}

/// "Todas as profissionais" or one of them (dona and gerência).
class StaffPicker extends StatelessWidget {
  const StaffPicker({required this.agenda, required this.selected, super.key});

  final SalonAgenda agenda;
  final String? selected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    String label(String? id) {
      if (id == null) return l10n.allProfessionals;
      for (final staff in agenda.staff) {
        if (staff.id == id) return staff.displayName;
      }
      return l10n.allProfessionals;
    }

    return PopupMenuButton<String?>(
      tooltip: l10n.chooseProfessional,
      position: PopupMenuPosition.under,
      color: colors.surface,
      onSelected: (id) => context.read<AgendaViewModel>().setStaff(id),
      itemBuilder: (context) => [
        PopupMenuItem<String?>(child: Text(l10n.allProfessionals)),
        for (final staff in agenda.staff)
          PopupMenuItem<String?>(
            value: staff.id,
            child: Text(staff.displayName),
          ),
      ],
      child: Container(
        constraints: const BoxConstraints(minHeight: HoreliaSizes.touchTarget),
        padding: const EdgeInsets.symmetric(horizontal: HoreliaSpacing.s16),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: HoreliaRadii.pillRadius,
          border: Border.all(color: colors.line),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: HoreliaSpacing.s8,
          children: [
            Icon(
              HoreliaIcons.team,
              size: HoreliaSizes.iconMd,
              color: colors.plum,
            ),
            Text(
              label(selected),
              style: HoreliaTextStyles.body.copyWith(
                color: colors.ink,
                fontWeight: FontWeight.w600,
              ),
            ),
            Icon(
              HoreliaIcons.expand,
              size: HoreliaSizes.iconSm,
              color: colors.plum,
            ),
          ],
        ),
      ),
    );
  }
}
