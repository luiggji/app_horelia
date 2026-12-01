// deno test for push/message.ts (contracts/envio-push-e-sentry.md, "Mensagem").
import { deepStrictEqual, ok, strictEqual } from "node:assert/strict";
import { buildMessage, MAX_TTL_SECONDS, ttlSeconds } from "./message.ts";

const NOW = Date.UTC(2026, 11, 4, 12, 0, 0);
const DEVICE = { device_id: "dev-1", token: "device-token-a" };

function reminder(overrides: Record<string, unknown> = {}): Record<string, unknown> {
  return {
    notification_id: "n-1",
    kind: "appointment_reminder",
    establishment_name: "Studio Bela Flor",
    timezone: "America/Sao_Paulo",
    starts_at: "2026-12-05T12:00:00Z",
    appointment_id: "a-1",
    ask_attendance: true,
    expires_at: "2026-12-05T12:00:00Z",
    ...overrides,
  };
}

Deno.test("the message has the exact shape: data only, text values, high priority", () => {
  deepStrictEqual(buildMessage(reminder(), DEVICE, NOW), {
    message: {
      token: "device-token-a",
      data: {
        v: "1",
        notification_id: "n-1",
        kind: "appointment_reminder",
        establishment_name: "Studio Bela Flor",
        timezone: "America/Sao_Paulo",
        starts_at: "2026-12-05T12:00:00Z",
        appointment_id: "a-1",
        ask_attendance: "1",
        expires_at: "2026-12-05T12:00:00Z",
        device_id: "dev-1",
      },
      android: { priority: "HIGH", ttl: "86400s", collapse_key: "n-1" },
    },
  });
});

Deno.test("the three kinds go with high priority and no notification block", () => {
  const kinds = [
    reminder(),
    reminder({ kind: "appointment_cancelled_by_establishment", ask_attendance: undefined }),
    {
      notification_id: "n-2",
      kind: "waitlist_opening",
      establishment_name: "Studio Bela Flor",
      timezone: "America/Sao_Paulo",
      local_date: "2026-12-05",
      period_label: "de manhã",
      expires_at: "2026-12-06T03:00:00Z",
    },
  ];
  for (const push of kinds) {
    const built = buildMessage(push, DEVICE, NOW);
    ok(built);
    strictEqual(built.message.android.priority, "HIGH");
    ok(!("notification" in built.message), "data only");
    for (const value of Object.values(built.message.data)) {
      strictEqual(typeof value, "string");
    }
  }
});

Deno.test("empty fields are left out", () => {
  const built = buildMessage(
    reminder({ appointment_id: "", starts_at: null, ask_attendance: undefined }),
    DEVICE,
    NOW,
  );
  ok(built);
  deepStrictEqual(Object.keys(built.message.data).sort(), [
    "device_id",
    "establishment_name",
    "expires_at",
    "kind",
    "notification_id",
    "timezone",
    "v",
  ]);
});

Deno.test("no field of service, professional, address or note goes (Q7)", () => {
  const built = buildMessage(
    reminder({
      services: ["Escova"],
      professionals: "Ana Paula",
      address_line: "Rua das Flores, 100",
      note: "RECADO_ISCA",
      client_name: "CLIENTE_ISCA",
      title: "Lembrete",
      body: "Texto",
    }),
    DEVICE,
    NOW,
  );
  ok(built);
  const all = JSON.stringify(built);
  for (const banned of ["Escova", "Ana Paula", "Rua das Flores", "RECADO_ISCA", "CLIENTE_ISCA"]) {
    ok(!all.includes(banned), `${banned} must not go`);
  }
  for (const key of ["services", "professionals", "address_line", "note", "title", "body"]) {
    ok(!(key in built.message.data), `${key} must not go`);
  }
});

Deno.test("the ttl is the seconds until expires_at, up to 28 days", () => {
  strictEqual(ttlSeconds("2026-12-04T12:00:01Z", NOW), 1);
  strictEqual(ttlSeconds("2026-12-04T12:00:01.999Z", NOW), 1);
  strictEqual(ttlSeconds("2026-12-04T12:00:00.999Z", NOW), 0);
  strictEqual(
    ttlSeconds(new Date(NOW + MAX_TTL_SECONDS * 1000).toISOString(), NOW),
    MAX_TTL_SECONDS,
  );
  strictEqual(
    ttlSeconds(new Date(NOW + MAX_TTL_SECONDS * 1000 + 3_600_000).toISOString(), NOW),
    MAX_TTL_SECONDS,
  );
  strictEqual(ttlSeconds("2026-12-04T11:00:00Z", NOW), 0);
  strictEqual(ttlSeconds("not a date", NOW), 0);
  strictEqual(ttlSeconds(undefined, NOW), 0);
  const nearLimit = buildMessage(
    reminder({ expires_at: new Date(NOW + 30 * 24 * 3_600_000).toISOString() }),
    DEVICE,
    NOW,
  );
  strictEqual(nearLimit?.message.android.ttl, `${MAX_TTL_SECONDS}s`);
  strictEqual(
    buildMessage(reminder({ expires_at: "2026-12-04T12:00:05Z" }), DEVICE, NOW)?.message.android
      .ttl,
    "5s",
  );
});

Deno.test("a ttl of 0 builds no message", () => {
  strictEqual(buildMessage(reminder({ expires_at: "2026-12-04T12:00:00Z" }), DEVICE, NOW), null);
  strictEqual(buildMessage(reminder({ expires_at: "2026-12-01T12:00:00Z" }), DEVICE, NOW), null);
  strictEqual(buildMessage(reminder({ expires_at: undefined }), DEVICE, NOW), null);
});

Deno.test("the collapse key is the notification id; the time zone falls back to the item", () => {
  const built = buildMessage(reminder({ timezone: undefined }), DEVICE, NOW, "America/Manaus");
  strictEqual(built?.message.android.collapse_key, "n-1");
  strictEqual(built?.message.data.timezone, "America/Manaus");
});
