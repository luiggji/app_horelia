import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_cliente/app/app_info.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/app/l10n/failure_messages.dart';
import 'package:horelia_cliente/app/router/app_router.dart';
import 'package:horelia_cliente/app/widgets/ref_image.dart';
import 'package:horelia_cliente/app/widgets/rows_skeleton.dart';
import 'package:horelia_cliente/features/profile/domain/entities/account.dart';
import 'package:horelia_cliente/features/profile/ui/view_models/profile_state.dart';
import 'package:horelia_cliente/features/profile/ui/view_models/profile_view_model.dart';
import 'package:horelia_cliente/features/profile/ui/views/profile_topic_view.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// Perfil (CLI-60): the account and its settings, or the invitation to sign
/// in for a guest.
class ProfileView extends StatelessWidget {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) {
      final viewModel = getIt<ProfileViewModel>();
      unawaited(viewModel.load());
      return viewModel;
    },
    child: const ProfileContent(),
  );
}

class ProfileContent extends StatelessWidget {
  const ProfileContent({this.version = AppInfo.version, super.key});

  /// The version of the app, shown in "Sobre a Horélia".
  final String version;

  void _openTopic(BuildContext context, ProfileTopic topic) =>
      unawaited(ProfileTopicRoute(topic: topic).push<void>(context));

  Future<void> _openAccount(BuildContext context) async {
    final viewModel = context.read<ProfileViewModel>();
    await const AccountRoute().push<void>(context);
    // The name or the photo may have changed there.
    await viewModel.refresh();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocConsumer<ProfileViewModel, ProfileState>(
      listener: (context, state) {
        if (state is ProfileSignedOut) {
          const SignInRoute().go(context);
        } else if (state case ProfileSuccess(signOutFailure: _?)) {
          HToast.show(context, message: l10n.profileSignOutFailed);
        }
      },
      builder: (context, state) => HGlowBackground(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            HTopBar.tab(title: l10n.tabProfile),
            Expanded(
              child: switch (state) {
                ProfileInitial() || ProfileLoading() || ProfileSignedOut() =>
                  RowsSkeleton(label: l10n.loading, groups: const [1, 3, 3]),
                ProfileSuccess(:final account, :final signingOut) => _account(
                  context,
                  l10n,
                  account,
                  signingOut: signingOut,
                ),
                ProfileGuest() => _guest(context, l10n),
                ProfileFailure(:final failure) => () {
                  final message = failureMessage(l10n, failure);
                  return Center(
                    child: SingleChildScrollView(
                      child: HStateView(
                        icon: message.icon,
                        title: message.title,
                        message: message.message,
                        actionLabel: l10n.tryAgain,
                        onAction: context.read<ProfileViewModel>().load,
                      ),
                    ),
                  );
                }(),
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _account(
    BuildContext context,
    AppLocalizations l10n,
    Account account, {
    required bool signingOut,
  }) {
    final photo = account.photoRef;
    return ListView(
      padding: _padding,
      children: [
        HProfileCard(
          image: photo == null ? null : imageFromRef(photo),
          name: account.name.value,
          detail: account.email,
          semanticLabel: l10n.profileOpenAccount(account.name.value),
          onPressed: () => unawaited(_openAccount(context)),
        ),
        const SizedBox(height: HoreliaSpacing.s16),
        HListGroup(
          children: [
            HSettingsRow(
              icon: HoreliaIcons.profile,
              title: l10n.profileMyData,
              onPressed: () => unawaited(_openAccount(context)),
            ),
            HSettingsRow(
              icon: HoreliaIcons.notification,
              title: l10n.notificationsLabel,
              onPressed: () => unawaited(
                const NotificationPreferencesRoute().push<void>(context),
              ),
            ),
            HSettingsRow(
              icon: HoreliaIcons.locked,
              title: l10n.profilePrivacy,
              onPressed: () =>
                  unawaited(const PrivacyRoute().push<void>(context)),
            ),
          ],
        ),
        const SizedBox(height: HoreliaSpacing.s12),
        ..._about(context, l10n),
        const SizedBox(height: HoreliaSpacing.s4),
        Center(
          child: _SignOutLink(
            label: signingOut ? l10n.profileSigningOut : l10n.profileSignOut,
            onPressed: signingOut
                ? null
                : () => unawaited(context.read<ProfileViewModel>().signOut()),
          ),
        ),
      ],
    );
  }

  Widget _guest(BuildContext context, AppLocalizations l10n) {
    final colors = HoreliaColors.of(context);
    return ListView(
      padding: _padding,
      children: [
        HCard(
          padding: const EdgeInsets.fromLTRB(
            HoreliaSpacing.s20,
            HoreliaSpacing.s24,
            HoreliaSpacing.s20,
            HoreliaSpacing.s20,
          ),
          child: Column(
            children: [
              const HIconBadge(icon: HoreliaIcons.profile, size: 64),
              const SizedBox(height: HoreliaSpacing.s12),
              Semantics(
                header: true,
                child: Text(
                  l10n.profileGuestTitle,
                  textAlign: TextAlign.center,
                  style: HoreliaTextStyles.titleMd.copyWith(color: colors.plum),
                ),
              ),
              const SizedBox(height: HoreliaSpacing.s8),
              Text(
                l10n.profileGuestMessage,
                textAlign: TextAlign.center,
                style: HoreliaTextStyles.bodyLg.copyWith(color: colors.ink),
              ),
              const SizedBox(height: HoreliaSpacing.s20),
              HButton.primary(
                label: l10n.signInOrCreate,
                onPressed: () =>
                    unawaited(const SignInRoute().push<void>(context)),
              ),
            ],
          ),
        ),
        const SizedBox(height: HoreliaSpacing.s16),
        ..._about(context, l10n),
      ],
    );
  }

  /// Help, the legal pages, the version and the invitation to Horélia
  /// Negócios: the same for an account and for a guest.
  List<Widget> _about(BuildContext context, AppLocalizations l10n) => [
    HListGroup(
      children: [
        HSettingsRow(
          icon: HoreliaIcons.help,
          title: l10n.profileHelp,
          onPressed: () => _openTopic(context, ProfileTopic.help),
        ),
        HSettingsRow(
          icon: HoreliaIcons.document,
          title: l10n.profileTerms,
          onPressed: () => _openTopic(context, ProfileTopic.legal),
        ),
        HSettingsRow(
          icon: HoreliaIcons.info,
          title: l10n.profileAbout,
          trailingText: l10n.profileVersion(version),
        ),
      ],
    ),
    const SizedBox(height: HoreliaSpacing.s12),
    HPromoCard(
      title: l10n.profileBusinessTitle,
      message: l10n.profileBusinessMessage,
      onPressed: () => _openTopic(context, ProfileTopic.business),
    ),
  ];
}

const EdgeInsets _padding = EdgeInsets.fromLTRB(
  HoreliaSpacing.listMargin,
  HoreliaSpacing.s8,
  HoreliaSpacing.listMargin,
  HoreliaSpacing.s24,
);

/// "Sair da conta": a quiet link in plum at the end of the profile, with
/// the 48 touch height.
class _SignOutLink extends StatelessWidget {
  const _SignOutLink({required this.label, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    return HPressable(
      onPressed: onPressed,
      semanticLabel: label,
      builder: (context, states) {
        final color = onPressed == null
            ? colors.muted
            : states.contains(WidgetState.pressed)
            ? colors.ink
            : colors.plum;
        return ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: HoreliaSizes.touchTarget,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: HoreliaSpacing.s8,
            children: [
              Icon(
                HoreliaIcons.signOut,
                size: HoreliaSizes.iconMd,
                color: color,
              ),
              Flexible(
                child: Text(
                  label,
                  style: HoreliaTextStyles.body.copyWith(
                    color: color,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
