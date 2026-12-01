// deno test for _shared/sentry.ts (contracts/envio-push-e-sentry.md,
// "Sentry nas functions"). The events go to a fake fetch; no real call.
import { deepStrictEqual, ok, strictEqual } from "node:assert/strict";
import { fakeSentryFetch } from "./fake_sentry.ts";
import { createReporter, noopReporter, scrubMessage } from "./sentry.ts";

const DSN = "https://publickey@o0.ingest.sentry.test/1";
const EMAIL = "cliente.ficticia@example.com";
const DEVICE_TOKEN = "fakeToken_" + "aB3dE5fG7h".repeat(12) + ":APA91bFAKE";

Deno.test("without SENTRY_DSN nothing goes out and nothing breaks", async () => {
  const sentry = fakeSentryFetch();
  for (const dsn of [undefined, "", "   "]) {
    const reporter = createReporter({ dsn, fetch: sentry.fetch });
    strictEqual(reporter, noopReporter);
    reporter.reportFailure({ fn: "dispatch-notifications", step: "push", code: "fcm_auth" });
    reporter.reportException(new Error("boom"), { fn: "account-cleanup", step: "run" });
    await reporter.flush();
  }
  strictEqual(sentry.raw.length, 0);
});

Deno.test("a failure carries only the allowlisted fields, grouped by fn, step and code", async () => {
  const sentry = fakeSentryFetch();
  const reporter = createReporter({ dsn: DSN, environment: "staging", fetch: sentry.fetch });
  reporter.reportFailure({
    fn: "dispatch-notifications",
    step: "push",
    code: "fcm_invalid",
    deliveryId: "d0000000-0000-4000-8000-000000000001",
  });
  await reporter.flush();
  strictEqual(sentry.events.length, 1);
  const event = sentry.events[0];
  // `sdk` (name and version of the library) is added by the SDK after beforeSend.
  deepStrictEqual(
    Object.keys(event).filter((key) => key !== "sdk").sort(),
    ["environment", "event_id", "fingerprint", "level", "message", "platform", "tags", "timestamp"],
  );
  strictEqual(event.message, "dispatch-notifications · push · fcm_invalid");
  deepStrictEqual(event.tags, {
    fn: "dispatch-notifications",
    step: "push",
    code: "fcm_invalid",
    deliveryId: "d0000000-0000-4000-8000-000000000001",
  });
  deepStrictEqual(event.fingerprint, ["dispatch-notifications", "push", "fcm_invalid"]);
  strictEqual(event.environment, "staging");
  strictEqual(event.level, "error");
  for (const banned of ["request", "user", "extra", "contexts", "breadcrumbs", "server_name"]) {
    ok(!(banned in event), `${banned} must not go`);
  }
});

Deno.test("an exception with an e-mail and a device token in its message arrives clean", async () => {
  const sentry = fakeSentryFetch();
  const reporter = createReporter({ dsn: DSN, environment: "staging", fetch: sentry.fetch });
  const error = new TypeError(
    `send to ${EMAIL} failed for token ${DEVICE_TOKEN}, "Maria Ficticia", phone 43 99999-0000`,
  );
  reporter.reportException(error, { fn: "account-cleanup", step: "run" });
  await reporter.flush();
  strictEqual(sentry.events.length, 1);
  const all = sentry.raw.join("\n");
  for (const secret of [EMAIL, DEVICE_TOKEN, "aB3dE5fG7h", "Maria Ficticia", "99999"]) {
    ok(!all.includes(secret), `the envelope must not carry ${secret}`);
  }
  const event = sentry.events[0] as {
    exception: { values: Array<{ type: string; value: string; stacktrace?: unknown }> };
    tags: Record<string, string>;
    fingerprint: string[];
  };
  strictEqual(event.exception.values[0].type, "TypeError");
  ok(event.exception.values[0].value.includes("[removido]"));
  ok(event.exception.values[0].stacktrace, "the stack goes");
  deepStrictEqual(event.tags, { fn: "account-cleanup", step: "run", code: "TypeError" });
  deepStrictEqual(event.fingerprint, ["account-cleanup", "run", "TypeError"]);
});

Deno.test("the second equal event of the same execution does not go", async () => {
  const sentry = fakeSentryFetch();
  const reporter = createReporter({ dsn: DSN, fetch: sentry.fetch });
  for (let i = 0; i < 3; i++) {
    reporter.reportFailure({
      fn: "dispatch-notifications",
      step: "push",
      code: "fcm_auth",
      deliveryId: `d${i}`,
    });
  }
  reporter.reportFailure({ fn: "dispatch-notifications", step: "push", code: "fcm_5xx" });
  reporter.reportException(new Error("a"), { fn: "dispatch-notifications", step: "deliver" });
  reporter.reportException(new Error("b"), { fn: "dispatch-notifications", step: "deliver" });
  await reporter.flush();
  deepStrictEqual(
    sentry.events.map((e) => (e.tags as Record<string, string>).code),
    ["fcm_auth", "fcm_5xx", "Error"],
  );

  // A new execution is a new reporter: the same failure goes again.
  const next = createReporter({ dsn: DSN, fetch: sentry.fetch });
  next.reportFailure({ fn: "dispatch-notifications", step: "push", code: "fcm_auth" });
  await next.flush();
  strictEqual(sentry.events.length, 4);
});

Deno.test("the scrub removes e-mails, quoted text, long numbers and long codes", () => {
  strictEqual(scrubMessage(`no ${EMAIL} here`), "no [removido] here");
  strictEqual(scrubMessage(`name "Ana" and 'Bia'`), "name [removido] and [removido]");
  strictEqual(scrubMessage("call +55 43 99999-0000 now"), "call [removido] now");
  strictEqual(scrubMessage(`token ${DEVICE_TOKEN}`), "token [removido]");
  strictEqual(scrubMessage("db down"), "db down");
});
