# Quickstart: como provar favoritos e avaliações

Roteiro de validação da spec 007: o que rodar, onde e o que esperar. As regras estão em
[data-model.md](data-model.md) e [contracts/](contracts/); aqui só os passos.

## 1. Pré-requisitos

- Specs 001, 003, 004 e 005 na base, e as migrations da spec 006
  (`20261201120000` a `20261201120300`) antes das desta spec
  ([avisos.md](contracts/avisos.md#se-a-spec-006-ainda-não-estiver-no-ar)).
- Node 22.12+ e `npm install` na raiz; Flutter do `.fvmrc`, `melos bootstrap`,
  `melos run gen`; Deno 2 para as functions.
- Docker para a pilha local. Na sessão do Claude: `dockerd` e
  `SUPABASE_INTERNAL_IMAGE_REGISTRY=docker.io`. Sem Docker, a prova do banco fica com o CI, e
  isso é avisado no relatório (`CLAUDE.md`, seção 5).

## 2. Banco local

```bash
npx supabase db start
npx supabase db reset                 # migrations até a 007 e o seed
npx supabase test db                  # pgTAP: 150 a 159 e os ampliados
npx supabase db lint --schema public,private --fail-on error
supabase/tests/fixtures/generate.sh   # refaz as respostas de exemplo, incluindo as da 007
supabase/tests/concurrency/run.sh     # inclui "10 envios do mesmo atendimento"
```

Esperado: tudo verde. O seed ganha, só no banco local: no Studio Bela Flor, uma cliente de
teste com um atendimento concluído há 2 dias (pode avaliar), um há 40 dias (prazo vencido) e
um marcado como "faltou"; 5 avaliações de exemplo com destaques, uma com foto de exemplo e uma
com resposta; no Ateliê Íris, 2 avaliações (abaixo da regra das 3).

## 3. O que cada arquivo pgTAP prova

O detalhe está em [policies.md](contracts/policies.md#o-que-o-pgtap-prova). Em uma linha:

| Arquivo | Prova |
|---|---|
| `150_favorites` | guardar, tirar, limite, lugar fora do ar, isolamento por conta, salão não vê quem favoritou |
| `151_review_submit` | cada recusa e o prazo de 30 dias no fuso do salão (SC-001) |
| `152_review_lifecycle` | substituir, apagar, "faltou" e a volta, colunas congeladas |
| `153_review_photos` | bucket, conferência dos arquivos, declaração, fila de limpeza |
| `154_public_reviews` | leitura pública sem a autora, regra das 3, filtros, páginas |
| `155_search_rating` | "Melhor avaliados", nota mínima, relevância, `is_favorite` |
| `156_review_replies` | quem responde, isolamento entre salões, aviso único |
| `157_review_moderation` | pedido, decisão do admin, histórico |
| `158_review_notices` | convite e resposta na fila, preferências, push e e-mail |
| `159_review_account_effects` | exclusão, resumo, cópia, quadro da loja (SC-008) |

## 4. Functions

```bash
cd supabase/functions
deno fmt --check && deno lint
deno check --frozen */index.ts
deno test --frozen --allow-env
```

Esperado: o passo das fotos da `account-cleanup` apaga as duas versões, trata "já não existe"
como apagado, guarda o código curto quando falha e não repete o que já foi feito; a
`dispatch-notifications` monta o e-mail do convite e nunca cria envio de fora para
`review_replied`.

## 5. Ponta a ponta

Patrol no emulador Android contra a pilha local (passo a passo em
`apps/cliente/integration_test/README.md`), e o Negócios no Chrome.

| Cenário | Passos | Esperado |
|---|---|---|
| E40 favoritos em dois aparelhos | entrar, favoritar dois lugares (Descobrir e perfil), fechar o app, abrir de novo; apagar os dados do app e entrar com a mesma conta | os dois na aba Favoritos com "2 lugares" e corações cheios nas três telas; tirar um mostra "Desfazer" |
| E41 convidada favorita | como convidada, coração no perfil, entrar com código por e-mail (Mailpit) | volta ao perfil com o coração cheio; voltar não passa pelo login |
| E42 avaliar com foto | concluir um atendimento pelo SQL do servidor auxiliar, abrir Anteriores, "Avaliar", 5 estrelas, dois destaques, texto, uma foto, declaração, enviar | "Você avaliou" com 5; a avaliação no topo da aba Avaliações com a foto; no Ateliê Íris a média continua escondida |
| E43 links ruins | abrir `/appointments/<id>/review` de um atendimento de outra conta e de um com prazo vencido | "Não encontramos este atendimento" e "O prazo para avaliar este atendimento terminou", cada um com saída |
| E44 resposta do salão | no Chrome, dona entra no Negócios, "Avaliações", responde; no emulador, abre a aba e a lista de notificações | a resposta embaixo da avaliação; o aviso "O Studio Bela Flor respondeu à sua avaliação" abre a aba |

## 6. No celular Android

Com o build `stg` instalado pelo teste interno do Google Play (o quadro da loja só aparece com
o app vindo da loja):

1. Favoritar no celular e conferir na prévia web com a mesma conta.
2. Pedir a um salão de teste que marque um atendimento seu como concluído; conferir o "Como
   foi?" cerca de 2 horas depois do fim (lista, e-mail e, com o push da 006 ligado, a
   notificação) e que o toque abre a CLI-44.
3. Avaliar com duas fotos da câmera e da galeria; negar a câmera uma vez e conferir a
   explicação.
4. Enviar com nota 5 e ver o quadro do Google Play (ou nada, se o Android decidir não mostrar).
   Avaliar outro salão no mesmo dia com nota 5: o quadro não é pedido de novo.
5. Desligar "Como foi o atendimento" na CLI-62 e conferir que o próximo convite só aparece na
   lista.
6. Excluir uma conta de teste com avaliação com foto: a avaliação aparece como "Cliente da
   Horélia", sem foto, e o arquivo some do Storage em até 24 horas.

## 7. Na nuvem

Igual às specs anteriores: o orquestrador leva para a `main` só com a cadeia verde no local; o
`main.yml` aplica as migrations e publica as functions no projeto único (ADR-0021). O Claude
nunca aplica migration na nuvem.

Depois do deploy, o dono confere no SQL Editor:

```sql
select count(*) from public.reviews;                                 -- 0 nos salões reais
select * from private.notification_channels;                         -- canais como estavam
select id, public from storage.buckets where id like 'review-%';     -- review-media (true), review-held (false)
```

Nenhuma chave nova é necessária. O quadro da loja só funciona com o app no teste interno do
Play.
