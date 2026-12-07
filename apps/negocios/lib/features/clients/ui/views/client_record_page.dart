import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/di/injector.dart';
import 'package:horelia_negocios/app/l10n/failure_messages.dart';
import 'package:horelia_negocios/app/l10n/formatters.dart';
import 'package:horelia_negocios/app/router/app_router.dart';
import 'package:horelia_negocios/app/widgets/negocios_top_bar.dart';
import 'package:horelia_negocios/app/widgets/salon_shell.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_date.dart';
import 'package:horelia_negocios/features/agenda/ui/widgets/agenda_toolbar.dart';
import 'package:horelia_negocios/features/clients/domain/entities/salon_client.dart';
import 'package:horelia_negocios/features/clients/ui/client_texts.dart';
import 'package:horelia_negocios/features/clients/ui/view_models/client_note_view_model.dart';
import 'package:horelia_negocios/features/clients/ui/view_models/client_record_view_model.dart';
import 'package:horelia_negocios/features/clients/ui/view_models/edit_client_view_model.dart';
import 'package:horelia_negocios/features/clients/ui/view_models/erase_client_view_model.dart';
import 'package:horelia_negocios/features/clients/ui/view_models/merge_view_model.dart';
import 'package:horelia_negocios/features/clients/ui/widgets/client_dialogs.dart';
import 'package:horelia_negocios/features/clients/ui/widgets/client_note_card.dart';
import 'package:horelia_negocios/features/clients/ui/widgets/client_pieces.dart';
import 'package:horelia_negocios/features/salon_booking/ui/booking_texts.dart';
import 'package:horelia_negocios/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';
import 'package:url_launcher/url_launcher.dart';

/// NGW-25, the record of a client (`/e/:establishmentId/clients/:clientId`).
/// Opened alone by its address it has its way out to the list; a merged
/// record opens the new one; an erased, unknown or other salon's record
/// says "Não encontramos esta cliente" (rule 15).
class ClientRecordPage extends StatelessWidget {
  const ClientRecordPage({
    required this.establishmentId,
    required this.clientId,
    super.key,
  });

  final String establishmentId;
  final String clientId;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) {
      final viewModel = getIt<ClientRecordViewModel>(param1: clientId);
      unawaited(viewModel.load());
      return viewModel;
    },
    child: SalonShell(
      establishmentId: establishmentId,
      section: NegociosSection.clients,
      child: _RecordBody(establishmentId: establishmentId),
    ),
  );
}

class _RecordBody extends StatelessWidget {
  const _RecordBody({required this.establishmentId});

  final String establishmentId;

  void _toList(BuildContext context) =>
      ClientsRoute(establishmentId: establishmentId).go(context);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocConsumer<ClientRecordViewModel, ClientRecordState>(
      listenWhen: (_, now) => now is ClientRecordMergedState,
      listener: (context, state) => ClientRoute(
        establishmentId: establishmentId,
        clientId: (state as ClientRecordMergedState).clientId,
      ).go(context),
      builder: (context, state) => switch (state) {
        ClientRecordLoading() || ClientRecordMergedState() => Semantics(
          label: l10n.clientsLoading,
          child: const Padding(
            padding: EdgeInsets.all(HoreliaSpacing.s24),
            child: Column(
              spacing: HoreliaSpacing.s12,
              children: [
                HSkeleton(height: 120),
                HSkeleton(height: 72),
                HSkeleton(height: 160),
              ],
            ),
          ),
        ),
        ClientRecordNotFound() => _Centered(
          child: HStateView(
            icon: HoreliaIcons.search,
            title: l10n.clientNotFoundTitle,
            message: l10n.clientNotFoundMessage,
            actionLabel: l10n.clientNotFoundAction,
            onAction: () => _toList(context),
          ),
        ),
        ClientRecordFailure(:final failure) => _Centered(
          child: () {
            final message = failureMessage(l10n, failure);
            return HStateView(
              icon: message.icon,
              title: message.title,
              message: message.message,
              actionLabel: l10n.retry,
              onAction: context.read<ClientRecordViewModel>().load,
              secondaryLabel: l10n.clientNotFoundAction,
              onSecondary: () => _toList(context),
            );
          }(),
        ),
        final ClientRecordSuccess success => BlocProvider(
          key: ValueKey('note-${success.record.id}'),
          create: (_) => getIt<ClientNoteViewModel>(
            param1: success.record.id,
            param2: success.record.note,
          ),
          child: BlocListener<ClientRecordViewModel, ClientRecordState>(
            listener: (context, state) {
              if (state case ClientRecordSuccess(:final record)) {
                context.read<ClientNoteViewModel>().reset(record.note);
              }
            },
            child: _Record(
              establishmentId: establishmentId,
              state: success,
              onList: () => _toList(context),
            ),
          ),
        ),
      },
    );
  }
}

class _Centered extends StatelessWidget {
  const _Centered({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(HoreliaSpacing.s24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: child,
      ),
    ),
  );
}

class _Record extends StatelessWidget {
  const _Record({
    required this.establishmentId,
    required this.state,
    required this.onList,
  });

  final String establishmentId;
  final ClientRecordSuccess state;
  final VoidCallback onList;

  Future<void> _merge(BuildContext context) async {
    final record = state.record;
    final viewModel = context.read<ClientRecordViewModel>();
    final l10n = AppLocalizations.of(context);
    final result = await showDialog<MergeRequestState>(
      context: context,
      barrierDismissible: false,
      builder: (_) => BlocProvider(
        create: (_) => getIt<MergeViewModel>(),
        child: MergeDialog(record: record),
      ),
    );
    if (result case MergeDone(:final merge) when context.mounted) {
      final until = merge.expiresAt;
      if (until != null) {
        HToast.show(
          context,
          message: l10n.clientMergePending(
            formatInstantDay(l10n, until, record.zone),
          ),
        );
      }
      await viewModel.refresh();
    }
  }

  Future<void> _erase(BuildContext context) async {
    final record = state.record;
    final l10n = AppLocalizations.of(context);
    final result = await showDialog<EraseClientState>(
      context: context,
      barrierDismissible: false,
      builder: (_) => BlocProvider(
        create: (_) => getIt<EraseClientViewModel>(param1: record.id),
        child: EraseDialog(record: record),
      ),
    );
    if (result is EraseDone && context.mounted) {
      HToast.show(context, message: l10n.clientErased);
      onList();
    }
  }

  Future<void> _edit(BuildContext context) async {
    final record = state.record;
    final viewModel = context.read<ClientRecordViewModel>();
    final done = await showDialog<ClientContact>(
      context: context,
      barrierDismissible: false,
      builder: (_) => BlocProvider(
        create: (_) => getIt<EditClientViewModel>(
          param1: ClientContact(
            id: record.id,
            name: record.name,
            whatsappE164: record.whatsappE164,
            hasApp: record.hasApp,
          ),
        ),
        child: const EditClientDialog(),
      ),
    );
    if (done != null && context.mounted) await viewModel.refresh();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final record = state.record;
    final actions = record.actions;
    final noteViewModel = context.read<ClientNoteViewModel>();
    final noteState = context.watch<ClientNoteViewModel>().state;
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 960;
        final menuItems = <PopupMenuEntry<VoidCallback>>[
          if (actions.canErase)
            PopupMenuItem(
              value: () => unawaited(_erase(context)),
              child: _MenuLine(
                icon: HoreliaIcons.delete,
                label: l10n.clientErase,
              ),
            ),
          // A record with the app: only the note of the salon goes
          // (FR-021).
          if (record.hasApp && actions.canEditNote && noteState.read != null)
            PopupMenuItem(
              value: () {
                noteViewModel.edit('');
                unawaited(noteViewModel.save());
              },
              child: _MenuLine(
                icon: HoreliaIcons.delete,
                label: l10n.clientEraseNote,
              ),
            ),
        ];
        final header = ClientCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: HoreliaSpacing.s16,
                children: [
                  ClientInitials(name: record.name, size: 64),
                  Expanded(child: _Identity(record: record)),
                  if (menuItems.isNotEmpty)
                    PopupMenuButton<VoidCallback>(
                      tooltip: l10n.clientMenu,
                      position: PopupMenuPosition.under,
                      color: colors.surface,
                      icon: Icon(HoreliaIcons.expand, color: colors.plum),
                      itemBuilder: (_) => menuItems,
                      onSelected: (action) => action(),
                    ),
                ],
              ),
              if (actions.canBook || actions.canEditContact) ...[
                Divider(height: HoreliaSpacing.s32, color: colors.line),
                Wrap(
                  spacing: HoreliaSpacing.s12,
                  runSpacing: HoreliaSpacing.s8,
                  children: [
                    if (actions.canBook)
                      BookButton(
                        onPressed: () => BookRoute(
                          establishmentId: establishmentId,
                          client: record.id,
                        ).go(context),
                      ),
                    if (actions.canEditContact)
                      HButton.outline(
                        label: l10n.clientEditContact,
                        size: HButtonSize.compact,
                        leadingIcon: HoreliaIcons.edit,
                        onPressed: () => unawaited(_edit(context)),
                      ),
                  ],
                ),
              ],
              if (record.hasApp && !record.accountDeleted) ...[
                const SizedBox(height: HoreliaSpacing.s12),
                HAlert(
                  icon: HoreliaIcons.locked,
                  message: l10n.clientHasAppNotice,
                ),
              ],
              if (record.accountDeleted) ...[
                const SizedBox(height: HoreliaSpacing.s12),
                Text(
                  l10n.clientAccountClosedMessage,
                  style: HoreliaTextStyles.body.copyWith(color: colors.ink),
                ),
              ],
            ],
          ),
        );
        final merge = _MergeNotice(
          record: record,
          onMerge: () => unawaited(_merge(context)),
        );
        final stats = _Stats(stats: record.stats, wide: wide);
        final history = _History(
          establishmentId: establishmentId,
          state: state,
        );
        final note = record.accountDeleted
            ? null
            : ClientNoteCard(canEdit: actions.canEditNote, zone: record.zone);
        final main = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: HoreliaSpacing.s16,
          children: [header, merge, stats, history],
        );
        return SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            wide ? HoreliaSpacing.s24 : HoreliaSpacing.s16,
            HoreliaSpacing.s12,
            wide ? HoreliaSpacing.s24 : HoreliaSpacing.s16,
            HoreliaSpacing.bottomAction(context),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: HLink(
                  label: l10n.clientBackToList,
                  icon: HoreliaIcons.back,
                  onPressed: onList,
                ),
              ),
              const SizedBox(height: HoreliaSpacing.s12),
              if (wide)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: HoreliaSpacing.s24,
                  children: [
                    Expanded(child: main),
                    if (note != null) SizedBox(width: 344, child: note),
                  ],
                )
              else ...[
                main,
                if (note != null) ...[
                  const SizedBox(height: HoreliaSpacing.s16),
                  note,
                ],
              ],
            ],
          ),
        );
      },
    );
  }
}

class _MenuLine extends StatelessWidget {
  const _MenuLine({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    return Row(
      spacing: HoreliaSpacing.s8,
      children: [
        Icon(icon, color: colors.raspberry),
        Text(
          label,
          style: HoreliaTextStyles.body.copyWith(color: colors.raspberry),
        ),
      ],
    );
  }
}

class _Identity extends StatelessWidget {
  const _Identity({required this.record});

  final SalonClientRecord record;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final whatsapp = record.whatsappE164;
    final name = record.accountDeleted
        ? l10n.clientAccountClosed
        : record.name ?? '';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: HoreliaSpacing.s4,
      children: [
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: HoreliaSpacing.s8,
          runSpacing: HoreliaSpacing.s4,
          children: [
            Semantics(
              header: true,
              child: Text(
                name,
                style: HoreliaTextStyles.titleLg.copyWith(color: colors.plum),
              ),
            ),
            if (!record.accountDeleted) ClientAppTag(hasApp: record.hasApp),
          ],
        ),
        if (record.accountDeleted)
          Text(
            l10n.clientAccountClosedNoContact,
            style: HoreliaTextStyles.caption.copyWith(color: colors.muted),
          )
        else if (whatsapp != null)
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: HoreliaSpacing.s12,
            children: [
              Text(
                formatPhone(whatsapp),
                style: HoreliaTextStyles.body.copyWith(color: colors.ink),
              ),
              // The WhatsApp of the salon, for a client with or without the
              // app (FR-028).
              Semantics(
                label: l10n.detailWhatsappSemantic(name),
                link: true,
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
        Text(
          l10n.clientSince(formatInstantDay(l10n, record.since, record.zone)),
          style: HoreliaTextStyles.caption.copyWith(color: colors.muted),
        ),
      ],
    );
  }
}

void _openWhatsapp(String whatsapp) => unawaited(
  launchUrl(
    Uri.parse('https://wa.me/${whatsapp.replaceAll(RegExp(r'\D'), '')}'),
    mode: LaunchMode.externalApplication,
  ),
);

class _MergeNotice extends StatelessWidget {
  const _MergeNotice({required this.record, required this.onMerge});

  final SalonClientRecord record;
  final VoidCallback onMerge;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final merge = record.merge;
    if (merge == null) return const SizedBox.shrink();
    String day(DateTime? at) =>
        at == null ? '' : formatInstantDay(l10n, at, record.zone);
    return switch (merge.status) {
      ClientMergeStatus.suggested => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: HoreliaSpacing.s8,
        children: [
          HAlert(
            tone: HAlertTone.warning,
            lead: l10n.clientPossibleDuplicate,
            message: l10n.clientMergeBanner(merge.otherName ?? ''),
          ),
          if (record.actions.canRequestMerge)
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: HButton.outline(
                label: l10n.clientMergeAction,
                size: HButtonSize.compact,
                leadingIcon: HoreliaIcons.team,
                onPressed: onMerge,
              ),
            ),
        ],
      ),
      ClientMergeStatus.pending => HAlert(
        icon: HoreliaIcons.time,
        message: l10n.clientMergePending(day(merge.expiresAt)),
      ),
      ClientMergeStatus.declined ||
      ClientMergeStatus.expired when merge.nextRequestAt != null => HAlert(
        icon: HoreliaIcons.info,
        message: l10n.clientMergeDeclined(day(merge.nextRequestAt)),
      ),
      _ => const SizedBox.shrink(),
    };
  }
}

class _Stats extends StatelessWidget {
  const _Stats({required this.stats, required this.wide});

  final ClientStats stats;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final items = [
      (stats.completed, l10n.clientStatCompleted(stats.completed)),
      (stats.noShow, l10n.clientStatNoShow(stats.noShow)),
      (
        stats.cancelledByClient,
        l10n.clientStatCancelledByClient(stats.cancelledByClient),
      ),
      (
        stats.cancelledByEstablishment,
        l10n.clientStatCancelledBySalon(stats.cancelledByEstablishment),
      ),
    ];
    Widget tile((int, String) item) => Semantics(
      label: '${item.$1} ${item.$2}',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.all(HoreliaSpacing.s16),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: HoreliaRadii.cardRadius,
          boxShadow: HoreliaShadows.card,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${item.$1}',
              style: HoreliaTextStyles.titleLg.copyWith(color: colors.plum),
            ),
            Text(
              item.$2,
              style: HoreliaTextStyles.caption.copyWith(color: colors.muted),
            ),
          ],
        ),
      ),
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 560 ? 4 : 2;
        final width =
            (constraints.maxWidth - HoreliaSpacing.s12 * (columns - 1)) /
            columns;
        return Wrap(
          spacing: HoreliaSpacing.s12,
          runSpacing: HoreliaSpacing.s12,
          children: [
            for (final item in items) SizedBox(width: width, child: tile(item)),
          ],
        );
      },
    );
  }
}

class _History extends StatelessWidget {
  const _History({required this.establishmentId, required this.state});

  final String establishmentId;
  final ClientRecordSuccess state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final zone = state.record.zone;
    final viewModel = context.read<ClientRecordViewModel>();
    return ClientCard(
      title: l10n.clientHistoryTitle,
      padding: const EdgeInsets.symmetric(vertical: HoreliaSpacing.s16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (state.appointments.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: HoreliaSpacing.s20,
              ),
              child: Text(
                l10n.clientHistoryEmpty,
                style: HoreliaTextStyles.body.copyWith(color: colors.muted),
              ),
            ),
          for (final (index, item) in state.appointments.indexed) ...[
            if (index > 0) Divider(height: 1, color: colors.line),
            _HistoryRow(
              item: item,
              zone: zone,
              onPressed: () => AppointmentRoute(
                establishmentId: establishmentId,
                appointmentId: item.appointmentId,
              ).go(context),
            ),
          ],
          if (state.moreFailure != null)
            Padding(
              padding: const EdgeInsets.all(HoreliaSpacing.s16),
              child: HAlert(
                tone: HAlertTone.error,
                message: failureLine(l10n, state.moreFailure!),
                announce: true,
              ),
            ),
          if (state.nextBefore != null)
            Center(
              child: Padding(
                padding: const EdgeInsets.only(top: HoreliaSpacing.s12),
                child: HButton.outline(
                  label: l10n.clientHistoryMore,
                  size: HButtonSize.compact,
                  loading: state.loadingMore,
                  onPressed: state.loadingMore ? null : viewModel.loadMore,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _HistoryRow extends StatelessWidget {
  const _HistoryRow({
    required this.item,
    required this.zone,
    required this.onPressed,
  });

  final ClientAppointment item;
  final EstablishmentTimeZone zone;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final day = formatDayMonth(l10n, SalonDate.of(item.startsAt, zone));
    final time = formatInstant(item.startsAt, zone);
    final services = item.services.join(', ');
    final staff = item.staffNames.join(', ');
    final status = clientStatusLabel(l10n, item.status);
    return Semantics(
      button: true,
      label: [
        day,
        time,
        services,
        if (staff.isNotEmpty) staff,
        status,
        if (item.fitIn) l10n.agendaFitIn,
      ].join(', '),
      excludeSemantics: true,
      onTap: onPressed,
      child: InkWell(
        onTap: onPressed,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: HoreliaSpacing.s20,
              vertical: HoreliaSpacing.s12,
            ),
            child: Row(
              spacing: HoreliaSpacing.s12,
              children: [
                SizedBox(
                  width: 96,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        day,
                        style: HoreliaTextStyles.body.copyWith(
                          color: colors.ink,
                          fontWeight: FontWeight.w600,
                        ),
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
                    spacing: HoreliaSpacing.s4,
                    children: [
                      Text(
                        staff.isEmpty
                            ? services
                            : l10n.clientHistoryLine(services, staff),
                        style: HoreliaTextStyles.body.copyWith(
                          color: colors.ink,
                        ),
                      ),
                      Wrap(
                        spacing: HoreliaSpacing.s6,
                        runSpacing: HoreliaSpacing.s4,
                        children: [
                          HTag(
                            label: status,
                            tone: clientStatusTone(item.status),
                          ),
                          if (item.fitIn) HTag(label: l10n.agendaFitIn),
                        ],
                      ),
                    ],
                  ),
                ),
                Icon(
                  HoreliaIcons.open,
                  size: HoreliaSizes.iconMd,
                  color: colors.plum,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
