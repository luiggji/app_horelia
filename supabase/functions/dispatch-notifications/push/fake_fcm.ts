// Fakes of Google for the tests: a service account with a key generated on
// the spot and a fetch that answers for the token endpoint and
// messages:send. Nothing reaches Google.
import { type FcmMessage, TOKEN_URL } from "./fcm.ts";

/** A service account with a key made for the test (never a real one). */
export async function testServiceAccount(): Promise<{ json: string; publicKey: CryptoKey }> {
  const pair = await crypto.subtle.generateKey(
    {
      name: "RSASSA-PKCS1-v1_5",
      modulusLength: 2048,
      publicExponent: new Uint8Array([1, 0, 1]),
      hash: "SHA-256",
    },
    true,
    ["sign", "verify"],
  );
  const pkcs8 = new Uint8Array(await crypto.subtle.exportKey("pkcs8", pair.privateKey));
  let binary = "";
  for (const byte of pkcs8) binary += String.fromCharCode(byte);
  const lines = btoa(binary).match(/.{1,64}/g) ?? [];
  const pem = `-----BEGIN PRIVATE KEY-----\n${lines.join("\n")}\n-----END PRIVATE KEY-----\n`;
  return {
    json: JSON.stringify({
      type: "service_account",
      project_id: "horelia-test",
      client_email: "push@horelia-test.iam.gserviceaccount.test",
      private_key: pem,
    }),
    publicKey: pair.publicKey,
  };
}

/** A fake Google: the token endpoint and messages:send. */
export function fakeGoogle(
  options: {
    send?: (body: FcmMessage, call: number) => Response | Promise<Response>;
    token?: () => Response | Promise<Response>;
  } = {},
) {
  const tokenCalls: string[] = [];
  const sends: Array<{ url: string; auth: string | null; body: FcmMessage }> = [];
  let issued = 0;
  const fetchImpl = (async (input: string | URL | Request, init?: RequestInit) => {
    const url = String(input);
    if (url === TOKEN_URL) {
      tokenCalls.push(String(init?.body));
      if (options.token) {
        return await options.token();
      }
      issued++;
      return Response.json({ access_token: `ya29.fake-${issued}`, expires_in: 3599 });
    }
    const body = JSON.parse(String(init?.body)) as FcmMessage;
    sends.push({ url, auth: new Headers(init?.headers).get("Authorization"), body });
    if (options.send) {
      return await options.send(body, sends.length);
    }
    return Response.json({ name: `projects/horelia-test/messages/m${sends.length}` });
  }) as typeof fetch;
  return { fetch: fetchImpl, tokenCalls, sends };
}
