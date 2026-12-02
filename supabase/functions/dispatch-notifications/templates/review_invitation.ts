// "Como foi?": the invitation to review a finished appointment (spec 007,
// FR-036; contracts/avisos.md). It reads only the salon, the services and
// the deadline: never a professional, a note or data of another person. The
// "Avaliar" link opens the review screen of the app (/appointments/<id>/review)
// only when the address of the client app links is configured; until then
// the e-mail says where to find it in the app (spec 005, research R17).
import { compose, place, type RenderedEmail, type TemplateInput } from "./common.ts";

const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

/**
 * The sentence of the notice, as private.notification_text writes it: neutral
 * to the gender of the service and with no preposition before the name of the
 * salon (owner, 01/12/2026). One service names it in lower case; more than
 * one, or none, says "o seu atendimento".
 */
function sentence(payload: Record<string, unknown>): string {
  const list = Array.isArray(payload.services)
    ? payload.services.filter((s): s is string => typeof s === "string" && s.trim() !== "")
    : [];
  const what = list.length === 1
    ? `o seu atendimento de ${list[0].trim().toLowerCase()}`
    : "o seu atendimento";
  return `${place(payload)}: como foi ${what}? Conte em poucos toques.`;
}

/**
 * The last day to review, "1 de janeiro", in the time zone of the salon, or ""
 * for an invalid date. review_deadline is the start of the first day out of
 * the window (private.review_deadline, exclusive), so the last day is the one
 * of the instant just before it.
 */
function lastDay(iso: unknown, timezone: string): string {
  const date = new Date(String(iso));
  if (iso === undefined || iso === null || Number.isNaN(date.getTime())) {
    return "";
  }
  return new Intl.DateTimeFormat("pt-BR", { timeZone: timezone, day: "numeric", month: "long" })
    .format(new Date(date.getTime() - 1));
}

/** The review screen in the app, or undefined without a safe address. */
function reviewLink(
  payload: Record<string, unknown>,
  clienteAppUrl: string | undefined,
): string | undefined {
  const id = payload.appointment_id;
  if (!clienteAppUrl || typeof id !== "string" || !UUID.test(id)) {
    return undefined;
  }
  let base: URL;
  try {
    base = new URL(clienteAppUrl);
  } catch {
    return undefined;
  }
  if (base.protocol !== "https:") {
    return undefined;
  }
  return `${base.origin}${
    base.pathname.replace(/\/+$/, "")
  }/appointments/${id.toLowerCase()}/review`;
}

export function render({ payload, timezone, clienteAppUrl }: TemplateInput): RenderedEmail {
  const until = lastDay(payload.review_deadline, timezone);
  const link = reviewLink(payload, clienteAppUrl);
  return compose("Como foi?", [
    sentence(payload),
    until ? `Você pode avaliar até ${until}.` : "",
    link ? "" : 'Abra o app Horélia e toque em "Avaliar" em Agendamentos, Anteriores.',
  ], link ? { label: "Avaliar", href: link } : undefined);
}
