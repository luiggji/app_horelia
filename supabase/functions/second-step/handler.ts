// second-step: the second factor of the panel (spec 010, T050; FR-023 to
// FR-027; research R3 and R4; ADR-0038; contracts/rpc.md, "Function
// second-step"). Called by the person, with her own token (verify_jwt).
//
// - POST /verify {factor_id, code}: the code of the authenticator app. The
//   try is counted and checked against the lock (5 failures in a row, 15
//   minutes) in one statement of the database, before Auth is called (note
//   R-N5: calls at the same time cannot all pass a lock not yet written);
//   then `challenge` and `verify` of Auth go with the token of the person
//   (never the service role), so the session that comes back is hers, at
//   aal2. A right code clears the count; a refusal of `challenge`, or of
//   `verify` with an error Auth answers before it checks the code
//   (BEFORE_THE_CHECK, note R-N7), gives its try back; any other answer
//   counts. The factor may be one she has just created
//   (its first check), or one already verified.
// - Auth takes a code more than once inside its window (finding M2 of the
//   audit F105): after Auth accepts a code, the time step of 30 s is
//   recorded for the person and the factor (public.use_second_step_code, one
//   statement), and the same step or the one before it is refused with
//   code_already_used. That try stays counted, the session is not marked,
//   and so it does not open the salon.
// - POST /recover {code}: a recovery code. Same claim and count; a code that
//   matches is spent, and the factors of the person leave Auth (she creates
//   one again).
// - After a right code of the app (verify), the session of the token is
//   marked in the database (private.record_second_step_session, finding M1
//   of the security review): the salon gate takes an aal2 session only with
//   this mark, so an aal2 obtained from Auth directly, outside the lock of
//   five failures, does not open the salon. A recovery code marks nothing
//   (note R-N4): its session stays at aal1 and loses its factors, so a
//   factor created on it straight in Auth would find the mark already
//   there. The owner and the manager create the factor again, and its first
//   check here (verify) marks the session; the professional goes on without
//   it (FR-024, NGW-31).
// - POST /admin-reset {request_id}: Horélia, after checking who the person
//   is, resets her second factor. The database decides, with the token of
//   the caller, whether she is an admin with the second step done.
//
// - Only the factor of record of the person opens the second step (review
//   F94 of F109): a factor created or kept straight in Auth is refused with
//   factor_not_registered, counted like a wrong code, and marks nothing.
//   The database keeps the factor of record; the reset frees it.
// - CORS: the panel on the web calls the function from the browser. Only the
//   origins of NEGOCIOS_ALLOWED_ORIGINS (a list split by commas, exact
//   origins, never "*") get Access-Control-Allow-Origin; with the list empty,
//   no browser origin is taken. OPTIONS answers 204.
//
// Nothing of the person goes to the log or to Sentry: no code, e-mail,
// account id, factor id nor token; only the route and a short code.
import { z } from "zod";
import { errorResponse, jsonResponse } from "../_shared/http.ts";
import { logEvent } from "../_shared/log.ts";
import { deleteAllFactors, type ProjectConfig } from "../_shared/auth_admin.ts";
import { noopReporter, type Reporter } from "../_shared/sentry.ts";

/** The database side, with the service role (private.* of contracts/rpc.md). */
export interface SecondStepStore {
  /**
   * public.claim_second_step_attempt: in one statement, refuses while a
   * lock is in force, or counts the try (locking at the fifth in a row).
   * Answers whether the try may go on and the end of the lock now in force
   * (UTC ISO), or null.
   */
  claimAttempt(profileId: string): Promise<AttemptClaim>;
  /**
   * public.release_second_step_attempt: gives back a try that checked no
   * code (a refused challenge, or BEFORE_THE_CHECK).
   */
  releaseAttempt(profileId: string): Promise<void>;
  /**
   * public.use_second_step_code (service role only): records the time step
   * of a code Auth accepted, for the person and the factor. False when the
   * same step or the one before it was already used (finding M2);
   * "not_registered" when the factor is not her factor of record.
   */
  useCode(profileId: string, factorId: string): Promise<CodeUse>;
  /** public.record_second_step_attempt with p_ok true: a right code clears the count. */
  clearAttempts(profileId: string): Promise<void>;
  /**
   * public.record_second_step_session (service role only): marks the
   * session of the token as having passed the second step here, with the
   * factor the code was checked with (never the one Auth keeps on the
   * session). The first time, it registers her factor of record, only for a
   * session born after her last sign-out (review F94 of F109).
   */
  recordSession(profileId: string, sessionId: string, factorId: string): Promise<SessionMark>;
  /** private.use_recovery_code: true when the code matched and is now spent. */
  useRecoveryCode(profileId: string, code: string): Promise<boolean>;
  /** private.reset_second_factor: the history and, when Horélia did it, the e-mail. */
  resetSecondFactor(profileId: string, reason: string, actor: string): Promise<void>;
  /**
   * The reset request of admin_reset_second_factor, read with the token of
   * the caller: the database refuses who is not an admin with the second
   * step done (forbidden) and a request it does not have (not_found).
   */
  resetRequest(callerToken: string, requestId: string): Promise<ResetRequest>;
}

/** The answer of use_second_step_code, as the handler reads it. */
export type CodeUse = "ok" | "used" | "not_registered";

/** The answer of record_second_step_session, as the handler reads it. */
export type SessionMark = "ok" | "not_registered" | "session_ended";

export interface AttemptClaim {
  allowed: boolean;
  lockedUntil: string | null;
}

export type ResetRequest =
  | { state: "pending"; profileId: string; reason: string }
  | { state: "done" }
  | { state: "not_found" }
  | { state: "forbidden" };

/** The Auth API with the token of the person. */
export interface UserAuth {
  /** The account of the token, or null when Auth does not take it. */
  user(token: string): Promise<{ id: string } | null>;
  challenge(token: string, factorId: string): Promise<AuthAnswer<{ id: string }>>;
  verify(
    token: string,
    factorId: string,
    challengeId: string,
    code: string,
  ): Promise<AuthAnswer<Record<string, unknown>>>;
}

/** An answer of Auth: the body, or the HTTP status and `error_code` of the refusal. */
export type AuthAnswer<T> =
  | { ok: true; body: T }
  | { ok: false; status: number; errorCode?: string };

export interface SecondStepDeps {
  store: SecondStepStore;
  auth: UserAuth;
  /** SUPABASE_URL and the service role, for deleting factors; undefined when missing. */
  project?: ProjectConfig;
  fetch: typeof fetch;
  /** The browser origins of the panel (NEGOCIOS_ALLOWED_ORIGINS); none when empty. */
  allowedOrigins?: readonly string[];
  /** Milliseconds since the epoch; a fake clock in the tests. */
  now?: () => number;
  reporter?: Reporter;
}

const FN = "second-step";

/** A code of the authenticator app: six digits. */
const verifySchema = z.object({
  factor_id: z.string().uuid(),
  code: z.string().regex(/^\d{6}$/),
}).strict();

/** A recovery code as the person types it; the database normalizes and checks it. */
const recoverSchema = z.object({
  code: z.string().trim().min(6).max(64).regex(/^[A-Za-z0-9 -]+$/),
}).strict();

const adminResetSchema = z.object({ request_id: z.string().uuid() }).strict();

/** Codes the app shows (horelia_core, ConflictCodes). */
export const INVALID = "second_step_invalid";
export const LOCKED = "second_step_locked";
/** The code was already used to open a session (finding M2). */
export const ALREADY_USED = "code_already_used";
/** The factor is not the factor of record of the person (review F94 of F109). */
export const NOT_REGISTERED = "factor_not_registered";
/** The session was born before her last sign-out (the reset signs her out everywhere). */
export const SESSION_ENDED = "session_ended";

/** The origins of NEGOCIOS_ALLOWED_ORIGINS: exact, with no "*" and no trailing slash. */
export function parseAllowedOrigins(raw: string | undefined): string[] {
  return (raw ?? "")
    .split(",")
    .map((origin) => origin.trim().replace(/\/+$/, ""))
    .filter((origin) =>
      /^https:\/\/[^\s/*]+$/.test(origin) ||
      /^http:\/\/(localhost|127\.0\.0\.1)(:\d+)?$/.test(origin)
    );
}

const CORS_HEADERS = {
  "Access-Control-Allow-Methods": "POST, OPTIONS",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type, x-region",
  "Access-Control-Max-Age": "600",
};

/** The origin of the request when it is one of the panel, or undefined. */
function allowedOrigin(req: Request, deps: SecondStepDeps): string | undefined {
  const origin = req.headers.get("Origin");
  return origin && (deps.allowedOrigins ?? []).includes(origin) ? origin : undefined;
}

/** The answer, with the CORS headers when the origin is one of the panel. */
function withCors(response: Response, origin: string | undefined): Response {
  const headers = new Headers(response.headers);
  headers.append("Vary", "Origin");
  if (origin) {
    headers.set("Access-Control-Allow-Origin", origin);
    for (const [name, value] of Object.entries(CORS_HEADERS)) {
      headers.set(name, value);
    }
  }
  return new Response(response.body, { status: response.status, headers });
}

// ---------------------------------------------------------------------------
// The reading of the answers of the database (contracts/rpc.md), apart from
// the Supabase client of index.ts so the example answers of
// supabase/tests/fixtures/rpc test it.
// ---------------------------------------------------------------------------

/** claim_second_step_attempt: `{allowed, locked_until}`; anything else is no try. */
export function readAttemptClaim(data: unknown): AttemptClaim {
  const row = data as { allowed?: unknown; locked_until?: unknown } | null;
  return {
    allowed: row?.allowed === true,
    lockedUntil: typeof row?.locked_until === "string" ? row.locked_until : null,
  };
}

/**
 * use_second_step_code: `true` (used now) or `false` (already used); the
 * refusal factor_not_registered. Any other error throws.
 */
export function readCodeUse(data: unknown, error: { message?: string } | null): CodeUse {
  if (error) {
    if (error.message === NOT_REGISTERED) {
      return "not_registered";
    }
    throw new Error("use_code_failed");
  }
  return data === true ? "ok" : "used";
}

/**
 * record_second_step_session: no error is the mark; the refusals
 * factor_not_registered and session_ended. Any other error throws.
 */
export function readSessionMark(error: { message?: string } | null): SessionMark {
  if (!error) {
    return "ok";
  }
  if (error.message === NOT_REGISTERED) {
    return "not_registered";
  }
  if (error.message === SESSION_ENDED) {
    return "session_ended";
  }
  throw new Error("session_record_failed");
}

/** use_recovery_code: only `true` is yes. */
export function readYes(data: unknown): boolean {
  return data === true;
}

/**
 * get_second_factor_reset_request, read with the token of the caller: the
 * row, or the refusal by its SQLSTATE. Any other error throws.
 */
export function readResetRequest(
  data: unknown,
  error: { code?: string } | null,
): ResetRequest {
  if (error) {
    if (error.code === "42501") {
      return { state: "forbidden" };
    }
    if (error.code === "P0002") {
      return { state: "not_found" };
    }
    throw new Error("reset_request_failed");
  }
  const row = data as { state?: unknown; profile_id?: unknown; reason?: unknown } | null;
  if (row?.state === "done") {
    return { state: "done" };
  }
  if (row?.state === "pending" && typeof row.profile_id === "string") {
    return {
      state: "pending",
      profileId: row.profile_id,
      reason: typeof row.reason === "string" ? row.reason : "admin",
    };
  }
  return { state: "not_found" };
}

export async function handleSecondStep(req: Request, deps: SecondStepDeps): Promise<Response> {
  const origin = allowedOrigin(req, deps);
  if (req.method === "OPTIONS") {
    return withCors(new Response(null, { status: 204 }), origin);
  }
  const reporter = deps.reporter ?? noopReporter;
  let response: Response;
  try {
    response = await route(req, deps, reporter);
  } catch (error) {
    reporter.reportException(error, { fn: FN, step: "run" });
    logEvent("second_step_unexpected");
    response = errorResponse(500, "unexpected");
  }
  await reporter.flush();
  return withCors(response, origin);
}

async function route(req: Request, deps: SecondStepDeps, reporter: Reporter): Promise<Response> {
  if (req.method !== "POST") {
    return errorResponse(405, "method_not_allowed");
  }
  // The runtime serves the function under /second-step or /functions/v1/second-step.
  const path = new URL(req.url).pathname.replace(/\/+$/, "");
  const action = path.slice(path.lastIndexOf("/") + 1);
  if (action !== "verify" && action !== "recover" && action !== "admin-reset") {
    return errorResponse(404, "not_found");
  }
  const token = bearer(req);
  if (!token) {
    return errorResponse(401, "unauthorized");
  }
  let raw: unknown;
  try {
    raw = await req.json();
  } catch {
    return errorResponse(400, "invalid_request");
  }

  if (action === "admin-reset") {
    const body = adminResetSchema.safeParse(raw);
    if (!body.success) {
      return errorResponse(400, "invalid_request");
    }
    return await adminReset(token, body.data.request_id, deps, reporter);
  }

  const user = await deps.auth.user(token);
  if (!user) {
    return errorResponse(401, "unauthorized");
  }
  // Auth took the token just above, so its claims are the ones Auth signed.
  const sessionId = sessionIdOf(token);
  if (!sessionId) {
    return errorResponse(401, "unauthorized");
  }
  if (action === "verify") {
    const body = verifySchema.safeParse(raw);
    if (!body.success) {
      return errorResponse(400, "invalid_request");
    }
    return await verify(
      token,
      { profileId: user.id, sessionId },
      body.data.factor_id,
      body.data.code,
      deps,
      reporter,
    );
  }
  const body = recoverSchema.safeParse(raw);
  if (!body.success) {
    return errorResponse(400, "invalid_request");
  }
  return await recover({ profileId: user.id, sessionId }, body.data.code, deps, reporter);
}

function bearer(req: Request): string | undefined {
  const header = req.headers.get("Authorization") ?? "";
  const match = /^Bearer\s+(\S+)$/i.exec(header);
  return match?.[1];
}

const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

/**
 * The `session_id` claim of a JWT, or undefined. The signature is not
 * checked here: the caller has Auth take the token first (`/user`).
 */
export function sessionIdOf(token: string): string | undefined {
  const parts = token.split(".");
  if (parts.length !== 3) {
    return undefined;
  }
  try {
    const base64 = parts[1].replaceAll("-", "+").replaceAll("_", "/");
    const padded = base64 + "=".repeat((4 - (base64.length % 4)) % 4);
    const bytes = Uint8Array.from(atob(padded), (c) => c.charCodeAt(0));
    const claims = JSON.parse(new TextDecoder().decode(bytes)) as { session_id?: unknown };
    return typeof claims.session_id === "string" && UUID.test(claims.session_id)
      ? claims.session_id
      : undefined;
  } catch {
    return undefined;
  }
}

/** The person and the session of her token. */
interface Caller {
  profileId: string;
  sessionId: string;
}

/** 409 with the code and the end of the lock (null when not locked). */
function refused(lockedUntil: string | null): Response {
  return jsonResponse(409, {
    code: lockedUntil ? LOCKED : INVALID,
    locked_until: lockedUntil,
  });
}

/** [until] when it is a lock still in force, or null. */
function inForce(until: string | null, deps: SecondStepDeps): string | null {
  if (!until) {
    return null;
  }
  const end = Date.parse(until);
  return Number.isNaN(end) || end <= (deps.now ?? Date.now)() ? null : until;
}

/**
 * Claims the try before any code is checked. Answers the refusal to send
 * when the person is locked, or the lock this try put (the fifth in a row),
 * to answer if the code turns out wrong.
 */
async function claim(
  profileId: string,
  deps: SecondStepDeps,
): Promise<{ refusal: Response } | { lockIfWrong: string | null }> {
  const claimed = await deps.store.claimAttempt(profileId);
  const until = inForce(claimed.lockedUntil, deps);
  if (!claimed.allowed) {
    return { refusal: refused(until ?? claimed.lockedUntil) };
  }
  return { lockIfWrong: until };
}

async function verify(
  token: string,
  caller: Caller,
  factorId: string,
  code: string,
  deps: SecondStepDeps,
  reporter: Reporter,
): Promise<Response> {
  const { profileId } = caller;
  const claimed = await claim(profileId, deps);
  if ("refusal" in claimed) {
    logEvent("second_step_verify", { code: LOCKED });
    return claimed.refusal;
  }
  const challenge = await deps.auth.challenge(token, factorId);
  if (!challenge.ok) {
    await deps.store.releaseAttempt(profileId);
    return authRefusal("verify", "challenge", challenge, reporter);
  }
  const verified = await deps.auth.verify(token, factorId, challenge.body.id, code);
  if (!verified.ok) {
    if (isBeforeTheCheck(verified)) {
      await deps.store.releaseAttempt(profileId);
      return authRefusal("verify", "verify", verified, reporter);
    }
    // Already counted by the claim (note R-N7): a wrong code, or any answer
    // that may have come after Auth checked it.
    return countedRefusal(verified, claimed.lockIfWrong, reporter);
  }
  // Auth took the code; it opens one session only (finding M2), and only
  // with her factor of record (review F94). Either refusal stays counted and
  // marks nothing.
  const use = await deps.store.useCode(profileId, factorId);
  if (use !== "ok") {
    return countedAfterAuth(use === "used" ? ALREADY_USED : NOT_REGISTERED, claimed.lockIfWrong);
  }
  // Auth keeps the session of the token on verify (same session_id, now at
  // aal2): the mark goes to it, before the count is cleared.
  const mark = await deps.store.recordSession(profileId, caller.sessionId, factorId);
  if (mark !== "ok") {
    return countedAfterAuth(
      mark === "session_ended" ? SESSION_ENDED : NOT_REGISTERED,
      claimed.lockIfWrong,
    );
  }
  await deps.store.clearAttempts(profileId);
  logEvent("second_step_verify", { code: "ok" });
  // The session at aal2, the person's own: the app takes it in place of hers.
  return jsonResponse(200, { session: verified.body });
}

/** A code Auth took but that opens nothing here: 409, or the lock this try put. */
function countedAfterAuth(code: string, lockIfWrong: string | null): Response {
  logEvent("second_step_verify", { code: lockIfWrong ? LOCKED : code });
  return jsonResponse(409, { code: lockIfWrong ? LOCKED : code, locked_until: lockIfWrong });
}

async function recover(
  caller: Caller,
  code: string,
  deps: SecondStepDeps,
  reporter: Reporter,
): Promise<Response> {
  const { profileId } = caller;
  const project = deps.project;
  if (!project) {
    logEvent("second_step_recover", { code: "not_configured" });
    return errorResponse(500, "server_misconfigured");
  }
  const claimed = await claim(profileId, deps);
  if ("refusal" in claimed) {
    logEvent("second_step_recover", { code: LOCKED });
    return claimed.refusal;
  }
  if (!(await deps.store.useRecoveryCode(profileId, code))) {
    // Already counted by the claim.
    logEvent("second_step_recover", { code: INVALID });
    return refused(claimed.lockIfWrong);
  }
  await deps.store.clearAttempts(profileId);
  // No mark for this session (note R-N4): see the top of this file. The
  // reset below also removes the marks she had (B3).
  // The code is spent: deleting the factors is tried twice before giving up,
  // since a code cannot be given back.
  let failed = await deleteAllFactors(profileId, project, deps.fetch);
  if (failed) {
    failed = await deleteAllFactors(profileId, project, deps.fetch);
  }
  if (failed) {
    logEvent("second_step_recover", { code: failed });
    reporter.reportFailure({ fn: FN, step: "recover", code: failed });
    return errorResponse(503, "reset_failed");
  }
  await deps.store.resetSecondFactor(profileId, "recovery_code", profileId);
  logEvent("second_step_recover", { code: "ok" });
  return jsonResponse(200, {});
}

async function adminReset(
  token: string,
  requestId: string,
  deps: SecondStepDeps,
  reporter: Reporter,
): Promise<Response> {
  const project = deps.project;
  if (!project) {
    logEvent("second_step_admin_reset", { code: "not_configured" });
    return errorResponse(500, "server_misconfigured");
  }
  const caller = await deps.auth.user(token);
  if (!caller) {
    return errorResponse(401, "unauthorized");
  }
  const request = await deps.store.resetRequest(token, requestId);
  if (request.state === "forbidden") {
    logEvent("second_step_admin_reset", { code: "forbidden" });
    return errorResponse(403, "forbidden");
  }
  if (request.state === "not_found") {
    return errorResponse(404, "not_found");
  }
  if (request.state === "done") {
    // Already reset: nothing again, and no second e-mail.
    logEvent("second_step_admin_reset", { code: "already_done" });
    return jsonResponse(200, {});
  }
  const failed = await deleteAllFactors(request.profileId, project, deps.fetch);
  if (failed) {
    logEvent("second_step_admin_reset", { code: failed });
    reporter.reportFailure({ fn: FN, step: "admin_reset", code: failed });
    return errorResponse(503, "reset_failed");
  }
  await deps.store.resetSecondFactor(request.profileId, request.reason, caller.id);
  logEvent("second_step_admin_reset", { code: "ok" });
  return jsonResponse(200, {});
}

/**
 * The `error_code`s of `POST /factors/{id}/verify` that Auth answers before
 * it checks the code (note R-N7): the request, the token, the factor, the
 * challenge and its age, the IP and the rate limit are all checked first.
 * Only these give the claimed try back. Any other answer, a new or renamed
 * code of a later version of Auth among them, counts as a try: a lock that
 * counts one try too many is safer than one that stops counting.
 */
export const BEFORE_THE_CHECK: ReadonlySet<string> = new Set([
  "bad_json",
  "validation_failed",
  "no_authorization",
  "bad_jwt",
  "session_not_found",
  "mfa_factor_not_found",
  "mfa_challenge_expired",
  "mfa_ip_address_mismatch",
  "mfa_totp_verify_not_enabled",
  "over_request_rate_limit",
]);

function isBeforeTheCheck(answer: { errorCode?: string }): boolean {
  return answer.errorCode !== undefined && BEFORE_THE_CHECK.has(answer.errorCode);
}

/**
 * A refusal of `verify` that counted as a try. A wrong code (or a 4xx Auth
 * did not name before the check) answers 409 like a wrong code. Auth down
 * or an answer that never came answers 503, unless this try put the lock:
 * then the lock, so the person knows to wait. Anything but the known wrong
 * code goes to Sentry, with no data of the person.
 */
function countedRefusal(
  answer: { status: number; errorCode?: string },
  lockIfWrong: string | null,
  reporter: Reporter,
): Response {
  const wrongCode = answer.errorCode === "mfa_verification_failed";
  if (!wrongCode) {
    const code = answer.status === 0
      ? "auth_network_counted"
      : answer.status >= 500
      ? "auth_5xx_counted"
      : "auth_unknown_counted";
    logEvent("second_step_verify", { code });
    reporter.reportFailure({ fn: FN, step: "verify_verify", code });
    if (!lockIfWrong && (answer.status === 0 || answer.status >= 500)) {
      return errorResponse(503, "auth_unavailable");
    }
  }
  logEvent("second_step_verify", { code: lockIfWrong ? LOCKED : INVALID });
  return refused(lockIfWrong);
}

/**
 * A refusal of Auth that checked no code: a refused challenge, or a
 * refusal of verify in BEFORE_THE_CHECK (a factor that is not the person's,
 * too many calls, a challenge expired). None counts as an attempt: the
 * caller gives the claimed try back first.
 */
function authRefusal(
  step: string,
  call: string,
  answer: { status: number; errorCode?: string },
  reporter: Reporter,
): Response {
  if (answer.status === 429) {
    logEvent("second_step_verify", { code: "auth_429" });
    return errorResponse(429, "too_many_requests");
  }
  if (answer.status === 401) {
    return errorResponse(401, "unauthorized");
  }
  if (answer.status >= 400 && answer.status < 500) {
    logEvent("second_step_verify", { code: "invalid_factor" });
    return errorResponse(400, "invalid_factor");
  }
  const code = answer.status === 0 ? "auth_network" : "auth_5xx";
  logEvent("second_step_verify", { code });
  reporter.reportFailure({ fn: FN, step: `${step}_${call}`, code });
  return errorResponse(503, "auth_unavailable");
}
