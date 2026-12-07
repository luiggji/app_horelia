// deno test for dispatch-notifications (contracts/avisos-e-tarefas.md and
// envio-push-e-sentry.md). The database, Resend and Google are fakes; the
// console is spied on so no e-mail, name, note, key or device token ever
// reaches the log.
import { deepStrictEqual, ok, strictEqual } from "node:assert/strict";
import {
  DeliveryGoneError,
  type DeliveryItem,
  type DispatchConfig,
  type DispatchDeps,
  type FinishStatus,
  handleDispatch,
  MIN_SECRET_LENGTH,
  pushItemSchema,
  RESEND_URL,
} from "./handler.ts";
import pushFixture from "../../tests/fixtures/rpc/claim_notification_deliveries.push.json" with {
  type: "json",
};
import invitationFixture from "../../tests/fixtures/rpc/claim_notification_deliveries.review_invitation.json" with {
  type: "json",
};
// Written by the local database (testdata/capture_salon_notices.sh) until
// supabase/tests/fixtures/generate.sh writes the notices of spec 008.
import salonNoticesFixture from "./testdata/claim_notification_deliveries.salon_notices.json" with {
  type: "json",
};
import { fakeSentryFetch } from "../_shared/fake_sentry.ts";
import { createReporter, type Reporter } from "../_shared/sentry.ts";
import { FcmClient, type PushSender } from "./push/fcm.ts";
import { fakeGoogle, testServiceAccount } from "./push/fake_fcm.ts";
import { templates } from "./templates/mod.ts";

const SECRET = "test-dispatch-secret-0123456789abcdef";
const RESEND_KEY = "re_" + "fake".repeat(6);
const EMAIL = "cliente.ficticia@example.com";
// Neutral decoys: fictional text that must never reach an e-mail or the log.
const NOTE_DECOY = "RECADO_ISCA_7f3a";
const REASON_DECOY = "MOTIVO_ISCA_2b9c";
const CLIENT_NAME_DECOY = "CLIENTE_ISCA_4d1e";

interface Finished {
  deliveryId: string;
  status: FinishStatus;
  providerId?: string;
  errorCode?: string;
}

function item(id: string, overrides: Partial<DeliveryItem> = {}): DeliveryItem {
  return {
    delivery_id: id,
    channel: "email",
    kind: "appointment_confirmed",
    audience: "client",
    to: EMAIL,
    payload: {
      establishment_name: "Studio Bela Flor",
      services: ["Escova"],
      professionals: "Ana Paula",
      starts_at: "2026-11-27T18:00:00Z",
      // Never in a template, even if a payload brought it.
      note: NOTE_DECOY,
      reason: REASON_DECOY,
    },
    timezone: "America/Sao_Paulo",
    ...overrides,
  };
}

function fakeDeps(
  items: DeliveryItem[],
  options: {
    config?: DispatchConfig;
    respond?: (init?: RequestInit) => Response | Promise<Response>;
    finishFails?: boolean;
    /** Ids the fake database no longer has: finish answers not_found. */
    finishGone?: string[];
    claimFailsAt?: number;
    push?: PushSender;
    now?: () => number;
    forgetFails?: boolean;
    targetFinishFails?: boolean;
    reporter?: Reporter;
  } = {},
) {
  const finished: Finished[] = [];
  const forgotten: string[] = [];
  const targets: Array<{ subscriptionId: string; result: string }> = [];
  const calls: Array<{ url: string; init?: RequestInit }> = [];
  const claims: number[] = [];
  // The queue of the fake database: a claimed item leaves it.
  const queue = [...items];
  const deps: DispatchDeps = {
    config: options.config ??
      {
        dispatchSecret: SECRET,
        resend: { apiKey: RESEND_KEY, from: "Horélia <avisos@horelia.test>" },
      },
    store: {
      claim(limit: number) {
        claims.push(limit);
        if (options.claimFailsAt === claims.length) {
          return Promise.reject(new Error("db down"));
        }
        return Promise.resolve(queue.splice(0, limit));
      },
      finish(deliveryId, status, providerId, errorCode) {
        if (options.finishFails) {
          return Promise.reject(new Error("db down"));
        }
        if (options.finishGone?.includes(deliveryId)) {
          return Promise.reject(new DeliveryGoneError());
        }
        finished.push({ deliveryId, status, providerId, errorCode });
        return Promise.resolve();
      },
      forgetDevice(deviceId) {
        if (options.forgetFails) {
          return Promise.reject(new Error("db down"));
        }
        forgotten.push(deviceId);
        return Promise.resolve();
      },
      finishWebPushTarget(subscriptionId, result) {
        if (options.targetFinishFails) {
          return Promise.reject(new Error("db down"));
        }
        targets.push({ subscriptionId, result });
        return Promise.resolve();
      },
    },
    push: options.push,
    now: options.now,
    reporter: options.reporter,
    fetch: ((input: string | URL | Request, init?: RequestInit) => {
      calls.push({ url: String(input), init });
      return Promise.resolve(
        options.respond
          ? options.respond(init)
          : new Response(JSON.stringify({ id: "re_msg_1" }), { status: 200 }),
      );
    }) as typeof fetch,
  };
  return { deps, finished, calls, claims, queue, forgotten, targets };
}

function request(body: unknown = {}, secret: string | null = SECRET, method = "POST"): Request {
  const headers = new Headers({ "Content-Type": "application/json" });
  if (secret !== null) {
    headers.set("x-horelia-dispatch-secret", secret);
  }
  return new Request("http://localhost/dispatch-notifications", {
    method,
    headers,
    body: method === "POST" ? (typeof body === "string" ? body : JSON.stringify(body)) : undefined,
  });
}

/** Runs fn with console.log captured; returns everything that was logged. */
async function captureLog(fn: () => Promise<unknown>): Promise<string> {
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

Deno.test("without the secret, or with a wrong one, answers 401 and claims nothing", async () => {
  const { deps, claims } = fakeDeps([item("d1")]);
  strictEqual((await handleDispatch(request({}, null), deps)).status, 401);
  strictEqual(
    (await handleDispatch(request({}, "wrong-secret-0123456789abcdef0123456"), deps)).status,
    401,
  );
  strictEqual(claims.length, 0);
});

Deno.test("a missing or short secret in the project fails closed", async () => {
  const { deps } = fakeDeps([], { config: { dispatchSecret: "x".repeat(MIN_SECRET_LENGTH - 1) } });
  strictEqual((await handleDispatch(request(), deps)).status, 500);
});

Deno.test("the body is checked by zod: limit from 1 to 50, nothing else", async () => {
  const { deps, claims } = fakeDeps([]);
  strictEqual((await handleDispatch(request({ limit: 0 }), deps)).status, 400);
  strictEqual((await handleDispatch(request({ limit: 51 }), deps)).status, 400);
  strictEqual((await handleDispatch(request({ other: 1 }), deps)).status, 400);
  strictEqual((await handleDispatch(request("not json"), deps)).status, 400);
  strictEqual(claims.length, 0, "an invalid body claims nothing");
  strictEqual((await handleDispatch(request({}), deps)).status, 200);
  strictEqual((await handleDispatch(request({}, SECRET, "GET"), deps)).status, 405);
});

Deno.test("deliveries are claimed one at a time, up to the limit (20 by default)", async () => {
  const many = Array.from({ length: 25 }, (_, i) => item(`d${i}`));
  const byDefault = fakeDeps(many);
  deepStrictEqual(await (await handleDispatch(request(), byDefault.deps)).json(), {
    sent: 20,
    failed: 0,
    skipped: 0,
  });
  deepStrictEqual(byDefault.claims, Array(20).fill(1));
  strictEqual(byDefault.queue.length, 5, "the rest stays in the queue");

  const limited = fakeDeps(many);
  await handleDispatch(request({ limit: 3 }), limited.deps);
  deepStrictEqual(limited.finished.map((f) => f.deliveryId), ["d0", "d1", "d2"]);

  const short = fakeDeps([item("a"), item("b")]);
  await handleDispatch(request(), short.deps);
  deepStrictEqual(short.claims, [1, 1, 1], "an empty claim ends the run");
});

Deno.test("a claim that fails answers 500 at first, and later ends the run with what was done", async () => {
  const first = fakeDeps([item("a")], { claimFailsAt: 1 });
  strictEqual((await handleDispatch(request(), first.deps)).status, 500);
  const later = fakeDeps([item("a"), item("b")], { claimFailsAt: 2 });
  const response = await handleDispatch(request(), later.deps);
  strictEqual(response.status, 200);
  deepStrictEqual(await response.json(), { sent: 1, failed: 0, skipped: 0 });
});

Deno.test("an e-mail goes to Resend with the delivery id as the idempotency key", async () => {
  const { deps, finished, calls } = fakeDeps([item("d1")]);
  const response = await handleDispatch(request({ limit: 5 }), deps);
  deepStrictEqual(await response.json(), { sent: 1, failed: 0, skipped: 0 });
  strictEqual(calls.length, 1);
  strictEqual(calls[0].url, RESEND_URL);
  const headers = new Headers(calls[0].init?.headers);
  strictEqual(headers.get("Idempotency-Key"), "d1");
  strictEqual(headers.get("Authorization"), `Bearer ${RESEND_KEY}`);
  const body = JSON.parse(String(calls[0].init?.body));
  deepStrictEqual(body.to, [EMAIL]);
  ok(
    body.text.includes(
      "Escova com Ana Paula, sexta-feira, 27 de novembro, às 15:00 · Studio Bela Flor.",
    ),
  );
  ok(body.text.includes("às 15:00"), "the hour is in the time zone of the salon");
  deepStrictEqual(finished, [{
    deliveryId: "d1",
    status: "sent",
    providerId: "re_msg_1",
    errorCode: undefined,
  }]);
});

Deno.test("each refusal of Resend gets its own code; only 400 and 422 are final", async () => {
  const cases = [
    [401, "resend_auth"],
    [403, "resend_auth"],
    [409, "resend_conflict"],
    [429, "resend_429"],
    [500, "resend_5xx"],
    [503, "resend_5xx"],
    [400, "resend_4xx"],
    [422, "resend_4xx"],
  ] as const;
  for (const [status, code] of cases) {
    const { deps, finished } = fakeDeps([item("d1")], {
      respond: () => new Response("{}", { status }),
    });
    await handleDispatch(request(), deps);
    deepStrictEqual(finished, [{
      deliveryId: "d1",
      status: "failed",
      providerId: undefined,
      errorCode: code,
    }], `HTTP ${status}`);
  }
});

Deno.test("an error of the provider stops the run: the next deliveries are not claimed", async () => {
  const wide: Array<[string, () => Promise<Response>]> = [
    ["resend_auth", () => Promise.resolve(new Response("{}", { status: 401 }))],
    ["resend_auth", () => Promise.resolve(new Response("{}", { status: 403 }))],
    ["resend_429", () => Promise.resolve(new Response("{}", { status: 429 }))],
    ["resend_5xx", () => Promise.resolve(new Response("{}", { status: 502 }))],
    ["resend_network", () => Promise.reject(new TypeError("connection refused"))],
  ];
  for (const [code, respond] of wide) {
    const { deps, finished, calls, claims, queue } = fakeDeps(
      [item("a"), item("b"), item("c")],
      { respond },
    );
    const response = await handleDispatch(request(), deps);
    strictEqual(response.status, 200);
    deepStrictEqual(await response.json(), { sent: 0, failed: 1, skipped: 0, stopped: code });
    strictEqual(calls.length, 1, `${code}: one call to Resend`);
    deepStrictEqual(claims, [1], `${code}: one claim`);
    deepStrictEqual(finished.map((f) => [f.deliveryId, f.errorCode]), [["a", code]]);
    deepStrictEqual(
      queue.map((q) => q.delivery_id),
      ["b", "c"],
      `${code}: the others keep their attempts`,
    );
  }
});

Deno.test("a refusal of one e-mail (409, 422) does not stop the others", async () => {
  for (const status of [409, 422]) {
    let n = 0;
    const { deps, finished } = fakeDeps([item("a"), item("b")], {
      respond: () => (++n === 1
        ? new Response("{}", { status })
        : new Response('{"id":"x"}', { status: 200 })),
    });
    const body = await (await handleDispatch(request(), deps)).json();
    deepStrictEqual(body, { sent: 1, failed: 1, skipped: 0 }, `HTTP ${status}`);
    deepStrictEqual(finished.map((f) => f.status), ["failed", "sent"]);
  }
});

Deno.test("whatsapp and push are skipped as not configured", async () => {
  const { deps, finished, calls } = fakeDeps([
    item("w", { channel: "whatsapp" }),
    item("p", { channel: "push" }),
  ]);
  await handleDispatch(request(), deps);
  deepStrictEqual(finished.map((f) => [f.status, f.errorCode]), [["skipped", "not_configured"], [
    "skipped",
    "not_configured",
  ]]);
  strictEqual(calls.length, 0);
});

Deno.test("without the Resend secrets nothing is claimed: the deliveries stay queued", async () => {
  const { deps, finished, calls, claims, queue } = fakeDeps([item("e")], {
    config: { dispatchSecret: SECRET },
  });
  let response: Response | undefined;
  const logged = await captureLog(async () => {
    response = await handleDispatch(request(), deps);
  });
  strictEqual(response?.status, 503);
  deepStrictEqual(await response?.json(), { code: "email_not_configured" });
  strictEqual(claims.length, 0);
  strictEqual(finished.length, 0);
  strictEqual(calls.length, 0);
  strictEqual(queue.length, 1);
  ok(logged.includes("dispatch_email_not_configured"), "the log of the run says why");
});

Deno.test("one failure never stops the others", async () => {
  let n = 0;
  const { deps, finished } = fakeDeps([item("a"), item("b"), item("c")], {
    respond: () => (++n === 2
      ? new Response("{}", { status: 422 })
      : new Response('{"id":"x"}', { status: 200 })),
  });
  const response = await handleDispatch(request(), deps);
  deepStrictEqual(await response.json(), { sent: 2, failed: 1, skipped: 0 });
  deepStrictEqual(finished.map((f) => f.status), ["sent", "failed", "sent"]);
});

Deno.test("nothing personal reaches the console, even when writing back fails", async () => {
  const { deps } = fakeDeps([item("d1")], { finishFails: true });
  const logged = await captureLog(() => handleDispatch(request(), deps));
  for (
    const secret of [EMAIL, NOTE_DECOY, REASON_DECOY, "Escova", "Ana Paula", RESEND_KEY, SECRET]
  ) {
    ok(!logged.includes(secret), `the log must not carry ${secret}`);
  }
  ok(logged.includes("dispatch_finish_failed"));
});

Deno.test("no template renders the note, the internal reason or a link into the app", () => {
  const base = item("x").payload;
  const payloads: Record<string, Record<string, unknown>> = {
    waitlist_opening: { ...base, local_date: "2026-11-28", period_label: "manhã" },
    establishment_appointment_rescheduled: {
      ...base,
      old_starts_at: "2026-11-26T18:00:00Z",
      late: true,
    },
    establishment_unclosed_summary: {
      ...base,
      count: 2,
      days_label: "sexta-feira, 27 de novembro",
    },
    appointment_cancelled_by_establishment: { ...base, establishment_whatsapp: "+5543900000001" },
    appointment_reminder: {
      ...base,
      address_line: "Rua das Flores, 100 · Centro",
      ask_attendance: true,
    },
  };
  for (const [kind, render] of Object.entries(templates)) {
    const email = render({
      payload: payloads[kind] ?? base,
      timezone: "America/Sao_Paulo",
      negociosWebUrl: "https://agenda.horelia.test",
    });
    const all = `${email.subject}\n${email.text}\n${email.html}`;
    ok(!all.includes(NOTE_DECOY), `${kind} must not carry the note`);
    ok(!all.includes(REASON_DECOY), `${kind} must not carry the internal reason`);
    ok(!all.includes("horelia://"), `${kind} must not link into the app`);
    ok(email.subject.length > 0 && email.text.length > 0, `${kind} has a subject and a text`);
  }
  const toSalon = templates.establishment_new_appointment({
    payload: { ...base, client_name: CLIENT_NAME_DECOY },
    timezone: "America/Sao_Paulo",
  });
  ok(toSalon.text.includes("Escova com Ana Paula"), "the e-mail to the salon was rendered");
  ok(
    !`${toSalon.subject}\n${toSalon.text}\n${toSalon.html}`.includes(CLIENT_NAME_DECOY),
    "the e-mail to the salon has no name of the client (P9), even if the payload brought it",
  );
  ok(
    templates.appointment_reminder({
      payload: payloads.appointment_reminder,
      timezone: "America/Sao_Paulo",
    }).text
      .includes("Você vem?"),
  );
});

Deno.test("text from the salon is escaped in the HTML of every template", () => {
  const hostile = `<script>alert("x")</script> & "Bela"`;
  const base = { ...item("x").payload, establishment_name: hostile, professionals: hostile };
  for (const [kind, render] of Object.entries(templates)) {
    const { html } = render({ payload: base, timezone: "America/Sao_Paulo" });
    ok(!html.includes("<script>"), `${kind} must escape markup`);
    ok(!html.includes('"Bela"'), `${kind} must escape quotes`);
  }
  const { html } = templates.appointment_confirmed({
    payload: base,
    timezone: "America/Sao_Paulo",
  });
  ok(html.includes("&lt;script&gt;alert(&quot;x&quot;)&lt;/script&gt; &amp; &quot;Bela&quot;"));
});

// ---------------------------------------------------------------- push --

const NOW = Date.UTC(2026, 12 - 1, 4, 12, 0, 0);
const TOKEN_A = "fake-device-token-A-" + "x".repeat(40);
const TOKEN_B = "fake-device-token-B-" + "y".repeat(40);
const SALON_DECOY = "SALAO_ISCA_9e8d";

function pushItem(id: string, overrides: Partial<DeliveryItem> = {}): DeliveryItem {
  return {
    delivery_id: id,
    channel: "push",
    kind: "appointment_reminder",
    audience: "client",
    to: null,
    payload: null as unknown as Record<string, unknown>,
    timezone: "America/Sao_Paulo",
    attempts: 0,
    devices: [
      { device_id: "dev-a", token: TOKEN_A },
      { device_id: "dev-b", token: TOKEN_B },
    ],
    push: {
      notification_id: `n-${id}`,
      kind: "appointment_reminder",
      establishment_name: SALON_DECOY,
      timezone: "America/Sao_Paulo",
      starts_at: "2026-12-05T12:00:00Z",
      appointment_id: "a-1",
      ask_attendance: true,
      expires_at: "2026-12-05T12:00:00Z",
    },
    ...overrides,
  };
}

const unregistered = () =>
  Response.json({
    error: { code: 404, status: "NOT_FOUND", details: [{ errorCode: "UNREGISTERED" }] },
  }, { status: 404 });

/** A real FcmClient against a fake Google, answering per device token. */
async function pushVia(answer: (token: string) => Response | Promise<Response>) {
  const account = await testServiceAccount();
  const google = fakeGoogle({ send: (body) => answer(body.message.token) });
  const client = new FcmClient({
    serviceAccount: account.json,
    fetch: google.fetch,
    now: () => NOW,
  });
  return { client, google };
}

Deno.test("push: one device receives and the other is gone: sent, and only the gone one is forgotten", async () => {
  const { client, google } = await pushVia((token) =>
    token === TOKEN_A ? unregistered() : Response.json({ name: "projects/p/messages/m-b" })
  );
  const { deps, finished, forgotten } = fakeDeps([pushItem("p1")], {
    push: client,
    now: () => NOW,
  });
  const body = await (await handleDispatch(request(), deps)).json();
  deepStrictEqual(body, { sent: 1, failed: 0, skipped: 0 });
  deepStrictEqual(finished, [{
    deliveryId: "p1",
    status: "sent",
    providerId: "projects/p/messages/m-b",
    errorCode: undefined,
  }]);
  deepStrictEqual(forgotten, ["dev-a"]);
  strictEqual(google.sends.length, 2, "one message per device");
  deepStrictEqual(google.sends.map((s) => s.body.message.data.device_id), ["dev-a", "dev-b"]);
});

Deno.test("push: the first device that received gives the provider id", async () => {
  let n = 0;
  const { client } = await pushVia(() => Response.json({ name: `m${++n}` }));
  const { deps, finished, forgotten } = fakeDeps([pushItem("p1")], {
    push: client,
    now: () => NOW,
  });
  await handleDispatch(request(), deps);
  strictEqual(finished[0].providerId, "m1");
  deepStrictEqual(forgotten, []);
});

Deno.test("push: every device gone: failed with fcm_unregistered, all forgotten", async () => {
  const { client } = await pushVia(() => unregistered());
  const { deps, finished, forgotten } = fakeDeps([pushItem("p1")], {
    push: client,
    now: () => NOW,
  });
  await handleDispatch(request(), deps);
  deepStrictEqual(finished.map((f) => [f.status, f.errorCode]), [["failed", "fcm_unregistered"]]);
  deepStrictEqual(forgotten, ["dev-a", "dev-b"]);
});

Deno.test("push: a 5xx with a gone device fails with the retried code and forgets the gone one", async () => {
  const { client } = await pushVia((token) =>
    token === TOKEN_A ? unregistered() : new Response("{}", { status: 503 })
  );
  const { deps, finished, forgotten } = fakeDeps([pushItem("p1")], {
    push: client,
    now: () => NOW,
  });
  await handleDispatch(request(), deps);
  deepStrictEqual(finished.map((f) => [f.status, f.errorCode]), [["failed", "fcm_5xx"]]);
  deepStrictEqual(forgotten, ["dev-a"]);
});

Deno.test("push: a final refusal on every device fails with the first final code", async () => {
  const { client } = await pushVia((token) =>
    token === TOKEN_A
      ? Response.json({ error: { details: [{ fieldViolations: [{ field: "message.data" }] }] } }, {
        status: 400,
      })
      : unregistered()
  );
  const { deps, finished, forgotten } = fakeDeps([pushItem("p1")], {
    push: client,
    now: () => NOW,
  });
  await handleDispatch(request(), deps);
  deepStrictEqual(finished.map((f) => [f.status, f.errorCode]), [["failed", "fcm_invalid"]]);
  deepStrictEqual(forgotten, ["dev-b"]);
});

Deno.test("push: an error of the whole push provider never holds the e-mails of the run", async () => {
  const { client, google } = await pushVia(() => new Response("{}", { status: 500 }));
  const { deps, finished, calls } = fakeDeps(
    [pushItem("p1"), item("e1"), pushItem("p2"), item("e2")],
    { push: client, now: () => NOW },
  );
  const body = await (await handleDispatch(request(), deps)).json();
  deepStrictEqual(body, { sent: 2, failed: 2, skipped: 0, push_stopped: "fcm_5xx" });
  deepStrictEqual(finished.map((f) => [f.deliveryId, f.status, f.errorCode]), [
    ["p1", "failed", "fcm_5xx"],
    ["e1", "sent", undefined],
    ["p2", "failed", "fcm_5xx"],
    ["e2", "sent", undefined],
  ]);
  strictEqual(google.sends.length, 2, "the second push is not sent again to a failing provider");
  strictEqual(calls.length, 2, "both e-mails went to Resend");
});

Deno.test("push: without access to FCM the other devices are not tried", async () => {
  const account = await testServiceAccount();
  const google = fakeGoogle({ token: () => new Response("{}", { status: 400 }) });
  const client = new FcmClient({ serviceAccount: account.json, fetch: google.fetch });
  const { deps, finished } = fakeDeps([pushItem("p1")], { push: client, now: () => NOW });
  await handleDispatch(request(), deps);
  deepStrictEqual(finished.map((f) => [f.status, f.errorCode]), [["failed", "fcm_auth"]]);
  strictEqual(google.tokenCalls.length, 1);
  strictEqual(google.sends.length, 0);
});

Deno.test("push: without FCM_SERVICE_ACCOUNT it is skipped as not configured, and e-mail goes", async () => {
  const { deps, finished, calls } = fakeDeps([pushItem("p1"), item("e1")], { now: () => NOW });
  const body = await (await handleDispatch(request(), deps)).json();
  deepStrictEqual(body, { sent: 1, failed: 0, skipped: 1 });
  deepStrictEqual(finished.map((f) => [f.deliveryId, f.status, f.errorCode]), [
    ["p1", "skipped", "not_configured"],
    ["e1", "sent", undefined],
  ]);
  strictEqual(calls.length, 1);
});

Deno.test("push: a ttl of 0 is skipped as expired and nothing is sent", async () => {
  const { client, google } = await pushVia(() => Response.json({ name: "m" }));
  const late = pushItem("p1");
  late.push = { ...late.push, expires_at: "2026-12-04T12:00:00Z" };
  const { deps, finished } = fakeDeps([late], { push: client, now: () => NOW });
  await handleDispatch(request(), deps);
  deepStrictEqual(finished.map((f) => [f.status, f.errorCode]), [["skipped", "expired"]]);
  strictEqual(google.sends.length, 0);
});

Deno.test("push: no device is skipped; a malformed item fails as invalid_item", async () => {
  const { client, google } = await pushVia(() => Response.json({ name: "m" }));
  const noDevice = pushItem("p1", { devices: [] });
  const malformed = pushItem("p2", { devices: undefined });
  const { deps, finished } = fakeDeps([noDevice, malformed], { push: client, now: () => NOW });
  await handleDispatch(request(), deps);
  deepStrictEqual(finished.map((f) => [f.deliveryId, f.status, f.errorCode]), [
    ["p1", "skipped", "no_device"],
    ["p2", "failed", "invalid_item"],
  ]);
  strictEqual(google.sends.length, 0);
});

Deno.test("push: a failure to forget a device does not change the outcome", async () => {
  const { client } = await pushVia((token) =>
    token === TOKEN_A ? unregistered() : Response.json({ name: "m" })
  );
  const { deps, finished } = fakeDeps([pushItem("p1")], {
    push: client,
    now: () => NOW,
    forgetFails: true,
  });
  await handleDispatch(request(), deps);
  deepStrictEqual(finished.map((f) => f.status), ["sent"]);
});

Deno.test("push: the console never gets a device token, the text of a notice or an e-mail", async () => {
  const { client } = await pushVia((token) =>
    token === TOKEN_A ? unregistered() : new Response("{}", { status: 500 })
  );
  const { deps } = fakeDeps([pushItem("p1"), item("e1")], {
    push: client,
    now: () => NOW,
    forgetFails: true,
  });
  const logged = await captureLog(() => handleDispatch(request(), deps));
  for (const secret of [TOKEN_A, TOKEN_B, SALON_DECOY, EMAIL, "ya29.", "dev-a", "dev-b"]) {
    ok(!logged.includes(secret), `the log must not carry ${secret}`);
  }
  ok(logged.includes("dispatch_forget_failed"));
});

// -------------------------------------------------------------- sentry --

const DSN = "https://publickey@o0.ingest.sentry.test/1";

function sentryOn() {
  const sentry = fakeSentryFetch();
  return {
    sentry,
    reporter: createReporter({ dsn: DSN, environment: "staging", fetch: sentry.fetch }),
  };
}

function codes(events: Array<Record<string, unknown>>): string[] {
  return events.map((e) => {
    const tags = e.tags as Record<string, string>;
    return `${tags.step}:${tags.code}`;
  });
}

Deno.test("sentry: fcm_auth goes at any attempt, with the delivery id and nothing personal", async () => {
  const { sentry, reporter } = sentryOn();
  const account = await testServiceAccount();
  const google = fakeGoogle({ token: () => new Response("{}", { status: 401 }) });
  const client = new FcmClient({ serviceAccount: account.json, fetch: google.fetch });
  const { deps } = fakeDeps([pushItem("p1"), pushItem("p2")], {
    push: client,
    now: () => NOW,
    reporter,
  });
  await handleDispatch(request(), deps);
  deepStrictEqual(codes(sentry.events), ["push:fcm_auth"], "once per (fn, step, code) in a run");
  deepStrictEqual(sentry.events[0].tags, {
    fn: "dispatch-notifications",
    step: "push",
    code: "fcm_auth",
    deliveryId: "p1",
  });
  const all = sentry.raw.join("\n");
  for (const secret of [TOKEN_A, TOKEN_B, SALON_DECOY, EMAIL, "dev-a"]) {
    ok(!all.includes(secret), `Sentry must not get ${secret}`);
  }
});

Deno.test("sentry: a retried code goes only at the last attempt", async () => {
  for (const [attempts, expected] of [[0, []], [4, []], [5, ["push:fcm_5xx"]]] as const) {
    const { sentry, reporter } = sentryOn();
    const { client } = await pushVia(() => new Response("{}", { status: 503 }));
    const { deps } = fakeDeps([pushItem("p1", { attempts })], {
      push: client,
      now: () => NOW,
      reporter,
    });
    await handleDispatch(request(), deps);
    deepStrictEqual(codes(sentry.events), expected, `attempts ${attempts}`);
  }
  const { sentry, reporter } = sentryOn();
  const { deps } = fakeDeps([item("e1", { attempts: 5 })], {
    respond: () => new Response("{}", { status: 500 }),
    reporter,
  });
  await handleDispatch(request(), deps);
  deepStrictEqual(codes(sentry.events), ["email:resend_5xx"]);
});

Deno.test("sentry: a final code goes at once, but a gone device never does", async () => {
  const invalid = sentryOn();
  const { client } = await pushVia(() =>
    Response.json({ error: { details: [{ fieldViolations: [{ field: "message.data" }] }] } }, {
      status: 400,
    })
  );
  await handleDispatch(
    request(),
    fakeDeps([pushItem("p1")], { push: client, now: () => NOW, reporter: invalid.reporter }).deps,
  );
  deepStrictEqual(codes(invalid.sentry.events), ["push:fcm_invalid"]);

  const gone = sentryOn();
  const goneClient = (await pushVia(() => unregistered())).client;
  await handleDispatch(
    request(),
    fakeDeps([pushItem("p1", { attempts: 5 })], {
      push: goneClient,
      now: () => NOW,
      reporter: gone.reporter,
    }).deps,
  );
  strictEqual(gone.sentry.events.length, 0);

  const refused = sentryOn();
  await handleDispatch(
    request(),
    fakeDeps([item("e1")], {
      respond: () => new Response("{}", { status: 422 }),
      reporter: refused.reporter,
    }).deps,
  );
  deepStrictEqual(codes(refused.sentry.events), ["email:resend_4xx"]);
});

Deno.test("sentry: what works, skips or is retried early sends nothing", async () => {
  const { sentry, reporter } = sentryOn();
  const { client } = await pushVia(() => Response.json({ name: "m" }));
  const late = pushItem("p2");
  late.push = { ...late.push, expires_at: "2026-12-01T00:00:00Z" };
  const { deps } = fakeDeps(
    [pushItem("p1"), late, item("e1"), item("w1", { channel: "whatsapp" })],
    { push: client, now: () => NOW, reporter },
  );
  await handleDispatch(request(), deps);
  strictEqual(sentry.events.length, 0);
});

Deno.test("sentry: an unexpected exception goes with its type and a clean message", async () => {
  const { sentry, reporter } = sentryOn();
  const throwing: PushSender = {
    send: () => Promise.reject(new RangeError(`bad token ${TOKEN_A} for ${EMAIL}`)),
  };
  const { deps, finished } = fakeDeps([pushItem("p1")], {
    push: throwing,
    now: () => NOW,
    reporter,
  });
  await handleDispatch(request(), deps);
  deepStrictEqual(finished.map((f) => [f.status, f.errorCode]), [["failed", "unexpected"]]);
  deepStrictEqual(codes(sentry.events), ["push:RangeError"]);
  const all = sentry.raw.join("\n");
  ok(!all.includes(TOKEN_A) && !all.includes(EMAIL));
});

Deno.test("sentry: an exception outside a delivery answers 500 and is reported", async () => {
  const { sentry, reporter } = sentryOn();
  const { deps } = fakeDeps([], { reporter });
  // A request whose body cannot be read throws inside the handler.
  const req = request();
  Object.defineProperty(req, "text", { value: () => Promise.reject(new TypeError("stream")) });
  const response = await handleDispatch(req, deps);
  strictEqual(response.status, 500);
  deepStrictEqual(await response.json(), { code: "unexpected" });
  deepStrictEqual(codes(sentry.events), ["run:TypeError"]);
});

Deno.test("sentry: without SENTRY_DSN nothing goes, whatever fails", async () => {
  const sentry = fakeSentryFetch();
  const reporter = createReporter({ dsn: undefined, fetch: sentry.fetch });
  const { client } = await pushVia(() => new Response("{}", { status: 401 }));
  const { deps } = fakeDeps([pushItem("p1", { attempts: 5 }), item("e1")], {
    push: client,
    now: () => NOW,
    reporter,
    respond: () => new Response("{}", { status: 422 }),
  });
  await handleDispatch(request(), deps);
  strictEqual(sentry.raw.length, 0);
});

// ------------------------------------------------- contract (006 T032) --

/** The keys of a push item in the example answer of the 006 database. */
const PUSH_ITEM_KEYS = [
  "attempts",
  "audience",
  "channel",
  "delivery_id",
  "devices",
  "kind",
  "payload",
  "push",
  "timezone",
  "title",
  "to",
];

Deno.test("contract: the push item of claim_notification_deliveries keeps its shape", () => {
  strictEqual(pushFixture.length, 1);
  const fixture = pushFixture[0];
  deepStrictEqual(Object.keys(fixture).sort(), PUSH_ITEM_KEYS);
  deepStrictEqual(Object.keys(fixture.devices[0]).sort(), ["device_id", "token"]);
  deepStrictEqual(Object.keys(fixture.push).sort(), [
    "appointment_id",
    "ask_attendance",
    "establishment_name",
    "expires_at",
    "kind",
    "notification_id",
    "starts_at",
    "timezone",
  ]);
  ok(pushItemSchema.safeParse(fixture).success, "the parser accepts the example answer");
});

Deno.test("contract: the parser refuses the example answer without a required field", () => {
  const fixture = pushFixture[0] as Record<string, unknown>;
  for (const key of ["delivery_id", "channel", "kind", "attempts", "devices", "push"]) {
    const { [key]: _removed, ...rest } = fixture;
    ok(!pushItemSchema.safeParse(rest).success, `without ${key} it is refused`);
  }
  const push = fixture.push as Record<string, unknown>;
  for (const key of ["notification_id", "kind", "expires_at"]) {
    const { [key]: _removed, ...rest } = push;
    ok(!pushItemSchema.safeParse({ ...fixture, push: rest }).success, `without push.${key}`);
  }
  const noToken = { ...fixture, devices: [{ device_id: "d" }] };
  ok(!pushItemSchema.safeParse(noToken).success, "a device without its token is refused");
});

Deno.test("contract: the handler sends the example answer to every device", async () => {
  const { client, google } = await pushVia(() => Response.json({ name: "projects/p/messages/m" }));
  const fixture = pushFixture[0] as unknown as DeliveryItem;
  const { deps, finished, forgotten } = fakeDeps([fixture], { push: client, now: () => NOW });
  const body = await (await handleDispatch(request(), deps)).json();
  deepStrictEqual(body, { sent: 1, failed: 0, skipped: 0 });
  deepStrictEqual(finished.map((f) => [f.deliveryId, f.status]), [[fixture.delivery_id, "sent"]]);
  deepStrictEqual(forgotten, []);
  deepStrictEqual(
    google.sends.map((s) => s.body.message.token),
    fixture.devices!.map((d) => d.token),
  );
  const data = google.sends[0].body.message.data;
  strictEqual(data.notification_id, pushFixture[0].push.notification_id);
  strictEqual(data.appointment_id, pushFixture[0].push.appointment_id);
  strictEqual(data.device_id, fixture.devices![0].device_id);
});

Deno.test("a delivery that no longer exists when writing back is nothing to do", async () => {
  const { sentry, reporter } = sentryOn();
  // A retried code at the last attempt would go to Sentry if the delivery still existed.
  const { client } = await pushVia(() => new Response("{}", { status: 503 }));
  const { deps, finished } = fakeDeps([pushItem("p1", { attempts: 5 }), item("e1")], {
    push: client,
    now: () => NOW,
    reporter,
    finishGone: ["p1"],
  });
  let response: Response | undefined;
  const logged = await captureLog(async () => {
    response = await handleDispatch(request(), deps);
  });
  strictEqual(response!.status, 200);
  deepStrictEqual(await response!.json(), {
    sent: 1,
    failed: 0,
    skipped: 0,
    push_stopped: "fcm_5xx",
  });
  deepStrictEqual(finished.map((f) => f.deliveryId), ["e1"], "the run goes on");
  deepStrictEqual(sentry.events, [], "nothing goes to Sentry");
  ok(logged.includes("dispatch_delivery_gone"));
  ok(!logged.includes("dispatch_finish_failed"));

  const sent = fakeDeps([item("e2")], { finishGone: ["e2"] });
  deepStrictEqual(await (await handleDispatch(request(), sent.deps)).json(), {
    sent: 0,
    failed: 0,
    skipped: 0,
  });
});

// ------------------------------------------------------- spec 007 T058 --

Deno.test("reviews: review_replied has no template: skipped as unknown_kind, nothing sent", async () => {
  const { deps, finished, calls } = fakeDeps([
    item("r1", {
      kind: "review_replied",
      payload: { review_id: "rv-1", establishment_name: "Studio Bela Flor" },
    }),
  ]);
  const body = await (await handleDispatch(request(), deps)).json();
  deepStrictEqual(body, { sent: 0, failed: 0, skipped: 1 });
  deepStrictEqual(finished.map((f) => [f.status, f.errorCode]), [["skipped", "unknown_kind"]]);
  strictEqual(calls.length, 0, "Resend is never called");
});

Deno.test("reviews: the review invitation e-mail goes with the Avaliar link of the client app", async () => {
  const appointment = "53bfef4a-0d8f-4761-aa8e-41f455a53423";
  const invitation = item("i1", {
    kind: "review_invitation",
    payload: {
      appointment_id: appointment,
      establishment_name: "Studio Bela Flor",
      services: ["Manicure em gel"],
      review_deadline: "2027-01-02T03:00:00Z",
      note: NOTE_DECOY,
    },
  });
  const { deps, finished, calls } = fakeDeps([invitation], {
    config: {
      dispatchSecret: SECRET,
      resend: { apiKey: RESEND_KEY, from: "Horélia <avisos@horelia.test>" },
      clienteAppUrl: "https://app.horelia.test",
    },
  });
  await handleDispatch(request(), deps);
  deepStrictEqual(finished.map((f) => f.status), ["sent"]);
  const sent = JSON.parse(String(calls[0].init?.body));
  strictEqual(sent.subject, "Como foi?");
  ok(sent.text.includes(`https://app.horelia.test/appointments/${appointment}/review`));
  ok(!sent.text.includes(NOTE_DECOY) && !sent.html.includes(NOTE_DECOY));
});

Deno.test("reviews: the push of the review invitation is data only, with no service", async () => {
  const { client, google } = await pushVia(() => Response.json({ name: "projects/p/messages/m" }));
  const invitation = pushItem("i1", {
    kind: "review_invitation",
    push: {
      notification_id: "n-i1",
      kind: "review_invitation",
      establishment_name: SALON_DECOY,
      timezone: "America/Sao_Paulo",
      appointment_id: "a-1",
      expires_at: "2026-12-30T03:00:00Z",
      // Never sent, even if the database brought them by mistake (spec 006, Q7).
      services: ["Manicure em gel"],
      service_name: "Manicure em gel",
      professionals: "Ana Paula",
    },
  });
  const { deps, finished } = fakeDeps([invitation], { push: client, now: () => NOW });
  await handleDispatch(request(), deps);
  deepStrictEqual(finished.map((f) => f.status), ["sent"]);
  strictEqual(google.sends.length, 2, "one message per device");
  const message = google.sends[0].body.message as unknown as Record<string, unknown>;
  ok(!("notification" in message), "no notification block: the app shows it");
  deepStrictEqual(message.data, {
    v: "1",
    notification_id: "n-i1",
    kind: "review_invitation",
    establishment_name: SALON_DECOY,
    timezone: "America/Sao_Paulo",
    appointment_id: "a-1",
    expires_at: "2026-12-30T03:00:00Z",
    device_id: "dev-a",
  });
  const android = message.android as Record<string, unknown>;
  strictEqual(android.collapse_key, "n-i1");
  strictEqual(android.ttl, `${(Date.parse("2026-12-30T03:00:00Z") - NOW) / 1000}s`);
});

// ------------------------------------------- contract (spec 007, T060) --

Deno.test("contract: the push of the review invitation keeps its shape", () => {
  strictEqual(invitationFixture.length, 1);
  const fixture = invitationFixture[0];
  deepStrictEqual(Object.keys(fixture).sort(), PUSH_ITEM_KEYS);
  strictEqual(fixture.kind, "review_invitation");
  deepStrictEqual(Object.keys(fixture.devices[0]).sort(), ["device_id", "token"]);
  deepStrictEqual(Object.keys(fixture.push).sort(), [
    "appointment_id",
    "establishment_name",
    "expires_at",
    "kind",
    "notification_id",
    "timezone",
  ]);
  ok(pushItemSchema.safeParse(fixture).success, "the parser accepts the example answer");
  const item = fixture as Record<string, unknown>;
  for (const key of ["delivery_id", "channel", "kind", "attempts", "devices", "push"]) {
    const { [key]: _removed, ...rest } = item;
    ok(!pushItemSchema.safeParse(rest).success, `without ${key} it is refused`);
  }
  for (const key of ["notification_id", "kind", "expires_at"]) {
    const { [key]: _removed, ...rest } = fixture.push as Record<string, unknown>;
    ok(!pushItemSchema.safeParse({ ...item, push: rest }).success, `without push.${key}`);
  }
});

Deno.test("contract: the handler sends the example invitation as data only", async () => {
  const { client, google } = await pushVia(() => Response.json({ name: "projects/p/messages/m" }));
  const fixture = invitationFixture[0] as unknown as DeliveryItem;
  const { deps, finished } = fakeDeps([fixture], { push: client, now: () => NOW });
  const body = await (await handleDispatch(request(), deps)).json();
  deepStrictEqual(body, { sent: 1, failed: 0, skipped: 0 });
  deepStrictEqual(finished.map((f) => [f.deliveryId, f.status]), [[fixture.delivery_id, "sent"]]);
  const message = google.sends[0].body.message as unknown as Record<string, unknown>;
  ok(!("notification" in message), "no notification block: the app shows it");
  const push = invitationFixture[0].push;
  deepStrictEqual(message.data, {
    v: "1",
    notification_id: push.notification_id,
    kind: "review_invitation",
    establishment_name: push.establishment_name,
    timezone: push.timezone,
    appointment_id: push.appointment_id,
    expires_at: push.expires_at,
    device_id: invitationFixture[0].devices[0].device_id,
  });
});

// ------------------------------------------ salon notices (spec 008) --

const SALON_KINDS = [
  "appointment_booked_by_establishment",
  "appointment_rescheduled_by_establishment",
  "client_merge_request",
];
const APPOINTMENT_ID = "2f0d7b5e-6a41-4c1f-9a7e-3b5c2d1e0f11";
const MERGE_REQUEST_ID = "0b6a0c51-3e0e-4d3c-9b71-6a2b1f6f8e10";

/** The push_data of each new kind (contracts/avisos.md), with decoys that never go. */
function salonPush(kind: string): Record<string, unknown> {
  const base = {
    notification_id: `n-${kind}`,
    kind,
    establishment_name: SALON_DECOY,
    timezone: "America/Sao_Paulo",
    // Never sent, even if the database brought them by mistake (FR-026; 006, Q7).
    staff_note: NOTE_DECOY,
    reason: REASON_DECOY,
    client_name: CLIENT_NAME_DECOY,
    services: ["Manicure"],
    professionals: "Juliana",
  };
  return kind === "client_merge_request"
    ? { ...base, merge_request_id: MERGE_REQUEST_ID, expires_at: "2026-12-11T15:00:00Z" }
    : {
      ...base,
      appointment_id: APPOINTMENT_ID,
      starts_at: "2026-12-09T17:00:00Z",
      expires_at: "2026-12-09T17:00:00Z",
    };
}

Deno.test("salon notices: each push is data only, with only the fields of push_data", async () => {
  for (const kind of SALON_KINDS) {
    const { client, google } = await pushVia(() =>
      Response.json({ name: "projects/p/messages/m" })
    );
    const pushed = pushItem(`s-${kind}`, {
      kind,
      devices: [{ device_id: "dev-a", token: TOKEN_A }],
      push: salonPush(kind),
    });
    const { deps, finished } = fakeDeps([pushed], { push: client, now: () => NOW });
    await handleDispatch(request(), deps);
    deepStrictEqual(finished.map((f) => f.status), ["sent"], kind);
    const message = google.sends[0].body.message as unknown as Record<string, unknown>;
    ok(!("notification" in message), `${kind}: no notification block`);
    const ids: Record<string, string> = kind === "client_merge_request"
      ? { merge_request_id: MERGE_REQUEST_ID, expires_at: "2026-12-11T15:00:00Z" }
      : {
        appointment_id: APPOINTMENT_ID,
        starts_at: "2026-12-09T17:00:00Z",
        expires_at: "2026-12-09T17:00:00Z",
      };
    deepStrictEqual(message.data, {
      v: "1",
      notification_id: `n-${kind}`,
      kind,
      establishment_name: SALON_DECOY,
      timezone: "America/Sao_Paulo",
      ...ids,
      device_id: "dev-a",
    }, kind);
  }
});

Deno.test("salon notices: each e-mail goes to Resend with its subject and no decoy", async () => {
  const payloads: Record<string, Record<string, unknown>> = {
    appointment_booked_by_establishment: { appointment_id: APPOINTMENT_ID },
    appointment_rescheduled_by_establishment: {
      appointment_id: APPOINTMENT_ID,
      old_starts_at: "2026-11-26T18:00:00Z",
    },
    client_merge_request: {
      merge_request_id: MERGE_REQUEST_ID,
      completed_count: 6,
      upcoming_count: 1,
      expires_at: "2026-12-11T15:00:00Z",
    },
  };
  const items = SALON_KINDS.map((kind) =>
    item(`e-${kind}`, {
      kind,
      payload: { ...item("x").payload, ...payloads[kind], client_name: CLIENT_NAME_DECOY },
    })
  );
  const { deps, finished, calls } = fakeDeps(items, {
    config: {
      dispatchSecret: SECRET,
      resend: { apiKey: RESEND_KEY, from: "Horélia <avisos@horelia.test>" },
      clienteAppUrl: "https://app.horelia.test",
      negociosWebUrl: "https://agenda.horelia.test",
    },
  });
  await handleDispatch(request(), deps);
  deepStrictEqual(finished.map((f) => f.status), ["sent", "sent", "sent"]);
  const sent = calls.map((c) => JSON.parse(String(c.init?.body)));
  deepStrictEqual(sent.map((s) => s.subject), [
    "Horário marcado pelo salão",
    "Seu horário mudou",
    "Juntar o seu histórico",
  ]);
  ok(sent[0].text.includes(`https://app.horelia.test/appointments/${APPOINTMENT_ID}`));
  ok(sent[1].text.includes(`https://app.horelia.test/appointments/${APPOINTMENT_ID}`));
  ok(sent[2].text.includes(`https://app.horelia.test/merge-requests/${MERGE_REQUEST_ID}`));
  for (const email of sent) {
    const all = `${email.subject}\n${email.text}\n${email.html}`;
    for (const decoy of [NOTE_DECOY, REASON_DECOY, CLIENT_NAME_DECOY]) {
      ok(!all.includes(decoy), `${email.subject} must not carry ${decoy}`);
    }
    ok(!all.includes("agenda.horelia.test"), "a client e-mail never links to the salon agenda");
  }
});

// --------------------------------------- contract (spec 008, T054) --

Deno.test("contract: the push items of the three salon notices keep their shape", () => {
  strictEqual(salonNoticesFixture.length, 3);
  deepStrictEqual(salonNoticesFixture.map((f) => f.kind), SALON_KINDS);
  const pushKeys: Record<string, string[]> = {
    appointment_booked_by_establishment: [
      "appointment_id",
      "establishment_name",
      "expires_at",
      "kind",
      "notification_id",
      "starts_at",
      "timezone",
    ],
    client_merge_request: [
      "establishment_name",
      "expires_at",
      "kind",
      "merge_request_id",
      "notification_id",
      "timezone",
    ],
  };
  pushKeys.appointment_rescheduled_by_establishment = pushKeys.appointment_booked_by_establishment;
  for (const fixture of salonNoticesFixture) {
    deepStrictEqual(Object.keys(fixture).sort(), PUSH_ITEM_KEYS, fixture.kind);
    strictEqual(fixture.push.kind, fixture.kind);
    deepStrictEqual(Object.keys(fixture.push).sort(), pushKeys[fixture.kind], fixture.kind);
    ok(pushItemSchema.safeParse(fixture).success, `${fixture.kind}: the parser accepts it`);
  }
});

Deno.test("contract: each salon notice is refused without a required field", () => {
  for (const fixture of salonNoticesFixture as Array<Record<string, unknown>>) {
    for (const key of ["delivery_id", "channel", "kind", "attempts", "devices", "push"]) {
      const { [key]: _removed, ...rest } = fixture;
      ok(!pushItemSchema.safeParse(rest).success, `${fixture.kind} without ${key}`);
    }
    const push = fixture.push as Record<string, unknown>;
    for (const key of ["notification_id", "kind", "expires_at"]) {
      const { [key]: _removed, ...rest } = push;
      ok(
        !pushItemSchema.safeParse({ ...fixture, push: rest }).success,
        `${fixture.kind} without push.${key}`,
      );
    }
  }
});

Deno.test("contract: the handler sends the three example notices with their ids", async () => {
  const { client, google } = await pushVia(() => Response.json({ name: "projects/p/messages/m" }));
  const fixtures = salonNoticesFixture as unknown as DeliveryItem[];
  const { deps, finished } = fakeDeps(fixtures, { push: client, now: () => NOW });
  const body = await (await handleDispatch(request(), deps)).json();
  deepStrictEqual(body, { sent: 3, failed: 0, skipped: 0 });
  deepStrictEqual(finished.map((f) => f.deliveryId), fixtures.map((f) => f.delivery_id));
  const data = google.sends.map((s) => s.body.message.data);
  strictEqual(data[0].appointment_id, salonNoticesFixture[0].push.appointment_id);
  strictEqual(data[1].starts_at, salonNoticesFixture[1].push.starts_at);
  strictEqual(data[2].merge_request_id, salonNoticesFixture[2].push.merge_request_id);
  strictEqual(data[2].expires_at, salonNoticesFixture[2].push.expires_at);
});

// ---------------------------------------------------------- spec 010 --

const OPS = "caixa.horelia@example.com";
const WEB = "https://negocios.horelia.test";
const INVITATION_ID = "0b8f9c1e-2d3a-4b5c-8d6e-7f8091a2b3c4";

function accessConfig(extra: Partial<DispatchConfig> = {}): DispatchConfig {
  return {
    dispatchSecret: SECRET,
    resend: { apiKey: RESEND_KEY, from: "Horélia <avisos@horelia.test>" },
    negociosWebUrl: WEB,
    horeliaOpsEmail: OPS,
    ...extra,
  };
}

function invitationItem(id: string): DeliveryItem {
  return {
    delivery_id: id,
    channel: "email",
    kind: "invitation_sent",
    audience: "invitee",
    to: EMAIL,
    payload: {
      invitation_id: INVITATION_ID,
      establishment_name: "Studio Bela Flor",
      invited_by_name: "Marta Souza",
      role: "professional",
      expires_at: "2026-12-10T02:30:00Z",
    },
    timezone: "America/Sao_Paulo",
  };
}

function platformItem(id: string, to: string | null = null): DeliveryItem {
  return {
    delivery_id: id,
    channel: "email",
    kind: "establishment_submitted",
    audience: "platform",
    to,
    payload: { establishment_name: "Studio Bela Flor" },
    timezone: "America/Sao_Paulo",
  };
}

function sentBody(call: { init?: RequestInit }) {
  return JSON.parse(String(call.init?.body)) as { to: string[]; subject: string; text: string };
}

Deno.test("access: the invitation goes to its address with the button to the panel", async () => {
  const { deps, finished, calls } = fakeDeps([invitationItem("d-inv")], {
    config: accessConfig(),
  });
  await handleDispatch(request(), deps);
  deepStrictEqual(finished, [{
    deliveryId: "d-inv",
    status: "sent",
    providerId: "re_msg_1",
    errorCode: undefined,
  }]);
  const body = sentBody(calls[0]);
  deepStrictEqual(body.to, [EMAIL]);
  strictEqual(body.subject, "Convite para o Horélia Negócios · Studio Bela Flor");
  ok(body.text.includes(`${WEB}/#/invite/${INVITATION_ID}`));
});

Deno.test("access: without NEGOCIOS_WEB_URL the invitation is skipped and nothing is sent", async () => {
  const { deps, finished, calls } = fakeDeps([invitationItem("d-inv")], {
    config: accessConfig({ negociosWebUrl: undefined }),
  });
  await handleDispatch(request(), deps);
  strictEqual(calls.length, 0);
  deepStrictEqual(finished.map((f) => [f.status, f.errorCode]), [["skipped", "no_link"]]);
});

Deno.test("access: the platform audience goes to HORELIA_OPS_EMAIL, never to the queue's address", async () => {
  const { deps, finished, calls } = fakeDeps([platformItem("d-ops", "outra@example.com")], {
    config: accessConfig(),
  });
  await handleDispatch(request(), deps);
  strictEqual(finished[0].status, "sent");
  deepStrictEqual(sentBody(calls[0]).to, [OPS]);
});

Deno.test("access: without HORELIA_OPS_EMAIL the platform audience is skipped", async () => {
  const { deps, finished, calls } = fakeDeps([platformItem("d-ops"), item("d-client")], {
    config: accessConfig({ horeliaOpsEmail: undefined }),
  });
  await handleDispatch(request(), deps);
  deepStrictEqual(finished.map((f) => [f.deliveryId, f.status, f.errorCode]), [
    ["d-ops", "skipped", "not_configured"],
    ["d-client", "sent", undefined],
  ]);
  strictEqual(calls.length, 1, "the other e-mails still go");
});

Deno.test("access: an e-mail to a client never links to the panel", async () => {
  const { deps, calls } = fakeDeps([item("d-client")], { config: accessConfig() });
  await handleDispatch(request(), deps);
  ok(!sentBody(calls[0]).text.includes(WEB));
});

Deno.test("access: the log never carries the address, the inbox nor the invitation id", async () => {
  const { deps } = fakeDeps([invitationItem("d-inv"), platformItem("d-ops")], {
    config: accessConfig(),
    respond: () => new Response("{}", { status: 422 }),
  });
  const logged = await captureLog(() => handleDispatch(request(), deps));
  for (const secret of [EMAIL, OPS, INVITATION_ID, "Marta Souza", RESEND_KEY]) {
    ok(!logged.includes(secret), `the log must not carry ${secret}`);
  }
  ok(logged.includes("d-inv"));
});
