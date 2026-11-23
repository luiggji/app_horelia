import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:horelia_cliente/app/router/app_router.dart';
import 'package:horelia_cliente/features/notifications/domain/entities/notification_preferences.dart';
import 'package:horelia_cliente/features/notifications/ui/widgets/reminder_sheet.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations.dart';

/// "Antecedência do lembrete" of the notification preferences (CLI-62), in
/// the sheet of CLI-46: the reminder of the next appointments. It only
/// picks: "Salvar" closes the sheet with the choice, and the preferences
/// screen saves it with the rest. Opened by a link, with no screen below,
/// "Salvar" goes to the preferences, where the choice is made again.
class ReminderLeadView extends StatefulWidget {
  const ReminderLeadView({required this.initial, super.key});

  /// The choice she has today.
  final ReminderLead initial;

  @override
  State<ReminderLeadView> createState() => _ReminderLeadViewState();
}

class _ReminderLeadViewState extends State<ReminderLeadView> {
  late ReminderLead _lead = widget.initial;

  @override
  Widget build(BuildContext context) => ReminderSheet(
    message: AppLocalizations.of(context).reminderForNext,
    lead: _lead,
    onChanged: (lead) => setState(() => _lead = lead),
    onSave: () => context.canPop()
        ? context.pop(_lead)
        : const NotificationPreferencesRoute().go(context),
  );
}
