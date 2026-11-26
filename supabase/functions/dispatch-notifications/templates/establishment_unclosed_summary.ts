import { compose, type RenderedEmail, str, type TemplateInput } from "./common.ts";

export function render({ payload, negociosWebUrl }: TemplateInput): RenderedEmail {
  const count = typeof payload.count === "number" ? payload.count : Number(payload.count ?? 0);
  return compose(
    "Horários sem fechar na agenda",
    [
      `${count} horário(s) de ${
        str(payload.days_label) ?? "hoje"
      } ficaram sem "concluído" ou "faltou".`,
      `Se ninguém fechar, eles serão concluídos sozinhos à meia-noite de ${
        str(payload.auto_close_label) ?? "amanhã"
      }.`,
    ],
    negociosWebUrl ? { label: "Fechar na agenda", href: negociosWebUrl } : undefined,
  );
}
