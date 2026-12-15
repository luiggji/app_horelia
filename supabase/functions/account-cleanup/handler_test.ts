// deno test for account-cleanup (contracts/edge-functions.md, "Testes").
// The database and fetch are fakes; the console is spied on so no e-mail,
// token, key or account id ever reaches the log.
import { deepStrictEqual, ok, strictEqual } from "node:assert/strict";
import {
  type CleanupConfig,
  type CleanupDeps,
  type CleanupOutcome,
  type CleanupRow,
  type CleanupStep,
  handleCleanup,
  MIN_SECRET_LENGTH,
  PURGE_LIMIT,
  type PurgeRow,
  purgeRowSchema,
} from "./handler.ts";
import purgeFixture from "../../tests/fixtures/rpc/claim_review_media_purges.json" with {
  type: "json",
};
import secondFactorFixture from "../../tests/fixtures/rpc/claim_account_cleanups.second_factor.json" with {
  type: "json",
};
import { fakeSentryFetch } from "../_shared/fake_sentry.ts";
import { createReporter, type Reporter } from "../_shared/sentry.ts";

const SECRET = "test-cleanup-secret-0123456789abcdef";
const POSTHOG_KEY = "phx_test_personal_key_0123456789";
const PROFILE_A = "a0000000-0000-4000-8000-00000000000a";
const PROFILE_B = "b0000000-0000-4000-8000-00000000000b";

interface Finished {
  deletionId: string;
  step: CleanupStep;
  outcome: CleanupOutcome;
  errorCode?: string;
}

function row(id: string, profileId: string, overrides: Partial<CleanupRow> = {}): CleanupRow {
  return {
    deletion_id: id,
    profile_id: profileId,
    analytics_pending: true,
    apple_pending: false,
    apple_refresh_token_ciphertext: null,
    apple_key_version: null,
    ...overrides,
  };
}

type Route = (url: URL, init?: RequestInit) => Response;

interface FinishedPurge {
  purgeId: string;
  ok: boolean;
  errorCode?: string;
}

function fakeDeps(
  rows: CleanupRow[],
  options: {
    config?: CleanupConfig;
    route?: Route;
    reporter?: Reporter;
    purges?: PurgeRow[];
  } = {},
) {
  const finished: Finished[] = [];
  const purged: FinishedPurge[] = [];
  const purgeClaims: number[] = [];
  // The queue of the fake database: a claimed file leaves it.
  const purgeQueue = [...(options.purges ?? [])];
  const calls: Array<{ method: string; url: string }> = [];
  let claims = 0;
  const deps: CleanupDeps = {
    config: options.config ?? {
      cleanupSecret: SECRET,
      posthog: { apiKey: POSTHOG_KEY, projectId: "1", apiHost: "https://posthog.test" },
    },
    store: {
      claim(_limit: number) {
        claims++;
        return Promise.resolve(rows);
      },
      finish(deletionId, step, outcome, errorCode) {
        finished.push({ deletionId, step, outcome, errorCode });
        return Promise.resolve();
      },
      claimPurges(limit: number) {
        purgeClaims.push(limit);
        return Promise.resolve(purgeQueue.splice(0, limit));
      },
      finishPurge(purgeId, ok, errorCode) {
        purged.push({ purgeId, ok, errorCode });
        return Promise.resolve();
      },
    },
    fetch: (input: string | URL | Request, init?: RequestInit) => {
      const url = new URL(input instanceof Request ? input.url : input.toString());
      calls.push({ method: init?.method ?? "GET", url: url.toString() });
      const route = options.route ?? personFound;
      return Promise.resolve(route(url, init));
    },
    reporter: options.reporter,
  };
  return { deps, finished, calls, claims: () => claims, purged, purgeClaims, purgeQueue };
}

function personFound(url: URL, init?: RequestInit): Response {
  if ((init?.method ?? "GET") === "DELETE") {
    return new Response(null, { status: 204 });
  }
  const distinctId = url.searchParams.get("distinct_id") ?? "";
  return Response.json({ results: [{ uuid: `person-of-${distinctId.slice(0, 4)}` }] });
}

function request(body: unknown = {}, secret: string | null = SECRET): Request {
  const headers = new Headers({ "Content-Type": "application/json" });
  if (secret !== null) {
    headers.set("x-horelia-cleanup-secret", secret);
  }
  return new Request("http://localhost/account-cleanup", {
    method: "POST",
    headers,
    body: typeof body === "string" ? body : JSON.stringify(body),
  });
}

/** Runs fn with console.log, warn and error captured. */
async function captureConsole<T>(fn: () => Promise<T>): Promise<{ result: T; output: string }> {
  const lines: string[] = [];
  const original = { log: console.log, warn: console.warn, error: console.error };
  const keep = (...args: unknown[]) => lines.push(args.map(String).join(" "));
  console.log = keep;
  console.warn = keep;
  console.error = keep;
  try {
    const result = await fn();
    return { result, output: lines.join("\n") };
  } finally {
    console.log = original.log;
    console.warn = original.warn;
    console.error = original.error;
  }
}

Deno.test("without the secret, or with a wrong one, nothing is processed", async () => {
  for (const secret of [null, "wrong-secret"]) {
    const fake = fakeDeps([row("d1", PROFILE_A)]);
    const response = await handleCleanup(request({}, secret), fake.deps);
    strictEqual(response.status, 401);
    deepStrictEqual(await response.json(), { code: "unauthorized" });
    strictEqual(fake.claims(), 0);
  }
});

Deno.test("without ACCOUNT_CLEANUP_SECRET, or with a short one, every call is refused", async () => {
  const short = "x".repeat(MIN_SECRET_LENGTH - 1);
  for (const config of [{}, { cleanupSecret: "" }, { cleanupSecret: short }]) {
    const fake = fakeDeps([row("d1", PROFILE_A)], { config });
    const response = await handleCleanup(request({}, config.cleanupSecret ?? ""), fake.deps);
    strictEqual(response.status, 500);
    deepStrictEqual(await response.json(), { code: "server_misconfigured" });
    strictEqual(fake.claims(), 0);
  }
  ok(SECRET.length >= MIN_SECRET_LENGTH);
});

Deno.test("an invalid body answers 400 without echoing it", async () => {
  for (const body of ["{not json", { limit: 0 }, { limit: 51 }, { limit: "10" }, { other: 1 }]) {
    const fake = fakeDeps([row("d1", PROFILE_A)]);
    const response = await handleCleanup(request(body), fake.deps);
    strictEqual(response.status, 400);
    deepStrictEqual(await response.json(), { code: "invalid_request" });
    strictEqual(fake.claims(), 0);
  }
});

Deno.test("only POST is accepted", async () => {
  const fake = fakeDeps([]);
  const response = await handleCleanup(
    new Request("http://localhost/account-cleanup", { method: "GET" }),
    fake.deps,
  );
  strictEqual(response.status, 405);
});

Deno.test("without the PostHog secrets the step is not_configured", async () => {
  const fake = fakeDeps([row("d1", PROFILE_A)], { config: { cleanupSecret: SECRET } });
  const response = await handleCleanup(request(), fake.deps);
  strictEqual(response.status, 200);
  deepStrictEqual(await response.json(), { processed: 1, failed: 0 });
  deepStrictEqual(fake.finished, [
    { deletionId: "d1", step: "analytics", outcome: "not_configured", errorCode: undefined },
  ]);
  strictEqual(fake.calls.length, 0);
});

Deno.test("PostHog: the person is found by distinct id and deleted with her events", async () => {
  const fake = fakeDeps([row("d1", PROFILE_A)]);
  await handleCleanup(request(), fake.deps);
  strictEqual(fake.calls.length, 2);
  ok(fake.calls[0].url.includes(`distinct_id=${PROFILE_A}`));
  strictEqual(fake.calls[1].method, "DELETE");
  ok(fake.calls[1].url.endsWith("/?delete_events=true"));
  deepStrictEqual(fake.finished.map((f) => f.outcome), ["done"]);
});

Deno.test("an empty search and a 404 on the delete count as done", async () => {
  for (
    const route of [
      () => Response.json({ results: [] }),
      (url: URL, init?: RequestInit) =>
        (init?.method ?? "GET") === "DELETE"
          ? new Response("gone", { status: 404 })
          : personFound(url, init),
    ]
  ) {
    const fake = fakeDeps([row("d1", PROFILE_A)], { route });
    await handleCleanup(request(), fake.deps);
    deepStrictEqual(fake.finished.map((f) => f.outcome), ["done"]);
  }
});

Deno.test("a 404 on the search means a wrong address and fails", async () => {
  const fake = fakeDeps([row("d1", PROFILE_A)], {
    route: () => new Response("not found", { status: 404 }),
  });
  const response = await handleCleanup(request(), fake.deps);
  deepStrictEqual(await response.json(), { processed: 1, failed: 1 });
  deepStrictEqual(fake.finished, [
    { deletionId: "d1", step: "analytics", outcome: "failed", errorCode: "posthog_404" },
  ]);
});

Deno.test("PostHog 500 fails the step with a short code", async () => {
  const fake = fakeDeps([row("d1", PROFILE_A)], {
    route: () => new Response("boom", { status: 500 }),
  });
  const response = await handleCleanup(request(), fake.deps);
  deepStrictEqual(await response.json(), { processed: 1, failed: 1 });
  deepStrictEqual(fake.finished, [
    { deletionId: "d1", step: "analytics", outcome: "failed", errorCode: "posthog_500" },
  ]);
});

Deno.test("a network error fails the step without breaking the call", async () => {
  const fake = fakeDeps([row("d1", PROFILE_A)], {
    route: () => {
      throw new TypeError("connection refused");
    },
  });
  const response = await handleCleanup(request(), fake.deps);
  strictEqual(response.status, 200);
  deepStrictEqual(fake.finished.map((f) => f.errorCode), ["posthog_network"]);
});

Deno.test("Apple without a stored token is no_token", async () => {
  const fake = fakeDeps([row("d1", PROFILE_A, { analytics_pending: false, apple_pending: true })]);
  await handleCleanup(request(), fake.deps);
  deepStrictEqual(fake.finished, [
    { deletionId: "d1", step: "apple", outcome: "no_token", errorCode: undefined },
  ]);
});

Deno.test("Apple with a token waits for the Apple phase", async () => {
  const fake = fakeDeps([
    row("d1", PROFILE_A, {
      analytics_pending: false,
      apple_pending: true,
      apple_refresh_token_ciphertext: "ciphertext",
      apple_key_version: 1,
    }),
  ]);
  await handleCleanup(request(), fake.deps);
  deepStrictEqual(fake.finished.map((f) => [f.outcome, f.errorCode]), [
    ["failed", "apple_revoke_unavailable"],
  ]);
});

Deno.test("a failure in one row does not stop the next one", async () => {
  const fake = fakeDeps([row("d1", PROFILE_A), row("d2", PROFILE_B)], {
    route: (url, init) =>
      url.searchParams.get("distinct_id") === PROFILE_A
        ? new Response("boom", { status: 500 })
        : personFound(url, init),
  });
  const response = await handleCleanup(request(), fake.deps);
  deepStrictEqual(await response.json(), { processed: 2, failed: 1 });
  deepStrictEqual(fake.finished.map((f) => [f.deletionId, f.outcome]), [
    ["d1", "failed"],
    ["d2", "done"],
  ]);
});

Deno.test("a failure to record a step counts as failed and goes on", async () => {
  const fake = fakeDeps([row("d1", PROFILE_A), row("d2", PROFILE_B)]);
  let first = true;
  fake.deps.store.finish = () => {
    if (first) {
      first = false;
      return Promise.reject(new Error("finish_failed"));
    }
    return Promise.resolve();
  };
  const response = await handleCleanup(request(), fake.deps);
  deepStrictEqual(await response.json(), { processed: 2, failed: 1 });
});

Deno.test("the same row is never processed twice in one call", async () => {
  const fake = fakeDeps([row("d1", PROFILE_A), row("d1", PROFILE_A)]);
  const response = await handleCleanup(request(), fake.deps);
  deepStrictEqual(await response.json(), { processed: 1, failed: 0 });
  strictEqual(fake.finished.length, 1);
});

Deno.test("a database failure on claim answers 500", async () => {
  const fake = fakeDeps([]);
  fake.deps.store.claim = () => Promise.reject(new Error("claim_failed"));
  const response = await handleCleanup(request(), fake.deps);
  strictEqual(response.status, 500);
  deepStrictEqual(await response.json(), { code: "claim_failed" });
});

Deno.test("the limit in the body reaches the claim", async () => {
  const fake = fakeDeps([]);
  let asked = 0;
  fake.deps.store.claim = (limit) => {
    asked = limit;
    return Promise.resolve([]);
  };
  await handleCleanup(request({ limit: 25 }), fake.deps);
  strictEqual(asked, 25);
  await handleCleanup(request(""), fake.deps);
  strictEqual(asked, 10);
});

Deno.test("no e-mail, token, key, secret or account id reaches the console", async () => {
  const fake = fakeDeps([row("d1", PROFILE_A), row("d2", PROFILE_B)], {
    route: (url, init) =>
      url.searchParams.get("distinct_id") === PROFILE_B
        ? Response.json({ error: "user ana@example.com" }, { status: 500 })
        : personFound(url, init),
  });
  const { output } = await captureConsole(async () => {
    await handleCleanup(request({}, "wrong"), fake.deps);
    await handleCleanup(request("{bad"), fake.deps);
    return await handleCleanup(request(), fake.deps);
  });
  ok(output.length > 0, "the function logs something");
  for (const forbidden of [SECRET, POSTHOG_KEY, PROFILE_A, PROFILE_B, "@", "Bearer", "eyJ"]) {
    ok(!output.includes(forbidden), `the log must not contain ${forbidden.slice(0, 6)}…`);
  }
  ok(output.includes("d1") && output.includes("d2"), "only the deletion ids identify a row");
});

// -------------------------------------------------------------- sentry --

const DSN = "https://publickey@o0.ingest.sentry.test/1";

Deno.test("sentry: a failed step goes with the deletion id, once per code, never the account id", async () => {
  const sentry = fakeSentryFetch();
  const reporter = createReporter({ dsn: DSN, environment: "staging", fetch: sentry.fetch });
  const fake = fakeDeps(
    [
      row("d1", PROFILE_A),
      row("d2", PROFILE_B),
      row("d3", PROFILE_A, { analytics_pending: false, apple_pending: true }),
    ],
    { route: () => new Response("{}", { status: 500 }), reporter },
  );
  await handleCleanup(request(), fake.deps);
  const tags = sentry.events.map((e) => e.tags);
  deepStrictEqual(tags, [
    { fn: "account-cleanup", step: "analytics", code: "posthog_500", deletionId: "d1" },
  ]);
  deepStrictEqual(sentry.events[0].fingerprint, ["account-cleanup", "analytics", "posthog_500"]);
  const all = sentry.raw.join("\n");
  for (const secret of [PROFILE_A, PROFILE_B, POSTHOG_KEY, SECRET]) {
    ok(!all.includes(secret), `Sentry must not get ${secret}`);
  }
});

Deno.test("sentry: steps that end well send nothing", async () => {
  const sentry = fakeSentryFetch();
  const reporter = createReporter({ dsn: DSN, fetch: sentry.fetch });
  const fake = fakeDeps([row("d1", PROFILE_A)], { reporter });
  await handleCleanup(request(), fake.deps);
  strictEqual(sentry.events.length, 0);
});

Deno.test("sentry: an unexpected exception answers 500 and goes with a clean message", async () => {
  const sentry = fakeSentryFetch();
  const reporter = createReporter({ dsn: DSN, fetch: sentry.fetch });
  const fake = fakeDeps([row("d1", PROFILE_A)], { reporter });
  // A request whose body cannot be read throws inside the handler.
  const req = request();
  Object.defineProperty(req, "text", {
    value: () => Promise.reject(new RangeError(`profile ${PROFILE_A} broke`)),
  });
  const response = await handleCleanup(req, fake.deps);
  strictEqual(response.status, 500);
  deepStrictEqual(await response.json(), { code: "unexpected" });
  deepStrictEqual(sentry.events.map((e) => e.tags), [
    { fn: "account-cleanup", step: "run", code: "RangeError" },
  ]);
  ok(!sentry.raw.join("\n").includes(PROFILE_A));
});

Deno.test("sentry: without SENTRY_DSN nothing goes", async () => {
  const sentry = fakeSentryFetch();
  const reporter = createReporter({ dsn: "", fetch: sentry.fetch });
  const fake = fakeDeps([row("d1", PROFILE_A)], {
    route: () => new Response("{}", { status: 500 }),
    reporter,
  });
  await handleCleanup(request(), fake.deps);
  strictEqual(sentry.raw.length, 0);
});

// ------------------------------------------- review photos (spec 007) --

const STORAGE_URL = "https://project.supabase.test";
const SERVICE_KEY = "sb_secret_" + "fake".repeat(8);
const FILE_A = "3f0b8c1e-9d4a-4c2f-8e7b-1a2b3c4d5e6f.jpg";
const FILE_B = "7c6d5e4f-3a2b-4c1d-9e8f-0a1b2c3d4e5f.sm.jpg";
const PURGE_1 = "11111111-1111-4111-8111-111111111111";
const PURGE_2 = "22222222-2222-4222-8222-222222222222";
const PURGE_3 = "33333333-3333-4333-8333-333333333333";

function purge(id: string, name: string, bucket = "review-media"): PurgeRow {
  return { purge_id: id, bucket, name };
}

const withStorage: CleanupConfig = {
  cleanupSecret: SECRET,
  storage: { url: `${STORAGE_URL}/`, serviceRoleKey: SERVICE_KEY },
};

/** A fake Storage: answers per file name; records the DELETE calls with their headers. */
function storageRoute(answer: (name: string) => Response) {
  const deletes: Array<{ url: string; auth: string | null; apikey: string | null }> = [];
  const fetchImpl = ((input: string | URL | Request, init?: RequestInit) => {
    const url = String(input);
    const headers = new Headers(init?.headers);
    deletes.push({ url, auth: headers.get("Authorization"), apikey: headers.get("apikey") });
    strictEqual(init?.method, "DELETE");
    return Promise.resolve(answer(decodeURIComponent(url.split("/").pop() ?? "")));
  }) as typeof fetch;
  return { fetch: fetchImpl, deletes };
}

Deno.test("photos: each queued file is deleted from its bucket with the service role", async () => {
  const fake = fakeDeps([], {
    config: withStorage,
    purges: [purge(PURGE_1, FILE_A), purge(PURGE_2, FILE_B)],
  });
  const storage = storageRoute(() => Response.json([{ name: "x" }]));
  fake.deps.fetch = storage.fetch;
  const response = await handleCleanup(request(), fake.deps);
  strictEqual(response.status, 200);
  deepStrictEqual(await response.json(), { processed: 0, failed: 0, purged: 2, purge_failed: 0 });
  deepStrictEqual(storage.deletes.map((d) => d.url), [
    `${STORAGE_URL}/storage/v1/object/review-media/${FILE_A}`,
    `${STORAGE_URL}/storage/v1/object/review-media/${FILE_B}`,
  ]);
  ok(storage.deletes.every((d) => d.auth === `Bearer ${SERVICE_KEY}` && d.apikey === SERVICE_KEY));
  deepStrictEqual(fake.purged, [
    { purgeId: PURGE_1, ok: true, errorCode: undefined },
    { purgeId: PURGE_2, ok: true, errorCode: undefined },
  ]);
  deepStrictEqual(fake.purgeClaims, [1, 1, 1], "one at a time; an empty claim ends the step");
});

Deno.test("photos: a file that no longer exists counts as deleted", async () => {
  const fake = fakeDeps([], {
    config: withStorage,
    purges: [purge(PURGE_1, FILE_A), purge(PURGE_2, FILE_B)],
  });
  fake.deps.fetch =
    storageRoute((name) =>
      name === FILE_A
        ? new Response("{}", { status: 404 })
        : Response.json({ statusCode: "404", error: "not_found", message: "Object not found" }, {
          status: 400,
        })
    ).fetch;
  const response = await handleCleanup(request(), fake.deps);
  deepStrictEqual(await response.json(), { processed: 0, failed: 0, purged: 2, purge_failed: 0 });
  ok(fake.purged.every((p) => p.ok));
});

Deno.test("photos: a refusal of one file keeps its short code and the others go on", async () => {
  const fake = fakeDeps([], {
    config: withStorage,
    purges: [purge(PURGE_1, FILE_A), purge(PURGE_2, FILE_B)],
  });
  fake.deps.fetch =
    storageRoute((name) =>
      name === FILE_A
        ? Response.json({ statusCode: "400", error: "invalid" }, { status: 400 })
        : new Response("[]", { status: 200 })
    ).fetch;
  const response = await handleCleanup(request(), fake.deps);
  deepStrictEqual(await response.json(), { processed: 0, failed: 0, purged: 1, purge_failed: 1 });
  deepStrictEqual(fake.purged, [
    { purgeId: PURGE_1, ok: false, errorCode: "storage_400" },
    { purgeId: PURGE_2, ok: true, errorCode: undefined },
  ]);
});

Deno.test("photos: an error of Storage itself stops the step without claiming the rest", async () => {
  const cases: Array<[() => Response | Promise<Response>, string]> = [
    [() => new Response("{}", { status: 401 }), "storage_auth"],
    [() => new Response("{}", { status: 403 }), "storage_auth"],
    [() => new Response("{}", { status: 429 }), "storage_429"],
    [() => new Response("{}", { status: 503 }), "storage_5xx"],
    [() => Promise.reject(new TypeError("network")), "storage_network"],
    // Storage answers a bad or expired key with HTTP 400 and the real status
    // in the body (its error handler; finding 1.1 of the second-wave review).
    [
      () => Response.json({ statusCode: "403", error: "Unauthorized" }, { status: 400 }),
      "storage_auth",
    ],
    [
      () => Response.json({ statusCode: "401", error: "Unauthorized" }, { status: 400 }),
      "storage_auth",
    ],
    [() => Response.json({ statusCode: 429, error: "too_many" }, { status: 400 }), "storage_429"],
    [
      () => Response.json({ statusCode: "502", error: "bad_gateway" }, { status: 400 }),
      "storage_5xx",
    ],
  ];
  for (const [answer, code] of cases) {
    const fake = fakeDeps([], {
      config: withStorage,
      purges: [purge(PURGE_1, FILE_A), purge(PURGE_2, FILE_B)],
    });
    fake.deps.fetch = (() => answer()) as typeof fetch;
    const response = await handleCleanup(request(), fake.deps);
    deepStrictEqual(await response.json(), {
      processed: 0,
      failed: 0,
      purged: 0,
      purge_failed: 1,
      purge_stopped: code,
    });
    deepStrictEqual(fake.purged, [{ purgeId: PURGE_1, ok: false, errorCode: code }]);
    strictEqual(fake.purgeQueue.length, 1, `${code}: the next file keeps its attempts`);
  }
});

Deno.test("photos: a failed file is retried on the next call, and then deleted", async () => {
  const fake = fakeDeps([], { config: withStorage, purges: [purge(PURGE_1, FILE_A)] });
  fake.deps.fetch = (() => Promise.resolve(new Response("{}", { status: 500 }))) as typeof fetch;
  await handleCleanup(request(), fake.deps);
  // The database puts it back in the queue with its backoff.
  fake.purgeQueue.push(purge(PURGE_1, FILE_A));
  fake.deps.fetch = (() => Promise.resolve(new Response("[]", { status: 200 }))) as typeof fetch;
  const response = await handleCleanup(request(), fake.deps);
  deepStrictEqual(await response.json(), { processed: 0, failed: 0, purged: 1, purge_failed: 0 });
  deepStrictEqual(fake.purged.map((p) => [p.ok, p.errorCode]), [
    [false, "storage_5xx"],
    [true, undefined],
  ]);
});

Deno.test("photos: nothing in the queue deletes nothing", async () => {
  const fake = fakeDeps([], { config: withStorage });
  const response = await handleCleanup(request(), fake.deps);
  deepStrictEqual(await response.json(), { processed: 0, failed: 0, purged: 0, purge_failed: 0 });
  strictEqual(fake.calls.length, 0);
  deepStrictEqual(fake.purgeClaims, [1]);
});

Deno.test("photos: without the Storage config nothing is claimed", async () => {
  const fake = fakeDeps([], { purges: [purge(PURGE_1, FILE_A)] });
  const response = await handleCleanup(request(), fake.deps);
  deepStrictEqual(await response.json(), { processed: 0, failed: 0 });
  deepStrictEqual(fake.purgeClaims, []);
});

Deno.test("photos: at most PURGE_LIMIT files per call", async () => {
  const many = Array.from(
    { length: PURGE_LIMIT + 5 },
    (_, i) => purge(`00000000-0000-4000-8000-${String(i).padStart(12, "0")}`, FILE_A),
  );
  const fake = fakeDeps([], { config: withStorage, purges: many });
  fake.deps.fetch = (() => Promise.resolve(new Response("[]"))) as typeof fetch;
  const body = await (await handleCleanup(request(), fake.deps)).json();
  strictEqual(body.purged, PURGE_LIMIT);
  strictEqual(fake.purgeQueue.length, 5);
});

Deno.test("photos: a row with an unknown bucket or a path that climbs fails as invalid_item", async () => {
  const fake = fakeDeps([], {
    config: withStorage,
    purges: [
      purge(PURGE_1, FILE_A, "catalog-media"),
      purge(PURGE_2, "../catalog-media/x.jpg"),
      purge(PURGE_3, "/abs.jpg"),
      // The bucket of an earlier draft of the spec: gone, never touched.
      purge("44444444-4444-4444-8444-444444444444", FILE_B, "review-held"),
    ],
  });
  const response = await handleCleanup(request(), fake.deps);
  deepStrictEqual(await response.json(), { processed: 0, failed: 0, purged: 0, purge_failed: 4 });
  strictEqual(fake.calls.length, 0, "Storage is never called");
  ok(fake.purged.every((p) => !p.ok && p.errorCode === "invalid_item"));
});

Deno.test("photos: the step never holds the accounts, and the accounts never hold it", async () => {
  const both = fakeDeps([row("d1", PROFILE_A)], {
    config: {
      ...withStorage,
      posthog: { apiKey: POSTHOG_KEY, projectId: "1", apiHost: "https://posthog.test" },
    },
    purges: [purge(PURGE_1, FILE_A)],
  });
  both.deps.store.claimPurges = () => Promise.reject(new Error("db down"));
  const response = await handleCleanup(request(), both.deps);
  strictEqual(response.status, 200);
  deepStrictEqual(await response.json(), { processed: 1, failed: 0, purged: 0, purge_failed: 0 });
  strictEqual(both.finished.length, 1, "the account step was recorded");

  const accountsDown = fakeDeps([], { config: withStorage, purges: [purge(PURGE_1, FILE_A)] });
  accountsDown.deps.store.claim = () => Promise.reject(new Error("db down"));
  accountsDown.deps.fetch = (() => Promise.resolve(new Response("[]"))) as typeof fetch;
  const down = await handleCleanup(request(), accountsDown.deps);
  strictEqual(down.status, 500, "the claim of the accounts still answers 500");
  deepStrictEqual(accountsDown.purged.map((p) => p.ok), [true], "but the photos were purged");
});

Deno.test("photos: a failure to write back counts as failed and goes on", async () => {
  const fake = fakeDeps([], {
    config: withStorage,
    purges: [purge(PURGE_1, FILE_A), purge(PURGE_2, FILE_B)],
  });
  fake.deps.fetch = (() => Promise.resolve(new Response("[]"))) as typeof fetch;
  let n = 0;
  fake.deps.store.finishPurge = () =>
    ++n === 1 ? Promise.reject(new Error("db down")) : Promise.resolve();
  const body = await (await handleCleanup(request(), fake.deps)).json();
  deepStrictEqual(body, { processed: 0, failed: 0, purged: 1, purge_failed: 1 });
});

Deno.test("photos: no bucket, file path or key reaches the console or Sentry", async () => {
  const sentry = fakeSentryFetch();
  const reporter = createReporter({ dsn: DSN, environment: "staging", fetch: sentry.fetch });
  const fake = fakeDeps([], {
    config: withStorage,
    reporter,
    purges: [purge(PURGE_1, FILE_A), purge(PURGE_2, FILE_B), purge(PURGE_3, "../x.jpg")],
  });
  fake.deps.fetch =
    storageRoute((name) =>
      name === FILE_A
        ? Response.json({ statusCode: "400", error: `bad ${FILE_A}` }, { status: 400 })
        : new Response("[]")
    ).fetch;
  const { output } = await captureConsole(() => handleCleanup(request(), fake.deps));
  const sent = sentry.raw.join("\n");
  for (const forbidden of [FILE_A, FILE_B, "review-media", "../x.jpg", SERVICE_KEY, STORAGE_URL]) {
    ok(!output.includes(forbidden), `the log must not contain ${forbidden}`);
    ok(!sent.includes(forbidden), `Sentry must not get ${forbidden}`);
  }
  ok(output.includes(PURGE_1), "the id of the queue row identifies the file");
  deepStrictEqual(
    sentry.events.map((e) => e.tags),
    [
      { fn: "account-cleanup", step: "media", code: "storage_400", purgeId: PURGE_1 },
      { fn: "account-cleanup", step: "media", code: "invalid_item", purgeId: PURGE_3 },
    ],
  );
});

Deno.test("contract: the purge row schema needs its id, bucket and name", () => {
  const good = purge(PURGE_1, FILE_A);
  ok(purgeRowSchema.safeParse(good).success);
  for (const key of ["purge_id", "bucket", "name"] as const) {
    const { [key]: _removed, ...rest } = good;
    ok(!purgeRowSchema.safeParse(rest).success, `without ${key} it is refused`);
  }
});

// ------------------------------------------- contract (spec 007, T060) --

Deno.test("contract: the example answer of claim_review_media_purges keeps its shape", () => {
  ok(purgeFixture.length > 0);
  for (const row of purgeFixture) {
    deepStrictEqual(Object.keys(row).sort(), ["bucket", "name", "purge_id"]);
    ok(purgeRowSchema.safeParse(row).success, `the parser accepts ${row.purge_id}`);
    for (const key of ["purge_id", "bucket", "name"] as const) {
      const { [key]: _removed, ...rest } = row;
      ok(!purgeRowSchema.safeParse(rest).success, `without ${key} it is refused`);
    }
  }
});

Deno.test("contract: the step deletes every file of the example answer and confirms its id", async () => {
  const fake = fakeDeps([], { config: withStorage, purges: purgeFixture as PurgeRow[] });
  const storage = storageRoute(() => Response.json([{ name: "x" }]));
  fake.deps.fetch = storage.fetch;
  const response = await handleCleanup(request(), fake.deps);
  deepStrictEqual(await response.json(), {
    processed: 0,
    failed: 0,
    purged: purgeFixture.length,
    purge_failed: 0,
  });
  deepStrictEqual(
    storage.deletes.map((d) => d.url),
    purgeFixture.map((r) => `${STORAGE_URL}/storage/v1/object/${r.bucket}/${r.name}`),
  );
  deepStrictEqual(
    fake.purged,
    purgeFixture.map((r) => ({ purgeId: r.purge_id, ok: true, errorCode: undefined })),
  );
});

// ------------------------------------------------- second factor (010) --

const AUTH_SERVICE_KEY = "service-role-fake-auth-0123456789";
const FACTOR = "f1000000-0000-4000-8000-000000000001";

function factorConfig(withProject = true): CleanupConfig {
  return {
    cleanupSecret: SECRET,
    posthog: { apiKey: POSTHOG_KEY, projectId: "1", apiHost: "https://posthog.test" },
    storage: withProject
      ? { url: "https://proj.supabase.test", serviceRoleKey: AUTH_SERVICE_KEY }
      : undefined,
  };
}

function authRoute(answer: (method: string, path: string) => Response): Route {
  return (url, init) =>
    url.pathname.startsWith("/auth/v1/admin/")
      ? answer(init?.method ?? "GET", url.pathname)
      : personFound(url, init);
}

Deno.test("second factor: the factors of the deleted account leave Auth, then done", async () => {
  const { deps, finished, calls } = fakeDeps(
    [row("del-1", PROFILE_A, { analytics_pending: false, second_factor_pending: true })],
    {
      config: factorConfig(),
      route: authRoute((method) =>
        method === "GET" ? Response.json([{ id: FACTOR }]) : new Response(null, { status: 200 })
      ),
    },
  );
  await handleCleanup(request(), deps);
  deepStrictEqual(finished, [{
    deletionId: "del-1",
    step: "second_factor",
    outcome: "done",
    errorCode: undefined,
  }]);
  deepStrictEqual(calls.map((c) => [c.method, new URL(c.url).pathname]), [
    ["GET", `/auth/v1/admin/users/${PROFILE_A}/factors`],
    ["DELETE", `/auth/v1/admin/users/${PROFILE_A}/factors/${FACTOR}`],
  ]);
});

Deno.test("second factor: an account Auth no longer has is done, so a second run is harmless", async () => {
  const pending = row("del-1", PROFILE_A, {
    analytics_pending: false,
    second_factor_pending: true,
  });
  const { deps, finished } = fakeDeps([pending, pending], {
    config: factorConfig(),
    route: authRoute(() => new Response("{}", { status: 404 })),
  });
  await handleCleanup(request(), deps);
  await handleCleanup(request(), deps);
  deepStrictEqual(finished.map((f) => [f.step, f.outcome]), [
    ["second_factor", "done"],
    ["second_factor", "done"],
  ]);
});

Deno.test("second factor: not pending, or a row of the database before 010, is not touched", async () => {
  const { deps, finished, calls } = fakeDeps(
    [row("del-1", PROFILE_A), row("del-2", PROFILE_B, { second_factor_pending: false })],
    { config: factorConfig() },
  );
  await handleCleanup(request(), deps);
  ok(!finished.some((f) => f.step === "second_factor"));
  ok(!calls.some((c) => c.url.includes("/auth/v1/")));
});

Deno.test("second factor: without the project config it stays pending as not_configured", async () => {
  const { deps, finished } = fakeDeps(
    [row("del-1", PROFILE_A, { analytics_pending: false, second_factor_pending: true })],
    { config: factorConfig(false) },
  );
  await handleCleanup(request(), deps);
  deepStrictEqual(finished.map((f) => [f.step, f.outcome]), [["second_factor", "not_configured"]]);
});

Deno.test("second factor: a failure of Auth fails the step, goes to Sentry, never with the account id", async () => {
  const sentry = fakeSentryFetch();
  const { deps, finished } = fakeDeps(
    [row("del-1", PROFILE_A, { second_factor_pending: true })],
    {
      config: factorConfig(),
      route: authRoute(() => new Response(null, { status: 503 })),
      reporter: createReporter({ dsn: "https://k@o0.ingest.sentry.io/1", fetch: sentry.fetch }),
    },
  );
  const { result, output } = await captureConsole(() => handleCleanup(request(), deps));
  deepStrictEqual(await result.json(), { processed: 1, failed: 1, purged: 0, purge_failed: 0 });
  deepStrictEqual(finished.map((f) => [f.step, f.outcome, f.errorCode]), [
    ["analytics", "done", undefined],
    ["second_factor", "failed", "auth_5xx"],
  ]);
  const sent = JSON.stringify(sentry.events);
  for (const secret of [PROFILE_A, AUTH_SERVICE_KEY, FACTOR]) {
    ok(!output.includes(secret), `the log must not carry ${secret}`);
    ok(!sent.includes(secret), `Sentry must not get ${secret}`);
  }
  ok(sent.includes("auth_5xx"));
});

// Spec 010, T054: the example answer of claim_account_cleanups with the
// second factor pending (supabase/tests/fixtures/generate.sh). The generator
// drops deletion_id and profile_id, which change on every run; the test puts
// them back and the rest goes to the handler as the database wrote it.
const CLEANUP_ROW_KEYS = [
  "analytics_pending",
  "apple_key_version",
  "apple_pending",
  "apple_refresh_token_ciphertext",
  "deletion_id",
  "profile_id",
  "second_factor_pending",
];

Deno.test("contract: the example row of claim_account_cleanups has the fields of CleanupRow", () => {
  strictEqual(secondFactorFixture.length, 1);
  const fixture = secondFactorFixture[0];
  deepStrictEqual(
    [...Object.keys(fixture), "deletion_id", "profile_id"].sort(),
    CLEANUP_ROW_KEYS,
  );
  strictEqual(fixture.second_factor_pending, true);
  strictEqual(typeof fixture.analytics_pending, "boolean");
  strictEqual(typeof fixture.apple_pending, "boolean");
});

Deno.test("contract: the example row runs the analytics and second factor steps to done", async () => {
  const fixture: CleanupRow = {
    ...(secondFactorFixture[0] as Omit<CleanupRow, "deletion_id" | "profile_id">),
    deletion_id: "del-fixture",
    profile_id: PROFILE_A,
  };
  const { deps, finished, calls } = fakeDeps([fixture], {
    config: factorConfig(),
    route: authRoute((method) =>
      method === "GET" ? Response.json([{ id: FACTOR }]) : new Response(null, { status: 200 })
    ),
  });
  const response = await handleCleanup(request(), deps);
  deepStrictEqual(await response.json(), { processed: 1, failed: 0, purged: 0, purge_failed: 0 });
  deepStrictEqual(finished.map((f) => [f.deletionId, f.step, f.outcome]), [
    ["del-fixture", "analytics", "done"],
    ["del-fixture", "second_factor", "done"],
  ]);
  ok(calls.some((c) => c.url.endsWith(`/auth/v1/admin/users/${PROFILE_A}/factors/${FACTOR}`)));
});
