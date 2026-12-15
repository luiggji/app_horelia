// deno test for second-step (spec 010, T050). Auth, the database and the
// Auth admin API are fakes; the console and Sentry are spied on so no code,
// e-mail, account id, factor id nor token ever leaves.
import { deepStrictEqual, ok, strictEqual } from "node:assert/strict";
import {
  ALREADY_USED,
  type AuthAnswer,
  BEFORE_THE_CHECK,
  handleSecondStep,
  INVALID,
  LOCKED,
  NOT_REGISTERED,
  parseAllowedOrigins,
  readAttemptClaim,
  readCodeUse,
  readResetRequest,
  readSessionMark,
  readYes,
  type ResetRequest,
  type SecondStepDeps,
  SESSION_ENDED,
  sessionIdOf,
} from "./handler.ts";
import { fakeSentryFetch } from "../_shared/fake_sentry.ts";
import { createReporter } from "../_shared/sentry.ts";
// The example answers of the database (supabase/tests/fixtures/generate.sh).
import claimAnswer from "../../tests/fixtures/rpc/claim_second_step_attempt.json" with {
  type: "json",
};
import claimLockingAnswer from "../../tests/fixtures/rpc/claim_second_step_attempt.locked.json" with {
  type: "json",
};
import claimRefusedAnswer from "../../tests/fixtures/rpc/claim_second_step_attempt.not_allowed.json" with {
  type: "json",
};
import releaseAnswer from "../../tests/fixtures/rpc/release_second_step_attempt.json" with {
  type: "json",
};
import useCodeAnswer from "../../tests/fixtures/rpc/use_second_step_code.json" with {
  type: "json",
};
import useCodeAgainAnswer from "../../tests/fixtures/rpc/use_second_step_code.already_used.json" with {
  type: "json",
};
import codeNotRegisteredAnswer from "../../tests/fixtures/rpc/use_second_step_code.refusal.factor_not_registered.json" with {
  type: "json",
};
import sessionNotRegisteredAnswer from "../../tests/fixtures/rpc/record_second_step_session.refusal.factor_not_registered.json" with {
  type: "json",
};
import sessionEndedAnswer from "../../tests/fixtures/rpc/record_second_step_session.refusal.session_ended.json" with {
  type: "json",
};
import recoveryCodeAnswer from "../../tests/fixtures/rpc/use_recovery_code.json" with {
  type: "json",
};
import resetRequestAnswer from "../../tests/fixtures/rpc/get_second_factor_reset_request.json" with {
  type: "json",
};

const SESSION_ID = "5e550000-0000-4000-8000-000000000001";
const ADMIN_SESSION_ID = "5e550000-0000-4000-8000-00000000000d";

/** A JWT with these claims (the signature is Auth's business: `/user` takes it). */
function jwt(claims: Record<string, unknown>): string {
  const part = (value: unknown) =>
    btoa(JSON.stringify(value)).replaceAll("+", "-").replaceAll("/", "_").replace(/=+$/, "");
  return `${part({ alg: "HS256", typ: "JWT" })}.${part(claims)}.fake-signature`;
}

const TOKEN = jwt({ sub: "user", session_id: SESSION_ID, aal: "aal1" });
const ADMIN_TOKEN = jwt({ sub: "admin", session_id: ADMIN_SESSION_ID, aal: "aal2" });
/** Taken by Auth, but with no session (a token of another kind). */
const NO_SESSION_TOKEN = jwt({ sub: "user", aal: "aal1" });
const USER = "a0000000-0000-4000-8000-00000000000a";
const ADMIN = "d0000000-0000-4000-8000-00000000000d";
const FACTOR = "f1000000-0000-4000-8000-000000000001";
const REQUEST_ID = "e1000000-0000-4000-8000-000000000001";
const RIGHT = "123456";
const RECOVERY = "ABCD-EFGH-1234";
const SERVICE_KEY = "service-role-fake-0123456789abcdef";
const T0 = Date.UTC(2026, 12 - 1, 7, 12, 0, 0);
const MINUTE = 60_000;
/** The session Auth gives after verify (ADR-0038: aal2, `amr` with totp, any order). */
const SESSION = {
  access_token: "eyJ.aal2-token.sig",
  refresh_token: "refresh-fake",
  token_type: "bearer",
  expires_in: 3600,
};

/** The database: the count and lock of private.second_factor_attempts, the codes, the history. */
function fakeWorld(options: {
  resetRequest?: ResetRequest;
  authDown?: boolean;
  /** What `verify` alone answers, whatever the code (the challenge goes through). */
  verifyAnswer?: { status: number; errorCode?: string };
  adminStatus?: number;
} = {}) {
  let now = T0;
  let claims = 0;
  let releases = 0;
  const attempts = { failures: 0, lockedUntil: null as string | null };
  const recoveryCodes = new Set([RECOVERY]);
  const resets: Array<[string, string, string]> = [];
  const sessions: Array<[string, string]> = [];
  const authCalls: string[] = [];
  const adminCalls: string[] = [];
  const usedSteps = new Map<string, number>();
  const marksFactors: string[] = [];
  let factors = [FACTOR];
  let request = options.resetRequest ??
    { state: "pending", profileId: USER, reason: "Identidade conferida pelo WhatsApp" };

  const answerAuth = <T>(body: T): AuthAnswer<T> =>
    options.authDown ? { ok: false, status: 503 } : { ok: true, body };

  const deps: SecondStepDeps = {
    now: () => now,
    project: { url: "https://proj.supabase.test", serviceRoleKey: SERVICE_KEY },
    // As private.claim_second_step_attempt and its two companions.
    store: {
      claimAttempt() {
        claims++;
        if (attempts.lockedUntil && Date.parse(attempts.lockedUntil) <= now) {
          attempts.failures = 0;
          attempts.lockedUntil = null;
        }
        if (attempts.lockedUntil) {
          return Promise.resolve({ allowed: false, lockedUntil: attempts.lockedUntil });
        }
        attempts.failures++;
        if (attempts.failures >= 5) {
          attempts.lockedUntil = new Date(now + 15 * MINUTE).toISOString();
        }
        return Promise.resolve({ allowed: true, lockedUntil: attempts.lockedUntil });
      },
      releaseAttempt() {
        releases++;
        if (attempts.failures > 0) {
          attempts.failures--;
          if (attempts.failures < 5) attempts.lockedUntil = null;
        }
        return Promise.resolve();
      },
      // As private.use_second_step_code: the step of 30 s per person and
      // factor; the same step or the one before it is refused.
      useCode(profileId, factorId) {
        const key = `${profileId}/${factorId}`;
        const step = Math.floor(now / 30_000);
        const last = usedSteps.get(key);
        if (last !== undefined && last >= step - 1) return Promise.resolve("used" as const);
        usedSteps.set(key, step);
        return Promise.resolve("ok" as const);
      },
      clearAttempts() {
        attempts.failures = 0;
        attempts.lockedUntil = null;
        return Promise.resolve();
      },
      recordSession(profileId, sessionId, factorId) {
        sessions.push([profileId, sessionId]);
        marksFactors.push(factorId);
        return Promise.resolve("ok" as const);
      },
      useRecoveryCode(_profileId, code) {
        return Promise.resolve(recoveryCodes.delete(code));
      },
      resetSecondFactor(profileId, reason, actor) {
        resets.push([profileId, reason, actor]);
        if (request.state === "pending") {
          request = { state: "done" };
        }
        return Promise.resolve();
      },
      resetRequest(callerToken) {
        return Promise.resolve(callerToken === ADMIN_TOKEN ? request : { state: "forbidden" });
      },
    },
    auth: {
      user(token) {
        authCalls.push("user");
        if (token === TOKEN || token === NO_SESSION_TOKEN) return Promise.resolve({ id: USER });
        if (token === ADMIN_TOKEN) return Promise.resolve({ id: ADMIN });
        return Promise.resolve(null);
      },
      challenge(token, factorId) {
        authCalls.push("challenge");
        if (token !== TOKEN || factorId !== FACTOR) {
          return Promise.resolve({ ok: false, status: 422, errorCode: "mfa_factor_not_found" });
        }
        return Promise.resolve(answerAuth({ id: "challenge-1" }));
      },
      verify(_token, _factorId, _challengeId, code) {
        authCalls.push("verify");
        if (options.authDown) return Promise.resolve({ ok: false, status: 503 });
        if (options.verifyAnswer) return Promise.resolve({ ok: false, ...options.verifyAnswer });
        return Promise.resolve(
          code === RIGHT
            ? { ok: true, body: SESSION }
            : { ok: false, status: 422, errorCode: "mfa_verification_failed" },
        );
      },
    },
    fetch: ((input: string | URL | Request, init?: RequestInit) => {
      const path = new URL(String(input)).pathname;
      const method = init?.method ?? "GET";
      adminCalls.push(`${method} ${path}`);
      if (options.adminStatus) {
        return Promise.resolve(new Response(null, { status: options.adminStatus }));
      }
      if (method === "GET") {
        return Promise.resolve(Response.json(factors.map((id) => ({ id, factor_type: "totp" }))));
      }
      factors = factors.filter((id) => !path.endsWith(id));
      return Promise.resolve(new Response(null, { status: 200 }));
    }) as typeof fetch,
  };
  return {
    deps,
    attempts,
    resets,
    sessions,
    marksFactors,
    authCalls,
    adminCalls,
    factors: () => factors,
    claims: () => claims,
    releases: () => releases,
    advance: (ms: number) => (now += ms),
  };
}

function post(path: string, body: unknown, token: string | null = TOKEN): Request {
  const headers = new Headers({ "Content-Type": "application/json" });
  if (token) headers.set("Authorization", `Bearer ${token}`);
  return new Request(`http://localhost/functions/v1/second-step/${path}`, {
    method: "POST",
    headers,
    body: typeof body === "string" ? body : JSON.stringify(body),
  });
}

const verifyBody = (code: string) => ({ factor_id: FACTOR, code });

async function answer(response: Response) {
  return { status: response.status, body: await response.json() };
}

Deno.test("verify: the right code answers the session at aal2 and clears the count", async () => {
  const world = fakeWorld();
  world.attempts.failures = 3;
  const res = await answer(await handleSecondStep(post("verify", verifyBody(RIGHT)), world.deps));
  deepStrictEqual(res, { status: 200, body: { session: SESSION } });
  strictEqual(world.attempts.failures, 0);
  deepStrictEqual(world.authCalls, ["user", "challenge", "verify"]);
});

Deno.test("verify: the right code marks the session of the token in the database (M1)", async () => {
  const world = fakeWorld();
  strictEqual(
    (await handleSecondStep(post("verify", verifyBody(RIGHT)), world.deps)).status,
    200,
  );
  deepStrictEqual(world.sessions, [[USER, SESSION_ID]]);
});

Deno.test("verify: a wrong code, a lock or Auth refusing never marks the session", async () => {
  const world = fakeWorld();
  await handleSecondStep(post("verify", verifyBody("000000")), world.deps);
  world.attempts.lockedUntil = new Date(T0 + MINUTE).toISOString();
  await handleSecondStep(post("verify", verifyBody(RIGHT)), world.deps);
  const down = fakeWorld({ authDown: true });
  await handleSecondStep(post("verify", verifyBody(RIGHT)), down.deps);
  deepStrictEqual([...world.sessions, ...down.sessions], []);
});

Deno.test("verify: the session cannot be marked: 500, and the person tries again", async () => {
  const world = fakeWorld();
  world.deps.store.recordSession = () => Promise.reject(new Error("session_record_failed"));
  const res = await handleSecondStep(post("verify", verifyBody(RIGHT)), world.deps);
  strictEqual(res.status, 500);
});

Deno.test("a token Auth takes but with no session_id is 401, before any check", async () => {
  const world = fakeWorld();
  for (const [path, body] of [["verify", verifyBody(RIGHT)], ["recover", { code: RECOVERY }]]) {
    const res = await handleSecondStep(post(path as string, body, NO_SESSION_TOKEN), world.deps);
    strictEqual(res.status, 401, String(path));
  }
  deepStrictEqual(world.authCalls, ["user", "user"]);
  deepStrictEqual(world.sessions, []);
  deepStrictEqual(world.factors(), [FACTOR]);
});

Deno.test("sessionIdOf reads only a uuid session_id of a three-part token", () => {
  strictEqual(sessionIdOf(TOKEN), SESSION_ID);
  strictEqual(sessionIdOf(NO_SESSION_TOKEN), undefined);
  strictEqual(sessionIdOf(jwt({ session_id: "not-a-uuid" })), undefined);
  strictEqual(sessionIdOf(jwt({ session_id: 42 })), undefined);
  strictEqual(sessionIdOf("eyJ.not-base64-json.sig"), undefined);
  strictEqual(sessionIdOf("only-one-part"), undefined);
});

Deno.test("verify: a wrong code is counted and answers 409 second_step_invalid", async () => {
  const world = fakeWorld();
  const res = await answer(
    await handleSecondStep(post("verify", verifyBody("000000")), world.deps),
  );
  deepStrictEqual(res, { status: 409, body: { code: INVALID, locked_until: null } });
  strictEqual(world.attempts.failures, 1);
});

Deno.test("verify: the fifth wrong code locks for 15 minutes, and then Auth is not called", async () => {
  const world = fakeWorld();
  for (let i = 1; i <= 4; i++) {
    const res = await handleSecondStep(post("verify", verifyBody("000000")), world.deps);
    strictEqual((await res.json()).code, INVALID, `failure ${i}`);
  }
  const fifth = await answer(
    await handleSecondStep(post("verify", verifyBody("000000")), world.deps),
  );
  const until = new Date(T0 + 15 * MINUTE).toISOString();
  deepStrictEqual(fifth, { status: 409, body: { code: LOCKED, locked_until: until } });

  const calls = world.authCalls.length;
  const right = await answer(await handleSecondStep(post("verify", verifyBody(RIGHT)), world.deps));
  deepStrictEqual(right, { status: 409, body: { code: LOCKED, locked_until: until } });
  deepStrictEqual(world.authCalls.slice(calls), ["user"], "locked: neither challenge nor verify");
});

Deno.test("verify: a lock that is past is no lock: the right code goes through", async () => {
  const world = fakeWorld();
  world.attempts.failures = 5;
  world.attempts.lockedUntil = new Date(T0 + 15 * MINUTE).toISOString();
  world.advance(15 * MINUTE + 1);
  const res = await answer(await handleSecondStep(post("verify", verifyBody(RIGHT)), world.deps));
  strictEqual(res.status, 200);
  strictEqual(world.attempts.lockedUntil, null);
});

Deno.test("verify: a factor that is not hers or Auth refusing never counts as an attempt", async () => {
  const world = fakeWorld();
  const other = await answer(
    await handleSecondStep(
      post("verify", { factor_id: "f2000000-0000-4000-8000-000000000002", code: RIGHT }),
      world.deps,
    ),
  );
  deepStrictEqual(other, { status: 400, body: { code: "invalid_factor" } });
  const down = fakeWorld({ authDown: true });
  const res = await answer(await handleSecondStep(post("verify", verifyBody(RIGHT)), down.deps));
  deepStrictEqual(res, { status: 503, body: { code: "auth_unavailable" } });
  strictEqual(world.attempts.failures + down.attempts.failures, 0);
});

Deno.test("verify: the try is claimed before Auth is called, once per call (R-N5)", async () => {
  const world = fakeWorld();
  world.deps.auth.challenge = () => {
    world.authCalls.push("challenge");
    strictEqual(world.attempts.failures, 1, "counted before the code is checked");
    return Promise.resolve({ ok: true, body: { id: "challenge-1" } });
  };
  await handleSecondStep(post("verify", verifyBody("000000")), world.deps);
  strictEqual(world.claims(), 1);
  strictEqual(world.attempts.failures, 1, "a wrong code is not counted twice");
});

Deno.test("verify: ten wrong codes at once never check more than five (R-N5)", async () => {
  const world = fakeWorld();
  const answers = await Promise.all(
    Array.from(
      { length: 10 },
      () => handleSecondStep(post("verify", verifyBody("000000")), world.deps).then(answer),
    ),
  );
  strictEqual(world.authCalls.filter((c) => c === "verify").length, 5);
  strictEqual(
    answers.filter((a) => a.body.code === LOCKED).length,
    6,
    "the fifth and the five refused",
  );
  strictEqual(answers.filter((a) => a.body.code === INVALID).length, 4);
  strictEqual(world.attempts.failures, 5);
});

Deno.test("verify: the fifth try is right: it goes through and clears the lock it put", async () => {
  const world = fakeWorld();
  world.attempts.failures = 4;
  const res = await answer(await handleSecondStep(post("verify", verifyBody(RIGHT)), world.deps));
  strictEqual(res.status, 200);
  deepStrictEqual(world.attempts, { failures: 0, lockedUntil: null });
});

Deno.test("verify: a call Auth refuses for another reason gives its try back", async () => {
  const world = fakeWorld();
  world.attempts.failures = 4;
  await handleSecondStep(
    post("verify", { factor_id: "f2000000-0000-4000-8000-000000000002", code: RIGHT }),
    world.deps,
  );
  deepStrictEqual(
    world.attempts,
    { failures: 4, lockedUntil: null },
    "the fifth claim was given back",
  );
  strictEqual(world.releases(), 1);
  const down = fakeWorld({ authDown: true });
  await handleSecondStep(post("verify", verifyBody(RIGHT)), down.deps);
  strictEqual(down.attempts.failures, 0);
  strictEqual(down.releases(), 1);
});

Deno.test("verify (R-N7): an answer of Auth not known to come before the check counts", async () => {
  // A later Auth that renames mfa_verification_failed, or answers without a code.
  for (const errorCode of ["mfa_code_mismatch", undefined]) {
    const sentry = fakeSentryFetch();
    const world = fakeWorld({ verifyAnswer: { status: 422, errorCode } });
    world.deps.reporter = createReporter({
      dsn: "https://k@o0.ingest.sentry.io/1",
      fetch: sentry.fetch,
    });
    const res = await answer(
      await handleSecondStep(post("verify", verifyBody("000000")), world.deps),
    );
    deepStrictEqual(res, { status: 409, body: { code: INVALID, locked_until: null } });
    strictEqual(world.attempts.failures, 1, `${errorCode}: counted`);
    strictEqual(world.releases(), 0, `${errorCode}: not given back`);
    strictEqual(sentry.events.length, 1, `${errorCode}: Sentry knows Auth changed`);
  }
});

Deno.test("verify (R-N7): five unknown answers in a row lock, like five wrong codes", async () => {
  const world = fakeWorld({ verifyAnswer: { status: 400, errorCode: "something_new" } });
  for (let i = 1; i <= 4; i++) {
    const res = await handleSecondStep(post("verify", verifyBody("000000")), world.deps);
    strictEqual((await res.json()).code, INVALID, `answer ${i}`);
  }
  const fifth = await answer(
    await handleSecondStep(post("verify", verifyBody("000000")), world.deps),
  );
  const until = new Date(T0 + 15 * MINUTE).toISOString();
  deepStrictEqual(fifth, { status: 409, body: { code: LOCKED, locked_until: until } });
  deepStrictEqual(world.attempts, { failures: 5, lockedUntil: until });
});

Deno.test("verify (R-N7): Auth down or silent after the challenge counts, and answers 503", async () => {
  for (const status of [500, 503, 0]) {
    const world = fakeWorld({ verifyAnswer: { status } });
    const res = await answer(await handleSecondStep(post("verify", verifyBody(RIGHT)), world.deps));
    deepStrictEqual(res, { status: 503, body: { code: "auth_unavailable" } }, `${status}`);
    strictEqual(world.attempts.failures, 1, `${status}: the code may have been checked`);
    strictEqual(world.releases(), 0);
  }
  // The fifth: the lock it put is what the person sees.
  const world = fakeWorld({ verifyAnswer: { status: 503 } });
  world.attempts.failures = 4;
  const res = await answer(await handleSecondStep(post("verify", verifyBody(RIGHT)), world.deps));
  const until = new Date(T0 + 15 * MINUTE).toISOString();
  deepStrictEqual(res, { status: 409, body: { code: LOCKED, locked_until: until } });
});

Deno.test("verify (R-N7): the known errors of before the check give the try back", async () => {
  const statusOf: Record<string, number> = {
    bad_json: 400,
    validation_failed: 400,
    no_authorization: 401,
    bad_jwt: 401,
    session_not_found: 403,
    mfa_factor_not_found: 404,
    mfa_challenge_expired: 422,
    mfa_ip_address_mismatch: 422,
    mfa_totp_verify_not_enabled: 422,
    over_request_rate_limit: 429,
  };
  deepStrictEqual([...BEFORE_THE_CHECK].sort(), Object.keys(statusOf).sort());
  for (const [errorCode, status] of Object.entries(statusOf)) {
    const world = fakeWorld({ verifyAnswer: { status, errorCode } });
    world.attempts.failures = 4;
    const res = await answer(await handleSecondStep(post("verify", verifyBody(RIGHT)), world.deps));
    ok(res.status !== 409, `${errorCode}: no second_step_invalid nor lock`);
    deepStrictEqual(world.attempts, { failures: 4, lockedUntil: null }, `${errorCode}: given back`);
    strictEqual(world.releases(), 1, errorCode);
  }
});

Deno.test("verify (R-N7): the wrong code is not reported to Sentry; the right one clears", async () => {
  const sentry = fakeSentryFetch();
  const world = fakeWorld();
  world.deps.reporter = createReporter({
    dsn: "https://k@o0.ingest.sentry.io/1",
    fetch: sentry.fetch,
  });
  await handleSecondStep(post("verify", verifyBody("000000")), world.deps);
  strictEqual(sentry.events.length, 0);
  strictEqual(world.attempts.failures, 1);
  const right = await handleSecondStep(post("verify", verifyBody(RIGHT)), world.deps);
  strictEqual(right.status, 200);
  deepStrictEqual(world.attempts, { failures: 0, lockedUntil: null });
});

Deno.test("the input is checked by zod; no token or a token Auth refuses is 401", async () => {
  const world = fakeWorld();
  for (
    const body of [
      { factor_id: FACTOR, code: "12345" },
      { factor_id: FACTOR, code: "12345a" },
      { factor_id: "x", code: RIGHT },
      { ...verifyBody(RIGHT), extra: 1 },
      "not json",
    ]
  ) {
    const res = await handleSecondStep(post("verify", body), world.deps);
    strictEqual(res.status, 400, JSON.stringify(body));
  }
  strictEqual(
    (await handleSecondStep(post("verify", verifyBody(RIGHT), null), world.deps)).status,
    401,
  );
  strictEqual(
    (await handleSecondStep(post("verify", verifyBody(RIGHT), "someone-else"), world.deps)).status,
    401,
  );
  strictEqual((await handleSecondStep(post("nope", {}), world.deps)).status, 404);
  const get = new Request("http://localhost/second-step/verify", { method: "GET" });
  strictEqual((await handleSecondStep(get, world.deps)).status, 405);
  strictEqual(world.attempts.failures, 0, "a malformed request is not an attempt");
  strictEqual(world.claims(), 0, "nor claims one");
});

Deno.test("recover: a matching code is spent, the factors leave Auth, the history is written", async () => {
  const world = fakeWorld();
  const res = await answer(await handleSecondStep(post("recover", { code: RECOVERY }), world.deps));
  deepStrictEqual(res, { status: 200, body: {} });
  deepStrictEqual(world.factors(), []);
  deepStrictEqual(world.resets, [[USER, "recovery_code", USER]]);
  deepStrictEqual(world.sessions, [], "a recovery code marks no session (R-N4)");
  ok(world.adminCalls.includes(`DELETE /auth/v1/admin/users/${USER}/factors/${FACTOR}`));
});

Deno.test("recover: the session gets no mark; only the first check of a new factor marks it (R-N4)", async () => {
  const world = fakeWorld();
  strictEqual(
    (await handleSecondStep(post("recover", { code: RECOVERY }), world.deps)).status,
    200,
  );
  deepStrictEqual(world.sessions, []);
  // She creates the factor again in Auth and checks it here: now the mark.
  strictEqual(
    (await handleSecondStep(post("verify", verifyBody(RIGHT)), world.deps)).status,
    200,
  );
  deepStrictEqual(world.sessions, [[USER, SESSION_ID]]);
});

Deno.test("recover: Auth admin failing leaves no mark on the session either (R-N4)", async () => {
  const world = fakeWorld({ adminStatus: 500 });
  strictEqual(
    (await handleSecondStep(post("recover", { code: RECOVERY }), world.deps)).status,
    503,
  );
  deepStrictEqual(world.sessions, []);
});

Deno.test("recover: a code used twice is refused the second time and counted", async () => {
  const world = fakeWorld();
  strictEqual(
    (await handleSecondStep(post("recover", { code: RECOVERY }), world.deps)).status,
    200,
  );
  const again = await answer(
    await handleSecondStep(post("recover", { code: RECOVERY }), world.deps),
  );
  deepStrictEqual(again, { status: 409, body: { code: INVALID, locked_until: null } });
  strictEqual(world.attempts.failures, 1);
  strictEqual(world.resets.length, 1);
  strictEqual(world.sessions.length, 0, "no recovery code marks a session");
});

Deno.test("recover: shares the lock with the app codes", async () => {
  const world = fakeWorld();
  for (let i = 0; i < 4; i++) {
    await handleSecondStep(post("verify", verifyBody("000000")), world.deps);
  }
  const fifth = await answer(
    await handleSecondStep(post("recover", { code: "WRONG-CODE-0" }), world.deps),
  );
  strictEqual(fifth.body.code, LOCKED);
  const locked = await answer(
    await handleSecondStep(post("recover", { code: RECOVERY }), world.deps),
  );
  strictEqual(locked.body.code, LOCKED);
  deepStrictEqual(world.factors(), [FACTOR], "locked: the right code is not even checked");
});

Deno.test("recover: Auth admin failing twice answers 503 and goes to Sentry", async () => {
  const sentry = fakeSentryFetch();
  const world = fakeWorld({ adminStatus: 500 });
  world.deps.reporter = createReporter({
    dsn: "https://k@o0.ingest.sentry.io/1",
    fetch: sentry.fetch,
  });
  const res = await answer(await handleSecondStep(post("recover", { code: RECOVERY }), world.deps));
  deepStrictEqual(res, { status: 503, body: { code: "reset_failed" } });
  strictEqual(world.adminCalls.filter((c) => c.startsWith("GET")).length, 2, "tried twice");
  strictEqual(world.resets.length, 0);
  ok(JSON.stringify(sentry.events).includes("auth_5xx"));
});

Deno.test("admin-reset: Horélia resets, once: the history and the e-mail come from the database", async () => {
  const world = fakeWorld();
  const first = await answer(
    await handleSecondStep(
      post("admin-reset", { request_id: REQUEST_ID }, ADMIN_TOKEN),
      world.deps,
    ),
  );
  deepStrictEqual(first, { status: 200, body: {} });
  deepStrictEqual(world.factors(), []);
  deepStrictEqual(world.resets, [[USER, "Identidade conferida pelo WhatsApp", ADMIN]]);
  const again = await handleSecondStep(
    post("admin-reset", { request_id: REQUEST_ID }, ADMIN_TOKEN),
    world.deps,
  );
  strictEqual(again.status, 200);
  strictEqual(world.resets.length, 1, "a second call does nothing again");
});

Deno.test("admin-reset: who is not an admin, or a request that does not exist, is refused", async () => {
  const world = fakeWorld();
  const forbidden = await handleSecondStep(
    post("admin-reset", { request_id: REQUEST_ID }, TOKEN),
    world.deps,
  );
  strictEqual(forbidden.status, 403);
  const missing = fakeWorld({ resetRequest: { state: "not_found" } });
  const res = await handleSecondStep(
    post("admin-reset", { request_id: REQUEST_ID }, ADMIN_TOKEN),
    missing.deps,
  );
  strictEqual(res.status, 404);
  strictEqual(world.adminCalls.length + missing.adminCalls.length, 0);
  strictEqual(world.sessions.length, 0, "admin-reset never marks a session");
  strictEqual(
    (await handleSecondStep(post("admin-reset", { request_id: "x" }, ADMIN_TOKEN), world.deps))
      .status,
    400,
  );
});

Deno.test("without the project config, recover and admin-reset fail closed", async () => {
  const world = fakeWorld();
  world.deps.project = undefined;
  strictEqual(
    (await handleSecondStep(post("recover", { code: RECOVERY }), world.deps)).status,
    500,
  );
  strictEqual(
    (await handleSecondStep(
      post("admin-reset", { request_id: REQUEST_ID }, ADMIN_TOKEN),
      world.deps,
    ))
      .status,
    500,
  );
  strictEqual(world.factors().length, 1);
});

Deno.test("an unexpected error answers 500 and goes to Sentry with no data of the person", async () => {
  const sentry = fakeSentryFetch();
  const world = fakeWorld();
  world.deps.store.claimAttempt = () => Promise.reject(new Error(`db down for ${USER}`));
  world.deps.reporter = createReporter({
    dsn: "https://k@o0.ingest.sentry.io/1",
    fetch: sentry.fetch,
  });
  const res = await handleSecondStep(post("verify", verifyBody(RIGHT)), world.deps);
  strictEqual(res.status, 500);
  const sent = JSON.stringify(sentry.events);
  ok(sent.includes("second-step"));
  ok(!sent.includes(USER), "the account id never reaches Sentry");
});

Deno.test("the log never carries a code, an id or a token", async () => {
  const world = fakeWorld();
  const lines: string[] = [];
  const original = console.log;
  console.log = (...args: unknown[]) => lines.push(args.map(String).join(" "));
  try {
    await handleSecondStep(post("verify", verifyBody(RIGHT)), world.deps);
    await handleSecondStep(post("verify", verifyBody("654321")), world.deps);
    await handleSecondStep(post("recover", { code: RECOVERY }), world.deps);
    await handleSecondStep(
      post("admin-reset", { request_id: REQUEST_ID }, ADMIN_TOKEN),
      world.deps,
    );
  } finally {
    console.log = original;
  }
  const logged = lines.join("\n");
  for (
    const secret of [
      RIGHT,
      "654321",
      RECOVERY,
      USER,
      ADMIN,
      FACTOR,
      REQUEST_ID,
      SESSION_ID,
      TOKEN,
      ADMIN_TOKEN,
      SESSION.access_token,
      SERVICE_KEY,
    ]
  ) {
    ok(!logged.includes(secret), `the log must not carry ${secret}`);
  }
  ok(logged.includes("second_step_verify") && logged.includes(INVALID));
});

// Spec 010, T054: the example answers of the database functions the
// function reads (supabase/tests/fixtures/generate.sh), driven through the
// handler as the store hands them over.

Deno.test("contract: get_second_factor_reset_request answers state, profile_id and reason", async () => {
  deepStrictEqual(Object.keys(resetRequestAnswer).sort(), ["profile_id", "reason", "state"]);
  strictEqual(resetRequestAnswer.state, "pending");
  strictEqual(typeof resetRequestAnswer.profile_id, "string");
  strictEqual(typeof resetRequestAnswer.reason, "string");
  // A pending row, as the store reads it.
  const world = fakeWorld({
    resetRequest: {
      state: "pending",
      profileId: resetRequestAnswer.profile_id,
      reason: resetRequestAnswer.reason,
    },
  });
  const res = await answer(
    await handleSecondStep(
      post("admin-reset", { request_id: REQUEST_ID }, ADMIN_TOKEN),
      world.deps,
    ),
  );
  deepStrictEqual(res, { status: 200, body: {} });
  deepStrictEqual(world.resets, [[
    resetRequestAnswer.profile_id,
    resetRequestAnswer.reason,
    ADMIN,
  ]]);
  ok(
    world.adminCalls.includes(`GET /auth/v1/admin/users/${resetRequestAnswer.profile_id}/factors`),
  );
});

Deno.test("contract: use_recovery_code answers a plain boolean; false is a wrong code", async () => {
  strictEqual(typeof recoveryCodeAnswer, "boolean");
  strictEqual(recoveryCodeAnswer, false);
  const world = fakeWorld();
  // As the store reads it: only `true` spends the code.
  world.deps.store.useRecoveryCode = () => Promise.resolve(recoveryCodeAnswer === true);
  const res = await answer(await handleSecondStep(post("recover", { code: RECOVERY }), world.deps));
  deepStrictEqual(res, { status: 409, body: { code: INVALID, locked_until: null } });
  strictEqual(world.resets.length, 0);
  strictEqual(world.attempts.failures, 1, "the wrong code counts toward the lock");
});

// ---------------------------------------------------------------------------
// Finding M2 of the audit F105: a code opens one session only.
// ---------------------------------------------------------------------------

const OTHER_SESSION_TOKEN = jwt({
  sub: "user",
  session_id: "5e550000-0000-4000-8000-000000000002",
  aal: "aal1",
});

Deno.test("verify (M2): the same code a second time is refused, counted, and marks nothing", async () => {
  const world = fakeWorld();
  const auth = world.deps.auth;
  // Auth takes the second session too, as it does inside its window.
  world.deps.auth = {
    ...auth,
    user: (token) => auth.user(token === OTHER_SESSION_TOKEN ? TOKEN : token),
    challenge: (_token, factorId) => auth.challenge(TOKEN, factorId),
  };
  const first = await answer(await handleSecondStep(post("verify", verifyBody(RIGHT)), world.deps));
  strictEqual(first.status, 200);
  world.advance(10_000);
  const second = await answer(
    await handleSecondStep(post("verify", verifyBody(RIGHT), OTHER_SESSION_TOKEN), world.deps),
  );
  deepStrictEqual(second, { status: 409, body: { code: ALREADY_USED, locked_until: null } });
  deepStrictEqual(world.sessions, [[USER, SESSION_ID]]);
  strictEqual(world.attempts.failures, 1);
});

Deno.test("verify (M2): in the next step the step before is still refused; two later, it passes", async () => {
  const world = fakeWorld();
  world.advance(30_000 - (T0 % 30_000) + 1_000);
  strictEqual((await handleSecondStep(post("verify", verifyBody(RIGHT)), world.deps)).status, 200);
  world.advance(30_000);
  const next = await answer(await handleSecondStep(post("verify", verifyBody(RIGHT)), world.deps));
  deepStrictEqual(next, { status: 409, body: { code: ALREADY_USED, locked_until: null } });
  world.advance(30_000);
  strictEqual((await handleSecondStep(post("verify", verifyBody(RIGHT)), world.deps)).status, 200);
  strictEqual(world.sessions.length, 2);
  strictEqual(world.attempts.failures, 0);
});

Deno.test("verify (M2): a used code that is the fifth try in a row answers the lock", async () => {
  const world = fakeWorld();
  strictEqual((await handleSecondStep(post("verify", verifyBody(RIGHT)), world.deps)).status, 200);
  world.attempts.failures = 4;
  const res = await answer(await handleSecondStep(post("verify", verifyBody(RIGHT)), world.deps));
  strictEqual(res.status, 409);
  strictEqual(res.body.code, LOCKED);
  strictEqual(res.body.locked_until, new Date(T0 + 15 * MINUTE).toISOString());
});

// ---------------------------------------------------------------------------
// CORS: only the origins of the panel (NEGOCIOS_ALLOWED_ORIGINS).
// ---------------------------------------------------------------------------

const PANEL = "https://horelia-negocios.pages.dev";

function preflight(origin: string): Request {
  return new Request("http://localhost/functions/v1/second-step/verify", {
    method: "OPTIONS",
    headers: {
      Origin: origin,
      "Access-Control-Request-Method": "POST",
      "Access-Control-Request-Headers": "authorization, content-type",
    },
  });
}

Deno.test("CORS: OPTIONS from the panel answers 204 with its origin, never *", async () => {
  const world = fakeWorld();
  world.deps.allowedOrigins = [PANEL];
  const res = await handleSecondStep(preflight(PANEL), world.deps);
  strictEqual(res.status, 204);
  strictEqual(res.headers.get("Access-Control-Allow-Origin"), PANEL);
  ok(res.headers.get("Access-Control-Allow-Methods")?.includes("POST"));
  ok(res.headers.get("Access-Control-Allow-Headers")?.includes("authorization"));
  ok(res.headers.get("Vary")?.includes("Origin"));
  deepStrictEqual(world.authCalls, []);
});

Deno.test("CORS: OPTIONS from another origin, or with no list, gets no CORS header", async () => {
  const world = fakeWorld();
  world.deps.allowedOrigins = [PANEL];
  const other = await handleSecondStep(preflight("https://outro.example"), world.deps);
  strictEqual(other.status, 204);
  strictEqual(other.headers.get("Access-Control-Allow-Origin"), null);
  strictEqual(other.headers.get("Access-Control-Allow-Methods"), null);
  world.deps.allowedOrigins = [];
  const empty = await handleSecondStep(preflight(PANEL), world.deps);
  strictEqual(empty.headers.get("Access-Control-Allow-Origin"), null);
});

Deno.test("CORS: a POST from the panel carries its origin; from another, none", async () => {
  const world = fakeWorld();
  world.deps.allowedOrigins = [PANEL];
  const request = post("verify", verifyBody(RIGHT));
  request.headers.set("Origin", PANEL);
  const res = await handleSecondStep(request, world.deps);
  strictEqual(res.status, 200);
  strictEqual(res.headers.get("Access-Control-Allow-Origin"), PANEL);
  strictEqual(res.headers.get("Content-Type"), "application/json");
  const other = post("verify", verifyBody("000000"));
  other.headers.set("Origin", "https://outro.example");
  const refused = await handleSecondStep(other, world.deps);
  strictEqual(refused.status, 409);
  strictEqual(refused.headers.get("Access-Control-Allow-Origin"), null);
});

Deno.test("CORS: the list takes exact origins only, never * nor a pattern", () => {
  deepStrictEqual(
    parseAllowedOrigins(` ${PANEL}/ ,*, https://*.pages.dev,,https://negocios.horelia.com.br `),
    [PANEL, "https://negocios.horelia.com.br"],
  );
  deepStrictEqual(parseAllowedOrigins(undefined), []);
  deepStrictEqual(parseAllowedOrigins(""), []);
});

// ---------------------------------------------------------------------------
// The example answers of the database, read as index.ts reads them
// (contracts/rpc.md; supabase/tests/fixtures/rpc).
// ---------------------------------------------------------------------------

Deno.test("answers: claim_second_step_attempt, allowed, putting the lock and refused", () => {
  deepStrictEqual(readAttemptClaim(claimAnswer), { allowed: true, lockedUntil: null });
  const locking = readAttemptClaim(claimLockingAnswer);
  strictEqual(locking.allowed, true);
  ok(locking.lockedUntil && !Number.isNaN(Date.parse(locking.lockedUntil)));
  const refused = readAttemptClaim(claimRefusedAnswer);
  strictEqual(refused.allowed, false);
  strictEqual(refused.lockedUntil, locking.lockedUntil);
  deepStrictEqual(readAttemptClaim(null), { allowed: false, lockedUntil: null });
});

Deno.test("answers: a claim refused by the database answers the lock, and Auth is not called", async () => {
  const world = fakeWorld();
  world.deps.store.claimAttempt = () => Promise.resolve(readAttemptClaim(claimRefusedAnswer));
  const res = await answer(await handleSecondStep(post("verify", verifyBody(RIGHT)), world.deps));
  deepStrictEqual(res, {
    status: 409,
    body: { code: LOCKED, locked_until: claimRefusedAnswer.locked_until },
  });
  deepStrictEqual(world.authCalls, ["user"]);
});

Deno.test("answers: release_second_step_attempt answers nothing", () => {
  strictEqual(releaseAnswer, null);
});

Deno.test("answers: use_second_step_code and use_recovery_code are plain booleans", async () => {
  strictEqual(readCodeUse(useCodeAnswer, null), "ok");
  strictEqual(readCodeUse(useCodeAgainAnswer, null), "used");
  strictEqual(readYes(recoveryCodeAnswer), false);
  strictEqual(readYes("true"), false);
  const world = fakeWorld();
  world.deps.store.useCode = () => Promise.resolve(readCodeUse(useCodeAgainAnswer, null));
  const res = await answer(await handleSecondStep(post("verify", verifyBody(RIGHT)), world.deps));
  deepStrictEqual(res, { status: 409, body: { code: ALREADY_USED, locked_until: null } });
  deepStrictEqual(world.sessions, []);
});

Deno.test("answers: get_second_factor_reset_request, the row and the refusals", () => {
  deepStrictEqual(readResetRequest(resetRequestAnswer, null), {
    state: "pending",
    profileId: resetRequestAnswer.profile_id,
    reason: resetRequestAnswer.reason,
  });
  deepStrictEqual(readResetRequest({ state: "done" }, null), { state: "done" });
  deepStrictEqual(readResetRequest(null, { code: "42501" }), { state: "forbidden" });
  deepStrictEqual(readResetRequest(null, { code: "P0002" }), { state: "not_found" });
  deepStrictEqual(readResetRequest({ state: "other" }, null), { state: "not_found" });
  let thrown = false;
  try {
    readResetRequest(null, { code: "XX000" });
  } catch {
    thrown = true;
  }
  ok(thrown);
});

// ---------------------------------------------------------------------------
// Review F94 of F109: only the factor of record opens the second step.
// ---------------------------------------------------------------------------

Deno.test("factor of record: a factor that is not hers of record is refused, counted, unmarked", async () => {
  const world = fakeWorld();
  world.deps.store.useCode = () =>
    Promise.resolve(readCodeUse(null, { message: codeNotRegisteredAnswer.message }));
  const res = await answer(await handleSecondStep(post("verify", verifyBody(RIGHT)), world.deps));
  deepStrictEqual(res, { status: 409, body: { code: NOT_REGISTERED, locked_until: null } });
  deepStrictEqual(world.sessions, []);
  strictEqual(world.attempts.failures, 1);
});

Deno.test("factor of record: a session of another factor gets no mark and the try stays", async () => {
  const world = fakeWorld();
  world.attempts.failures = 2;
  world.deps.store.recordSession = () =>
    Promise.resolve(readSessionMark({ message: sessionNotRegisteredAnswer.message }));
  const res = await answer(await handleSecondStep(post("verify", verifyBody(RIGHT)), world.deps));
  deepStrictEqual(res, { status: 409, body: { code: NOT_REGISTERED, locked_until: null } });
  strictEqual(world.attempts.failures, 3);
});

Deno.test("factor of record: the fifth try refused this way answers the lock", async () => {
  const world = fakeWorld();
  world.attempts.failures = 4;
  world.deps.store.useCode = () => Promise.resolve("not_registered" as const);
  const res = await answer(await handleSecondStep(post("verify", verifyBody(RIGHT)), world.deps));
  strictEqual(res.status, 409);
  strictEqual(res.body.code, LOCKED);
  strictEqual(res.body.locked_until, new Date(T0 + 15 * MINUTE).toISOString());
});

Deno.test("factor of record: the refusals of the database, and other errors throw", () => {
  strictEqual(codeNotRegisteredAnswer.message, NOT_REGISTERED);
  strictEqual(sessionNotRegisteredAnswer.message, NOT_REGISTERED);
  strictEqual(readCodeUse(null, { message: codeNotRegisteredAnswer.message }), "not_registered");
  strictEqual(readSessionMark(null), "ok");
  strictEqual(readSessionMark({ message: sessionNotRegisteredAnswer.message }), "not_registered");
  for (
    const read of [
      () => readCodeUse(null, { message: "x" }),
      () => readSessionMark({ message: "x" }),
    ]
  ) {
    let thrown = false;
    try {
      read();
    } catch {
      thrown = true;
    }
    ok(thrown);
  }
});

Deno.test("CORS: plain http only for the local stack", () => {
  deepStrictEqual(
    parseAllowedOrigins(
      "http://negocios.example,http://localhost:3000,http://127.0.0.1:8080,http://localhost,http://localhost.evil.test",
    ),
    ["http://localhost:3000", "http://127.0.0.1:8080", "http://localhost"],
  );
});

// ---------------------------------------------------------------------------
// Review F94 of F109: the reset ends the sessions born before it, and the
// mark takes the factor the code was checked with.
// ---------------------------------------------------------------------------

Deno.test("factor of record: a session born before the reset is refused, counted, unmarked", async () => {
  const world = fakeWorld();
  world.attempts.failures = 1;
  world.deps.store.recordSession = () =>
    Promise.resolve(readSessionMark({ message: sessionEndedAnswer.message }));
  const res = await answer(await handleSecondStep(post("verify", verifyBody(RIGHT)), world.deps));
  deepStrictEqual(res, { status: 409, body: { code: SESSION_ENDED, locked_until: null } });
  strictEqual(world.attempts.failures, 2);
  strictEqual(sessionEndedAnswer.message, SESSION_ENDED);
});

Deno.test("factor of record: the mark goes with the factor of the code checked", async () => {
  const world = fakeWorld();
  strictEqual((await handleSecondStep(post("verify", verifyBody(RIGHT)), world.deps)).status, 200);
  deepStrictEqual(world.marksFactors, [FACTOR]);
});
