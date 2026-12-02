import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/app/router/app_router.dart';
import 'package:horelia_cliente/app/widgets/failure_view.dart';
import 'package:horelia_cliente/app/widgets/rows_skeleton.dart';
import 'package:horelia_cliente/features/notifications/domain/entities/notification_preferences.dart';
import 'package:horelia_cliente/features/notifications/ui/view_models/notification_preferences_state.dart';
import 'package:horelia_cliente/features/notifications/ui/view_models/notification_preferences_view_model.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// Preferências de notificação (CLI-62, spec 006): what the client wants to
/// receive and by which channel. Each switch saves on its own; the channels
/// show only when Horélia turned them on (FR-030).
class NotificationPreferencesView extends StatelessWidget {
  const NotificationPreferencesView({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) {
      final viewModel = getIt<NotificationPreferencesViewModel>();
      unawaited(viewModel.load());
      return viewModel;
    },
    child: const NotificationPreferencesContent(),
  );
}

class NotificationPreferencesContent extends StatelessWidget {
  const NotificationPreferencesContent({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<
      NotificationPreferencesViewModel,
      NotificationPreferencesState
    >(
      builder: (context, state) {
        final viewModel = context.read<NotificationPreferencesViewModel>();
        final saving = state.isSaving;
        // While a switch saves, the screen stays (flow rule 13).
        return PopScope(
          canPop: !saving,
          child: Scaffold(
            appBar: HTopBar.inner(
              title: l10n.notificationsLabel,
              onBack: saving
                  ? null
                  : () => context.canPop()
                        ? context.pop()
                        : const ProfileRoute().go(context),
            ),
            body: switch (state) {
              NotificationPreferencesInitial() ||
              NotificationPreferencesLoading() => RowsSkeleton(
                label: l10n.loading,
              ),
              final NotificationPreferencesSuccess success => _preferences(
                context,
                l10n,
                success,
                viewModel,
              ),
              NotificationPreferencesFailure(:final failure) => FailureView(
                failure: failure,
                onRetry: viewModel.load,
              ),
            },
          ),
        );
      },
    );
  }

  Widget _preferences(
    BuildContext context,
    AppLocalizations l10n,
    NotificationPreferencesSuccess state,
    NotificationPreferencesViewModel viewModel,
  ) {
    final colors = HoreliaColors.of(context);
    final preferences = state.preferences;
    ValueChanged<bool>? toggle(PreferenceKey key) => state.saving.contains(key)
        ? null
        : (value) => unawaited(viewModel.toggle(key, value: value));
    Widget section(String label, {bool first = false}) => Padding(
      padding: EdgeInsets.fromLTRB(
        HoreliaSpacing.s4,
        // Between sections, a step of the scale.
        first ? HoreliaSpacing.s4 : HoreliaSpacing.s20,
        HoreliaSpacing.s4,
        HoreliaSpacing.s8,
      ),
      child: HGroupLabel(label: label),
    );

    return ListView(
      // The last row stays clear of the gesture area of the phone.
      padding: EdgeInsets.fromLTRB(
        HoreliaSpacing.listMargin,
        0,
        HoreliaSpacing.listMargin,
        HoreliaSpacing.s24 + MediaQuery.paddingOf(context).bottom,
      ),
      children: [
        if (state.saveFailure != null)
          Padding(
            padding: const EdgeInsets.only(
              top: HoreliaSpacing.s4,
              bottom: HoreliaSpacing.s4,
            ),
            child: HAlert(
              tone: HAlertTone.error,
              lead: l10n.preferencesSaveFailedLead,
              message: l10n.preferencesSaveFailedMessage,
              announce: true,
            ),
          ),
        section(l10n.preferencesSectionAppointments, first: true),
        HListGroup(
          children: [
            HSettingsRow(
              title: l10n.preferencesAlwaysOnTitle,
              subtitle: l10n.preferencesAlwaysOnMessage,
              locked: true,
            ),
            // The sheet that changes it is the one of the reminder of an
            // appointment (CLI-46); it closes with the choice, saved here
            // with the rest.
            HSettingsRow(
              title: l10n.preferencesReminderLeadTitle,
              subtitle: l10n.reminderLead(preferences.reminderLead.name),
              onPressed: state.savingLead
                  ? null
                  : () async {
                      final lead = await ReminderLeadRoute(
                        $extra: (
                          lead: preferences.reminderLead,
                          channels: state.activeChannels,
                        ),
                      ).push<ReminderLead>(context);
                      if (lead != null) {
                        unawaited(viewModel.changeReminderLead(lead));
                      }
                    },
            ),
          ],
        ),
        section(l10n.preferencesSectionMore),
        HListGroup(
          children: [
            HSettingsRow.toggle(
              title: l10n.preferencesWaitlistTitle,
              subtitle: l10n.preferencesWaitlistMessage,
              value: preferences.waitlist,
              onChanged: toggle(PreferenceKey.waitlist),
            ),
            HSettingsRow.toggle(
              title: l10n.notificationPrefReviewInvitation,
              subtitle: l10n.notificationPrefReviewInvitationMessage,
              value: preferences.reviewInvitation,
              onChanged: toggle(PreferenceKey.reviewInvitation),
            ),
          ],
        ),
        if (state.showsPush || state.showsEmail) ...[
          section(l10n.preferencesSectionChannels),
          HListGroup(
            children: [
              if (state.showsPush)
                HSettingsRow.toggle(
                  title: l10n.channelPush,
                  // Off on the phone, it shows off and waits for the
                  // settings (FR-016).
                  value: preferences.push && !state.offOnDevice,
                  onChanged: state.offOnDevice
                      ? null
                      : toggle(PreferenceKey.push),
                ),
              if (state.showsEmail)
                HSettingsRow.toggle(
                  title: l10n.emailLabel,
                  value: preferences.email,
                  onChanged: toggle(PreferenceKey.email),
                ),
            ],
          ),
          if (state.showsPush && state.offOnDevice)
            Padding(
              padding: const EdgeInsets.only(top: HoreliaSpacing.s8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  HAlert(
                    tone: HAlertTone.warning,
                    message: l10n.preferencesPushOffDevice,
                  ),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: HButton.text(
                      label: l10n.preferencesOpenSettings,
                      onPressed: () => unawaited(viewModel.openSettings()),
                    ),
                  ),
                  if (state.settingsFailed)
                    HAlert(
                      tone: HAlertTone.error,
                      message: l10n.preferencesOpenSettingsFailed,
                      announce: true,
                    ),
                ],
              ),
            ),
        ],
        Padding(
          padding: const EdgeInsets.fromLTRB(
            HoreliaSpacing.s4,
            HoreliaSpacing.s14,
            HoreliaSpacing.s4,
            0,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: HoreliaSpacing.s8,
            children: [
              // 18 icon on the 20 line of the text.
              Padding(
                padding: EdgeInsets.only(
                  top: HoreliaSpacing.onFirstLine(18, HoreliaTextStyles.body),
                ),
                child: ExcludeSemantics(
                  child: Icon(
                    HoreliaIcons.quietHours,
                    size: 18,
                    color: colors.muted,
                  ),
                ),
              ),
              Expanded(
                child: Text(
                  l10n.preferencesQuietHours,
                  style: HoreliaTextStyles.body.copyWith(color: colors.muted),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
