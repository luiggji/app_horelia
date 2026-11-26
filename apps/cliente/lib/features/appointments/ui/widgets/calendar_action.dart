import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_cliente/app/l10n/formatters.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/appointment.dart';
import 'package:horelia_cliente/features/appointments/ui/view_models/appointment_detail_state.dart';
import 'package:horelia_cliente/features/appointments/ui/view_models/appointment_detail_view_model.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// "Pôr no calendário do celular" (spec 005, FR-071): the new-event screen
/// of the phone, with the services and the place as the title. When the
/// phone cannot open it, a quick notice says so.
void addAppointmentToCalendar(BuildContext context, Appointment appointment) {
  final l10n = AppLocalizations.of(context);
  final title = l10n.calendarEventTitle(
    formatList(appointment.serviceNames, l10n.listAnd),
    appointment.place.name,
  );
  unawaited(
    context.read<AppointmentDetailViewModel>().addToCalendar(title).then((
      outcome,
    ) {
      if (outcome == CalendarAdd.unavailable && context.mounted) {
        HToast.show(context, message: l10n.calendarUnavailable);
      }
    }),
  );
}
