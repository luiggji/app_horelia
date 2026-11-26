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
    `Horário remarcado: ${services(payload)}, ${when}`,
    [`${services(payload)}${withWho(payload)} passou de ${
      formatWhen(payload.old_starts_at, timezone)
    } para ${when}${late(payload) ? ", fora do prazo" : ""}.`],
    negociosWebUrl ? { label: "Ver na agenda", href: negociosWebUrl } : undefined,
  );
}
