import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_auth/horelia_auth.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/di/injector.dart';
import 'package:horelia_negocios/app/l10n/failure_messages.dart';
import 'package:horelia_negocios/app/l10n/formatters.dart';
import 'package:horelia_negocios/app/router/app_router.dart';
import 'package:horelia_negocios/app/session/account_view_model.dart';
import 'package:horelia_negocios/app/widgets/contact_horelia.dart';
import 'package:horelia_negocios/app/widgets/negocios_top_bar.dart';
import 'package:horelia_negocios/features/access/domain/entities/membership.dart';
import 'package:horelia_negocios/features/access/ui/view_models/establishments_state.dart';
import 'package:horelia_negocios/features/access/ui/view_models/establishments_view_model.dart';
import 'package:horelia_negocios/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// NGW-02: choose the salon. With a single salon and no invitation, it goes
/// straight to its agenda when [autoOpen].
class EstablishmentsView extends StatelessWidget {
  const EstablishmentsView({this.autoOpen = true, super.key});

  final bool autoOpen;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) {
      final viewModel = getIt<EstablishmentsViewModel>();
      unawaited(viewModel.load(autoOpen: autoOpen));
      return viewModel;
    },
    child: const _EstablishmentsBody(),
  );
}

class _EstablishmentsBody extends StatelessWidget {
  const _EstablishmentsBody();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final wide = HAgendaScale.isWide(context);
    return BlocConsumer<EstablishmentsViewModel, EstablishmentsState>(
      listener: (context, state) {
        switch (state) {
          // Spec 010: the address of the salon alone; the gate opens her
          // first screen (the first steps for an owner of a salon in draft).
          case EstablishmentsSingle(:final establishmentId):
            SalonHomeRoute(establishmentId: establishmentId).go(context);
          case EstablishmentsSuccess(:final joined?):
            context.read<EstablishmentsViewModel>().joinedOpened();
            SalonHomeRoute(establishmentId: joined).go(context);
          default:
            break;
        }
      },
      builder: (context, state) {
        final viewModel = context.read<EstablishmentsViewModel>();
        final body = switch (state) {
          EstablishmentsInitial() ||
          EstablishmentsLoading() ||
          EstablishmentsSingle() => const _ListSkeleton(),
          EstablishmentsEmpty() => _Empty(
            onReload: () => viewModel.load(autoOpen: false),
          ),
          EstablishmentsFailure(:final failure) => _FailureState(
            failure: failure,
            onRetry: viewModel.load,
          ),
          EstablishmentsSuccess() => _List(state: state),
        };
        // Accepting an invitation: back and leaving the account wait for
        // the answer (rule 13).
        final accepting =
            state is EstablishmentsSuccess && state.accepting != null;
        return PopScope(
          canPop: !accepting,
          child: Scaffold(
            backgroundColor: colors.offWhite,
            body: SafeArea(
              child: Column(
                children: [
                  NegociosTopBar(
                    compact: !wide,
                    trailing: _SignOutButton(
                      label: l10n.signOut,
                      enabled: !accepting,
                    ),
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: EdgeInsets.fromLTRB(
                        HoreliaSpacing.s16,
                        wide ? 48 : HoreliaSpacing.s24,
                        HoreliaSpacing.s16,
                        HoreliaSpacing.bottomAction(context),
                      ),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 600),
                          child: body,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SignOutButton extends StatelessWidget {
  const _SignOutButton({required this.label, required this.enabled});

  final String label;
  final bool enabled;

  @override
  Widget build(BuildContext context) => HLink(
    label: label,
    icon: HoreliaIcons.signOut,
    onPressed: enabled
        ? () => context.read<AccountViewModel>().signOut()
        : null,
  );
}

class _List extends StatelessWidget {
  const _List({required this.state});

  final EstablishmentsSuccess state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final data = state.data;
    final locked = state.accepting != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (data.establishments.isNotEmpty) ...[
          Semantics(
            header: true,
            child: Text(
              l10n.establishmentsTitle,
              style: HoreliaTextStyles.titleLg.copyWith(color: colors.plum),
            ),
          ),
          const SizedBox(height: HoreliaSpacing.s4),
          Text(
            l10n.establishmentsCount(data.establishments.length),
            style: HoreliaTextStyles.bodyLg.copyWith(color: colors.muted),
          ),
          const SizedBox(height: HoreliaSpacing.s24),
          _Card(
            children: [
              for (final establishment in data.establishments)
                _EstablishmentRow(
                  establishment: establishment,
                  enabled: !locked,
                ),
            ],
          ),
        ],
        if (data.invitations.isNotEmpty) ...[
          const SizedBox(height: HoreliaSpacing.s32),
          Semantics(
            header: true,
            child: Text(
              l10n.invitationsTitle,
              style: HoreliaTextStyles.headline.copyWith(color: colors.plum),
            ),
          ),
          const SizedBox(height: HoreliaSpacing.s12),
          if (state.acceptFailure case final AppFailure failure) ...[
            HAlert(
              message: invitationFailureLine(l10n, failure),
              tone: HAlertTone.error,
              announce: true,
            ),
            const SizedBox(height: HoreliaSpacing.s12),
          ],
          _Card(
            children: [
              for (final invitation in data.invitations)
                _InvitationRow(
                  invitation: invitation,
                  accepting: state.accepting == invitation.id,
                  enabled: !locked,
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: HoreliaRadii.cardRadius,
        boxShadow: HoreliaShadows.card,
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (final (index, child) in children.indexed) ...[
            if (index > 0) Divider(height: 1, thickness: 1, color: colors.line),
            child,
          ],
        ],
      ),
    );
  }
}

class _Monogram extends StatelessWidget {
  const _Monogram({required this.name, this.faded = false});

  final String name;
  final bool faded;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    final color = faded ? colors.taupe : colors.plum;
    return ExcludeSemantics(
      child: Container(
        width: 44,
        height: 44,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: colors.white,
          shape: BoxShape.circle,
          border: Border.all(color: color, width: HoreliaSizes.strokeEmphasis),
        ),
        child: Padding(
          padding: const EdgeInsets.all(HoreliaSpacing.s4),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              initialsOf(name),
              style: HoreliaTextStyles.label.copyWith(
                fontFamily: HoreliaTextStyles.titleSm.fontFamily,
                color: faded ? colors.muted : colors.plum,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _EstablishmentRow extends StatelessWidget {
  const _EstablishmentRow({required this.establishment, required this.enabled});

  final MyEstablishment establishment;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final closed = establishment.status.readOnly;
    final role = roleLabel(l10n, establishment.role);
    return HPressable(
      semanticLabel: l10n.establishmentOpenSemantic(establishment.name, role),
      onPressed: enabled
          ? () => SalonHomeRoute(establishmentId: establishment.id).go(context)
          : null,
      builder: (context, states) => ColoredBox(
        color: states.contains(WidgetState.pressed)
            ? colors.pressed
            : Colors.transparent,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: HoreliaSpacing.s20,
            vertical: HoreliaSpacing.s14,
          ),
          child: Row(
            spacing: HoreliaSpacing.s14,
            children: [
              _Monogram(name: establishment.name, faded: closed),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: HoreliaSpacing.s2,
                  children: [
                    Wrap(
                      spacing: HoreliaSpacing.s8,
                      runSpacing: HoreliaSpacing.s4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          establishment.name,
                          style: HoreliaTextStyles.label.copyWith(
                            color: closed ? colors.muted : colors.ink,
                          ),
                        ),
                        if (closed)
                          HTag(
                            label: l10n.establishmentClosed,
                            tone: HTagTone.neutral,
                          ),
                        // Spec 010 (NGW-02): the situation of the salon and
                        // the second step, as the database says.
                        ...salonTags(l10n, establishment),
                      ],
                    ),
                    Text(
                      closed ? l10n.establishmentReadOnly : role,
                      style: HoreliaTextStyles.body.copyWith(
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
    );
  }
}

/// The tags of spec 010 beside a salon: draft, in review, suspended and
/// "Pede o segundo passo".
List<Widget> salonTags(AppLocalizations l10n, MyEstablishment salon) => [
  if (salon.status == EstablishmentStatus.draft)
    HTag(label: l10n.establishmentsTagDraft),
  if (salon.status == EstablishmentStatus.pendingReview)
    HTag(label: l10n.establishmentsTagReview, icon: HoreliaIcons.time),
  if (salon.status == EstablishmentStatus.suspended)
    HTag(
      label: l10n.establishmentsTagSuspended,
      tone: HTagTone.warning,
      icon: HoreliaIcons.warning,
    ),
  if (salon.secondStepNeeded)
    HTag(
      label: l10n.establishmentsTagSecondStep,
      tone: HTagTone.neutral,
      icon: HoreliaIcons.privacy,
    ),
];

class _InvitationRow extends StatelessWidget {
  const _InvitationRow({
    required this.invitation,
    required this.accepting,
    required this.enabled,
  });

  final PendingInvitation invitation;
  final bool accepting;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final zone = EstablishmentTimeZone.saoPaulo;
    final owner = invitation.role == MembershipRole.owner;
    final texts = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          invitation.establishmentName,
          style: HoreliaTextStyles.label.copyWith(color: colors.ink),
        ),
        if (owner)
          // Spec 010: the owner invitation of Horélia opens NGW-30.
          Text(
            l10n.establishmentsOwnerInvitation(
              formatInstantDay(l10n, invitation.expiresAt, zone),
            ),
            style: HoreliaTextStyles.body.copyWith(color: colors.ink),
          )
        else ...[
          Text(
            l10n.invitationMessage(
              roleLabel(l10n, invitation.role).toLowerCase(),
            ),
            style: HoreliaTextStyles.body.copyWith(color: colors.ink),
          ),
          Text(
            l10n.invitationValidUntil(
              formatInstantDay(l10n, invitation.expiresAt, zone),
            ),
            style: HoreliaTextStyles.caption.copyWith(color: colors.muted),
          ),
        ],
      ],
    );
    final accept = enabled
        ? () => context.read<EstablishmentsViewModel>().accept(invitation.id)
        : null;
    final button = owner
        ? HButton.primary(
            label: l10n.establishmentsOpenInvitation,
            size: HButtonSize.compact,
            onPressed: enabled
                ? () => InviteRoute(invitationId: invitation.id).go(context)
                : null,
          )
        : Semantics(
            label: l10n.invitationAcceptSemantic(invitation.establishmentName),
            excludeSemantics: true,
            button: true,
            enabled: enabled,
            onTap: accept,
            child: HButton.primary(
              label: l10n.invitationAccept,
              size: HButtonSize.compact,
              loading: accepting,
              onPressed: accept,
            ),
          );
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: HoreliaSpacing.s20,
        vertical: HoreliaSpacing.s14,
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final side = constraints.maxWidth >= 480;
          final head = Row(
            spacing: HoreliaSpacing.s14,
            children: [
              _Monogram(name: invitation.establishmentName),
              Expanded(child: texts),
              if (side) button,
            ],
          );
          if (side) return head;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: HoreliaSpacing.s12,
            children: [
              head,
              Align(alignment: AlignmentDirectional.centerEnd, child: button),
            ],
          );
        },
      ),
    );
  }
}

class _ListSkeleton extends StatelessWidget {
  const _ListSkeleton();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Semantics(
      label: l10n.loading,
      liveRegion: true,
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: HoreliaSpacing.s16,
        children: [
          const HSkeleton(width: 240, height: 32),
          const HSkeleton(width: 360),
          for (var i = 0; i < 3; i++)
            const HSkeleton(height: 72, borderRadius: HoreliaRadii.cardRadius),
        ],
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.onReload});

  final VoidCallback onReload;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    return HStateView(
      icon: HoreliaIcons.team,
      title: l10n.establishmentsEmptyTitle,
      message: l10n.establishmentsEmptyMessage,
      actionLabel: l10n.establishmentsEmptyAction,
      onAction: onReload,
      // Spec 010 (NGW-30-Entrada-estados): the beta is by invitation, with
      // the contact of Horélia and another e-mail.
      footer: Column(
        spacing: HoreliaSpacing.s8,
        children: [
          Text(
            l10n.establishmentsBetaMessage,
            textAlign: TextAlign.center,
            style: HoreliaTextStyles.body.copyWith(color: colors.muted),
          ),
          const ContactHorelia(),
          HButton.text(
            label: l10n.establishmentsOtherEmail,
            onPressed: () => unawaited(getIt<AuthRepository>().signOut()),
          ),
        ],
      ),
    );
  }
}

class _FailureState extends StatelessWidget {
  const _FailureState({required this.failure, required this.onRetry});

  final AppFailure failure;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final message = failureMessage(l10n, failure);
    return HStateView(
      icon: message.icon,
      title: message.title,
      message: message.message,
      actionLabel: l10n.retry,
      onAction: onRetry,
    );
  }
}
