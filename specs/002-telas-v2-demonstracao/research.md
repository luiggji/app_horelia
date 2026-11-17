# Research: Telas V2 em modo demonstração

Decisões técnicas do plano da spec 002. Nenhuma pergunta aberta.

## R1. Onde ficam os dados de demonstração

- **Decision**: cada feature declara no `domain/` as interfaces de repositório que os
  dados reais vão implementar. A versão de demonstração fica em
  `data/repositories/demo_<x>_repository.dart` e lê um conjunto único de dados fictícios
  em `lib/demo/` (salões, serviços, equipe, horários, agendamentos, avaliações). O
  `injector.dart` registra as versões de demonstração.
- **Rationale**: cumpre o FR-004 (trocar a fonte não muda a tela). A spec de cada épico
  só registra a versão real no lugar. Um conjunto único evita, por exemplo, um salão com
  nome diferente no Início e no perfil.
- **Alternatives considered**: dados fixos dentro de cada Cubit (quebra a regra 2 do
  `CLAUDE.md` e teria que ser reescrito); um pacote `horelia_demo` separado (só o app
  da cliente usa, e a regra de extração diz que nasce no app).

## R2. Cenários do painel de demonstração

- **Decision**: um `DemoScenario` (normal, carregando, vazio, sem internet, erro,
  horário indisponível) e uma `DemoSession` (convidada ou com conta), guardados num
  `DemoController` registrado no get_it. Os repositórios de demonstração consultam o
  cenário:
  - carregando: atraso longo antes de responder;
  - vazio: lista vazia;
  - sem internet: `NetworkFailure`;
  - erro: `ServerFailure`;
  - horário indisponível: `ConflictFailure(slot_unavailable)`.

  As telas tratam esses resultados como trataram os reais. Fora do cenário "carregando",
  cada resposta tem um atraso curto (cerca de 400 ms), para o esqueleto aparecer.
- **Rationale**: os estados saem do mesmo caminho dos dados reais (Cubit → use case →
  repositório → `Result`), e as telas não sabem que é demonstração.
- **Alternatives considered**: botões de estado dentro de cada tela (polui a tela e não
  testa o caminho real); argumentos de rota (não cobre os estados no meio do fluxo).

## R3. Painel de demonstração

- **Decision**: um botão pequeno e arrastável (ícone de varinha), por cima do app só
  quando `AppFlavor.showsEnvironment` (dev e stg). Ele abre uma folha inferior (o
  `HBottomSheet` do design system) com:
  - os cenários, em chips;
  - convidada ou com conta;
  - "recomeçar", que volta para as boas-vindas.

  Os textos do painel também ficam no ARB.
- **Rationale**: FR-006 pede o painel só em dev e stg. A folha inferior já existe e
  passou pelos testes de imagem.
- **Alternatives considered**: gesto escondido (difícil de descobrir); menu do Chrome
  DevTools (não funciona no celular).

## R4. Fotos de demonstração

- **Decision**: as fotos do kit (`docs/design/kit/fotos`) são copiadas para
  `apps/cliente/assets/demo/` e entram em todos os builds. O FR-010 (nada de
  demonstração nas lojas) vira uma checagem do futuro `release.yml`: o build `prod`
  falha se `assets/demo/` ou `lib/demo/` existirem. Os dois somem quando o último épico
  liga os dados reais.
- **Rationale**: testado em 17/11/2026, assets marcados por flavor (`flavors:` no
  pubspec) não entram no build web, que não aceita `--flavor`. A prévia no Chrome, onde o
  dono mais olha, ficaria sem fotos. Com a checagem no release, a regra continua garantida
  na hora que importa.
- **Alternatives considered**: assets por flavor (sem fotos na web); fotos no Supabase
  Storage (a demonstração passaria a depender de internet, contra o caso de borda da
  spec).

## R5. Fidelidade visual (SC-002)

- **Decision**: cada tela ganha um golden de página em 390 × 844 com as fontes de
  verdade (golden de plataforma, como no `horelia_ui`), com os dados de demonstração e
  `disableAnimations`. Ele é comparado lado a lado com o PNG de
  `node tools/design/render_v2.cjs <tela>`. Para isso, o app ganha o mesmo
  `flutter_test_config.dart` do `horelia_ui` (fontes do pacote e tema dos goldens) e o
  `alchemist` como dependência de desenvolvimento, já aprovado no ADR-0017. As fotos são
  pré-carregadas antes do quadro.
- **Rationale**: o golden trava a tela contra regressão no CI, e a comparação com a V2
  mostra a diferença antes da entrega de cada fluxo.
- **Alternatives considered**: só comparar a olho no Chrome (sem proteção contra
  regressão); comparar pixel a pixel com tolerância (o conteúdo dinâmico e a
  renderização de texto do navegador gerariam falso alarme).

## R6. Rotas

- **Decision**:
  - **Fora das abas:** fluxo A (`/welcome`, `/sign-in`, `/sign-in/code`, `/sign-up`,
    `/permissions/location`, `/permissions/notifications`), busca e filtros
    (`/discover/search`, `/discover/filters`) e o fluxo de agendar (`/book/...`).
  - **Telas cheias acima das abas:** perfil do salão (`/places/:slug` e as abas dele),
    detalhe do agendamento (`/appointments/:id`) e telas do perfil (`/profile/data`,
    `/profile/notifications`, `/profile/privacy`, `/profile/delete`).
  - Tudo com `go_router_builder`, como no bloco 7.
  - A splash decide o destino: boas-vindas na primeira abertura da sessão de
    demonstração; Início depois.
- **Rationale**: segue os padrões de UX (a barra de baixo fica só nas telas das abas) e a
  regra 11 do `CLAUDE.md` (rotas tipadas, prontas para deep link).
- **Alternatives considered**: rotas aninhadas dentro das abas para o perfil do salão (a
  V2 mostra o perfil sem a barra de baixo).

## R7. Componentes novos do design system

- **Decision**: entram no `horelia_ui`, com goldens em fonte normal e 2×, na ordem em que
  os fluxos pedem. A lista da seção 5 do `design-system.md` ("ficaram para quando as
  telas pedirem") é o ponto de partida:
  - **Fluxo A:** passos das boas-vindas, botões de entrar com Google e Apple, código de 6
    dígitos, ilustração de permissão.
  - **Fluxo B:** busca, alternador lista e mapa, cartão de lugar, cartão de nicho, topo do
    Início, aviso.
  - **Fluxo C:** abas, cartão de serviço, cartão de profissional, estrelas, linha de
    lista.
  - **Fluxo D:** calendário do mês, opção e caixa de marcar.
  - **Fluxos E e F:** chave e linhas de configuração.
- **Rationale**: FR-003 e a regra 9 do `CLAUDE.md` (só tokens e componentes do design
  system).
- **Alternatives considered**: widgets dentro do app (duplicaria no app Negócios).

## R8. Sem dependência nova

- **Decision**: nenhum pacote novo no app além do `alchemist` (dev), que já está no
  workspace pelo `horelia_ui`. O mapa ilustrado é uma imagem de demonstração; o Google
  Maps entra com a spec do Descobrir.
- **Rationale**: constitution, princípios VIII e IX.
