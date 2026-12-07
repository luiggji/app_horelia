import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/di/injector.dart';
import 'package:horelia_negocios/app/l10n/salon_refusals.dart';
import 'package:horelia_negocios/app/router/app_router.dart';
import 'package:horelia_negocios/app/widgets/salon_shell.dart';
import 'package:horelia_negocios/features/salon_changes/domain/entities/schedule_change.dart';
import 'package:horelia_negocios/features/salon_changes/ui/widgets/change_preview_sheet.dart';
import 'package:horelia_negocios/features/services/domain/entities/salon_service.dart';
import 'package:horelia_negocios/features/services/ui/service_texts.dart';
import 'package:horelia_negocios/features/services/ui/view_models/services_state.dart';
import 'package:horelia_negocios/features/services/ui/view_models/services_view_model.dart';
import 'package:horelia_negocios/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// Width of the cards beside the list ("Como a cliente vê").
const double servicesSideWidth = 296;

/// Widest the list grows.
const double servicesListMaxWidth = 720;

/// Size of the picture of a service in the list.
const double serviceThumbSize = 48;

/// NGW-07, the services of the salon (`V2-NGW-07-*`): by category in the
/// order the client sees them, with their situation and warnings; pausing
/// and deleting pass by the sheet "O que muda" (NGW-16); the order changes
/// by "Mover para cima" and "Mover para baixo" (menu, keyboard and screen
/// reader) and, in "Mudar ordem", by arrows on each row and category.
class ServicesPage extends StatelessWidget {
  const ServicesPage({required this.establishmentId, super.key});

  final String establishmentId;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) {
      final viewModel = getIt<ServicesViewModel>(param1: establishmentId);
      unawaited(viewModel.load());
      return viewModel;
    },
    child: _ServicesScreen(establishmentId: establishmentId),
  );
}

class _ServicesScreen extends StatefulWidget {
  const _ServicesScreen({required this.establishmentId});

  final String establishmentId;

  @override
  State<_ServicesScreen> createState() => _ServicesScreenState();
}

class _ServicesScreenState extends State<_ServicesScreen> {
  bool _ordering = false;

  ServicesViewModel get _viewModel => context.read<ServicesViewModel>();

  void _create() =>
      NewServiceRoute(establishmentId: widget.establishmentId).go(context);

  void _edit(SalonService service) => ServiceRoute(
    establishmentId: widget.establishmentId,
    serviceId: service.id,
  ).go(context);

  Future<void> _pause(SalonService service, SalonServices services) async {
    final l10n = AppLocalizations.of(context);
    await showChangePreview(
      context,
      establishmentId: widget.establishmentId,
      change: ServicePauseChange(service.id),
      commit: () => _viewModel.pause(service.id),
      zone: services.zone,
      texts: ChangePreviewTexts(
        title: l10n.servicePauseTitle(service.name),
        intro: l10n.servicePauseIntro,
        confirmLabel: l10n.servicePauseConfirm,
        doneTitle: l10n.servicePausedTitle(service.name),
        directMessage: l10n.servicePausedToast(service.name),
      ),
    );
  }

  Future<void> _delete(SalonService service, SalonServices services) async {
    final l10n = AppLocalizations.of(context);
    await showChangePreview(
      context,
      establishmentId: widget.establishmentId,
      change: ServiceDeleteChange(service.id),
      commit: () => _viewModel.delete(service.id),
      zone: services.zone,
      texts: ChangePreviewTexts(
        title: l10n.serviceDeleteTitle(service.name),
        intro: l10n.serviceDeleteIntro,
        confirmLabel: l10n.serviceDeleteConfirm,
        doneTitle: l10n.serviceDeletedTitle(service.name),
        directMessage: l10n.serviceDeletedToast(service.name),
        danger: true,
      ),
    );
  }

  Future<void> _reactivate(SalonService service) async {
    final l10n = AppLocalizations.of(context);
    await _viewModel.reactivate(service.id);
    if (!mounted) return;
    final state = _viewModel.state;
    if (state is ServicesSuccess && state.failure == null) {
      HToast.show(context, message: l10n.serviceReactivatedToast(service.name));
    }
  }

  void _listen(BuildContext context, ServicesState state) {
    if (state is! ServicesSuccess || state.busyId != null) return;
    final l10n = AppLocalizations.of(context);
    final moved = state.moved;
    if (moved != null) {
      unawaited(
        SemanticsService.sendAnnouncement(
          View.of(context),
          l10n.servicesMoved(moved.name, moved.position, moved.category),
          Directionality.of(context),
        ),
      );
    }
    final failure = state.failure;
    if (failure != null) {
      HToast.show(context, message: salonRefusalLine(l10n, failure));
    }
  }

  @override
  Widget build(BuildContext context) =>
      BlocConsumer<ServicesViewModel, ServicesState>(
        listener: _listen,
        builder: (context, state) {
          final services = switch (state) {
            ServicesSuccess(:final services) ||
            ServicesEmpty(:final services) => services,
            _ => null,
          };
          return SalonShell(
            establishmentId: widget.establishmentId,
            part: SalonPart.services,
            canEdit: services?.canEdit,
            locked: _viewModel.busy,
            child: switch (state) {
              ServicesLoading() => const _ServicesLoading(),
              ServicesFailure() => _ServicesFailureView(state: state),
              ServicesEmpty(:final services) => _ServicesEmptyView(
                canEdit: services.canEdit,
                onCreate: _create,
              ),
              ServicesSuccess(:final services, :final busyId) => _ServicesList(
                services: services,
                busy: busyId != null,
                ordering: _ordering && services.canEdit,
                onToggleOrdering: () => setState(() => _ordering = !_ordering),
                onCreate: _create,
                onEdit: _edit,
                onPause: (service) => unawaited(_pause(service, services)),
                onDelete: (service) => unawaited(_delete(service, services)),
                onReactivate: (service) => unawaited(_reactivate(service)),
                onMove: (service, delta) =>
                    unawaited(_viewModel.move(service.id, delta)),
                onMoveCategory: (niche, delta) =>
                    unawaited(_viewModel.moveCategory(niche.id, delta)),
              ),
            },
          );
        },
      );
}

class _ServicesLoading extends StatelessWidget {
  const _ServicesLoading();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Semantics(
      label: l10n.servicesLoading,
      liveRegion: true,
      excludeSemantics: true,
      child: ListView(
        padding: const EdgeInsets.all(HoreliaSpacing.s24),
        children: [
          for (var i = 0; i < 4; i++)
            const Padding(
              padding: EdgeInsets.only(bottom: HoreliaSpacing.s16),
              child: Row(
                spacing: HoreliaSpacing.s16,
                children: [
                  HSkeleton(width: serviceThumbSize, height: serviceThumbSize),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: HoreliaSpacing.s8,
                      children: [
                        HSkeleton(width: 160),
                        HSkeleton(width: 220, height: 12),
                      ],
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

class _ServicesFailureView extends StatelessWidget {
  const _ServicesFailureView({required this.state});

  final ServicesFailure state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // A salon she has no link to, opened by its address (rule 15,
    // FR-052): "não encontrada", with the way to her salons.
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
            ? l10n.servicesOfflineMessage
            : l10n.errorGenericMessage,
        actionLabel: l10n.previewRetry,
        onAction: () => unawaited(context.read<ServicesViewModel>().retry()),
      ),
    );
  }
}

class _ServicesEmptyView extends StatelessWidget {
  const _ServicesEmptyView({required this.canEdit, required this.onCreate});

  final bool canEdit;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _Centered(
      child: HStateView(
        icon: HoreliaIcons.list,
        title: l10n.servicesEmptyTitle,
        message: canEdit
            ? l10n.servicesEmptyMessage
            : l10n.servicesEmptyReadOnly,
        actionLabel: canEdit ? l10n.servicesCreate : null,
        onAction: canEdit ? onCreate : null,
      ),
    );
  }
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

typedef _ServiceAction = void Function(SalonService service);

class _ServicesList extends StatelessWidget {
  const _ServicesList({
    required this.services,
    required this.busy,
    required this.ordering,
    required this.onToggleOrdering,
    required this.onCreate,
    required this.onEdit,
    required this.onPause,
    required this.onDelete,
    required this.onReactivate,
    required this.onMove,
    required this.onMoveCategory,
  });

  final SalonServices services;
  final bool busy;
  final bool ordering;
  final VoidCallback onToggleOrdering;
  final VoidCallback onCreate;
  final _ServiceAction onEdit;
  final _ServiceAction onPause;
  final _ServiceAction onDelete;
  final _ServiceAction onReactivate;
  final void Function(SalonService service, int delta) onMove;
  final void Function(Niche niche, int delta) onMoveCategory;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final wide = HAgendaScale.isWide(context);
    final canEdit = services.canEdit;
    final header = Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: HoreliaSpacing.s12,
      runSpacing: HoreliaSpacing.s12,
      children: [
        Semantics(
          header: true,
          child: Text(
            l10n.servicesTitle,
            style: HoreliaTextStyles.titleLg.copyWith(color: colors.plum),
          ),
        ),
        if (canEdit)
          Wrap(
            spacing: HoreliaSpacing.s12,
            runSpacing: HoreliaSpacing.s8,
            children: [
              HButton.outline(
                label: ordering
                    ? l10n.servicesReorderDone
                    : l10n.servicesReorder,
                leadingIcon: ordering
                    ? HoreliaIcons.selected
                    : HoreliaIcons.sort,
                size: HButtonSize.compact,
                onPressed: busy ? null : onToggleOrdering,
              ),
              if (wide)
                HButton.primary(
                  label: l10n.servicesCreate,
                  leadingIcon: HoreliaIcons.add,
                  size: HButtonSize.compact,
                  onPressed: busy ? null : onCreate,
                ),
            ],
          ),
      ],
    );
    final list = ListView(
      padding: EdgeInsets.fromLTRB(
        wide ? HoreliaSpacing.s24 : HoreliaSpacing.s16,
        HoreliaSpacing.s20,
        wide ? HoreliaSpacing.s24 : HoreliaSpacing.s16,
        HoreliaSpacing.s32,
      ),
      children: [
        header,
        if (!canEdit) ...[
          const SizedBox(height: HoreliaSpacing.s12),
          Text(
            l10n.servicesReadOnlyHint,
            style: HoreliaTextStyles.caption.copyWith(color: colors.muted),
          ),
        ],
        for (final (index, category) in services.categories.indexed)
          _CategorySection(
            category: category,
            first: index == 0,
            last: index == services.categories.length - 1,
            canEdit: canEdit,
            busy: busy,
            ordering: ordering,
            onEdit: onEdit,
            onPause: onPause,
            onDelete: onDelete,
            onReactivate: onReactivate,
            onMove: onMove,
            onMoveCategory: onMoveCategory,
          ),
      ],
    );
    if (!wide) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: list),
          if (canEdit)
            Padding(
              padding: EdgeInsets.fromLTRB(
                HoreliaSpacing.s16,
                HoreliaSpacing.s8,
                HoreliaSpacing.s16,
                HoreliaSpacing.bottomAction(context),
              ),
              child: HButton.primary(
                label: l10n.servicesCreate,
                leadingIcon: HoreliaIcons.add,
                expand: true,
                onPressed: busy ? null : onCreate,
              ),
            ),
        ],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Align(
            alignment: Alignment.topLeft,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: servicesListMaxWidth),
              child: list,
            ),
          ),
        ),
        SizedBox(
          width: servicesSideWidth,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              0,
              HoreliaSpacing.s20,
              HoreliaSpacing.s24,
              HoreliaSpacing.s32,
            ),
            children: [
              _HowClientSees(),
              const SizedBox(height: HoreliaSpacing.s16),
              _CountCard(services: services),
            ],
          ),
        ),
      ],
    );
  }
}

class _HowClientSees extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    return HCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: HoreliaSpacing.s8,
        children: [
          Text(
            l10n.servicesHowClientSees,
            style: HoreliaTextStyles.label.copyWith(color: colors.plum),
          ),
          for (final line in [
            l10n.servicesHowOrder,
            l10n.servicesHowMinute,
            l10n.servicesHowPaused,
            l10n.servicesHowBooked,
          ])
            Text(
              '• $line',
              style: HoreliaTextStyles.caption.copyWith(color: colors.ink),
            ),
        ],
      ),
    );
  }
}

class _CountCard extends StatelessWidget {
  const _CountCard({required this.services});

  final SalonServices services;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final total = services.all.length;
    return HCard(
      child: Row(
        spacing: HoreliaSpacing.s12,
        children: [
          Text(
            '$total',
            style: HoreliaTextStyles.displayMd.copyWith(color: colors.plum),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.servicesCount(total),
                  style: HoreliaTextStyles.body.copyWith(color: colors.ink),
                ),
                Text(
                  l10n.servicesVisible(services.visibleCount),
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

class _CategorySection extends StatelessWidget {
  const _CategorySection({
    required this.category,
    required this.first,
    required this.last,
    required this.canEdit,
    required this.busy,
    required this.ordering,
    required this.onEdit,
    required this.onPause,
    required this.onDelete,
    required this.onReactivate,
    required this.onMove,
    required this.onMoveCategory,
  });

  final ServiceCategory category;
  final bool first;
  final bool last;
  final bool canEdit;
  final bool busy;
  final bool ordering;
  final _ServiceAction onEdit;
  final _ServiceAction onPause;
  final _ServiceAction onDelete;
  final _ServiceAction onReactivate;
  final void Function(SalonService service, int delta) onMove;
  final void Function(Niche niche, int delta) onMoveCategory;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final niche = category.niche;
    return Padding(
      padding: const EdgeInsets.only(top: HoreliaSpacing.s24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            spacing: HoreliaSpacing.s8,
            children: [
              Container(
                width: HoreliaSpacing.s14,
                height: HoreliaSizes.strokeProgress,
                color: colors.plum,
              ),
              Flexible(
                child: Semantics(
                  header: true,
                  child: Text(
                    niche.name,
                    style: HoreliaTextStyles.label.copyWith(color: colors.plum),
                  ),
                ),
              ),
              Text(
                l10n.servicesCategoryCount(category.services.length),
                style: HoreliaTextStyles.caption.copyWith(color: colors.muted),
              ),
              const Spacer(),
              if (ordering) ...[
                HIconButton(
                  icon: HoreliaIcons.collapse,
                  label: l10n.servicesCategoryUp(niche.name),
                  disabled: first || busy,
                  onPressed: () => onMoveCategory(niche, -1),
                ),
                HIconButton(
                  icon: HoreliaIcons.expand,
                  label: l10n.servicesCategoryDown(niche.name),
                  disabled: last || busy,
                  onPressed: () => onMoveCategory(niche, 1),
                ),
              ],
            ],
          ),
          const SizedBox(height: HoreliaSpacing.s8),
          DecoratedBox(
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: HoreliaRadii.cardRadius,
              boxShadow: HoreliaShadows.card,
            ),
            child: Column(
              children: [
                for (final (index, service) in category.services.indexed) ...[
                  if (index > 0) Divider(height: 1, color: colors.line),
                  _ServiceRow(
                    service: service,
                    first: index == 0,
                    last: index == category.services.length - 1,
                    canEdit: canEdit,
                    busy: busy,
                    ordering: ordering,
                    onEdit: () => onEdit(service),
                    onPause: () => onPause(service),
                    onDelete: () => onDelete(service),
                    onReactivate: () => onReactivate(service),
                    onMove: (delta) => onMove(service, delta),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

enum _MenuAction { edit, pause, reactivate, up, down, delete }

class _ServiceRow extends StatelessWidget {
  const _ServiceRow({
    required this.service,
    required this.first,
    required this.last,
    required this.canEdit,
    required this.busy,
    required this.ordering,
    required this.onEdit,
    required this.onPause,
    required this.onDelete,
    required this.onReactivate,
    required this.onMove,
  });

  final SalonService service;
  final bool first;
  final bool last;
  final bool canEdit;
  final bool busy;
  final bool ordering;
  final VoidCallback onEdit;
  final VoidCallback onPause;
  final VoidCallback onDelete;
  final VoidCallback onReactivate;
  final ValueChanged<int> onMove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final takenDown = service.takenDown;
    final paused = service.status == ServiceStatus.paused;
    final tags = [
      if (takenDown != null)
        HTag(
          label: l10n.servicesTakenDown,
          tone: HTagTone.warning,
          icon: HoreliaIcons.noAccess,
        ),
      if (paused) HTag(label: l10n.servicesPaused, tone: HTagTone.neutral),
      if (service.warnings.contains(ServiceWarning.noStaff))
        HTag(
          label: l10n.servicesNoStaffWarning,
          tone: HTagTone.warning,
          icon: HoreliaIcons.userRemoved,
        ),
      if (service.warnings.contains(ServiceWarning.noSchedule))
        HTag(
          label: l10n.servicesNoScheduleWarning,
          tone: HTagTone.warning,
          icon: HoreliaIcons.noSlots,
        ),
    ];
    return InkWell(
      onTap: busy ? null : onEdit,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: HoreliaSpacing.s16,
          vertical: HoreliaSpacing.s12,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: HoreliaSpacing.s14,
          children: [
            ExcludeSemantics(
              child: Container(
                width: serviceThumbSize,
                height: serviceThumbSize,
                decoration: BoxDecoration(
                  color: colors.babyPink,
                  borderRadius: HoreliaRadii.thumbRadius,
                ),
                child: Icon(
                  HoreliaIcons.image,
                  size: HoreliaSizes.iconMd,
                  color: colors.plum,
                ),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: HoreliaSpacing.s4,
                children: [
                  Text(
                    service.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: HoreliaTextStyles.label.copyWith(color: colors.ink),
                  ),
                  Text(
                    serviceSummary(l10n, service),
                    style: HoreliaTextStyles.caption.copyWith(
                      color: colors.muted,
                    ),
                  ),
                  if (tags.isNotEmpty)
                    Wrap(
                      spacing: HoreliaSpacing.s8,
                      runSpacing: HoreliaSpacing.s4,
                      children: tags,
                    ),
                  if (takenDown != null)
                    HAlert(
                      tone: HAlertTone.error,
                      icon: HoreliaIcons.noAccess,
                      lead: l10n.servicesTakenDownLead,
                      message: l10n.servicesTakenDownReason(takenDown.reason),
                    ),
                ],
              ),
            ),
            if (ordering) ...[
              HIconButton(
                icon: HoreliaIcons.collapse,
                label: l10n.servicesMoveUpOf(service.name),
                disabled: first || busy,
                onPressed: () => onMove(-1),
              ),
              HIconButton(
                icon: HoreliaIcons.expand,
                label: l10n.servicesMoveDownOf(service.name),
                disabled: last || busy,
                onPressed: () => onMove(1),
              ),
            ] else if (canEdit)
              _ServiceMenu(
                service: service,
                first: first,
                last: last,
                busy: busy,
                onSelected: (action) => switch (action) {
                  _MenuAction.edit => onEdit(),
                  _MenuAction.pause => onPause(),
                  _MenuAction.reactivate => onReactivate(),
                  _MenuAction.up => onMove(-1),
                  _MenuAction.down => onMove(1),
                  _MenuAction.delete => onDelete(),
                },
              ),
          ],
        ),
      ),
    );
  }
}

class _ServiceMenu extends StatelessWidget {
  const _ServiceMenu({
    required this.service,
    required this.first,
    required this.last,
    required this.busy,
    required this.onSelected,
  });

  final SalonService service;
  final bool first;
  final bool last;
  final bool busy;
  final ValueChanged<_MenuAction> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    PopupMenuItem<_MenuAction> item(
      _MenuAction action,
      String label,
      IconData icon, {
      bool enabled = true,
      bool danger = false,
    }) => PopupMenuItem(
      value: action,
      enabled: enabled,
      child: Row(
        spacing: HoreliaSpacing.s12,
        children: [
          Icon(
            icon,
            size: HoreliaSizes.iconMd,
            color: danger ? colors.error : colors.plum,
          ),
          Text(
            label,
            style: HoreliaTextStyles.body.copyWith(
              color: danger ? colors.error : colors.ink,
            ),
          ),
        ],
      ),
    );
    // A service taken down by Horélia can be edited, never put back.
    final canToggle = service.takenDown == null;
    return PopupMenuButton<_MenuAction>(
      tooltip: l10n.servicesActions(service.name),
      enabled: !busy,
      color: colors.surface,
      icon: Icon(HoreliaIcons.list, color: colors.plum),
      onSelected: onSelected,
      itemBuilder: (_) => [
        item(_MenuAction.edit, l10n.servicesEdit, HoreliaIcons.edit),
        if (canToggle && service.status == ServiceStatus.active)
          item(_MenuAction.pause, l10n.servicesPause, HoreliaIcons.time),
        if (canToggle && service.status == ServiceStatus.paused)
          item(
            _MenuAction.reactivate,
            l10n.servicesReactivate,
            HoreliaIcons.refresh,
          ),
        item(
          _MenuAction.up,
          l10n.servicesMoveUp,
          HoreliaIcons.collapse,
          enabled: !first,
        ),
        item(
          _MenuAction.down,
          l10n.servicesMoveDown,
          HoreliaIcons.expand,
          enabled: !last,
        ),
        item(
          _MenuAction.delete,
          l10n.servicesDelete,
          HoreliaIcons.delete,
          danger: true,
        ),
      ],
    );
  }
}
