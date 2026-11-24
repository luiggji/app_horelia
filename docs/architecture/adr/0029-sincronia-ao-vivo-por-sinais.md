# ADR-0029: Sincronia ao vivo por sinais do banco

- Status: aceito
- Data: 24/11/2026
- Origem: plano da spec 005 (agenda e agendamento), decisão R13 do `research.md`, aprovado
  pelo dono em 24/11/2026

## Contexto

A spec 005 pede que uma mudança num agendamento apareça no outro lado em até 5 s
(FR-030), que ninguém receba mudança que não poderia ler (FR-034) e que o app nunca guarde
uma ação para mandar depois (FR-031 a FR-033). O recado da cliente pode ter dado de saúde,
e o motivo do cancelamento pelo salão é interno.

O Supabase tem dois jeitos de avisar o app:

- **Postgres Changes**: manda a linha alterada inteira para quem assina a tabela. Não
  esconde coluna.
- **Broadcast**: mensagem livre num tópico. Com canal privado, quem pode ouvir é decidido
  por RLS em `realtime.messages`, e o banco transmite com `realtime.send`.

## Decisão

**Só sinal, sem dado.** Triggers em agendamentos, blocos da agenda, lista de espera e
avisos chamam `realtime.send(payload, evento, tópico, private => true)` depois de cada
mudança. O payload leva o tipo da mudança, os ids e o dia local do salão; nunca nome,
serviço, recado ou motivo. Quem recebe busca de novo pela função de leitura, que aplica as
regras de acesso. Combina com o `watchChanges()` da spec 002, que já é `Stream<void>`.

**Tópicos**, todos privados:

| Tópico | Quem ouve |
|---|---|
| `client:<profile_id>` | a cliente, em todos os aparelhos dela |
| `agenda:<establishment_id>` | dona e gerência do salão |
| `agenda:<establishment_id>:<staff_member_id>` | a profissional ligada àquele registro |

Mudança num bloco de quem atende em dois salões avisa também o tópico do outro salão, só
com o dia e o id da profissional (o "ocupado" do FR-028).

**Quem ouve.** Uma política `select` em `realtime.messages` chama
`private.can_listen_topic(realtime.topic())`, que confere a conta (não excluída: o
`guard_request` da spec 003 não cobre o Realtime), o papel no salão e a profissional
ligada. Ninguém tem política de `insert`: o app não transmite.

**Sem internet e de volta.** O app busca de novo ao abrir a tela, ao voltar para o
primeiro plano e quando o canal reconecta. No app, quem assina é
`HoreliaRealtime.watch(tópico)` do `horelia_data`, que renova o token do canal quando a
sessão renova, emite um sinal ao reconectar e junta sinais seguidos em 300 ms.

**Horários livres não são transmitidos**: são buscados a cada abertura e conferidos de
novo ao confirmar (a agenda decide, regra 17).

**Acesso público desligado.** O dono desliga "Allow public access" nas configurações do
Realtime do projeto, para só os canais privados funcionarem.

**Meta de 5 s** (SC-005): com as duas telas abertas e rede boa, o sinal chega em menos de
1 s e a leitura leva menos de 1 s. Medido no E2E e no roteiro do dono.

## Conferir na implementação

`realtime.send` e as políticas em `realtime.messages` precisam ser provados na pilha local
da CLI 3.2.0 e no projeto da nuvem, na migration dos sinais (M11).

**Plano B**, se o Broadcast do banco não estiver disponível ou não respeitar a política:
uma tabela `public.realtime_signals` (tópico e hora, sem dado), na publicação
`supabase_realtime`, com RLS pelo tópico (a mesma `private.can_listen_topic`), e Postgres
Changes nela. Uma tarefa do `pg_cron` de hora em hora apaga as linhas antigas. O app não
muda: `HoreliaRealtime.watch` continua devolvendo `Stream<void>`.

## Alternativas

- **Postgres Changes direto em `appointments`:** mandaria o recado e o motivo a quem lê a
  linha, e a regra de quem vê cada coluna ficaria fora das funções de leitura.
- **Consulta periódica a cada 5 s:** gasto de API sem necessidade e bateria no celular.
- **Tabela de sinais com Postgres Changes:** funciona, mas é uma tabela a mais e uma
  limpeza; fica como plano B.

## Consequências

- Uma busca a mais por mudança, barata no volume do beta.
- Toda tabela nova que muda a agenda manda o sinal no trigger dela, na mesma migration.
- O Realtime não passa pelo `guard_request` da spec 003; por isso a política confere a
  conta excluída.
- Nenhum pacote novo: o `supabase_flutter` já assina canais privados.
- O pgTAP prova que cada mudança manda o sinal certo e que a política recusa quem não
  pode ouvir o tópico.
