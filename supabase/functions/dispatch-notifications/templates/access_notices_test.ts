// deno test of the seven e-mails of spec 010 (T051). Fictional data only.
import { ok, strictEqual } from "node:assert/strict";
import { negociosLink } from "./access_notices.ts";
import { requiresLink, templates } from "./mod.ts";

const timezone = "America/Sao_Paulo";
const WEB = "https://negocios.horelia.test";
const INVITATION = "0b8f9c1e-2d3a-4b5c-8d6e-7f8091a2b3c4";
const SALON_ID = "5e6f7a8b-9c0d-4e1f-a2b3-c4d5e6f7a8b9";
// Neutral decoys: what must never reach these e-mails.
const CLIENT_DECOY = "CLIENTE_ISCA_4d1e";
const EMAIL_DECOY = "convidada.ficticia@example.com";
const REASON_DECOY = "MOTIVO_ISCA_2b9c";

const payloads: Record<string, Record<string, unknown>> = {
  invitation_sent: {
    invitation_id: INVITATION,
    establishment_name: "Studio Bela Flor",
    invited_by_name: "Marta Souza",
    issued_by_platform: false,
    role: "manager",
    // 23:30 in São Paulo on the 9th is already the 10th in UTC.
    expires_at: "2026-12-10T02:30:00Z",
  },
  establishment_submitted: { establishment_name: "Studio Bela Flor", establishment_id: SALON_ID },
  establishment_approved: { establishment_name: "Studio Bela Flor", trial_ends_on: "2027-01-08" },
  establishment_returned: {
    establishment_name: "Studio Bela Flor",
    return_reason: "Falta a foto da fachada.",
  },
  trial_ending: {
    establishment_name: "Studio Bela Flor",
    establishment_id: SALON_ID,
    trial_ends_on: "2027-01-08",
  },
  trial_ended: {
    establishment_name: "Studio Bela Flor",
    establishment_id: SALON_ID,
    trial_ends_on: "2027-01-08",
  },
  second_factor_reset: {},
};

function render(kind: string, extra: Record<string, unknown> = {}, negociosWebUrl?: string) {
  return templates[kind]({ payload: { ...payloads[kind], ...extra }, timezone, negociosWebUrl });
}

function all(email: { subject: string; text: string; html: string }): string {
  return `${email.subject}\n${email.text}\n${email.html}`;
}

Deno.test("the invitation names the salon, who invited, the role and the day in the salon's zone", () => {
  const email = render("invitation_sent", {}, WEB);
  strictEqual(email.subject, "Convite para o Horélia Negócios · Studio Bela Flor");
  const lines = email.text.split("\n\n");
  strictEqual(lines[0], "Marta Souza convidou você para a gerência e recepção · Studio Bela Flor.");
  strictEqual(lines[1], "O convite vale até quarta-feira, 9 de dezembro.");
  strictEqual(lines[2], "Para aceitar, entre no Horélia Negócios com este mesmo e-mail.");
  strictEqual(lines[3], `Abrir o convite: ${WEB}/#/invite/${INVITATION}`);
  ok(email.html.includes(`href="${WEB}/#/invite/${INVITATION}"`));
});

Deno.test("each role is in plain words; the owner invitation comes from Horélia", () => {
  const first = (extra: Record<string, unknown>) =>
    render("invitation_sent", extra, WEB).text.split("\n\n")[0];
  strictEqual(
    first({ role: "professional" }),
    "Marta Souza convidou você para a equipe como profissional · Studio Bela Flor.",
  );
  strictEqual(
    first({ role: "owner", issued_by_platform: true, invited_by_name: null }),
    "Horélia convidou você para cuidar do salão como dona · Studio Bela Flor.",
  );
  strictEqual(
    first({ invited_by_name: null }),
    "A dona do salão convidou você para a gerência e recepção · Studio Bela Flor.",
  );
});

Deno.test("the invitation is not sent without the address of the panel or a valid id", () => {
  const input = (extra: Record<string, unknown>, url?: string) => ({
    payload: { ...payloads.invitation_sent, ...extra },
    timezone,
    negociosWebUrl: url,
  });
  strictEqual(requiresLink.invitation_sent(input({}, WEB)), true);
  strictEqual(requiresLink.invitation_sent(input({})), false);
  strictEqual(requiresLink.invitation_sent(input({}, "http://negocios.horelia.test")), false);
  strictEqual(requiresLink.invitation_sent(input({ invitation_id: "../x" }, WEB)), false);
  strictEqual(requiresLink.invitation_sent(input({ invitation_id: 7 }, WEB)), false);
});

Deno.test("the link to the panel keeps a path and drops the trailing slash", () => {
  strictEqual(negociosLink("https://h.test/app/", "/invite/x"), "https://h.test/app/#/invite/x");
  strictEqual(negociosLink("https://h.test"), "https://h.test/");
  strictEqual(negociosLink("javascript:alert(1)"), undefined);
  strictEqual(negociosLink("not a url"), undefined);
  strictEqual(negociosLink(undefined), undefined);
});

Deno.test("the review e-mails: submitted to Horélia, approved and returned to the owner", () => {
  const submitted = render("establishment_submitted");
  strictEqual(submitted.subject, "Enviado para análise · Studio Bela Flor");
  strictEqual(
    submitted.text.split("\n\n").slice(0, 2).join("|"),
    `Studio Bela Flor foi enviado para análise pela dona.|Código do salão: ${SALON_ID}`,
  );

  const approved = render("establishment_approved", {}, WEB);
  strictEqual(approved.subject, "Seu salão está no ar · Studio Bela Flor");
  const lines = approved.text.split("\n\n");
  strictEqual(lines[0], "Studio Bela Flor foi aprovado pela Horélia e já está no ar.");
  strictEqual(lines[1], "O teste grátis de 30 dias vai até sexta-feira, 8 de janeiro.");
  ok(approved.text.includes(`Abrir o Horélia Negócios: ${WEB}/`));
  ok(!render("establishment_approved", { trial_ends_on: null }).text.includes("teste"));

  const returned = render("establishment_returned", { reason: REASON_DECOY }, WEB);
  strictEqual(returned.subject, "Cadastro voltou para ajustes · Studio Bela Flor");
  strictEqual(
    returned.text.split("\n\n")[1],
    "O que a Horélia pediu: Falta a foto da fachada.",
  );
  ok(!all(returned).includes(REASON_DECOY), "only return_reason goes, never reason");
  ok(
    !render("establishment_returned", { return_reason: " " }).text.includes("pediu"),
    "an empty reason leaves the line out",
  );
});

Deno.test("the trial e-mails to Horélia carry the end day and the id of the salon", () => {
  const ending = render("trial_ending");
  strictEqual(ending.subject, "Teste grátis perto do fim · Studio Bela Flor");
  strictEqual(
    ending.text.split("\n\n")[0],
    "Studio Bela Flor: o teste grátis vai até sexta-feira, 8 de janeiro.",
  );
  ok(ending.text.includes(`Código do salão: ${SALON_ID}`));
  const ended = render("trial_ended");
  strictEqual(ended.subject, "Teste grátis acabou · Studio Bela Flor");
  strictEqual(
    ended.text.split("\n\n")[0],
    "Studio Bela Flor: o teste grátis acabou em sexta-feira, 8 de janeiro, sem plano ativado.",
  );
  ok(!render("trial_ended", { establishment_id: "x; drop" }).text.includes("Código"));
});

Deno.test("the second factor reset says who did it and what to do, with no data", () => {
  const email = render("second_factor_reset", {}, WEB);
  strictEqual(email.subject, "Seu segundo fator foi zerado");
  strictEqual(
    email.text.split("\n\n")[0],
    "A Horélia zerou o segundo fator da sua conta, a seu pedido.",
  );
  ok(email.text.includes("Se você não pediu isso, fale com a Horélia na hora."));
});

Deno.test("no e-mail of spec 010 carries a client, an address or markup of the salon", () => {
  const hostile = `<b>"Bela"</b> & Cia`;
  for (const kind of Object.keys(payloads)) {
    const email = render(kind, {
      client_name: CLIENT_DECOY,
      email: EMAIL_DECOY,
      to: EMAIL_DECOY,
      establishment_name: hostile,
      invited_by_name: hostile,
    }, WEB);
    const text = all(email);
    ok(!text.includes(CLIENT_DECOY), `${kind} must not carry a client`);
    ok(!text.includes(EMAIL_DECOY), `${kind} must not carry an e-mail address`);
    ok(!email.html.includes("<b>"), `${kind} must escape markup`);
    ok(email.subject.length > 0, `${kind} has a subject`);
  }
});
