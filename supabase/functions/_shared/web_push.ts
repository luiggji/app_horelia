// Web Push without a library (spec 010, T049; research R9; ADR-0040): the
// VAPID JWT signed with ES256 (RFC 8292) and the body encrypted with
// `aes128gcm` (RFC 8291, on top of RFC 8188), all with WebCrypto. The keys
// and the body never reach a log: this module only builds the request.

const encoder = new TextEncoder();

/** Bytes on a plain ArrayBuffer, what WebCrypto and fetch take. */
export type Bytes = Uint8Array<ArrayBuffer>;

/** The record size of the single record (RFC 8291, section 4: 4096 is the usual). */
export const RECORD_SIZE = 4096;
/** The push services refuse a body above 4096 bytes; the header and tag take 103. */
export const MAX_PLAINTEXT = RECORD_SIZE - 16 - 1 - 86;
/** RFC 8292, section 2: the expiry of the JWT is at most 24 hours ahead. */
export const VAPID_LIFETIME_SECONDS = 12 * 60 * 60;
/** The push services keep a message at most four weeks. */
export const MAX_TTL_SECONDS = 28 * 24 * 60 * 60;

export function base64UrlEncode(bytes: Bytes): string {
  let binary = "";
  for (const byte of bytes) {
    binary += String.fromCharCode(byte);
  }
  return btoa(binary).replaceAll("+", "-").replaceAll("/", "_").replace(/=+$/, "");
}

/** Throws on anything that is not base64url (padding is accepted). */
export function base64UrlDecode(text: string): Bytes {
  const clean = text.trim().replace(/=+$/, "");
  if (!/^[A-Za-z0-9_-]*$/.test(clean)) {
    throw new Error("invalid_base64url");
  }
  let binary: string;
  try {
    binary = atob(
      clean.replaceAll("-", "+").replaceAll("_", "/") + "===".slice((clean.length + 3) % 4),
    );
  } catch {
    // A length that no base64 has (one character over a group of four).
    throw new Error("invalid_base64url");
  }
  return Uint8Array.from(binary, (c) => c.charCodeAt(0));
}

function concat(...parts: Bytes[]): Bytes {
  const out = new Uint8Array(parts.reduce((n, p) => n + p.length, 0));
  let offset = 0;
  for (const part of parts) {
    out.set(part, offset);
    offset += part.length;
  }
  return out;
}

/** The PKCS#8 wrapper of a bare P-256 private scalar (no public key inside). */
const PKCS8_P256_PREFIX = Uint8Array.from([
  0x30,
  0x41,
  0x02,
  0x01,
  0x00,
  0x30,
  0x13,
  0x06,
  0x07,
  0x2a,
  0x86,
  0x48,
  0xce,
  0x3d,
  0x02,
  0x01,
  0x06,
  0x08,
  0x2a,
  0x86,
  0x48,
  0xce,
  0x3d,
  0x03,
  0x01,
  0x07,
  0x04,
  0x27,
  0x30,
  0x25,
  0x02,
  0x01,
  0x01,
  0x04,
  0x20,
]);

/** A P-256 key pair with the public key in the raw uncompressed form (65 bytes). */
export interface RawKeyPair {
  privateKey: CryptoKey;
  publicKey: Bytes;
}

/**
 * Imports a P-256 private key given as the base64url of its 32-byte scalar
 * (the form of WEB_PUSH_VAPID_PRIVATE_KEY and of the RFC examples) and
 * derives its public key. `algorithm` is ECDSA for the VAPID signature and
 * ECDH for the encryption. Throws `invalid_private_key`.
 */
export async function importPrivateKey(
  scalarBase64Url: string,
  algorithm: "ECDSA" | "ECDH",
): Promise<RawKeyPair> {
  let d: Bytes;
  try {
    d = base64UrlDecode(scalarBase64Url);
  } catch {
    throw new Error("invalid_private_key");
  }
  if (d.length !== 32) {
    throw new Error("invalid_private_key");
  }
  const usages: KeyUsage[] = algorithm === "ECDSA" ? ["sign"] : ["deriveBits"];
  try {
    const extractable = await crypto.subtle.importKey(
      "pkcs8",
      concat(PKCS8_P256_PREFIX, d),
      { name: algorithm, namedCurve: "P-256" },
      true,
      usages,
    );
    const jwk = await crypto.subtle.exportKey("jwk", extractable);
    const publicKey = concat(
      Uint8Array.of(0x04),
      base64UrlDecode(jwk.x ?? ""),
      base64UrlDecode(jwk.y ?? ""),
    );
    if (publicKey.length !== 65) {
      throw new Error("invalid_private_key");
    }
    // Kept apart from the extractable copy, which goes out of scope here.
    const privateKey = await crypto.subtle.importKey(
      "jwk",
      jwk,
      { name: algorithm, namedCurve: "P-256" },
      false,
      usages,
    );
    return { privateKey, publicKey };
  } catch {
    // The zero scalar, one above the order of the curve, or a broken key.
    throw new Error("invalid_private_key");
  }
}

/** The VAPID keys of the server: WEB_PUSH_VAPID_PRIVATE_KEY and its public half. */
export type VapidKeys = RawKeyPair;

export function importVapidKeys(privateKeyBase64Url: string): Promise<VapidKeys> {
  return importPrivateKey(privateKeyBase64Url, "ECDSA");
}

/**
 * The `Authorization` header of RFC 8292, section 3: `vapid t=<jwt>, k=<key>`.
 * The audience is the origin of the push endpoint; `nowSeconds` is the
 * current time, so the tests can fix it.
 */
export async function vapidAuthorization(
  keys: VapidKeys,
  endpoint: string,
  subject: string,
  nowSeconds: number,
): Promise<string> {
  const header = base64UrlEncode(encoder.encode(JSON.stringify({ typ: "JWT", alg: "ES256" })));
  const claims = base64UrlEncode(encoder.encode(JSON.stringify({
    aud: new URL(endpoint).origin,
    exp: Math.floor(nowSeconds) + VAPID_LIFETIME_SECONDS,
    sub: subject,
  })));
  const input = `${header}.${claims}`;
  // WebCrypto gives the raw r || s form that JWS (RFC 7518, section 3.4) wants.
  const signature = new Uint8Array(
    await crypto.subtle.sign(
      { name: "ECDSA", hash: "SHA-256" },
      keys.privateKey,
      encoder.encode(input),
    ),
  );
  return `vapid t=${input}.${base64UrlEncode(signature)}, k=${base64UrlEncode(keys.publicKey)}`;
}

async function hkdf(
  salt: Bytes,
  ikm: Bytes,
  info: Bytes,
  length: number,
): Promise<Bytes> {
  const key = await crypto.subtle.importKey("raw", ikm, "HKDF", false, ["deriveBits"]);
  return new Uint8Array(
    await crypto.subtle.deriveBits({ name: "HKDF", hash: "SHA-256", salt, info }, key, length * 8),
  );
}

/** Only for the RFC vectors: a fixed sender key and salt instead of fresh ones. */
export interface EncryptOverrides {
  senderKeys?: RawKeyPair;
  salt?: Bytes;
}

/**
 * Encrypts one push message for one subscription (RFC 8291, section 3): a
 * single `aes128gcm` record with the sender public key as the key id.
 * `uaPublic` is the `p256dh` of the subscription (65 bytes) and `authSecret`
 * its `auth` (16 bytes). Throws `invalid_subscription` or `payload_too_large`.
 */
export async function encryptPayload(
  plaintext: Bytes,
  uaPublic: Bytes,
  authSecret: Bytes,
  overrides: EncryptOverrides = {},
): Promise<Bytes> {
  if (uaPublic.length !== 65 || uaPublic[0] !== 0x04 || authSecret.length !== 16) {
    throw new Error("invalid_subscription");
  }
  if (plaintext.length > MAX_PLAINTEXT) {
    throw new Error("payload_too_large");
  }
  let uaKey: CryptoKey;
  try {
    uaKey = await crypto.subtle.importKey(
      "raw",
      uaPublic,
      { name: "ECDH", namedCurve: "P-256" },
      false,
      [],
    );
  } catch {
    throw new Error("invalid_subscription");
  }
  const sender = overrides.senderKeys ?? await freshSenderKeys();
  const salt = overrides.salt ?? crypto.getRandomValues(new Uint8Array(16));

  let ecdhSecret: Bytes;
  try {
    ecdhSecret = new Uint8Array(
      await crypto.subtle.deriveBits({ name: "ECDH", public: uaKey }, sender.privateKey, 256),
    );
  } catch {
    // A point off the curve may pass the import and fail only here.
    throw new Error("invalid_subscription");
  }
  const keyInfo = concat(encoder.encode("WebPush: info\0"), uaPublic, sender.publicKey);
  const ikm = await hkdf(authSecret, ecdhSecret, keyInfo, 32);
  const cek = await hkdf(salt, ikm, encoder.encode("Content-Encoding: aes128gcm\0"), 16);
  const nonce = await hkdf(salt, ikm, encoder.encode("Content-Encoding: nonce\0"), 12);

  // The last (and only) record ends with the delimiter 0x02 and no padding.
  const record = concat(plaintext, Uint8Array.of(0x02));
  const aesKey = await crypto.subtle.importKey("raw", cek, "AES-GCM", false, ["encrypt"]);
  const ciphertext = new Uint8Array(
    await crypto.subtle.encrypt({ name: "AES-GCM", iv: nonce }, aesKey, record),
  );

  const header = new Uint8Array(16 + 4 + 1 + sender.publicKey.length);
  header.set(salt, 0);
  new DataView(header.buffer).setUint32(16, RECORD_SIZE);
  header[20] = sender.publicKey.length;
  header.set(sender.publicKey, 21);
  return concat(header, ciphertext);
}

async function freshSenderKeys(): Promise<RawKeyPair> {
  const pair = await crypto.subtle.generateKey(
    { name: "ECDH", namedCurve: "P-256" },
    false,
    ["deriveBits"],
  ) as CryptoKeyPair;
  const publicKey = new Uint8Array(await crypto.subtle.exportKey("raw", pair.publicKey));
  return { privateKey: pair.privateKey, publicKey };
}

/** One browser subscription, as the PushSubscription of the browser gives it. */
/**
 * The push services of the browsers the panel supports: the only hosts a
 * message goes to (finding M3 of the security review). The database keeps
 * the same list when a subscription is registered.
 */
export const PUSH_SERVICE_HOSTS: ReadonlySet<string> = new Set([
  "fcm.googleapis.com",
  "updates.push.services.mozilla.com",
  "web.push.apple.com",
]);

/** Windows (Edge on WNS) gives endpoints under per-region hosts of this domain. */
export const PUSH_SERVICE_SUFFIX = ".notify.windows.com";

/**
 * True for an `https` endpoint of a known push service, on the default
 * port and without user or password in it. Anything else (an address of
 * the attacker, an internal one, another port) is never called.
 */
export function isPushServiceEndpoint(endpoint: string): boolean {
  let url: URL;
  try {
    url = new URL(endpoint);
  } catch {
    return false;
  }
  if (url.protocol !== "https:" || url.port !== "" || url.username || url.password) {
    return false;
  }
  const host = url.hostname.toLowerCase();
  if (PUSH_SERVICE_HOSTS.has(host)) {
    return true;
  }
  if (!host.endsWith(PUSH_SERVICE_SUFFIX)) {
    return false;
  }
  const prefix = host.slice(0, -PUSH_SERVICE_SUFFIX.length);
  return /^[a-z0-9]([a-z0-9-]*[a-z0-9])?(\.[a-z0-9]([a-z0-9-]*[a-z0-9])?)*$/.test(prefix);
}

export interface WebPushSubscription {
  endpoint: string;
  /** base64url of the 65-byte P-256 public key of the browser. */
  p256dh: string;
  /** base64url of the 16-byte auth secret. */
  auth: string;
}

export interface WebPushOptions {
  /** Seconds the push service may keep the message (0 to MAX_TTL_SECONDS). */
  ttl: number;
  urgency?: "very-low" | "low" | "normal" | "high";
  /** Up to 32 base64url characters: a newer message with it replaces an undelivered one. */
  topic?: string;
}

/**
 * The HTTP request of one Web Push message (RFC 8030 with RFC 8291 and
 * RFC 8292). Throws `invalid_subscription` for an endpoint that is not
 * https on a known push service (isPushServiceEndpoint) or keys of the
 * wrong size, and `payload_too_large`.
 */
export async function buildWebPushRequest(
  subscription: WebPushSubscription,
  payload: Bytes,
  options: WebPushOptions,
  vapid: { keys: VapidKeys; subject: string },
  nowSeconds: number,
): Promise<{ url: string; init: RequestInit }> {
  if (!isPushServiceEndpoint(subscription.endpoint)) {
    throw new Error("invalid_subscription");
  }
  const url = new URL(subscription.endpoint);
  let uaPublic: Bytes;
  let authSecret: Bytes;
  try {
    uaPublic = base64UrlDecode(subscription.p256dh);
    authSecret = base64UrlDecode(subscription.auth);
  } catch {
    throw new Error("invalid_subscription");
  }
  const body = await encryptPayload(payload, uaPublic, authSecret);
  const ttl = Math.max(0, Math.min(MAX_TTL_SECONDS, Math.floor(options.ttl)));
  const headers: Record<string, string> = {
    "Authorization": await vapidAuthorization(vapid.keys, url.href, vapid.subject, nowSeconds),
    "Content-Encoding": "aes128gcm",
    "Content-Type": "application/octet-stream",
    "TTL": String(ttl),
  };
  if (options.urgency) {
    headers["Urgency"] = options.urgency;
  }
  if (options.topic) {
    if (!/^[A-Za-z0-9_-]{1,32}$/.test(options.topic)) {
      throw new Error("invalid_topic");
    }
    headers["Topic"] = options.topic;
  }
  return { url: url.href, init: { method: "POST", headers, body } };
}
