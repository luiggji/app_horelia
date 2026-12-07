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
import {
  establishmentApproved,
  establishmentReturned,
  establishmentSubmitted,
  invitationLink,
  invitationSent,
  secondFactorReset,
  trialEnded,
  trialEnding,
} from "./access_notices.ts";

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
  invitation_sent: invitationSent,
  establishment_submitted: establishmentSubmitted,
  establishment_approved: establishmentApproved,
  establishment_returned: establishmentReturned,
  trial_ending: trialEnding,
  trial_ended: trialEnded,
  second_factor_reset: secondFactorReset,
};

/**
 * Kinds that are not sent without their link: the invitation is only its
 * button (spec 010, T051; NEGOCIOS_WEB_URL empty, the invitation does not go).
 */
export const requiresLink: Record<string, (input: TemplateInput) => boolean> = {
  invitation_sent: (input) => invitationLink(input) !== undefined,
};
