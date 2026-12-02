import {
  compose,
  formatDay,
  place,
  type RenderedEmail,
  str,
  type TemplateInput,
} from "./common.ts";

export function render({ payload }: TemplateInput): RenderedEmail {
  const period = str(payload.period_label);
  return compose(`Abriu uma vaga · ${place(payload)}`, [
    `Abriu uma vaga: ${formatDay(payload.local_date)}${period ? `, ${period}` : ""} · ${
      place(payload)
    }.`,
    'Quem confirmar primeiro fica com ela. Abra o app Horélia e toque em "Quero a vaga".',
  ]);
}
