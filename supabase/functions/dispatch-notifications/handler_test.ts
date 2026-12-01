// deno test for dispatch-notifications (contracts/avisos-e-tarefas.md). The
// database and fetch are fakes; the console is spied on so no e-mail, name,
// note or key ever reaches the log.
import { deepStrictEqual, ok, strictEqual } from "node:assert/strict";
import {
  type DeliveryItem,
  type DispatchConfig,
  type DispatchDeps,
  type FinishStatus,
  handleDispatch,
  MIN_SECRET_LENGTH,
  RESEND_URL,
} from "./handler.ts";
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
    claimFailsAt?: number;
  } = {},
) {
  const finished: Finished[] = [];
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
        finished.push({ deliveryId, status, providerId, errorCode });
        return Promise.resolve();
      },
    },
    fetch: ((input: string | URL | Request, init?: RequestInit) => {
      calls.push({ url: String(input), init });
      return Promise.resolve(
        options.respond
          ? options.respond(init)
          : new Response(JSON.stringify({ id: "re_msg_1" }), { status: 200 }),
      );
    }) as typeof fetch,
  };
  return { deps, finished, calls, claims, queue };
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
  ok(body.text.includes("Escova com Ana Paula no Studio Bela Flor"));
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
