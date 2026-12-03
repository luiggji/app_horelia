// deno test for the three e-mails of spec 008 (contracts/avisos.md; T052):
// the hour in the time zone of the salon, one and more services, the right
// link, and never the internal note, the private note, the reason, who of
// the team acted nor data of another client (FR-026).
import { deepStrictEqual, ok, strictEqual } from "node:assert/strict";
import type { RenderedEmail } from "./common.ts";
import { templates } from "./mod.ts";
import { render as booked } from "./appointment_booked_by_establishment.ts";
import { render as rescheduled } from "./appointment_rescheduled_by_establishment.ts";
import { render as mergeRequest } from "./client_merge_request.ts";

const SP = "America/Sao_Paulo";
const APP_URL = "https://app.horelia.test/";
const APPOINTMENT = "53BFEF4A-0D8F-4761-AA8E-41F455A53423";
const REQUEST = "0b6a0c51-3e0e-4d3c-9b71-6a2b1f6f8e10";
// Fictional decoys: never in these e-mails, even if a payload brought them.
const DECOYS = {
  staff_note: "RECADO_ISCA_8d1f",
  note: "OBSERVACAO_ISCA_1a2b",
  reason: "MOTIVO_ISCA_2b9c",
  booked_by: "EQUIPE_ISCA_6c3d",
  booked_by_name: "EQUIPE_ISCA_6c3d",
  actor_name: "EQUIPE_ISCA_6c3d",
  client_name: "CLIENTE_ISCA_3e7b",
  client_phone: "+5543900000099",
  other_client: "OUTRA_ISCA_5f4e",
};

function appointmentPayload(extra: Record<string, unknown> = {}): Record<string, unknown> {
  return {
    appointment_id: APPOINTMENT,
    establishment_name: "Studio Bela Flor",
    establishment_whatsapp: "+55 43 99999-0001",
    services: ["Manicure"],
    professionals: "Juliana",
    // 17:00 UTC is 14:00 in São Paulo.
    starts_at: "2026-12-03T17:00:00Z",
    ...DECOYS,
    ...extra,
  };
}

function all(email: RenderedEmail): string {
  return `${email.subject}\n${email.text}\n${email.html}`;
}

function noDecoy(kind: string, email: RenderedEmail) {
  for (const [key, value] of Object.entries(DECOYS)) {
    ok(!all(email).includes(value), `${kind} must not carry ${key}`);
  }
}

Deno.test("salon notices: the three kinds are registered", () => {
  strictEqual(templates.appointment_booked_by_establishment, booked);
  strictEqual(templates.appointment_rescheduled_by_establishment, rescheduled);
  strictEqual(templates.client_merge_request, mergeRequest);
});

// ------------------------------------------------------------ booked --

Deno.test("booked by the salon: the draft text with the hour of the salon", () => {
  const email = booked({ payload: appointmentPayload(), timezone: SP });
  strictEqual(email.subject, "Horário marcado pelo salão");
  strictEqual(
    email.text.split("\n\n")[0],
    "Studio Bela Flor marcou um horário para você: Manicure com Juliana, quinta-feira, 3 de dezembro, às 14:00.",
  );
});

Deno.test("booked by the salon: the hour follows the zone of the salon, not the machine", () => {
  const email = booked({ payload: appointmentPayload(), timezone: "America/Manaus" });
  ok(email.text.includes("quinta-feira, 3 de dezembro, às 13:00"), email.text);
});

Deno.test("booked by the salon: more than one service and professional", () => {
  const email = booked({
    payload: appointmentPayload({
      services: ["Manicure", "Pedicure"],
      professionals: "Juliana e Marta",
    }),
    timezone: SP,
  });
  ok(email.text.includes(": Manicure e Pedicure com Juliana e Marta, quinta-feira"), email.text);
});

Deno.test("booked by the salon: Ver no app opens the appointment, then the discreet WhatsApp", () => {
  const email = booked({ payload: appointmentPayload(), timezone: SP, clienteAppUrl: APP_URL });
  const lines = email.text.split("\n\n");
  deepStrictEqual(lines.slice(1, 3), [
    `Ver no app: https://app.horelia.test/appointments/${APPOINTMENT.toLowerCase()}`,
    "Falar com o salão no WhatsApp: https://wa.me/5543999990001",
  ]);
  ok(email.html.indexOf("Ver no app") < email.html.indexOf("WhatsApp"), "the app comes first");
  noDecoy("booked", email);
});

Deno.test("booked by the salon: without the app address or a valid id, it says where to look", () => {
  for (
    const [url, id] of [
      [undefined, APPOINTMENT],
      ["http://app.horelia.test", APPOINTMENT],
      [APP_URL, "not-an-id"],
    ] as const
  ) {
    const email = booked({
      payload: appointmentPayload({ appointment_id: id, establishment_whatsapp: null }),
      timezone: SP,
      clienteAppUrl: url,
    });
    ok(!email.text.includes("Ver no app:"), `no link for ${url} ${id}`);
    ok(email.text.includes("Para ver os detalhes, abra o app Horélia em Agendamentos."));
    ok(!email.text.includes("wa.me"), "no WhatsApp without the number");
  }
});

Deno.test("booked by the salon: no name of the salon opens with a capital letter", () => {
  const email = booked({ payload: appointmentPayload({ establishment_name: null }), timezone: SP });
  ok(email.text.startsWith("O salão marcou um horário para você:"), email.text);
});

// ------------------------------------------------------- rescheduled --

Deno.test("rescheduled by the salon: the new and the old hour in the zone of the salon", () => {
  const email = rescheduled({
    payload: appointmentPayload({
      starts_at: "2026-12-04T13:00:00Z",
      old_starts_at: "2026-12-03T17:00:00Z",
      professionals: "Marta",
    }),
    timezone: SP,
  });
  strictEqual(email.subject, "Seu horário mudou");
  strictEqual(
    email.text.split("\n\n")[0],
    "Studio Bela Flor mudou o seu horário para sexta-feira, 4 de dezembro, às 10:00, com Marta. Antes era quinta-feira, 3 de dezembro, às 14:00.",
  );
});

Deno.test("rescheduled by the salon: without the old hour or the professional, the sentence holds", () => {
  const email = rescheduled({
    payload: appointmentPayload({
      starts_at: "2026-12-04T13:00:00Z",
      old_starts_at: null,
      professionals: null,
    }),
    timezone: SP,
  });
  strictEqual(
    email.text.split("\n\n")[0],
    "Studio Bela Flor mudou o seu horário para sexta-feira, 4 de dezembro, às 10:00.",
  );
});

Deno.test("rescheduled by the salon: Ver no app and the WhatsApp, and nothing of the team", () => {
  const email = rescheduled({
    payload: appointmentPayload({ old_starts_at: "2026-12-02T17:00:00Z" }),
    timezone: SP,
    clienteAppUrl: APP_URL,
  });
  ok(email.text.includes(`Ver no app: https://app.horelia.test/appointments/`), email.text);
  ok(email.text.includes("https://wa.me/5543999990001"));
  noDecoy("rescheduled", email);
});

// ----------------------------------------------------- merge request --

function mergePayload(extra: Record<string, unknown> = {}): Record<string, unknown> {
  return {
    merge_request_id: REQUEST,
    establishment_name: "Studio Bela Flor",
    establishment_whatsapp: "+5543999990001",
    completed_count: 6,
    upcoming_count: 1,
    // 02:30 UTC on the 10th is 23:30 on the 9th in São Paulo.
    expires_at: "2026-12-10T02:30:00Z",
    ...DECOYS,
    ...extra,
  };
}

Deno.test("merge request: the draft text, with the last day in the zone of the salon", () => {
  const email = mergeRequest({ payload: mergePayload(), timezone: SP });
  strictEqual(email.subject, "Juntar o seu histórico");
  deepStrictEqual(email.text.split("\n\n").slice(0, 2), [
    "Studio Bela Flor quer juntar o seu histórico de lá à sua conta: 6 atendimentos e 1 horário marcado.",
    "Você decide até 9 de dezembro.",
  ]);
});

Deno.test("merge request: singular, plural and a part that is zero", () => {
  const cases: Array<[number | undefined, number | undefined, string]> = [
    [1, 2, ": 1 atendimento e 2 horários marcados."],
    [3, 0, ": 3 atendimentos."],
    [0, 1, ": 1 horário marcado."],
    [0, 0, " quer juntar o seu histórico de lá à sua conta."],
    [undefined, undefined, " quer juntar o seu histórico de lá à sua conta."],
  ];
  for (const [completed, upcoming, ending] of cases) {
    const email = mergeRequest({
      payload: mergePayload({ completed_count: completed, upcoming_count: upcoming }),
      timezone: SP,
    });
    ok(email.text.split("\n\n")[0].endsWith(ending), `${completed}/${upcoming}: ${email.text}`);
  }
});

Deno.test("merge request: Responder no app opens the request, then the WhatsApp", () => {
  const email = mergeRequest({ payload: mergePayload(), timezone: SP, clienteAppUrl: APP_URL });
  ok(
    email.text.includes(`Responder no app: https://app.horelia.test/merge-requests/${REQUEST}`),
    email.text,
  );
  ok(email.text.indexOf("Responder no app") < email.text.indexOf("wa.me"));
  ok(!email.text.includes("/appointments/"), "never a link to an appointment");
  noDecoy("merge request", email);
});

Deno.test("merge request: without the link or a valid deadline it still reads well", () => {
  const email = mergeRequest({
    payload: mergePayload({ merge_request_id: "x", expires_at: "nope" }),
    timezone: SP,
    clienteAppUrl: APP_URL,
  });
  ok(!email.text.includes("Responder no app:"));
  ok(!email.text.includes("Você decide até"));
  ok(email.text.includes("Para responder, abra o app Horélia e toque no aviso, em Notificações."));
});

Deno.test("salon notices: text from the salon is escaped in the HTML", () => {
  const hostile = `<script>alert("x")</script>`;
  for (const render of [booked, rescheduled, mergeRequest]) {
    const { html } = render({
      payload: { ...appointmentPayload(), ...mergePayload(), establishment_name: hostile },
      timezone: SP,
      clienteAppUrl: APP_URL,
    });
    ok(!html.includes("<script>"), "markup escaped");
  }
});
