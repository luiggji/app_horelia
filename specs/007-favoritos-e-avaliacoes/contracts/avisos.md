# Contrato: os avisos "Como foi?" e "O salão respondeu"

Os dois avisos entram na fila de avisos da spec 005 (ADR-0030) e no canal de push da spec 006.
Nenhuma regra nova de quando a fila entrega: o horário de silêncio (21h às 8h no fuso do
salão), a entrega pela tarefa de cada minuto e a limpeza de 90 dias seguem iguais.

## Os tipos

| Tipo | Para quem | Lista do app (CLI-51) | E-mail | Push (Android) | Chave da CLI-62 |
|---|---|---|---|---|---|
| `review_invitation` | a cliente do atendimento | sempre | se o canal estiver ligado, `email_enabled` e `review_invitation` | se o canal estiver ligado, `push_enabled` e `review_invitation` | "Como foi o atendimento" (nova, ligada por padrão) |
| `review_replied` | a autora da avaliação | sempre | nunca | nunca | nenhuma (resposta 6: só na lista) |

`review_replied` entra em `private.in_app_only_kinds()` (função nova), que
`deliver_notification` lê antes de criar qualquer envio de fora. `review_invitation` entra em
`private.push_kinds()` da spec 006.

## Quando nasce cada um

### `review_invitation` (FR-036)

`private.schedule_review_invitation(p_appointment_id, p_now)`, chamada pelo gatilho
`appointments_schedule_review_invitation` (migration 7) sempre que o atendimento passa a `completed` (o salão marca, o
fechamento automático da spec 005 conclui, ou o salão volta de "faltou" para "concluído"):

| Passo | Regra |
|---|---|
| 1 | já tem avaliação, conta excluída ou prazo para avaliar vencido: não nasce |
| 2 | `deliver_at = private.quiet_hours_adjust(greatest(ends_at + interval '2 hours', p_now), …)` (spec 005) |
| 3 | `deliver_at` depois do fim do prazo: não nasce |
| 4 | `private.notify('review_invitation', …, dedupe_key = 'review_invitation:<appointment_id>')`: um por atendimento, mesmo que o atendimento vá e volte de "faltou". O `notify` da spec 005 reativa um convite `cancelled` com a mesma chave (novo `deliver_at`) e não toca num já entregue |

Decidido pelo dono na resposta P2 ao plano (01/12/2026): o convite só nasce quando o
atendimento fica concluído. Se o salão não marca "concluído", o fechamento automático acontece
no fim do dia seguinte (spec 005, Q4) e o convite sai nessa hora (ajustado ao silêncio), não
duas horas depois do fim. O convite nunca leva a uma tela que não deixa avaliar.

O convite agendado é **cancelado** (`status = 'cancelled'`) quando: ela envia a avaliação
(`submit_review`), o salão corrige para "faltou", ou a conta é excluída (a spec 005 já apaga os
avisos dela).

### `review_replied` (FR-032)

`save_review_reply`, na primeira publicação da resposta, quando a avaliação tem autora com
conta: `private.notify('review_replied', …, deliver_at = now(), dedupe_key =
'review_replied:<review_id>')`. Entrega na hora (só na lista, sem silêncio a respeitar). Editar,
apagar e publicar de novo não gera outro aviso.

## O que a entrega confere

`private.deliver_notification` (recriada a partir da versão da spec 006):

| Tipo | Antes de entregar | Se não vale mais |
|---|---|---|
| `review_invitation` | atendimento ainda `completed`, sem avaliação, dentro do prazo, conta ativa | aviso `cancelled` (não entra na lista) |
| `review_replied` | a avaliação ainda existe e tem resposta | aviso `cancelled` |

`public.claim_notification_deliveries` (recriada) ganha, no push e no e-mail do convite, a
mesma conferência na hora de mandar: já avaliado, falta ou fora do prazo vira `skipped` com
`stale`; o resto da tabela de conferências da spec 006 vale igual.

## Textos

Gravados no aviso em pt-BR por `private.notification_text` (como na spec 005). A frase é
neutra quanto ao gênero do serviço e começa pelo nome do salão, sem preposição antes dele
(dono, 01/12/2026). A palavra do serviço vem do único serviço do atendimento, em minúsculas;
com mais de um, ou nenhum, "o seu atendimento". Sem o nome do salão, "o salão".

| Tipo | Título | Texto (lista e e-mail) |
|---|---|---|
| `review_invitation` (um serviço) | "Como foi?" | "Studio Bela Flor: como foi o seu atendimento de manicure em gel? Conte em poucos toques." |
| `review_invitation` (vários serviços ou nenhum) | "Como foi?" | "Studio Bela Flor: como foi o seu atendimento? Conte em poucos toques." |
| `review_replied` | "Resposta do salão" | "Studio Bela Flor respondeu à sua avaliação." |

No push (spec 006, Q7: hora e salão, sem o nome do serviço), o celular monta pelo ARB a mesma
frase neutra, sem o serviço: "Studio Bela Flor: como foi o seu atendimento?".

O e-mail do convite tem um molde em
`supabase/functions/dispatch-notifications/templates/review_invitation.ts`, no padrão dos
outros: título "Como foi?", a frase da tabela acima e "Você pode avaliar até <dia>.", em que
`<dia>` é o último dia em que ainda dá para avaliar, no fuso do salão (`review_deadline` é o
começo do primeiro dia fora do prazo, então o molde mostra o dia anterior a ele). O botão
"Avaliar", que abre `<CLIENTE_APP_URL>/appointments/<id>/review` (a rota da CLI-44 que já
existe), só aparece quando o segredo opcional `CLIENTE_APP_URL` está definido com um endereço
`https`; sem ele, o e-mail diz onde achar: 'Abra o app Horélia e toque em "Avaliar" em
Agendamentos, Anteriores.' O e-mail nunca leva profissional, recado nem dado de outra pessoa.

## Fotos das avaliações que saem do Storage

As fotos ficam só no bucket privado `review-media` (não existe bucket `review-held`: foto
tirada do ar continua no lugar e a política de leitura a fecha). A Edge Function
`account-cleanup` apaga da fila (`claim_review_media_purges` → API do Storage com a
`service_role` → `finish_review_media_purge`) só arquivos desse bucket; uma linha que cite
outro bucket ou um caminho que sobe de pasta termina como `invalid_item`, sem chamar o
Storage. Detalhes em [rpc-salao-e-admin.md](rpc-salao-e-admin.md).

## Dados do aviso

`payload` (sem recado, profissional ou dado de outra pessoa, como na spec 005):

| Tipo | Campos |
|---|---|
| `review_invitation` | `appointment_id`, `establishment_id`, `establishment_name`, `services`, `review_deadline` |
| `review_replied` | `review_id`, `appointment_id`, `establishment_id`, `establishment_slug`, `establishment_name` |

Dados curtos do push (`private.push_data`, spec 006), só para `review_invitation`:
`notification_id`, `kind`, `establishment_name`, `timezone`, `appointment_id` e
`expires_at = review_deadline`. Depois do prazo, a notificação some da bandeja pela regra
`expires_at` da spec 006.

## Para onde o toque leva

| Tipo | Rota (tipada) | Sem conta logada |
|---|---|---|
| `review_invitation` | `ReviewRoute(id: appointmentId)` (`/appointments/:id/review`) → CLI-44 | convite para entrar e volta (regra 16) |
| `review_replied` | `PlaceRoute(slug: establishmentSlug, tab: PlaceTab.reviews)` (`/places/:slug?tab=reviews`) → aba Avaliações | abre normal (a aba é pública) |

## Se a spec 006 ainda não estiver no ar

A 007 é escrita sobre as funções recriadas pela 006 (migrations `20261201120100` a
`20261201120300`), então as migrations da 006 entram na `main` antes das da 007. O canal de
push pode continuar **desligado** (spec 006, R15): então o convite sai na lista do app e por
e-mail (com o canal de e-mail ligado), e a chave da CLI-62 desliga só o e-mail. Quando o dono
ligar o push, o convite passa a tocar no celular sem mudança nesta spec.

Se a 006 ainda não estiver na `main` quando a 007 estiver pronta, a migration 7 é reescrita
sobre as funções da spec 005 (sem push, sem as colunas de canal), e a ampliação para o push
vira uma tarefa da 006. O orquestrador escolhe na hora de integrar.
