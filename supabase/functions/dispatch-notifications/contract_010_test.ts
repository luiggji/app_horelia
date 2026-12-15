// Contract of dispatch-notifications with the example answers of spec 010
// (T054): claim_notification_deliveries with the web push of the panel and
// the invitation e-mails, as supabase/tests/fixtures/generate.sh writes them.
// The handler reads them as the database answered; only what the database
// cannot give the test is swapped (the browser keys, which the fixture fakes).
import { deepStrictEqual, ok, strictEqual } from "node:assert/strict";
import {
  type DeliveryItem,
  type DispatchDeps,
  type FinishStatus,
  handleDispatch,
  RESEND_URL,
  webPushItemSchema,
  webPushMessage,
} from "./handler.ts";
import { base64UrlEncode, importPrivateKey } from "../_shared/web_push.ts";
import webPushFixture from "../../tests/fixtures/rpc/claim_notification_deliveries.web_push.json" with {
  type: "json",
};

const SECRET = "test-dispatch-secret-0123456789abcdef";
const WEB = "https://negocios.horelia.test";
// One hour before the start of the appointment in the example answer.
const NOW = Date.parse("2026-12-14T12:00:00Z");
// The VAPID key of the tests: the sender key of RFC 8291, fictional.
const VAPID_PRIVATE = base64UrlEncode(
  Uint8Array.from(
    "c9f58f89813e9f8e872e71f42aa64e1757c9254dcc62b72ddc010bb4043ea11c".match(/../g)!
      .map((b) => parseInt(b, 16)),
  ),
);

const items = webPushFixture as unknown as DeliveryItem[];
const webItem = items.find((i) => i.channel === "web_push")!;
const emails = items.filter((i) => i.channel === "email");

/** Keys a real browser would give, in place of the fake ones of the fixture. */
async function browserKeys() {
  const pair = await crypto.subtle.generateKey({ name: "ECDH", namedCurve: "P-256" }, true, [
    "deriveBits",
  ]) as CryptoKeyPair;
  const jwk = await crypto.subtle.exportKey("jwk", pair.privateKey);
  const keys = await importPrivateKey(jwk.d!, "ECDH");
  return {
    p256dh: base64UrlEncode(keys.publicKey),
    auth: base64UrlEncode(crypto.getRandomValues(new Uint8Array(16))),
  };
}

function deps(queue: DeliveryItem[]) {
  const finished: Array<{ id: string; status: FinishStatus; code?: string }> = [];
  const targets: Array<[string, string]> = [];
  const calls: Array<{ url: string; init: RequestInit }> = [];
  const d: DispatchDeps = {
    config: {
      dispatchSecret: SECRET,
      resend: { apiKey: "re_fake", from: "Horélia <avisos@horelia.test>" },
      negociosWebUrl: WEB,
      webPush: { privateKey: VAPID_PRIVATE, subject: "mailto:avisos@horelia.test" },
    },
    store: {
      claim: (limit) => Promise.resolve(queue.splice(0, limit)),
      finish(id, status, _providerId, code) {
        finished.push({ id, status, code });
        return Promise.resolve();
      },
      forgetDevice: () => Promise.resolve(),
      finishWebPushTarget(id, result) {
        targets.push([id, result]);
        return Promise.resolve();
      },
    },
    now: () => NOW,
    fetch: ((input: string | URL | Request, init?: RequestInit) => {
      const url = String(input);
      calls.push({ url, init: init ?? {} });
      return Promise.resolve(
        url === RESEND_URL
          ? Response.json({ id: `re_${calls.length}` })
          : new Response(null, { status: 201 }),
      );
    }) as typeof fetch,
  };
  return { deps: d, finished, targets, calls };
}

function request(): Request {
  return new Request("http://localhost/dispatch-notifications", {
    method: "POST",
    headers: { "x-horelia-dispatch-secret": SECRET },
    body: "{}",
  });
}

Deno.test("contract 010: the web push item of the example answer passes the parser", () => {
  ok(webItem, "the example answer has a web_push item");
  const parsed = webPushItemSchema.safeParse(webItem);
  ok(parsed.success, JSON.stringify(parsed.error?.issues));
  deepStrictEqual(Object.keys(webItem.web_push_targets![0]).sort(), [
    "auth",
    "endpoint",
    "p256dh",
    "subscription_id",
  ]);
  for (const key of ["web_push_targets", "web_push_data"]) {
    const { [key]: _removed, ...rest } = webItem as unknown as Record<string, unknown>;
    ok(!webPushItemSchema.safeParse(rest).success, `without ${key} it is refused`);
  }
});

Deno.test("contract 010: the message v 1 carries only the fields of the contract", () => {
  const parsed = webPushItemSchema.parse(webItem);
  const data = webItem.web_push_data!;
  deepStrictEqual(webPushMessage(parsed.web_push_data), {
    v: 1,
    kind: data.kind,
    establishment_id: data.establishment_id,
    appointment_id: data.appointment_id,
    starts_at: data.starts_at,
    time_zone: data.time_zone,
    service_name: data.service_name,
  });
});

Deno.test("contract 010: the whole example answer goes out: web push and invitation e-mails", async () => {
  const keys = await browserKeys();
  const target = { ...webItem.web_push_targets![0], ...keys };
  const queue = items.map((i) => i === webItem ? { ...i, web_push_targets: [target] } : i);
  const { deps: d, finished, targets, calls } = deps(queue);
  const response = await handleDispatch(request(), d);
  deepStrictEqual(await response.json(), { sent: items.length, failed: 0, skipped: 0 });
  deepStrictEqual(
    finished.map((f) => [f.id, f.status]).sort(),
    items.map((i) => [i.delivery_id, "sent"]).sort(),
  );
  deepStrictEqual(targets, [[target.subscription_id, "sent"]]);

  const push = calls.find((c) => c.url === target.endpoint)!;
  const headers = push.init.headers as Record<string, string>;
  strictEqual(headers["TTL"], "3600", "up to the start of the appointment");
  strictEqual(headers["Urgency"], "high");

  const sent = calls.filter((c) => c.url === RESEND_URL).map((c) =>
    JSON.parse(String(c.init.body)) as { to: string[]; subject: string; text: string }
  );
  strictEqual(sent.length, emails.length);
  for (const item of emails) {
    const payload = item.payload as Record<string, unknown>;
    const body = sent.find((s) => s.to[0] === item.to)!;
    ok(body, `an e-mail to the address of ${item.delivery_id}`);
    strictEqual(body.subject, `Convite para o Horélia Negócios · ${payload.establishment_name}`);
    ok(body.text.includes(`${WEB}/#/invite/${payload.invitation_id}`));
    const who = payload.issued_by_platform === true ? "Horélia" : String(payload.invited_by_name);
    ok(body.text.includes(`${who} convidou você`), `who invited, in ${item.delivery_id}`);
  }
});

Deno.test("contract 010: the fake keys of the example answer fail the target, never the run", async () => {
  const { deps: d, finished, targets } = deps([webItem]);
  const response = await handleDispatch(request(), d);
  strictEqual(response.status, 200);
  deepStrictEqual(finished.map((f) => f.status), ["failed"]);
  deepStrictEqual(targets.map(([, result]) => result), ["failed"]);
});
