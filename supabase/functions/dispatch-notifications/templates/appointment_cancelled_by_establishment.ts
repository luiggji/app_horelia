import {
  compose,
  formatWhen,
  place,
  type RenderedEmail,
  str,
  type TemplateInput,
} from "./common.ts";

// Neutral: never the internal reason of the salon. The WhatsApp of the salon
// is a discreet link, never the main action.
export function render({ payload, timezone }: TemplateInput): RenderedEmail {
  const whatsapp = str(payload.establishment_whatsapp);
  // The name opens the sentence, with no article (decisions.md, 6.5); the
  // fallback "o salão" gets a capital letter there.
  const name = place(payload);
  const who = name.charAt(0).toUpperCase() + name.slice(1);
  return compose(
    `${who} cancelou o seu horário`,
    [
      `${who} cancelou o seu horário de ${formatWhen(payload.starts_at, timezone)}.`,
      "Que tal escolher outro horário? É só agendar de novo pelo app Horélia.",
    ],
    whatsapp
      ? {
        label: "Falar com o salão no WhatsApp",
        href: `https://wa.me/${whatsapp.replace(/\D/g, "")}`,
      }
      : undefined,
  );
}
