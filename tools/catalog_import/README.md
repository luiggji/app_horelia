# catalog_import

A ferramenta do admin para importar o catálogo de um salão no beta, a partir da planilha
que a dona preenche (spec 004, US-025; [contrato](../../specs/004-catalogo-e-equipe/contracts/import.md);
ADR-0028). A partir da spec 007, também decide os pedidos de análise de avaliações
(US-076; [contrato](../../specs/007-favoritos-e-avaliacoes/contracts/rpc-salao-e-admin.md#admin-linha-de-comando-no-beta)).
Roda só na máquina do admin e nunca vai para uma loja.

- Entra com a conta de admin pelo **código de 6 dígitos por e-mail** (ADR-0011) e usa só o
  endereço e a **chave publicável** do projeto, lidos de `apps/cliente/config/<env>.json`
  (o mesmo arquivo do app, fora do git) ou de `HORELIA_SUPABASE_URL` e
  `HORELIA_SUPABASE_PUBLISHABLE_KEY`. Recusa chave secreta (`sb_secret_...` ou JWT do
  `service_role`) e não aceita token por parâmetro: na nuvem, só quem lê o e-mail do admin
  importa. A sessão fica só na memória e termina no fim do comando.
- Tudo o que muda passa pelas funções do banco do admin (`admin_import_catalog`,
  `admin_plan_media_reconcile`...), com as mesmas regras das funções da dona, e os arquivos
  pelas políticas do Storage.

## Comandos

Rode dentro de `tools/catalog_import` (`fvm dart run bin/catalog.dart <comando>`):

| Comando | Faz |
|---|---|
| `template [--out catalogo-horelia.xlsx]` | gera o modelo, com as listas de escolha, a aba "Listas" (categorias e tipos da Horélia) e a aba "Como preencher" |
| `check --sheet <arquivo> --photos <pasta>` | só confere a planilha e as fotos, sem entrar no banco; lista cada erro com aba, linha e coluna |
| `import --env <env> --sheet <arquivo> --photos <pasta> [--submit] [--email <admin>]` | confere, envia só as fotos novas, chama `admin_import_catalog` para cada salão (tudo ou nada) e apaga os arquivos que o banco diz que foram substituídos; com `--submit`, envia para análise |
| `list --env <env> --slug <endereço>` | mostra o salão para a conferência com a dona: dados, serviços com opções e adicionais, equipe, horário, fotos e se já aparece no app |
| `plan --env <env> --slug <endereço> --plan <botao\|flor\|buque\|jardim>` | define o plano (`admin_set_establishment_plan`) |
| `approve --env <env> --slug <endereço>` | aprova o salão em análise (`approve_establishment`) |
| `publish --env <env> --slug <endereço> --reason <texto> [--off]` | liga (ou desliga) "aparecer na busca" em nome da dona (`admin_set_listed`) |
| `takedown --env <env> (--photo <id> \| --service <id>) --reason <texto>` | tira do ar e, na foto, move as duas versões para `catalog-held` |
| `restore --env <env> (--photo <id> \| --service <id>)` | devolve; a foto volta para `catalog-media` (ou é apagada, se a dona publicou outra no lugar) |
| `reviews --env <env> [--status open\|upheld\|dismissed]` | spec 007: lista os pedidos de análise (abertos, por padrão) com o salão, o motivo, a avaliação e as fotos (`admin_list_review_reports`) |
| `takedown --env <env> (--review <id> \| --review-photo <id>) --reason <texto>` | spec 007: tira a avaliação do ar (`admin_take_down_review`) ou só a foto (`admin_take_down_review_photo`, e move as duas versões de `review-media` para `review-held`); o pedido aberto fecha como mantido |
| `restore --env <env> (--review <id> \| --review-photo <id>)` | spec 007: devolve a avaliação (volta ao ar, ou fica como substituída se ela já tem outra no salão) ou a foto (volta para `review-media`) |
| `dismiss --env <env> --report <id> --reason <texto>` | spec 007: recusa o pedido; a avaliação continua no ar e o salão vê a decisão (`admin_dismiss_review_report`) |
| `reconcile --env <env> [--yes] [--older-than 60]` | pede o plano a `admin_plan_media_reconcile` e apaga sobras (arquivo sem foto há mais de uma hora, salão encerrado, foto excluída), guarda em `catalog-held` o que foi tirado do ar, devolve o que voltou e avisa o arquivo que falta |
| `niche-images --env <env> --folder <pasta>` | envia `<código>.jpg` de cada nicho para `niches/` e grava o caminho |

`--env` é `local` (a pilha da CLI) ou `stg` (o projeto da nuvem). O Claude nunca roda
contra `stg`: o código chega só ao e-mail do dono.

O `reconcile` roda depois de cada importação e de cada moderação, e ao menos uma vez por
dia enquanto houver salões no beta: é ele que cumpre o prazo de 24 horas do FR-037 para os
arquivos que ficaram para trás.

## Avaliações (spec 007)

Os pedidos de análise chegam do Horélia Negócios: a dona ou a gerência escolhe um dos seis
motivos da US-076 (ofensa, dado pessoal, propaganda, foto imprópria, não é deste lugar,
outro) e a avaliação continua no ar até a decisão.

- **Quem analisa e em quanto tempo:** a definir pelo dono (T005 da spec 007), junto com as
  regras de conteúdo que entram nos termos de uso. A sugestão da spec é o próprio dono, em
  até 2 dias úteis. Até a decisão do dono, rode `reviews` ao menos uma vez por dia útil.
- **Decidir:** `reviews --env stg` mostra cada pedido aberto. Depois, um de três:
  `takedown --review` (a avaliação sai do ar e da nota), `takedown --review-photo` (só a
  foto sai; a avaliação fica) ou `dismiss --report` (fica tudo no ar). `restore` desfaz um
  `takedown`.
- **O motivo da decisão** tem de 10 a 300 caracteres (a ferramenta confere antes de entrar,
  e o banco confere de novo). A autora lê o motivo no cartão de Anteriores, e o salão vê a
  decisão na lista de avaliações: escreva sem dado pessoal e sem repetir o texto dela.
- **Texto da cliente:** `reviews` mostra o texto e as fotos só na tela do admin, para
  decidir. A ferramenta não grava arquivo nem log, e os outros comandos não mostram o texto.
  Não copie o texto para chat, planilha ou e-mail.
- **Fotos:** o `review-media` é público (o endereço não leva conta nem salão), e a foto tirada
  do ar vai para o `review-held`, privado, para o endereço público parar de servir. Mover de
  novo uma foto já movida não dá erro. O `reconcile` cuida só dos baldes do catálogo: os
  arquivos de avaliação que sobram saem pela fila do banco e pela `account-cleanup`
  (`supabase/README.md`, "Favoritos e avaliações").
- **Nenhum aviso** sai para a autora nem para o salão por esses comandos: o cartão dela e a
  lista do salão bastam nesta fatia.

O que a ferramenta espera do banco da spec 007 (migration 6 e os buckets da migration 3):

| Objeto | Chamado com | Responde |
|---|---|---|
| `admin_list_review_reports` | `p_status` | a lista (ou `{ "reports": [...] }`); cada pedido com `id`, `reason`, `note`, `created_at`, `decided_at`, `decision_reason`, `establishment` (`id`, `slug`, `name`) e `review` (`id`, `status`, `rating`, `published_at`, `body`, `photos` com `id`, `url` ou `small_url` e `taken_down`), ou `review` nulo quando a autora apagou |
| `admin_take_down_review`, `admin_restore_review` | `p_review_id` (e `p_reason`) | na devolução, `status` (`published` ou `replaced`), se houver |
| `admin_take_down_review_photo`, `admin_restore_review_photo` | `p_photo_id` (e `p_reason`) | `path` da foto (`<uuid>.jpg`), no topo ou dentro de `photo`: as tabelas de avaliação não têm GRANT, então o caminho só chega pela função |
| `admin_dismiss_review_report` | `p_report_id`, `p_reason` | — |
| buckets `review-media` e `review-held` | `select`, `insert` e `delete` do admin | — |

Sem o banco da spec 007 (por exemplo, na nuvem antes de ele chegar), os comandos novos
terminam com o erro do banco e não mudam nada.

## A planilha e as fotos

- Uma linha na aba "Salão" por salão. Com mais de um salão no mesmo arquivo, as outras
  abas dizem de qual salão é cada linha na coluna `salao` (o endereço web); com um só, a
  coluna fica vazia.
- As colunas são lidas pelo nome (acento, maiúscula e hífen não importam; "E-mail da dona"
  vale `email_da_dona`), em qualquer ordem. Linha vazia é pulada. Preço `120,00`,
  `R$ 1.200,50` ou número; duração `90`, `1h30`, `1h`; hora `9:00`, `09:00` ou `9h`; data
  `25/12/2026`, `2026-12-25` ou célula de data.
- As abas que citam fotos ("Salão", "Serviços", "Equipe" e "Fotos") trazem no topo a
  declaração de autorização (versão `2026-11`); o cabeçalho fica na linha 2. Toda foto
  publicada precisa do `sim` na coluna da declaração (`autorizacao_logo`,
  `autorizacao_capa`, `autorizacao_foto` ou `autorizacao`; decisão do dono em 26/11/2026).
- Fotos: JPEG, PNG ou WebP de até 15 MB, com os nomes que a planilha cita, numa pasta só
  (nome com pasta, como `../x.jpg`, é recusado). HEIC é recusado com a orientação. A
  ferramenta aplica a orientação, tira todos os metadados (a localização do celular não vai
  a público), gera as versões de 2.048 px e 800 px em JPEG 4:2:0 (qualidade 82 e 80, menor
  se uma versão passar dos 5 MB do bucket) e guarda o SHA-256 da origem: a mesma foto não é
  enviada de novo. Cada arquivo novo tem nome aleatório (uuid versão 4).
- Se o banco recusar um salão, a ferramenta apaga o que acabou de enviar e mostra todos os
  erros com aba e linha; os outros salões do arquivo seguem.

## Pilha local (ponta a ponta)

1. `npx supabase start` e `npx supabase db reset` na raiz; depois, no SQL da pilha local,
   `select private.bootstrap_platform_admin('admin.local@horelia.test');` (a conta de admin
   de teste do seed).
2. Crie `apps/cliente/config/local.json` com o `API_URL` e a `PUBLISHABLE_KEY` que o
   `npx supabase status` mostra (chave local, não é segredo; o arquivo fica fora do git):

   ```json
   { "SUPABASE_URL": "http://127.0.0.1:54321", "SUPABASE_PUBLISHABLE_KEY": "sb_publishable_..." }
   ```

3. O código chega no Mailpit da CLI (`http://127.0.0.1:54324`) quando o modelo de e-mail
   com o código da spec 003 está na pilha (`supabase/templates/access-code.html`).
4. Com a planilha de exemplo dos três salões da demonstração:

   ```bash
   fvm dart run bin/catalog.dart check --sheet test/fixtures/demonstracao.xlsx --photos ../../apps/cliente/assets/demo
   fvm dart run bin/catalog.dart import --env local --sheet test/fixtures/demonstracao.xlsx --photos ../../apps/cliente/assets/demo --submit
   fvm dart run bin/catalog.dart approve --env local --slug exemplo-bela-flor
   fvm dart run bin/catalog.dart list --env local --slug exemplo-bela-flor
   fvm dart run bin/catalog.dart import --env local --sheet test/fixtures/demonstracao-corrigida.xlsx --photos ../../apps/cliente/assets/demo
   fvm dart run bin/catalog.dart reconcile --env local
   fvm dart run bin/catalog.dart publish --env local --slug exemplo-bela-flor --reason "Confirmado pela dona"
   ```

   Os endereços são `exemplo-bela-flor`, `exemplo-dalia` e `exemplo-iris`: os da
   demonstração (`studio-bela-flor`...) o app manda para os dados de demonstração, e os
   do seed (`teste-studio-bela-flor`...) foram criados fora da importação, que não os toma
   (`establishment_not_imported`).

## Testes

```bash
fvm dart test            # leitura, erros, fotos, documento, importação, conferência e avaliações, sem banco
fvm dart analyze --fatal-infos
fvm dart run tool/make_fixtures.dart   # refaz as planilhas de test/fixtures
```

As planilhas de `test/fixtures` saem de `tool/make_fixtures.dart`: `demonstracao.xlsx`
(completa), `demonstracao-corrigida.xlsx` (um serviço a menos, um preço trocado, uma
profissional a menos) e `demonstracao-com-erros.xlsx` (preço vazio num serviço fixo, uma
faixa invertida e uma foto que falta). Os testes geram fotos pequenas numa pasta
temporária, sem depender das fotos de demonstração do app.
