// deno test for push/fcm.ts (contracts/envio-push-e-sentry.md). The key is
// generated in the test itself and fetch is a fake: nothing reaches Google.
import { deepStrictEqual, ok, strictEqual } from "node:assert/strict";
import {
  FCM_BASE_URL,
  FCM_SCOPE,
  FcmClient,
  type FcmMessage,
  JWT_LIFETIME_S,
  parseServiceAccount,
  TOKEN_CACHE_MS,
  TOKEN_URL,
} from "./fcm.ts";
import { fakeGoogle, testServiceAccount } from "./fake_fcm.ts";

function message(token = "device-token-a"): FcmMessage {
  return {
    message: {
      token,
      data: { v: "1", notification_id: "n1" },
      android: { priority: "HIGH", ttl: "60s", collapse_key: "n1" },
    },
  };
}

function decodePart(part: string): Record<string, unknown> {
  const padded = part.replace(/-/g, "+").replace(/_/g, "/");
  return JSON.parse(atob(padded + "=".repeat((4 - (padded.length % 4)) % 4)));
}

function fcmError(status: number, details: unknown[]): Response {
  return Response.json({ error: { code: status, status: "X", details } }, { status });
}

Deno.test("the JWT has the right fields and is signed with the key of the account", async () => {
  const account = await testServiceAccount();
  const google = fakeGoogle();
  const now = Date.UTC(2026, 11, 1, 12, 0, 0);
  const client = new FcmClient({
    serviceAccount: account.json,
    fetch: google.fetch,
    now: () => now,
  });
  const result = await client.send(message());
  deepStrictEqual(result, { ok: true, name: "projects/horelia-test/messages/m1" });

  strictEqual(google.tokenCalls.length, 1);
  const form = new URLSearchParams(google.tokenCalls[0]);
  strictEqual(form.get("grant_type"), "urn:ietf:params:oauth:grant-type:jwt-bearer");
  const jwt = form.get("assertion") ?? "";
  const [header, claims, signature] = jwt.split(".");
  deepStrictEqual(decodePart(header), { alg: "RS256", typ: "JWT" });
  const iat = Math.floor(now / 1000);
  deepStrictEqual(decodePart(claims), {
    iss: "push@horelia-test.iam.gserviceaccount.test",
    scope: FCM_SCOPE,
    aud: TOKEN_URL,
    iat,
    exp: iat + JWT_LIFETIME_S,
  });
  const sig = Uint8Array.from(
    atob(
      signature.replace(/-/g, "+").replace(/_/g, "/") + "=".repeat((4 - signature.length % 4) % 4),
    ),
    (c) => c.charCodeAt(0),
  );
  ok(
    await crypto.subtle.verify(
      "RSASSA-PKCS1-v1_5",
      account.publicKey,
      sig,
      new TextEncoder().encode(`${header}.${claims}`),
    ),
    "the signature verifies with the public key",
  );

  strictEqual(google.sends[0].url, `${FCM_BASE_URL}/horelia-test/messages:send`);
  strictEqual(google.sends[0].auth, "Bearer ya29.fake-1");
});

Deno.test("the access token is kept for 55 minutes and renewed after", async () => {
  const account = await testServiceAccount();
  const google = fakeGoogle();
  let now = Date.UTC(2026, 11, 1, 12, 0, 0);
  const client = new FcmClient({
    serviceAccount: account.json,
    fetch: google.fetch,
    now: () => now,
  });
  await client.send(message());
  now += TOKEN_CACHE_MS - 1;
  await client.send(message());
  strictEqual(google.tokenCalls.length, 1, "still the first token");
  now += 1;
  await client.send(message());
  strictEqual(google.tokenCalls.length, 2, "renewed at 55 minutes");
  deepStrictEqual(google.sends.map((s) => s.auth), [
    "Bearer ya29.fake-1",
    "Bearer ya29.fake-1",
    "Bearer ya29.fake-2",
  ]);
});

Deno.test("a 401 drops the token: the next send asks for a new one", async () => {
  const account = await testServiceAccount();
  const google = fakeGoogle({
    send: (_b, call) => call === 1 ? fcmError(401, []) : Response.json({ name: "m" }),
  });
  const client = new FcmClient({ serviceAccount: account.json, fetch: google.fetch });
  deepStrictEqual(await client.send(message()), { ok: false, code: "fcm_auth" });
  deepStrictEqual(await client.send(message()), { ok: true, name: "m" });
  strictEqual(google.tokenCalls.length, 2);
});

Deno.test("each answer of FCM becomes the code of the contract table", async () => {
  const account = await testServiceAccount();
  const fcmDetail = (code: string) => ({
    "@type": "type.googleapis.com/google.firebase.fcm.v1.FcmError",
    errorCode: code,
  });
  const badRequest = (field: string) => ({
    "@type": "type.googleapis.com/google.rpc.BadRequest",
    fieldViolations: [{ field, description: "x" }],
  });
  const cases: Array<[string, () => Response | Promise<Response>, string]> = [
    ["404 UNREGISTERED", () => fcmError(404, [fcmDetail("UNREGISTERED")]), "fcm_unregistered"],
    [
      "400 INVALID_ARGUMENT on the token",
      () => fcmError(400, [fcmDetail("INVALID_ARGUMENT"), badRequest("message.token")]),
      "fcm_unregistered",
    ],
    [
      "403 SENDER_ID_MISMATCH",
      () => fcmError(403, [fcmDetail("SENDER_ID_MISMATCH")]),
      "fcm_unregistered",
    ],
    [
      "400 on another field",
      () => fcmError(400, [fcmDetail("INVALID_ARGUMENT"), badRequest("message.android.ttl")]),
      "fcm_invalid",
    ],
    ["400 without details", () => new Response("not json", { status: 400 }), "fcm_invalid"],
    ["401", () => fcmError(401, []), "fcm_auth"],
    ["403 PERMISSION_DENIED", () => fcmError(403, [fcmDetail("PERMISSION_DENIED")]), "fcm_auth"],
    ["429", () => fcmError(429, [fcmDetail("QUOTA_EXCEEDED")]), "fcm_429"],
    ["500", () => fcmError(500, [fcmDetail("INTERNAL")]), "fcm_5xx"],
    ["503", () => fcmError(503, [fcmDetail("UNAVAILABLE")]), "fcm_5xx"],
    [
      "no answer",
      () => Promise.reject(new DOMException("signal timed out", "TimeoutError")),
      "timeout",
    ],
  ];
  for (const [name, respond, code] of cases) {
    const google = fakeGoogle({ send: respond });
    const client = new FcmClient({ serviceAccount: account.json, fetch: google.fetch });
    deepStrictEqual(await client.send(message()), { ok: false, code }, name);
  }
});

Deno.test("a failure to get the access token is fcm_auth, and nothing is sent", async () => {
  const account = await testServiceAccount();
  const tokenFailures: Array<() => Response | Promise<Response>> = [
    () => new Response("{}", { status: 400 }),
    () => Response.json({ token_type: "Bearer" }),
    () => Promise.reject(new TypeError("network")),
  ];
  for (const token of tokenFailures) {
    const google = fakeGoogle({ token });
    const client = new FcmClient({ serviceAccount: account.json, fetch: google.fetch });
    deepStrictEqual(await client.send(message()), { ok: false, code: "fcm_auth" });
    strictEqual(google.sends.length, 0);
  }
  for (const broken of ["not json", "{}", JSON.stringify({ project_id: "x" })]) {
    const google = fakeGoogle();
    const client = new FcmClient({ serviceAccount: broken, fetch: google.fetch });
    deepStrictEqual(await client.send(message()), { ok: false, code: "fcm_auth" });
    strictEqual(google.tokenCalls.length, 0);
  }
  const bad = JSON.stringify({
    project_id: "x",
    client_email: "a@b.test",
    private_key: "-----BEGIN PRIVATE KEY-----\nAAAA\n-----END PRIVATE KEY-----",
  });
  const google = fakeGoogle();
  const client = new FcmClient({ serviceAccount: bad, fetch: google.fetch });
  deepStrictEqual(await client.send(message()), { ok: false, code: "fcm_auth" });
});

Deno.test("the service account is read with zod", () => {
  strictEqual(parseServiceAccount(undefined), undefined);
  strictEqual(parseServiceAccount(""), undefined);
  strictEqual(parseServiceAccount("{"), undefined);
  deepStrictEqual(
    parseServiceAccount(
      JSON.stringify({ project_id: "p", client_email: "a@b.test", private_key: "k", other: 1 }),
    ),
    { project_id: "p", client_email: "a@b.test", private_key: "k" },
  );
});
