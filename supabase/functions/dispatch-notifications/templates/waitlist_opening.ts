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
  return compose(`Abriu uma vaga no ${place(payload)}`, [
    `Abriu uma vaga no ${place(payload)}, ${formatDay(payload.local_date)}${
      period ? `, ${period}` : ""
    }.`,
    'Quem confirmar primeiro fica com ela. Abra o app Horélia e toque em "Quero a vaga".',
  ]);
}
