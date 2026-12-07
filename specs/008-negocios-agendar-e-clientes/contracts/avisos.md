# Contrato: avisos da spec 008

Reusa a fila de avisos da spec 005 (ADR-0030) e o push da spec 006 (ADR-0033), sem regra nova
de entrega. Muda só **quem recebe o quê** quando quem age é o salão, e entram três tipos.

## Quem recebe o quê

| Acontecimento | Cliente com conta | Cliente sem conta | Salão (lista e e-mail) |
|---|---|---|---|
| a cliente marca pelo app | "Horário confirmado" (005) | n/a | "Novo horário marcado" (005) |
| **o salão marca** (origem `establishment`) | **"Horário marcado pelo salão"** + lembrete | nada | **nada** (FR-029; a spec 010 conta com isso para o aviso no navegador) |
| a cliente remarca | nada novo (005) | n/a | "Horário remarcado" (005) |
| **o salão remarca** (`horelia.salon_action = 'reschedule'`) | **"Seu horário mudou"** + lembrete refeito | nada | **nada** |
| a cliente cancela | nada (005) | n/a | "Horário cancelado pela cliente" (005) |
| o salão cancela, inclusive o que ele marcou | "Horário cancelado pelo salão" (005) | nada | nada (005) |
| a dona apaga os dados da ficha sem conta | n/a | nada | nada |
| concluído ou faltou | "Como foi?" (007), só com conta | nada | nada |
| **o salão pede a junção** | **"Juntar o seu histórico"** | n/a | nada; a ficha mostra "aguardando a cliente" |
| a cliente aceita ou recusa | nada | n/a | nada; a ficha mostra o estado |
| a conta é excluída | n/a | n/a | "Horário cancelado pela cliente" para cada futuro (005) |

A pessoa que fez a ação nunca é avisada dela: a equipe que marca, remarca ou cancela vê na
agenda ao vivo; a cliente que aceita a junção vê no app.

## Tipos novos

| Tipo | Lista | E-mail | Push (Android) | Grupo da CLI-62 | Silêncio 21h às 8h |
|---|---|---|---|---|---|
| `appointment_booked_by_establishment` | sim | com `email` ligado | com `push` ligado | Confirmações e lembretes | sai na hora se for do mesmo dia local do horário; senão, às 8h |
| `appointment_rescheduled_by_establishment` | sim | idem | idem | idem | idem (dia do horário novo) |
| `client_merge_request` | sim | idem | idem | idem | às 8h quando pedido no silêncio |

O `payload` de cada aviso grava: nos dois de horário, `appointment_id` e, na remarcação,
`old_starts_at` (o início de antes), além das chaves de sempre (`establishment_name`,
`services`, `professionals`, `starts_at`); no pedido, `establishment_name`,
`merge_request_id`, `completed_count`, `upcoming_count` e `expires_at`.

`private.push_kinds()` (recriada na M7) passa a incluir os três. `private.push_data`
(recriada) manda: nos dois primeiros, `appointment_id`, `starts_at` e `expires_at` (o início),
como o "cancelado pelo salão"; no pedido, `merge_request_id` e `expires_at` (o fim do prazo de 7
dias). Chave de deduplicação: `booked_by_establishment:<appointment_id>`,
`rescheduled_by_establishment:<appointment_id>:<epoch do pedido>`, `merge_request:<id>`.

## Textos (pt-BR, hora no fuso do salão; rascunho para o dono aprovar)

| Tipo | Título | Texto |
|---|---|---|
| `appointment_booked_by_establishment` | Horário marcado pelo salão | Studio Bela Flor marcou um horário para você: Manicure com Juliana, quinta-feira, 3 de dezembro, às 14:00. |
| `appointment_rescheduled_by_establishment` | Seu horário mudou | Studio Bela Flor mudou o seu horário para sexta-feira, 4 de dezembro, às 10:00 com Marta. Antes era quinta-feira, 3 de dezembro, às 14:00. |
| `client_merge_request` | Juntar o seu histórico | Studio Bela Flor quer juntar o seu histórico de lá à sua conta: 6 atendimentos e 1 horário marcado. Você decide até 9 de dezembro. |

As frases abrem pelo nome do salão, sem artigo (decisão do dono de 01/12/2026, a mesma dos
avisos da 005 e da 007). No pedido, os números vão no singular ou no plural ("1 atendimento",
"2 atendimentos"); um número zero sai da frase, e sem os dois a frase termina em "à sua
conta".

Nenhum texto leva o recado interno, a observação, o motivo do salão, quem da equipe agiu ou
dado de outra cliente (FR-026). Os moldes de e-mail (`dispatch-notifications/templates/`)
seguem os da 005, com o botão "Ver no app" (os dois primeiros) e "Responder no app" (o pedido),
e o link discreto de WhatsApp do salão.

## Lembrete e pedido de presença

O lembrete do que o salão marca usa a antecedência padrão da conta (CLI-62), e o pedido de
presença abre como em qualquer horário (005, Q3). Marcado com menos de 30 minutos de
antecedência, não há lembrete (005, Q8). Na remarcação pelo salão, a função chama
`schedule_reminder` sempre, também quando só a profissional muda, para o lembrete levar o nome
novo.

## Se a spec 006 ainda não estiver no ar

Os três tipos saem na lista do app e por e-mail; o push entra quando o canal for ligado, sem
mudança nesta spec.
