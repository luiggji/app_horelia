// The seven e-mails of spec 010 (T051; research R2 and R12): the invitation
// to the team or to own the salon (audience invitee), the review of the
// salon (to Horélia and to the owner), the end of the trial (to Horélia) and
// the second factor reset by Horélia (to the person). The payload fields are
// in ../testdata/README.md. Each template reads only those fields: never a
// client, a note, the internal reason of the salon nor an e-mail address.
import {
  compose,
  formatDay,
  type Link,
  placeAtStart,
  type RenderedEmail,
  str,
  type TemplateInput,
} from "./common.ts";
import * as texts from "./access_notice_texts.ts";

const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

/**
 * A screen of Horélia Negócios on the web (NEGOCIOS_WEB_URL + `/#` + path),
 * or undefined without a safe https address. The panel routes by hash.
 */
export function negociosLink(negociosWebUrl: string | undefined, path = ""): string | undefined {
  if (!negociosWebUrl) {
    return undefined;
  }
  let base: URL;
  try {
    base = new URL(negociosWebUrl);
  } catch {
    return undefined;
  }
  if (base.protocol !== "https:") {
    return undefined;
  }
  const root = `${base.origin}${base.pathname.replace(/\/+$/, "")}`;
  return path ? `${root}/#${path}` : `${root}/`;
}

/** The link of an invitation (`/#/invite/<id>`), or undefined: then it is not sent. */
export function invitationLink({ payload, negociosWebUrl }: TemplateInput): string | undefined {
  const id = payload.invitation_id;
  if (typeof id !== "string" || !UUID.test(id)) {
    return undefined;
  }
  return negociosLink(negociosWebUrl, `/invite/${id.toLowerCase()}`);
}

function openPanel(negociosWebUrl: string | undefined): Link | undefined {
  const href = negociosLink(negociosWebUrl);
  return href ? { label: texts.openNegocios, href } : undefined;
}

/** "quinta-feira, 10 de dezembro": the day of an instant in the time zone of the salon. */
function localDay(iso: unknown, timezone: string): string {
  if (typeof iso !== "string") {
    return "";
  }
  const date = new Date(iso);
  if (Number.isNaN(date.getTime())) {
    return "";
  }
  return new Intl.DateTimeFormat("pt-BR", {
    timeZone: timezone,
    weekday: "long",
    day: "numeric",
    month: "long",
  }).format(date);
}

/** The id of the salon for the inbox of Horélia, only when it is a uuid. */
function salonIdLine(payload: Record<string, unknown>): string {
  const id = payload.establishment_id;
  return typeof id === "string" && UUID.test(id) ? texts.salonId(id.toLowerCase()) : "";
}

export function invitationSent(input: TemplateInput): RenderedEmail {
  const { payload, timezone } = input;
  const salon = placeAtStart(payload);
  const who = payload.issued_by_platform === true
    ? texts.invitationSent.platform
    : str(payload.invited_by_name) ?? texts.invitationSent.someone;
  const role = texts.roleWords[String(payload.role)] ?? texts.roleWords.professional;
  const day = localDay(payload.expires_at, timezone);
  const href = invitationLink(input);
  return compose(
    texts.invitationSent.subject(salon),
    [
      texts.invitationSent.sentence(who, role, salon),
      day ? texts.invitationSent.validUntil(day) : "",
      texts.invitationSent.signIn,
    ],
    href ? { label: texts.invitationSent.link, href } : undefined,
  );
}

export function establishmentSubmitted({ payload }: TemplateInput): RenderedEmail {
  const salon = placeAtStart(payload);
  return compose(texts.establishmentSubmitted.subject(salon), [
    texts.establishmentSubmitted.sentence(salon),
    salonIdLine(payload),
  ]);
}

export function establishmentApproved({ payload, negociosWebUrl }: TemplateInput): RenderedEmail {
  const salon = placeAtStart(payload);
  const trialEnd = formatDay(payload.trial_ends_on);
  return compose(
    texts.establishmentApproved.subject(salon),
    [
      texts.establishmentApproved.sentence(salon),
      trialEnd ? texts.establishmentApproved.trial(trialEnd) : "",
      texts.establishmentApproved.listing,
    ],
    openPanel(negociosWebUrl),
  );
}

export function establishmentReturned({ payload, negociosWebUrl }: TemplateInput): RenderedEmail {
  const salon = placeAtStart(payload);
  // `return_reason` is what Horélia wrote to the owner, never the internal
  // `reason` other notices may carry.
  const reason = str(payload.return_reason)?.trim();
  return compose(
    texts.establishmentReturned.subject(salon),
    [
      texts.establishmentReturned.sentence(salon),
      reason ? texts.establishmentReturned.reason(reason) : "",
      texts.establishmentReturned.next,
    ],
    openPanel(negociosWebUrl),
  );
}

export function trialEnding({ payload }: TemplateInput): RenderedEmail {
  const salon = placeAtStart(payload);
  return compose(texts.trialEnding.subject(salon), [
    texts.trialEnding.sentence(salon, formatDay(payload.trial_ends_on) || "o fim do teste"),
    texts.trialEnding.next,
    salonIdLine(payload),
  ]);
}

export function trialEnded({ payload }: TemplateInput): RenderedEmail {
  const salon = placeAtStart(payload);
  return compose(texts.trialEnded.subject(salon), [
    texts.trialEnded.sentence(salon, formatDay(payload.trial_ends_on) || "o fim do teste"),
    texts.trialEnded.next,
    salonIdLine(payload),
  ]);
}

export function secondFactorReset({ negociosWebUrl }: TemplateInput): RenderedEmail {
  return compose(
    texts.secondFactorReset.subject,
    [
      texts.secondFactorReset.sentence,
      texts.secondFactorReset.next,
      texts.secondFactorReset.notYou,
    ],
    openPanel(negociosWebUrl),
  );
}
