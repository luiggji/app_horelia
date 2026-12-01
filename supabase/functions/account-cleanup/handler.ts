// account-cleanup: the steps of an account deletion that live outside
// Horélia (spec 003, FR-029 and FR-030; contracts/edge-functions.md;
// ADR-0027). Called only by the pg_cron job, through pg_net, with a shared
// secret. Each step's outcome goes back to the database, which keeps the
// state and the retries: running twice never repeats a step already done.
// A step that ended failed and an unexpected exception go to Sentry (spec
// 006, FR-041), with the deletion id and never the account id.
import { z } from "zod";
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
}

export type CleanupStep = "analytics" | "apple";
export type CleanupOutcome = "done" | "not_configured" | "no_token" | "failed";

/** The two database functions the job uses, behind an interface for tests. */
export interface CleanupStore {
  claim(limit: number): Promise<CleanupRow[]>;
  finish(
    deletionId: string,
    step: CleanupStep,
    outcome: CleanupOutcome,
    errorCode?: string,
  ): Promise<void>;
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

  let rows: CleanupRow[];
  try {
    rows = await deps.store.claim(parsed.data.limit ?? 10);
  } catch {
    logEvent("account_cleanup_claim_failed");
    return errorResponse(500, "claim_failed");
  }

  let processed = 0;
  let failed = 0;
  const seen = new Set<string>();
  for (const row of rows) {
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
    if (rowFailed) {
      failed++;
    }
  }

  logEvent("account_cleanup_finished", { processed, failed });
  return jsonResponse(200, { processed, failed });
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
