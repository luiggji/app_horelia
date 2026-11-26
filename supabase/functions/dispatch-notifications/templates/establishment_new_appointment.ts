import {
  compose,
  formatWhen,
  type RenderedEmail,
  services,
  type TemplateInput,
  withWho,
} from "./common.ts";

// To the salon: service, day, time and who serves; never the name of the
// client (P9): she is on the agenda.
export function render({ payload, timezone, negociosWebUrl }: TemplateInput): RenderedEmail {
  const when = formatWhen(payload.starts_at, timezone);
  return compose(
    `Novo horário: ${services(payload)}, ${when}`,
    [`Um horário novo foi marcado pelo app: ${services(payload)}${withWho(payload)}, ${when}.`],
    negociosWebUrl ? { label: "Ver na agenda", href: negociosWebUrl } : undefined,
  );
}
