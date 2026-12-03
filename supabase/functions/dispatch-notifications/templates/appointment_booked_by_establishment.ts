// "Horário marcado pelo salão": the salon booked a time for a client with an
// account (spec 008, FR-026, FR-027; contracts/avisos.md). Services, the
// professional and the hour in the time zone of the salon; never the
// internal note of the team, who of the team booked it nor any other client.
// "Ver no app" opens the appointment (/appointments/<id>) only with the
// address of the client app links; the WhatsApp of the salon is a discreet
// link, never the main action.
import {
  clientAppLink,
  compose,
  formatWhen,
  placeAtStart,
  type RenderedEmail,
  services,
  type TemplateInput,
  whatsappLink,
  withWho,
} from "./common.ts";
import { bookedByEstablishment as texts, linkLabels, withoutLink } from "./salon_notice_texts.ts";

export function render({ payload, timezone, clienteAppUrl }: TemplateInput): RenderedEmail {
  const salon = placeAtStart(payload);
  const href = clientAppLink(clienteAppUrl, payload.appointment_id, (id) => `/appointments/${id}`);
  return compose(
    texts.subject(salon),
    [
      texts.sentence(
        salon,
        `${services(payload)}${withWho(payload)}`,
        formatWhen(payload.starts_at, timezone),
      ),
      href ? "" : withoutLink.appointment,
    ],
    [href ? { label: linkLabels.appointment, href } : undefined, whatsappLink(payload)],
  );
}
