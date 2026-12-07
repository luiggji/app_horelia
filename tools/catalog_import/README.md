# catalog_import

A ferramenta do admin para importar o catálogo de um salão no beta, a partir da planilha
que a dona preenche (spec 004, US-025; [contrato](../../specs/004-catalogo-e-equipe/contracts/import.md);
ADR-0028). A partir da spec 007, também decide os pedidos de análise de avaliações
(US-076; [contrato](../../specs/007-favoritos-e-avaliacoes/contracts/rpc-salao-e-admin.md#admin-linha-de-comando-no-beta)).
Desde a spec 009, não desfaz em silêncio o que o salão mudou pelo Horélia Negócios (US-099;
[contrato](../../specs/009-negocios-catalogo-e-equipe/contracts/rpc.md#5-ferramenta-do-admin)).
Na spec 010, ganha o segundo fator do admin e a verificação de entrada, cria o rascunho do
salão com o convite de dona e cuida do plano, do teste e dos termos (US-100, US-104;
[contrato](../../specs/010-negocios-acesso-e-publicacao/contracts/app.md#ferramenta-do-admin-toolscatalog_import)).
Roda só na máquina do admin e nunca vai para uma loja.

- Entra com a conta de admin pelo **código de 6 dígitos por e-mail** (ADR-0011), com o
  **token da verificação de entrada** colado (Turnstile, ADR-0039) e o **código do app
  autenticador** (segundo fator, ADR-0038; veja [Entrada e segundo fator](#entrada-e-segundo-fator-spec-010)).
  Usa só o endereço e a **chave publicável** do projeto, lidos de
  `apps/cliente/config/<env>.json` (o mesmo arquivo do app, fora do git) ou de
  `HORELIA_SUPABASE_URL` e `HORELIA_SUPABASE_PUBLISHABLE_KEY`. Recusa chave secreta
  (`sb_secret_...` ou JWT do `service_role`) e não aceita token por parâmetro: na nuvem, só
  quem lê o e-mail do admin e tem o celular dele age como admin. A sessão fica só na memória
  e termina no fim do comando.
- Tudo o que muda passa pelas funções do banco do admin (`admin_import_salon_catalog`,
  `admin_plan_media_reconcile`...), com as mesmas regras das funções da dona, e os arquivos
  pelas políticas do Storage.

## Comandos

Rode dentro de `tools/catalog_import` (`fvm dart run bin/catalog.dart <comando>`):

| Comando | Faz |
|---|---|
| `template [--out catalogo-horelia.xlsx]` | gera o modelo, com as listas de escolha, a aba "Listas" (categorias e tipos da Horélia) e a aba "Como preencher" |
| `check --sheet <arquivo> --photos <pasta> [--env <env>] [--email <admin>]` | confere a planilha e as fotos e lista cada erro com aba, linha e coluna; sem `--env`, não entra no banco. Com `--env`, pergunta a `admin_get_import_state` por cada salão e avisa o que já edita pelo Negócios (e o que a importação vai recusar) |
| `login --env <env> [--email <admin>]` | spec 010: só confere a entrada (token da verificação, código do e-mail e código do app); todo comando entra do mesmo jeito |
| `mfa enroll --env <env> [--email <admin>]` | spec 010: cria o segundo fator do admin; mostra a chave e o endereço `otpauth://` para o app autenticador, confirma com um código do app (`second-step /verify`) e mostra os 10 códigos de recuperação **uma vez** (`create_recovery_codes`) |
| `mfa reset --env <env> --email <pessoa> --reason <texto>` | spec 010: zera o segundo fator de uma pessoa depois de conferir quem ela é fora do app (`admin_reset_second_factor` e `second-step /admin-reset`); ela recebe o aviso por e-mail. O e-mail do admin é perguntado na entrada |
| `salon create --env <env> --name <nome> --kind <salon\|studio\|clinic\|solo\|home_service> --owner-email <e-mail>` | spec 010: cria o rascunho sem dona e manda o convite de dona (`admin_create_establishment_draft`); o resto a dona preenche no Negócios. O token do link do convite não aparece na tela |
| `salon invite-owner --env <env> --slug <endereço> --email <dona>` | spec 010: convida a dona de um rascunho criado pela importação (`admin_invite_owner`). O e-mail do admin é perguntado na entrada |
| `salon set-location --env <env> --slug <endereço> --lat <graus> --lng <graus> --reason <texto>` | spec 010, escolha P1-A: põe o ponto do salão no mapa enquanto o mapa do Negócios está desligado (`admin_set_establishment_location`) |
| `import --env <env> --sheet <arquivo> --photos <pasta> [--replace-salon-edits] [--email <admin>]` | confere, envia só as fotos novas, chama `admin_import_salon_catalog` para cada salão (tudo ou nada) e apaga os arquivos que o banco diz que foram substituídos; com `--replace-salon-edits`, substitui o que o salão mudou pelo Negócios (veja abaixo). O `--submit` saiu na spec 010: quem envia para análise é a dona, e a ferramenta para com esse aviso |
| `list --env <env> --slug <endereço>` | mostra o salão para a conferência com a dona: dados, dona, serviços com opções e adicionais, equipe, horário, fotos e se já aparece no app; avisa quando o mesmo CPF ou CNPJ está em outro salão (`get_establishment_review`, spec 010, FR-057) |
| `plan set --env <env> --slug <endereço> --plan <botao\|flor\|buque\|jardim>` | muda o plano, sem mexer no teste (`admin_set_establishment_plan`); até a spec 009 era só `plan` |
| `plan activate --env <env> --slug <endereço> --plan <código>` | spec 010: ativa o plano e o teste de 30 dias termina (`admin_activate_plan`) |
| `trial extend --env <env> --slug <endereço> --days <dias> --reason <texto>` | spec 010: estende o teste de 30 dias (`admin_extend_trial`) |
| `terms publish --env <env> --kind <terms\|privacy\|establishment_terms> --version <versão> --summary <texto>` | spec 010: publica uma versão nova dos termos (`admin_publish_legal_version`); a partir daí, o aceite é pedido. Só com a página do texto no ar |
| `approve --env <env> --slug <endereço>` | aprova o salão em análise (`approve_establishment`), mostrando antes a dona e o aviso do mesmo documento em outro salão |
| `publish --env <env> --slug <endereço> --reason <texto> --off` | tira o salão da busca por moderação, com motivo (`admin_set_listed`). Desde a spec 010 (FR-003), ligar "aparecer na busca" é só da dona, pelo Negócios: sem `--off`, a ferramenta para com esse aviso |
| `takedown --env <env> (--photo <id> \| --service <id>) --reason <texto>` | tira do ar e, na foto, move as duas versões para `catalog-held` |
| `restore --env <env> (--photo <id> \| --service <id>)` | devolve; a foto volta para `catalog-media` (ou é apagada, se a dona publicou outra no lugar) |
| `reviews --env <env> [--status open\|upheld\|dismissed]` | spec 007: lista os pedidos de análise (abertos, por padrão) com o salão, o motivo, a avaliação e as fotos (`admin_list_review_reports`) |
| `takedown --env <env> (--review <id> \| --review-photo <id>) --reason <texto>` | spec 007: tira a avaliação do ar (`admin_take_down_review`) ou só a foto (`admin_take_down_review_photo`; nada se move, a leitura do bucket privado fecha as duas versões); o pedido aberto do salão fecha como mantido |
| `restore --env <env> (--review <id> \| --review-photo <id>)` | spec 007: devolve a avaliação (volta ao ar, ou fica como substituída se ela já tem outra no salão) ou a foto (a leitura volta) |
| `dismiss --env <env> --report <id> --reason <texto>` | spec 007: recusa o pedido (ou fecha a entrada do sistema); a avaliação fica como está e o salão vê a decisão (`admin_dismiss_review_report`) |
| `reconcile --env <env> [--yes] [--older-than 60]` | pede o plano a `admin_plan_media_reconcile` e apaga sobras (arquivo sem foto há mais de uma hora, salão encerrado, foto excluída), guarda em `catalog-held` o que foi tirado do ar, devolve o que voltou e avisa o arquivo que falta |
| `niche-images --env <env> --folder <pasta>` | envia `<código>.jpg` de cada nicho para `niches/` e grava o caminho |

`--env` é `local` (a pilha da CLI) ou `stg` (o projeto da nuvem). O Claude nunca roda
contra `stg`: o código chega só ao e-mail do dono.

O `reconcile` roda depois de cada importação e de cada moderação, e ao menos uma vez por
dia enquanto houver salões no beta: é ele que cumpre o prazo de 24 horas do FR-037 para os
arquivos que ficaram para trás.

## Entrada e segundo fator (spec 010)

Todo comando com `--env` entra assim, nesta ordem (US-104, FR-027 e FR-030):

1. **E-mail do admin** (`--email` ou a pergunta).
2. **Token da verificação de entrada**, quando o projeto tem a página e a chave do Turnstile:
   `TURNSTILE_PAGE_URL` e `TURNSTILE_SITE_KEY` do `apps/cliente/config/<env>.json` (ou
   `HORELIA_TURNSTILE_PAGE_URL` e `HORELIA_TURNSTILE_SITE_KEY`). A ferramenta abre
   `<TURNSTILE_PAGE_URL>?sitekey=<chave>` no navegador do computador; a página mostra o token
   para copiar no terminal (vale 5 minutos e uma vez). Sem a página ou sem a chave (antes da
   publicação do Negócios), o código sai sem token, como no app.
3. **Código de 6 dígitos** do e-mail.
4. **Código do app autenticador**, pela função `second-step /verify`, que confere a trava
   (5 erros seguidos travam por 15 minutos) e devolve a sessão com o segundo passo (`aal2`).
   A ferramenta pergunta até 3 vezes; travada, para e diz até quando. Uma resposta que não
   tem 6 dígitos vale como **código de recuperação** (`second-step /recover`): ele é gasto, o
   fator sai da conta e a ferramenta pede `mfa enroll` para criar outro.

Conta sem o segundo fator entra com um aviso: quem decide é o banco. Com a trava
`admin_second_step` desligada, as ações de admin passam; ligada, o banco recusa toda ação de
admin sem o segundo passo, também pela ferramenta. A ordem é: `mfa enroll`, guardar os
códigos de recuperação fora do computador e só então o dono liga a trava no SQL Editor
(T122). O `mfa enroll` entra sem pedir o papel de admin e recusa conta que já tem o fator
(para trocar de celular, use um código de recuperação no login e rode `mfa enroll` de novo).

A chave do fator, o endereço `otpauth://` e os códigos de recuperação aparecem só na tela,
uma vez; a ferramenta não grava arquivo nem registro.

## Salão que já edita pelo Negócios (spec 009)

A importação é para a primeira carga de um salão novo. Depois que a dona passa a mudar
serviços, preços, equipe ou horários pelo Horélia Negócios, uma planilha antiga desfaria o
que ela arrumou. Por isso (FR-045, escolha 8 do dono):

- **Sem a opção**, o salão que mudou alguma coisa pelo Negócios depois da última importação
  **para antes de subir as fotos** (nada vai para o Storage nem para o banco) e a ferramenta
  mostra:

  ```text
  exemplo-iris: nada foi gravado. O salão edita pelo Negócios desde 12/12/2026. Para substituir, rode de novo com --replace-salon-edits.
  ```

  Os outros salões do mesmo arquivo seguem. Se a dona editar entre a leitura e a gravação, o
  banco recusa com `salon_edited_since_import` e a mesma mensagem, e a ferramenta apaga as
  fotos que acabou de enviar.
- **Com `--replace-salon-edits`**, a importação grava como na spec 004, por cima do que o
  salão mudou, e o banco registra a substituição no histórico (`catalog_import.applied`, com
  quem fez e quando). Use só depois de combinar com a dona: o normal, quando o salão já
  edita sozinho, é ela mesma mudar pelo Negócios.
- **Antes de importar**, `check --env <env>` avisa quais salões da planilha já editam.
- A data é o dia em Brasília da última mudança feita pelo Negócios
  (`admin_get_import_state.salon_edited_at`).

O resumo de cada salão, além das contagens da spec 004, traz `time_off_released` e
`blocks_released`: as folgas e os bloqueios futuros que deixaram de valer porque a
profissional saiu da planilha e foi desativada (FR-046). Como as outras contagens, só
aparecem quando não são zero. Quando substituiu, vem uma linha a mais:

```text
exemplo-iris: atualizado: services_updated 1, time_off_released 2; 0 foto(s) enviada(s), 0 arquivo(s) substituído(s) apagado(s).
  substituiu o que o salão mudou pelo Negócios desde 12/12/2026 (fica no histórico).
```

| Função | Chamada com | Responde |
|---|---|---|
| `admin_get_import_state` | `p_slug` | o estado da spec 004 e `salon_edited_at` (ou `null`) |
| `admin_import_salon_catalog` | `p_document`, `p_submit`, `p_replace_salon_edits` | a resposta da `admin_import_catalog` da spec 004, com `time_off_released`, `blocks_released` e, quando substituiu, `replaced_salon_edits: true` e `salon_edited_at` no `summary`; recusa `salon_edited_since_import` com o detalhe `{"salon_edited_at": "…"}` |

A ferramenta não chama mais a `admin_import_catalog`, que perde o `execute` de
`authenticated` na migration da trava (spec 009, migration 5 do plano).

## Avaliações (spec 007)

Os pedidos de análise chegam do Horélia Negócios: a dona ou a gerência escolhe um dos seis
motivos da US-076 e a avaliação continua no ar até a decisão:

| Motivo (`reason`) | Na tela da ferramenta |
|---|---|
| `offensive` | ofensa |
| `personal_data` | dado pessoal |
| `advertising` | propaganda |
| `inappropriate_photo` | foto imprópria |
| `wrong_place` | não é deste lugar |
| `other` | outro (o salão escreve um recado de 10 a 300 caracteres) |

Há também a **entrada do sistema** (`source: system`, motivo `no_show_after_review`, sem
quem pediu e sem recado): o banco a abre quando o salão marca "faltou" num atendimento cuja
avaliação já está no ar, e a fecha sozinho se o salão corrigir. Nenhum salão escolhe esse
motivo (o banco recusa com `invalid_request`). A ferramenta mostra a origem de cada pedido
(`origem: salão` ou `origem: sistema`).

- **Quem analisa e em quanto tempo:** o dono, em até 2 dias úteis a partir do pedido, com os
  seis motivos acima como critério (decisão do dono, 02/12/2026). Rode `reviews` ao menos
  uma vez por dia útil.
- **Decidir:** `reviews --env stg` mostra cada pedido aberto. Depois, um de três:
  `takedown --review` (a avaliação sai do ar e da nota), `takedown --review-photo` (só a
  foto sai; a avaliação fica) ou `dismiss --report` (fica tudo como está). `restore` desfaz
  um `takedown`; a decisão do pedido continua registrada.
- **Depois de um `dismiss`**, o salão não pede de novo sobre a mesma avaliação (o banco
  recusa com `report_already_decided`); uma avaliação nova que substituiu a antiga é outra e
  pode ser pedida. Fechar a entrada do sistema com `dismiss` não trava o salão.
- **O motivo da decisão** tem de 10 a 300 caracteres (a ferramenta confere antes de entrar,
  e o banco confere de novo). A autora lê o motivo no cartão de Anteriores, e o salão vê a
  decisão na lista de avaliações: escreva sem dado pessoal e sem repetir o texto dela.
- **Texto da cliente:** `reviews` mostra o texto e as fotos só na tela do admin, para
  decidir. A ferramenta não grava arquivo nem log, e os outros comandos não mostram o texto.
  Não copie o texto para chat, planilha ou e-mail.
- **Fotos:** ficam no bucket privado `review-media` (`path` e `small_path`). A ferramenta não
  move arquivo: tirar a foto do ar só marca a foto no banco, e a regra de leitura do bucket
  (`public.can_read_review_media`) deixa de servir as duas versões na hora; `restore` abre
  de novo. Repetir o comando numa foto já tirada do ar não dá erro. O `reconcile` cuida só
  dos baldes do catálogo: os arquivos de avaliação que sobram saem pela fila do banco e pela
  `account-cleanup` (`supabase/README.md`, "Favoritos e avaliações").
- **Resposta do salão:** quando a conta da autora foi excluída, a resposta não sai em
  nenhuma leitura pública (`reply.public: false`, `not_public_reason:
  author_account_deleted`); o `restore` avisa quando é o caso.
- **Nenhum aviso** sai para a autora nem para o salão por esses comandos: o cartão dela e a
  lista do salão bastam nesta fatia.

Exemplos:

```bash
fvm dart run bin/catalog.dart reviews --env stg
fvm dart run bin/catalog.dart reviews --env stg --status dismissed
fvm dart run bin/catalog.dart takedown --env stg --review <id> --reason "Ofende a profissional pelo nome"
fvm dart run bin/catalog.dart takedown --env stg --review-photo <id> --reason "Foto mostra o rosto de outra cliente"
fvm dart run bin/catalog.dart restore --env stg --review <id>
fvm dart run bin/catalog.dart restore --env stg --review-photo <id>
fvm dart run bin/catalog.dart dismiss --env stg --report <id> --reason "Crítica dura, mas sem ofensa nem dado pessoal"
```

O que a ferramenta espera do banco da spec 007
(`supabase/migrations/20261202120500_add_review_replies_and_reports.sql`):

| Função | Chamada com | Responde |
|---|---|---|
| `admin_list_review_reports` | `p_status` | a lista de pedidos, os mais antigos primeiro; cada um com `id`, `establishment` (`id`, `slug`, `name`), `reason`, `source` (`salon` ou `system`), `note`, `status`, `created_at`, `decided_at`, `decision_reason` e `review` (`id`, `status`, `rating`, `body`, `author_name`, `published_at`, `photos` com `id`, `path`, `small_path` e `taken_down`), ou `review` nulo quando a autora apagou |
| `admin_take_down_review`, `admin_restore_review` | `p_review_id` (e `p_reason`) | a avaliação no formato do salão (`status`, `taken_down_reason`, `reply` com `public` e `not_public_reason`, `report` do salão) |
| `admin_take_down_review_photo`, `admin_restore_review_photo` | `p_photo_id` (e `p_reason`) | `id`, `path`, `small_path` e `taken_down` |
| `admin_dismiss_review_report` | `p_report_id`, `p_reason` | `{ "report": { id, status, reason, decision_reason, decided_at } }` |

Recusas que a ferramenta explica: `forbidden`, `not_found`, `review_not_published`,
`review_not_taken_down`, `report_not_open`, `reason_required`, `reason_too_short` (e, do lado
do salão, `report_already_decided` e `invalid_request`). As respostas de exemplo das funções
do admin ficam em `test/fixtures/rpc_admin/` (o gerador do banco não cobre o admin); o teste
de contrato (`test/reviews/contract_test.dart`) as confere contra a migration e lê as de
`supabase/tests/fixtures/rpc/` no formato do salão.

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
   fvm dart run bin/catalog.dart import --env local --sheet test/fixtures/demonstracao.xlsx --photos ../../apps/cliente/assets/demo
   fvm dart run bin/catalog.dart approve --env local --slug exemplo-bela-flor
   fvm dart run bin/catalog.dart list --env local --slug exemplo-bela-flor
   fvm dart run bin/catalog.dart import --env local --sheet test/fixtures/demonstracao-corrigida.xlsx --photos ../../apps/cliente/assets/demo
   fvm dart run bin/catalog.dart reconcile --env local
   ```

   Desde a spec 010, o envio para análise é da dona (pelo Negócios, ou na pilha local com
   `submit_establishment_for_review` na sessão dela): o `approve` só vale depois disso.
   O mapa (`salon set-location`), o plano e o teste seguem como na tabela de comandos.

   Os endereços são `exemplo-bela-flor`, `exemplo-dalia` e `exemplo-iris`: os da
   demonstração (`studio-bela-flor`...) o app manda para os dados de demonstração, e os
   do seed (`teste-studio-bela-flor`...) foram criados fora da importação, que não os toma
   (`establishment_not_imported`).

## Testes

```bash
fvm dart test            # leitura, erros, fotos, documento, importação (com a trava da spec 009), conferência, avaliações, entrada com segundo fator e os comandos da spec 010, sem banco
fvm dart analyze --fatal-infos
fvm dart run tool/make_fixtures.dart   # refaz as planilhas de test/fixtures
```

As planilhas de `test/fixtures` saem de `tool/make_fixtures.dart`: `demonstracao.xlsx`
(completa), `demonstracao-corrigida.xlsx` (um serviço a menos, um preço trocado, uma
profissional a menos) e `demonstracao-com-erros.xlsx` (preço vazio num serviço fixo, uma
faixa invertida e uma foto que falta). Os testes geram fotos pequenas numa pasta
temporária, sem depender das fotos de demonstração do app.
