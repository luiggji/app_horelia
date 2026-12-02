# Revisão independente da segunda leva da spec 007 (F43)

Data: 02/12/2026. Escopo: o que entrou depois do banco da spec 007.

- Na `main`: `f7b40ae..60653c0`.
- No ramo `feat/007-negocios-reviews`: `f7b40ae..a898e61`.

O banco da 007 já tinha duas revisões e ficou fora do escopo. Os relatórios anteriores em `checklists/` não foram lidos antes destes achados.

Severidade: ALTO, MÉDIO, BAIXO, NOTA. "Bloqueia" quer dizer que impede liberar a spec 007 para as clientes.

## Veredito por área

| Área | Veredito |
|---|---|
| 1. Edge Functions (convite por e-mail e limpeza das fotos) | pode seguir |
| 2. Ferramenta do admin (comandos de avaliações) | pode seguir (corrigir o achado 2.1 logo) |
| 3. App da cliente: favoritos na conta | pode seguir |
| 4. Correções do E2E (contagem do código e canal ao vivo compartilhado) | pode seguir |
| 5. Horélia Negócios: avaliações do salão (ramo) | corrigir antes de juntar na `main` (achado 5.1) |

Nenhum achado ALTO. Nenhum achado bloqueia a liberação para as clientes.

## Achados

### 1. Edge Functions

**1.1 BAIXO, suspeito, não bloqueia.** Erro de autenticação do Storage contado como erro de cada arquivo.

- Onde: `supabase/functions/account-cleanup/handler.ts:349`, na função `deleteObject`. Ali, a resposta 400 sem `statusCode` 404 vira `storage_400`, que não está em `STORAGE_WIDE_CODES` (l.115).
- Evidência: algumas versões do Storage respondem um token inválido com HTTP 400 e `statusCode: "403"` no corpo. Nesse caso a rodada gasta uma tentativa em cada um dos 50 arquivos e manda 50 avisos ao Sentry, em vez de parar no primeiro.
- Nenhuma foto se perde: a linha segue pendente e volta com espera crescente.
- Correção: mapear `statusCode` 401 ou 403 do corpo para um código geral (`storage_auth`), e 429 ou 5xx do mesmo jeito. Acrescentar um teste.

**1.2 NOTA, confirmado.** Uma linha que não passa na validação (`invalid_item`) volta a cada 24 h, sem fim e sem estado final.

- As restrições do banco tornam isso praticamente impossível.
- Correção, se quiser: um limite de tentativas numa migration futura.

**1.3 NOTA, suspeito.** O link "Avaliar" do e-mail (`<CLIENTE_APP_URL>/appointments/<id>/review`) só abre o app se os App Links do Android estiverem configurados para esse endereço.

- Hoje `CLIENTE_APP_URL` não está definido, e o e-mail mostra o texto alternativo.
- Conferir quando o endereço for definido.

**Falta teste:** escapar o HTML de um nome de salão como `<b>` no convite. O `compose` escapa, mas nenhum teste de template prova isso.

### 2. Ferramenta do admin

**2.1 BAIXO, confirmado na leitura, não bloqueia.** Caracteres de controle chegam crus ao terminal do admin.

- Onde: `tools/catalog_import/lib/src/cli/commands.dart:671` (recado do salão) e `:681` (texto da avaliação).
- Evidência: os dois são impressos como vieram. O banco só confere o tamanho, então uma conta de cliente pode escrever sequências ESC ou OSC. Com elas, apaga linhas, forja saída ou planta um link no terminal de quem decide.
- Correção: tirar os caracteres de controle C0 e C1 antes de imprimir o texto, o recado, o nome do salão e o motivo. Acrescentar um teste com `\x1b[2J`.

**2.2 NOTA, confirmado.** O limite de 300 caracteres do motivo não está no banco.

- `private.moderation_reason` (`20261124190700_add_catalog_moderation.sql`) só exige o mínimo de 10. O contrato diz "10 a 300".
- `review_reports.decision_reason` tem um CHECK de 10 a 300. Por isso, um motivo maior vindo de outro cliente recebe o erro bruto 23514, não uma recusa com código.
- A ferramenta confere 300 pelo tamanho em UTF-16, e o Postgres conta com `char_length`. Com emoji, os dois podem discordar.
- Correção: pôr o teto na função, numa migration nova, ou alinhar o contrato.

### 3. App da cliente: favoritos

**3.1 BAIXO, confirmado na leitura, não bloqueia.** O coração desfaz para o estado errado em um caso raro.

- Onde: `apps/cliente/lib/features/favorites/data/repositories/supabase_favorites_repository.dart:212-238` (`_send`).
- Evidência:
  1. Com o lugar não salvo, a cliente toca e a primeira chamada (`true`) dá certo.
  2. Ela toca de novo enquanto essa chamada ainda está no ar, e a segunda chamada (`false`) falha.
  3. O repositório emite `before` (`false`), mas o banco ficou com `true`.
  4. O coração aparece vazio nas outras telas, enquanto a aba Favoritos, que lê do banco, mostra o lugar.
- Nenhum teste de `supabase_favorites_repository_test.dart` cobre "a primeira dá certo, a segunda falha".
- Correção: depois de cada envio que der certo, tomar o valor enviado como o novo `before`. Acrescentar um teste.

### 4. Correções do E2E

**4.1 BAIXO, confirmado na leitura, não bloqueia.** `resend()` não recusa depois do sucesso.

- Onde: `apps/cliente/lib/features/auth/ui/view_models/code_view_model.dart:124`.
- Evidência: a função recusa só durante `CodeLoading`. No estado de sucesso, a tela ainda mostra `ResendCode` (ramo `_` de `code_view.dart`). Um toque durante a saída manda outro código, limpa o campo, volta o estado a `initial` e reinicia a contagem.
- A navegação não se repete, porque o estado não volta a `success`. A correção principal está certa: a contagem para quando o código é aceito, e há teste.
- Correção: `if (_resending || state is CodeLoading || state is CodeSuccess) return;`.

**4.2 NOTA, suspeito, anterior a esta leva.** O contador de não lidas (`supabase_notifications_repository.dart:87-90`) fixa a conta no momento em que começa a escutar.

- Se outra pessoa entrar no mesmo aparelho enquanto ele ainda escuta, o canal segue em `client:<conta anterior>`. Ele tenta de novo com espera e não recebe os sinais da conta nova.
- Nenhum dado vaza: o sinal não leva dado, e a leitura usa a sessão atual.

O canal compartilhado (`horelia_realtime.dart`) está certo:

- A contagem de quem escuta funciona: a última escuta cancelada fecha o canal, e uma nova abre outro. O teste novo cobre isso.
- Não vaza nada.
- A reconexão com espera crescente é a de antes.
- Cada cliente tem o próprio tópico e o sinal não leva dado, então um sinal de uma cliente não chega a outra.

### 5. Horélia Negócios: avaliações (ramo `feat/007-negocios-reviews`)

**5.1 MÉDIO, confirmado na leitura, não bloqueia as clientes, mas corrigir antes de juntar.** O leitor de tela anuncia os botões, mas não consegue apertá-los.

- Onde:
  - `apps/negocios/lib/features/reviews/ui/widgets/salon_review_card.dart:475-480` (`named()`, que envolve Responder, Editar, Apagar e Pedir análise).
  - `apps/negocios/lib/app/widgets/negocios_top_bar.dart`, no `_NavItem` novo (`Semantics(button: true, excludeSemantics: true)` em volta do `InkWell`). Ele cobre Agenda e Avaliações.
- Evidência: `excludeSemantics` descarta a semântica do filho, inclusive a ação de toque. O nó fica marcado como botão sem `onTap`, e TalkBack, VoiceOver ou NVDA na web não conseguem acionar.
- Em outros lugares do repositório o mesmo padrão passa `onTap:` (por exemplo `booking_done_view`).
- O teste de acessibilidade (`salon_reviews_view_test.dart`) só confere os rótulos.
- Correção: passar `onTap:` com a mesma ação nos dois `Semantics`. Testar com `containsSemantics(hasTapAction: true)`.

**5.2 BAIXO, confirmado na leitura.** "Pedir análise" pode mandar um recado que não está mais na tela.

- Onde: `report_view_model.dart:36`. O `choose()` mantém o `note` ao trocar de motivo, e o campo só aparece em "Outro".
- Exemplo: a pessoa escreve em "Outro", troca para "Ofensiva", e o recado escondido vai para o servidor.
- Correção: limpar o recado quando o motivo novo não pede recado, ou enviar o recado só quando `needsNote`. Acrescentar um `bloc_test`.

**5.3 BAIXO, confirmado na leitura.** Regra 13 em tela larga.

- Enquanto o painel lateral publica, o menu, as abas e o seletor de salão seguem ativos. Eles usam `go()`, que passa por cima do `PopScope`.
- A resposta é salva, mas o aviso e o cartão atualizado nunca aparecem.
- Correção: desligar esses três controles enquanto o painel está travado.

**5.4 BAIXO, confirmado na leitura.** Regra 15.

- Um link com `establishmentId` que não é UUID recebe o erro 22P02, que vira `ServerFailure`: um "Tentar de novo" sem fim e sem "Escolher outro salão".
- Correção: conferir o formato antes de chamar e tratar como não encontrado, ou dar a saída também na tela de erro.

**5.5 NOTA.** Depois de uma recusa que deixa a lista velha (`review_not_published`), "Publicar resposta" segue ligado. O `ReportDialog` já desliga nesse caso.

**5.6 NOTA, lacuna do contrato.** Antes da primeira resposta, `list_salon_reviews` não diz que a conta da autora foi excluída. O painel pode prometer "A cliente recebe um aviso" quando nenhum aviso vai sair. O aviso depois de salvar está certo.

**5.7 NOTA, documento desatualizado.** O exemplo de foto em `contracts/rpc-salao-e-admin.md` mostra `small_url` e `url`. O exemplo de resposta e o DTO usam `path` e `small_path`, e o código segue o exemplo, que está certo.

**5.8 NOTA.** As fotos ficam no cache de memória do `NetworkImage` e no cache do navegador depois de sair da conta, num computador compartilhado. Não há vazamento entre salões ou contas: só se pede o que o servidor listou para aquela sessão.

## O que foi verificado

**Funções:**

- Rodei `deno test --frozen --allow-env` nas pastas das funções: 109 passaram. `deno check` e `deno lint` ficaram limpos. Usei o Deno 2.9.6; o CI usa o 2.5.6.
- A limpeza marca a foto como removida só depois que o arquivo sai do Storage. Uma falha no meio não perde foto e não entra em laço.
- Só o bucket `review-media` pode ser tocado: zod, CHECK do banco, recusa de `..` e de `/` no início, e codificação de cada parte do caminho.
- Logs e Sentry não levam bucket, caminho, chave nem corpo da resposta.
- O e-mail escapa o HTML, monta o link só com https e UUID, e vai só para a cliente.

**Ferramenta do admin:**

- Entra com código por e-mail e chave publicável, e recusa chave secreta.
- Confere o motivo antes de entrar.
- Não imprime o nome da autora.

**Favoritos:**

- Toques seguidos viram uma chamada só e o último vale.
- Quando a chamada falha, o coração volta em todas as telas.
- As respostas, mesmo chegando fora de ordem, não atropelam o último toque.
- Convidada → entrar → volta funciona e tem teste no fluxo B.
- A aba trata os cinco estados.
- Não há Supabase fora de `data/` nem cor ou fonte soltas.
- `favorite_set` envia só `favorite` e `screen`.

**Negócios:**

- A tela não mostra id, e-mail nem telefone da autora.
- Entradas do sistema (`no_show_after_review`) ficam fora.
- A profissional não ganha ações.
- As fotos vêm do caminho `authenticated` com a chave publicável e a sessão, nunca com endereço assinado nem service role.
- As recusas viram as falhas certas.
- O travamento do painel, da folha e das janelas funciona, com toque duplo e texto preservado.
- Uma resposta velha não entra depois de trocar o filtro.
- As peças novas do `horelia_ui` mantêm a área de 48 px.

## O que não foi verificado

- Testes Dart e Flutter (cliente, Negócios, `horelia_data`, ferramenta do admin) e `melos analyze`: não há Flutter nem Dart nesta sessão. Tudo de Dart veio da leitura do código.
- O comportamento real do leitor de tela (5.1): concluído a partir das regras do Flutter, sem rodar.
- O código de status que a versão do Storage em uso devolve para token vencido (1.1).
- pgTAP, pilha local e E2E (Patrol, E44).
- As funções do banco por trás de `list_salon_reviews` e `can_read_review_media` (escopo do banco).

## Testes que faltam

- 1.1: resposta 400 do Storage com `statusCode` 403.
- Escape de HTML no convite por e-mail.
- 2.1: caracteres de controle na saída do admin.
- 3.1: a primeira chamada dá certo e a segunda falha.
- 5.1: ação de toque na semântica.
- 5.2: recado escondido.
- Folha do celular travada durante a publicação.
- Saída pelo menu durante a publicação.
- 5.4: id malformado.

## Segunda passada: avaliações no app da cliente

Escopo: `origin/main...origin/feat/007-app-reviews-all`, com cabeça em `c0b14cf` e 23 commits. Cobre o `apps/cliente` e as peças novas do `packages/horelia_ui`. Tudo foi lido no código; não há Flutter nesta sessão.

### Veredito por parte

| Parte | Veredito |
|---|---|
| (a) Avaliar uma visita (CLI-44, CLI-62, CLI-64) | corrigir antes (achado A1) |
| (b) Ler as avaliações de um lugar (CLI-24, CLI-13, avisos) | pode seguir |
| (c) Carregador único das fotos privadas | pode seguir |
| (d) Aparência `disabled` de HChip, HRatingInput e HIconButton | pode seguir |

Tarefas ainda abertas no `tasks.md` que a liberação para as clientes precisa:

- T078 e T079: escolher a foto e conferir tamanho e tipo.
- T080: foto em tela cheia, exigida pelo US-073, cenário 5. Hoje a foto no cartão não abre.
- T088: pedido de avaliação da loja. O `StoreReviewConfig` existe, mas ainda não liga nada.

Isso é trabalho por fazer, não defeito.

### Achados

**A1 MÉDIO, confirmado, bloqueia (regra 17).** Depois de enviar ou apagar uma avaliação de verdade, "Anteriores" e o detalhe do agendamento ficam com o estado antigo.

- Evidência: a lista só recarrega com o sinal `client:<id>`. Esse sinal só sai do gatilho de `appointments` (`20261126120900_add_agenda_realtime.sql:128`, o único `private.signal(` das migrations). Nenhuma migration da 007 sinaliza quando entra ou sai uma avaliação, e `supabase_reviews_repository.dart` não avisa o repositório dos agendamentos. Só a demonstração chama `applyReview`.
- O botão "Avaliar" continua no cartão até a cliente voltar ao app ou recarregar.
- Correção: depois do envio ou da exclusão darem certo, emitir uma mudança no repositório dos agendamentos. A outra saída é sinalizar `client:<id>` num gatilho de `reviews`, numa migration nova. Acrescentar um teste.

**A2 MÉDIO, confirmado, latente até a T079.** `routed_reviews_repository.dart:28-29` manda `uploadPhoto` sempre para o repositório real, enquanto `submit` escolhe pelo id do agendamento.

- Com dado real ligado, a foto de um agendamento de demonstração iria para o bucket `review-media` de verdade, sobraria lá e apareceria quebrada.
- Correção: escolher o repositório pelo agendamento também no envio da foto. Acrescentar um teste do repositório que escolhe.

**A3 BAIXO, confirmado.** `notifications_view.dart:315` abre a CLI-44 sem `from`. O evento `review_opened` registra `link` em vez de `notification`, o que torce a medição do contrato.

- Correção: `ReviewRoute(id: ..., from: 'notification')`, com teste.

**A4 BAIXO, confirmado (CLI-64).** O resumo da exclusão conta as fotos de todas as avaliações, em qualquer situação (migration `...120700`, l.352-355). O app só fala das fotos quando há avaliação no ar (`delete_account_view.dart:205-212`).

- Com uma avaliação no ar sem foto e uma substituída com foto, o texto dá a entender que a avaliação no ar tem fotos.
- Com avaliações só fora do perfil, nada é dito.
- Correção: contar só as fotos das avaliações publicadas, ou escrever uma frase que não dependa disso.

**A5 BAIXO, confirmado, raro.** No caminho envio → `review_already_exists` → apagar → formulário de novo, o campo mantém o texto antigo, que não vai no rascunho. O `_syncBody` (`review_view.dart:82-88`) só preenche o campo quando ele está vazio.

- Correção: limpar o campo quando chega um rascunho vazio depois de um estado que não era o formulário.

**A6 NOTA.** Sessão vencida, `account_deleted` e `profile_incomplete` no envio caem no aviso genérico de falha, e o rascunho fica (`review_view_model.dart:209-216`). Aceitável. Falta teste.

**A7 NOTA.** Uma foto recusada com `review_photo_invalid` fica marcada como enviada. "Tentar de novo" não resolve até existir o remover da T079.

**B1 BAIXO, confirmado (regra 1 e 5 da seção 6).** As telas importam `ReviewImages` direto de `data/services`, e esse arquivo importa `supabase_flutter`.

- Onde: `review_view.dart:15`, `place_review_card.dart:3`, `reviews_tab.dart:12`. O `reviews_tab.dart:39-43` ainda chama o `getIt` de dentro do widget.
- Correção: uma interface de abrir imagem fora de `data/`, com a versão Supabase em `data/`, injetada pela DI.

**B2 BAIXO, confirmado.** Quando a resposta nova não oferece mais o filtro escolhido, o chip mostra o código cru, por exemplo "tranca" (`reviews_tab.dart:141-150`). O teste afirma isso.

- Correção: guardar o nome da opção escolhida no estado.

**B3 BAIXO, confirmado (acessibilidade).** `reviews_summary_card.dart:37-81` põe o bloco inteiro sob `ExcludeSemantics`, e as barras de 5 a 1 estrela (FR-022) nunca são lidas. A linha 121 usa `TextScaler.noScaling`, que ignora a fonte dinâmica.

- Correção: pôr as contagens no rótulo e tirar o `noScaling`.

**B4 NOTA.** O cartão não esconde sozinho uma foto `takenDown` (`place_review_card.dart:106`). Hoje o SQL público já filtra. Correção barata: um `where` antes de desenhar.

**B5 NOTA.** O mapeador do push (`push_message_mapper.dart:58-62`, fora deste diff) não tem `review_invitation`. Esse push seria descartado quando o canal for ligado.

**B6 NOTA, documento desatualizado.** `contracts/rpc-cliente.md` mostra `url` e `small_url` nas fotos. O exemplo de resposta e o DTO usam `path` e `small_path`, e o código segue o exemplo.

**B7 NOTA.** A ordem "Melhor avaliados" da demonstração não põe por último os lugares com menos de 3 avaliações (FR-027). Afeta só a demonstração.

**C1 NOTA.** `reviews_di.dart:41-43` monta o endereço colando o caminho que veio do banco, sem codificar nem recusar `..`.

- O host não muda, mas o token poderia ir a outro endpoint do mesmo host do Supabase.
- As regras do banco já limitam os nomes. É defesa em profundidade, como o Negócios já faz.

**C2 NOTA.** `reviews_di.dart:50` lê o define cru da chave publicável, não o valor conferido e aparado do `SupabaseConfig`. Uma chave com espaços quebraria as fotos.

**D1 NOTA.** O HIconButton ficou com duas aparências de desligado (`icon_button.dart:78-80`): `onPressed == null` deixa o ícone apagado, e `disabled: true` usa plum a 0,38. Escolher uma.

**D2 NOTA (contraste calculado).** O texto do chip desligado passa AA: plum sobre babyPink dá 6,7:1 e muted sobre surface dá 5,9:1. O ícone apagado (~1,9:1) e as estrelas apagadas (~2,1:1 e ~1,4:1) ficam abaixo de 3:1. A WCAG isenta controles desligados. O chip escolhido travado se distingue do não escolhido quase só pelo peso da fonte. Vale o dono olhar o golden.

### O que foi verificado

**(c) Carregador das fotos:**

- A chave e o token só vão para um endereço que começa com `<storage>/object/authenticated/review-media/`. Esse prefixo inclui o host, então nenhum outro host os recebe.
- Qualquer outro endereço vai sem cabeçalho, e as fotos da demonstração são assets.
- Com conta, vai a sessão atual; a convidada vai só com a chave.
- Nunca endereço assinado nem service role.
- O `apikey` agora vai junto, e há testes.

**(a) Avaliar uma visita:**

- O envio trava a tela: `submitting` sai antes do `await`, o `PopScope` impede a saída e os controles ficam desligados.
- O toque duplo é ignorado, e o `requestId` vai como `p_request_id`.
- O rascunho e as marcas das fotos já enviadas sobrevivem à falha.
- Os códigos de recusa seguem o contrato.
- A tela abre por link pelo `get_review_context`, tem saída em todo estado, e a convidada é convidada a entrar e volta.
- O `Appointment` lê do banco se ela pode avaliar.
- A CLI-62 está ligada.
- Os eventos não levam texto, id nem nome.

**(b) Ler as avaliações:**

- A troca de filtro e de página descarta respostas velhas (regra 14).
- Todos os estados estão tratados.
- O cartão mostra só o nome e as iniciais da autora.
- A cor do salão aparece só na borda da resposta.
- A nota fica escondida com menos de 3 avaliações.
- Os avisos novos levam ao lugar certo.

**(d) Aparência desligada:** o toque é ignorado e o leitor de tela recebe `enabled: false`. Há teste e golden.

### O que não foi verificado

- Testes Dart e Flutter e `melos analyze`: não há Flutter nesta sessão.
- O comportamento real no aparelho e no leitor de tela.
- E2E.

### Testes que faltam

- A1: a lista atualiza depois de enviar ou apagar.
- A2: o repositório que escolhe entre real e demonstração.
- A3: `from=notification`.
- A4: CLI-64 com fotos em avaliação fora do perfil.
- A6: sessão vencida e conta excluída no envio.
- B3: semântica do resumo.
- Autora excluída ("Cliente da Horélia") passando pelo mapeador e pelo cartão.
- Chips "Nota" com fonte em 2,0.

## Terceira leitura: correções da segunda passada

Escopo: `872e3c7..8587822` em `feat/007-app-reviews-all`, 15 commits. Tudo foi lido no código; não há Flutter nesta sessão. Conferi a fundo A1, A2, A3, C1 e D1. Os demais conferi pelo diff e pelos testes acrescentados.

**Veredito: pode seguir.** Todos os achados da segunda passada estão corrigidos. Sobra uma lacuna de teste em A2, que não bloqueia, e duas NOTAs.

**A1, resolvido.** Há uma porta nova no domínio, `AppointmentChanges`, implementada pelo `SupabaseAppointmentsRepository`. Ela só põe um evento vazio no `_changes` local, e as telas recarregam pela sessão atual.

- `supabase_reviews_repository.dart:122-123` e `:134-135` chamam a porta só quando o resultado é `Success`.
- Não há laço: recarregar a lista não chama a porta.
- Não há dado de outra cliente: o evento não leva conteúdo nem sai do aparelho.
- O teste `review_changes_appointments_test.dart` cobre envio, exclusão, recusa (nada é emitido) e a porta ausente.

**A2, resolvido no código, sem teste que pegue a volta do defeito (BAIXO, não bloqueia).** `routed_reviews_repository.dart:28-31` escolhe pelo `appointmentId`. Ainda não existe teste do `RoutedReviewsRepository`, então trocar `_by(...)` por `_real` de novo passaria em todos os testes.

- Correção: um teste com um id de demonstração e um UUID, conferindo qual repositório recebeu a foto e o envio.

**A3, resolvido.** O aviso passa `from` para a `ReviewRoute`.

**C1, resolvido; a regra não se contorna.** O `SupabaseReviewImages.objectUrl` recusa nome vazio, `/`, `\` e `..`, depois codifica com `Uri.encodeComponent`.

- Codificação dupla ou partes já codificadas (`%2F`, `%2e%2e`): o `%` vira `%25`, então o servidor, decodificando uma vez, vê um nome literal, nunca um separador.
- Sósias Unicode (por exemplo `／` U+FF0F, `․` U+2024): saem codificados em UTF-8 e não separam o caminho.
- Esquema na frente (`https://...`): o `:` e as `/` são recusados ou codificados, e o host vem sempre do prefixo.
- Os cabeçalhos só vão para um endereço que começa com o prefixo, que inclui o host.
- A chave agora é aparada, e B1 também ficou certo: a interface está em `ui/` e a versão Supabase em `data/`.
- NOTA: os testes cobrem `../`, `..` e `\`, mas não `%2F`, `%2e%2e`, um sósia Unicode nem um esquema na frente. Vale acrescentar para travar a regra.
- NOTA: um `.` sozinho passa e vira o próprio prefixo depois da normalização do `Uri`. A pior consequência é um erro do Storage no mesmo host. Correção barata: recusar também `.`.

**D1, resolvido; o efeito é só visual.** `icon_button.dart` usa `locked = disabled || onPressed == null` só para a opacidade e a cor. O `HPressable` recebe o mesmo `onPressed` de antes, então o toque e a semântica não mudam.

- Os goldens das CLI-31, 32 e 43 mudaram só nos botões sem ação, que eram ícone `muted` cheio e agora são plum a 0,38.
- NOTA para o dono: o botão sem ação ficou mais apagado, cerca de 1,9:1 contra 5,9:1 antes. A WCAG isenta controles desligados.

**A4, A5, A6, A7, B2, B3, B4, B5, B6 e B7, conferidos pelo diff, cada um com teste novo ou atualizado:**

- `privacy_and_delete_view_test`
- `review_view_test`
- `review_view_model_test`
- `submit_review_test`
- `reviews_tab_test`
- `push_message_mapper_test` e `push_tap_routes_test`
- `demo_search_repository_test`
- `rpc-cliente.md`, atualizado com os caminhos das fotos.

**Não verificado:** testes Dart e Flutter, `melos analyze` e a comparação visual dos goldens novos.
