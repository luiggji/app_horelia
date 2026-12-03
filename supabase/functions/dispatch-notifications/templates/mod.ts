// One template per kind of notice (data-model.md, "Avisos").
import type { RenderedEmail, TemplateInput } from "./common.ts";
import { render as appointmentConfirmed } from "./appointment_confirmed.ts";
import { render as appointmentReminder } from "./appointment_reminder.ts";
import { render as appointmentCancelledByEstablishment } from "./appointment_cancelled_by_establishment.ts";
import { render as waitlistOpening } from "./waitlist_opening.ts";
import { render as establishmentNewAppointment } from "./establishment_new_appointment.ts";
import { render as establishmentAppointmentCancelled } from "./establishment_appointment_cancelled.ts";
import { render as establishmentAppointmentRescheduled } from "./establishment_appointment_rescheduled.ts";
import { render as establishmentUnclosedSummary } from "./establishment_unclosed_summary.ts";
import { render as reviewInvitation } from "./review_invitation.ts";
import { render as appointmentBookedByEstablishment } from "./appointment_booked_by_establishment.ts";
import { render as appointmentRescheduledByEstablishment } from "./appointment_rescheduled_by_establishment.ts";
import { render as clientMergeRequest } from "./client_merge_request.ts";

export type { RenderedEmail, TemplateInput };

export const templates: Record<string, (input: TemplateInput) => RenderedEmail> = {
  appointment_confirmed: appointmentConfirmed,
  appointment_reminder: appointmentReminder,
  appointment_cancelled_by_establishment: appointmentCancelledByEstablishment,
  waitlist_opening: waitlistOpening,
  establishment_new_appointment: establishmentNewAppointment,
  establishment_appointment_cancelled: establishmentAppointmentCancelled,
  establishment_appointment_rescheduled: establishmentAppointmentRescheduled,
  establishment_unclosed_summary: establishmentUnclosedSummary,
  review_invitation: reviewInvitation,
  appointment_booked_by_establishment: appointmentBookedByEstablishment,
  appointment_rescheduled_by_establishment: appointmentRescheduledByEstablishment,
  client_merge_request: clientMergeRequest,
};
