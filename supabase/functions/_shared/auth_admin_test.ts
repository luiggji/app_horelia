import { deepStrictEqual, strictEqual } from "node:assert/strict";
import { authErrorCode, deleteAllFactors } from "./auth_admin.ts";

const USER = "a0000000-0000-4000-8000-00000000000a";
const F1 = "f1000000-0000-4000-8000-000000000001";
const F2 = "f2000000-0000-4000-8000-000000000002";
const KEY = "service-role-fake-0123456789";
const project = { url: "https://proj.supabase.test/", serviceRoleKey: KEY };

function fakeAuth(answer: (method: string, path: string) => Response | Promise<Response>) {
  const calls: Array<[string, string, string | null]> = [];
  const fetchImpl = ((input: string | URL | Request, init?: RequestInit) => {
    const url = new URL(String(input));
    const method = init?.method ?? "GET";
    const auth = new Headers(init?.headers).get("Authorization");
    calls.push([method, url.pathname, auth]);
    return Promise.resolve(answer(method, url.pathname));
  }) as typeof fetch;
  return { fetchImpl, calls };
}

Deno.test("deletes every factor of the account with the service role", async () => {
  const { fetchImpl, calls } = fakeAuth((method) =>
    method === "GET"
      ? Response.json([{ id: F1, factor_type: "totp" }, { id: F2, factor_type: "totp" }])
      : new Response(null, { status: 200 })
  );
  strictEqual(await deleteAllFactors(USER, project, fetchImpl), undefined);
  deepStrictEqual(calls, [
    ["GET", `/auth/v1/admin/users/${USER}/factors`, `Bearer ${KEY}`],
    ["DELETE", `/auth/v1/admin/users/${USER}/factors/${F1}`, `Bearer ${KEY}`],
    ["DELETE", `/auth/v1/admin/users/${USER}/factors/${F2}`, `Bearer ${KEY}`],
  ]);
});

Deno.test("an account Auth no longer has, no factor or a factor already gone is done", async () => {
  const gone = fakeAuth(() => new Response("{}", { status: 404 }));
  strictEqual(await deleteAllFactors(USER, project, gone.fetchImpl), undefined);
  const none = fakeAuth(() => Response.json({ factors: [] }));
  strictEqual(await deleteAllFactors(USER, project, none.fetchImpl), undefined);
  strictEqual(none.calls.length, 1);
  const raced = fakeAuth((method) =>
    method === "GET" ? Response.json([{ id: F1 }]) : new Response(null, { status: 404 })
  );
  strictEqual(await deleteAllFactors(USER, project, raced.fetchImpl), undefined);
});

Deno.test("each failure has its code and stops at once", async () => {
  const down = fakeAuth(() => Promise.reject(new TypeError("down")));
  strictEqual(await deleteAllFactors(USER, project, down.fetchImpl), "auth_network");
  const locked = fakeAuth(() => new Response(null, { status: 401 }));
  strictEqual(await deleteAllFactors(USER, project, locked.fetchImpl), "auth_auth");
  const half = fakeAuth((method) =>
    method === "GET" ? Response.json([{ id: F1 }, { id: F2 }]) : new Response(null, { status: 500 })
  );
  strictEqual(await deleteAllFactors(USER, project, half.fetchImpl), "auth_5xx");
  strictEqual(half.calls.length, 2);
  const odd = fakeAuth(() => Response.json({ nope: true }));
  strictEqual(await deleteAllFactors(USER, project, odd.fetchImpl), "auth_unexpected");
  const badId = fakeAuth(() => Response.json([{ id: "../../users" }]));
  strictEqual(await deleteAllFactors(USER, project, badId.fetchImpl), "auth_unexpected");
  strictEqual(badId.calls.length, 1, "an id that is not a uuid is never put in a path");
  strictEqual(await deleteAllFactors("../x", project, down.fetchImpl), "invalid_user");
});

Deno.test("the codes of the Auth API", () => {
  strictEqual(authErrorCode(403), "auth_auth");
  strictEqual(authErrorCode(429), "auth_429");
  strictEqual(authErrorCode(503), "auth_5xx");
  strictEqual(authErrorCode(422), "auth_422");
});
