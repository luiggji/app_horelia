import {
  deepStrictEqual,
  match,
  notStrictEqual,
  ok,
  rejects,
  strictEqual,
  throws,
} from "node:assert/strict";
import {
  base64UrlDecode,
  base64UrlEncode,
  generateVapidKeys,
  instructions,
  main,
  parseArgs,
  writePrivateKeyFile,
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

Deno.test("the screen shows the public key and the path, never the private key (B7)", async () => {
  const keys = await generateVapidKeys();
  const text = instructions(keys.publicKey, "/tmp/horelia-vapid-private-x.txt");
  ok(text.includes(`WEB_PUSH_VAPID_PUBLIC_KEY=${keys.publicKey}`));
  ok(text.includes("/tmp/horelia-vapid-private-x.txt"));
  ok(!text.includes(keys.privateKey));
  ok(!text.includes("WEB_PUSH_VAPID_PRIVATE_KEY="));
  ok(text.includes("Secrets"));
});

Deno.test("main writes the private key once and prints only the public key and the path", async () => {
  const printed: string[] = [];
  const written: Array<[string, string | undefined]> = [];
  await main(
    ["--out", "/home/dona/vapid.txt"],
    (text) => printed.push(text),
    (privateKey, out) => {
      written.push([privateKey, out]);
      return Promise.resolve(out ?? "/tmp/x");
    },
  );
  strictEqual(written.length, 1);
  strictEqual(written[0][1], "/home/dona/vapid.txt");
  strictEqual(base64UrlDecode(written[0][0]).length, 32);
  strictEqual(printed.length, 1);
  match(printed[0], /WEB_PUSH_VAPID_PUBLIC_KEY=[A-Za-z0-9_-]{87}\n/);
  ok(printed[0].includes("/home/dona/vapid.txt"));
  ok(!printed[0].includes(written[0][0]), "the private key never reaches the screen");
});

Deno.test("the command line takes only --out with a path", () => {
  deepStrictEqual(parseArgs([]), {});
  deepStrictEqual(parseArgs(["--out", "a.txt"]), { out: "a.txt" });
  deepStrictEqual(parseArgs(["--out=a.txt"]), { out: "a.txt" });
  for (
    const args of [["--out"], ["--out="], ["--out", ""], ["a.txt"], ["--print"], [
      "--out",
      "a",
      "b",
    ]]
  ) {
    throws(() => parseArgs(args), /usage/, JSON.stringify(args));
  }
});

// `deno test` in CI grants no permission; with --allow-read --allow-write
// the real file is checked too.
const canWrite = Deno.permissions.querySync({ name: "write" }).state === "granted" &&
  Deno.permissions.querySync({ name: "read" }).state === "granted";

Deno.test({
  name: "the private key file is new and only its owner reads it (0600)",
  ignore: !canWrite,
  async fn() {
    const dir = await Deno.makeTempDir();
    try {
      const out = `${dir}/vapid.txt`;
      strictEqual(await writePrivateKeyFile("SECRET_SCALAR", out), out);
      strictEqual(await Deno.readTextFile(out), "WEB_PUSH_VAPID_PRIVATE_KEY=SECRET_SCALAR\n");
      if (Deno.build.os !== "windows") {
        strictEqual((await Deno.stat(out)).mode! & 0o777, 0o600);
      }
      await rejects(writePrivateKeyFile("OTHER", out), Deno.errors.AlreadyExists);
      strictEqual(await Deno.readTextFile(out), "WEB_PUSH_VAPID_PRIVATE_KEY=SECRET_SCALAR\n");

      const temp = await writePrivateKeyFile("SECRET_SCALAR");
      try {
        ok(temp.includes("horelia-vapid-private-"));
        if (Deno.build.os !== "windows") {
          strictEqual((await Deno.stat(temp)).mode! & 0o777, 0o600);
        }
      } finally {
        await Deno.remove(temp);
      }
    } finally {
      await Deno.remove(dir, { recursive: true });
    }
  },
});
