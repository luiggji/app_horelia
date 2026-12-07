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
import 'package:horelia_negocios/features/agenda/ui/widgets/agenda_toolbar.dart';
import 'package:horelia_negocios/features/clients/domain/entities/salon_client.dart';
import 'package:horelia_negocios/features/clients/ui/view_models/clients_view_model.dart';
import 'package:horelia_negocios/features/clients/ui/widgets/client_pieces.dart';
import 'package:horelia_negocios/features/salon_booking/ui/booking_texts.dart';
import 'package:horelia_negocios/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// NGW-24, the clients of the salon (`/e/:establishmentId/clients?q=`), for
/// the three roles; the database decides which records each one sees.
class ClientsPage extends StatelessWidget {
  const ClientsPage({required this.establishmentId, this.query, super.key});

  final String establishmentId;
  final String? query;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) {
      final viewModel = getIt<ClientsViewModel>(param1: establishmentId);
      unawaited(viewModel.open(query: query ?? ''));
      return viewModel;
    },
    child: SalonShell(
      establishmentId: establishmentId,
      section: NegociosSection.clients,
      child: _ClientsBody(establishmentId: establishmentId, query: query),
    ),
  );
}

class _ClientsBody extends StatefulWidget {
  const _ClientsBody({required this.establishmentId, this.query});

  final String establishmentId;
  final String? query;

  @override
  State<_ClientsBody> createState() => _ClientsBodyState();
}

class _ClientsBodyState extends State<_ClientsBody> {
  late final TextEditingController _search = TextEditingController(
    text: widget.query ?? '',
  );

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _book() =>
      BookRoute(establishmentId: widget.establishmentId).go(context);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final viewModel = context.read<ClientsViewModel>();
    final state = context.watch<ClientsViewModel>().state;
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 960;
        final list = switch (state) {
          ClientsLoading() => Semantics(
            label: l10n.clientsLoading,
            child: const Column(
              spacing: HoreliaSpacing.s8,
              children: [
                HSkeleton(height: 56),
                HSkeleton(height: 56),
                HSkeleton(height: 56),
                HSkeleton(height: 56),
              ],
            ),
          ),
          ClientsFailure(:final failure) => () {
            final message = failureMessage(l10n, failure);
            return HStateView(
              icon: message.icon,
              title: message.title,
              message: message.message,
              actionLabel: l10n.retry,
              onAction: viewModel.retry,
            );
          }(),
          ClientsEmpty(:final query) when query.trim().length >= 2 =>
            HStateView(
              icon: HoreliaIcons.search,
              title: l10n.clientsNoResultTitle,
              message: l10n.clientsNoResultMessage,
            ),
          ClientsEmpty() => HStateView(
            icon: HoreliaIcons.team,
            title: l10n.clientsEmptyTitle,
            message: l10n.clientsEmptyMessage,
            actionLabel: l10n.clientsEmptyAction,
            onAction: _book,
          ),
          ClientsSuccess(
            :final items,
            :final zone,
            :final next,
            :final loadingMore,
            :final moreFailure,
          ) =>
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: HoreliaRadii.cardRadius,
                    boxShadow: HoreliaShadows.card,
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: [
                      if (wide) const _HeaderRow(),
                      for (final (index, client) in items.indexed) ...[
                        if (index > 0 || wide)
                          Divider(height: 1, color: colors.line),
                        _ClientRow(
                          client: client,
                          zone: zone ?? EstablishmentTimeZone.saoPaulo,
                          wide: wide,
                          onPressed: () => ClientRoute(
                            establishmentId: widget.establishmentId,
                            clientId: client.id,
                          ).go(context),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: HoreliaSpacing.s16),
                if (moreFailure != null)
                  HAlert(
                    tone: HAlertTone.error,
                    message: failureLine(l10n, moreFailure),
                    announce: true,
                  ),
                if (next != null)
                  Center(
                    child: HButton.outline(
                      label: l10n.clientsLoadMore,
                      size: HButtonSize.compact,
                      loading: loadingMore,
                      onPressed: loadingMore ? null : viewModel.loadMore,
                    ),
                  )
                else
                  Center(
                    child: Text(
                      l10n.clientsEndOfList,
                      style: HoreliaTextStyles.caption.copyWith(
                        color: colors.muted,
                      ),
                    ),
                  ),
              ],
            ),
        };
        final main = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: HSearchField(
                hintText: l10n.clientsSearch,
                clearLabel: l10n.clientsSearchClear,
                controller: _search,
                onChanged: viewModel.search,
              ),
            ),
            const SizedBox(height: HoreliaSpacing.s16),
            list,
          ],
        );
        return SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            wide ? HoreliaSpacing.s24 : HoreliaSpacing.s16,
            HoreliaSpacing.s16,
            wide ? HoreliaSpacing.s24 : HoreliaSpacing.s16,
            HoreliaSpacing.bottomAction(context),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: HoreliaSpacing.s16,
                runSpacing: HoreliaSpacing.s8,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Semantics(
                        header: true,
                        child: Text(
                          l10n.clientsTitle,
                          style: HoreliaTextStyles.titleMd.copyWith(
                            color: colors.plum,
                          ),
                        ),
                      ),
                      Text(
                        l10n.clientsSubtitle,
                        style: HoreliaTextStyles.caption.copyWith(
                          color: colors.muted,
                        ),
                      ),
                    ],
                  ),
                  BookButton(onPressed: _book),
                ],
              ),
              const SizedBox(height: HoreliaSpacing.s16),
              if (wide)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: HoreliaSpacing.s24,
                  children: [
                    Expanded(child: main),
                    const SizedBox(width: 296, child: _HowCard()),
                  ],
                )
              else ...[
                main,
                const SizedBox(height: HoreliaSpacing.s16),
                const _HowCard(),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _HeaderRow extends StatelessWidget {
  const _HeaderRow();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final style = HoreliaTextStyles.overline.copyWith(color: colors.muted);
    return ExcludeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: HoreliaSpacing.s20,
          vertical: HoreliaSpacing.s12,
        ),
        child: Row(
          children: [
            const SizedBox(width: 52),
            Expanded(
              flex: 3,
              child: Text(l10n.clientsColName.toUpperCase(), style: style),
            ),
            Expanded(
              flex: 2,
              child: Text(l10n.clientsColPhone.toUpperCase(), style: style),
            ),
            Expanded(
              flex: 3,
              child: Text(l10n.clientsColApp.toUpperCase(), style: style),
            ),
            Expanded(
              flex: 2,
              child: Text(l10n.clientsColLastVisit.toUpperCase(), style: style),
            ),
            const SizedBox(width: HoreliaSizes.iconMd),
          ],
        ),
      ),
    );
  }
}

class _ClientRow extends StatelessWidget {
  const _ClientRow({
    required this.client,
    required this.zone,
    required this.wide,
    required this.onPressed,
  });

  final SalonClient client;
  final EstablishmentTimeZone zone;
  final bool wide;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final phone = formatPhone(client.whatsappE164);
    final last = client.lastVisitAt == null
        ? l10n.bookClientNeverCame
        : formatInstantDay(l10n, client.lastVisitAt!, zone);
    final tags = Wrap(
      spacing: HoreliaSpacing.s6,
      runSpacing: HoreliaSpacing.s4,
      children: [
        ClientAppTag(hasApp: client.hasApp),
        if (client.possibleDuplicate)
          HTag(
            label: l10n.clientPossibleDuplicate,
            tone: HTagTone.warning,
            icon: HoreliaIcons.team,
          ),
      ],
    );
    final name = Text(
      client.name,
      style: HoreliaTextStyles.body.copyWith(
        color: colors.ink,
        fontWeight: FontWeight.w600,
      ),
    );
    final phoneText = Text(
      phone,
      style: HoreliaTextStyles.body.copyWith(color: colors.ink),
    );
    final lastText = Text(
      last,
      style: HoreliaTextStyles.body.copyWith(color: colors.ink),
    );
    return Semantics(
      button: true,
      label: [
        l10n.clientsOpenSemantic(client.name),
        if (phone.isNotEmpty) phone,
        if (client.hasApp) l10n.clientHasApp else l10n.clientNoApp,
        if (client.possibleDuplicate) l10n.clientPossibleDuplicate,
        '${l10n.clientsColLastVisit}: $last',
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
                ClientInitials(name: client.name),
                if (wide) ...[
                  Expanded(flex: 3, child: name),
                  Expanded(flex: 2, child: phoneText),
                  Expanded(flex: 3, child: tags),
                  Expanded(flex: 2, child: lastText),
                ] else
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: HoreliaSpacing.s2,
                      children: [
                        name,
                        if (phone.isNotEmpty)
                          Text(
                            phone,
                            style: HoreliaTextStyles.caption.copyWith(
                              color: colors.muted,
                            ),
                          ),
                        tags,
                        Text(
                          '${l10n.clientsColLastVisit}: $last',
                          style: HoreliaTextStyles.caption.copyWith(
                            color: colors.muted,
                          ),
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

class _HowCard extends StatelessWidget {
  const _HowCard();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    return ClientCard(
      title: l10n.clientsHowTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: HoreliaSpacing.s8,
        children: [
          for (final line in [
            l10n.clientsHow1,
            l10n.clientsHow2,
            l10n.clientsHow3,
          ])
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: HoreliaSpacing.s8,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: HoreliaSpacing.s6),
                  child: Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: colors.taupe,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    line,
                    style: HoreliaTextStyles.body.copyWith(color: colors.ink),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
