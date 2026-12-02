import {
  compose,
  formatWhen,
  place,
  type RenderedEmail,
  services,
  str,
  type TemplateInput,
  withWho,
} from "./common.ts";

export function render({ payload, timezone }: TemplateInput): RenderedEmail {
  const address = str(payload.address_line);
  return compose(`Lembrete: seu horário · ${place(payload)}`, [
    `${services(payload)}${withWho(payload)}, ${formatWhen(payload.starts_at, timezone)} · ${
      place(payload)
    }.`,
    address ? `Endereço: ${address}.` : "",
    payload.ask_attendance === true ? "Você vem? Confirme sua presença no app Horélia." : "Até lá!",
  ]);
}
