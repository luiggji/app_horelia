// Generates the VAPID key pair of the Web Push of Horélia Negócios (spec 010,
// T096; ADR-0040; contracts/web-e-avisos.md). Runs with no network and no
// permission: `deno run tools/web_push/generate_vapid_keys.ts`.
//
// The private key is the 32-byte P-256 scalar in base64url, the form the
// functions read from WEB_PUSH_VAPID_PRIVATE_KEY (_shared/web_push.ts); the
// public key is its uncompressed point (65 bytes, 0x04 || x || y) in
// base64url, the applicationServerKey of the browser. Nothing is written to
// a file: the keys go to the screen only, with where each one belongs.

/** A VAPID pair, both halves in base64url without padding. */
export interface VapidKeyPair {
  /** WEB_PUSH_VAPID_PRIVATE_KEY: the 32-byte scalar. */
  privateKey: string;
  /** WEB_PUSH_VAPID_PUBLIC_KEY: the 65-byte uncompressed point. */
  publicKey: string;
}

/** Bytes to base64url, without padding. */
export function base64UrlEncode(bytes: Uint8Array): string {
  let binary = "";
  for (const byte of bytes) {
    binary += String.fromCharCode(byte);
  }
  return btoa(binary).replace(/\+/g, "-").replace(/\//g, "_").replace(/=+$/, "");
}

/** Base64url (with or without padding) to bytes. */
export function base64UrlDecode(text: string): Uint8Array<ArrayBuffer> {
  const base64 = text.replace(/-/g, "+").replace(/_/g, "/");
  const padded = base64 + "=".repeat((4 - (base64.length % 4)) % 4);
  return Uint8Array.from(atob(padded), (c) => c.charCodeAt(0));
}

/** A new P-256 pair from the WebCrypto of the runtime. */
export async function generateVapidKeys(): Promise<VapidKeyPair> {
  const pair = await crypto.subtle.generateKey(
    { name: "ECDSA", namedCurve: "P-256" },
    true,
    ["sign", "verify"],
  );
  const jwk = await crypto.subtle.exportKey("jwk", pair.privateKey);
  const scalar = base64UrlDecode(jwk.d ?? "");
  const point = new Uint8Array(await crypto.subtle.exportKey("raw", pair.publicKey));
  if (scalar.length !== 32 || point.length !== 65 || point[0] !== 0x04) {
    throw new Error("unexpected_key_shape");
  }
  return { privateKey: base64UrlEncode(scalar), publicKey: base64UrlEncode(point) };
}

/** What the owner reads on the screen: the two keys and where each one goes. */
export function instructions(keys: VapidKeyPair): string {
  return [
    "Par VAPID novo dos avisos do Horélia Negócios (ADR-0040). Nada foi gravado em arquivo.",
    "",
    "Chave pública: vai no config/<flavor>.json do Negócios e na variável do Environment staging.",
    `WEB_PUSH_VAPID_PUBLIC_KEY=${keys.publicKey}`,
    "",
    "Chave privada: vai só nos segredos das Edge Functions (Supabase, Edge Functions, Secrets),",
    "junto do WEB_PUSH_SUBJECT (o mailto: da Horélia). Nunca no repositório, no chat ou num arquivo.",
    `WEB_PUSH_VAPID_PRIVATE_KEY=${keys.privateKey}`,
    "",
    "Trocar o par depois faz os navegadores inscritos pararem de receber até ligarem os avisos de novo.",
  ].join("\n");
}

/** Generates a pair and shows it with [print]; writes nothing anywhere else. */
export async function main(print: (text: string) => void = console.log): Promise<void> {
  print(instructions(await generateVapidKeys()));
}

if (import.meta.main) {
  await main();
}
