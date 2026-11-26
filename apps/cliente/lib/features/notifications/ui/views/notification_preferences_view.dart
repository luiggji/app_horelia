import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/app/router/app_router.dart';
import 'package:horelia_cliente/app/widgets/failure_view.dart';
import 'package:horelia_cliente/app/widgets/rows_skeleton.dart';
import 'package:horelia_cliente/features/notifications/domain/entities/notification_channels.dart';
import 'package:horelia_cliente/features/notifications/domain/entities/notification_preferences.dart';
import 'package:horelia_cliente/features/notifications/ui/channels_text.dart';
import 'package:horelia_cliente/features/notifications/ui/view_models/notification_preferences_state.dart';
import 'package:horelia_cliente/features/notifications/ui/view_models/notification_preferences_view_model.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// Preferências de notificação (CLI-62): what the client wants to receive
/// and by which channel. Each switch saves on its own.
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
        return Scaffold(
          appBar: HTopBar.inner(
            title: l10n.notificationsLabel,
            onBack: () => context.canPop()
                ? context.pop()
                : const ProfileRoute().go(context),
          ),
          body: switch (state) {
            NotificationPreferencesInitial() ||
            NotificationPreferencesLoading() => RowsSkeleton(
              label: l10n.loading,
            ),
            NotificationPreferencesSuccess(
              :final preferences,
              :final saveFailure,
              :final channels,
            ) =>
              _preferences(
                context,
                l10n,
                preferences,
                viewModel,
                failed: saveFailure != null,
                channels: channels,
              ),
            NotificationPreferencesFailure(:final failure) => FailureView(
              failure: failure,
              onRetry: viewModel.load,
            ),
          },
        );
      },
    );
  }

  Widget _preferences(
    BuildContext context,
    AppLocalizations l10n,
    NotificationPreferences preferences,
    NotificationPreferencesViewModel viewModel, {
    required bool failed,
    NotificationChannels? channels,
  }) {
    final colors = HoreliaColors.of(context);
    void change(NotificationPreferences next) =>
        unawaited(viewModel.change(next));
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
        if (failed)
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
              onPressed: () async {
                final lead = await ReminderLeadRoute(
                  $extra: (lead: preferences.reminderLead, channels: channels),
                ).push<ReminderLead>(context);
                if (lead != null && lead != preferences.reminderLead) {
                  change(preferences.copyWith(reminderLead: lead));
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
              onChanged: (value) =>
                  change(preferences.copyWith(waitlist: value)),
            ),
            HSettingsRow.toggle(
              title: l10n.preferencesCareTitle,
              subtitle: l10n.preferencesCareMessage,
              value: preferences.careReminders,
              onChanged: (value) =>
                  change(preferences.copyWith(careReminders: value)),
            ),
            HSettingsRow.toggle(
              title: l10n.preferencesMarketingTitle,
              subtitle: l10n.preferencesMarketingMessage,
              value: preferences.marketing,
              onChanged: (value) =>
                  change(preferences.copyWith(marketing: value)),
            ),
          ],
        ),
        section(l10n.preferencesSectionChannels),
        if (channels case final on?)
          // With the real agenda the channels are not chosen yet (P8): one
          // sentence, whole on any text size, says the ones that are on.
          HListGroup(
            children: [
              Padding(
                padding: const EdgeInsets.all(HoreliaSpacing.s16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: HoreliaSpacing.s12,
                  children: [
                    Padding(
                      padding: EdgeInsets.only(
                        top: HoreliaSpacing.onFirstLine(
                          HoreliaSizes.iconSm,
                          HoreliaTextStyles.body,
                        ),
                      ),
                      child: ExcludeSemantics(
                        child: Icon(
                          HoreliaIcons.notification,
                          size: HoreliaSizes.iconSm,
                          color: colors.muted,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        l10n.preferencesChannelsOn(channelsPhrase(l10n, on)),
                        style: HoreliaTextStyles.body.copyWith(
                          color: colors.ink,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          )
        else
          HListGroup(
            children: [
              HSettingsRow.toggle(
                title: l10n.channelPush,
                value: preferences.push,
                onChanged: (value) => change(preferences.copyWith(push: value)),
              ),
              HSettingsRow.toggle(
                title: l10n.channelWhatsapp,
                value: preferences.whatsapp,
                onChanged: (value) =>
                    change(preferences.copyWith(whatsapp: value)),
              ),
              HSettingsRow.toggle(
                title: l10n.emailLabel,
                value: preferences.email,
                onChanged: (value) =>
                    change(preferences.copyWith(email: value)),
              ),
            ],
          ),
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
