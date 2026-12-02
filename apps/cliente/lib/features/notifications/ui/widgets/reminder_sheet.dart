import 'package:flutter/material.dart';
import 'package:horelia_cliente/features/notifications/domain/entities/notification_channels.dart';
import 'package:horelia_cliente/features/notifications/domain/entities/notification_preferences.dart';
import 'package:horelia_cliente/features/notifications/ui/channels_text.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// The sheet of CLI-46: how long before an appointment its reminder comes,
/// one choice among four. The same sheet changes the reminder of one
/// appointment (from its details) and the one of the next appointments (from
/// the notification preferences); [message] says which.
class ReminderSheet extends StatelessWidget {
  const ReminderSheet({
    required this.message,
    required this.lead,
    required this.onChanged,
    required this.onSave,
    this.saving = false,
    this.notice,
    this.channels,
    this.onClose,
    super.key,
  });

  /// What the choice is for: "Vale para o horário de sexta, 13 de novembro,
  /// às 15:00."
  final String message;

  /// The choice on the screen.
  final ReminderLead lead;

  /// Receives another choice; null turns the choices off.
  final ValueChanged<ReminderLead>? onChanged;

  /// Called by "Salvar".
  final VoidCallback? onSave;

  /// Shows the ring in the button.
  final bool saving;

  /// A notice above the button, such as why saving did not work.
  final Widget? notice;

  /// The channels the reminder goes by (spec 005, R18); null keeps the words
  /// of spec 002.
  final NotificationChannels? channels;

  /// "Fechar" under the button, for a sheet opened by a link with no screen
  /// below (flow rule 15); null hides it. Off while saving (flow rule 13).
  final VoidCallback? onClose;

  /// The choices in the order of the screen, the longest notice first.
  static const List<ReminderLead> choices = [
    ReminderLead.hours24,
    ReminderLead.hours6,
    ReminderLead.hours2,
    ReminderLead.minutes30,
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    return HBottomSheet(
      title: l10n.reminderTitle,
      message: message,
      children: [
        const SizedBox(height: HoreliaSpacing.s12),
        HOptionGroup<ReminderLead>(
          semanticLabel: l10n.reminderTitle,
          value: lead,
          onChanged: onChanged,
          options: [
            for (final choice in choices)
              HOption(value: choice, label: l10n.reminderLead(choice.name)),
          ],
        ),
        const SizedBox(height: HoreliaSpacing.s12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: HoreliaSpacing.s8,
          children: [
            ExcludeSemantics(
              child: Icon(
                HoreliaIcons.notification,
                size: 18,
                color: colors.muted,
              ),
            ),
            Expanded(
              child: Text(switch (channels) {
                final on? => l10n.reminderChannelsOn(channelsPhrase(l10n, on)),
                null => l10n.reminderChannels,
              }, style: HoreliaTextStyles.body.copyWith(color: colors.muted)),
            ),
          ],
        ),
        if (notice case final notice?) ...[
          const SizedBox(height: HoreliaSpacing.s16),
          notice,
        ],
        const SizedBox(height: HoreliaSpacing.s20),
        HButton.primary(
          label: saving ? l10n.saving : l10n.save,
          loading: saving,
          onPressed: onSave,
        ),
        if (onClose case final onClose?)
          Center(
            child: HLink(label: l10n.close, onPressed: saving ? null : onClose),
          ),
      ],
    );
  }
}
