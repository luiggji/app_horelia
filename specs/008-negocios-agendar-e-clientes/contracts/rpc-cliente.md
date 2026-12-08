# Contrato: o que muda para o app da cliente (spec 008)

Regras comuns da spec 005 ([rpc-cliente.md da 005](../../005-agenda-e-agendamento/contracts/rpc-cliente.md#regras-comuns)):
conta logada, `account_deleted` para a conta excluída, `not_found` para o que não é dela.

## Cartão e detalhe do agendamento

`list_my_appointments` e `get_my_appointment` não mudam de assinatura. Cada agendamento
(`private.appointment_json`, recriada na M3) ganha:

| Chave | Tipo | Uso |
|---|---|---|
| `booked_by_establishment` | `boolean` | etiqueta "Marcado pelo salão" em Próximos, Anteriores e no detalhe (CLI-40, CLI-41) |

Nada mais do salão vai para a cliente: nem o recado interno, nem quem marcou, nem a marca de
encaixe, nem a observação da ficha (FR-026; 005, FR-049). O agendamento marcado pelo salão se
comporta como qualquer outro: cancelar, remarcar, confirmar presença e trocar o lembrete pelas
regras públicas, com o prazo de cancelamento gravado nele (resposta P2).

## Pedido de junção (CLI-47)

### `get_merge_request(p_request_id uuid) returns jsonb`

- **Quem**: a conta do pedido; de outra conta, `not_found`.
- **Retorno**:
  ```json
  { "id", "state": "pending | expired | accepted | declined | cancelled",
    "establishment": { "id", "name", "logo_path", "district", "city",
                       "address_line", "initials", "accent_color" },
    "completed_count": 6, "upcoming_count": 1,
    "expires_at": "2026-12-09T15:00:00Z", "answered_at": null,
    "timezone": "America/Sao_Paulo" }
  ```
  `answered_at` é quando ela aceitou ou recusou (nulo enquanto aberto); `logo_path`, `district`
  (bairro) e `city` servem ao topo da CLI-47. `address_line` (rua e número, como no perfil do
  lugar; nula quando o salão atende em domicílio, e então a tela mostra bairro e cidade),
  `initials` e `accent_color` (o anel do logo, DS-02) entraram na migration `20261205122000`
  (F97, 08/12/2026).
  Os números são calculados na hora, sem detalhe de nenhum atendimento até o aceite (FR-024).

### `answer_merge_request(p_request_id uuid, p_accept boolean) returns jsonb`

- **Quem**: a conta do pedido.
- **Faz**: só com `pending` dentro do prazo e o celular da conta ainda igual ao da ficha sem
  conta. Aceito: a junção de [R13](../research.md#r13-junção-pedido-aceite-e-o-que-muda-de-lugar);
  recusado: `declined`. A mesma resposta de novo devolve o mesmo estado, sem gravar.
- **Retorno**: `{ "state": "accepted", "moved_appointments": 7 }`. A mesma resposta de novo
  devolve o mesmo estado com `"moved_appointments": 0`.
- **Recusas** (`P0001`): `merge_request_expired`, `merge_request_answered` (`detail` com o
  estado), `merge_not_suggested` (o celular mudou), `account_deleted`.

## Avisos novos na lista do app

`list_my_notifications` (005) devolve os três tipos novos com `title`, `body`, `kind` e os ids:
`appointment_id` em `appointment_booked_by_establishment` e
`appointment_rescheduled_by_establishment`; `merge_request_id` no `payload` de
`client_merge_request`. Textos em [avisos.md](avisos.md).

## Preferências (CLI-62)

Nenhuma chave nova: os três tipos entram em "Confirmações e lembretes", que não desliga
(006, FR-030). Os canais seguem `push` e `email` da conta.

## Exclusão da conta e cópia dos dados

### Resumo da exclusão (`get_account_deletion_summary`)

Sem mudança de formato: `upcoming_appointments` já conta os horários que o salão marcou para
ela.

### Cópia dos dados

`private.account_data_export` (recriada na M9) ganha, no fim:

```json
{ "salon_records": [
    { "establishment": "Studio Bela Flor", "name": "Lívia Santos",
      "whatsapp_e164": "+5543999990000", "since": "2026-11-26T12:00:00Z",
      "note": "chega sempre atrasada, marcar com folga",
      "note_updated_at": "2026-12-02T14:00:00Z" } ] }
```

e cada item de `agenda.appointments` ganha `"source": "app | establishment"`. O recado
interno da equipe não entra (registro do salão). Fichas sem conta não entram na cópia de
ninguém.
