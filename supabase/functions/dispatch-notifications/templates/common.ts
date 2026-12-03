// Shared pieces of the e-mail templates of the notices (spec 005, research
// R17). Texts in pt-BR, the hour in the time zone of the salon. A template
// reads only the fields below: never the note of the client, data of another
// client nor the internal reason of the salon, and no link into the app
// unless the address of the client app links is configured (spec 007).

/** What the database hands to a template (claim_notification_deliveries). */
export interface TemplateInput {
  payload: Record<string, unknown>;
  timezone: string;
  /** The address of the agenda of the salon on the web (NEGOCIOS_WEB_URL). */
  negociosWebUrl?: string;
  /**
   * The https address the client app opens by link (CLIENTE_APP_URL), only
   * for e-mails to a client; without it no e-mail links into the app.
   */
  clienteAppUrl?: string;
}

export interface RenderedEmail {
  subject: string;
  text: string;
  html: string;
}

export function str(value: unknown): string | undefined {
  return typeof value === "string" && value.trim() !== "" ? value : undefined;
}

/** "sexta-feira, 27 de novembro, às 15:00" in the time zone of the salon. */
export function formatWhen(iso: unknown, timezone: string): string {
  const date = new Date(String(iso));
  if (Number.isNaN(date.getTime())) {
    return "";
  }
  const day = new Intl.DateTimeFormat("pt-BR", {
    timeZone: timezone,
    weekday: "long",
    day: "numeric",
    month: "long",
  }).format(date);
  const time = new Intl.DateTimeFormat("pt-BR", {
    timeZone: timezone,
    hour: "2-digit",
    minute: "2-digit",
    hourCycle: "h23",
  }).format(date);
  return `${day}, às ${time}`;
}

/** "sábado, 28 de novembro" for a local date (YYYY-MM-DD). */
export function formatDay(localDate: unknown): string {
  const match = /^(\d{4})-(\d{2})-(\d{2})$/.exec(String(localDate));
  if (!match) {
    return "";
  }
  const date = new Date(Date.UTC(Number(match[1]), Number(match[2]) - 1, Number(match[3]), 12));
  return new Intl.DateTimeFormat("pt-BR", {
    timeZone: "UTC",
    weekday: "long",
    day: "numeric",
    month: "long",
  }).format(date);
}

/** The services joined with " e ". */
export function services(payload: Record<string, unknown>): string {
  const list = Array.isArray(payload.services)
    ? payload.services.filter((s): s is string => typeof s === "string")
    : [];
  return list.length > 0 ? list.join(" e ") : "Seu horário";
}

export function withWho(payload: Record<string, unknown>): string {
  const who = str(payload.professionals);
  return who ? ` com ${who}` : "";
}

export function place(payload: Record<string, unknown>): string {
  return str(payload.establishment_name) ?? "o salão";
}

export function late(payload: Record<string, unknown>): boolean {
  return payload.late === true;
}

/**
 * The name of the salon opening a sentence, with no article (decisions.md,
 * 6.5); the fallback "o salão" gets a capital letter there.
 */
export function placeAtStart(payload: Record<string, unknown>): string {
  const name = place(payload);
  return name.charAt(0).toUpperCase() + name.slice(1);
}

const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

/**
 * A screen of the client app by its https link (CLIENTE_APP_URL + path), or
 * undefined without a safe address or a valid id: then the e-mail says
 * where to find it in the app (spec 005, research R17).
 */
export function clientAppLink(
  clienteAppUrl: string | undefined,
  id: unknown,
  path: (id: string) => string,
): string | undefined {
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
  return `${base.origin}${base.pathname.replace(/\/+$/, "")}${path(id.toLowerCase())}`;
}

/** The discreet WhatsApp link of the salon, never the main action. */
export function whatsappLink(payload: Record<string, unknown>): Link | undefined {
  const whatsapp = str(payload.establishment_whatsapp);
  const digits = whatsapp?.replace(/\D/g, "") ?? "";
  return digits
    ? { label: "Falar com o salão no WhatsApp", href: `https://wa.me/${digits}` }
    : undefined;
}

export interface Link {
  label: string;
  href: string;
}

function escapeHtml(text: string): string {
  return text.replaceAll("&", "&amp;").replaceAll("<", "&lt;").replaceAll(">", "&gt;")
    .replaceAll('"', "&quot;").replaceAll("'", "&#39;");
}

/**
 * The e-mail from its paragraphs: a plain text and a simple HTML in the
 * colors of Horélia (plum text on off-white), with optional discreet links
 * in the order given.
 */
export function compose(
  subject: string,
  paragraphs: string[],
  link?: Link | Array<Link | undefined>,
): RenderedEmail {
  const lines = paragraphs.filter((p) => p !== "");
  const links = (Array.isArray(link) ? link : [link]).filter((l): l is Link => l !== undefined);
  const text = [
    ...lines,
    ...links.map((l) => `${l.label}: ${l.href}`),
    "",
    "Horélia · Beleza no seu tempo",
  ]
    .join("\n\n");
  const body = lines.map((p) => `<p style="margin:0 0 16px">${escapeHtml(p)}</p>`).join("");
  const anchor = links.map((l) =>
    `<p style="margin:0 0 16px"><a href="${escapeHtml(l.href)}" style="color:#B63B64">${
      escapeHtml(l.label)
    }</a></p>`
  ).join("");
  const html = `<!doctype html><html lang="pt-BR"><body style="margin:0;background:#F8F5F2">` +
    `<div style="max-width:520px;margin:0 auto;padding:32px 24px;font-family:Montserrat,Arial,sans-serif;` +
    `font-size:16px;line-height:1.5;color:#45243A">` +
    `<p style="margin:0 0 24px;font-family:'Playfair Display',Georgia,serif;font-size:24px;color:#6B3B52">Horélia</p>` +
    `${body}${anchor}<p style="margin:32px 0 0;font-size:13px;color:#7A5A67">Horélia · Beleza no seu tempo</p>` +
    `</div></body></html>`;
  return { subject, text, html };
}
