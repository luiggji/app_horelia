// Entry point of second-step (see handler.ts). The keys come only from the
// environment the Supabase platform gives every function (Deno.env).
import { createClient } from "@supabase/supabase-js";
import { serviceClient } from "../_shared/db.ts";
import { createReporter } from "../_shared/sentry.ts";
import {
  type AuthAnswer,
  handleSecondStep,
  parseAllowedOrigins,
  type ResetRequest,
  type SecondStepStore,
  type UserAuth,
} from "./handler.ts";

const url = (Deno.env.get("SUPABASE_URL") ?? "").replace(/\/+$/, "");
const anonKey = Deno.env.get("SUPABASE_ANON_KEY") ?? "";
const serviceRoleKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ?? "";
const allowedOrigins = parseAllowedOrigins(Deno.env.get("NEGOCIOS_ALLOWED_ORIGINS"));

/** One call of the Auth API with the token of the person (never the service role). */
async function authCall<T>(token: string, path: string, body?: unknown): Promise<AuthAnswer<T>> {
  let response: Response;
  try {
    response = await fetch(`${url}/auth/v1${path}`, {
      method: body === undefined ? "GET" : "POST",
      headers: {
        Authorization: `Bearer ${token}`,
        apikey: anonKey,
        "Content-Type": "application/json",
      },
      body: body === undefined ? undefined : JSON.stringify(body),
      signal: AbortSignal.timeout(10_000),
    });
  } catch {
    return { ok: false, status: 0 };
  }
  let parsed: unknown;
  try {
    parsed = await response.json();
  } catch {
    parsed = undefined;
  }
  if (!response.ok) {
    const errorCode = parsed as { error_code?: unknown; code?: unknown } | undefined;
    const code = typeof errorCode?.error_code === "string"
      ? errorCode.error_code
      : typeof errorCode?.code === "string"
      ? errorCode.code
      : undefined;
    return { ok: false, status: response.status, errorCode: code };
  }
  return { ok: true, body: parsed as T };
}

const auth: UserAuth = {
  async user(token) {
    const answer = await authCall<{ id?: unknown }>(token, "/user");
    return answer.ok && typeof answer.body?.id === "string" ? { id: answer.body.id } : null;
  },
  challenge: (token, factorId) =>
    authCall<{ id: string }>(token, `/factors/${encodeURIComponent(factorId)}/challenge`, {}),
  verify: (token, factorId, challengeId, code) =>
    authCall<Record<string, unknown>>(token, `/factors/${encodeURIComponent(factorId)}/verify`, {
      challenge_id: challengeId,
      code,
    }),
};

function store(): SecondStepStore {
  const client = serviceClient();
  return {
    async claimAttempt(profileId) {
      const { data, error } = await client.rpc("claim_second_step_attempt", {
        p_profile_id: profileId,
      });
      if (error) {
        throw new Error("claim_failed");
      }
      const row = data as { allowed?: unknown; locked_until?: unknown } | null;
      return {
        allowed: row?.allowed === true,
        lockedUntil: typeof row?.locked_until === "string" ? row.locked_until : null,
      };
    },
    async releaseAttempt(profileId) {
      const { error } = await client.rpc("release_second_step_attempt", {
        p_profile_id: profileId,
      });
      if (error) {
        throw new Error("release_failed");
      }
    },
    async useCode(profileId, factorId) {
      const { data, error } = await client.rpc("use_second_step_code", {
        p_profile_id: profileId,
        p_factor_id: factorId,
      });
      if (error) {
        throw new Error("use_code_failed");
      }
      return data === true;
    },
    async clearAttempts(profileId) {
      const { error } = await client.rpc("record_second_step_attempt", {
        p_profile_id: profileId,
        p_ok: true,
      });
      if (error) {
        throw new Error("record_failed");
      }
    },
    async recordSession(profileId, sessionId) {
      const { error } = await client.rpc("record_second_step_session", {
        p_profile_id: profileId,
        p_session_id: sessionId,
      });
      if (error) {
        throw new Error("session_record_failed");
      }
    },
    async useRecoveryCode(profileId, code) {
      const { data, error } = await client.rpc("use_recovery_code", {
        p_profile_id: profileId,
        p_code: code,
      });
      if (error) {
        throw new Error("recovery_failed");
      }
      return data === true;
    },
    async resetSecondFactor(profileId, reason, actor) {
      const { error } = await client.rpc("reset_second_factor", {
        p_profile_id: profileId,
        p_reason: reason,
        p_actor: actor,
      });
      if (error) {
        throw new Error("reset_record_failed");
      }
    },
    async resetRequest(callerToken, requestId): Promise<ResetRequest> {
      // With the token of the caller: the database checks she is an admin
      // with the second step done.
      const caller = createClient(url, anonKey, {
        auth: { persistSession: false, autoRefreshToken: false },
        global: { headers: { Authorization: `Bearer ${callerToken}` } },
      });
      const { data, error } = await caller.rpc("get_second_factor_reset_request", {
        p_request_id: requestId,
      });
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
    },
  };
}

Deno.serve((req) =>
  handleSecondStep(req, {
    store: store(),
    auth,
    project: url && serviceRoleKey ? { url, serviceRoleKey } : undefined,
    allowedOrigins,
    fetch,
    reporter: createReporter({
      dsn: Deno.env.get("SENTRY_DSN"),
      environment: Deno.env.get("SENTRY_ENVIRONMENT"),
    }),
  })
);
