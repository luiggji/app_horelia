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
} from "./handler.ts";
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

function fakeDeps(
  rows: CleanupRow[],
  options: { config?: CleanupConfig; route?: Route; reporter?: Reporter } = {},
) {
  const finished: Finished[] = [];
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
    },
    fetch: (input: string | URL | Request, init?: RequestInit) => {
      const url = new URL(input instanceof Request ? input.url : input.toString());
      calls.push({ method: init?.method ?? "GET", url: url.toString() });
      const route = options.route ?? personFound;
      return Promise.resolve(route(url, init));
    },
    reporter: options.reporter,
  };
  return { deps, finished, calls, claims: () => claims };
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
