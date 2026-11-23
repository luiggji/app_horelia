# ADR-0025: Histórico por trigger, imutável para a API, e leitura registrada dos dados privados

- Status: aceito
- Data: 23/11/2026
- Origem: plano da spec 001 (tenancy), decisão R8 e pergunta Q1, aprovados pelo dono em
  23/11/2026

## Contexto

A constitution (princípio VII) pede auditoria de permissões e "registro de acesso" a
documentos. O `CLAUDE.md` (seção 7, regra 9) pede auditoria por trigger em agendamentos,
pagamentos, políticas e permissões. A spec 001 (FR-022 a FR-024) lista o que entra no
histórico, exige que ninguém altere nem apague um registro e que CPF e CNPJ apareçam
mascarados.

A spec só falava do que é **alterado**. A Q1 do plano perguntou se a **leitura** do CPF,
do CNPJ e dos contatos internos de um salão pela equipe Horélia (admin e suporte) também
fica registrada. O dono respondeu que sim.

## Decisão

**Uma tabela, `public.audit_log`**, com: quando, estabelecimento (nulo nas ações da
plataforma), quem (`actor_id`, sem chave estrangeira, para o registro sobreviver à
conta), em que condição agiu (`actor_capacity`: `owner`, `manager`, `professional`,
`platform_admin`, `platform_support`, `self`, `system`), ação
(`establishment.status_changed`, `invitation.accepted`...), tabela e registro, antes,
depois e motivo.

**Gravação por trigger.** Cada tabela auditada tem um trigger que chama uma única função,
`private.write_audit(...)`. O trigger diz quais colunas contam para a ação: só grava
quando uma delas muda, e guarda só essas colunas no antes e no depois. Assim nenhum
caminho de escrita escapa do histórico, nem uma função futura, e cada ação da lista gera
exatamente um registro (SC-003).

**Motivo e condição pela transação.** A função do banco (RPC) que faz a mudança define
`horelia.audit_reason` e `horelia.actor_capacity` com `set_config(..., true)`, que valem
só até o fim da transação. Na edição direta, o trigger descobre a condição pelo vínculo
de quem edita.

**Imutável para os papéis da API.** `anon`, `authenticated` e `service_role` não têm
nenhum `GRANT` de escrita. Triggers `before update`, `before delete` e `before truncate`
recusam também a escrita comum do `postgres`. O dono do banco (`postgres` e
`supabase_admin`) ainda pode desligar os triggers ou apagar a tabela: contra ele, a
proteção não é o banco, e sim a migration revisada, o acesso restrito ao painel e o
backup.

**Máscara.** `document_number` entra no histórico só com o tipo e os dois últimos
caracteres.

**Leitura.** A dona lê os registros do salão dela; o admin lê todos; ninguém mais. O
suporte não lê o histórico.

**Leitura registrada (Q1).** Admin e suporte não têm política de leitura em
`establishments_private`. Eles leem por `public.read_establishment_private(id)`, que
confere o papel (admin, ou suporte com acesso aberto àquele salão), devolve os dados e
grava `establishment_private.read` com a condição de quem leu. A dona lê os próprios
dados direto na tabela, sem registro.

## Alternativas

- **A função grava o histórico:** uma função nova pode esquecer; a edição direta da dona
  ficaria fora.
- **Trigger genérico com a linha inteira:** grava ruído e dado pessoal sem necessidade, e
  uma edição de telefone viraria "mudança de situação".
- **Extensão `pgaudit` ou `supa_audit`:** dependência nova, sem motivo, sem condição de
  quem agiu e sem máscara.
- **Leitura dos dados privados sem registro (Q1, "não"):** duas políticas a mais e nenhuma
  função, mas a dona não saberia quando alguém da Horélia viu o CPF dela.

## Consequências

- Toda tabela nova de permissão, agendamento, pagamento ou política entra no histórico
  com um trigger que chama `private.write_audit`, na mesma migration.
- O histórico cresce sem prazo de exclusão no MVP; a política de retenção entra com a
  revisão de LGPD.
- Leitura de dado sensível (anamnese, documentos) nas specs seguintes segue o mesmo
  padrão: função que confere o papel, devolve e registra.
- O pgTAP prova que cada ação gera um registro do tipo dela, que `update`, `delete` e
  `truncate` falham para os papéis da API e que os triggers recusam a escrita comum do
  `postgres`.
