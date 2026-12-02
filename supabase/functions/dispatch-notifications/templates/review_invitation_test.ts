// deno test for the "Como foi?" e-mail (spec 007, FR-036; contracts/avisos.md).
import { ok, strictEqual } from "node:assert/strict";
import { render } from "./review_invitation.ts";
import { templates } from "./mod.ts";

const APPOINTMENT = "53bfef4a-0d8f-4761-aa8e-41f455a53423";
const APP_URL = "https://app.horelia.test";
// Fictional decoys: never in this e-mail, even if a payload brought them.
const DECOYS = [
  "PROFISSIONAL_ISCA_5c2a",
  "RECADO_ISCA_8d1f",
  "CLIENTE_ISCA_3e7b",
  "+5543900000001",
];

function payload(overrides: Record<string, unknown> = {}): Record<string, unknown> {
  return {
    appointment_id: APPOINTMENT,
    establishment_id: "6f1c7a52-8f0e-4c55-9d43-2b0d4bb1a001",
    establishment_name: "Studio Bela Flor",
    services: ["Manicure em gel"],
    review_deadline: "2027-01-02T03:00:00Z",
    professionals: DECOYS[0],
    note: DECOYS[1],
    client_name: DECOYS[2],
    client_phone: DECOYS[3],
    ...overrides,
  };
}

function all(email: { subject: string; text: string; html: string }): string {
  return `${email.subject}\n${email.text}\n${email.html}`;
}

Deno.test("review invitation: registered for its kind", () => {
  strictEqual(templates.review_invitation, render);
});

Deno.test("review invitation: one service names it, in lower case", () => {
  const email = render({ payload: payload(), timezone: "America/Sao_Paulo" });
  strictEqual(email.subject, "Como foi?");
  ok(
    email.text.includes(
      "Studio Bela Flor: como foi o seu atendimento de manicure em gel? Conte em poucos toques.",
    ),
    email.text,
  );
  ok(
    email.text.includes("Você pode avaliar até 1 de janeiro."),
    "the last day in the salon's zone, before the exclusive deadline",
  );
});

Deno.test("review invitation: more than one service, or none, says the appointment", () => {
  for (const services of [["Escova", "Manicure"], [], undefined]) {
    const email = render({ payload: payload({ services }), timezone: "America/Sao_Paulo" });
    ok(
      email.text.includes(
        "Studio Bela Flor: como foi o seu atendimento? Conte em poucos toques.",
      ),
      `${JSON.stringify(services)}: ${email.text}`,
    );
  }
});

Deno.test("review invitation: the Avaliar link opens the review screen of the appointment", () => {
  for (const base of [APP_URL, `${APP_URL}/`]) {
    const email = render({
      payload: payload(),
      timezone: "America/Sao_Paulo",
      clienteAppUrl: base,
    });
    const href = `${APP_URL}/appointments/${APPOINTMENT}/review`;
    ok(email.text.includes(`Avaliar: ${href}`), email.text);
    ok(email.html.includes(`href="${href}"`));
    ok(email.html.includes(">Avaliar</a>"));
    ok(!email.text.includes("Abra o app"), "no instructions when there is a link");
  }
});

Deno.test("review invitation: without a safe address there is no link, only where to find it", () => {
  const cases: Array<[Record<string, unknown>, string | undefined]> = [
    [payload(), undefined],
    [payload(), "http://app.horelia.test"],
    [payload(), "horelia://app"],
    [payload(), "not a url"],
    [payload({ appointment_id: "../../etc" }), APP_URL],
    [payload({ appointment_id: undefined }), APP_URL],
  ];
  for (const [input, clienteAppUrl] of cases) {
    const email = render({ payload: input, timezone: "America/Sao_Paulo", clienteAppUrl });
    ok(!email.html.includes("<a "), `${clienteAppUrl} / ${input.appointment_id}: no link`);
    ok(!all(email).includes("/review"));
    ok(email.text.includes('toque em "Avaliar" em Agendamentos, Anteriores'));
  }
});

Deno.test("review invitation: no data of another person, no professional and no note", () => {
  const email = render({
    payload: payload(),
    timezone: "America/Sao_Paulo",
    clienteAppUrl: APP_URL,
  });
  for (const decoy of DECOYS) {
    ok(!all(email).includes(decoy), `must not carry ${decoy}`);
  }
});

Deno.test("review invitation: an invalid deadline is left out", () => {
  const email = render({
    payload: payload({ review_deadline: "nope" }),
    timezone: "America/Sao_Paulo",
  });
  ok(!email.text.includes("avaliar até"));
  ok(!email.text.includes("Invalid"));
});
