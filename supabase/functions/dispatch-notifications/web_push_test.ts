// deno test of the web_push channel of dispatch-notifications (spec 010,
// T052; contracts/web-e-avisos.md). The push service and the database are
// fakes; the browser side decrypts each message with its own keys, so the
// test reads exactly what a browser would.
import { deepStrictEqual, ok, strictEqual } from "node:assert/strict";
import {
  type DeliveryItem,
  type DispatchDeps,
  type FinishStatus,
  handleDispatch,
  mapWithLimit,
  WEB_PUSH_CONCURRENCY,
  webPushCode,
  webPushItemSchema,
} from "./handler.ts";
import { base64UrlEncode, importPrivateKey } from "../_shared/web_push.ts";
import { fakeSentryFetch } from "../_shared/fake_sentry.ts";
import { createReporter } from "../_shared/sentry.ts";

const SECRET = "test-dispatch-secret-0123456789abcdef";
const NOW = Date.UTC(2026, 12 - 1, 9, 12, 0, 0);
const STARTS_AT = "2026-12-10T17:30:00Z";
const SALON = "5e6f7a8b-9c0d-4e1f-a2b3-c4d5e6f7a8b9";
const APPOINTMENT = "7a8b9c0d-1e2f-4a3b-8c4d-5e6f7a8b9c0d";
const DELIVERY = "1f2e3d4c-5b6a-4978-8695-a4b3c2d1e0f9";
// The VAPID key of the tests: the sender key of RFC 8291, fictional.
const VAPID_PRIVATE = base64UrlEncode(
  Uint8Array.from(
    "c9f58f89813e9f8e872e71f42aa64e1757c9254dcc62b72ddc010bb4043ea11c".match(/../g)!
      .map((b) => parseInt(b, 16)),
  ),
);
const CLIENT_DECOY = "CLIENTE_ISCA_4d1e";
const PHONE_DECOY = "+5543900000001";

/** A browser: its keys and the subscription it gives the panel. */
async function browser(endpoint: string) {
  const pair = await crypto.subtle.generateKey({ name: "ECDH", namedCurve: "P-256" }, true, [
    "deriveBits",
  ]) as CryptoKeyPair;
  const jwk = await crypto.subtle.exportKey("jwk", pair.privateKey);
  const keys = await importPrivateKey(jwk.d!, "ECDH");
  const auth = crypto.getRandomValues(new Uint8Array(16));
  return {
    keys,
    auth,
    target: {
      subscription_id: `sub-${endpoint.slice(-1)}`,
      endpoint,
      p256dh: base64UrlEncode(keys.publicKey),
      auth: base64UrlEncode(auth),
    },
  };
}

/** Decrypts a body as the browser does (RFC 8291). */
async function open(body: Uint8Array<ArrayBuffer>, b: Awaited<ReturnType<typeof browser>>) {
  const salt = body.slice(0, 16);
  const asPublic = body.slice(21, 21 + body[20]);
  const asKey = await crypto.subtle.importKey(
    "raw",
    asPublic,
    { name: "ECDH", namedCurve: "P-256" },
    false,
    [],
  );
  const secret = new Uint8Array(
    await crypto.subtle.deriveBits({ name: "ECDH", public: asKey }, b.keys.privateKey, 256),
  );
  const enc = new TextEncoder();
  const hkdf = async (
    s: Uint8Array<ArrayBuffer>,
    ikm: Uint8Array<ArrayBuffer>,
    info: string | Uint8Array<ArrayBuffer>,
    n: number,
  ) => {
    const key = await crypto.subtle.importKey("raw", ikm, "HKDF", false, ["deriveBits"]);
    const i = typeof info === "string" ? enc.encode(info) : info;
    return new Uint8Array(
      await crypto.subtle.deriveBits(
        { name: "HKDF", hash: "SHA-256", salt: s, info: i },
        key,
        n * 8,
      ),
    );
  };
  const ikm = await hkdf(
    b.auth,
    secret,
    new Uint8Array([...enc.encode("WebPush: info\0"), ...b.keys.publicKey, ...asPublic]),
    32,
  );
  const cek = await hkdf(salt, ikm, "Content-Encoding: aes128gcm\0", 16);
  const nonce = await hkdf(salt, ikm, "Content-Encoding: nonce\0", 12);
  const aes = await crypto.subtle.importKey("raw", cek, "AES-GCM", false, ["decrypt"]);
  const record = new Uint8Array(
    await crypto.subtle.decrypt({ name: "AES-GCM", iv: nonce }, aes, body.slice(21 + body[20])),
  );
  return JSON.parse(new TextDecoder().decode(record.slice(0, -1)));
}

function webItem(
  targets: DeliveryItem["web_push_targets"],
  overrides: Partial<DeliveryItem> = {},
): DeliveryItem {
  return {
    delivery_id: DELIVERY,
    channel: "web_push",
    kind: "establishment_new_appointment",
    audience: "establishment",
    to: null,
    payload: {},
    timezone: "America/Sao_Paulo",
    attempts: 0,
    web_push_targets: targets,
    web_push_data: {
      kind: "establishment_new_appointment",
      establishment_id: SALON,
      appointment_id: APPOINTMENT,
      starts_at: STARTS_AT,
      time_zone: "America/Sao_Paulo",
      service_name: "Escova",
      // Never in the message, even if the database sent them.
      client_name: CLIENT_DECOY,
      client_phone: PHONE_DECOY,
    },
    ...overrides,
  };
}

function deps(
  items: DeliveryItem[],
  answer: (url: string) => Response | Promise<Response> = () => new Response(null, { status: 201 }),
  options: { webPush?: boolean; privateKey?: string; targetFinishFails?: boolean } = {},
) {
  const finished: Array<{ id: string; status: FinishStatus; code?: string }> = [];
  const targets: Array<[string, string]> = [];
  const calls: Array<{ url: string; init: RequestInit }> = [];
  const queue = [...items];
  const d: DispatchDeps = {
    config: {
      dispatchSecret: SECRET,
      resend: { apiKey: "re_fake", from: "Horélia <avisos@horelia.test>" },
      webPush: options.webPush === false ? undefined : {
        privateKey: options.privateKey ?? VAPID_PRIVATE,
        subject: "mailto:avisos@horelia.test",
      },
    },
    store: {
      claim: (limit) => Promise.resolve(queue.splice(0, limit)),
      finish(id, status, _providerId, code) {
        finished.push({ id, status, code });
        return Promise.resolve();
      },
      forgetDevice: () => Promise.resolve(),
      finishWebPushTarget(id, result) {
        if (options.targetFinishFails) {
          return Promise.reject(new Error("db down"));
        }
        targets.push([id, result]);
        return Promise.resolve();
      },
    },
    now: () => NOW,
    fetch: ((input: string | URL | Request, init?: RequestInit) => {
      calls.push({ url: String(input), init: init ?? {} });
      return Promise.resolve(answer(String(input)));
    }) as typeof fetch,
  };
  return { deps: d, finished, targets, calls };
}

/** The outcomes of the subscriptions by id: they are sent in parallel, so in any order. */
function sorted(targets: Array<[string, string]>): Array<[string, string]> {
  return [...targets].sort(([a], [b]) => a.localeCompare(b));
}

function request(): Request {
  return new Request("http://localhost/dispatch-notifications", {
    method: "POST",
    headers: { "x-horelia-dispatch-secret": SECRET },
    body: "{}",
  });
}

Deno.test("web push: the message v 1 reaches the browser, with the headers of the contract", async () => {
  const b = await browser("https://fcm.googleapis.com/fcm/send/a");
  const { deps: d, finished, targets, calls } = deps([webItem([b.target])]);
  const response = await handleDispatch(request(), d);
  deepStrictEqual(await response.json(), { sent: 1, failed: 0, skipped: 0 });
  deepStrictEqual(finished, [{ id: DELIVERY, status: "sent", code: undefined }]);
  deepStrictEqual(targets, [["sub-a", "sent"]]);
  strictEqual(calls.length, 1);
  strictEqual(calls[0].url, "https://fcm.googleapis.com/fcm/send/a");
  const headers = calls[0].init.headers as Record<string, string>;
  // TTL up to the start: 29 h 30 min.
  strictEqual(headers["TTL"], String(29 * 3600 + 30 * 60));
  strictEqual(headers["Urgency"], "high");
  strictEqual(headers["Content-Encoding"], "aes128gcm");
  strictEqual(headers["Topic"], DELIVERY.replaceAll("-", ""));
  ok(headers["Authorization"].startsWith("vapid t="));
  deepStrictEqual(await open(calls[0].init.body as Uint8Array<ArrayBuffer>, b), {
    v: 1,
    kind: "establishment_new_appointment",
    establishment_id: SALON,
    appointment_id: APPOINTMENT,
    starts_at: STARTS_AT,
    time_zone: "America/Sao_Paulo",
    service_name: "Escova",
  });
});

Deno.test("web push: 404 and 410 delete the subscription; one browser that received is enough", async () => {
  const a = await browser("https://fcm.googleapis.com/fcm/send/a");
  const b = await browser("https://fcm.googleapis.com/fcm/send/b");
  const c = await browser("https://fcm.googleapis.com/fcm/send/c");
  const status: Record<string, number> = { a: 410, b: 201, c: 404 };
  const { deps: d, finished, targets } = deps(
    [webItem([a.target, b.target, c.target])],
    (url) => new Response(null, { status: status[url.slice(-1)] }),
  );
  await handleDispatch(request(), d);
  deepStrictEqual(finished.map((f) => f.status), ["sent"]);
  deepStrictEqual(sorted(targets), [["sub-a", "gone"], ["sub-b", "sent"], ["sub-c", "gone"]]);
});

Deno.test("web push: a 429 or 5xx with no browser received fails with the retried code", async () => {
  const a = await browser("https://fcm.googleapis.com/fcm/send/a");
  const b = await browser("https://fcm.googleapis.com/fcm/send/b");
  const status: Record<string, number> = { a: 410, b: 503 };
  const { deps: d, finished, targets } = deps(
    [webItem([a.target, b.target])],
    (url) => new Response(null, { status: status[url.slice(-1)] }),
  );
  await handleDispatch(request(), d);
  deepStrictEqual(finished.map((f) => [f.status, f.code]), [["failed", "web_push_5xx"]]);
  deepStrictEqual(sorted(targets), [["sub-a", "gone"], ["sub-b", "failed"]]);
});

Deno.test("web push: every subscription gone fails with web_push_gone, a network error is retried", async () => {
  const a = await browser("https://fcm.googleapis.com/fcm/send/a");
  const gone = deps([webItem([a.target])], () => new Response(null, { status: 410 }));
  await handleDispatch(request(), gone.deps);
  deepStrictEqual(gone.finished.map((f) => [f.status, f.code]), [["failed", "web_push_gone"]]);
  const down = deps([webItem([a.target])], () => Promise.reject(new TypeError("down")));
  await handleDispatch(request(), down.deps);
  deepStrictEqual(down.finished.map((f) => [f.status, f.code]), [["failed", "web_push_network"]]);
});

Deno.test("web push: the codes of the push service follow the contract", () => {
  strictEqual(webPushCode(201), undefined);
  strictEqual(webPushCode(200), undefined);
  strictEqual(webPushCode(404), "web_push_gone");
  strictEqual(webPushCode(410), "web_push_gone");
  strictEqual(webPushCode(429), "web_push_429");
  strictEqual(webPushCode(500), "web_push_5xx");
  strictEqual(webPushCode(502), "web_push_5xx");
  strictEqual(webPushCode(400), "web_push_4xx");
  strictEqual(webPushCode(403), "web_push_4xx");
  strictEqual(webPushCode(413), "web_push_4xx");
});

Deno.test("web push: without the VAPID secrets it is skipped and nothing is sent", async () => {
  const a = await browser("https://fcm.googleapis.com/fcm/send/a");
  const { deps: d, finished, calls } = deps([webItem([a.target])], undefined, { webPush: false });
  await handleDispatch(request(), d);
  strictEqual(calls.length, 0);
  deepStrictEqual(finished.map((f) => [f.status, f.code]), [["skipped", "not_configured"]]);
});

Deno.test("web push: a broken VAPID key fails every item without a call", async () => {
  const a = await browser("https://fcm.googleapis.com/fcm/send/a");
  const { deps: d, finished, calls } = deps(
    [webItem([a.target]), webItem([a.target], { delivery_id: "d-2" })],
    undefined,
    { privateKey: "broken" },
  );
  await handleDispatch(request(), d);
  strictEqual(calls.length, 0);
  deepStrictEqual(finished.map((f) => f.code), ["web_push_key_invalid", "web_push_key_invalid"]);
});

Deno.test("web push: past start, no subscription or a malformed item never call the service", async () => {
  const a = await browser("https://fcm.googleapis.com/fcm/send/a");
  const past = webItem([a.target]);
  past.web_push_data = { ...past.web_push_data, starts_at: "2026-12-09T11:59:00Z" };
  const malformed = webItem([a.target], { delivery_id: "d-3" });
  malformed.web_push_data = { ...malformed.web_push_data, appointment_id: "not-a-uuid" };
  const { deps: d, finished, calls } = deps([
    past,
    webItem([], { delivery_id: "d-2" }),
    malformed,
  ]);
  await handleDispatch(request(), d);
  strictEqual(calls.length, 0);
  deepStrictEqual(finished.map((f) => [f.status, f.code]), [
    ["skipped", "expired"],
    ["skipped", "no_target"],
    ["failed", "invalid_item"],
  ]);
});

Deno.test("web push: a subscription that is not https fails only itself", async () => {
  const a = await browser("https://fcm.googleapis.com/fcm/send/a");
  const bad = { ...a.target, subscription_id: "sub-x", endpoint: "http://push.example.net/x" };
  const { deps: d, finished, targets, calls } = deps([webItem([bad, a.target])]);
  await handleDispatch(request(), d);
  strictEqual(calls.length, 1);
  deepStrictEqual(sorted(targets), [["sub-a", "sent"], ["sub-x", "failed"]]);
  strictEqual(finished[0].status, "sent");
});

Deno.test("web push: an endpoint off the push services is never called (M3)", async () => {
  const a = await browser("https://fcm.googleapis.com/fcm/send/a");
  const evil = [
    "https://169.254.169.254/latest",
    "https://attacker.test/x",
    "https://fcm.googleapis.com.attacker.test/x",
  ].map((endpoint, i) => ({ ...a.target, subscription_id: `sub-${i}`, endpoint }));
  const { deps: d, finished, targets, calls } = deps([webItem([...evil, a.target])]);
  await handleDispatch(request(), d);
  deepStrictEqual(calls.map((c) => c.url), [a.target.endpoint]);
  deepStrictEqual(
    targets.filter(([, r]) => r === "failed").map(([id]) => id).sort(),
    ["sub-0", "sub-1", "sub-2"],
  );
  strictEqual(finished[0].status, "sent");
  const only = deps([webItem(evil)]);
  await handleDispatch(request(), only.deps);
  strictEqual(only.calls.length, 0);
  deepStrictEqual(only.finished.map((f) => [f.status, f.code]), [[
    "failed",
    "web_push_invalid_target",
  ]]);
});

Deno.test("web push: a redirect is never followed and counts as a failure (M3)", async () => {
  const a = await browser("https://fcm.googleapis.com/fcm/send/a");
  for (const status of [301, 302, 307, 308]) {
    const { deps: d, finished, targets, calls } = deps(
      [webItem([a.target])],
      () => new Response(null, { status, headers: { Location: "http://10.0.0.1/admin" } }),
    );
    await handleDispatch(request(), d);
    strictEqual(calls.length, 1, `${status}: one call, the redirect not followed`);
    strictEqual(calls[0].init.redirect, "manual");
    deepStrictEqual(targets, [["sub-a", "failed"]]);
    deepStrictEqual(finished.map((f) => [f.status, f.code]), [["failed", "web_push_4xx"]]);
  }
  strictEqual(webPushCode(0), "web_push_4xx", "an opaque redirect is a failure too");
});

Deno.test("web push: the browsers of one notice go in parallel, at most 5 at a time", async () => {
  const browsers = await Promise.all(
    Array.from(
      { length: 12 },
      (_, i) => browser(`https://fcm.googleapis.com/fcm/send/${i.toString(36)}`),
    ),
  );
  let open = 0;
  let peak = 0;
  const { deps: d, finished, targets } = deps(
    [webItem(browsers.map((b) => b.target))],
    async () => {
      open++;
      peak = Math.max(peak, open);
      await new Promise((resolve) => setTimeout(resolve, 5));
      open--;
      return new Response(null, { status: 201 });
    },
  );
  await handleDispatch(request(), d);
  strictEqual(WEB_PUSH_CONCURRENCY, 5);
  strictEqual(peak, 5, "five at the same time, never more");
  strictEqual(targets.length, 12);
  ok(targets.every(([, r]) => r === "sent"));
  strictEqual(finished[0].status, "sent");
});

Deno.test("mapWithLimit keeps the order of the items and handles an empty list", async () => {
  deepStrictEqual(await mapWithLimit([], 5, (n: number) => Promise.resolve(n)), []);
  const delays = [30, 5, 20, 1, 10, 2, 8];
  const out = await mapWithLimit(delays, 3, async (ms) => {
    await new Promise((resolve) => setTimeout(resolve, ms));
    return ms * 2;
  });
  deepStrictEqual(out, delays.map((ms) => ms * 2));
});

Deno.test("web push: a failure to write a subscription back does not change the outcome", async () => {
  const a = await browser("https://fcm.googleapis.com/fcm/send/a");
  const { deps: d, finished } = deps([webItem([a.target])], undefined, {
    targetFinishFails: true,
  });
  const logged = await capture(() => handleDispatch(request(), d));
  strictEqual(finished[0].status, "sent");
  ok(logged.includes("dispatch_web_push_target_finish_failed"));
});

Deno.test("web push: the log and Sentry carry only the delivery id and the code", async () => {
  const a = await browser("https://fcm.googleapis.com/fcm/send/a");
  const sentry = fakeSentryFetch();
  const { deps: d } = deps(
    [webItem([a.target], { attempts: 5 })],
    () => new Response(null, { status: 503 }),
  );
  d.reporter = createReporter({ dsn: "https://k@o0.ingest.sentry.io/1", fetch: sentry.fetch });
  const logged = await capture(() => handleDispatch(request(), d));
  const sent = JSON.stringify(sentry.events);
  for (
    const secret of [
      a.target.endpoint,
      a.target.p256dh,
      a.target.auth,
      SALON,
      APPOINTMENT,
      CLIENT_DECOY,
      PHONE_DECOY,
      "Escova",
      VAPID_PRIVATE,
    ]
  ) {
    ok(!logged.includes(secret), `the log must not carry ${secret}`);
    ok(!sent.includes(secret), `Sentry must not get ${secret}`);
  }
  ok(logged.includes(DELIVERY) && logged.includes("web_push_5xx"));
  ok(sent.includes("web_push_5xx"), "the last attempt goes to Sentry");
});

Deno.test("contract: the web push item keeps its shape and is refused without a field", () => {
  const good = webItem([{
    subscription_id: "s",
    endpoint: "https://x.test/a",
    p256dh: "p",
    auth: "a",
  }]);
  ok(webPushItemSchema.safeParse(good).success);
  for (const field of ["kind", "establishment_id", "appointment_id", "starts_at", "time_zone"]) {
    const data = { ...good.web_push_data };
    delete data[field];
    ok(!webPushItemSchema.safeParse({ ...good, web_push_data: data }).success, `without ${field}`);
  }
  const other = { ...good, web_push_data: { ...good.web_push_data, kind: "appointment_reminder" } };
  ok(!webPushItemSchema.safeParse(other).success, "only the two notices of the salon");
});

async function capture(fn: () => Promise<unknown>): Promise<string> {
  const original = console.log;
  const lines: string[] = [];
  console.log = (...args: unknown[]) => lines.push(args.map(String).join(" "));
  try {
    await fn();
  } finally {
    console.log = original;
  }
  return lines.join("\n");
}
