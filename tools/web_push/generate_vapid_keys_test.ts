import { deepStrictEqual, match, notStrictEqual, ok, strictEqual } from "node:assert/strict";
import {
  base64UrlDecode,
  base64UrlEncode,
  generateVapidKeys,
  instructions,
  main,
} from "./generate_vapid_keys.ts";

const BASE64URL = /^[A-Za-z0-9_-]+$/;

Deno.test("the private key is the 32-byte scalar and the public key its uncompressed point", async () => {
  const keys = await generateVapidKeys();
  match(keys.privateKey, BASE64URL);
  match(keys.publicKey, BASE64URL);
  strictEqual(base64UrlDecode(keys.privateKey).length, 32);
  const point = base64UrlDecode(keys.publicKey);
  strictEqual(point.length, 65);
  strictEqual(point[0], 0x04);
});

Deno.test("the two halves are one pair: a signature of the private key checks with the public", async () => {
  const keys = await generateVapidKeys();
  const point = base64UrlDecode(keys.publicKey);
  // The form the functions use: the bare scalar, with the point it belongs to.
  const privateKey = await crypto.subtle.importKey(
    "jwk",
    {
      kty: "EC",
      crv: "P-256",
      d: keys.privateKey,
      x: base64UrlEncode(point.slice(1, 33)),
      y: base64UrlEncode(point.slice(33)),
    },
    { name: "ECDSA", namedCurve: "P-256" },
    false,
    ["sign"],
  );
  const publicKey = await crypto.subtle.importKey(
    "raw",
    point,
    { name: "ECDSA", namedCurve: "P-256" },
    false,
    ["verify"],
  );
  const data = new TextEncoder().encode("vapid");
  const algorithm = { name: "ECDSA", hash: "SHA-256" };
  const signature = await crypto.subtle.sign(algorithm, privateKey, data);
  ok(await crypto.subtle.verify(algorithm, publicKey, signature, data));
});

Deno.test("each run makes a new pair", async () => {
  const [a, b] = await Promise.all([generateVapidKeys(), generateVapidKeys()]);
  notStrictEqual(a.privateKey, b.privateKey);
  notStrictEqual(a.publicKey, b.publicKey);
});

Deno.test("base64url has no padding and goes back to the same bytes", () => {
  const bytes = Uint8Array.from([0xfb, 0xff, 0x00, 0x3e, 0x3f]);
  const text = base64UrlEncode(bytes);
  strictEqual(text, "-_8APj8");
  deepStrictEqual(base64UrlDecode(text), bytes);
});

Deno.test("the screen names each key and where it goes, and nothing is written", async () => {
  const keys = await generateVapidKeys();
  const text = instructions(keys);
  ok(text.includes(`WEB_PUSH_VAPID_PUBLIC_KEY=${keys.publicKey}`));
  ok(text.includes(`WEB_PUSH_VAPID_PRIVATE_KEY=${keys.privateKey}`));
  ok(text.includes("Secrets"));
  ok(text.includes("Nada foi gravado em arquivo"));
});

// `deno test` grants no permission: no network, no file, no environment.
Deno.test("the script runs with no permission and prints the pair once", async () => {
  const printed: string[] = [];
  await main((text) => printed.push(text));
  strictEqual(printed.length, 1);
  match(printed[0], /WEB_PUSH_VAPID_PUBLIC_KEY=[A-Za-z0-9_-]{87}\n/);
  match(printed[0], /WEB_PUSH_VAPID_PRIVATE_KEY=[A-Za-z0-9_-]{43}\n/);
});
