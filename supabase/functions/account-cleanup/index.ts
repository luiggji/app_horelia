// Entry point of account-cleanup (see handler.ts). The secrets come only
// from the Edge Function secrets of the project (Deno.env).
import { serviceClient } from "../_shared/db.ts";
import { createReporter } from "../_shared/sentry.ts";
import {
  type CleanupConfig,
  type CleanupOutcome,
  type CleanupRow,
  type CleanupStep,
  type CleanupStore,
  handleCleanup,
} from "./handler.ts";

function config(): CleanupConfig {
  const apiKey = Deno.env.get("POSTHOG_PERSONAL_API_KEY");
  const projectId = Deno.env.get("POSTHOG_PROJECT_ID");
  const apiHost = Deno.env.get("POSTHOG_API_HOST");
  return {
    cleanupSecret: Deno.env.get("ACCOUNT_CLEANUP_SECRET"),
    posthog: apiKey && projectId && apiHost ? { apiKey, projectId, apiHost } : undefined,
  };
}

function store(): CleanupStore {
  const client = serviceClient();
  return {
    async claim(limit: number): Promise<CleanupRow[]> {
      const { data, error } = await client.rpc("claim_account_cleanups", { p_limit: limit });
      if (error) {
        throw new Error("claim_failed");
      }
      return (data ?? []) as CleanupRow[];
    },
    async finish(
      deletionId: string,
      step: CleanupStep,
      outcome: CleanupOutcome,
      errorCode?: string,
    ): Promise<void> {
      const { error } = await client.rpc("finish_account_cleanup", {
        p_deletion_id: deletionId,
        p_step: step,
        p_outcome: outcome,
        p_error_code: errorCode ?? null,
      });
      if (error) {
        throw new Error("finish_failed");
      }
    },
  };
}

Deno.serve((req) =>
  handleCleanup(req, {
    store: store(),
    config: config(),
    fetch,
    reporter: createReporter({
      dsn: Deno.env.get("SENTRY_DSN"),
      environment: Deno.env.get("SENTRY_ENVIRONMENT"),
    }),
  })
);
