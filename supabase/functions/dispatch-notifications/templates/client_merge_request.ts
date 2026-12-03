// "Juntar o seu histórico": the salon asks a client with an account to join
// the record it kept without an account (spec 008, FR-024, FR-026;
// contracts/avisos.md). Only the salon, the two numbers (completed_count and
// upcoming_count, counted when asked, with no detail of any appointment) and
// the last day to decide (expires_at, in the time zone of the salon); never
// a name, a phone, a note or who of the team asked. "Responder no app" opens
// /merge-requests/<id> only with the address of the client app links.
import {
  clientAppLink,
  compose,
  placeAtStart,
  type RenderedEmail,
  type TemplateInput,
  whatsappLink,
} from "./common.ts";
import { clientMergeRequest as texts, linkLabels, withoutLink } from "./salon_notice_texts.ts";

/** A count of 0 or more, or undefined when the payload has no valid number. */
function count(value: unknown): number | undefined {
  return typeof value === "number" && Number.isInteger(value) && value >= 0 ? value : undefined;
}

/** "6 atendimentos e 1 horário marcado"; a part that is 0 or missing is left out. */
function counts(payload: Record<string, unknown>): string {
  const visits = count(payload.completed_count);
  const upcoming = count(payload.upcoming_count);
  return [
    visits ? texts.visits(visits) : "",
    upcoming ? texts.upcoming(upcoming) : "",
  ].filter((part) => part !== "").join(" e ");
}

/** "9 de dezembro": the day of the deadline in the time zone of the salon, or "". */
function deadlineDay(iso: unknown, timezone: string): string {
  if (typeof iso !== "string") {
    return "";
  }
  const date = new Date(iso);
  if (Number.isNaN(date.getTime())) {
    return "";
  }
  return new Intl.DateTimeFormat("pt-BR", { timeZone: timezone, day: "numeric", month: "long" })
    .format(date);
}

export function render({ payload, timezone, clienteAppUrl }: TemplateInput): RenderedEmail {
  const salon = placeAtStart(payload);
  const day = deadlineDay(payload.expires_at, timezone);
  const href = clientAppLink(
    clienteAppUrl,
    payload.merge_request_id,
    (id) => `/merge-requests/${id}`,
  );
  return compose(
    texts.subject(salon),
    [
      texts.sentence(salon, counts(payload)),
      day ? texts.deadline(day) : "",
      href ? "" : withoutLink.mergeRequest,
    ],
    [href ? { label: linkLabels.mergeRequest, href } : undefined, whatsappLink(payload)],
  );
}
