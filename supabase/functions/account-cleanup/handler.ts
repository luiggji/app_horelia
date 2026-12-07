// account-cleanup: the steps of an account deletion that live outside
// Horélia (spec 003, FR-029 and FR-030; contracts/edge-functions.md;
// ADR-0027). Called only by the pg_cron job, through pg_net, with a shared
// secret. Each step's outcome goes back to the database, which keeps the
// state and the retries: running twice never repeats a step already done.
// A step that ended failed and an unexpected exception go to Sentry (spec
// 006, FR-041), with the deletion id and never the account id.
// Spec 007 (research R12, FR-043) adds the photo step: the review photos the
// database queued (deleted, replaced, an account deleted, orphans) leave
// Storage through its HTTP API with the service role. A file that is
// already gone counts as deleted. The step runs after the accounts and
// never holds them; no bucket or file path ever reaches the log or Sentry,
// only the id of the queue row and a short code.
// Spec 010 (T053) adds the second factor step: the TOTP factors of the
// deleted account leave Auth through its admin API. Deleting the row of
// auth.users already takes them; the step makes sure, and is harmless when
// they are gone. It runs only when the database marks it pending.
import { z } from "zod";
import { deleteAllFactors } from "../_shared/auth_admin.ts";
import { errorResponse, jsonResponse } from "../_shared/http.ts";
import { logEvent } from "../_shared/log.ts";
import { safeEqual } from "../_shared/secret.ts";
import { noopReporter, type Reporter } from "../_shared/sentry.ts";

/** One row of public.claim_account_cleanups. */
export interface CleanupRow {
  deletion_id: string;
  profile_id: string;
  analytics_pending: boolean;
  apple_pending: boolean;
  apple_refresh_token_ciphertext: string | null;
  apple_key_version: number | null;
  /** Spec 010: the TOTP factors are still to be deleted. Missing means no. */
  second_factor_pending?: boolean;
}

export type CleanupStep = "analytics" | "apple" | "second_factor";
export type CleanupOutcome = "done" | "not_configured" | "no_token" | "failed";

/** One row of public.claim_review_media_purges (spec 007, contracts/rpc-salao-e-admin.md). */
export interface PurgeRow {
  purge_id: string;
  bucket: string;
  name: string;
}

/**
 * The bucket of the review photos, private, the only one this step may touch
 * (private.review_media_purges only takes it). There is no review-held
 * bucket: a photo taken down stays in place and its read policy closes it.
 */
export const PURGE_BUCKETS = ["review-media"] as const;

/** A queue row the step accepts: a known bucket and a plain file name. */
export const purgeRowSchema = z.object({
  purge_id: z.string().uuid(),
  bucket: z.enum(PURGE_BUCKETS),
  name: z.string().min(1).max(200).refine(
    (name) => !name.startsWith("/") && name.split("/").every((p) => p !== "" && p !== ".."),
  ),
}).passthrough();

/** The database functions the job uses, behind an interface for tests. */
export interface CleanupStore {
  claim(limit: number): Promise<CleanupRow[]>;
  finish(
    deletionId: string,
    step: CleanupStep,
    outcome: CleanupOutcome,
    errorCode?: string,
  ): Promise<void>;
  /** public.claim_review_media_purges: claims due files and adds an attempt to each. */
  claimPurges(limit: number): Promise<PurgeRow[]>;
  /** public.finish_review_media_purge. */
  finishPurge(purgeId: string, ok: boolean, errorCode?: string): Promise<void>;
}

/** The Storage API of the project, with the service role. */
export interface StorageConfig {
  /** SUPABASE_URL. */
  url: string;
  /** SUPABASE_SERVICE_ROLE_KEY. */
  serviceRoleKey: string;
}

export interface PosthogConfig {
  apiKey: string;
  projectId: string;
  apiHost: string;
}

export interface CleanupConfig {
  /**
   * ACCOUNT_CLEANUP_SECRET: the same value the Vault keeps. At least
   * MIN_SECRET_LENGTH characters, or every call is refused.
   */
  cleanupSecret?: string;
  /** Present only when the three PostHog secrets are set. */
  posthog?: PosthogConfig;
  /**
   * Present when the project gives its URL and service role: the photo step
   * and the second factor step (Auth admin) run.
   */
  storage?: StorageConfig;
}

export interface CleanupDeps {
  store: CleanupStore;
  config: CleanupConfig;
  fetch: typeof fetch;
  /** Sentry for this run (off without SENTRY_DSN). */
  reporter?: Reporter;
}

/** A shorter shared secret is refused: the function fails closed. */
export const MIN_SECRET_LENGTH = 32;

/** Files handled per call: claimed one at a time, so a stop burns no attempt. */
export const PURGE_LIMIT = 50;

/**
 * Codes of an error of Storage itself, not of one file: the same answer
 * would come for every other one, so the photo step stops after it.
 */
export const STORAGE_WIDE_CODES: ReadonlySet<string> = new Set([
  "storage_auth",
  "storage_429",
  "storage_5xx",
  "storage_network",
]);

const bodySchema = z.object({ limit: z.number().int().min(1).max(50).optional() }).strict();

interface StepResult {
  outcome: CleanupOutcome;
  errorCode?: string;
}

const FN = "account-cleanup";

export async function handleCleanup(req: Request, deps: CleanupDeps): Promise<Response> {
  const reporter = deps.reporter ?? noopReporter;
  let response: Response;
  try {
    response = await cleanup(req, deps, reporter);
  } catch (error) {
    reporter.reportException(error, { fn: FN, step: "run" });
    logEvent("account_cleanup_unexpected");
    response = errorResponse(500, "unexpected");
  }
  // The runtime may stop right after the answer.
  await reporter.flush();
  return response;
}

async function cleanup(req: Request, deps: CleanupDeps, reporter: Reporter): Promise<Response> {
  if (req.method !== "POST") {
    return errorResponse(405, "method_not_allowed");
  }
  const expected = deps.config.cleanupSecret ?? "";
  if (expected.length < MIN_SECRET_LENGTH) {
    logEvent("account_cleanup_secret_invalid");
    return errorResponse(500, "server_misconfigured");
  }
  const given = req.headers.get("x-horelia-cleanup-secret") ?? "";
  if (!safeEqual(given, expected)) {
    logEvent("account_cleanup_unauthorized");
    return errorResponse(401, "unauthorized");
  }

  let raw: unknown = {};
  const text = await req.text();
  if (text.trim() !== "") {
    try {
      raw = JSON.parse(text);
    } catch {
      return errorResponse(400, "invalid_request");
    }
  }
  const parsed = bodySchema.safeParse(raw);
  if (!parsed.success) {
    return errorResponse(400, "invalid_request");
  }

  let rows: CleanupRow[] | undefined;
  try {
    rows = await deps.store.claim(parsed.data.limit ?? 10);
  } catch {
    logEvent("account_cleanup_claim_failed");
  }

  let processed = 0;
  let failed = 0;
  const seen = new Set<string>();
  for (const row of rows ?? []) {
    if (seen.has(row.deletion_id)) {
      continue;
    }
    seen.add(row.deletion_id);
    processed++;

    let rowFailed = false;
    if (row.analytics_pending) {
      const result = await deletePosthogPerson(row.profile_id, deps);
      rowFailed = !(await record(deps.store, reporter, row.deletion_id, "analytics", result)) ||
        rowFailed;
    }
    if (row.apple_pending) {
      const result = revokeApple(row);
      rowFailed = !(await record(deps.store, reporter, row.deletion_id, "apple", result)) ||
        rowFailed;
    }
    if (row.second_factor_pending === true) {
      const result = await deleteSecondFactors(row.profile_id, deps);
      rowFailed = !(await record(deps.store, reporter, row.deletion_id, "second_factor", result)) ||
        rowFailed;
    }
    if (rowFailed) {
      failed++;
    }
  }

  // After the accounts, whatever happened to them: neither step holds the other.
  const media = await purgeMedia(deps, reporter);

  if (rows === undefined) {
    return errorResponse(500, "claim_failed");
  }
  logEvent("account_cleanup_finished", { processed, failed });
  return jsonResponse(200, {
    processed,
    failed,
    ...(media ? { purged: media.purged, purge_failed: media.failed } : {}),
    ...(media?.stopped ? { purge_stopped: media.stopped } : {}),
  });
}

interface PurgeCounts {
  purged: number;
  failed: number;
  stopped?: string;
}

/**
 * The photo step (spec 007, R12). Without the Storage config nothing is
 * claimed, so no attempt is spent. Files are claimed one at a time, up to
 * PURGE_LIMIT, so an error of Storage itself stops the step after one
 * attempt instead of spending one of every file in the queue. Never throws:
 * an unexpected error goes to Sentry and ends only this step.
 */
async function purgeMedia(deps: CleanupDeps, reporter: Reporter): Promise<PurgeCounts | undefined> {
  const storage = deps.config.storage;
  if (!storage) {
    return undefined;
  }
  const counts: PurgeCounts = { purged: 0, failed: 0 };
  try {
    for (let claimed = 0; claimed < PURGE_LIMIT; claimed++) {
      let items: PurgeRow[];
      try {
        items = await deps.store.claimPurges(1);
      } catch {
        logEvent("account_cleanup_media_claim_failed");
        break;
      }
      if (items.length === 0) {
        break;
      }
      for (const item of items) {
        const code = await purgeOne(item, storage, deps, reporter);
        if (code === undefined) {
          counts.purged++;
        } else {
          counts.failed++;
          if (STORAGE_WIDE_CODES.has(code)) {
            counts.stopped = code;
          }
        }
      }
      if (counts.stopped) {
        logEvent("account_cleanup_media_stopped", { code: counts.stopped });
        break;
      }
    }
  } catch (error) {
    reporter.reportException(error, { fn: FN, step: "media" });
    logEvent("account_cleanup_media_unexpected");
  }
  logEvent("account_cleanup_media_finished", { purged: counts.purged, failed: counts.failed });
  return counts;
}

/** Deletes one file and writes back the outcome. Undefined when it is gone; else the code. */
async function purgeOne(
  item: PurgeRow,
  storage: StorageConfig,
  deps: CleanupDeps,
  reporter: Reporter,
): Promise<string | undefined> {
  const purgeId = typeof item.purge_id === "string" ? item.purge_id : "";
  const parsed = purgeRowSchema.safeParse(item);
  const code = parsed.success
    ? await deleteObject(parsed.data.bucket, parsed.data.name, storage, deps)
    : "invalid_item";
  try {
    await deps.store.finishPurge(purgeId, code === undefined, code);
  } catch {
    logEvent("account_cleanup_media_finish_failed", { purgeId });
    if (code !== undefined) {
      reporter.reportFailure({ fn: FN, step: "media", code, purgeId });
    }
    return code ?? "finish_failed";
  }
  if (code !== undefined) {
    logEvent("account_cleanup_media_failed", { purgeId, code });
    reporter.reportFailure({ fn: FN, step: "media", code, purgeId });
  }
  return code;
}

/**
 * DELETE /storage/v1/object/<bucket>/<name> with the service role. Undefined
 * when the file is gone, now or before: Storage answers 404, or 400 with a
 * body whose statusCode is "404" (older versions). The body is read only for
 * that and for the status it carries, and never logged.
 */
async function deleteObject(
  bucket: string,
  name: string,
  storage: StorageConfig,
  deps: CleanupDeps,
): Promise<string | undefined> {
  const path = name.split("/").map(encodeURIComponent).join("/");
  const url = `${storage.url.replace(/\/+$/, "")}/storage/v1/object/${
    encodeURIComponent(bucket)
  }/${path}`;
  let response: Response;
  try {
    response = await deps.fetch(url, {
      method: "DELETE",
      headers: {
        Authorization: `Bearer ${storage.serviceRoleKey}`,
        apikey: storage.serviceRoleKey,
      },
      signal: AbortSignal.timeout(10_000),
    });
  } catch {
    return "storage_network";
  }
  if (response.ok || response.status === 404) {
    await response.body?.cancel();
    return undefined;
  }
  if (response.status === 400) {
    let body: { statusCode?: unknown; error?: unknown } = {};
    try {
      body = await response.json();
    } catch {
      body = {};
    }
    const inner = String(body.statusCode);
    if (inner === "404" || body.error === "not_found") {
      return undefined;
    }
    // Storage renders most errors as HTTP 400 with the real status in the
    // body (a bad or expired key is 400 with statusCode "403"): those are
    // errors of Storage itself, not of this file.
    return storageWideCode(Number(inner)) ?? "storage_400";
  }
  await response.body?.cancel();
  return storageWideCode(response.status) ?? `storage_${response.status}`;
}

/** The code of a status that means Storage itself failed (STORAGE_WIDE_CODES). */
function storageWideCode(status: number): string | undefined {
  if (status === 401 || status === 403) {
    return "storage_auth";
  }
  if (status === 429) {
    return "storage_429";
  }
  if (status >= 500 && status <= 599) {
    return "storage_5xx";
  }
  return undefined;
}

/** Writes the outcome of a step. True when the step ended well. */
async function record(
  store: CleanupStore,
  reporter: Reporter,
  deletionId: string,
  step: CleanupStep,
  result: StepResult,
): Promise<boolean> {
  try {
    await store.finish(deletionId, step, result.outcome, result.errorCode);
  } catch {
    logEvent("account_cleanup_finish_failed", { deletionId, step });
    return false;
  }
  if (result.outcome === "failed") {
    logEvent("account_cleanup_step_failed", { deletionId, step, code: result.errorCode });
    reporter.reportFailure({ fn: FN, step, code: result.errorCode ?? "unknown", deletionId });
    return false;
  }
  logEvent("account_cleanup_step_finished", { deletionId, step, code: result.outcome });
  return true;
}

/**
 * Deletes the PostHog person whose distinct id is the account id, with its
 * events. The person is found by its distinct id, then deleted by its own
 * id. An empty search, or a 404 on the delete, counts as done: there is
 * nothing left to delete. Without the PostHog secrets the step is
 * not_configured, which the database keeps pending for a later try.
 */
async function deletePosthogPerson(distinctId: string, deps: CleanupDeps): Promise<StepResult> {
  const posthog = deps.config.posthog;
  if (!posthog) {
    return { outcome: "not_configured" };
  }
  const base = `${posthog.apiHost.replace(/\/+$/, "")}/api/projects/${
    encodeURIComponent(posthog.projectId)
  }/persons/`;
  const headers = { Authorization: `Bearer ${posthog.apiKey}` };
  try {
    const found = await deps.fetch(`${base}?distinct_id=${encodeURIComponent(distinctId)}`, {
      headers,
    });
    // A 404 on the search means a wrong host, project or path, never "no
    // such person" (that is an empty list): it fails, to be fixed and retried.
    if (!found.ok) {
      await found.body?.cancel();
      return { outcome: "failed", errorCode: `posthog_${found.status}` };
    }
    const payload = await found.json() as { results?: Array<{ id?: unknown; uuid?: unknown }> };
    for (const person of payload.results ?? []) {
      const personId = typeof person.uuid === "string"
        ? person.uuid
        : typeof person.id === "string" || typeof person.id === "number"
        ? String(person.id)
        : null;
      if (personId === null) {
        return { outcome: "failed", errorCode: "posthog_unexpected_person" };
      }
      const deleted = await deps.fetch(
        `${base}${encodeURIComponent(personId)}/?delete_events=true`,
        { method: "DELETE", headers },
      );
      await deleted.body?.cancel();
      if (!deleted.ok && deleted.status !== 404) {
        return { outcome: "failed", errorCode: `posthog_${deleted.status}` };
      }
    }
    return { outcome: "done" };
  } catch {
    return { outcome: "failed", errorCode: "posthog_network" };
  }
}

/**
 * Deletes the TOTP factors of the deleted account (spec 010, T053). Without
 * the project URL and service role the step is not_configured, kept
 * pending by the database.
 */
async function deleteSecondFactors(profileId: string, deps: CleanupDeps): Promise<StepResult> {
  const project = deps.config.storage;
  if (!project) {
    return { outcome: "not_configured" };
  }
  const code = await deleteAllFactors(profileId, project, deps.fetch);
  return code === undefined ? { outcome: "done" } : { outcome: "failed", errorCode: code };
}

/**
 * Revokes the Apple authorization (Apple phase, research R8). Without a
 * stored token there is nothing Horélia can revoke. The revocation itself
 * comes with the Apple phase, together with the stored token.
 */
function revokeApple(row: CleanupRow): StepResult {
  if (row.apple_refresh_token_ciphertext === null) {
    return { outcome: "no_token" };
  }
  return { outcome: "failed", errorCode: "apple_revoke_unavailable" };
}
