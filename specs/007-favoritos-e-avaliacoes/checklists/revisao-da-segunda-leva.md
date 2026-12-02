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
