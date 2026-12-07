// Generates the VAPID key pair of the Web Push of Horélia Negócios (spec 010,
// T096; ADR-0040; contracts/web-e-avisos.md). Runs with no network, only
// writing the private key file:
// `deno run --allow-write tools/web_push/generate_vapid_keys.ts [--out <file>]`.
//
// The private key is the 32-byte P-256 scalar in base64url, the form the
// functions read from WEB_PUSH_VAPID_PRIVATE_KEY (_shared/web_push.ts); the
// public key is its uncompressed point (65 bytes, 0x04 || x || y) in
// base64url, the applicationServerKey of the browser. The private key never
// goes to the screen (B7 of the security review of spec 010): it is written
// to a new file that only its owner reads (0600), in the temporary folder of
// the system or at `--out`, never over an existing file. The screen shows
// the public key and the path of that file.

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

/** Writes the private key to a file only its owner reads, and answers its path. */
export type PrivateKeyWriter = (privateKey: string, out?: string) => Promise<string>;

/**
 * The private key file: a new file, created with permission 0600 (owner
 * only) before any byte of the key is in it. At [out] it must not exist yet
 * (`createNew`); without it, a new file of the temporary folder of the system.
 * On Windows the mode does not apply: the file stays in the folder of the user.
 */
export async function writePrivateKeyFile(privateKey: string, out?: string): Promise<string> {
  const data = new TextEncoder().encode(`WEB_PUSH_VAPID_PRIVATE_KEY=${privateKey}\n`);
  if (out !== undefined) {
    await Deno.writeFile(out, data, { createNew: true, mode: 0o600 });
    return out;
  }
  // makeTempFile creates the file empty, owner only, with a random name.
  const path = await Deno.makeTempFile({ prefix: "horelia-vapid-private-", suffix: ".txt" });
  if (Deno.build.os !== "windows") {
    await Deno.chmod(path, 0o600);
  }
  await Deno.writeFile(path, data, { mode: 0o600 });
  return path;
}

/** What the owner reads on the screen: the public key, and where the private one is. */
export function instructions(publicKey: string, privateKeyPath: string): string {
  return [
    "Par VAPID novo dos avisos do Horélia Negócios (ADR-0040).",
    "",
    "Chave pública: vai no config/<flavor>.json do Negócios e na variável do Environment staging.",
    `WEB_PUSH_VAPID_PUBLIC_KEY=${publicKey}`,
    "",
    `Chave privada: gravada só no arquivo ${privateKeyPath} (só você lê).`,
    "Ela vai só nos segredos das Edge Functions (Supabase, Edge Functions, Secrets), junto do",
    "WEB_PUSH_SUBJECT (o mailto: da Horélia). Nunca no repositório, no chat ou na tela.",
    "Depois de copiar para os segredos, apague o arquivo.",
    "",
    "Trocar o par depois faz os navegadores inscritos pararem de receber até ligarem os avisos de novo.",
  ].join("\n");
}

/** The `--out <file>` (or `--out=<file>`) of the command line; throws `usage` on anything else. */
export function parseArgs(args: readonly string[]): { out?: string } {
  if (args.length === 0) {
    return {};
  }
  if (args.length === 1 && args[0].startsWith("--out=") && args[0].length > 6) {
    return { out: args[0].slice(6) };
  }
  if (args.length === 2 && args[0] === "--out" && args[1] !== "") {
    return { out: args[1] };
  }
  throw new Error("usage");
}

/**
 * Generates a pair, writes the private key with [write] and shows the
 * public key and the path with [print]. The private key never reaches
 * [print].
 */
export async function main(
  args: readonly string[] = [],
  print: (text: string) => void = console.log,
  write: PrivateKeyWriter = writePrivateKeyFile,
): Promise<void> {
  const { out } = parseArgs(args);
  const keys = await generateVapidKeys();
  const path = await write(keys.privateKey, out);
  print(instructions(keys.publicKey, path));
}

if (import.meta.main) {
  try {
    await main(Deno.args);
  } catch (error) {
    const usage = error instanceof Error && error.message === "usage";
    console.error(
      usage
        ? "Uso: deno run --allow-write tools/web_push/generate_vapid_keys.ts [--out <arquivo novo>]"
        : error instanceof Deno.errors.AlreadyExists
        ? "O arquivo de --out já existe: escolha um caminho novo (nada foi sobrescrito)."
        : "Não foi possível gravar o arquivo da chave privada.",
    );
    Deno.exit(usage ? 2 : 1);
  }
}
