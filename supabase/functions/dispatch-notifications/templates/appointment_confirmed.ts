import {
  compose,
  formatWhen,
  place,
  type RenderedEmail,
  services,
  type TemplateInput,
  withWho,
} from "./common.ts";

export function render({ payload, timezone }: TemplateInput): RenderedEmail {
  return compose(`Horário confirmado no ${place(payload)}`, [
    `Seu horário está marcado: ${services(payload)}${withWho(payload)} no ${place(payload)}, ${
      formatWhen(payload.starts_at, timezone)
    }.`,
    "Para ver os detalhes, remarcar ou cancelar, abra o app Horélia.",
  ]);
}
