# Implementation Plan: Telas V2 do app Cliente navegáveis, com dados de demonstração

**Branch**: `002-telas-v2-demonstracao` (sem branch: trunk-based) | **Date**: 17/11/2026 | **Spec**: [spec.md](spec.md)

**Input**: Feature specification from `specs/002-telas-v2-demonstracao/spec.md`

## Summary

As 60 telas e estados da V2 entram no `apps/cliente`, fluxo a fluxo (A, B, C, D, E, F),
na arquitetura de sempre:
- MVVM do guia oficial do Flutter por feature (View, ViewModel em Cubit, repositório; use case só quando precisa, ADR-0024), get_it e rotas tipadas;
- os dados vêm de repositórios de demonstração atrás das interfaces de domínio que os
  dados reais vão usar (R1);
- um painel de demonstração, só em dev e stg, troca o cenário (carregando, vazio, sem
  internet, erro, horário indisponível) e a sessão (convidada ou com conta) (R2, R3);
- os componentes novos entram no `horelia_ui` com goldens (R7);
- cada tela ganha um golden de página em 390 × 844, comparado com o render da V2 (R5).

## Technical Context

**Language/Version**: Dart 3.13, Flutter 3.47.9 (`.fvmrc`)

**Primary Dependencies**: as que já existem no workspace: `flutter_bloc`, `get_it`,
`go_router` + `go_router_builder`, `freezed`, `horelia_core`, `horelia_ui`,
`horelia_data`. Nos testes: `bloc_test`, `mocktail` e `alchemist` (este já usado no
`horelia_ui`, ADR-0017). Nenhuma dependência nova (R8).

**Storage**: nenhum. Sessão e escolhas da demonstração só em memória (FR-005).

**Testing**: unitário (repositórios de demonstração e use cases, quando houver),
`bloc_test` em todo ViewModel, widget test de cada View nos estados carregando, vazio,
erro e sucesso, goldens
de componentes no `horelia_ui` e goldens de página no app.

**Target Platform**: Android (celular por USB e APK `stg` do CI) e a prévia no Chrome.
iPhone sem esquema por ambiente ainda (ADR-0020).

**Project Type**: app mobile (Flutter).

**Performance Goals**: rolagem e transições a 60 fps num Android intermediário; resposta
de demonstração com cerca de 400 ms de atraso, para os esqueletos aparecerem.

**Constraints**:
- só tokens e componentes do `horelia_ui`;
- textos no ARB pt-BR;
- área de toque de 48;
- fonte 2× utilizável;
- nenhuma chamada de rede na demonstração;
- fotos de demonstração fora das lojas, garantido pelo release (R4).

**Scale/Scope**: 60 telas e estados; cerca de 10 features; uns 20 componentes novos no
`horelia_ui`.

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| Princípio | Como o plano cumpre | Situação |
|---|---|---|
| I. Isolamento | Sem banco nesta spec. As tabelas e o isolamento vêm da spec 001 e das próximas. | não se aplica |
| II. Regra crítica no banco | A demonstração não implementa regra de agenda: só simula o resultado. A regra real fica nas RPCs das specs de agenda. | ok |
| III. Teste junto | Cada tela com ViewModel testado, widget test dos estados e golden; cobertura de 80% em domain e presentation. | ok |
| IV. Spec antes do código | spec 002 aprovada em 17/11/2026; este plano passa pelo dono antes do código. | ok |
| V. Dinheiro, tempo e idioma | `Money` nos preços; horários em UTC com o fuso do salão; textos pelo ARB. | ok |
| VI. Experiência completa e acessível | Estados de carregando, vazio e erro pelo painel; fonte 2×, leitor de tela, 48 × 48, AA. | ok |
| VII. Segurança e privacidade | Sem segredo nem dado real; nada sai do aparelho; eventos do PostHog só com nome de tela e ação. | ok |
| VIII. Mudança controlada | Sem dependência nova. As fotos de demonstração ficam fora das lojas pela checagem do release (R4). | ok |
| IX. Simplicidade | As interfaces de repositório são as que os dados reais vão usar; nenhuma abstração só para a demonstração além do `DemoController`. | ok |

Reavaliado depois do desenho (data-model e contratos): continua tudo ok.

## Project Structure

### Documentation (this feature)

```text
specs/002-telas-v2-demonstracao/
├── plan.md              # este arquivo
├── research.md          # decisões R1 a R8
├── data-model.md        # entidades das telas
├── quickstart.md        # como rodar e validar cada fluxo
├── contracts/
│   └── repositories.md  # interfaces de repositório que as telas usam
├── checklists/
│   └── requirements.md
└── tasks.md             # próximo passo (/speckit-tasks)
```

### Source Code (repository root)

```text
packages/horelia_ui/lib/src/components/   # componentes novos de cada fluxo, com goldens
apps/cliente/
├── assets/demo/                 # fotos do kit (fora das lojas pelo release, R4)
├── lib/
│   ├── app/
│   │   ├── demo/                # DemoController, painel e registro dos repositórios de demonstração
│   │   ├── router/              # rotas novas (R6)
│   │   └── shell/               # abas (já existe)
│   ├── demo/                    # DemoData: os três salões das telas e tudo deles
│   └── features/
│       ├── onboarding/          # A: boas-vindas
│       ├── auth/                # A: entrar, código, cadastro (e perfil no F)
│       ├── permissions/         # A: localização e notificações
│       ├── home/                # B: Início (com conta e convidada)
│       ├── discover/            # B: busca, filtros, sugestões, mapa
│       ├── establishment/       # C: perfil do lugar, serviço, equipe, profissional, avaliações, sobre
│       ├── booking/             # D: profissional, data e horário, revisão, resultado, lista de espera
│       ├── appointments/        # E: lista, detalhe, cancelar, remarcar, avaliar, lembrete
│       ├── favorites/           # F
│       ├── notifications/       # F
│       └── profile/             # F: perfil, meus dados, preferências, privacidade, excluir conta
└── test/                        # espelha lib/, com goldens de página
```

Cada feature segue o `tools/create_feature.sh` (ui, domain e data, mais o
`<feature>_di.dart`, ADR-0024).

**Structure Decision**: tudo dentro do `apps/cliente` (regra de extração do `CLAUDE.md`
seção 4). Só os componentes visuais vão para o `horelia_ui`, porque o app Negócios vai
reusá-los.

## Ordem de entrega

1. **Base:** `DemoController` e painel, `DemoData`, fotos, goldens de página no app (R5).
   A splash passa a decidir entre boas-vindas e Início.
2. **Fluxo A** (US-007) → mostrar ao dono.
3. **Fluxo B** (US-008) → mostrar.
4. **Fluxo C** (US-009) → mostrar.
5. **Fluxo D** (US-010) → mostrar.
6. **Fluxo E** (US-011) → mostrar.
7. **Fluxo F** (US-012) → mostrar.

Cada fluxo é uma leva de commits na `main`, com o CI verde e o APK `stg` gerado.

## Complexity Tracking

Nenhuma violação da constitution a justificar.
