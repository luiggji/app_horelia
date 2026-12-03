// "Seu horário mudou": the salon moved the time of a client with an account
// (spec 008, FR-026, FR-027; contracts/avisos.md). The new hour, the
// professional and the old hour (old_starts_at, as in the reschedule of spec
// 005), all in the time zone of the salon; never the internal note, the
// reason nor who of the team moved it. "Ver no app" and the discreet
// WhatsApp of the salon as in the booking.
import {
  clientAppLink,
  compose,
  formatWhen,
  placeAtStart,
  type RenderedEmail,
  str,
  type TemplateInput,
  whatsappLink,
} from "./common.ts";
import {
  linkLabels,
  rescheduledByEstablishment as texts,
  withoutLink,
} from "./salon_notice_texts.ts";

export function render({ payload, timezone, clienteAppUrl }: TemplateInput): RenderedEmail {
  const salon = placeAtStart(payload);
  const href = clientAppLink(clienteAppUrl, payload.appointment_id, (id) => `/appointments/${id}`);
  const before = payload.old_starts_at === undefined || payload.old_starts_at === null
    ? ""
    : formatWhen(payload.old_starts_at, timezone);
  return compose(
    texts.subject(salon),
    [
      texts.sentence(
        salon,
        formatWhen(payload.starts_at, timezone),
        str(payload.professionals),
        before,
      ),
      href ? "" : withoutLink.appointment,
    ],
    [href ? { label: linkLabels.appointment, href } : undefined, whatsappLink(payload)],
  );
}
