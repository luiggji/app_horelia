import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_cliente/features/permissions/ui/view_models/permission_state.dart';
import 'package:horelia_cliente/features/permissions/ui/view_models/permission_view_model.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// The notifications permission of CLI-06 as a card, for a screen that
/// offers it once (CLI-35, after the booking of a new account, which skipped
/// the permission screens): the same illustration and words, "Ativar
/// notificações" and "Agora não". It shows only while the
/// [PermissionViewModel] above it waits for an answer.
class NotificationsAsk extends StatelessWidget {
  const NotificationsAsk({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    return BlocBuilder<PermissionViewModel, PermissionState>(
      builder: (context, state) {
        if (state is! PermissionInitial && state is! PermissionLoading) {
          return const SizedBox.shrink();
        }
        final viewModel = context.read<PermissionViewModel>();
        final loading = state is PermissionLoading;
        return Padding(
          padding: const EdgeInsets.only(top: HoreliaSpacing.s20),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: HoreliaRadii.cardLgRadius,
              boxShadow: HoreliaShadows.soft,
            ),
            child: Padding(
              padding: const EdgeInsets.all(HoreliaSpacing.s16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  HNotificationsIllustration(
                    appName: l10n.appTitle,
                    front: HNotificationSample(
                      title: l10n.notificationsSampleReminderTitle,
                      body: l10n.notificationsSampleReminderBody,
                      time: l10n.notificationsSampleReminderTime,
                    ),
                    back: HNotificationSample(
                      title: l10n.notificationsSampleSlotTitle,
                      body: l10n.notificationsSampleSlotBody,
                      time: l10n.notificationsSampleSlotTime,
                    ),
                    semanticLabel: l10n.notificationsIllustration,
                  ),
                  const SizedBox(height: HoreliaSpacing.s16),
                  Semantics(
                    header: true,
                    child: Text(
                      l10n.notificationsTitle,
                      style: HoreliaTextStyles.titleMd.copyWith(
                        color: colors.plum,
                      ),
                    ),
                  ),
                  const SizedBox(height: HoreliaSpacing.s8),
                  Text(
                    l10n.notificationsBody,
                    style: HoreliaTextStyles.body.copyWith(color: colors.ink),
                  ),
                  const SizedBox(height: HoreliaSpacing.s16),
                  HButton.primary(
                    label: l10n.notificationsAllow,
                    loading: loading,
                    onPressed: loading ? null : viewModel.allow,
                  ),
                  Center(
                    child: HButton.text(
                      label: l10n.notNow,
                      onPressed: loading ? null : viewModel.skip,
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
