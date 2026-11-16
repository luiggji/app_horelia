<div align="center">

<img src="docs/references/logo/horelia-logo.svg" alt="Horélia: beleza no seu tempo" width="240">

Marketplace e sistema de gestão para serviços de beleza: a cliente descobre e agenda,
o negócio enche a agenda e reduz faltas.

![Status](https://img.shields.io/badge/status-MVP%20em%20constru%C3%A7%C3%A3o-B63B64)
![Flutter](https://img.shields.io/badge/Flutter-stable-6B3B52?logo=flutter&logoColor=white)
![Supabase](https://img.shields.io/badge/Supabase-Postgres%2017-6B3B52?logo=supabase&logoColor=white)
![Commits](https://img.shields.io/badge/commits-Conventional%20Commits-C9A1D9)
![Método](https://img.shields.io/badge/m%C3%A9todo-Spec--Driven%20Development-C9A1D9)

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

Detalhes em [`docs/architecture/ARCHITECTURE.md`](docs/architecture/ARCHITECTURE.md) e
nas decisões registradas em [`docs/architecture/adr/`](docs/architecture/adr/).

## Estrutura

```
apps/            apps Flutter (cliente, negocios)
packages/        horelia_core, horelia_ui (design system), horelia_data
supabase/        migrations, functions e testes do banco
specs/           uma pasta por feature: spec, plano e tarefas
docs/            produto, arquitetura, engenharia, design e pesquisa
```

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

- [x] Fase 0: arquitetura, processo e documentação de base
- [x] Fase 1: design de todas as telas do app da cliente (V2) e design system, também no Figma
- [ ] Fase 0: Sprint 0, a base técnica (workspace Flutter, `horelia_ui`, Supabase, CI), em [`docs/ROADMAP.md`](docs/ROADMAP.md)
- [ ] Fase 2: núcleo de agenda no banco
- [ ] Fase 3: app Horélia (cliente)
- [ ] Fase 4: app Horélia Negócios e admin
- [ ] Fase 5: beta fechado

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

---

Projeto proprietário. Todos os direitos reservados.
