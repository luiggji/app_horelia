# Revisão de segurança da cadeia da spec 005 (T136)

Revisão independente, feita em 01/12/2026 sobre a `main` em `d01d66d`. Cobre o banco, o
Realtime, a Edge Function `dispatch-notifications`, o app da cliente e o Horélia Negócios
na web. Não corrige nada: cada achado traz a correção proposta. A T136 continua aberta até
as correções entrarem.

## Veredito

**Nenhum vazamento entre salões e nenhum dado pessoal fora do lugar.** O banco está
sólido: RLS e `GRANT` certos em todas as tabelas da agenda, todas as funções
`security definer` com `search_path` vazio, chamador conferido, nenhuma escrita direta e o
Realtime fechado por tópico. O recado não sai em sinal, aviso, e-mail nem log.

Dois achados médios, nenhum de segurança no sentido estrito:

1. A CSP do `_headers` bloqueia dois estilos que o Flutter injeta, e o campo de e-mail da
   tela de entrar aparece com o texto dobrado. **Bloqueia a publicação do Negócios na web**
   como está.
2. A function trata como final o erro 401/403 do Resend: uma chave errada ou trocada perde
   os avisos daquele período para sempre. Não bloqueia o beta, mas deve ser corrigido antes
   de ligar o canal de e-mail.

O resto é baixo ou informativo.

## Achados (do mais grave ao menos grave)

### 1. Média: a CSP quebra os campos de texto do Negócios

- **Onde:** `apps/negocios/web/_headers`, linha 5.
- **O que está errado:** a política não tem `style-src`, então vale `default-src 'self'`.
  O motor do Flutter web injeta elementos `<style>` (por exemplo, o que esconde o campo
  nativo usado para digitar). O navegador recusa os dois. Resultado: o texto de exemplo
  "seu@email.com.br" do campo de e-mail aparece duas vezes, sobreposto, na tela de entrar.
- **Prova:** `flutter build web --no-web-resources-cdn` (o mesmo modo do ADR-0031) contra a
  pilha local. Servi o build com a CSP do `_headers`, só trocando `<projeto>` pelo endereço
  local e tirando o host do Sentry, e abri no Chromium (Playwright). Saíram duas recusas
  `style-src-elem inline` ("Applying inline style violates ... 'default-src 'self''").
  Comparei com o mesmo build sem CSP: sem recusas, e o campo aparece normal. O app sobe
  nos dois casos.
- **Também (raciocinado, não reproduzido):** o build padrão, sem `--no-web-resources-cdn`,
  busca o CanvasKit em `https://www.gstatic.com/flutter-canvaskit` (está no
  `flutter_bootstrap.js` gerado). Com `script-src 'self'`, ele não carregaria. O job
  `negocios-web` (T132) ainda não existe e precisa usar a opção.
- **Correção proposta:** acrescentar `style-src 'self' 'unsafe-inline'` no `_headers` e
  registrar o motivo no ADR-0031, que já prevê isso ("estilo embutido"). Só estilo, nunca
  script. Os hashes dos dois blocos mudam com a versão do motor, então não servem. Na T132,
  o job de publicação usa `--no-web-resources-cdn` e um passo confere que o build não
  contém `gstatic.com` no `flutter_bootstrap.js`. Vale também abrir o build publicado e
  conferir o console antes do primeiro salão.

### 2. Média: erro 401/403 do Resend vira falha final

- **Onde:** `supabase/functions/dispatch-notifications/handler.ts`, linhas 189 a 196, e
  `supabase/migrations/20261126120700_add_notification_scheduling.sql`, linha 569.
- **O que está errado:** a function separa só 429 e 5xx. Todo o resto vira `resend_4xx`,
  e `finish_notification_delivery` dá esse código como final na primeira tentativa. Isso
  inclui 401 e 403 (chave errada, revogada ou trocada; domínio ainda não verificado) e 409
  (conflito da chave de idempotência). Durante uma troca de chave, todo aviso que vencer
  falha para sempre, sem nova tentativa.
- **Prova:** raciocinado, não reproduzido (lido no código e no SQL; o teste da function só
  cobre 422).
- **Correção proposta:** a function manda 401, 403 e 409 com um código próprio que pode
  ser tentado de novo (por exemplo, `resend_auth` e `resend_conflict`) e só 400 e 422 como
  `resend_4xx`. O SQL não muda, porque já tenta de novo todo código que não é
  `resend_4xx`. Fica um teste por código.

### 3. Baixa: sem as chaves do Resend, os avisos somem sem aviso

- **Onde:** `supabase/functions/dispatch-notifications/handler.ts`, linhas 135 a 140;
  `index.ts`, linhas 13 e 14.
- **O que está errado:** sem `RESEND_API_KEY` ou `NOTIFICATIONS_FROM`, cada envio pego
  termina como `skipped/not_configured`, que é final. Se o canal for ligado antes das
  chaves, os avisos daquele intervalo se perdem e só fica o código no log. O comportamento
  segue o contrato e falha do lado seguro (nada é enviado), mas sem alerta.
- **Prova:** raciocinado, não reproduzido.
- **Correção proposta:** quando o canal de e-mail está ligado e falta chave, responder 500
  sem pegar nenhum envio, para eles ficarem na fila. Ou, no mínimo, pôr no
  `supabase/README.md` a ordem certa: chaves primeiro, canal depois.

### 4. Baixa: pessoa tirada do salão ainda vê a agenda numa aba aberta

- **Onde:** `apps/negocios/lib/features/agenda/ui/view_models/agenda_view_model.dart`,
  linhas 185 a 205; política `agenda_topics_select` em
  `supabase/migrations/20261126120900_add_agenda_realtime.sql`.
- **O que está errado:** toda leitura nova é recusada na hora (`require_salon_member`
  confere o vínculo a cada chamada), e a tela vai para "sem permissão". Mas a aba só lê de
  novo quando chega um sinal, quando volta para a frente ou quando a conexão volta. Uma aba
  parada continua mostrando os nomes e os horários que já carregou. E o Realtime confere a
  política ao entrar no canal e quando o token é renovado: até lá (no máximo uma hora,
  `jwt_expiry = 3600`) os sinais continuam chegando. Eles só trazem dias e ids de
  profissionais, e cada um faz a aba ler de novo e ser recusada.
- **Prova:** a recusa foi provada (sondagem abaixo e testes 070 e 126). O tempo do Realtime
  foi raciocinado, não reproduzido.
- **Correção proposta:** no Negócios, ler de novo a cada 5 minutos enquanto a aba está
  visível. Nada muda no banco.

### 5. Baixa: a sessão do Negócios fica no `localStorage`

- **Onde:** `packages/horelia_data/lib/src/session/secure_storage.dart`, linha 11.
- **O que está errado:** na web, o `flutter_secure_storage` grava no `localStorage`, com a
  chave de cifra ao lado. Para um ataque de script injetado, é o mesmo que texto puro. A
  sessão também sobrevive ao fechar a aba, e sair numa aba não derruba as outras até o
  token vencer (o token de renovação é revogado, então elas caem na próxima renovação).
- **Prova:** leitura do código; a fonte do pacote não foi aberta.
- **Correção proposta:** registrar como risco aceito no ADR-0031 ou em
  `docs/engineering/chaves-e-segredos.md`. A CSP sem script embutido é o que segura isso,
  então ela nunca ganha `'unsafe-inline'` em `script-src`. Opcional: ouvir o evento
  `storage` para sair em todas as abas.

### 6. Baixa: app da cliente fica no tópico da conta anterior

- **Onde:** `apps/cliente/lib/features/appointments/data/repositories/supabase_appointments_repository.dart`,
  linhas 51 a 71, e `notifications/.../supabase_notifications_repository.dart`, linhas 68 a
  100.
- **O que está errado:** os dois fluxos leem o id da conta uma vez só, quando começam a
  ouvir. No "Sair" normal a tela inicial fecha e tudo se refaz. Quando o servidor encerra a
  sessão, o app volta a convidada sem sair da tela inicial. Se ela entrar de novo ali, fica
  sem sinais ao vivo da conta nova. O impacto é de funcionamento: o sinal não traz dado, e
  a política só deixa ouvir o próprio tópico.
- **Prova:** leitura do código.
- **Correção proposta:** assinar de novo quando a sessão muda (`watchSession`) ou refazer a
  tela inicial na troca de sessão.

### 7. Baixa: os e-mails ao salão vão para um endereço não confirmado

- **Onde:** `supabase/migrations/20261126120700_add_notification_scheduling.sql`, linha
  477 (`establishments_private.contact_email`).
- **O que está errado:** a dona pode mudar o e-mail de contato sem confirmação, e os
  e-mails da Horélia passam a ir para qualquer endereço. O conteúdo não tem dado da
  cliente, e o volume depende dos agendamentos.
- **Prova:** raciocinado, não reproduzido.
- **Correção proposta:** depois do beta, confirmar o e-mail de contato ou mandar para o
  e-mail confirmado da dona. No beta por convite, aceitar.

### 8. Baixa: não há limite de agendamentos por conta no conjunto dos salões

- **Onde:** `private.book_appointment_at` em
  `supabase/migrations/20261126120500_add_client_booking_rpcs.sql`, e o limite
  `max_future_bookings_per_client` (de 1 a 20, padrão 3) em `20261126120000`, linha 184.
- **O que está errado:** o limite vale por salão. Criar conta é só um código por e-mail.
  Algumas contas falsas lotam a agenda de um salão. O banco impede conflito, mas não impede
  abuso.
- **Prova:** raciocinado, não reproduzido.
- **Correção proposta:** no beta fechado, aceitar e acompanhar. Antes de abrir nas lojas,
  limitar agendamentos futuros por conta no total e por hora, numa migration nova.

### 9. Baixa: testes com recado de saúde e um teste que não prova nada

- **Onde:** `supabase/functions/dispatch-notifications/handler_test.ts`, linha 40 (`note:
  "Tenho alergia a tinta"`) e linhas 249 a 253; os testes pgTAP 128 e 129 usam "alergia" e
  "saúde" do mesmo jeito.
- **O que está errado:** os textos são fictícios e servem de isca para provar que o recado
  não aparece, mas parecem dado de saúde. E o teste "o e-mail ao salão não tem o nome da
  cliente" procura "Maria" num envio que nunca teve o nome, então sempre passa. Não há
  teste de escape de HTML (um salão chamado `<script>`) nem dos códigos 401, 403 e 409.
- **Prova:** leitura dos testes.
- **Correção proposta:** trocar por uma isca neutra (por exemplo `RECADO_ISCA_7f3a`), pôr
  o nome no envio do teste do salão antes de conferir que ele não sai, e acrescentar os
  testes de escape e dos códigos do achado 2.

### 10. Baixa: cabeçalhos que faltam na web

- **Onde:** `apps/negocios/web/_headers`.
- **O que está errado:** sem `base-uri` (o `default-src` não cobre) e sem
  `Strict-Transport-Security`.
- **Prova:** leitura do arquivo.
- **Correção proposta:** acrescentar `base-uri 'self'` e `object-src 'none'` na CSP, e
  `Strict-Transport-Security: max-age=31536000` quando o domínio próprio entrar.

### Informativos (sem correção necessária agora)

- **Funções do `net` executáveis por `anon` e `authenticated`.** O gatilho do Supabase dá
  esse `EXECUTE`, e a migration não consegue revogar (já está explicado em `20261124182200`,
  linhas 13 a 22). Provei que a API não chega lá: `POST /rest/v1/rpc/http_post` com
  `Content-Profile: net` responde `PGRST106 Invalid schema: net`. O `net` nunca entra nos
  schemas expostos.
- **Linhas do `claim_notification_deliveries` sem zod** (`index.ts`, linha 93). Vêm de uma
  função nossa, então o risco é baixo. Uma linha malformada derruba a execução com 500, e o
  envio só volta depois de 15 minutos.
- **Assunto do e-mail sem escape** (`templates/appointment_confirmed.ts`, linha 151). Ele
  vai como campo JSON para o Resend, não como cabeçalho cru.
- **Sentry na web** pode levar a URL com ids de salão e de agendamento. São ids, sem dado
  pessoal.
- **Os horários livres são públicos por profissional.** As funções de horário livre dizem a
  qualquer visitante quais profissionais estão livres em cada horário. Faz parte da escolha
  de profissional.
- **Bloqueio de uma profissional compartilhada.** Um salão pode bloquear uma profissional
  que atende em dois salões, e o bloqueio vale para os dois (no máximo 24 horas por
  bloqueio). É a regra de uma pessoa num lugar só.

## Conferido e certo

- **Testes do banco:** `npx supabase db reset` e `npx supabase test db` locais: 48
  arquivos, 1.639 testes, todos passando. `npx supabase db lint --schema public,private
  --fail-on error`: sem erros.
- **RLS e GRANT (consulta ao catálogo):** as 38 tabelas de `public` têm RLS. Nenhuma tem
  `select` para `anon`, e nenhuma tem `insert`, `update` ou `delete` para `authenticated`.
  `notification_deliveries` não tem nem `select`. As tabelas de `private` têm RLS sem
  `GRANT`. Pela API, `anon` lendo `appointments` e `notification_deliveries` recebe
  `42501`.
- **`security definer`:** nenhuma função de `public` ou `private` sem
  `search_path = ''`. `anon` só executa as funções públicas de leitura e as três de
  horário livre. `claim_notification_deliveries` e `finish_notification_delivery` só
  rodam pela `service_role`. Em `private`, `authenticated` só executa os ajudantes das
  políticas. Os schemas `private`, `pgmq`, `cron` e `vault` não têm `usage` para `anon`,
  e pela API o `private` responde `PGRST106`.
- **Entre salões (sondagem como dona do salão 1, dentro de `begin … rollback`):** o
  `can_listen_topic` deixa ouvir o próprio `agenda:` e recusa o de outro salão e o
  `client:` de outra pessoa. A dona lê zero agendamentos do outro salão. `get_salon_agenda`
  e `block_agenda_time` com o outro salão dão `forbidden`. Gravar em `realtime.messages`
  é recusado pela RLS, porque só o banco transmite.
- **Funções do salão:** `assert_staff_action` responde igual (`not_found`) a id
  desconhecido e a id de outro salão. A profissional só vê e age nos horários dela, e só
  dona e gerência corrigem um fechamento. `update_booking_rules` é só para a dona ou a
  admin, e confere cada chave e cada faixa. O motivo do cancelamento pelo salão vai só para
  o histórico, que só a dona lê.
- **Funções da cliente:** todas pegam a conta do token, nunca de um parâmetro. Agendar
  confere conta completa e não excluída, salão que aceita agendamento, horário calculado
  pelo banco, limite por salão, sobreposição e a entrada da lista de espera dela. Preço e
  duração vêm do catálogo, nunca do app. Ler, marcar como lido e "Quero a vaga" conferem o
  dono do aviso.
- **Recado e dados pessoais:** o sinal leva só ids e dias (teste 129 com lista fechada de
  chaves). O aviso não leva o recado (teste 128). O `appointment_payload` dos e-mails não
  tem recado nem dado da cliente. O histórico de agendamentos guarda só situação, horários
  e totais. As respostas de exemplo em `supabase/tests/fixtures/rpc` usam dados fictícios
  ("Cliente Local", `+55439000000xx`, "Recado de teste").
- **Tarefas agendadas e fila:** cada tarefa tem a própria trava, e a limpeza noturna segue
  mesmo quando uma parte falha (o aviso `purge-deliveries ... P0001` no teste 127 é essa
  falha, de propósito). A fila `agenda_openings` fica no `pgmq`, sem acesso pela API.
- **Function:** o segredo vem do ambiente. Se ele falta ou tem menos de 32 caracteres, a
  function responde 500 antes de qualquer coisa, e a comparação leva tempo constante.
  `verify_jwt = false` combina com o segredo próprio. O corpo é conferido com zod estrito.
  O claim usa `FOR UPDATE SKIP LOCKED`, a chave de idempotência do Resend é o id do envio,
  são no máximo 6 tentativas e um envio preso volta depois de 15 minutos. O log só tem
  campos fixos e códigos, e o corpo da resposta do Resend é descartado sem ler. O HTML é
  escapado, e os links saem só de `NEGOCIOS_WEB_URL` ou de `wa.me` com dígitos.
- **Apps:** só a URL e a chave publicável. A configuração recusa `sb_secret_` e o JWT da
  `service_role` ao iniciar. Nenhuma chave secreta no repositório. No celular, a sessão
  fica no `flutter_secure_storage`. O Sentry roda com `sendDefaultPii=false`, sem
  captura de tela, e o `beforeSend` tira usuário, e-mail, telefone, código e JWT. O
  PostHog identifica só pelo id da conta, sem gravação de sessão, e fica desligado na
  web. Os eventos levam só nome fixo e código. Nenhum `print` com dado pessoal.
- **Regras 15 e 17:** toda tela aberta por link confere o id com a sessão dela (cliente)
  ou com o vínculo (Negócios). Nenhum id do link é aceito sem conferir. As ações do
  detalhe vêm do servidor, e a tela só esconde botões. Os prazos que o app confere antes
  são só aviso: o banco decide.
- **Web:** o manifesto não tem nada sensível. O `_headers` vai junto para o build, e
  `frame-ancestors 'none'`, `nosniff`, `Referrer-Policy` e `Permissions-Policy` estão
  certos.

## O que não deu para conferir

- **Deno:** a sessão da revisão não tinha Deno. `deno fmt`, `lint`, `check` e `test` da
  function não rodaram, então fica com o CI.
- **Realtime de ponta a ponta:** não houve teste com um cliente WebSocket de verdade.
  Entrar no canal foi provado pela política e pelo `can_listen_topic`, não pela conexão.
  O tempo até um membro tirado do salão parar de receber sinais é raciocinado.
- **Projeto na nuvem:** não foi tocado. Ficam com o dono: "Allow public access" do Realtime
  desligado, o `net` fora dos schemas expostos e os segredos da function e do Vault.
- **Desempenho das funções públicas de horário livre:** medi só com o seed, que não tem
  agenda cheia (cerca de 40 ms por mês). Isso fica com o roteiro de desempenho.
- **Build publicado:** o job `negocios-web` (T132) não existe. A CSP foi conferida num
  servidor local que imita o `_headers`, não no Cloudflare.
- **Aparelho:** nada foi conferido no celular.
