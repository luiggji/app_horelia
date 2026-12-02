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
  return compose(`Horário confirmado · ${place(payload)}`, [
    `Seu horário está marcado: ${services(payload)}${withWho(payload)}, ${
      formatWhen(payload.starts_at, timezone)
    } · ${place(payload)}.`,
    "Para ver os detalhes, remarcar ou cancelar, abra o app Horélia.",
  ]);
}
