# Passo a passo do dono

Atualizado em 15/12/2026. É a lista do que só o dono faz, na ordem que mais destrava.
Quando terminar um item, diga ao orquestrador a frase entre aspas. O orquestrador mantém
este arquivo em dia; o estado completo fica em `ORQUESTRADOR.md`, seção 4.

**Regra de sempre:** chave e senha nunca vão no chat nem no git. Elas vão no arquivo de
configuração do seu computador ou no painel (Supabase, GitHub, Google).

---

## Agora, na ordem

1. **"pode enviar o banco da 010"**: o banco da 010 (63 commits, 25 migrations) está pronto e
   revisado; o app da 010 vai logo depois, sem mudar o banco.
2. **1b. "Falar com a Horélia"** (dois minutos): o seu WhatsApp e e-mail na configuração.
3. **3.1 Token do CI** (dois minutos): destrava a publicação das funções.
4. **3.2 Painel do Supabase**: login por código de verdade e limpeza de contas.
5. **3.4 Firebase e Sentry**: o push no Android precisa dele para a prova no celular.
6. **3.3 Google**: login com Google e a chave fixa do `stg`.
7. **3.5 Domínio, Resend, Cloudflare e advogado**: o Negócios na web e os e-mails da agenda.
8. **4. Celular no USB**: o orquestrador avisa quando ligar.

## 0. CI do GitHub: liberado em 07/12/2026 (repositório público por um tempo)

**Feito.** Conferido em 15/12/2026: o CI roda a cada envio na `main`, e só a publicação das
funções falha (item 3.1). O dono deixou o repositório público para o Actions voltar a rodar. Recomendação: voltar
para privado depois desta rodada de envios e pôr o limite de gasto abaixo (US$ 10 a 15 por mês).
Antes de entrar salão de verdade, o repositório tem de estar privado.

### Como era

Os minutos grátis do GitHub Actions do mês acabaram (aviso: "recent account payments have
failed or your spending limit needs to be increased"). Sem o CI, nada novo é conferido nem
vai para a nuvem.

1. No GitHub: foto do perfil → Settings → **Billing and plans** → **Spending limits** →
   Actions → ponha um limite de **US$ 15 por mês** (precisa de um cartão cadastrado). Só se
   paga o que passar dos minutos grátis.
2. Se a mensagem for de pagamento recusado, confira o cartão na mesma página.
3. Diga **"CI liberado"**.

## 1. Só responder (um minuto cada)

**Respondido em 07/12/2026: todos como recomendado.** Item 5 respondido em 15/12/2026: a
Horélia ainda não tem WhatsApp nem e-mail; até ter, o "Falar com a Horélia" leva ao WhatsApp e
ao e-mail pessoais do dono (item 1b).

Pode responder tudo numa mensagem, por exemplo: "1 a 9 como recomendado".

| # | O que é | Recomendação | Frase |
|---|---|---|---|
| 1 | Duas correções pequenas no banco (avaliações e avisos), já revisadas por uma revisão independente | enviar | "pode enviar o lote de ajustes do banco" |
| 2 | O banco do salão (serviços, equipe e horários pelo Negócios), nove migrations, revisão final dizendo "pode enviar". Vai depois do item 1 | enviar | "pode enviar o banco da 009" |
| 3 | Salão no teste grátis pode ter quantas profissionais ativas? Ex.: um salão com 7 profissionais testa e vê "7" | sem limite no teste; o limite do plano vale quando o plano for ativado | "teste sem limite" |
| 4 | A taxa de cancelamento em cima da hora, no painel do salão, é calculada sobre o quê? Ex.: "5%: 2 de 40 agendados" | sobre os agendados do mês | "sobre os agendados do mês" |
| 5 | Para onde vai o "Falar com a Horélia" (aviso de salão suspenso, equipe) | WhatsApp da Horélia e um e-mail; diga o número e o e-mail | "Falar com a Horélia: WhatsApp … e e-mail …" |
| 6 | Quando a dona lança uma folga, o aviso diz que a profissional está "ocupada em outro salão", sem dizer onde nem com quem | manter assim | "manter ocupada" |
| 7 | No app da cliente, "Sair de todos os lugares" vale em até 1 hora (no Negócios, na hora) | aceitar | "aceito 1 hora" |
| 8 | Pranchas das telas do Negócios (specs 008, 009 e 010), os textos dos avisos novos da 008 e os rascunhos dos 7 e-mails novos da 010 (convite, envio para análise, aprovado, devolvido, teste acabando, teste acabou, segundo passo zerado) | aprovar como estão; os ajustes entram na rodada de design | "pranchas aprovadas" |
| 9 | Encaixe em cima da hora: às 14h a Lívia pede para vir às 15h e o salão encaixa; às 14h20 ela cancela pelo app. É "no prazo"? | sim, como no exemplo que você aprovou: o que o salão marca já dentro do prazo pode ser cancelado sem a marca de "fora do prazo" até a hora do horário (já está feito assim) | "encaixe como no exemplo" |

As prévias das pranchas estão em `docs/design/previas/008/`, `009/` e `010/`.

### 1b. "Falar com a Horélia" com o seu WhatsApp e e-mail (dois minutos)

Os dois ficam fora do git, porque o repositório está público.

1. GitHub → repositório → Settings → **Environments → staging** → Environment variables → Add
   variable:
   - `HORELIA_CONTACT_WHATSAPP`: o número com 55 na frente, só números (`55` + DDD + número);
   - `HORELIA_CONTACT_EMAIL`: o e-mail.
2. Supabase → Edge Functions → **Secrets** → `HORELIA_OPS_EMAIL` com o mesmo e-mail (é para onde
   vão os avisos de salão enviado para análise).
3. No seu computador, se quiser ver no Chrome: os mesmos dois em `apps\negocios\config\dev.json`.
4. Diga **"contato configurado"**. Aparece no Negócios na próxima publicação.

### 1a. Conferir o banco novo na nuvem: feito em 15/12/2026

A última linha deu 12 (banco da 008), como esperado. O SQL Editor mostra só a resposta da
última linha; as outras três o CI já tinha conferido ao aplicar as migrations.

O CI aplicou em 07/12/2026 o lote de ajustes e o banco da 009 (11 migrations) e, logo depois,
o banco da 008. No painel do Supabase → **SQL Editor**, cole e rode:

```sql
select count(*) from private.salon_catalog_edits;   -- 0
select proname from pg_proc where proname in
  ('get_salon_services', 'preview_salon_change', 'update_business_hours', 'erase_staff_member_data');  -- 4 linhas
select pg_get_function_arguments('public.admin_import_salon_catalog'::regproc);  -- aparece p_replace_salon_edits
select count(*) from supabase_migrations.schema_migrations where version like '20261204%';  -- 12 (banco da 008)
```

Diga **"banco conferido"** (ou o que saiu diferente).

---

## 2. Mapa do Descobrir (vale para qualquer cidade)

**Feito em 07/12/2026** (chave criada, restrita e salva no `dev.json`). Falta só a prova no
celular (passo 4).

### Como o mapa funciona

- O mapa do Google cobre todas as cidades. **Não há nada a configurar por cidade.**
- Com a localização ligada, o Descobrir abre onde a cliente está. Sem localização, abre no
  centro de Santo Antônio da Platina.
- A cliente arrasta o mapa para outra cidade ou bairro e toca em **"Buscar nesta área"**:
  aparecem os salões dali.
- Um salão aparece no mapa quando tem **latitude e longitude** na planilha de importação
  (colunas `latitude` e `longitude` da aba do salão). Para pegar: no Google Maps do
  computador, clique com o botão direito em cima do salão; o primeiro item são os números,
  e um clique copia. Ex.: `-23,2958` e `-50,0778`.
- Salão que atende em casa aparece num ponto aproximado, nunca no endereço exato.
- Hoje o mapa é só no Android. iPhone e web vêm depois, com chaves próprias.

### Faturamento e custo

- O Google exige uma conta de faturamento (cartão) para ligar qualquer API do Maps, mesmo a
  grátis. Não existe "Google Cloud Pro": é pagar pelo uso, e só o que passar da faixa grátis.
- O mapa no app Android (**Maps SDK for Android**) não tem custo e não tem limite de uso. O que
  é cobrado por uso são outras peças (mapa na web, busca de endereços do Places, Street View),
  que a Horélia não liga agora.
- A chave fica presa ao app Android e só ao Maps SDK (passo 6), então ninguém a usa em outra
  coisa. O alerta de R$ 50 (passo 3) é só uma segurança a mais.

### O que fazer (uma vez, no computador)

1. Abra `console.cloud.google.com` com a sua conta Google. No seletor de projeto, no topo,
   crie o projeto **Horelia**. (Use este mesmo projeto depois para o login com Google.)
2. **Faturamento:** menu ☰ → Faturamento → vincule uma conta de faturamento (cartão). O
   mapa no celular deve ficar na faixa grátis do Google no beta.
3. **Alerta de gasto:** Faturamento → Orçamentos e alertas → Criar orçamento → R$ 50, com
   avisos em 50%, 90% e 100%. Ele avisa por e-mail; não bloqueia sozinho.
4. **Ligar o mapa:** ☰ → APIs e serviços → Biblioteca → busque **Maps SDK for Android** →
   Ativar.
5. **Pegar a SHA-1 do seu computador.** O mais fácil: peça à sessão do Claude no seu
   computador "pegue a SHA-1 da chave de debug do Android". Ou, no PowerShell:

   ```bash
   & "C:\Program Files\Android\Android Studio\jbr\bin\keytool.exe" -list -v -keystore "$env:USERPROFILE\.android\debug.keystore" -alias androiddebugkey -storepass android -keypass android
   ```

   Copie a linha `SHA1:` (no formato `AA:BB:CC:...`). A SHA-1 não é segredo.
6. **Criar a chave:** ☰ → APIs e serviços → Credenciais → Criar credenciais → Chave de API.
   Abra a chave criada e edite:
   - Nome: `Mapa Android dev`.
   - Restrições de aplicativo: **Apps Android** → Adicionar → pacote
     `br.com.horelia.cliente.dev` e a SHA-1 do passo 5.
   - Restrições de API: **Restringir chave** → marque só **Maps SDK for Android**.
   - Salvar. Pode levar até 5 minutos para valer.
7. **Colar a chave no seu computador:** copie a chave (Mostrar chave), abra
   `apps\cliente\config\dev.json` e cole no campo `"GOOGLE_MAPS_ANDROID_KEY": ""`, entre as
   aspas. Salve. Esse arquivo não vai para o git. **Não mande a chave no chat.**
8. **Feito em 07/12/2026** (chave criada, restrita e salva no `dev.json`). Diga **"chave do mapa criada"**. O orquestrador avisa quando ligar o celular no USB
   (scrcpy), e a bancada roda os passos M1 a M9 de `bancada-no-celular.md`, seção 4.4. Se o
   mapa abrir cinza, sem ruas, a chave ou a restrição está errada.

### Depois (não agora)

- Chave do `stg` (o app que o CI gera): espera a chave fixa de assinatura do `stg` (item 3.3
  abaixo). Pacote `br.com.horelia.cliente.stg` e a SHA-1 dessa assinatura; a chave vai num
  segredo do GitHub, e o orquestrador liga o CI nela.
- Chaves do iPhone e da web: quando o mapa entrar nessas plataformas.

---

## 3. Contas e chaves

Passo a passo detalhado de cada uma em `docs/engineering/chaves-e-segredos.md` e
`supabase/README.md`.

### 3.1 Token do CI (destrava a publicação das funções)

O CI falha sempre na etapa de publicar as funções (falta a permissão Edge Functions
Read-write no token).

1. No Supabase: Account → Access Tokens → gere um token novo com **Edge Functions:
   Read-write** (além do que o antigo tinha).
2. No GitHub: repositório → Settings → **Environments → staging** → `SUPABASE_ACCESS_TOKEN`
   → Update. Tem que ser no Environment `staging`, não em "Repository secrets".
3. Diga **"token do CI trocado"**.

### 3.2 Painel do Supabase (login de verdade e limpeza de contas)

1. **Login por código:** Authentication → Email: código de 6 dígitos, validade 600
   segundos; os dois modelos de e-mail com `supabase/templates/access-code.html`; SMTP do
   Resend; telefone desligado (`specs/003-conta-e-acesso/contracts/auth-config.md`).
2. **Realtime:** desligue "Allow public access".
3. **Limpeza de contas:** `ACCOUNT_CLEANUP_SECRET` em Edge Functions → Secrets, e no Vault
   `account_cleanup_secret` e `account_cleanup_url` (confira os que faltam).
4. Diga **"painel do Supabase pronto"**.

### 3.3 Google (login com Google e assinatura do `stg`)

No mesmo projeto **Horelia** do mapa: tela de consentimento OAuth e dois clientes (web e
Android, com a SHA-1). E uma chave fixa de assinatura para o app `stg`. Diga **"Google
pronto"**.

### 3.4 Firebase e Sentry (push no Android)

Projeto no Firebase com os apps `dev` e `stg`, os dois `google-services.json`, a chave de
envio do push e o DSN do Sentry das funções. Diga **"Firebase pronto"**; a prova é no
celular.

### 3.5 Domínio, e-mail, web do Negócios e advogado

- **Domínio da Horélia** e o domínio de envio no Resend (avisos por e-mail da agenda).
- **Cloudflare:** conta e token para publicar o Negócios na web, e as chaves do Turnstile
  (o "não sou robô" do login). Crie uma vez o projeto do Cloudflare Pages `horelia-negocios`
  ("Direct Upload", branch de produção `main`); o CI publica nele e não cria outro.
  Depois da primeira publicação, ponha o endereço dele (por exemplo
  `https://horelia-negocios.pages.dev`) em Supabase → Edge Functions → **Secrets** →
  `NEGOCIOS_ALLOWED_ORIGINS`. Sem isso, o segundo passo do painel não funciona no navegador.
  Quando tiver o domínio, acrescente-o, separado por vírgula.
- **Páginas de Termos e de Privacidade** (`TERMS_URL`, `PRIVACY_URL`).
- **Advogado:** LGPD, menores de idade, análise de uso ligada ou desligada por padrão,
  termo de autorização de fotos e o perfil da profissional que exclui a conta.

### 3.6 Foto final

A foto da tela de entrar do Negócios (hoje é uma do kit).

---

## 4. Celular e rodada de design

1. **Celular:** depuração USB ligada e o computador autorizado (o `adb` fica em
   `%LOCALAPPDATA%\Android\Sdk\platform-tools`). O orquestrador avisa quando conectar.
2. **Bancada:** a sessão do Claude no seu computador roda `bancada-no-celular.md` (o modo
   de demonstração já funciona hoje) e devolve a tabela da seção 6.
3. **Ajustes de design:** anote as telas e o que mudar (pode ser foto da tela com um
   rabisco). O orquestrador transforma em uma rodada de ajustes.
4. **Spec 007:** as três conferências no SQL Editor (`specs/007-*/quickstart.md`, seção 7) e
   a prova das fotos no celular.
