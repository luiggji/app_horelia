# Revisão de segurança do banco da spec 007 (favoritos e avaliações)

Revisão independente, feita em 02/12/2026 sobre `feat/007-db-reviews` em `81ea066` (a `main`
em `c9c0572` mais os catorze commits do banco). Cobre as oito migrations `20261202120000` a
`20261202120700`, os testes pgTAP 150 a 159, as mudanças nos testes antigos (000, 070, 090,
091, 093, 115, 128, 131, 141, 143), os fixtures, os cenários de concorrência 11 e 12 e o seed.
Esta revisão não corrige nada: cada achado traz a correção proposta e o teste que falta.

**Commit revisado: `07b5cba`** (cabeça de `feat/007-db-reviews` no fim da revisão). Depois
de `81ea066` entraram três commits, também revisados: `ea3f288` (política
`review_media_insert_admin` e o `slug` em `admin_list_review_reports`), `fa14002` e `07b5cba`
(textos dos avisos "Como foi?" e "Resposta do salão"). Com eles, a suíte tem 2.208 testes e
todos passam. Ver [Reconferência em `07b5cba`](#reconferência-em-07b5cba) no fim.

Tudo foi testado de verdade na pilha local completa (Postgres, PostgREST, Storage, Auth),
como `anon`, como três clientes, como dona e profissional de um salão, como dona de outro
salão, como admin e como `service_role`. Nada foi feito na nuvem.

## Veredito

**Pode enviar.** Nenhum achado alto: nenhuma tabela nova abre para `anon` ou
`authenticated`, nenhum salão lê, responde ou pede análise no outro, nenhuma leitura pública
traz a conta da autora, e ninguém consegue avaliar visita de outra pessoa, cancelada, com
falta, fora do prazo ou com a conta excluída.

Três achados médios, nenhum de vazamento entre contas ou salões: (1) as fotos de uma
avaliação tirada do ar inteira, cancelada pela falta ou de salão suspenso continuam
servidas pelo endereço público; (2) reaproveitar o nome de uma foto depois de apagar a
avaliação põe a foto nova no ar com os arquivos na fila de limpeza, que vai apagá-los;
(3) a resposta do salão que cita o nome da cliente continua pública depois que ela exclui
a conta. Os três cabem numa migration seguinte (o 3 pede antes uma decisão do dono) e
não precisam segurar este envio, porque o app ainda não manda foto nem avaliação e
nenhuma foto de cliente existe na nuvem.

**O bucket público não basta para liberar as fotos no app** (ver
[Quando a foto deixa de ser pública](#quando-a-foto-deixa-de-ser-pública)). Em quatro dos
nove caminhos, a foto de uma pessoa continua aberta pelo endereço depois de sair do ar:
avaliação tirada do ar (até a ferramenta mover, sem nova tentativa), falta (até cerca de
8 dias), salão suspenso e salão encerrado (sem prazo). Recomendo trocar para bucket privado
com uma política de leitura "só foto no ar", que testei na pilha local. Isso é uma
migration e um ajuste no carregamento das imagens do app. Como as migrations ainda não
foram aplicadas, o mais barato é fazer já, na M3. Não é preciso para enviar o banco, mas
é condição para o app liberar fotos.

Condição de ordem, não de segurança do banco: a fila `private.review_media_purges` só
esvazia quando a `account-cleanup` ganhar o passo das fotos (T059, ainda aberta). Até lá,
as fotos de conta excluída ficam no armazenamento além das 24 horas do FR-043. A T059 tem
de ir para a nuvem antes de o app liberar as fotos das avaliações.

## Achados (do mais grave ao menos grave)

| # | Severidade | O que | Bloqueia o envio? |
|---|---|---|---|
| 1 | Médio | fotos de avaliação tirada do ar inteira, cancelada pela falta ou de salão suspenso ou encerrado seguem servidas pelo endereço público (FR-018) | não para o banco; sim para o app liberar fotos (bucket privado recomendado) |
| 2 | Médio | nome de foto reaproveitado depois de apagar a avaliação: a foto nova é publicada com os arquivos na fila de limpeza | não (migration seguinte) |
| 3 | Médio | a resposta do salão com o nome da cliente continua pública depois da exclusão da conta (regra 12) | não (decisão do dono) |
| 4 | Baixo | o freio de 18 arquivos passa sob envios em paralelo (20 com 25 ao mesmo tempo) | não |
| 5 | Baixo | o banco não confere o conteúdo da foto: qualquer arquivo até 5 MB declarado `image/jpeg` sobe e fica público até a limpeza | não |
| 6 | Baixo | pedido de análise sem limite depois de cada recusa; a nota livre do salão vai para o `audit_log` para sempre | não |
| 7 | Baixo | o salão tira uma avaliação ruim do ar marcando "faltou" nos 7 dias de correção, sem nada que avise o admin | não |
| 8 | Baixo | o `audit_log` guarda o `actor_id` da autora no `review.author_erased`, o que liga a avaliação anônima ao id da conta | não |
| 9 | Baixo | testes que faltam (lista abaixo) | não |
| 10 | Nota | `require_review_member` trava a linha da avaliação antes de conferir quem chama | não |
| 11 | Nota | a avaliação anônima ainda chega ao perfil apagado pelo `appointment_id` | não |
| 12 | Nota | a política nova `review_media_insert_admin` (`ea3f288`) aceita qualquer nome do admin | não |

### 1. Médio: fotos fora do ar continuam servidas pelo endereço público

- **O que está errado:** o FR-018 diz que as fotos são "lidas só enquanto a avaliação estiver
  no ar", e o R10 recusou de propósito "tirar do ar sem mover o arquivo (o endereço público
  continuaria servindo a foto)". No banco, só a foto tirada do ar sozinha
  (`admin_take_down_review_photo`) é movida para o `review-held`, e isso pela ferramenta.
  Nos outros casos os arquivos ficam no bucket público `review-media`:
  - avaliação tirada do ar inteira (`admin_take_down_review`,
    `20261202120500_add_review_replies_and_reports.sql`, linhas 509 a 534): muda só o status;
    nenhuma foto é marcada, movida ou posta na fila, e a T101 da ferramenta
    (`tasks.md`, linhas 835 a 838) só move no `--review-photo`;
  - avaliação cancelada pela falta (`private.appointments_review_effects`,
    `20261202120300_add_review_lifecycle.sql`, linha 29): os arquivos ficam públicos por 7 dias
    e só então entram na fila (`purge_review_media_orphans`, motivo `no_show_expired`);
  - avaliação de salão suspenso: fica fora das leituras, mas as fotos seguem no endereço.
- **Prova:** depois de `admin_take_down_review` (sondagem p7), `get_public_place_reviews` como
  `anon` não traz mais a avaliação (0 itens) e a nota cai de 5 para 4 avaliações, mas nenhuma
  linha nova aparece em `private.review_media_purges` e `review_photos.taken_down_at`
  continua nulo; o arquivo segue em `GET /storage/v1/object/public/review-media/<nome>.jpg`
  (200, `image/jpeg`, conferido com um arquivo de teste).
- **Quem explora e como:** qualquer pessoa que viu a avaliação no ar (o endereço sai nas
  leituras públicas, pode ficar em cache, captura ou link compartilhado). O caso que importa
  é o motivo `inappropriate_photo` ou `personal_data` levado ao admin pela avaliação inteira:
  a foto que motivou a retirada continua aberta.
- **Correção recomendada:** bucket privado com leitura "só foto no ar" (ver
  [Quando a foto deixa de ser pública](#quando-a-foto-deixa-de-ser-pública)), que fecha todos
  os caminhos de uma vez. **Alternativa, mantendo o bucket público:** `admin_take_down_review` marca também as fotos (`taken_down_at`, com
  o mesmo motivo) e a ferramenta move todas para o `review-held`, como no `--review-photo`;
  `admin_restore_review` desmarca e a ferramenta devolve. Para a falta, decidir com o dono
  se 7 dias no ar pelo endereço são aceitáveis (o conteúdo é da própria cliente, de uma visita
  real) ou se a ferramenta, ou uma fila, move as fotos já na correção.
- **Teste que deve existir:** pgTAP: depois de `admin_take_down_review`, toda foto da
  avaliação fica com `taken_down_at` e o retorno traz os caminhos a mover; depois de
  `admin_restore_review`, nenhuma.

### 2. Médio: nome de foto reaproveitado entra no ar com os arquivos na fila de limpeza

- **O que está errado:** apagar a avaliação (`delete_my_review`) apaga as linhas de
  `review_photos` e põe os quatro arquivos na fila (`private.enqueue_review_media_purge`,
  `20261202120200_add_reviews_and_photos.sql`, linha 364). Os arquivos continuam no bucket,
  da mesma dona, até a função passar. `submit_review` só recusa um nome que tenha linha em
  `review_photos` agora (linha 862), e `can_upload_review_media` faz o mesmo (linha 479),
  embora o comentário diga "a name no photo row ever used". Então o mesmo nome é aceito numa
  avaliação nova, e a fila, que não confere se o nome voltou a ser usado, apaga os arquivos
  da avaliação que está no ar.
- **Prova (sondagem p6):** como a cliente `…00c1`, com dois objetos `cccccccc-….jpg` e
  `.sm.jpg` dela: `submit_review` com a foto → `delete_my_review` → `submit_review` de novo
  com o mesmo caminho devolve `photos` com 1 item, publicada. Em seguida,
  `review_media_purges` tem 4 linhas pendentes (`review-media` e `review-held`, motivo
  `deleted`) de uma foto que está no ar, e `claim_review_media_purges(200)` como
  `service_role` as entrega para apagar.
- **Quem explora e como:** a própria autora, sem querer: o app que guarda os caminhos já
  enviados (FR-019, "foto que falhar pode ser enviada de novo") e a cliente que apaga e
  avalia de novo a mesma visita nos 30 dias. Resultado: avaliação publicada com foto
  quebrada. Depois da limpeza, outra conta pode subir um arquivo no nome que já foi
  público; o endereço antigo passa a servir o arquivo novo (impacto baixo).
- **Correção sugerida:** recusar em `submit_review` e em `can_upload_review_media` o nome que
  está em `private.review_media_purges` (pendente ou feito), e/ou fazer
  `claim_review_media_purges` pular, e fechar como feito, o nome que voltou a ter linha em
  `review_photos`. O mais simples e seguro é o primeiro: nome que entrou na fila nunca mais
  é aceito.
- **Teste que deve existir:** pgTAP em 153: enviar com foto, apagar, enviar de novo com o
  mesmo caminho → `review_photo_invalid`; e `can_upload_review_media` falso para nome na fila.

### 3. Médio: a resposta do salão com o nome da cliente continua pública depois da exclusão

- **O que está errado:** a regra 12 (seção 7 do `CLAUDE.md`) diz que conta excluída não deixa
  rastro pessoal. O FR-043 manda manter a avaliação como "Cliente da Horélia" **com a
  resposta do salão**. Mas a resposta é texto livre do salão e costuma chamar a cliente pelo
  nome. O próprio seed mostra o caso.
- **Prova (sondagem p4):** depois de `private.erase_account('…0001', 'app')`, como `anon`,
  `get_public_place_reviews` traz a avaliação com `author_name` "Cliente da Horélia",
  `photos` vazio e `reply.body` "Obrigada pelo carinho, Juliana!". O primeiro nome volta a
  ficar ao lado do texto, da data e dos serviços da avaliação anônima.
- **Quem explora e como:** qualquer visitante: lê a resposta e liga a avaliação anônima à
  cliente (no beta, numa cidade pequena, nome e serviço bastam).
- **Correção sugerida (decisão do dono, pede atualizar a spec):** (a) quando a autora é
  apagada, a leitura pública deixa de mostrar a resposta (o salão e o histórico continuam
  com ela); ou (b) a resposta sai com a exclusão, como as fotos; ou (c) manter e orientar os
  salões na NGW-05 a não usar o nome. Recomendo (a): não mexe em texto do salão e fecha o
  vazamento.
- **Teste que deve existir:** pgTAP em 159: depois da exclusão, nenhuma leitura pública traz
  a resposta da avaliação dela (ou, na opção b, a resposta não existe mais).

### 4. Baixo: o freio de 18 arquivos passa sob envios em paralelo

- **Onde:** `can_upload_review_media`, `20261202120200_add_reviews_and_photos.sql`, linhas 455
  a 496. O bloqueio consultivo (`pg_advisory_xact_lock`) vale só dentro da transação da
  conferência; o Storage faz a conferência e a gravação do objeto em momentos separados.
- **Prova:** pela API do Storage local, 25 envios em paralelo pela conta `…0003` (que tinha 0
  arquivos): 20 respostas 200 e 5 recusas; `storage.objects` ficou com 20 arquivos dela.
  Em série, a conta `…0002` parou certo no 19º (14 aceitos depois de 4 já existentes, 2
  recusados).
- **Quem explora:** uma conta completa, para subir um pouco mais que o freio. Impacto
  pequeno: é freio contra abuso, não regra de produto, e a limpeza diária apaga o que sobra.
- **Correção sugerida:** aceitar como está (registrar no `policies.md` que é aproximado) ou
  contar também os envios dos últimos segundos numa tabela própria. Não vale complicar.
- **Teste:** cenário de concorrência opcional (25 envios, no máximo 18 + uma folga documentada).

### 5. Baixo: o banco não confere o conteúdo da foto

- **O que está errado:** o tipo vem do `Content-Type` que o app declara; o bucket e as
  conferências aceitam qualquer arquivo declarado `image/jpeg`. Largura e altura vêm do app
  (`submit_review` só confere o intervalo de 1 a 2048), e o tamanho vem dos metadados do
  Storage.
- **Prova:** um HTML de 38 bytes (`<html><script>…`) subiu como `image/jpeg` (200) e é servido
  em `/object/public/review-media/<nome>.jpg` com `Content-Type: image/jpeg`. Um PNG declarado
  como PNG é recusado (415) e um arquivo de 6 MB também (413).
- **Quem explora:** uma conta completa, para hospedar até 18 arquivos por dia, de até 5 MB
  cada, no domínio do Supabase, abertos por 24 a 48 horas até a limpeza do órfão. Como o
  servidor responde `image/jpeg`, o navegador não executa o HTML.
- **Correção sugerida:** aceitar no beta. Se o abuso aparecer, conferir os bytes iniciais
  (`FF D8 FF`) num passo da limpeza ou numa Edge Function antes de publicar. Conferir em
  produção que a CDN manda `X-Content-Type-Options: nosniff`.

### 6. Baixo: pedidos de análise sem limite, e a nota livre no histórico

- **Onde:** `public.request_review_analysis`, `20261202120500_add_review_replies_and_reports.sql`,
  linhas 418 a 455; gatilho `private.review_reports_audit`.
- **Prova (sondagem p7):** a dona pede análise; o admin recusa (`admin_dismiss_review_report`
  → `dismissed`); a dona pede de novo na hora e recebe `open`. A nota "Juliana Martins,
  telefone 43 99999-0000, mentiu" ficou gravada no `audit_log` (`review_report.requested`).
- **Quem explora:** a dona ou a gerência, para encher a fila do admin com a mesma avaliação,
  ou para gravar dado pessoal da cliente no histórico, que não é apagado com a conta dela.
- **Correção sugerida:** depois de uma recusa, novo pedido da mesma avaliação só depois de um
  prazo (por exemplo 30 dias) ou com motivo diferente; no histórico, guardar o motivo e só o
  tamanho da nota (a nota fica em `review_reports`, que só o admin lê).

### 7. Baixo: o salão tira uma avaliação ruim do ar marcando "faltou"

- **O que é:** pelo FR-013, a correção de "concluído" para "faltou" (aberta 7 dias pela spec
  005) cancela a avaliação na mesma transação. É o comportamento pedido, mas é também um
  jeito de o salão sumir com uma avaliação ruim sem passar pelo admin. O histórico registra
  (`review.status_changed` com `cancelled_no_show`), só que ninguém olha.
- **Correção sugerida:** acompanhar no painel do admin (ou num relatório da ferramenta) as
  correções para "faltou" de visitas já avaliadas; avisar a autora, se o dono quiser.
- **Teste:** já existe para o efeito (152); falta só a consulta do admin, se for feita.

### 8. Baixo: o histórico liga a avaliação anônima ao id da conta

- **Onde:** `private.reviews_audit`, `20261202120200_add_reviews_and_photos.sql`, linha 320.
- **Prova (sondagem p4):** depois da exclusão, `audit_log` tem `review.author_erased` com
  `actor_id = 5eed0007-…0001` para cada avaliação dela. O `review.created` feito pelo app
  também guarda o `actor_id` da autora (no seed fica nulo).
- **Quem pode ver:** só o admin (`audit_log_select_admin`). O perfil apagado não tem mais nome
  nem telefone, então o risco é baixo; mas é o único lugar que liga avaliação e conta.
- **Correção sugerida:** gravar o `review.author_erased` como `system`, sem `actor_id`. Deixar o
  `review.created` como está, se o dono considerar o histórico um registro legal.

### 9. Baixo: testes que faltam

A suíte é ampla e prova o isolamento de cada tabela nova (070, 150, 156, 157) e as chaves de
cada leitura pública (154). Faltam:

- nome de foto reaproveitado depois de apagar a avaliação (achado 2);
- fotos de avaliação tirada do ar inteira (achado 1);
- resposta pública depois da exclusão da autora (achado 3);
- o freio de 18 sob concorrência (achado 4), se o dono quiser o número exato;
- envio de avaliação contra a exclusão da conta ao mesmo tempo: hoje o `for share` de
  `private.assert_profile_active` fecha a corrida (conferido no código), mas não há cenário
  em `supabase/tests/concurrency` que prove;
- salão `closed` ou `suspended` respondendo ou pedindo análise (`require_review_member` não
  olha a situação do salão; hoje só quem é membro ativo chega lá).

### 10. Nota: a trava antes da conferência em `require_review_member`

`20261202120500_add_review_replies_and_reports.sql`, linha 275: o `select … for update` da
avaliação vem antes de conferir se quem chama é do salão. Os ids das avaliações são públicos,
então qualquer conta pode travar uma linha. A trava dura só a transação, que termina no erro
`not_found`, então o efeito é desprezível. Trocar a ordem (conferir, depois travar) deixa mais
limpo.

### 11. Nota: a avaliação anônima ainda chega ao perfil apagado

`reviews.appointment_id` → `appointments.client_profile_id` e `clients.profile_id` continuam
apontando para o perfil apagado (sem nome, sem telefone), como a spec 005 já faz com os
atendimentos. Nada disso sai numa leitura pública ou do salão (o formato `salon` não traz
`appointment_id`). Fica registrado.

### 12. Nota: a política do admin no `review-media` aceita qualquer nome

`ea3f288`, `20261202120200_add_reviews_and_photos.sql`: `review_media_insert_admin` só confere
`is_platform_admin()`. Prova: o admin subiu `qualquer/coisa.jpg` (200). O admin é de
confiança e o bucket continua só JPEG e até 5 MB, mas um engano da ferramenta pode criar
arquivo fora do padrão, que a limpeza do órfão depois apaga. Sugestão: somar
`private.is_review_media_name(name)` e exigir que o nome tenha linha em `review_photos`. A
cliente continua recusada no nome de uma foto existente (403, conferido).

## Quando a foto deixa de ser pública

O bucket `review-media` é público: quem guardou o endereço de um arquivo baixa enquanto o
arquivo existir no bucket, e o banco não impede. O autor disse que, na retirada, a garantia
é a ferramenta do admin mover as fotos para o `review-held`. Conferi cada caminho em que
uma avaliação ou foto deixa de ser pública (código em `07b5cba` e sondagens p4, p6 e p7):

| Caminho | O arquivo ainda abre pelo endereço? | Por quanto tempo | O que tira |
|---|---|---|---|
| Avaliação tirada do ar inteira (`admin_take_down_review`) | sim | até a ferramenta mover as fotos. Os caminhos vêm na resposta, mas nada no banco marca as fotos nem guarda o que falta mover: se a ferramenta falhar ou parar entre a chamada e o movimento, fica aberta **sem prazo**. Hoje a ferramenta não existe (T101) | só a ferramenta |
| Foto tirada do ar sozinha (`admin_take_down_review_photo`) | sim | o mesmo: até a ferramenta mover; sem nova tentativa | só a ferramenta |
| Substituída por avaliação nova | sim | até a `account-cleanup` passar: o `cron` chama a função a cada 10 minutos quando há item vencido, com espera crescente se falhar. Cerca de 10 minutos depois da T059; **sem prazo** até ela existir | fila + função |
| Apagada pela autora | sim | igual à substituída. O achado 2 deixa uma foto nova no ar com os arquivos na fila | fila + função |
| Cancelada pela falta | sim | 7 dias depois da correção, mais o job diário das 04h41 (UTC), mais a função: **até cerca de 8 dias**. Se o salão voltar para "concluído", as fotos voltam | job diário + fila + função |
| Conta excluída | sim | cerca de 10 minutos depois da T059 (o FR-043 pede até 24 h); **sem prazo** até ela existir | fila + função |
| Salão suspenso | sim | enquanto durar a suspensão, **sem prazo** | nada |
| Salão encerrado | sim | as avaliações nunca voltam à leitura pública, mas os arquivos ficam **para sempre** | nada |
| Arquivo que nunca entrou numa avaliação | sim, para quem subiu (o nome só ela conhece) | 24 h, mais o job diário, mais a função: até cerca de 48 h | job diário + fila + função |

Também não conferi o cache da CDN na nuvem. No local, o Storage respondeu
`cache-control: no-cache` para um arquivo enviado sem cabeçalho. Se o app enviar com
`cacheControl` longo, cópias em cache podem durar mais que o arquivo.

**Juízo.** A foto mostra uma pessoa (dado pessoal) e foi publicada com uma declaração de
autorização. A spec diz "lidas só enquanto a avaliação estiver no ar" (FR-018), e o R10
recusou justamente deixar o endereço servindo. Os caminhos de substituição, exclusão pela
autora e exclusão da conta ficam aceitáveis quando a T059 estiver na nuvem: a janela é
curta e quem fecha é algo que roda sozinho. Os outros quatro não: a retirada depende de um
passo manual sem nova tentativa, a falta deixa até 8 dias, e salão suspenso ou encerrado não
tem prazo. Pela régua pedida, é médio (achado 1). Para o beta, o bucket público só serve se
os quatro forem fechados um a um (ferramenta com fila e nova tentativa, mover na falta e na
suspensão, apagar no encerramento), e isso dá mais trabalho e é mais frágil que a
alternativa.

**Alternativa recomendada: bucket privado com leitura "só foto no ar".** Testei na pilha
local, num bucket de teste depois apagado:

- bucket com `public = false` e uma política `select` para `anon` e `authenticated` que chama
  uma função `SECURITY DEFINER` (no protótipo, `private.proto_live(name)`);
- como `anon`, `/storage/v1/object/authenticated/<bucket>/live.jpg` respondeu 200 e
  `dead.jpg` respondeu 400. O endereço público respondeu 400 para os dois. O endereço
  assinado foi emitido só para `live.jpg` (404 para `dead.jpg`);
- quando a função passou a responder falso, o mesmo `live.jpg` respondeu 400 **na hora**.

Com uma função `private.review_photo_is_live(name)` (foto existe, não tirada do ar, avaliação
`published`, salão `approved`), todos os nove caminhos fecham na hora, por construção. A
ferramenta não precisa mais mover arquivo para esconder (o `review-held` pode até sair), e a
fila só libera espaço. O tamanho da troca:

- **banco:** uma mudança na M3 (ou uma migration nova): `public = false`, a função, a política
  `select` e o ajuste nos testes 153 e 154. Mais ou menos meio dia;
- **app:** carregar as imagens pelo endereço `authenticated` com o cabeçalho `apikey` (o
  `Image.network` aceita `headers`), ou pedir endereços assinados curtos (5 a 10 minutos de
  janela, ainda limitada). Mais ou menos meio dia, junto com as telas da spec;
- **custo:** perde-se o cache público da CDN para essas fotos e cada leitura passa pela
  política. No volume do beta, não pesa.

Não é preciso para enviar o banco, porque nenhuma foto de cliente existe na nuvem até o app
subir uma. É preciso antes de o app liberar fotos. Como as oito migrations ainda não foram
aplicadas, o mais barato é mudar já na M3, antes do envio, em vez de virar o bucket depois.

## Reconferência em `07b5cba`

- `ea3f288`: a política nova só vale para o admin (a cliente segue com 403 num nome
  existente). A prova da política está em 153 e 157 (157 ganhou o caminho tirar do ar,
  devolver e pôr de volta). Ver nota 12. Em `admin_list_review_reports` entrou só o `slug`
  do salão.
- `fa14002` e `07b5cba`: só os textos dos avisos (`notification_text`), sem mudança de dado,
  de privilégio ou de quem recebe. O aviso continua sem texto de avaliação.
- `db reset` e `supabase test db` em `07b5cba`: 62 arquivos, 2.208 testes, todos passam.
  Nenhum dos achados 1 a 11 mudou com esses commits.

## O que conferi e está certo (pelos 13 pontos)

1. **Migrations antigas intactas.** `git diff --name-status c9c0572...HEAD -- supabase/migrations`
   mostra só oito arquivos `A`, todos depois de `20261201120300`. Montei um banco de `c9c0572`
   e outro desta branch e comparei funções e privilégios: as 14 funções recriadas e as duas
   da busca (apagadas e criadas de novo com `p_min_rating`) têm `SECURITY DEFINER`,
   `search_path` e ACL iguais aos de antes (busca pública `anon` e `authenticated`; as
   privadas só `postgres`). Os corpos mudam só no que a spec 007 pede (conferido linha a linha:
   exportação, resumo, avisos, preferências, `place_summary`, `appointment_json`,
   `run_agenda_job`, `kick_account_cleanup`, busca).
2. **Tabelas e funções novas.** As 8 tabelas (`favorites`, `reviews`, `review_photos`,
   `review_photo_authorizations`, `establishment_ratings`, `review_replies`, `review_reports`,
   `store_review_prompts`) e `private.review_media_purges` nascem com RLS ligado e sem grant
   para `anon` e `authenticated`; `select` e `insert` diretos dão `permission denied` para os
   dois papéis. Toda função nova com acesso a dado é `SECURITY DEFINER` com
   `search_path = ''`, nomes qualificados, `revoke` de `public`, `anon` e `service_role` e
   grant explícito. As não definer são puras (`favorites_limit`, `is_review_media_name`,
   `review_highlights_valid`, `review_initials`). `db lint` sem erros.
3. **Leitura pública.** `get_public_place_reviews` devolve por avaliação só `id`,
   `author_name` ("Juliana M."), `initials`, `published_at`, `service_names`, `rating`,
   `highlights`, `body`, `photos` (sem id e sem as tiradas do ar) e `reply`; nada de conta,
   visita, e-mail ou telefone; nada que ligue duas avaliações da mesma pessoa em salões
   diferentes além do nome curto. Só avaliações `published` de salão `approved` (pendente dá
   `not_found`). A média, as estrelas e os destaques só a partir de 3 no ar (o Ateliê Íris,
   com 2, mostra a lista sem média, como manda a resposta 5). Substituída, cancelada, tirada
   do ar e apagada saem da lista e da nota na hora (as fotos: ver achado 1).
4. **Quem avalia.** Recusas conferidas como cliente: visita de outra conta `not_found`; com
   falta `review_not_allowed`; fora dos 30 dias `review_window_closed`; segunda avaliação da
   visita `review_already_exists`; nota 6, destaque repetido ou inventado e texto de 501
   caracteres `invalid_request`; foto sem declaração `photo_authorization_required`; foto de
   outra conta, do seed ou com `../` `review_photo_invalid`; conta excluída `account_deleted`
   em `set_favorite`, `list_my_favorites`, `submit_review`, `delete_my_review`,
   `claim_store_review_prompt` e `get_review_context`. Uma avaliação no ar por salão pelo
   índice único parcial; dez envios da mesma visita, um vencedor (cenário 11).
5. **Storage.** Pela API do Storage: só JPEG (PNG 415), até 5 MB (6 MB 413), nome só
   `<uuid v4>(.sm).jpg` na raiz (`../`, subpasta e maiúsculas recusados), `anon` não sobe,
   ninguém sobrescreve (com `x-upsert`, nem a dona: 403; sem, 409), cliente não lista, não
   apaga, não assina URL nem copia; `review-held` não é público (404) e todas as operações
   nele são só do admin. `claim_review_media_purges` e `finish_review_media_purge` só para
   `service_role`; repetir o `finish` de um item feito não muda nada; o `claim` usa
   `skip locked`.
6. **Lado do salão.** A dona do Ateliê Íris recebe `forbidden` em `list_salon_reviews` do
   Studio Bela Flor e `not_found` ao responder, apagar resposta ou pedir análise lá. A
   profissional lê (sem o campo `report`) e recebe `forbidden` ao responder ou pedir análise.
   Um pedido aberto por avaliação; o salão não tira nada do ar sozinho pelo pedido (ver
   achado 7 para a falta); o formato `salon` não traz a conta da autora.
7. **Admin.** É admin quem tem `platform_roles.role = 'admin'` sem `revoked_at`
   (`private.is_platform_admin`), conferido antes de qualquer leitura; dona, profissional e
   cliente recebem `forbidden` nas seis funções `admin_*`. O histórico guarda status, nota,
   motivo e a visita, nunca o texto nem o nome da autora (as respostas guardam o texto do
   salão, como pede o FR-030; ver achado 6 para a nota do pedido).
8. **Falta e volta.** `completed → no_show` cancela a avaliação no ar ou tirada do ar e o
   convite; a volta devolve tirada do ar (o motivo fica guardado pela checagem
   `reviews_taken_down_pair`), substituída se houver outra no ar, ou publicada. O envio e a
   correção travam a mesma linha do atendimento; cinco rodadas do cenário 12 terminam
   consistentes. Uma tirada do ar não volta ao ar passando pela falta.
9. **Avisos.** "Como foi?" nasce só quando a visita fica concluída (pelo salão, pelo
   fechamento automático ou na volta da falta), duas horas depois do fim, fora das 21h às 8h
   no fuso do salão, nunca depois do prazo, um por visita; a entrega e o `claim` conferem de
   novo (avaliada, falta, prazo, conta excluída: cancelado ou `stale`); o `claim` segura
   também o e-mail desse aviso na madrugada. A chave `review_invitation` desliga e-mail e
   push. `review_replied` só vai para a lista (`in_app_only_kinds`, nunca e-mail nem push).
   O push leva só id, tipo, nome do salão, fuso, visita e fim do prazo; o e-mail leva nome do
   salão, serviços e prazo; nenhum leva texto de avaliação.
10. **Exclusão.** Na mesma transação de `private.erase_account`: favoritos apagados, fotos e
    declarações apagadas, arquivos dos dois buckets na fila (`account_deleted`), avaliações
    como "Cliente da Horélia" sem conta nem `request_id`, pedido da loja apagado. O resumo
    conta avaliações no ar e fotos; a cópia traz favoritos e avaliações (salão, data, status,
    nota, destaques, texto, serviços, resposta, lista das fotos). A nota do salão é
    recontada só com números. Ver achados 3 e 8.
11. **Favoritos.** Só por `set_favorite` e `list_my_favorites`, da própria conta; o
    `is_favorite` dos cartões lê só `auth.uid()` (falso para visitante); nenhum salão nem
    leitura pública diz quem favoritou; limite de 500 com trava por conta.
12. **Busca.** `p_min_rating` validado (1 a 5) e só passa lugar com 3 ou mais no ar; "Melhor
    avaliados" e a relevância usam a nota só a partir de 3 (abaixo disso, nulo e 0,5 fixo),
    então não dá para deduzir nota escondida. Todos os textos vão como parâmetro; o cursor
    das listas é validado por expressão regular.
13. **Testes.** `npx supabase test db`: 62 arquivos, 2.203 testes, todos passam. Rodei de novo
    com o fuso do banco em `Pacific/Kiritimati` (+14) e em `Pacific/Pago_Pago` (−11): todos
    passam. `supabase/tests/concurrency/run.sh`: todos os cenários com um vencedor.

## O que não consegui verificar

- **A hora do dia.** Variei o fuso da sessão, mas não o relógio do contêiner; os testes novos
  usam `p_now` fixo para as regras com horário, o que reduz o risco, mas não rodei a suíte
  em outra hora.
- **A limpeza dos arquivos de ponta a ponta.** A `account-cleanup` ainda não tem o passo das
  fotos (T059 aberta); conferi a fila e as funções pela `service_role`, não a remoção real.
- **A ferramenta do admin.** Os comandos `reviews`, `takedown --review | --review-photo`,
  `restore` e `dismiss` ainda não existem; o movimento entre `review-media` e `review-held`
  não foi testado.
- **O Storage da nuvem.** Testei o Storage local; cabeçalhos como `nosniff` e o cache da CDN
  da nuvem não foram conferidos.
- **O app.** Não li nem rodei o código Flutter da spec 007.

## Reconferência de 02/12/2026

**Commit revisado: `29f7eef`** (cabeça final de `feat/007-db-reviews`). Reconferi só o que
entrou depois de `07b5cba`, na pilha local completa, com a mesma independência. Em `29f7eef`:
`db reset` limpo, `supabase test db` com 62 arquivos e 2.231 testes, todos passando,
`db lint` sem erros, e `concurrency/run.sh` com todos os cenários passando (incluindo os
novos 13, do freio, e 14, da avaliação contra a exclusão da conta).

### Resultado por ponto

| Commit | O que confere | Resultado |
|---|---|---|
| `ce2e9d2` | frases da spec 005 no `notification_text` | ok: só texto (sem preposição ou artigo antes do salão, ponto no meio). Nenhuma chave, destinatário ou dado novo. O fixture `list_my_notifications` muda só o `body` |
| `1a9cb74` | fila de reter e soltar, substituída por `29f7eef` | ok: não sobra nada. Sem coluna `held`, sem gatilho de sincronia, sem ação `hold` ou `release`, sem bucket `review-held` (só `review-media`, com `public = false`). A fila aceita só `bucket = 'review-media'` |
| `3fca8e2` | achado 2, nome nunca reaproveitado | **corrigido.** Apagada a avaliação, reenviar o mesmo caminho dá `review_photo_name_used`. Depois de a limpeza apagar os arquivos (pela API com a `service_role`), subir de novo no mesmo nome é recusado para a autora e para outra conta (403). O nome vai para `private.review_media_retired_names` (RLS ligado, sem grant) |
| `be834aa`, `e730eed` | achados 4, 5 e 9: trava do perfil, freio e corridas | ok, com resíduo aceitável (abaixo). O cenário 14 (cinco rodadas de envio contra exclusão da conta) termina consistente. O conteúdo do arquivo continua sem conferência, mas o bucket privado tira o abuso de hospedagem: um arquivo que não está numa avaliação no ar só abre para quem subiu e para o admin |
| `5cb16a3` | achados 6 e 8, nota 10 | **corrigido.** As linhas de `reviews` escritas pela autora ou pela exclusão saem sem `actor_id` (`self` ou `system`) e sem `appointment_id`. A do admin e a do salão mantêm quem fez. `review_report.requested` sem a nota livre (0 linhas com `note`). `require_review_member` confere quem chama antes de travar |
| `29f7eef` | achado 1 e nota 12: bucket privado | **corrigido**, com um resíduo nos endereços assinados (abaixo). A política de upload do admin e o `review-held` saíram |

### O freio de 18 (residual)

Pela API do Storage: 25 envios em paralelo de uma conta nova passaram 20 vezes (em duas
contas). 40 envios de 3 MB passaram 21 vezes. 100 envios passaram 18 vezes. O excesso fica
em poucos arquivos por rajada e não cresce com o paralelismo. O que dá para abusar: cerca de
20 arquivos de até 5 MB por conta completa por dia (uns 100 MB), legíveis só por quem subiu
e apagados pela limpeza do órfão em até cerca de 48 h. Para encher a cota de 1 GB do plano
gratuito, seriam umas dez contas com cadastro completo (código por e-mail) no mesmo dia.
**Aceitável para o beta.** Se precisar de número exato, a saída é uma reserva de nome por
RPC (transação de verdade, contada com trava) que a política de upload exige. Sugiro
acompanhar o tamanho do bucket.

### O bucket privado, atacado

Matriz pela API do Storage, com uma foto real enviada pela autora e publicada. "Abre" é 200
em `/storage/v1/object/authenticated/review-media/<nome>`; "não" é 400.

| Situação | anon | outra cliente | autora | dona | profissional | membro inativo | dona de outro salão | admin |
|---|---|---|---|---|---|---|---|---|
| subida, sem avaliação | não | não | abre | não | não | não | não | abre |
| publicada (as duas versões) | abre | abre | abre | abre | abre | abre | abre | abre |
| avaliação tirada do ar | não | não | abre | abre | abre | não | não | abre |
| devolvida | abre | abre | abre | abre | abre | abre | abre | abre |
| foto tirada do ar sozinha | não | não | abre | abre | abre | não | não | abre |
| foto devolvida | abre | (todos) | | | | | | |
| falta | não | não | abre | não | não | não | não | abre |
| volta da falta | abre | (todos) | | | | | | |
| salão suspenso | não | não | abre | abre | abre | não | não | abre |
| salão de volta | abre | (todos) | | | | | | |
| apagada pela autora | não | não | abre (até a limpeza) | não | não | não | não | abre |

- Toda saída do ar fecha **na hora** para `anon` e para as outras contas, e reabre quando o
  estado volta. Sem job e sem arquivo para mover.
- `/object/public/review-media/...` dá 400 em todos os casos.
- Ninguém sobrescreve (`x-upsert` 400 até para a autora) nem apaga (cliente e admin 400). Só a
  `service_role` apaga, pela fila.
- **Endereço assinado:** só é emitido para quem pode ler agora (`anon` numa foto fora do ar
  recebe 404). Mas um endereço emitido **antes** continua valendo até o prazo que quem pediu
  escolheu, enquanto o arquivo existir. Prova: `anon` pediu um endereço com
  `expiresIn = 315360000` (10 anos) com a foto no ar. Ele continuou respondendo 200 depois
  da retirada da avaliação, da retirada da foto e da falta, e só caiu (400) quando a limpeza
  apagou o arquivo. Nos casos que guardam o arquivo (tirada do ar, falta por até 7 dias,
  salão suspenso ou encerrado), a janela é **o prazo escolhido por quem pediu, sem limite no
  servidor**. Ver achado 13.
- **`can_read_review_media` como oráculo:** para `anon`, responde só "este nome exato abre
  agora" (verdadeiro para foto no ar, falso para um uuid sorteado). Para uma conta logada, o
  `p_owner_id` vem de quem chama, então passar o próprio id dá verdadeiro para qualquer nome:
  não ensina nada, e o Storage usa o `owner_id` real da linha. Não revela situação de foto
  de outro salão nem se uma foto fora do ar existe. Os nomes têm 122 bits sorteados.
- **Leitura do salão:** só membros ativos do salão da avaliação, e só enquanto ela está
  publicada ou tirada do ar. Membro inativo e dona de outro salão leem só o que é público. A
  profissional lê a tirada do ar, como a NGW-05 mostra a ela.
- **Leitura da autora:** abre sempre o que ela subiu, até depois da retirada (é conteúdo
  dela). Depois da exclusão da conta, as linhas das fotos somem na hora (`anon` não lê), e
  os arquivos esperam a limpeza. Só o token dela, ainda válido até expirar, leria o próprio
  arquivo nesse intervalo.
- **Listagem:** `POST /object/list/review-media` como `anon` lista os nomes de **todas** as
  fotos públicas agora, de todos os salões, com `id`, datas, `eTag` e tamanho. Não traz dono,
  avaliação nem salão. A cliente logada vê também os próprios envios. Não vaza nada que as
  leituras públicas não deem, mas facilita copiar tudo de uma vez. Ver nota 14.

### Achados novos

| # | Severidade | O que | Bloqueia o envio? |
|---|---|---|---|
| 13 | Médio | endereço assinado emitido com a foto no ar continua valendo depois da retirada, pelo prazo que quem pediu escolher (testado com 10 anos), enquanto o arquivo existir | não |
| 14 | Nota | a listagem do bucket entrega a `anon` os nomes de todas as fotos públicas | não |

**13. Correção sugerida:** o app nunca pede endereço assinado, só usa o `authenticated` (que
fecha na hora). Para fechar também o endereço que um terceiro pediu de propósito, há duas
saídas. (a) Quando a foto sai do ar guardando o arquivo (tirada do ar, falta, suspensão), a
`account-cleanup` move o arquivo para um nome novo e atualiza `review_photos.path` (o nome
antigo vai para os aposentados), e o endereço antigo morre. (b) Aceitar e documentar: quem
pediu o endereço com a foto no ar também podia baixar o arquivo, então o ganho real dele é
só continuar servindo a cópia pelo Storage da Horélia. Recomendo (b) no beta, com o app sem
endereço assinado, e (a) se aparecer abuso. Pela régua do orquestrador, é médio: a foto de
uma pessoa continua alcançável depois de sair do ar, e a janela não tem limite. Mas exige
ação deliberada enquanto a foto estava no ar, então não segura o envio.
**Teste:** nenhum pgTAP alcança (é do Storage). Um cenário E2E ou de script que emite o
endereço, tira do ar e confere a política documentada.

**14.** Aceitável. Se incomodar, as fotos públicas podem ser servidas por uma função em vez
do `select` do Storage, o que tira também a listagem. Mas isso volta o custo da troca.

### Achados que esperam o dono (3, 7 e o limite do novo pedido)

Não implementados, de propósito. Nenhum deles segura o envio do banco: nenhuma avaliação,
foto ou resposta de cliente existe na nuvem até o app da spec 007 ir para as lojas, e as
três correções propostas mexem só em leitura (3), num relatório do admin (7) e numa regra
de `request_review_analysis` (limite). Cabem numa migration seguinte sem mudar dado já
gravado. Com a nota fora do histórico (`5cb16a3`), o achado 6 vira só "pedido sem limite
depois de cada recusa", que enche a fila do admin e não expõe a cliente. **O 3 deve estar
decidido antes de o app publicar avaliações**: é o único que expõe uma pessoa ao público.

### Veredito final

**Pode enviar** (`29f7eef`). Os achados 1, 2, 4, 5, 6 (a nota), 8, 9 e as notas 10 e 12
foram corrigidos e reconferidos. Fica aberto: o 13 (médio, sem bloqueio: o app não deve usar
endereço assinado), a nota 14, o 3 e o 7 (decisão do dono) e o limite do novo pedido de
análise. Continua de pé a condição de ordem: a T059 (`account-cleanup` esvaziando a fila)
vai para a nuvem antes de o app liberar fotos.

**Não rodei:** o Storage e a CDN da nuvem (só o local); a `account-cleanup` de verdade
apagando arquivos (simulei com a `service_role` pela API); a suíte em outra hora do relógio.
