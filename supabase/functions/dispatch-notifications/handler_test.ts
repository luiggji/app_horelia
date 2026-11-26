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
const EMAIL = "maria@example.com";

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
      note: "Tenho alergia a tinta",
      reason: "Motivo interno secreto",
    },
    timezone: "America/Sao_Paulo",
    ...overrides,
  };
}

function fakeDeps(
  items: DeliveryItem[],
  options: {
    config?: DispatchConfig;
    respond?: (init?: RequestInit) => Response;
    finishFails?: boolean;
  } = {},
) {
  const finished: Finished[] = [];
  const calls: Array<{ url: string; init?: RequestInit }> = [];
  let claimedLimit = 0;
  const deps: DispatchDeps = {
    config: options.config ??
      {
        dispatchSecret: SECRET,
        resend: { apiKey: RESEND_KEY, from: "Horélia <avisos@horelia.test>" },
      },
    store: {
      claim(limit: number) {
        claimedLimit = limit;
        return Promise.resolve(items);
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
  return { deps, finished, calls, claimed: () => claimedLimit };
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
  const { deps, claimed } = fakeDeps([item("d1")]);
  strictEqual((await handleDispatch(request({}, null), deps)).status, 401);
  strictEqual(
    (await handleDispatch(request({}, "wrong-secret-0123456789abcdef0123456"), deps)).status,
    401,
  );
  strictEqual(claimed(), 0);
});

Deno.test("a missing or short secret in the project fails closed", async () => {
  const { deps } = fakeDeps([], { config: { dispatchSecret: "x".repeat(MIN_SECRET_LENGTH - 1) } });
  strictEqual((await handleDispatch(request(), deps)).status, 500);
});

Deno.test("the body is checked by zod: limit from 1 to 50, nothing else", async () => {
  const { deps, claimed } = fakeDeps([]);
  strictEqual((await handleDispatch(request({ limit: 0 }), deps)).status, 400);
  strictEqual((await handleDispatch(request({ limit: 51 }), deps)).status, 400);
  strictEqual((await handleDispatch(request({ other: 1 }), deps)).status, 400);
  strictEqual((await handleDispatch(request("not json"), deps)).status, 400);
  strictEqual((await handleDispatch(request({}), deps)).status, 200);
  strictEqual(claimed(), 20);
  strictEqual((await handleDispatch(request({}, SECRET, "GET"), deps)).status, 405);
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

Deno.test("429 and 5xx fail with their code, to be retried; 4xx is final", async () => {
  for (
    const [status, code] of [[429, "resend_429"], [503, "resend_5xx"], [422, "resend_4xx"]] as const
  ) {
    const { deps, finished } = fakeDeps([item("d1")], {
      respond: () => new Response("{}", { status }),
    });
    await handleDispatch(request(), deps);
    deepStrictEqual(finished, [{
      deliveryId: "d1",
      status: "failed",
      providerId: undefined,
      errorCode: code,
    }]);
  }
});

Deno.test("whatsapp and push are skipped as not configured, and so is e-mail without the key", async () => {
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
  const noKey = fakeDeps([item("e")], { config: { dispatchSecret: SECRET } });
  await handleDispatch(request(), noKey.deps);
  deepStrictEqual(noKey.finished.map((f) => f.errorCode), ["not_configured"]);
});

Deno.test("one failure never stops the others", async () => {
  let n = 0;
  const { deps, finished } = fakeDeps([item("a"), item("b"), item("c")], {
    respond: () => (++n === 2
      ? new Response("{}", { status: 500 })
      : new Response('{"id":"x"}', { status: 200 })),
  });
  const response = await handleDispatch(request(), deps);
  deepStrictEqual(await response.json(), { sent: 2, failed: 1, skipped: 0 });
  deepStrictEqual(finished.map((f) => f.status), ["sent", "failed", "sent"]);
});

Deno.test("nothing personal reaches the console, even when writing back fails", async () => {
  const { deps } = fakeDeps([item("d1")], { finishFails: true });
  const logged = await captureLog(() => handleDispatch(request(), deps));
  for (const secret of [EMAIL, "Maria", "alergia", "secreto", "Escova", RESEND_KEY, SECRET]) {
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
    ok(!all.includes("alergia"), `${kind} must not carry the note`);
    ok(!all.includes("secreto"), `${kind} must not carry the internal reason`);
    ok(!all.includes("horelia://"), `${kind} must not link into the app`);
    ok(email.subject.length > 0 && email.text.length > 0, `${kind} has a subject and a text`);
  }
  ok(
    !templates.establishment_new_appointment({ payload: base, timezone: "America/Sao_Paulo" }).text
      .includes("Maria"),
    "the e-mail to the salon has no name of the client (P9)",
  );
  ok(
    templates.appointment_reminder({
      payload: payloads.appointment_reminder,
      timezone: "America/Sao_Paulo",
    }).text
      .includes("Você vem?"),
  );
});
