# Quickstart: validar a spec 004 (catálogo e equipe)

A prova vem em quatro partes: os testes do banco, a importação de ponta a ponta no banco
local, o app da cliente contra o banco local e, por fim, o roteiro do dono na nuvem.

## 1. No banco local

Precisa de Node 22.12 ou mais novo, `npm install` na raiz e Docker. Na sessão do Claude,
o Docker liga com `dockerd` e as imagens vêm do Docker Hub
(`SUPABASE_INTERNAL_IMAGE_REGISTRY=docker.io`); sem Docker, os mesmos passos rodam no CI
e isso é avisado. A máquina do dono não precisa de Docker (ADR-0021).

```bash
npx supabase db start
```

```bash
npx supabase db reset
```

```bash
npx supabase test db
```

```bash
npx supabase db lint --schema public,private --fail-on error
```

Esperado: todos os arquivos de `supabase/tests/database` passam, inclusive as guardas de
`000_foundation` (nenhuma tabela para `anon`, nenhum `insert` ou `delete` direto, só as
leituras públicas executáveis por `anon`, só os helpers da lista no `private`), e o lint
não aponta erro. Conferir no Studio local (`http://127.0.0.1:54323`), em Storage, os
buckets `catalog-media` (público) e `catalog-held` (privado).

## 2. O que cada teste prova

| História | Arquivos | Prova |
|---|---|---|
| US-021 catálogo de serviços | `103`, `070` | os modos de preço, opções e adicionais, pausar, reativar, excluir, nome repetido; gerência e profissional recusadas |
| US-022 equipe e plano | `104`, `105`, `106`, `040`, `101` | profissional sem login, quem faz o quê, limite do Flor e do Botão, plano menor sem desativar ninguém, convite que liga o registro, vínculo desativado |
| US-023 horários e ausências | `107`, `108`, `109` | faixas, almoço, jornada dentro do horário, feriado, recesso, ausências por quem pode, "aberto agora" em vários fusos com o relógio fixo |
| US-024 isolamento e público | `070`, `111`, `113`, `115` | A não lê nem escreve B, nem nos arquivos; o visitante só vê salão aprovado e só o que é público; quem atende em casa sem rua |
| US-025 importação | `116` | tudo ou nada, todos os erros com aba e linha, de novo sem duplicar, só o admin, dona sem conta |
| US-026 busca | `114`, `113` | as 30 buscas da seção 4, filtros, ordens, sem localização |
| US-027 perfil | `113`, `115` | serviços, equipe, página da profissional, portfólio com serviço fora do ar |
| US-028 identidade e fotos | `102`, `110`, `111`, `112` | cor, frase, iniciais, limites, declaração, tirar do ar e devolver |
| US-029 taxonomia | `100` | 15 nichos, tipos com sinônimos e "Outro", só o admin muda |

Cada arquivo monta o próprio cenário e desfaz no fim; nenhum depende do seed.

## 3. Importação de ponta a ponta (banco local)

Com o banco local no ar e o seed aplicado (o seed desta spec cria uma conta de admin de
teste, `admin.local@horelia.test`, e as donas fictícias da spec 001; entram pelo código,
que cai no Mailpit com o modelo de e-mail da spec 003). Os comandos rodam em
`tools/catalog_import` ([README](../../tools/catalog_import/README.md)):

1. Dar o papel de admin à conta de teste (`select
   private.bootstrap_platform_admin('admin.local@horelia.test');`) e criar
   `apps/cliente/config/local.json` com o endereço e a chave publicável que o
   `npx supabase status` mostra (chave local, não é segredo).
2. Conferir a planilha de exemplo dos três salões da demonstração, sem tocar no banco:

   ```bash
   fvm dart run bin/catalog.dart check --sheet test/fixtures/demonstracao.xlsx --photos ../../apps/cliente/assets/demo
   ```

   Esperado: "Nenhum erro: 3 salão(ões), 15 serviço(s), 6 profissional(is), 20 foto(s)".
3. Importar no banco local. A ferramenta pede o código, que aparece no Mailpit da CLI:

   ```bash
   fvm dart run bin/catalog.dart import --env local --email admin.local@horelia.test --sheet test/fixtures/demonstracao.xlsx --photos ../../apps/cliente/assets/demo --submit
   ```

   Esperado: `exemplo-bela-flor`, `exemplo-dalia` e `exemplo-iris` criados, com o resumo
   dos serviços, profissionais e fotos de cada um, em análise. Os endereços não são os da
   demonstração (`studio-bela-flor`...), que o app manda para os dados de demonstração,
   nem os do seed (`teste-studio-bela-flor`...), criados fora da importação
   (`establishment_not_imported`). Aprovar com `approve --env local --slug
   <endereço>` (a mesma função da spec 001 que o admin usa na nuvem, sem painel).
4. Importar de novo a mesma planilha: tudo atualizado, nenhuma foto enviada ao Storage (o
   SHA-256 das fotos não mudou). Importar `demonstracao-corrigida.xlsx` (um serviço a
   menos, um preço trocado, uma profissional a menos): um serviço pausado, o preço novo e
   uma profissional desativada.
5. Importar `demonstracao-com-erros.xlsx` (preço vazio num serviço fixo, uma faixa de
   horário invertida, uma foto que falta): nada enviado nem gravado e a lista dos erros com
   aba, linha e coluna. Os erros que só o banco vê (uma profissional acima do plano, um
   termo vetado) voltam do mesmo jeito, depois do envio, e as fotos enviadas são apagadas.
6. `reconcile --env local`: "Nenhuma sobra".
7. `publish --env local --slug exemplo-bela-flor --reason "Confirmado pela dona"`: o salão
   aparece na busca.

Mede o SC-008 na nuvem: a planilha de um salão com 30 serviços, 5 profissionais e 40 fotos
entra em até 2 horas do admin, a partir da planilha preenchida (sem contar a espera pelas
fotos e pelas respostas da dona, CHK024).

## 4. Busca (SC-007)

As 30 buscas, rodadas pelo `114_search` contra o cenário do teste e pelo teste Dart do
`SupabaseSearchRepository` contra o banco local com a planilha de exemplo. Cada uma traz
o tipo ou o salão esperado na primeira página.

| # | Busca | Esperado | O que testa |
|---|---|---|---|
| 1 | progressiva | Progressiva e alisamento | tipo |
| 2 | PROGRESSIVA | idem | maiúsculas |
| 3 | estetica | Estética facial e Estética corporal | sem acento, nicho |
| 4 | manicuri | Manicure | erro de digitação |
| 5 | pedicuri | Pedicure | erro de digitação |
| 6 | sobrancelha | Sobrancelhas | nicho |
| 7 | sombrancelha | Sobrancelhas | letra sobrando |
| 8 | cilios | Cílios | sem acento |
| 9 | cilio | Cílios | singular |
| 10 | depilacao | Depilação (cera e linha) e Depilação a laser | sem acento |
| 11 | escovas | Escova | plural |
| 12 | escova modelada | Escova | sinônimo |
| 13 | unha em gel | Esmaltação em gel | várias palavras |
| 14 | alongamento de unha | Alongamento (Unhas) | várias palavras |
| 15 | limpesa de pele | Limpeza de pele | letra trocada |
| 16 | luses | Mechas e luzes | letra trocada |
| 17 | balayage | Mechas e luzes | sinônimo |
| 18 | trança | Tranças e penteados afro | nicho |
| 19 | tranca | idem | sem acento |
| 20 | box braids | Box braids | tipo |
| 21 | micropigmentacao | Micropigmentação | sem acento |
| 22 | microbleding | Sobrancelha fio a fio | sinônimo com letra trocada |
| 23 | bronze | Bronzeamento | começo de palavra |
| 24 | visagismo | Visagismo | tipo |
| 25 | podologa | Podologia | sinônimo sem acento |
| 26 | drenagem | Drenagem linfática e Drenagem facial | tipo |
| 27 | massagem relaxante | Massagem relaxante | tipo |
| 28 | studio bela flor | Studio Bela Flor | nome do salão |
| 29 | espaco dalia | Espaço Dália | nome sem acento |
| 30 | atelie iris | Ateliê Íris | nome sem acento |

E as que não podem achar nada: "harmonização", "botox", "preenchimento labial",
"toxina" (FR-001).

## 5. Volume e desempenho

No banco local, com o banco limpo:

```bash
npx supabase db reset
```

Carregar o volume do pior caso do beta (50 salões aprovados na mesma cidade, 80 serviços,
20 profissionais e 30 fotos de portfólio por profissional), pelo SQL Editor do Studio
local, com o conteúdo de `supabase/tests/perf/catalog_volume.sql`. Depois, no mesmo
lugar, `explain (analyze, buffers)` de cada leitura pública, várias vezes, com e sem
texto, filtros e localização.

Esperado: as metas de [contracts/public-read.md](contracts/public-read.md#metas-de-desempenho-sc-005)
(busca até 150 ms, perfil até 80 ms, serviços e equipe até 120 ms), usando os índices de
trigramas e o GIST de `location`. O script não é pgTAP e não roda no CI (gasta minutos);
roda antes de entregar a fase 2 e a cada mudança nas leituras.

## 6. App da cliente

### Contra o banco local

1. `cp config/dev.example.json config/dev.json` em `apps/cliente`, com o endereço local
   (`http://10.0.2.2:54321` no emulador Android, `http://127.0.0.1:54321` no Chrome) e a
   chave local. `HORELIA_REAL_DATA` já vem `true` no exemplo do `dev`.
2. Rodar:

   ```bash
   flutter run -d chrome -t lib/main_dev.dart --dart-define-from-file=config/dev.json
   ```

3. Roteiro (com a planilha de exemplo importada):
   - Início: os nichos que os salões oferecem e "Perto de você";
   - Descobrir: as buscas da seção 4, cada filtro e cada ordem; "Mais perto" e
     "Distância de você" desligados com a localização negada, e o título com Santo Antônio
     da Platina; "Horário hoje" como a resposta da P2;
   - perfil: capa, logo ou iniciais com o anel na cor, nome, frase; abas Serviços (opção
     obrigatória, adicionais, "Antes de vir"), Equipe, página da profissional, foto do
     portfólio; Sobre com o horário de hoje e da semana, o almoço, o feriado e o fechamento;
   - "Agendar" e "Agendar este serviço" num salão real: "Em breve"; num salão de
     demonstração aberto por um agendamento de demonstração: o fluxo da spec 002;
   - links ruins: um endereço que não existe, um serviço pausado, uma profissional
     desativada, uma foto tirada do ar (com `takedown --env local`): estado claro com saída;
   - fonte do aparelho em 2× e leitor de tela nas mesmas telas;
   - sem internet e com o banco parado: as telas de sem internet e de erro, nunca "sem
     resultado".
4. Com `HORELIA_REAL_DATA` `false`: o app igual ao da spec 002.

### Ponta a ponta

Patrol (ADR-0026) contra a pilha local com a planilha importada: os cenários de
[contracts/app.md](contracts/app.md#testes-do-app), com a localização concedida e negada.

### Mapa

Com a chave da plataforma no `config/dev.json` (item 11 da lista do dono): a troca para o
mapa mostra os mesmos salões nos lugares reais, o pino tocado em ameixa com o cartão
embaixo, "Buscar nesta área" refazendo a busca, e o salão que atende em casa no ponto
arredondado. Sem a chave: a troca não aparece.

## 7. Na nuvem, depois do push (o dono)

Quem aplica as migrations é o CI, depois de os testes passarem; o Claude nunca aplica nem
importa na nuvem.

1. No GitHub, a execução da `main` verde, com o job `migrations` listando as migrations
   C1 a C11.
2. No painel do Supabase: as tabelas novas com RLS ligada; os buckets `catalog-media`
   (público) e `catalog-held` (privado); "Exposed schemas" sem `private`; Advisors →
   Security sem erro novo.
3. Importar um salão de teste ("Teste · Studio Bela Flor") com `--env stg`, entrando com o
   código que chega ao seu e-mail.
4. No celular, com o APK `stg` ou o `flutter run` do `dev`: abrir o salão pelo endereço
   (aprovado e fora da busca), conferir com a "dona" e rodar `publish`. O salão aparece na
   busca.
5. **SC-006**: mudar um preço e pausar um serviço na planilha, importar de novo, reabrir a
   tela: a mudança aparece na próxima abertura, dentro de 60 s.
6. **SC-009**: copiar o endereço de uma foto do portfólio, tirar do ar com `takedown` e
   abrir o endereço de novo: deixa de abrir (no máximo depois de 1 hora de cache, bem
   antes das 24 horas). `restore` e a foto volta.
7. **SC-005**: num aparelho intermediário, no 4G, abrir o Descobrir e o perfil dez vezes
   cada e anotar o tempo até a lista e o topo aparecerem; 95% em até 2 s.
8. **SC-011**: depois do roteiro, conferir no Sentry e no PostHog que nenhum evento traz
   latitude, longitude, o texto da busca ou dado da conta de uma profissional.

O seed não vai para a nuvem.

## 8. O que ainda não dá para ver

- Agendar de verdade, o próximo horário livre e os filtros "Horário hoje" e "Quando": spec
  005.
- Nota, avaliações e favoritos de verdade: specs próprias.
- As telas do app Negócios: Fase 4. Até lá, o salão muda pela importação.
- O mapa, se a conta do Google Cloud não estiver pronta (Q11).
