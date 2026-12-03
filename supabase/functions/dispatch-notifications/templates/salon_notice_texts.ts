// The texts of the three notices of spec 008 (contracts/avisos.md, "Textos"),
// in one place so the version the owner approves (T006) replaces only this
// file. DRAFT: the owner has not approved them yet. The same sentences are
// written by private.notification_text in the database (T036) and by the
// ARB of the client app (T096); the three must stay equal.
//
// The name of the salon opens the sentence with no article, as in every
// notice since 01/12/2026 (decisions.md, 6.5): the draft in avisos.md says
// "O Studio Bela Flor", which the owner decides on T006.
//
// Each function gets only what may go in a notice: never the internal note
// of the team, the private note on the client, the reason of the salon, who
// of the team acted nor data of another client (FR-026).

/** "Horário marcado pelo salão" (appointment_booked_by_establishment). */
export const bookedByEstablishment = {
  subject: (_salon: string) => "Horário marcado pelo salão",
  sentence: (salon: string, what: string, when: string) =>
    `${salon} marcou um horário para você: ${what}, ${when}.`,
};

/** "Seu horário mudou" (appointment_rescheduled_by_establishment). */
export const rescheduledByEstablishment = {
  subject: (_salon: string) => "Seu horário mudou",
  sentence: (salon: string, when: string, who: string | undefined, before: string) =>
    `${salon} mudou o seu horário para ${when}${who ? `, com ${who}` : ""}.` +
    (before ? ` Antes era ${before}.` : ""),
};

/** "Juntar o seu histórico" (client_merge_request). */
export const clientMergeRequest = {
  subject: (_salon: string) => "Juntar o seu histórico",
  sentence: (salon: string, counts: string) =>
    `${salon} quer juntar o seu histórico de lá à sua conta${counts ? `: ${counts}` : ""}.`,
  deadline: (day: string) => `Você decide até ${day}.`,
  /** "6 atendimentos", "1 atendimento". */
  visits: (n: number) => `${n} ${n === 1 ? "atendimento" : "atendimentos"}`,
  /** "1 horário marcado", "2 horários marcados". */
  upcoming: (n: number) => `${n} ${n === 1 ? "horário marcado" : "horários marcados"}`,
};

/** The links: "Ver no app" for an appointment, "Responder no app" for the request. */
export const linkLabels = {
  appointment: "Ver no app",
  mergeRequest: "Responder no app",
};

/** Without the address of the client app, where to find it in the app. */
export const withoutLink = {
  appointment: "Para ver os detalhes, abra o app Horélia em Agendamentos.",
  mergeRequest: "Para responder, abra o app Horélia e toque no aviso, em Notificações.",
};
