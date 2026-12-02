// "Como foi?": the invitation to review a finished appointment (spec 007,
// FR-036; contracts/avisos.md). It reads only the salon, the services and
// the deadline: never a professional, a note or data of another person. The
// "Avaliar" link opens the review screen of the app (/appointments/<id>/review)
// only when the address of the client app links is configured; until then
// the e-mail says where to find it in the app (spec 005, research R17).
import { compose, place, type RenderedEmail, type TemplateInput } from "./common.ts";

const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

/** "o seu atendimento de manicure em gel" for one service, "o seu atendimento" otherwise. */
function what(payload: Record<string, unknown>): string {
  const list = Array.isArray(payload.services)
    ? payload.services.filter((s): s is string => typeof s === "string" && s.trim() !== "")
    : [];
  // The service name has no known gender, so the article goes with "atendimento".
  return list.length === 1
    ? `o seu atendimento de ${list[0].trim().toLowerCase()}`
    : "o seu atendimento";
}

/** "2 de janeiro" in the time zone of the salon, or "" for an invalid date. */
function deadline(iso: unknown, timezone: string): string {
  const date = new Date(String(iso));
  if (iso === undefined || iso === null || Number.isNaN(date.getTime())) {
    return "";
  }
  return new Intl.DateTimeFormat("pt-BR", { timeZone: timezone, day: "numeric", month: "long" })
    .format(date);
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
  const until = deadline(payload.review_deadline, timezone);
  const link = reviewLink(payload, clienteAppUrl);
  return compose("Como foi?", [
    `Como foi ${what(payload)} no ${place(payload)}? Conte em poucos toques.`,
    until ? `Você pode avaliar até ${until}.` : "",
    link ? "" : 'Abra o app Horélia e toque em "Avaliar" em Agendamentos, Anteriores.',
  ], link ? { label: "Avaliar", href: link } : undefined);
}
