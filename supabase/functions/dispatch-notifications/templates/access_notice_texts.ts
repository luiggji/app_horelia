// The texts of the seven e-mails of spec 010 (FR-004, FR-011, FR-012,
// FR-026, FR-033), in one place so the version the owner approves replaces
// only this file. DRAFT: the owner has not approved them yet.
//
// The name of the salon opens the sentence or comes after a middle dot, with
// no article nor preposition before it (decisions.md, 6.5). No e-mail carries
// data of a client (FR-051): only the salon, who invited, the role, dates and
// the reason Horélia wrote when returning a registration.

/** The role in plain words, after "convidou você para". */
export const roleWords: Record<string, string> = {
  owner: "cuidar do salão como dona",
  manager: "a gerência e recepção",
  professional: "a equipe como profissional",
};

/** "Convite para o Horélia Negócios" (invitation_sent, audience invitee). */
export const invitationSent = {
  subject: (salon: string) => `Convite para o Horélia Negócios · ${salon}`,
  sentence: (who: string, role: string, salon: string) =>
    `${who} convidou você para ${role} · ${salon}.`,
  /** Who invited when the platform did (the owner invitation, FR-002). */
  platform: "Horélia",
  /** Who invited when the name is missing. */
  someone: "A dona do salão",
  validUntil: (day: string) => `O convite vale até ${day}.`,
  signIn: "Para aceitar, entre no Horélia Negócios com este mesmo e-mail.",
  link: "Abrir o convite",
};

/** To the inbox of Horélia: a salon was sent for review (FR-011). */
export const establishmentSubmitted = {
  subject: (salon: string) => `Enviado para análise · ${salon}`,
  sentence: (salon: string) => `${salon} foi enviado para análise pela dona.`,
};

/** To the owner: approved (FR-012). */
export const establishmentApproved = {
  subject: (salon: string) => `Seu salão está no ar · ${salon}`,
  sentence: (salon: string) => `${salon} foi aprovado pela Horélia e já está no ar.`,
  trial: (day: string) => `O teste grátis de 30 dias vai até ${day}.`,
  listing: "No Horélia Negócios, escolha se o salão aparece na busca da Horélia.",
};

/** To the owner: returned to draft, with the reason Horélia wrote (FR-012). */
export const establishmentReturned = {
  subject: (salon: string) => `Cadastro voltou para ajustes · ${salon}`,
  sentence: (salon: string) => `${salon} voltou para ajustes antes de entrar no ar.`,
  reason: (reason: string) => `O que a Horélia pediu: ${reason}`,
  next: "Ajuste no Horélia Negócios e envie para análise de novo.",
};

/** To the inbox of Horélia: the trial ends in 7 days (FR-033). */
export const trialEnding = {
  subject: (salon: string) => `Teste grátis perto do fim · ${salon}`,
  sentence: (salon: string, day: string) => `${salon}: o teste grátis vai até ${day}.`,
  next: "Sem plano ativado, o salão continua funcionando depois do fim.",
};

/** To the inbox of Horélia: the trial ended with no plan (FR-033). */
export const trialEnded = {
  subject: (salon: string) => `Teste grátis acabou · ${salon}`,
  sentence: (salon: string, day: string) =>
    `${salon}: o teste grátis acabou em ${day}, sem plano ativado.`,
  next:
    "O salão continua funcionando para a equipe e para as clientes até a Horélia ativar o plano.",
};

/** The line with the id of the salon, for the e-mails to the inbox of Horélia. */
export const salonId = (id: string) => `Código do salão: ${id}`;

/** To the person: Horélia reset her second factor (FR-026). */
export const secondFactorReset = {
  subject: "Seu segundo fator foi zerado",
  sentence: "A Horélia zerou o segundo fator da sua conta, a seu pedido.",
  next:
    "Na próxima entrada no Horélia Negócios, crie o segundo fator de novo com o app autenticador.",
  notYou: "Se você não pediu isso, fale com a Horélia na hora.",
};

/** The link to the panel, in the e-mails to the owner and to the person. */
export const openNegocios = "Abrir o Horélia Negócios";
