import { strictEqual } from "node:assert/strict";
import { templates } from "./mod.ts";

// No preposition nor article before the name of the salon; after a time, the
// salon comes after a middle dot (decisions.md, 6.5).
const timezone = "America/Sao_Paulo";
const payload = {
  establishment_name: "Studio Bela Flor",
  services: ["Escova"],
  professionals: "Ana Paula",
  starts_at: "2026-11-27T18:00:00Z",
  local_date: "2026-12-04",
  period_label: "tarde",
};

function render(kind: string, extra: Record<string, unknown> = {}) {
  return templates[kind]({ payload: { ...payload, ...extra }, timezone });
}

Deno.test("the confirmed notice puts the salon after the time", () => {
  const email = render("appointment_confirmed");
  strictEqual(email.subject, "Horário confirmado · Studio Bela Flor");
  strictEqual(
    email.text.split("\n\n")[0],
    "Seu horário está marcado: Escova com Ana Paula, sexta-feira, 27 de novembro, às 15:00 · Studio Bela Flor.",
  );
});

Deno.test("the reminder puts the salon after the time", () => {
  const email = render("appointment_reminder");
  strictEqual(email.subject, "Lembrete: seu horário · Studio Bela Flor");
  strictEqual(
    email.text.split("\n\n")[0],
    "Escova com Ana Paula, sexta-feira, 27 de novembro, às 15:00 · Studio Bela Flor.",
  );
});

Deno.test("the cancellation by the salon opens with its name, with no article", () => {
  const email = render("appointment_cancelled_by_establishment");
  strictEqual(email.subject, "Studio Bela Flor cancelou o seu horário");
  strictEqual(
    email.text.split("\n\n")[0],
    "Studio Bela Flor cancelou o seu horário de sexta-feira, 27 de novembro, às 15:00.",
  );
  strictEqual(
    render("appointment_cancelled_by_establishment", { establishment_name: null }).subject,
    "O salão cancelou o seu horário",
  );
});

Deno.test("the waitlist opening puts the salon after the day", () => {
  const email = render("waitlist_opening");
  strictEqual(email.subject, "Abriu uma vaga · Studio Bela Flor");
  strictEqual(
    email.text.split("\n\n")[0],
    "Abriu uma vaga: sexta-feira, 4 de dezembro, tarde · Studio Bela Flor.",
  );
});
