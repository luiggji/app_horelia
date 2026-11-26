// dispatch-notifications: sends the notices of the agenda by the outside
// channels (spec 005, FR-049, FR-050; contracts/avisos-e-tarefas.md;
// ADR-0030). Called only by the pg_cron job of the minute, through pg_net,
// with a shared secret. The database keeps every state and retry: this
// function claims what is due, sends it and writes back the outcome. E-mail
// goes by the HTTP API of Resend, with the delivery id as idempotency key,
// so a retry never sends two e-mails. WhatsApp and push are not configured
// in this spec: skipped.
import { z } from "zod";
import { errorResponse, jsonResponse } from "../_shared/http.ts";
import { logEvent } from "../_shared/log.ts";
import { safeEqual } from "../_shared/secret.ts";
import { templates } from "./templates/mod.ts";

/** One item of public.claim_notification_deliveries. */
export interface DeliveryItem {
  delivery_id: string;
  channel: "email" | "whatsapp" | "push";
  kind: string;
  audience: "client" | "establishment";
  to: string | null;
  payload: Record<string, unknown>;
  timezone: string;
}

export type FinishStatus = "sent" | "failed" | "skipped";

/** The two database functions, behind an interface for the tests. */
export interface DispatchStore {
  claim(limit: number): Promise<DeliveryItem[]>;
  finish(
    deliveryId: string,
    status: FinishStatus,
    providerId?: string,
    errorCode?: string,
  ): Promise<void>;
}

export interface DispatchConfig {
  /** NOTIFICATIONS_DISPATCH_SECRET: the same value the Vault keeps. */
  dispatchSecret?: string;
  /** RESEND_API_KEY and NOTIFICATIONS_FROM: both, or e-mail is not configured. */
  resend?: { apiKey: string; from: string };
  /** NEGOCIOS_WEB_URL: the agenda of the salon on the web, for its e-mails. */
  negociosWebUrl?: string;
}

export interface DispatchDeps {
  store: DispatchStore;
  config: DispatchConfig;
  fetch: typeof fetch;
}

/** A shorter shared secret is refused: the function fails closed. */
export const MIN_SECRET_LENGTH = 32;
export const RESEND_URL = "https://api.resend.com/emails";

const bodySchema = z.object({ limit: z.number().int().min(1).max(50).optional() }).strict();

interface Outcome {
  status: FinishStatus;
  providerId?: string;
  errorCode?: string;
}

export async function handleDispatch(req: Request, deps: DispatchDeps): Promise<Response> {
  if (req.method !== "POST") {
    return errorResponse(405, "method_not_allowed");
  }
  const expected = deps.config.dispatchSecret ?? "";
  if (expected.length < MIN_SECRET_LENGTH) {
    logEvent("dispatch_secret_invalid");
    return errorResponse(500, "server_misconfigured");
  }
  const given = req.headers.get("x-horelia-dispatch-secret") ?? "";
  if (!safeEqual(given, expected)) {
    logEvent("dispatch_unauthorized");
    return errorResponse(401, "unauthorized");
  }

  let raw: unknown = {};
  const text = await req.text();
  if (text.trim() !== "") {
    try {
      raw = JSON.parse(text);
    } catch {
      return errorResponse(400, "invalid_request");
    }
  }
  const parsed = bodySchema.safeParse(raw);
  if (!parsed.success) {
    return errorResponse(400, "invalid_request");
  }

  let items: DeliveryItem[];
  try {
    items = await deps.store.claim(parsed.data.limit ?? 20);
  } catch {
    logEvent("dispatch_claim_failed");
    return errorResponse(500, "claim_failed");
  }

  const counts = { sent: 0, failed: 0, skipped: 0 };
  for (const item of items) {
    // One failure never stops the others.
    let outcome: Outcome;
    try {
      outcome = await send(item, deps);
    } catch {
      outcome = { status: "failed", errorCode: "unexpected" };
    }
    try {
      await deps.store.finish(
        item.delivery_id,
        outcome.status,
        outcome.providerId,
        outcome.errorCode,
      );
    } catch {
      logEvent("dispatch_finish_failed", { deliveryId: item.delivery_id });
      counts.failed++;
      continue;
    }
    counts[outcome.status]++;
    if (outcome.status !== "sent") {
      logEvent("dispatch_not_sent", { deliveryId: item.delivery_id, code: outcome.errorCode });
    }
  }

  logEvent("dispatch_finished", counts);
  return jsonResponse(200, counts);
}

async function send(item: DeliveryItem, deps: DispatchDeps): Promise<Outcome> {
  if (item.channel !== "email") {
    return { status: "skipped", errorCode: "not_configured" };
  }
  const resend = deps.config.resend;
  if (!resend) {
    return { status: "skipped", errorCode: "not_configured" };
  }
  const template = templates[item.kind];
  if (!template) {
    return { status: "skipped", errorCode: "unknown_kind" };
  }
  if (!item.to) {
    return { status: "skipped", errorCode: "no_address" };
  }
  const email = template({
    payload: item.payload ?? {},
    timezone: item.timezone || "America/Sao_Paulo",
    negociosWebUrl: item.audience === "establishment" ? deps.config.negociosWebUrl : undefined,
  });

  let response: Response;
  try {
    response = await deps.fetch(RESEND_URL, {
      method: "POST",
      headers: {
        "Authorization": `Bearer ${resend.apiKey}`,
        "Content-Type": "application/json",
        // A retry of the same delivery never sends a second e-mail.
        "Idempotency-Key": item.delivery_id,
      },
      body: JSON.stringify({
        from: resend.from,
        to: [item.to],
        subject: email.subject,
        html: email.html,
        text: email.text,
      }),
      signal: AbortSignal.timeout(10_000),
    });
  } catch {
    return { status: "failed", errorCode: "resend_network" };
  }

  if (response.ok) {
    let providerId: string | undefined;
    try {
      const body = await response.json() as { id?: unknown };
      providerId = typeof body.id === "string" ? body.id : undefined;
    } catch {
      providerId = undefined;
    }
    return { status: "sent", providerId };
  }
  await response.body?.cancel();
  if (response.status === 429) {
    return { status: "failed", errorCode: "resend_429" };
  }
  if (response.status >= 500) {
    return { status: "failed", errorCode: "resend_5xx" };
  }
  // A refused address or request: final (the database does not retry it).
  return { status: "failed", errorCode: "resend_4xx" };
}
