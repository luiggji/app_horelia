# Textos para o orquestrador (frente F23, T109)

A frente F23 (documentos, CI e ferramenta de catálogo da spec 007) não editou
`docs/product/decisions.md` nem `docs/engineering/ORQUESTRADOR.md`. Cada bloco abaixo traz o
lugar e o texto pronto.

O que a frente aplicou direto está no **último commit** da branch
`feat/007-docs-and-catalog-tool`, separado dos outros para entrar por último (T119), só com o
código da 007 na `main`: `CLAUDE.md` (seções 2, 3, 4 e 5), `docs/ROADMAP.md` (EP-08 e a lista
das próximas specs), `docs/engineering/WORKFLOW.md` (5.1: `main.yml` e `e2e.yml`) e as notas
nas specs 002 (`data-model.md`: `Review` e `PlaceReviews`; `contracts/repositories.md`:
`PlaceRepository.getReviews`, `AppointmentsRepository.review` e `FavoritesRepository.toggle`),
004 (`spec.md`: Q10 e FR-044; `contracts/public-read.md`: `best_rated` e a relevância), 005
(`contracts/avisos-e-tarefas.md`: os dois tipos novos) e 006 (`data-model.md`: a chave
`review_invitation`, o push do convite e o `CAMERA` na checagem).

**Antes de integrar o último commit:** na seção 2 do `CLAUDE.md`, a frase da spec 007 diz
"com o banco na nuvem desde `<data>`" e que as funções, os dois apps e a ferramenta estão na
`main`. Troque `<data>` pela data do envio do banco (T112 e T113) e confira se as frentes B,
C, D e E já entraram (T114); se alguma ainda não entrou, ajuste a frase. Se o dono ainda não
tiver provado no celular (T116, T117), a frase já diz o que falta. A spec 002 não tem
`ReviewPraise` em nenhum documento (ele só existe no código); a nota sobre a troca por
`ReviewHighlight` foi para a linha `Review` do `data-model.md`.

## 1. `docs/product/decisions.md`

A 6.5 já tem as 8 respostas da spec e as 3 respostas do plano (P1 a P3). Faltam o ADR e a
regra de versões no app.

**6.5, depois da tabela do plano**, um parágrafo novo:

> Registrado no ADR-0035 (02/12/2026): `image_picker` 1.2.4 e `in_app_review` 2.0.12 no app
> da cliente, mais o `image` 4.13.1 que já estava no workspace; `CAMERA` na lista de
> permissões do Android, pedida só no toque em "Tirar foto"; o quadro da loja só no Android
> e com `STORE_REVIEW_ENABLED` ligado (só no `stg` até o app estar publicado). Nenhuma chave
> nova.

**6.3, linha "Idade mínima de pacote nas funções"**: somar no fim:

> **Estendida ao app em 01/12/2026 (ADR-0035):** todo pacote novo, das functions ou dos
> apps, entra com versão exata publicada há pelo menos 14 dias. Na data do ADR, o
> `image_picker_ios` 0.8.13+16 tinha 13 dias: o lockfile fica com o 0.8.13+15 se os pacotes
> entrarem antes de 03/12/2026.

**6.5, linha nova** (se o dono responder T005 até a integração; senão, fica em aberto na
seção 5 do `ORQUESTRADOR.md`):

| Tema | Decisão | Status |
|---|---|---|
| Quem analisa os pedidos de análise no beta | `<resposta do dono>` (recomendação: o dono, em até 2 dias úteis, com os seis motivos da US-076). Os comandos estão no `tools/catalog_import/README.md`, seção "Avaliações". | `<✅ ou ⏳>` |

## 2. `docs/engineering/ORQUESTRADOR.md`

**Seção 2 (o que está na nuvem e na `main`)**, linha nova na tabela, depois da integração
(T113 e T114):

> | 007 favoritos e avaliações | `<data>` (8 migrations) | favoritos de verdade; avaliar com nota, destaques, texto e até 3 fotos; nota a partir de 3 avaliações e na busca; convite "Como foi?"; resposta do salão no Negócios (NGW-05); pedido de análise e decisão do admin pela ferramenta de catálogo; quadro da loja só no `stg` |

E, abaixo da tabela:

> Spec 007 na `main`: ADR-0035 (fotos das avaliações e quadro da loja) aceito, com a regra
> das versões (exata, publicada há pelo menos 14 dias) estendida ao app;
> `ARCHITECTURE.md`, `chaves-e-segredos.md` (`STORE_REVIEW_ENABLED`) e `supabase/README.md`
> ("Favoritos e avaliações": fila de fotos e pedidos abertos sem ler texto) em dia; `CAMERA`
> na checagem do manifesto; `STORE_REVIEW_ENABLED: true` no `config/stg.json` do `main.yml`.

**Seção 4 (o que depende do dono)**, itens novos:

> - Responder quem analisa os pedidos de análise e em quanto tempo (T005, b); o README da
>   ferramenta já diz "a definir pelo dono" e a recomendação.
> - Rodar `reviews --env stg` ao menos uma vez por dia útil depois que as avaliações abrirem
>   (`tools/catalog_import/README.md`, "Avaliações"); o código de entrada chega só ao e-mail
>   do admin.
> - Conferir, depois do deploy, as três consultas do `supabase/README.md` ("Favoritos e
>   avaliações", "Depois do deploy") e, toda semana, a fila de fotos.
> - Prova da fase 0 das fotos (T006 e T007) num Android de verdade; o resultado vira a nota
>   no fim do ADR-0035, hoje "Pendente".

**Seção 5a (frentes em andamento)**, frente F23:

> Frente F23 (documentos, CI e ferramenta de catálogo da 007) entregue em
> `feat/007-docs-and-catalog-tool`: ADR-0035 primeiro (T103), um commit por tarefa (T104 a
> T108), a ferramenta (T101 e T102) e, por último, o commit do T109. T103 a T107 podem entrar
> já (T110); T108 e a ferramenta só com T114; o commit do T109 só no T119.

**Seção 3 ou 6 (o que falta / próximas frentes)**, pendências que a frente não pôde fechar:

> - **Forma das respostas das funções do admin.** O contrato
>   (`contracts/rpc-salao-e-admin.md`) não fixa o que `admin_list_review_reports`,
>   `admin_take_down_review_photo` e `admin_restore_review_photo` devolvem. A ferramenta
>   espera o que está na tabela do `tools/catalog_import/README.md` ("O que a ferramenta
>   espera do banco"), sobretudo o `path` da foto nas duas funções da foto (as tabelas de
>   avaliação não têm GRANT, então a ferramenta não consegue ler o caminho de outro jeito).
>   Conferir com a frente A antes de T111; se o banco devolver outra forma, ajustar um dos
>   dois e o contrato.
> - **Avaliação tirada do ar e as fotos dela.** `admin_take_down_review` não move as fotos
>   da avaliação para o `review-held` (o contrato só move na foto tirada sozinha). O endereço
>   deixa de sair nas leituras, mas quem já tinha o link ainda abre a foto até a avaliação
>   ser apagada ou substituída. Levar ao dono ou à revisão T111: mover também as fotos da
>   avaliação tirada do ar é uma mudança pequena na ferramenta.
> - **Filtro do job `android` no `checks.yml`** (já pedido na 006): mudanças só em
>   `tools/quality/check_android_permissions*.sh` ou `tools/quality/fixtures/**` não rodam a
>   checagem no CI. O T107 mexeu nesses arquivos; o teste dos exemplos passou só localmente.

## 3. Pedido de ajuste das pranchas pequenas (design, não travam)

Para o canvas "Horélia · telas do app da cliente", página V2, e a cópia em
`docs/design/fontes/claude-design-v2/`. Nenhuma trava tarefa; o app segue a spec e o
`contracts/app.md` da 007.

> - **CLI-62 (Preferências de notificação):** uma chave nova, "Como foi o atendimento",
>   ligada por padrão, junto das de tipo ("Vagas da lista de espera").
> - **CLI-51 (Notificações):** dois exemplos novos: "Como foi?" ("Como foi a sua manicure em
>   gel no Studio Bela Flor? Conte em poucos toques.") e "Resposta do salão" ("O Studio Bela
>   Flor respondeu à sua avaliação."), cada um com o seu ícone.
> - **CLI-40 (Anteriores):** os estados do cartão: "Avaliar" (no prazo), "Você avaliou" com a
>   nota, "Substituída pela sua avaliação de 12/12" e "A sua avaliação foi tirada do ar:
>   <motivo>".
> - **CLI-64 (Excluir conta):** "As suas N avaliações continuam no ar, sem o seu nome. As
>   fotos delas são apagadas."

Depois de cada ajuste, renderizar de novo com `node tools/design/render_v2.cjs <prefixo>`.
