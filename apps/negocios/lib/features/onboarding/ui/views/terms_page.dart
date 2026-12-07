import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/config.dart';
import 'package:horelia_negocios/app/di/injector.dart';
import 'package:horelia_negocios/app/l10n/failure_messages.dart';
import 'package:horelia_negocios/app/router/app_router.dart';
import 'package:horelia_negocios/features/access/domain/entities/salon_access.dart';
import 'package:horelia_negocios/features/onboarding/ui/view_models/terms_state.dart';
import 'package:horelia_negocios/features/onboarding/ui/view_models/terms_view_model.dart';
import 'package:horelia_negocios/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';
import 'package:url_launcher/url_launcher.dart';

/// NGW-32: the terms of the version in force, before the salon opens.
/// Accepted, she goes back to [from] (rule 16).
class TermsPage extends StatelessWidget {
  const TermsPage({required this.establishmentId, this.from, super.key});

  final String establishmentId;
  final String? from;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) {
      final viewModel = getIt<TermsViewModel>(param1: establishmentId);
      unawaited(viewModel.load());
      return viewModel;
    },
    child: _TermsScreen(establishmentId: establishmentId, from: from),
  );
}

class _TermsScreen extends StatefulWidget {
  const _TermsScreen({required this.establishmentId, required this.from});

  final String establishmentId;
  final String? from;

  @override
  State<_TermsScreen> createState() => _TermsScreenState();
}

class _TermsScreenState extends State<_TermsScreen> {
  bool _agreed = false;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    return BlocConsumer<TermsViewModel, TermsState>(
      listener: (context, state) {
        if (state is TermsDone) {
          final back = safeReturn(widget.from);
          if (back != null) {
            context.go(back);
          } else {
            SalonHomeRoute(establishmentId: widget.establishmentId).go(context);
          }
        }
        // A new version: she reads and agrees again.
        if (state case TermsReady(outdated: true)) {
          setState(() => _agreed = false);
        }
      },
      builder: (context, state) => PopScope(
        canPop: state is! TermsAccepting,
        child: Scaffold(
          backgroundColor: colors.offWhite,
          body: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(HoreliaSpacing.s20),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 600),
                  child: _body(context, state),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _body(BuildContext context, TermsState state) {
    final l10n = AppLocalizations.of(context);
    final viewModel = context.read<TermsViewModel>();
    return switch (state) {
      TermsLoading() || TermsDone() => Semantics(
        label: l10n.loading,
        liveRegion: true,
        excludeSemantics: true,
        child: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: HoreliaSpacing.s12,
          children: [
            HSkeleton(width: 160, height: 12),
            HSkeleton(width: 280, height: 28),
            HSkeleton(height: 64, borderRadius: HoreliaRadii.cardRadius),
            HSkeleton(height: 64, borderRadius: HoreliaRadii.cardRadius),
          ],
        ),
      ),
      TermsFailure(:final failure) => HStateView(
        icon: failureMessage(l10n, failure).icon,
        title: failureMessage(l10n, failure).title,
        message: failureMessage(l10n, failure).message,
        actionLabel: l10n.bannerRetry,
        onAction: () => unawaited(viewModel.load()),
      ),
      TermsReady(
        :final access,
        :final salonName,
        :final outdated,
        :final failure,
      ) =>
        _Terms(
          access: access,
          salonName: salonName,
          agreed: _agreed,
          outdated: outdated,
          failure: failure,
          onAgree: (value) => setState(() => _agreed = value),
          onAccept: _agreed ? () => unawaited(viewModel.accept()) : null,
        ),
      TermsAccepting(:final access, :final salonName) => _Terms(
        access: access,
        salonName: salonName,
        agreed: true,
        accepting: true,
      ),
    };
  }
}

class _Terms extends StatelessWidget {
  const _Terms({
    required this.access,
    required this.salonName,
    required this.agreed,
    this.outdated = false,
    this.accepting = false,
    this.failure,
    this.onAgree,
    this.onAccept,
  });

  final SalonAccess access;
  final String? salonName;
  final bool agreed;
  final bool outdated;
  final bool accepting;
  final AppFailure? failure;
  final ValueChanged<bool>? onAgree;
  final VoidCallback? onAccept;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final config = getIt.isRegistered<NegociosConfig>()
        ? getIt<NegociosConfig>()
        : const NegociosConfig();
    final owner = access.isOwner;
    final salon = salonName ?? '';
    final changed = access.changeSummary;
    final title = !owner
        ? l10n.termsTeamTitle
        : changed.isEmpty
        ? l10n.termsTitleFirst
        : l10n.termsTitleNew;
    final message = !owner
        ? l10n.termsTeamMessage
        : changed.isEmpty
        ? l10n.termsMessageOwner(salon)
        : l10n.termsMessageNew;
    final documents = [
      if (owner && config.establishmentTermsUrl != null)
        _Document(
          icon: HoreliaIcons.document,
          title: l10n.termsEstablishmentDoc,
          subtitle: access.termsVersion == null
              ? null
              : l10n.termsVersion(access.termsVersion!),
          url: config.establishmentTermsUrl!,
        ),
      if (!owner && config.termsUrl != null)
        _Document(
          icon: HoreliaIcons.document,
          title: l10n.termsTeamTerms,
          url: config.termsUrl!,
        ),
      if (config.privacyUrl != null)
        _Document(
          icon: HoreliaIcons.privacy,
          title: l10n.termsPrivacyDoc,
          subtitle: owner ? l10n.termsPrivacyHint : null,
          url: config.privacyUrl!,
        ),
    ];
    final failure = this.failure;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          (owner ? salon : l10n.termsTeamOverline).toUpperCase(),
          style: HoreliaTextStyles.overline.copyWith(color: colors.muted),
        ),
        const SizedBox(height: HoreliaSpacing.s4),
        Semantics(
          header: true,
          child: Text(
            title,
            style: HoreliaTextStyles.titleLg.copyWith(color: colors.plum),
          ),
        ),
        const SizedBox(height: HoreliaSpacing.s8),
        Text(
          message,
          style: HoreliaTextStyles.bodyLg.copyWith(color: colors.ink),
        ),
        if (outdated) ...[
          const SizedBox(height: HoreliaSpacing.s16),
          HAlert(
            tone: HAlertTone.warning,
            message: l10n.termsOutdated,
            announce: true,
          ),
        ],
        if (owner && changed.isNotEmpty) ...[
          const SizedBox(height: HoreliaSpacing.s16),
          HCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: HoreliaSpacing.s8,
              children: [
                Text(
                  l10n.termsChangedTitle,
                  style: HoreliaTextStyles.label.copyWith(color: colors.plum),
                ),
                for (final line in changed)
                  Text(
                    '• $line',
                    style: HoreliaTextStyles.body.copyWith(color: colors.ink),
                  ),
              ],
            ),
          ),
        ],
        if (documents.isNotEmpty) ...[
          const SizedBox(height: HoreliaSpacing.s16),
          HCard(
            padding: EdgeInsets.zero,
            child: Column(children: documents),
          ),
        ],
        const SizedBox(height: HoreliaSpacing.s16),
        MergeSemantics(
          child: InkWell(
            borderRadius: HoreliaRadii.fieldRadius,
            onTap: accepting || onAgree == null
                ? null
                : () => onAgree!(!agreed),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: HoreliaSizes.touchTarget,
              ),
              child: Row(
                spacing: HoreliaSpacing.s12,
                children: [
                  HCheckbox(
                    value: agreed,
                    onChanged: accepting ? null : onAgree,
                    semanticLabel: owner
                        ? l10n.termsOwnerCheck(salon)
                        : l10n.termsTeamCheck,
                  ),
                  Expanded(
                    child: Text(
                      owner ? l10n.termsOwnerCheck(salon) : l10n.termsTeamCheck,
                      style: HoreliaTextStyles.body.copyWith(color: colors.ink),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (failure != null) ...[
          const SizedBox(height: HoreliaSpacing.s12),
          HAlert(
            tone: HAlertTone.error,
            message: failure is NetworkFailure
                ? failureLine(l10n, failure)
                : l10n.termsFailed,
            announce: true,
          ),
        ],
        const SizedBox(height: HoreliaSpacing.s20),
        HButton.primary(
          label: accepting
              ? l10n.termsAccepting
              : owner
              ? l10n.termsAccept
              : l10n.termsContinue,
          loading: accepting,
          onPressed: accepting ? null : onAccept,
        ),
        const SizedBox(height: HoreliaSpacing.s12),
        Text(
          l10n.termsRecord,
          style: HoreliaTextStyles.caption.copyWith(color: colors.muted),
        ),
      ],
    );
  }
}

class _Document extends StatelessWidget {
  const _Document({
    required this.icon,
    required this.title,
    required this.url,
    this.subtitle,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final Uri url;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    return Semantics(
      link: true,
      label: l10n.termsOpensOutside(title),
      excludeSemantics: true,
      child: InkWell(
        onTap: () =>
            unawaited(launchUrl(url, mode: LaunchMode.externalApplication)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 64),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: HoreliaSpacing.s16,
              vertical: HoreliaSpacing.s12,
            ),
            child: Row(
              spacing: HoreliaSpacing.s12,
              children: [
                Icon(icon, color: colors.plum),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: HoreliaTextStyles.label.copyWith(
                          color: colors.ink,
                        ),
                      ),
                      if (subtitle != null)
                        Text(
                          subtitle!,
                          style: HoreliaTextStyles.caption.copyWith(
                            color: colors.muted,
                          ),
                        ),
                    ],
                  ),
                ),
                Icon(HoreliaIcons.external, color: colors.plum),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
