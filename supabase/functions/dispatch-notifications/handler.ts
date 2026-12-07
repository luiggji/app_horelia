// dispatch-notifications: sends the notices of the agenda by the outside
// channels (spec 005, FR-049, FR-050; spec 006, FR-006, FR-022;
// contracts/avisos-e-tarefas.md and envio-push-e-sentry.md; ADR-0030).
// Called only by the pg_cron job of the minute, through pg_net, with a
// shared secret. The database keeps every state and retry: this function
// claims what is due, sends it and writes back the outcome. E-mail goes by
// the HTTP API of Resend, with the delivery id as idempotency key, so a
// retry never sends two e-mails. Push goes by the HTTP v1 API of Firebase
// Cloud Messaging, one data-only message per device; a device the push
// service says is gone is forgotten at once. WhatsApp is not configured:
// skipped. Without the Resend secrets nothing is claimed, so the deliveries
// wait in the queue until the channel is configured; without the push
// secret, a push is skipped as not configured. Each delivery is claimed
// only after the one before it was sent, so an error of the whole e-mail
// provider (a wrong key, a limit, an outage) stops the run after one
// attempt instead of spending one of every delivery in the queue. An error
// of the whole push provider never holds the e-mails: the next pushes of
// the run end with the same code without calling it again.
// Spec 010 adds web push to the panel (T052): the standard Web Push protocol
// with VAPID, encrypted per browser in _shared/web_push.ts, skipped without
// the VAPID secrets.
import { z } from "zod";
import { errorResponse, jsonResponse } from "../_shared/http.ts";
import { logEvent } from "../_shared/log.ts";
import { safeEqual } from "../_shared/secret.ts";
import { noopReporter, type Reporter } from "../_shared/sentry.ts";
import { FCM_RETRY_CODES, type FcmResult, type PushSender } from "./push/fcm.ts";
import { buildMessage } from "./push/message.ts";
import {
  buildWebPushRequest,
  importVapidKeys,
  type VapidKeys,
  type WebPushSubscription,
} from "../_shared/web_push.ts";
import { requiresLink, templates } from "./templates/mod.ts";

/** One item of public.claim_notification_deliveries. */
export interface DeliveryItem {
  delivery_id: string;
  channel: "email" | "whatsapp" | "push" | "web_push";
  kind: string;
  /**
   * Who receives (spec 010 adds invitee, the address of an invitation, and
   * platform, the inbox of Horélia, which the function knows and the
   * database does not).
   */
  audience: "client" | "establishment" | "invitee" | "platform";
  to: string | null;
  /** Kept by the database for the app's list; never used here. */
  title?: string | null;
  payload: Record<string, unknown>;
  timezone: string;
  /** Attempts already made before this one (spec 006, research R6). */
  attempts?: number;
  /** Push only: the devices of the account, each with its token. */
  devices?: Array<{ device_id: string; token: string }>;
  /** Push only: the short data of private.push_data. */
  push?: Record<string, unknown>;
  /** Web push only: the subscriptions of private.web_push_targets (spec 010). */
  web_push_targets?: Array<{ subscription_id: string } & WebPushSubscription>;
  /** Web push only: the short data of private.web_push_data (spec 010). */
  web_push_data?: Record<string, unknown>;
}

export type FinishStatus = "sent" | "failed" | "skipped";

/**
 * Thrown by DispatchStore.finish when the database says the delivery no
 * longer exists (not_found): the account was deleted, or the notice went
 * away, while it was being sent. There is nothing left to write back.
 */
export class DeliveryGoneError extends Error {
  constructor() {
    super("delivery_gone");
    this.name = "DeliveryGoneError";
  }
}

/** The two database functions, behind an interface for the tests. */
export interface DispatchStore {
  claim(limit: number): Promise<DeliveryItem[]>;
  /** Throws DeliveryGoneError when the delivery no longer exists. */
  finish(
    deliveryId: string,
    status: FinishStatus,
    providerId?: string,
    errorCode?: string,
  ): Promise<void>;
  /** public.forget_push_device: the push service said the device is gone. */
  forgetDevice(deviceId: string): Promise<void>;
  /**
   * public.finish_web_push_target (spec 010): the outcome of one browser
   * subscription; `gone` (404 or 410) deletes it.
   */
  finishWebPushTarget(subscriptionId: string, result: WebPushTargetResult): Promise<void>;
}

export type WebPushTargetResult = "sent" | "gone" | "failed";

export interface DispatchConfig {
  /** NOTIFICATIONS_DISPATCH_SECRET: the same value the Vault keeps. */
  dispatchSecret?: string;
  /** RESEND_API_KEY and NOTIFICATIONS_FROM: both, or e-mail is not configured. */
  resend?: { apiKey: string; from: string };
  /** NEGOCIOS_WEB_URL: the agenda of the salon on the web, for its e-mails. */
  negociosWebUrl?: string;
  /** CLIENTE_APP_URL: the https address the client app opens by link (spec 007). */
  clienteAppUrl?: string;
  /** HORELIA_OPS_EMAIL: the inbox of Horélia (audience platform, spec 010). */
  horeliaOpsEmail?: string;
  /**
   * WEB_PUSH_VAPID_PRIVATE_KEY (base64url of the P-256 scalar) and
   * WEB_PUSH_SUBJECT (`mailto:` of Horélia): both, or web push is skipped.
   */
  webPush?: { privateKey: string; subject: string };
}

export interface DispatchDeps {
  store: DispatchStore;
  config: DispatchConfig;
  fetch: typeof fetch;
  /** The FCM client, present only with FCM_SERVICE_ACCOUNT. */
  push?: PushSender;
  /** Milliseconds since the epoch; a fake clock in the tests. */
  now?: () => number;
  /** Sentry for this run (off without SENTRY_DSN). */
  reporter?: Reporter;
}

/** A shorter shared secret is refused: the function fails closed. */
export const MIN_SECRET_LENGTH = 32;
export const RESEND_URL = "https://api.resend.com/emails";

const bodySchema = z.object({ limit: z.number().int().min(1).max(50).optional() }).strict();

/** One push item of public.claim_notification_deliveries (contracts/rpc-push.md). */
export const pushItemSchema = z.object({
  delivery_id: z.string().min(1),
  channel: z.literal("push"),
  kind: z.string().min(1),
  audience: z.string().min(1),
  attempts: z.number().int().min(0),
  timezone: z.string().min(1),
  devices: z.array(z.object({ device_id: z.string().min(1), token: z.string().min(1) })),
  push: z.object({
    notification_id: z.string().min(1),
    kind: z.string().min(1),
    expires_at: z.string().min(1),
  }).passthrough(),
}).passthrough();

interface Outcome {
  status: FinishStatus;
  providerId?: string;
  errorCode?: string;
}

/**
 * Codes of an error of the e-mail provider itself, not of one delivery: the
 * same answer would come for every other one, so the run stops after it.
 * All of them are retried by the database (only resend_4xx is final).
 */
export const PROVIDER_WIDE_CODES: ReadonlySet<string> = new Set([
  "resend_auth",
  "resend_429",
  "resend_5xx",
  "resend_network",
]);

/** The database fails a delivery for good on its sixth attempt (spec 005). */
export const MAX_ATTEMPTS = 6;

/** Codes the database does not retry. */
export const FINAL_CODES: ReadonlySet<string> = new Set([
  "resend_4xx",
  "fcm_invalid",
  "fcm_unregistered",
  "web_push_4xx",
  "web_push_gone",
  "web_push_invalid_target",
  "web_push_key_invalid",
]);

/** Web push codes the database retries: the push service may answer next time. */
export const WEB_PUSH_RETRY_CODES: ReadonlySet<string> = new Set([
  "web_push_429",
  "web_push_5xx",
  "web_push_network",
]);

/** One web push item of claim_notification_deliveries (spec 010, contracts/web-e-avisos.md). */
export const webPushItemSchema = z.object({
  delivery_id: z.string().min(1),
  channel: z.literal("web_push"),
  kind: z.string().min(1),
  attempts: z.number().int().min(0),
  web_push_targets: z.array(z.object({
    subscription_id: z.string().min(1),
    endpoint: z.string().min(1),
    p256dh: z.string().min(1),
    auth: z.string().min(1),
  })),
  web_push_data: z.object({
    kind: z.enum(["establishment_new_appointment", "establishment_appointment_cancelled"]),
    establishment_id: z.string().uuid(),
    appointment_id: z.string().uuid(),
    starts_at: z.string().datetime({ offset: true }),
    time_zone: z.string().min(1),
    service_name: z.string().nullable().optional(),
  }).passthrough(),
}).passthrough();

const FN = "dispatch-notifications";

export async function handleDispatch(req: Request, deps: DispatchDeps): Promise<Response> {
  const reporter = deps.reporter ?? noopReporter;
  let response: Response;
  try {
    response = await dispatch(req, deps, reporter);
  } catch (error) {
    reporter.reportException(error, { fn: FN, step: "run" });
    logEvent("dispatch_unexpected");
    response = errorResponse(500, "unexpected");
  }
  // The runtime may stop right after the answer.
  await reporter.flush();
  return response;
}

async function dispatch(req: Request, deps: DispatchDeps, reporter: Reporter): Promise<Response> {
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

  // Without the Resend secrets, claiming would end every e-mail as skipped
  // (final). Nothing is claimed: the deliveries stay queued, and the log of
  // every run says why, until the secrets are set.
  if (!deps.config.resend) {
    logEvent("dispatch_email_not_configured");
    return errorResponse(503, "email_not_configured");
  }

  const limit = parsed.data.limit ?? 20;
  const counts = { sent: 0, failed: 0, skipped: 0 };
  const run: RunState = {};
  let stopped: string | undefined;
  let claimed = 0;
  while (claimed < limit) {
    let items: DeliveryItem[];
    try {
      // One at a time: a delivery not claimed keeps its attempts.
      items = await deps.store.claim(1);
    } catch {
      logEvent("dispatch_claim_failed");
      if (claimed === 0) {
        return errorResponse(500, "claim_failed");
      }
      break;
    }
    if (items.length === 0) {
      break;
    }
    claimed += items.length;
    for (const item of items) {
      const outcome = await deliver(item, deps, counts, run, reporter);
      if (outcome.errorCode && PROVIDER_WIDE_CODES.has(outcome.errorCode)) {
        stopped = outcome.errorCode;
      }
    }
    if (stopped) {
      logEvent("dispatch_stopped", { code: stopped });
      break;
    }
  }

  logEvent("dispatch_finished", counts);
  return jsonResponse(200, {
    ...counts,
    ...(stopped ? { stopped } : {}),
    ...(run.pushStopped ? { push_stopped: run.pushStopped } : {}),
  });
}

/** What one run learned about the providers. */
interface RunState {
  /** An error of the whole push provider: the next pushes end with it, without a call. */
  pushStopped?: string;
  /** The VAPID keys, imported once per run (or the code of a broken key). */
  vapid?: Promise<VapidKeys | "web_push_key_invalid">;
}

/** Sends one delivery and writes back its outcome; a refused e-mail never stops the others. */
async function deliver(
  item: DeliveryItem,
  deps: DispatchDeps,
  counts: Record<FinishStatus, number>,
  run: RunState,
  reporter: Reporter,
): Promise<Outcome> {
  let outcome: Outcome;
  try {
    outcome = item.channel === "push"
      ? await sendPush(item, deps, run)
      : item.channel === "web_push"
      ? await sendWebPush(item, deps, run)
      : await send(item, deps);
  } catch (error) {
    reporter.reportException(error, { fn: FN, step: item.channel, deliveryId: item.delivery_id });
    outcome = { status: "failed", errorCode: "unexpected" };
  }
  try {
    await deps.store.finish(
      item.delivery_id,
      outcome.status,
      outcome.providerId,
      outcome.errorCode,
    );
  } catch (error) {
    if (error instanceof DeliveryGoneError) {
      // Deleted in the same instant (an account deleted, a device signed
      // out): nothing to do, nothing to retry and nothing to report.
      logEvent("dispatch_delivery_gone", { deliveryId: item.delivery_id });
      return outcome;
    }
    logEvent("dispatch_finish_failed", { deliveryId: item.delivery_id });
    counts.failed++;
    report(item, outcome, reporter);
    return outcome;
  }
  counts[outcome.status]++;
  if (outcome.status !== "sent") {
    logEvent("dispatch_not_sent", { deliveryId: item.delivery_id, code: outcome.errorCode });
  }
  report(item, outcome, reporter);
  return outcome;
}

function report(item: DeliveryItem, outcome: Outcome, reporter: Reporter): void {
  if (outcome.status === "failed" && outcome.errorCode && shouldReport(item, outcome.errorCode)) {
    reporter.reportFailure({
      fn: FN,
      step: item.channel,
      code: outcome.errorCode,
      deliveryId: item.delivery_id,
    });
  }
}

async function send(item: DeliveryItem, deps: DispatchDeps): Promise<Outcome> {
  if (item.channel !== "email") {
    // WhatsApp has no provider yet.
    return { status: "skipped", errorCode: "not_configured" };
  }
  const resend = deps.config.resend;
  if (!resend) {
    // Not reached: the run claims nothing without the secrets.
    return { status: "failed", errorCode: "email_not_configured" };
  }
  const template = templates[item.kind];
  if (!template) {
    return { status: "skipped", errorCode: "unknown_kind" };
  }
  // The inbox of Horélia comes from the secret, never from the queue.
  const to = item.audience === "platform" ? deps.config.horeliaOpsEmail : item.to;
  if (item.audience === "platform" && !to) {
    return { status: "skipped", errorCode: "not_configured" };
  }
  if (!to) {
    return { status: "skipped", errorCode: "no_address" };
  }
  const input = {
    payload: item.payload ?? {},
    timezone: item.timezone || "America/Sao_Paulo",
    // The address of the panel goes to anyone but a client; the client app
    // links only to a client.
    negociosWebUrl: item.audience === "client" ? undefined : deps.config.negociosWebUrl,
    clienteAppUrl: item.audience === "client" ? deps.config.clienteAppUrl : undefined,
  };
  if (requiresLink[item.kind] && !requiresLink[item.kind](input)) {
    return { status: "skipped", errorCode: "no_link" };
  }
  const email = template(input);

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
        to: [to],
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
  return { status: "failed", errorCode: resendErrorCode(response.status) };
}

/**
 * What goes to Sentry (contracts/envio-push-e-sentry.md): the last attempt,
 * a final code that is not a gone device, and fcm_auth at any attempt. A
 * gone device is the normal life of a token, not an error; an unexpected
 * exception goes by reportException.
 */
function shouldReport(item: DeliveryItem, code: string): boolean {
  if (code === "fcm_unregistered" || code === "web_push_gone" || code === "unexpected") {
    return false;
  }
  if (code === "fcm_auth" || code === "invalid_item" || FINAL_CODES.has(code)) {
    return true;
  }
  return (item.attempts ?? 0) + 1 >= MAX_ATTEMPTS;
}

/**
 * Sends one push to every device of the account. The delivery is sent when
 * at least one device received it; failed with a retried code when none did
 * and one of them may work on the next try (the retry sends to all again,
 * and the app replaces a repeated notice instead of adding one); failed
 * with the first final code when every refusal is final. A device the push
 * service says is gone is forgotten, whatever happened to the others.
 */
async function sendPush(item: DeliveryItem, deps: DispatchDeps, run: RunState): Promise<Outcome> {
  const sender = deps.push;
  if (!sender) {
    return { status: "skipped", errorCode: "not_configured" };
  }
  const parsed = pushItemSchema.safeParse(item);
  if (!parsed.success) {
    return { status: "failed", errorCode: "invalid_item" };
  }
  const { devices, push, timezone } = parsed.data;
  if (devices.length === 0) {
    return { status: "skipped", errorCode: "no_device" };
  }
  const now = (deps.now ?? Date.now)();
  const messages = devices.map((device) => buildMessage(push, device, now, timezone));
  if (messages.some((message) => message === null)) {
    return { status: "skipped", errorCode: "expired" };
  }
  if (run.pushStopped) {
    return { status: "failed", errorCode: run.pushStopped };
  }

  const results: Array<{ deviceId: string; result: FcmResult }> = [];
  for (let i = 0; i < devices.length; i++) {
    const result = await sender.send(messages[i]!);
    results.push({ deviceId: devices[i].device_id, result });
    if (!result.ok && result.code === "fcm_auth") {
      // Without access, every other device would get the same answer.
      break;
    }
  }

  for (const { deviceId, result } of results) {
    if (!result.ok && result.code === "fcm_unregistered") {
      try {
        await deps.store.forgetDevice(deviceId);
        logEvent("dispatch_push_device_forgotten", { deliveryId: item.delivery_id });
      } catch {
        logEvent("dispatch_forget_failed", { deliveryId: item.delivery_id });
      }
    }
  }

  const received = results.find((r) => r.result.ok);
  if (received && received.result.ok) {
    return { status: "sent", providerId: received.result.name };
  }
  const codes = results.map((r) => (r.result.ok ? "" : r.result.code));
  const retried = codes.find((code) => FCM_RETRY_CODES.has(code));
  if (retried) {
    run.pushStopped = retried;
    return { status: "failed", errorCode: retried };
  }
  return { status: "failed", errorCode: codes[0] || "unexpected" };
}

/**
 * The message of the panel (contracts/web-e-avisos.md, `v: 1`): only these
 * fields, never a name, phone or note of the client (FR-044).
 */
export function webPushMessage(data: z.infer<typeof webPushItemSchema>["web_push_data"]) {
  return {
    v: 1,
    kind: data.kind,
    establishment_id: data.establishment_id,
    appointment_id: data.appointment_id,
    starts_at: data.starts_at,
    time_zone: data.time_zone,
    service_name: data.service_name ?? null,
  };
}

/**
 * The code of one answer of a push service (contracts/web-e-avisos.md). A
 * redirect (3xx, or the status 0 of an opaque one) is web_push_4xx: final,
 * since a push service never sends one.
 */
export function webPushCode(status: number): string | undefined {
  if (status >= 200 && status < 300) {
    return undefined;
  }
  if (status === 404 || status === 410) {
    return "web_push_gone";
  }
  if (status === 429) {
    return "web_push_429";
  }
  if (status >= 500) {
    return "web_push_5xx";
  }
  return "web_push_4xx";
}

/**
 * Sends one notice to every browser that should get it (spec 010, T052;
 * research R8 and R9). Like the app push: sent when one browser received
 * it; failed with a retried code when none did and one may work next time;
 * failed with the first final code otherwise. Each subscription gets its
 * own outcome in the database, which deletes it on 404 and 410. The topic
 * is the delivery id, so a retry replaces a message the push service still
 * holds, and the panel shows one notice per appointment (its tag).
 */
async function sendWebPush(
  item: DeliveryItem,
  deps: DispatchDeps,
  run: RunState,
): Promise<Outcome> {
  const config = deps.config.webPush;
  if (!config) {
    return { status: "skipped", errorCode: "not_configured" };
  }
  const parsed = webPushItemSchema.safeParse(item);
  if (!parsed.success) {
    return { status: "failed", errorCode: "invalid_item" };
  }
  const { web_push_targets: targets, web_push_data: data } = parsed.data;
  if (targets.length === 0) {
    return { status: "skipped", errorCode: "no_target" };
  }
  const now = (deps.now ?? Date.now)();
  const ttl = Math.floor((Date.parse(data.starts_at) - now) / 1000);
  if (ttl <= 0) {
    return { status: "skipped", errorCode: "expired" };
  }
  run.vapid ??= importVapidKeys(config.privateKey).catch(() => "web_push_key_invalid" as const);
  const keys = await run.vapid;
  if (keys === "web_push_key_invalid") {
    return { status: "failed", errorCode: keys };
  }
  const payload = new TextEncoder().encode(JSON.stringify(webPushMessage(data)));
  const compact = item.delivery_id.replaceAll("-", "");
  const topic = /^[A-Za-z0-9_-]{1,32}$/.test(compact) ? compact : undefined;

  // In parallel, a few at a time: one browser that does not answer (10 s)
  // no longer holds the others up (finding M3).
  const codes = await mapWithLimit(targets, WEB_PUSH_CONCURRENCY, async (target) => {
    const code = await sendOneWebPush(target, payload, { ttl, topic }, keys, config.subject, deps);
    const result: WebPushTargetResult = code === undefined
      ? "sent"
      : code === "web_push_gone"
      ? "gone"
      : "failed";
    try {
      await deps.store.finishWebPushTarget(target.subscription_id, result);
    } catch {
      logEvent("dispatch_web_push_target_finish_failed", { deliveryId: item.delivery_id });
    }
    return code;
  });
  const received = codes.some((code) => code === undefined);
  const failures = codes.filter((code): code is string => code !== undefined);
  if (received) {
    return { status: "sent" };
  }
  const retried = failures.find((code) => WEB_PUSH_RETRY_CODES.has(code));
  return { status: "failed", errorCode: retried ?? failures[0] ?? "unexpected" };
}

/** At most this many browsers of one notice are sent to at the same time. */
export const WEB_PUSH_CONCURRENCY = 5;

/**
 * `work` over every item, at most `limit` at a time; the results keep the
 * order of the items. `work` must not throw (each send answers a code).
 */
export async function mapWithLimit<T, R>(
  items: readonly T[],
  limit: number,
  work: (item: T) => Promise<R>,
): Promise<R[]> {
  const results = new Array<R>(items.length);
  let next = 0;
  const worker = async () => {
    while (next < items.length) {
      const index = next++;
      results[index] = await work(items[index]);
    }
  };
  await Promise.all(Array.from({ length: Math.min(limit, items.length) }, worker));
  return results;
}

/** One message to one browser; the code of its failure, or undefined when the service took it. */
async function sendOneWebPush(
  target: WebPushSubscription,
  payload: Uint8Array<ArrayBuffer>,
  options: { ttl: number; topic?: string },
  keys: VapidKeys,
  subject: string,
  deps: DispatchDeps,
): Promise<string | undefined> {
  let request: { url: string; init: RequestInit };
  try {
    request = await buildWebPushRequest(
      target,
      payload,
      { ttl: options.ttl, urgency: "high", topic: options.topic },
      { keys, subject },
      Math.floor((deps.now ?? Date.now)() / 1000),
    );
  } catch {
    return "web_push_invalid_target";
  }
  let response: Response;
  try {
    // A push service answers itself: a redirect is never followed (it could
    // point inside the network), and a 3xx counts as a failure below.
    response = await deps.fetch(request.url, {
      ...request.init,
      redirect: "manual",
      signal: AbortSignal.timeout(10_000),
    });
  } catch {
    return "web_push_network";
  }
  await response.body?.cancel();
  return webPushCode(response.status);
}

/**
 * The code of a refused send. Only a refusal of this e-mail itself (400,
 * 422 and the other 4xx: an invalid address or request) is resend_4xx, the
 * one the database does not retry. A wrong, revoked or rotated key, or a
 * domain not yet verified (401, 403), and a clash of the idempotency key
 * (409) are retried within the attempts the database allows.
 */
export function resendErrorCode(status: number): string {
  if (status === 401 || status === 403) {
    return "resend_auth";
  }
  if (status === 409) {
    return "resend_conflict";
  }
  if (status === 429) {
    return "resend_429";
  }
  if (status >= 500) {
    return "resend_5xx";
  }
  return "resend_4xx";
}
