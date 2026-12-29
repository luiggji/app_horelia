<div align="center">

<img src="docs/references/logo/horelia-logo.svg" alt="Horélia: beleza no seu tempo" width="240">

**Marketplace e sistema de gestão para serviços de beleza.**

A cliente descobre e agenda. O negócio enche a agenda e reduz faltas.

![Status](https://img.shields.io/badge/status-MVP%20em%20constru%C3%A7%C3%A3o-B63B64)
![Flutter](https://img.shields.io/badge/Flutter-stable-6B3B52?logo=flutter&logoColor=white)
![Supabase](https://img.shields.io/badge/Supabase-Postgres%2017-6B3B52?logo=supabase&logoColor=white)
![Commits](https://img.shields.io/badge/commits-Conventional%20Commits-C9A1D9)
![Método](https://img.shields.io/badge/m%C3%A9todo-Spec--Driven%20Development-C9A1D9)

[Produto](#o-produto) · [Arquitetura](#arquitetura) · [Rodar localmente](#rodando-localmente) · [Como trabalhamos](#como-trabalhamos) · [Status](#status)

<img src="docs/readme/cliente.webp" alt="Cinco telas do app da cliente: início, descobrir, dia e horário, horário marcado e agendamentos" width="100%">

</div>

---

## O produto

| Para a cliente | Para o negócio |
|---|---|
| Encontrar serviços e profissionais de confiança por perto | Agenda cheia e organizada, sem marcar por WhatsApp |
| Agendar em poucos toques, com vários serviços no mesmo horário | Menos faltas: lembretes, confirmação de presença e lista de espera |
| Lembretes, remarcação e cancelamento pelo app | Equipe, serviços, clientes e caixa num só lugar |

Assinatura mensal do estabelecimento, sem taxa sobre o que a cliente paga:

| Plano | Preço/mês | Profissionais |
|---|---|---|
| Botão | R$ 49 | 1 |
| Flor | R$ 79 | até 3 |
| Buquê | R$ 99 | até 5 |
| Jardim | R$ 149 | ilimitado |

Dois apps, um repositório:

| App | Pasta | Público |
|---|---|---|
| **Horélia** | `apps/cliente` | clientes |
| **Horélia Negócios** | `apps/negocios` | donas, profissionais e recepção (no beta, pelo navegador) |

<img src="docs/readme/negocios.webp" alt="Agenda do dia no Horélia Negócios, com uma coluna por profissional" width="100%">

As telas são do próprio app, geradas pelos testes de imagem, com salões e pessoas de demonstração.

## Stack

| Camada | Tecnologia |
|---|---|
| Apps | Flutter e Dart, Clean Architecture por feature, Cubit, get_it, go_router |
| Backend | Supabase: Postgres, Auth, Storage, Realtime, Edge Functions |
| Regras críticas | no banco: RLS por estabelecimento, RPCs de agenda, bloqueio de conflito de horário |
| Qualidade | testes unitários, de Cubit, de widget, golden, pgTAP e E2E com Patrol |
| Entrega | GitHub Actions, release-please, builds para Play Store e TestFlight |
| Observabilidade | Sentry e PostHog |

## Arquitetura

```mermaid
flowchart LR
  C["Horélia<br/>app da cliente"] --> S
  N["Horélia Negócios<br/>app do negócio"] --> S
  A["Admin<br/>Flutter Web"] --> S
  subgraph S["Supabase"]
    AUTH["Auth"]
    PG[("Postgres<br/>RLS + RPC")]
    RT["Realtime"]
    EF["Edge Functions"]
  end
  EF --> X["Assinatura do salão, WhatsApp,<br/>e-mail e push"]
```

### O que sustenta o projeto

| Decisão | Como funciona |
|---|---|
| **O mesmo horário nunca é marcado duas vezes** | o banco recusa o conflito com uma restrição de exclusão por profissional e intervalo; um teste com 10 sessões disputando o mesmo horário confere que só uma vence ([ADR-0006](docs/architecture/adr/0006-agenda-blocks-exclusion.md)) |
| **Um salão não vê o outro** | toda tabela de negócio tem RLS por estabelecimento e teste pgTAP que prova o isolamento ([ADR-0005](docs/architecture/adr/0005-multi-tenant-rls.md)) |
| **A agenda decide, a tela mostra** | marcar, remarcar, cancelar e calcular horários livres são funções do banco; o app só chama |
| **Conta excluída não deixa rastro pessoal** | a exclusão anonimiza os dados e cada spec nova declara o que acontece com o que ela guarda ([ADR-0027](docs/architecture/adr/0027-exclusao-por-anonimizacao-e-limpeza-externa.md)) |

Detalhes em [`docs/architecture/ARCHITECTURE.md`](docs/architecture/ARCHITECTURE.md) e
nas decisões registradas em [`docs/architecture/adr/`](docs/architecture/adr/).

## Estrutura

```
apps/            apps Flutter (cliente, negocios)
packages/        horelia_core, horelia_ui (design system), horelia_data, horelia_auth
supabase/        migrations, functions e testes do banco
specs/           uma pasta por feature: spec, plano e tarefas
tools/           geradores, checagens de qualidade, importação do catálogo e testes de ponta a ponta
docs/            produto, arquitetura, engenharia, design e pesquisa
```

## Rodando localmente

Precisa de Node.js 22.12 ou superior, [FVM](https://fvm.app) e [gitleaks](https://github.com/gitleaks/gitleaks).
A versão do Flutter vem do `.fvmrc`.

```bash
git clone https://github.com/luiggji/app_horelia.git
cd app_horelia
npm install                      # liga os hooks do git
fvm install                      # instala o Flutter do projeto
fvm dart run melos bootstrap     # resolve as dependências do workspace
```

O jeito mais rápido de ver o app é no navegador, sem emulador:

```bash
cd apps/cliente
cp config/dev.example.json config/dev.json
fvm flutter run -d chrome -t lib/main_dev.dart --dart-define-from-file=config/dev.json
```

O Horélia Negócios roda com os mesmos passos, em `apps/negocios`. Para abrir o app da cliente no Android, troque
`-d chrome` por `--flavor dev`.

| Comando | O que faz |
|---|---|
| `fvm dart run melos analyze` | análise estática de todos os pacotes |
| `fvm dart run melos test` | testes de todos os pacotes |
| `fvm dart run melos run test:coverage` | testes com o limite de 80% de cobertura |
| `npx supabase db start` e `npx supabase test db` | banco local e testes pgTAP (precisam de Docker) |
| `bash tools/e2e/run.sh` | testes de ponta a ponta |

Nenhuma chave entra no repositório. Onde fica cada uma está em
[`docs/engineering/chaves-e-segredos.md`](docs/engineering/chaves-e-segredos.md).

## Como trabalhamos

1. **Spec antes do código.** Cada feature nasce de uma spec aprovada (Spec Kit):
   `specify → clarify → plan → tasks → implement`.
2. **Trunk-based.** Uma branch longa (`main`) e commits pequenos. PR com CI obrigatório a partir do beta aberto.
3. **Conventional Commits.** `feat(booking): show available slots for multi-service sequence`
4. **Teste junto com o código.** Nenhuma história é entregue sem teste no nível certo.

O fluxo completo está em [`docs/engineering/WORKFLOW.md`](docs/engineering/WORKFLOW.md).

## Documentação

| Documento | Conteúdo |
|---|---|
| [`CLAUDE.md`](CLAUDE.md) | regras do projeto para pessoas e para o agente |
| [`docs/ROADMAP.md`](docs/ROADMAP.md) | fases e próximos passos |
| [`docs/architecture/`](docs/architecture/) | system design, modelo de dados e ADRs |
| [`docs/engineering/WORKFLOW.md`](docs/engineering/WORKFLOW.md) | git, commits, testes, QA e CI/CD |
| [`docs/design/`](docs/design/) | design system, telas V2, padrões de UX e o arquivo no Figma |
| [`docs/product/decisions.md`](docs/product/decisions.md) | decisões de produto e perguntas abertas |
| [`.specify/memory/constitution.md`](.specify/memory/constitution.md) | princípios que nenhuma spec ou código pode quebrar |

## Status

MVP em construção, rumo ao beta fechado em Santo Antônio da Platina (PR).

| Spec | Entrega | Situação |
|---|---|---|
| [001](specs/001-tenancy/) | estabelecimentos, papéis e isolamento | banco pronto |
| [002](specs/002-telas-v2-demonstracao/) | as 60 telas do app da cliente, navegáveis | pronta |
| [003](specs/003-conta-e-acesso/) | entrar com código por e-mail, cadastro, dados e exclusão da conta | pronta; faltam os logins do Google e da Apple |
| [004](specs/004-catalogo-e-equipe/) | catálogo, equipe e busca | pronta; o mapa espera a chave do Google Maps |
| [005](specs/005-agenda-e-agendamento/) | agendar, remarcar, cancelar e a agenda do salão | na `main`; falta validar no aparelho |
| [006](specs/006-push-e-preferencias/) | avisos no celular e preferências | em andamento |
| [007](specs/007-favoritos-e-avaliacoes/) | favoritos e avaliações | na `main`; faltam as fotos |
| [008](specs/008-negocios-agendar-e-clientes/) | o salão marca pela cliente e consulta a ficha | na `main`; falta publicar os avisos |
| [009](specs/009-negocios-catalogo-e-equipe/) | o salão cuida de serviços, equipe e horários | na `main`, com o menu ainda desligado |
| [010](specs/010-negocios-acesso-e-publicacao/) | convites, segundo fator e publicação do salão | na `main`; falta publicar o site do Negócios |

Fases e próximos passos em [`docs/ROADMAP.md`](docs/ROADMAP.md).

## Identidade

<img src="docs/design/kit/horelia-guia-visual.png" alt="Guia visual da Horélia" width="100%">

| Cor | Código | Uso |
|---|---|---|
| Framboesa | `#B63B64` | ações |
| Ameixa | `#6B3B52` | títulos |
| Rosa bebê | `#FAD8E2` | destaques |
| Off-white | `#F8F5F2` | fundo |
| Lilás | `#C9A1D9` | detalhes |
| Taupe | `#C9A7A3` | bordas |

Tipografia: Playfair Display na marca e Montserrat na interface.

## Autoria

Criado e desenvolvido por **Luiz Felipe Borges** ([@luiggji](https://github.com/luiggji)). A página de apresentação fica
em [`landing_app-horelia`](https://github.com/luiggji/landing_app-horelia).

Projeto proprietário. Todos os direitos reservados.
