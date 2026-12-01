// Firebase Cloud Messaging by the HTTP v1 API, without an SDK (spec 006,
// research R7; contracts/envio-push-e-sentry.md). The access token comes
// from a JWT signed with RS256 by WebCrypto with the key of the service
// account, and is kept in memory for 55 minutes (it lasts 60). One message
// per device: the v1 API has no batch. Each answer becomes one short code;
// the body of an answer never leaves this file, and the device token never
// goes to a log.
import { z } from "zod";

export const FCM_SCOPE = "https://www.googleapis.com/auth/firebase.messaging";
export const TOKEN_URL = "https://oauth2.googleapis.com/token";
export const FCM_BASE_URL = "https://fcm.googleapis.com/v1/projects";
/** The access token is kept for 55 minutes; Google gives it 60. */
export const TOKEN_CACHE_MS = 55 * 60 * 1000;
export const JWT_LIFETIME_S = 60 * 60;
export const REQUEST_TIMEOUT_MS = 10_000;

/** The codes of a send, from the table of the contract. */
export type FcmErrorCode =
  | "fcm_unregistered"
  | "fcm_invalid"
  | "fcm_auth"
  | "fcm_429"
  | "fcm_5xx"
  | "timeout";

/** Codes the database tries again; the others are final. */
export const FCM_RETRY_CODES: ReadonlySet<string> = new Set<FcmErrorCode>([
  "fcm_auth",
  "fcm_429",
  "fcm_5xx",
  "timeout",
]);

export type FcmResult = { ok: true; name?: string } | { ok: false; code: FcmErrorCode };

/** The body of messages:send (built by message.ts). */
export interface FcmMessage {
  message: {
    token: string;
    data: Record<string, string>;
    android: { priority: "HIGH"; ttl: string; collapse_key: string };
  };
}

/** What sends one message to one device: the real FCM client, or a fake in the tests. */
export interface PushSender {
  send(message: FcmMessage): Promise<FcmResult>;
}

const serviceAccountSchema = z.object({
  project_id: z.string().min(1),
  client_email: z.string().email(),
  private_key: z.string().min(1),
});

export type ServiceAccount = z.infer<typeof serviceAccountSchema>;

/** Reads FCM_SERVICE_ACCOUNT (the whole JSON of the service account). Invalid: undefined. */
export function parseServiceAccount(raw: string | undefined): ServiceAccount | undefined {
  if (!raw || raw.trim() === "") {
    return undefined;
  }
  try {
    const parsed = serviceAccountSchema.safeParse(JSON.parse(raw));
    return parsed.success ? parsed.data : undefined;
  } catch {
    return undefined;
  }
}

export interface FcmClientOptions {
  /** The raw FCM_SERVICE_ACCOUNT secret. */
  serviceAccount: string;
  fetch: typeof fetch;
  /** Milliseconds since the epoch; a fake clock in the tests. */
  now?: () => number;
}

const encoder = new TextEncoder();

function base64url(bytes: Uint8Array | string): string {
  const data = typeof bytes === "string" ? encoder.encode(bytes) : bytes;
  let binary = "";
  for (const byte of data) {
    binary += String.fromCharCode(byte);
  }
  return btoa(binary).replace(/\+/g, "-").replace(/\//g, "_").replace(/=+$/, "");
}

function pemToDer(pem: string): Uint8Array<ArrayBuffer> {
  const body = pem
    .replace(/\\n/g, "\n")
    .replace(/-----BEGIN [A-Z ]+-----/, "")
    .replace(/-----END [A-Z ]+-----/, "")
    .replace(/\s+/g, "");
  const binary = atob(body);
  const der = new Uint8Array(new ArrayBuffer(binary.length));
  for (let i = 0; i < binary.length; i++) {
    der[i] = binary.charCodeAt(i);
  }
  return der;
}

/** The signed JWT that asks Google for an access token (RS256, WebCrypto). */
export async function signJwt(account: ServiceAccount, nowMs: number): Promise<string> {
  const key = await crypto.subtle.importKey(
    "pkcs8",
    pemToDer(account.private_key),
    { name: "RSASSA-PKCS1-v1_5", hash: "SHA-256" },
    false,
    ["sign"],
  );
  const iat = Math.floor(nowMs / 1000);
  const header = base64url(JSON.stringify({ alg: "RS256", typ: "JWT" }));
  const claims = base64url(JSON.stringify({
    iss: account.client_email,
    scope: FCM_SCOPE,
    aud: TOKEN_URL,
    iat,
    exp: iat + JWT_LIFETIME_S,
  }));
  const input = `${header}.${claims}`;
  const signature = await crypto.subtle.sign("RSASSA-PKCS1-v1_5", key, encoder.encode(input));
  return `${input}.${base64url(new Uint8Array(signature))}`;
}

const errorBodySchema = z.object({
  error: z.object({
    status: z.string().optional(),
    details: z.array(
      z.object({
        errorCode: z.string().optional(),
        fieldViolations: z.array(z.object({ field: z.string().optional() })).optional(),
      }).passthrough(),
    ).optional(),
  }).passthrough(),
}).passthrough();

/**
 * The code of a refused send (contract table). Only the error code and the
 * name of the refused field are read from the body.
 */
export function fcmErrorCode(status: number, body: unknown): FcmErrorCode {
  const parsed = errorBodySchema.safeParse(body);
  const details = parsed.success ? parsed.data.error.details ?? [] : [];
  const errorCodes = details.map((d) => d.errorCode).filter((c): c is string => !!c);
  const fields = details.flatMap((d) => d.fieldViolations ?? []).map((v) => v.field ?? "");
  if (status === 404) {
    return errorCodes.includes("UNREGISTERED") ? "fcm_unregistered" : "fcm_invalid";
  }
  if (status === 400) {
    const onToken = fields.some((field) => field === "message.token" || field === "token");
    return onToken ? "fcm_unregistered" : "fcm_invalid";
  }
  if (status === 403) {
    return errorCodes.includes("SENDER_ID_MISMATCH") ? "fcm_unregistered" : "fcm_auth";
  }
  if (status === 401) {
    return "fcm_auth";
  }
  if (status === 429) {
    return "fcm_429";
  }
  if (status >= 500) {
    return "fcm_5xx";
  }
  return "fcm_invalid";
}

/** The FCM client of one isolate: it keeps the access token between runs. */
export class FcmClient implements PushSender {
  readonly #rawAccount: string;
  readonly #fetch: typeof fetch;
  readonly #now: () => number;
  #account: ServiceAccount | undefined;
  #token: { value: string; expiresAt: number } | undefined;

  constructor(options: FcmClientOptions) {
    this.#rawAccount = options.serviceAccount;
    this.#fetch = options.fetch;
    this.#now = options.now ?? Date.now;
  }

  /** The access token, from memory while it is younger than 55 minutes. */
  async accessToken(): Promise<string | undefined> {
    const now = this.#now();
    if (this.#token && now < this.#token.expiresAt) {
      return this.#token.value;
    }
    this.#token = undefined;
    this.#account ??= parseServiceAccount(this.#rawAccount);
    if (!this.#account) {
      return undefined;
    }
    try {
      const assertion = await signJwt(this.#account, now);
      const response = await this.#fetch(TOKEN_URL, {
        method: "POST",
        headers: { "Content-Type": "application/x-www-form-urlencoded" },
        body: new URLSearchParams({
          grant_type: "urn:ietf:params:oauth:grant-type:jwt-bearer",
          assertion,
        }).toString(),
        signal: AbortSignal.timeout(REQUEST_TIMEOUT_MS),
      });
      if (!response.ok) {
        await response.body?.cancel();
        return undefined;
      }
      const body = await response.json() as { access_token?: unknown };
      if (typeof body.access_token !== "string" || body.access_token === "") {
        return undefined;
      }
      this.#token = { value: body.access_token, expiresAt: now + TOKEN_CACHE_MS };
      return body.access_token;
    } catch {
      return undefined;
    }
  }

  async send(message: FcmMessage): Promise<FcmResult> {
    const token = await this.accessToken();
    if (!token || !this.#account) {
      return { ok: false, code: "fcm_auth" };
    }
    const url = `${FCM_BASE_URL}/${encodeURIComponent(this.#account.project_id)}/messages:send`;
    let response: Response;
    try {
      response = await this.#fetch(url, {
        method: "POST",
        headers: { "Authorization": `Bearer ${token}`, "Content-Type": "application/json" },
        body: JSON.stringify(message),
        signal: AbortSignal.timeout(REQUEST_TIMEOUT_MS),
      });
    } catch {
      return { ok: false, code: "timeout" };
    }
    let body: unknown;
    try {
      body = await response.json();
    } catch {
      body = undefined;
    }
    if (response.ok) {
      const name = (body as { name?: unknown } | undefined)?.name;
      return { ok: true, name: typeof name === "string" ? name : undefined };
    }
    if (response.status === 401) {
      // A rotated or revoked key: the next send asks for a new token.
      this.#token = undefined;
    }
    return { ok: false, code: fcmErrorCode(response.status, body) };
  }
}
