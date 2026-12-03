# Contrato: o que o app enxerga pela API

Resumo, por tipo de pessoa, do que a Data API do Supabase entrega depois desta spec.
O app usa só a chave pública. Tudo aqui é garantido pelo banco
([policies.md](policies.md)) e pelas funções ([rpc.md](rpc.md)); o app não filtra nada
"por segurança".

## Quem vê o quê

| Pessoa | Lê | Escreve |
|---|---|---|
| **Visitante** (sem conta) | os aprovados e listados (`list_public_establishments`); um salão aprovado pelo endereço na web (`get_public_establishment`); nos dois, só as colunas públicas, e no atendimento em domicílio só bairro, cidade e um ponto aproximado (Q2) | nada |
| **Cliente** (com conta, sem vínculo) | o mesmo do visitante; o próprio perfil; convites endereçados ao e-mail dela | nome e celular do próprio perfil; criar um estabelecimento; aceitar convite |
| **Profissional** | o mesmo da cliente; o salão dela em qualquer situação; o próprio vínculo | o mesmo da cliente; sair do salão (Q4) |
| **Gerência e recepção** | igual à profissional, nesta spec (Q5) | igual à profissional |
| **Dona** | o salão dela e os dados privados dele; todos os vínculos, convites, acessos do suporte e o histórico do salão; a própria organização | dados comuns e privados do salão; enviar para análise; encerrar; convidar, confirmar, recusar; trocar papel, desativar e reativar vínculos |
| **Suporte**, sem acesso aberto | como uma cliente; os próprios acessos já abertos | abrir um acesso, com motivo |
| **Suporte**, com acesso aberto | o salão, os vínculos e os convites dele; os dados privados, por função que registra a leitura (Q1) | nada no salão; encerrar o próprio acesso |
| **Admin** | todos os salões, vínculos, convites, acessos e o histórico inteiro; os dados privados, por função que registra a leitura (Q1); os papéis da plataforma | aprovar, devolver, suspender, reativar; dar e retirar papéis da plataforma |

Ninguém, em nenhum papel, altera ou apaga o histórico, nem faz `insert` ou `delete`
direto em tabela desta spec.

## Tabelas na API

| Tabela | `anon` | `authenticated` |
|---|---|---|
| `profiles` | nada | lê e edita a própria linha (`full_name`, `phone_e164`) |
| `platform_roles` | nada | lê os próprios papéis; o admin lê todos |
| `organizations` | nada | lê a própria |
| `establishments` | nada (lê pelas funções de leitura pública) | lê os salões em que tem vínculo ativo, inteiros; a dona edita as colunas liberadas; os outros, pelas funções de leitura pública |
| `establishments_private` | nada | a dona lê e edita |
| `memberships` | nada | lê os próprios; a dona lê os do salão |
| `invitations` | nada | a dona lê os do salão; a pessoa lê os dela |
| `support_access_grants` | nada | a dona lê os do salão; o suporte lê os próprios |
| `audit_log` | nada | a dona lê os do salão; o admin lê todos |

As funções internas ficam no schema `private`, que não é exposto: não aparecem como
endpoint nem nos tipos gerados.

## Colunas de `establishments`

Na tabela (o que a equipe lê): `id`, `organization_id`, `slug`, `name`, `kind`,
`status`, `listed`, `timezone`, `postal_code`, `street`, `street_number`,
`address_complement`, `district`, `city`, `state`, `latitude`, `longitude`, `location`,
`whatsapp_e164`, `accent_color`, `tagline`, `logo_path`, `cover_path`, `created_at`,
`updated_at`.

Na leitura pública (`list_public_establishments` e `get_public_establishment`): `id`,
`slug`, `name`, `kind`, `timezone`, `postal_code`, `street`, `street_number`,
`address_complement`, `district`, `city`, `state`, `latitude`, `longitude`,
`whatsapp_e164`, `accent_color`, `tagline`, `logo_path`, `cover_path`. No
`home_service`, CEP, rua, número e complemento vêm nulos e a localização vem arredondada
a duas casas (Q2). Desde a spec 004, `list_public_establishments` só devolve o salão com
pelo menos um serviço visível, e a dona não escreve mais `logo_path` nem `cover_path`
direto ([data-model](../data-model.md#o-que-a-spec-004-mudou)).

Dois testes falham se a tabela ou a leitura pública ganharem uma coluna fora destas
listas. Dado que nem a equipe pode ver vai para `establishments_private` ou para outra
tabela.

O app lê e grava `latitude` e `longitude`. `location` existe para as consultas de
distância do banco, nasce do ponto público e o app não precisa ler.

## Como o app recebe as recusas

Os repositórios passam toda chamada por `guardSupabase` (`horelia_data`, ADR-0019):

| Situação | `AppFailure` |
|---|---|
| a pessoa não tem o papel, ou tentou escrever onde não pode | `PermissionFailure` |
| o registro não existe ou não é visível para ela | `NotFoundFailure` |
| regra de negócio recusada | `ConflictFailure(code)`, com os códigos de [rpc.md](rpc.md) |
| endereço na web já usado | `ConflictFailure(already_exists)` |
| `update` direto numa linha que não é dela | nenhuma falha: zero linhas alteradas. O repositório trata "zero linhas" como `NotFoundFailure` |

Para mostrar o que falta antes de enviar para análise, o app chama
`establishment_missing_requirements` e traduz cada chave pelo ARB. A recusa
`establishment_incomplete` é a rede de segurança, não a fonte da lista.

Os códigos novos entram em `ConflictCodes` (`horelia_core`) quando a primeira tela os
usar, na spec dela.

## O que muda na hora

O papel de cada pessoa não fica no token de login: é lido da tabela a cada consulta.
Então aprovar, suspender, desativar um vínculo, confirmar um convite ou vencer um acesso
do suporte vale na consulta seguinte, sem esperar o token renovar (FR-018, SC-004,
SC-006).

## Leituras sugeridas para as telas futuras

Só para orientar as specs dos apps; nada disto é construído aqui.

- "Meus salões": `memberships` da própria pessoa, com `status = active`.
- "Convites da equipe": `invitations` do salão, com `effective_status`.
- "Por que voltou para rascunho": o registro mais recente de `audit_log` com a ação
  `establishment.status_changed` daquele salão (campo `reason`).
- "Quem viu meus dados": `audit_log` com as ações `support_access.opened` e
  `establishment_private.read`.
