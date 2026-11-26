import {
  compose,
  formatWhen,
  late,
  type RenderedEmail,
  services,
  type TemplateInput,
  withWho,
} from "./common.ts";

export function render({ payload, timezone, negociosWebUrl }: TemplateInput): RenderedEmail {
  const when = formatWhen(payload.starts_at, timezone);
  return compose(
    `Horário cancelado: ${services(payload)}, ${when}`,
    [
      `A cliente cancelou ${services(payload)}${withWho(payload)}, ${when}${
        late(payload) ? ", fora do prazo" : ""
      }.`,
      "O horário já voltou para a agenda.",
    ],
    negociosWebUrl ? { label: "Ver na agenda", href: negociosWebUrl } : undefined,
  );
}
