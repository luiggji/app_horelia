import { deepStrictEqual, rejects, strictEqual } from "node:assert/strict";
import {
  base64UrlDecode,
  base64UrlEncode,
  buildWebPushRequest,
  type Bytes,
  encryptPayload,
  importPrivateKey,
  importVapidKeys,
  isPushServiceEndpoint,
  MAX_PLAINTEXT,
  RECORD_SIZE,
  VAPID_LIFETIME_SECONDS,
  vapidAuthorization,
} from "./web_push.ts";

const encoder = new TextEncoder();
const decoder = new TextDecoder();

function hex(text: string): Bytes {
  return Uint8Array.from(text.match(/../g)!.map((b) => parseInt(b, 16)));
}

// RFC 8291, section 5 (and appendix A): the example message. The values are
// the hex of the base64url in the RFC.
const rfc8291 = {
  plaintext: "When I grow up, I want to be a watermelon",
  asPrivate: "c9f58f89813e9f8e872e71f42aa64e1757c9254dcc62b72ddc010bb4043ea11c",
  asPublic: "04fe33f4ab0dea71914db55823f73b54948f41306d920732dbb9a59a53286482200e597a7b" +
    "7bc260ba1c227998580992e93973002f3012a28ae8f06bbb78e5ec0f",
  uaPrivate: "ab5757a70dd4a53e553a6bbf71ffefea2874ec07a6b379e3c48f895a02dc33de",
  uaPublic: "042571b2becdfde360551aaf1ed0f4cd366c11cebe555f89bcb7b186a53339173168ece2eb" +
    "e018597bd30479b86e3c8f8eced577ca59187e9246990db682008b0e",
  authSecret: "05305932a1c7eabe13b6cec9fda48882",
  salt: "0c6bfaadad67958803092d454676f397",
  body: "0c6bfaadad67958803092d454676f397000010004104fe33f4ab0dea71914db55823f73b5494" +
    "8f41306d920732dbb9a59a53286482200e597a7b7bc260ba1c227998580992e93973002f3012a28ae8f06b" +
    "bb78e5ec0ff297de5b429bba7153d3a4ae0caa091fd425f3b4b5414add8ab37a19c1bbb05cf5cb5b2a2e05" +
    "62d558635641ec52812c6c8ff42e95ccb86be7cd",
};

// RFC 8292, section 2.4 and 3.1: the example token and public key.
const rfc8292 = {
  jwt: "eyJ0eXAiOiJKV1QiLCJhbGciOiJFUzI1NiJ9.eyJhdWQiOiJodHRwczovL3B1c2guZXhhbXBsZS5uZXQiLC" +
    "JleHAiOjE0NTM1MjM3NjgsInN1YiI6Im1haWx0bzpwdXNoQGV4YW1wbGUuY29tIn0.i3CYb7t4xfxCDquptFOe" +
    "pC9GAu_HLGkMlMuCGSK2rpiUfnK9ojFwDXb1JrErtmysazNjjvW2L9OkSSHzvoD1oA",
  k: "BA1Hxzyi1RUM1b5wjxsn7nGxAszw2u61m164i3MrAIxHF6YK5h4SDYic-dRuU_RCPCfA5aq9ojSwk5Y2EmClBPs",
};

async function verifyJwt(jwt: string, k: string): Promise<boolean> {
  const key = await crypto.subtle.importKey(
    "raw",
    base64UrlDecode(k),
    { name: "ECDSA", namedCurve: "P-256" },
    false,
    ["verify"],
  );
  const [header, claims, signature] = jwt.split(".");
  return crypto.subtle.verify(
    { name: "ECDSA", hash: "SHA-256" },
    key,
    base64UrlDecode(signature),
    encoder.encode(`${header}.${claims}`),
  );
}

/** The browser side of RFC 8291: decrypts a single-record body. */
async function decryptAsBrowser(
  body: Bytes,
  uaPrivateHex: string,
  authSecret: Bytes,
): Promise<Bytes> {
  const ua = await importPrivateKey(base64UrlEncode(hex(uaPrivateHex)), "ECDH");
  const salt = body.slice(0, 16);
  const rs = new DataView(body.buffer, body.byteOffset).getUint32(16);
  strictEqual(rs, RECORD_SIZE);
  const idLength = body[20];
  const asPublic = body.slice(21, 21 + idLength);
  const asKey = await crypto.subtle.importKey(
    "raw",
    asPublic,
    { name: "ECDH", namedCurve: "P-256" },
    false,
    [],
  );
  const secret = new Uint8Array(
    await crypto.subtle.deriveBits({ name: "ECDH", public: asKey }, ua.privateKey, 256),
  );
  const derive = async (s: Bytes, ikm: Bytes, info: Bytes, n: number) => {
    const key = await crypto.subtle.importKey("raw", ikm, "HKDF", false, ["deriveBits"]);
    return new Uint8Array(
      await crypto.subtle.deriveBits(
        { name: "HKDF", hash: "SHA-256", salt: s, info },
        key,
        n * 8,
      ),
    );
  };
  const keyInfo = new Uint8Array([
    ...encoder.encode("WebPush: info\0"),
    ...ua.publicKey,
    ...asPublic,
  ]);
  const ikm = await derive(authSecret, secret, keyInfo, 32);
  const cek = await derive(salt, ikm, encoder.encode("Content-Encoding: aes128gcm\0"), 16);
  const nonce = await derive(salt, ikm, encoder.encode("Content-Encoding: nonce\0"), 12);
  const aes = await crypto.subtle.importKey("raw", cek, "AES-GCM", false, ["decrypt"]);
  const record = new Uint8Array(
    await crypto.subtle.decrypt({ name: "AES-GCM", iv: nonce }, aes, body.slice(21 + idLength)),
  );
  strictEqual(record[record.length - 1], 0x02);
  return record.slice(0, -1);
}

Deno.test("the private key derives the public key of the RFC 8291 example", async () => {
  const keys = await importPrivateKey(base64UrlEncode(hex(rfc8291.asPrivate)), "ECDH");
  deepStrictEqual(keys.publicKey, hex(rfc8291.asPublic));
  const browser = await importPrivateKey(base64UrlEncode(hex(rfc8291.uaPrivate)), "ECDH");
  deepStrictEqual(browser.publicKey, hex(rfc8291.uaPublic));
});

Deno.test("the body of the RFC 8291 example comes out byte for byte", async () => {
  const senderKeys = await importPrivateKey(base64UrlEncode(hex(rfc8291.asPrivate)), "ECDH");
  const body = await encryptPayload(
    encoder.encode(rfc8291.plaintext),
    hex(rfc8291.uaPublic),
    hex(rfc8291.authSecret),
    { senderKeys, salt: hex(rfc8291.salt) },
  );
  deepStrictEqual(body, hex(rfc8291.body));
});

Deno.test("the browser decrypts the RFC 8291 example body", async () => {
  const plaintext = await decryptAsBrowser(
    hex(rfc8291.body),
    rfc8291.uaPrivate,
    hex(rfc8291.authSecret),
  );
  strictEqual(decoder.decode(plaintext), rfc8291.plaintext);
});

Deno.test("a body with a fresh sender key and salt decrypts in the browser", async () => {
  const message = encoder.encode(JSON.stringify({ v: 1, kind: "x" }));
  const first = await encryptPayload(message, hex(rfc8291.uaPublic), hex(rfc8291.authSecret));
  const second = await encryptPayload(message, hex(rfc8291.uaPublic), hex(rfc8291.authSecret));
  strictEqual(first.length, 86 + message.length + 1 + 16);
  // A new salt and key each time: the same message never looks the same twice.
  strictEqual(base64UrlEncode(first) === base64UrlEncode(second), false);
  deepStrictEqual(
    await decryptAsBrowser(first, rfc8291.uaPrivate, hex(rfc8291.authSecret)),
    message,
  );
});

Deno.test("a wrong subscription or a too large message is refused", async () => {
  const ua = hex(rfc8291.uaPublic);
  const auth = hex(rfc8291.authSecret);
  await rejects(encryptPayload(new Uint8Array(1), ua.slice(1), auth), /invalid_subscription/);
  await rejects(encryptPayload(new Uint8Array(1), ua, auth.slice(1)), /invalid_subscription/);
  const offCurve = ua.slice();
  offCurve[64] ^= 0xff;
  await rejects(encryptPayload(new Uint8Array(1), offCurve, auth), /invalid_subscription/);
  await rejects(
    encryptPayload(new Uint8Array(MAX_PLAINTEXT + 1), ua, auth),
    /payload_too_large/,
  );
  const body = await encryptPayload(new Uint8Array(MAX_PLAINTEXT), ua, auth);
  strictEqual(body.length, 4096);
});

Deno.test("the token of the RFC 8292 example verifies with its public key", async () => {
  strictEqual(await verifyJwt(rfc8292.jwt, rfc8292.k), true);
  const [header, claims] = rfc8292.jwt.split(".");
  deepStrictEqual(JSON.parse(decoder.decode(base64UrlDecode(header))), {
    typ: "JWT",
    alg: "ES256",
  });
  deepStrictEqual(JSON.parse(decoder.decode(base64UrlDecode(claims))), {
    aud: "https://push.example.net",
    exp: 1453523768,
    sub: "mailto:push@example.com",
  });
  // One changed character of the claims and it no longer verifies.
  const tampered = rfc8292.jwt.replace(
    "eyJhdWQiOiJodHRwczovL3B1c2guZXhhbXBsZS5uZXQ",
    "eyJhdWQiOiJodHRwczovL3B1c2guZXhhbXBsZS5uZXR",
  );
  strictEqual(await verifyJwt(tampered, rfc8292.k), false);
});

Deno.test("the VAPID header has the RFC 8292 form and verifies with its key", async () => {
  const keys = await importVapidKeys(base64UrlEncode(hex(rfc8291.asPrivate)));
  const now = 1_765_000_000;
  const header = await vapidAuthorization(
    keys,
    "https://push.example.net/push/JzLQ3raZJfFBR0aqvOMsLrt54w4rJUsV",
    "mailto:push@example.com",
    now,
  );
  const match = /^vapid t=([^,]+), k=(.+)$/.exec(header);
  strictEqual(match !== null, true);
  const [, jwt, k] = match!;
  strictEqual(k, base64UrlEncode(hex(rfc8291.asPublic)));
  strictEqual(await verifyJwt(jwt, k), true);
  const [head, claims, signature] = jwt.split(".");
  deepStrictEqual(JSON.parse(decoder.decode(base64UrlDecode(head))), { typ: "JWT", alg: "ES256" });
  deepStrictEqual(JSON.parse(decoder.decode(base64UrlDecode(claims))), {
    aud: "https://push.example.net",
    exp: now + VAPID_LIFETIME_SECONDS,
    sub: "mailto:push@example.com",
  });
  // ES256 in JWS is the raw r || s, 64 bytes.
  strictEqual(base64UrlDecode(signature).length, 64);
});

Deno.test("base64url decoding refuses what is not base64url", () => {
  deepStrictEqual(base64UrlDecode("AQID"), Uint8Array.of(1, 2, 3));
  deepStrictEqual(base64UrlDecode("_-8="), Uint8Array.of(0xff, 0xef));
  for (const bad of ["a", "ab+c", "a b"]) {
    let code = "";
    try {
      base64UrlDecode(bad);
    } catch (error) {
      code = (error as Error).message;
    }
    strictEqual(code, "invalid_base64url", bad);
  }
});

Deno.test("a private key that is not a P-256 scalar is refused", async () => {
  await rejects(importVapidKeys("not base64!"), /invalid_private_key/);
  await rejects(importVapidKeys(base64UrlEncode(new Uint8Array(31))), /invalid_private_key/);
  await rejects(importVapidKeys(base64UrlEncode(new Uint8Array(32))), /invalid_private_key/);
});

Deno.test("the request carries the headers of RFC 8030, 8291 and 8292", async () => {
  const keys = await importVapidKeys(base64UrlEncode(hex(rfc8291.asPrivate)));
  const subscription = {
    endpoint: "https://fcm.googleapis.com/fcm/send/abc",
    p256dh: base64UrlEncode(hex(rfc8291.uaPublic)),
    auth: base64UrlEncode(hex(rfc8291.authSecret)),
  };
  const { url, init } = await buildWebPushRequest(
    subscription,
    encoder.encode("{}"),
    { ttl: 99_999_999, urgency: "high", topic: "abc_DEF-123" },
    { keys, subject: "mailto:push@example.com" },
    1_765_000_000,
  );
  strictEqual(url, subscription.endpoint);
  strictEqual(init.method, "POST");
  const headers = init.headers as Record<string, string>;
  strictEqual(headers["Content-Encoding"], "aes128gcm");
  strictEqual(headers["TTL"], String(28 * 24 * 60 * 60));
  strictEqual(headers["Urgency"], "high");
  strictEqual(headers["Topic"], "abc_DEF-123");
  strictEqual(headers["Authorization"].startsWith("vapid t="), true);
  const jwt = /t=([^,]+)/.exec(headers["Authorization"])![1];
  const claims = JSON.parse(decoder.decode(base64UrlDecode(jwt.split(".")[1])));
  strictEqual(claims.aud, "https://fcm.googleapis.com");
  deepStrictEqual(
    await decryptAsBrowser(init.body as Bytes, rfc8291.uaPrivate, hex(rfc8291.authSecret)),
    encoder.encode("{}"),
  );
});

Deno.test("only https endpoints of the known push services are taken (M3)", () => {
  for (
    const endpoint of [
      "https://fcm.googleapis.com/fcm/send/abc",
      "https://updates.push.services.mozilla.com/wpush/v2/abc",
      "https://web.push.apple.com/QGx0abc",
      "https://wns2-par02p.notify.windows.com/w/?token=abc",
      "https://FCM.GOOGLEAPIS.COM/fcm/send/abc",
      "https://fcm.googleapis.com:443/fcm/send/abc",
    ]
  ) {
    strictEqual(isPushServiceEndpoint(endpoint), true, endpoint);
  }
  for (
    const endpoint of [
      "http://fcm.googleapis.com/fcm/send/abc",
      "https://169.254.169.254/latest",
      "https://localhost/x",
      "https://attacker.test/x",
      "https://fcm.googleapis.com.attacker.test/x",
      "https://attacker-fcm.googleapis.com/x",
      "https://notify.windows.com/x",
      "https://.notify.windows.com/x",
      "https://evil.test#.notify.windows.com",
      "https://fcm.googleapis.com:8443/fcm/send/abc",
      "https://user:pass@fcm.googleapis.com/fcm/send/abc",
      "https://push.apple.com/x",
      "ftp://fcm.googleapis.com/x",
      "nope",
      "",
    ]
  ) {
    strictEqual(isPushServiceEndpoint(endpoint), false, endpoint);
  }
});

Deno.test("an endpoint that is not https or a bad topic is refused", async () => {
  const keys = await importVapidKeys(base64UrlEncode(hex(rfc8291.asPrivate)));
  const vapid = { keys, subject: "mailto:push@example.com" };
  const p256dh = base64UrlEncode(hex(rfc8291.uaPublic));
  const auth = base64UrlEncode(hex(rfc8291.authSecret));
  await rejects(
    buildWebPushRequest(
      { endpoint: "http://x.test/a", p256dh, auth },
      new Uint8Array(),
      {
        ttl: 60,
      },
      vapid,
      0,
    ),
    /invalid_subscription/,
  );
  await rejects(
    buildWebPushRequest(
      { endpoint: "https://169.254.169.254/latest", p256dh, auth },
      new Uint8Array(),
      { ttl: 60 },
      vapid,
      0,
    ),
    /invalid_subscription/,
  );
  await rejects(
    buildWebPushRequest(
      { endpoint: "nope", p256dh, auth },
      new Uint8Array(),
      { ttl: 60 },
      vapid,
      0,
    ),
    /invalid_subscription/,
  );
  await rejects(
    buildWebPushRequest(
      { endpoint: "https://fcm.googleapis.com/fcm/send/a", p256dh: "@@", auth },
      new Uint8Array(),
      {
        ttl: 60,
      },
      vapid,
      0,
    ),
    /invalid_subscription/,
  );
  await rejects(
    buildWebPushRequest(
      { endpoint: "https://fcm.googleapis.com/fcm/send/a", p256dh, auth },
      new Uint8Array(),
      {
        ttl: 60,
        topic: "x".repeat(33),
      },
      vapid,
      0,
    ),
    /invalid_topic/,
  );
});
