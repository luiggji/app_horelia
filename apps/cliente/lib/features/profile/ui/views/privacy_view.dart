import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/app/router/app_router.dart';
import 'package:horelia_cliente/app/widgets/failure_view.dart';
import 'package:horelia_cliente/app/widgets/legal_pages.dart';
import 'package:horelia_cliente/features/profile/ui/view_models/privacy_state.dart';
import 'package:horelia_cliente/features/profile/ui/view_models/privacy_view_model.dart';
import 'package:horelia_cliente/features/profile/ui/views/profile_topic_view.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// Privacidade (CLI-63): what Horélia keeps, the permissions of the phone,
/// her data and, at the end, deleting the account.
class PrivacyView extends StatelessWidget {
  const PrivacyView({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) {
      final viewModel = getIt<PrivacyViewModel>();
      unawaited(viewModel.load());
      return viewModel;
    },
    child: const PrivacyContent(),
  );
}

class PrivacyContent extends StatelessWidget {
  const PrivacyContent({super.key});

  void _openTopic(BuildContext context, ProfileTopic topic) =>
      unawaited(ProfileTopicRoute(topic: topic).push<void>(context));

  /// The Terms and the Policy open in the browser inside the app, or "Em
  /// breve" without an address (spec 003, R20).
  Future<void> _openLegal(BuildContext context, LegalPage page) async {
    final opened = await openLegalPage(context, page);
    if (!opened && context.mounted) {
      HToast.show(
        context,
        message: AppLocalizations.of(context).legalOpenFailed,
      );
    }
  }

  Future<void> _openMarketing(BuildContext context) async {
    final viewModel = context.read<PrivacyViewModel>();
    await const NotificationPreferencesRoute().push<void>(context);
    // She may have turned news and offers on or off there.
    await viewModel.load();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    Widget section(String label) => Padding(
      padding: const EdgeInsets.fromLTRB(
        HoreliaSpacing.s4,
        HoreliaSpacing.s20,
        HoreliaSpacing.s4,
        HoreliaSpacing.s8,
      ),
      child: HGroupLabel(label: label),
    );

    final viewModel = context.read<PrivacyViewModel>();
    return BlocConsumer<PrivacyViewModel, PrivacyState>(
      listenWhen: (before, now) => before.copy != now.copy,
      listener: (context, state) {
        switch (state.copy) {
          case DataCopyStatus.requested:
            HToast.show(context, message: l10n.dataCopyRequested);
            viewModel.copyAnswerShown();
          case DataCopyStatus.failed:
            HToast.show(context, message: l10n.errorGenericTitle);
            viewModel.copyAnswerShown();
          case DataCopyStatus.idle || DataCopyStatus.requesting:
        }
      },
      // A guest opening Privacidade by a link is invited to sign in
      // (FR-002); back signed in, the screen reads again.
      buildWhen: (before, now) =>
          (before is PrivacyFailure &&
              before.failure is UnauthenticatedFailure) !=
          (now is PrivacyFailure && now.failure is UnauthenticatedFailure),
      builder: (context, state) => Scaffold(
        appBar: HTopBar.inner(
          title: l10n.profilePrivacy,
          onBack: () => context.canPop()
              ? context.pop()
              : const ProfileRoute().go(context),
        ),
        body: state is PrivacyFailure && state.failure is UnauthenticatedFailure
            ? AccountOnlyView(onReturn: () => unawaited(viewModel.load()))
            : ListView(
                // The last row stays clear of the gesture area of the phone.
                padding: EdgeInsets.fromLTRB(
                  HoreliaSpacing.listMargin,
                  HoreliaSpacing.s4,
                  HoreliaSpacing.listMargin,
                  HoreliaSpacing.s24 + MediaQuery.paddingOf(context).bottom,
                ),
                children: [
                  HAlert(
                    icon: HoreliaIcons.privacy,
                    message: l10n.privacyNotice,
                    closing: l10n.privacyNoticeStrong,
                  ),
                  section(l10n.privacySectionDevice),
                  HListGroup(
                    children: [
                      HSettingsRow(
                        title: l10n.privacyLocationTitle,
                        subtitle: l10n.privacyLocationMessage,
                        onPressed: () => _openTopic(
                          context,
                          ProfileTopic.locationPermission,
                        ),
                      ),
                      HSettingsRow(
                        title: l10n.privacyPhotosTitle,
                        subtitle: l10n.privacyPhotosMessage,
                        onPressed: () =>
                            _openTopic(context, ProfileTopic.photosPermission),
                      ),
                    ],
                  ),
                  section(l10n.privacySectionData),
                  HListGroup(
                    children: [
                      BlocBuilder<PrivacyViewModel, PrivacyState>(
                        builder: (context, state) => HSettingsRow(
                          title: l10n.preferencesMarketingTitle,
                          subtitle: l10n.privacyMarketing(switch (state) {
                            PrivacySuccess(marketingEnabled: true) => 'on',
                            PrivacySuccess() => 'off',
                            _ => 'unknown',
                          }),
                          onPressed: () => unawaited(_openMarketing(context)),
                        ),
                      ),
                      BlocSelector<PrivacyViewModel, PrivacyState, bool>(
                        selector: (state) =>
                            state.copy == DataCopyStatus.requesting,
                        builder: (context, requesting) => HSettingsRow(
                          title: l10n.privacyExportTitle,
                          subtitle: l10n.privacyExportMessage,
                          onPressed: requesting
                              ? null
                              : () => unawaited(viewModel.requestDataCopy()),
                        ),
                      ),
                      HSettingsRow(
                        title: l10n.legalPrivacy,
                        onPressed: () => _openLegal(context, LegalPage.privacy),
                      ),
                      HSettingsRow(
                        title: l10n.legalTerms,
                        onPressed: () => _openLegal(context, LegalPage.terms),
                      ),
                    ],
                  ),
                  section(l10n.privacySectionAccount),
                  HListGroup(
                    children: [
                      HSettingsRow(
                        title: l10n.deleteAccountAction,
                        subtitle: l10n.privacyDeleteMessage,
                        danger: true,
                        onPressed: () => unawaited(
                          const DeleteAccountRoute().push<void>(context),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
      ),
    );
  }
}
