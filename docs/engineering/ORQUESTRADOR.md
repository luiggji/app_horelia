# Passagem de orquestrador

Estado do projeto em **01/12/2026**, para uma sessão nova do Claude Code assumir o papel
de orquestrador sem depender da conversa anterior. Vale junto com o `CLAUDE.md` (regras) e
o `WORKFLOW.md`, seção 2.7 (frentes paralelas). Quando o estado mudar, atualize este
arquivo no mesmo commit.

## 1. Como assumir

1. No clone do repositório: `git pull`, `npm install` (hooks) e `flutter pub get`.
2. Ler, nesta ordem: `CLAUDE.md`, este arquivo, `docs/engineering/WORKFLOW.md` (2.7 e
   4.5), `docs/product/decisions.md` (seção 6.2) e `docs/ROADMAP.md`.
3. Conferir o estado real antes de agir: `git log --oneline -15`, `git branch -r`,
   `gh run list --branch main --limit 5`.
4. O orquestrador trabalha no clone principal, na `main` (sem worktree próprio), porque é
   ele quem integra e faz o push; as frentes é que usam worktrees.
5. O dono fala só com o orquestrador, em português. O orquestrador divide o trabalho em
   frentes (worktrees ou sessões aninhadas), integra na `main` por rebase ou cherry-pick,
   sem commit de merge, faz o push e relata. O orquestrador roda no Fable e as frentes no
   Opus (decisão do dono).
6. Regras que não mudam: commits no nome do dono, sem menção a IA (`CLAUDE.md`, seção
   10); nenhuma feature sem spec e plano aprovados; o Claude nunca aplica migration na
   nuvem, quem aplica é o CI, e só com o "pode enviar" do dono; nenhuma chave no chat nem
   no repositório.

### Onde mora o orquestrador e como ele poupa contexto (dono, 01/12/2026)

- **O orquestrador é a conversa da nuvem** (Linux, com Docker): as checagens rodam em
  minutos, o banco é testado de verdade e as imagens batem com as do CI. É um só: quando a
  conversa enche, o app resume e ele continua, relendo este arquivo.
- **A sessão no computador do dono é só bancada de teste:** celular por USB, Negócios no
  Chrome e os painéis junto com o dono. Ela não integra nem faz push; entrega a lista do
  que falhou, com capturas, e o orquestrador abre as frentes de correção.
- **O estado mora no disco, não na conversa:** este arquivo, as `tasks.md` e o
  `decisions.md`, atualizados no mesmo commit de cada mudança de estado.
- **O orquestrador não lê nem escreve código.** Recebe o relatório curto de cada frente e
  confere pelo resumo do diff (`git diff --stat`, arquivos fora do escopo, migrations e
  functions) e pelas checagens.
- **Frente é descartável:** uma tarefa, uma sessão nova com o briefing escrito (escopo,
  arquivos, o que é "pronto", o que rodar), que não herda a conversa. Integrou, arquiva.
  Travou, abre outra com o mesmo briefing e o ramo dela.
- **Quatro a cinco frentes ao mesmo tempo**, sem arquivos em comum (rotas, textos do ARB e
  DI são os que mais colidem). O gargalo é integrar: um push por vez, esperando o CI.

### O que uma sessão no computador do dono consegue fazer a mais

A sessão da nuvem não alcança o computador do dono. Numa sessão local dá para:

- rodar o app no celular Android ligado por USB e no emulador, e ver a tela de verdade;
- testar o login por código de ponta a ponta com o e-mail do dono;
- rodar os testes de ponta a ponta (Patrol), que estão abertos nas specs 003 e 005;
- abrir o Horélia Negócios no Chrome e conferir a agenda ao vivo dos dois lados;
- importar o primeiro salão de teste com `tools/catalog_import`;
- olhar o AppBeleza no emulador (pesquisa pedida em `decisions.md`, 6.2).

### Como está a máquina do dono (conferido em 27/11/2026)

- **`gh` 2.106.0 instalado em 30/11/2026** (`C:\Program Files\GitHub CLI`), ainda sem
  login: falta o dono rodar `gh auth login` uma vez. Até lá, o CI se confere pela API do
  GitHub com o login guardado do git.
- **Docker Desktop está instalado, mas desligado.** Com ele aberto, o banco local
  (`npx supabase db start`, pgTAP) talvez rode aqui; ainda não testado. Até lá vale a regra
  do ADR-0021: banco pelo CI ou por uma sessão da nuvem.
- **`adb`** fica em `%LOCALAPPDATA%\Android\Sdk\platform-tools`, fora do PATH. O celular
  ainda não apareceu em `adb devices`: falta ligar a depuração USB e autorizar o computador.
- `apps/cliente/config/dev.json` existe; `apps/negocios/config/dev.json` ainda não.

## 2. O que está na nuvem e na `main`

Projeto único do Supabase, no papel de staging (ADR-0021). Aplicado pelo CI:

| Spec | Banco na nuvem | App na `main` |
|---|---|---|
| 001 tenancy | 23/11/2026 | n/a |
| 002 telas V2 | n/a | demonstração completa, fluxos A a F |
| 003 conta e acesso | 26/11/2026 (5 migrations) | entrar por código, cadastro, Meus dados, cópia dos dados, exclusão |
| 004 catálogo e equipe | 26/11/2026 (12 migrations) | Início, Descobrir, perfil, equipe, serviços e favoritos lendo o catálogo real; ferramenta de importação |
| 005 agenda e agendamento | 27/11/2026 (13 migrations) | agenda da cliente (marcar, remarcar, cancelar, presença, lista de espera, avisos, calendário do celular) e Horélia Negócios na web (entrar, escolher o salão, agenda do dia e da semana, detalhe, bloquear, cancelar, concluir, falta) |

- `HORELIA_REAL_DATA` no `config/*.json` de cada app liga os dados reais: ligado em `dev`
  e `stg`, desligado em `prod`. Desligado, o app roda com a demonstração da spec 002.
- Cada banco passou por uma revisão de segurança independente antes do envio, com
  conferência das correções (relatos nas `tasks.md` de cada spec).
- Contrato entre banco e apps: `supabase/tests/fixtures/rpc/*.json` (respostas de exemplo,
  geradas do seed por `supabase/tests/fixtures/generate.sh`) lidas por
  `apps/cliente/test/contract/` e `apps/negocios/test/contract/` com os DTOs de verdade.
  Mudou uma função: gere de novo e rode os dois testes.

## 3. O que falta em cada spec

Conferido pela F55 em 02/12/2026 (leitura do código, do git e do CI; cada `tasks.md` diz o
motivo do que continua aberto).

- **001:** T063 (resposta única para quem não tem papel no salão; pergunta para o dono).
- **002:** T053 (horário de sobrancelhas da demonstração dentro do expediente).
- **003:** Google (T079 a T081), Apple (T082 a T084), CAPTCHA (T105), `pg_net` no painel
  (T099) e o E5 (T069, com a F54). Os demais testes de ponta a ponta, o quickstart e a
  revisão estão fechados.
- **004:** mapa (T079), testes do Descobrir (T078), pedidos de documentos (T086) e as
  quatro lacunas do converge (T092 a T095: foto tirada do ar, serviço de outro salão pelo
  endereço, abrir WhatsApp e mapas com dados reais, goldens de página).
- **005:** T132 (publicar o Negócios; Cloudflare), T139 (tirar a demonstração depois da
  prova no aparelho), T140, T141 e as dez do converge (T146 a T155).
- **006:** segunda rodada do app e os pacotes do Firebase (esperam o projeto no Firebase e
  a prova no celular); publicar as funções (token do CI); DSN do Sentry.
- **007:** fotos (T064, T078 a T080) e pedido na loja (T088), que esperam a prova no
  celular; T087 (espera a 006); T091 e os comandos novos da ferramenta (esperam o lote do
  banco); ponta a ponta E40 a E44 (F54); validação com o dono (T116 a T118);
  `/speckit-converge`.
- **008, 009 e 010:** planos esperando o dono; tarefas em rascunho (009: 104; 008: 122;
  010: F59); pranchas da 009 com a F56. Faixas de numeração: ponta a ponta 009 = E50 a
  E59, 008 = E60 a E69, 010 = E70 a E79; pgTAP 160 a 169, 170 a 179, 180 a 189; disputa
  16 a 18, 19 a 28, 010 a partir do 29.
- **IDs repetidos** nos `tasks.md`: a 004 tem T087 e T089 duas vezes e a 005 tem duas
  T142. Não renumerar: as referências antigas apontam para eles.

## 4. O que depende do dono

Passo a passo de cada item em `supabase/README.md` e `docs/engineering/chaves-e-segredos.md`.

0. **Token do CI: ainda falha (conferido em 01/12/2026).** Na execução do `4e85445`, tudo
   passou (testes, migrations, Android), menos a etapa `functions-deploy`, que parou de
   novo no 403, "Missing required permission(s): edge_functions_write". As funções
   `account-cleanup` e `dispatch-notifications` continuam sem publicar. O token que o CI
   lê continua sem **Edge Functions: Read-write**, ou o token novo foi salvo no segredo do
   repositório e não no do Environment (Settings → Environments → `staging`), que é o que
   vale. Daqui não dá para ver os segredos: o dono confere a data de "Updated" do
   `SUPABASE_ACCESS_TOKEN` no Environment `staging`. Enquanto a `main` não tiver
   uma execução verde, o CI compara cada push com a última verde, que é antiga, e roda
   todas as áreas a cada push.
1. **Função de limpeza de contas:** `ACCOUNT_CLEANUP_SECRET` em Edge Functions → Secrets
   e os dois valores do Vault (`account_cleanup_secret`, `account_cleanup_url`). O dono
   criou o primeiro do Vault em 27/11; conferir os outros dois.
2. **Login por código no celular:** Authentication → Email (código de 6 dígitos, validade
   600), os dois modelos de e-mail com `supabase/templates/access-code.html`, SMTP do
   Resend, telefone desligado (`specs/003-conta-e-acesso/contracts/auth-config.md`).
3. **Realtime:** desligar "Allow public access" no painel (spec 005).
4. **Avisos por e-mail da agenda:** segredos da função `dispatch-notifications` e os dois
   do Vault, quando o domínio do Resend existir.
5. **Google:** projeto no Google Cloud (clientes web e Android com o SHA-1), chave fixa
   de assinatura do `stg`.
6. **Cloudflare:** conta e token para publicar o Negócios na web; Turnstile para o
   CAPTCHA do login.
7. **Domínio**, páginas de Termos e de Privacidade (`TERMS_URL`, `PRIVACY_URL`) e o
   advogado (LGPD, menores, análise de uso ligada ou desligada por padrão).
8. **Chaves do Google Maps** (uma por plataforma) para o mapa do Descobrir.
9. **Foto final** da tela de entrar do Negócios (hoje usa uma foto do kit).
10. **Celular para a validação:** ligar a depuração USB e autorizar o computador, quando
    for a hora de testar na bancada local.
11. **Spec 006 (push no Android):** projeto no Firebase com `dev` e `stg`, os
    `google-services.json`, a chave de envio do push e a chave do Sentry das funções; e a
    prova no celular (T001 a T003).
12. **"Pode enviar o lote de ajustes do banco"** (pedido em 02/12/2026): duas migrations
    (`20261202140000`, `20261202140100`) no ramo `fix/007-db-follow-ups` (`18ffb17`), com a
    revisão independente dizendo "pode enviar". Vai num envio só dele.
13. **Planos 008, 009 e 010** (pedido em 02/12/2026): aprovar e responder as escolhas
    (009 P1; 008 P1 a P3; 010 P1 e P2), todas com recomendação. As tarefas das três já
    estão prontas como rascunho. **Telas para olhar:** 009 (54 pranchas, 7 perguntas,
    `docs/design/previas/009/`) e 008 (41 pranchas, 6 perguntas, `docs/design/previas/008/`);
    as da 010 estão na F66.
14. **Bancada no celular:** rodar `docs/engineering/bancada-no-celular.md` (o modo de
    demonstração já dá hoje) e devolver a tabela do resultado e a lista de melhorias de
    design.
15. **Spec 007:** as três conferências no SQL Editor (`quickstart.md`, seção 7) e a prova
    das fotos no celular (T006, T007).
16. **Spec 010:** domínio de envio no Resend, chaves do Turnstile e os termos do advogado,
    além do Cloudflare e do domínio dos itens 6 e 7.

## 5. Decisões abertas, com a recomendação

| Tema | Recomendação |
|---|---|
| Refinamento de UX do Negócios e do app da cliente | o dono avisou que há ajustes pontuais nas telas do Negócios e, mais adiante, no app; abrir uma rodada só de refinamento, com a lista dele, depois de validar o fluxo real no aparelho |
| CAPTCHA no login | Turnstile, antes de abrir o beta para salões de verdade |
| Guardar notificações lidas e entradas vencidas da lista de espera | 90 dias (aprovado em 27/11/2026) |
| Limite da lista de espera | 31 entradas por salão e 60 no total, por conta |
| Próximas specs | ordem em `docs/ROADMAP.md`: notificações com push no Android, favoritos e avaliações, perfil e privacidade |
| Preço "a partir de" e adicionais no agendamento | já aparecem no cartão do horário; nada a decidir |
| Frequência do E2E (`decisions.md`, Q24) | sob demanda e antes de cada release até o beta (P8 da spec 003); semanal depois. Toda noite gastaria uns 1.500 dos 2.000 minutos do mês |
| Spec 007 (favoritos e avaliações) | spec e plano aprovados (`decisions.md`, 6.5) e `tasks.md` escrito (F18, 120 tarefas: fase 0 T001 a T008, banco T009 a T056, funções T057 a T061, app T062 a T094, Negócios T095 a T100, ferramenta T101 a T102, documentos T103 a T109, integração T110 a T120). **Pranchas desenhadas (F20) e enviadas ao dono em 02/12/2026 para aprovar**: NGW-05, CLI-44, CLI-24 e CLI-13, com prévias em `docs/design/previas/007/` e 5 dúvidas no `LEIA.md` de lá, ainda não levadas ao dono. Com o dono também: regras de conteúdo e quem modera (levado em 02/12/2026, recomendação: seis motivos; o dono analisa em até 2 dias úteis). Ordem: o banco da 007 só vai para a nuvem depois do da 006, com revisão independente e "pode enviar"; app, Negócios e funções da 007 só entram na `main` depois disso. Próximo passo: publicar um ramo-base e abrir as frentes de banco, funções, ferramenta e documentos; app e Negócios quando as pranchas forem aprovadas. |
| Spec 006 (push no Android) | **Banco na nuvem desde 02/12/2026.** Na `main`: funções (push pelo FCM e Sentry, ainda não publicadas por causa do token do CI), primeira rodada do app (convite, preferências, toque na notificação, sair da conta; sem os pacotes do Firebase), ADRs 0033 e 0034, documentos e a checagem de permissões do Android no CI. **Falta:** (1) o dono criar o projeto no Firebase (T001) para a prova no aparelho (T002, T003), na bancada; (2) segunda rodada do app: T037, T040, T044 e o resto de T039, T041, T047 e T048, mais os testes de contrato e de ponta a ponta T057 a T059; conferir nela o filtro por aparelho (achados 3 e 4 da revisão); (3) T032, o teste de contrato das funções com a resposta de exemplo; (4) antes da nuvem (T004): app `stg` e 4 variáveis no GitHub, `FCM_SERVICE_ACCOUNT`, projeto do Sentry e o token do CI; (5) instalar o `stg`, ligar o canal (T076) e o roteiro de 12 passos no aparelho (T077, T078). |

## 4a. Conferido no Linux em 01/12/2026 (`4e85445`)

`gen:check`, `analyze` e `format:check` limpos; testes: cliente 2.157 (com as imagens de
página), Negócios 224, `horelia_ui` 293, `horelia_core` 82, `horelia_data` 52,
`horelia_auth` 53, `catalog_import` 57; banco: `db reset`, pgTAP com 48 arquivos e 1.639
testes, `db lint` sem erro e o roteiro de disputa com um vencedor por cenário. Não
conferido: o `e2e.yml`, que nunca rodou, e nada em aparelho de verdade.

## 5a. Frentes em andamento

Encerradas e arquivadas em 01 e 02/12/2026: F1 a F20 (o que cada uma deixou está nas linhas da seção 5 e no parágrafo abaixo da tabela). Faltam, sem frente aberta: o app e o Negócios da 007 (T062 a T100), que esperam o dono aprovar as pranchas; a segunda rodada do app da 006, que espera o projeto no Firebase.

Entraram na `main` em 02/12/2026 (`a4d5a20`; CI verde menos a publicação das funções): a F28 (frases de aviso sem preposição nem artigo antes do nome do salão nos e-mails da função, na demonstração do app, no exemplo da tela de permissão e nos exemplos do `horelia_ui`; as frases do banco só mudam quando a M7 da 007 for aplicada) e a F29 (conta excluída por fora: o `guardSupabase` entrega `account_deleted` à sessão por um manipulador registrado na partida, `AccountRefusals`, e toda leitura ou escrita recusada encerra a sessão uma vez; a cliente vê "A sua sessão terminou…" e segue como convidada; o Negócios mostra o aviso uma vez na tela de entrar; adendo no ADR-0019). Conferido aqui: cliente 2.331, Negócios 285, `horelia_data` 61, `horelia_auth` 58, `horelia_ui` 293. Nada disso foi visto no aparelho nem no navegador.

Na `main` do remoto desde 03/12/2026 (`baffca3`, CI `47006725600`: Flutter e Android verdes, banco e migrations pulados, publicação das funções falha pelo token): tudo o que a tabela abaixo diz estar "na `main` local" até a F61, mais o gerador das pranchas, os cinco acertos da F60 e os cenários da F54. Rodada de ponta a ponta `47005906149` (03/12/2026, `wip/orchestrator-main`, `cross=paired`): 18 cenários do Android passaram (os 14 de antes mais E40 a E43), os pares E24+E25 e E44 passaram; **falhou só o E5** (pulado até então; depois de entrar, a tela de origem aparece, mas o texto da tela de entrar ainda está na árvore: tempo do teste ou tela sobrando na pilha, a F54 apura na segunda rodada, ramo `test/e5-back-to-origin`). Com isso a 007 fechou T092, T093, T100 e T115; a 003 T069 segue aberta até o E5 passar.

Ao abrir uma frente, ponha uma linha aqui (frente, sessão, escopo, ordem de integração) e
tire no mesmo commit em que ela entrar na `main`. Abertas em 01/12/2026, cada uma numa
sessão da nuvem. As frentes F12 a F15 partem do ramo `base/006-impl` (a `main` no `0412ed7` mais as tarefas da 006, `b297892`); ordem de integração: ADRs (F15), funções (F13), app (F14), resto dos documentos (F15); o banco (F12) por último, com a revisão e o ok do dono:

| Frente | Ramo | Escopo | Sessão |
|---|---|---|---|
| F21 | `feat/007-db-reviews` | spec 007, banco (T009 a T056): **na nuvem desde 02/12/2026** (push `f7b40ae`; no CI a etapa `migrations` aplicou as oito migrations, de `20261202120000` a `20261202120700`, que agora são imutáveis), com o "pode enviar o banco da 007" do dono e o "pode enviar" das duas revisões independentes (F26 no `29f7eef`, F32 no `5ed5895`). São 32 commits do ramo (`c9c0572..b286a4b`): oito migrations novas (`20261202120000` a `20261202120700`), nenhuma antiga alterada; fotos em pasta privada, lidas por `public.can_read_review_media`; as três regras do dono de 02/12 (resposta sai do ar com a conta excluída, falta depois da avaliação avisa a Horélia sem o salão ver, sem novo pedido depois de recusa). Conferido aqui antes do envio, de dia: banco 63 arquivos e 2.311 testes, lint, disputa; geração, análise, formato; cliente 2.331, Negócios 285, `horelia_data` 61, `horelia_auth` 58. A correção do teste `122` (dependia do calendário) veio desta frente como patch e subiu junto. Falta da T113 só a conferência do dono no SQL Editor (`quickstart.md`, seção 7). Depois: funções (`ab67f07`, `1994bc6`, T060), ferramenta do admin, app (T062 a T094) e Negócios (T095 a T100). | encerrada |
| F22 | `feat/007-functions-reviews` | funções: a T032 da 006 (`70cc396`) **já integrada** (teste de contrato; aviso que some na hora de fechar vira "nada a fazer"). **No ramo, esperando o banco da 007 na nuvem:** `ab67f07` e `1994bc6` (T057, T058, T059, T061: e-mail do convite para avaliar e limpeza de fotos no `account-cleanup`; Deno 74 → 101 testes, rodados pela frente). Falta a T060 (teste de contrato com a resposta de exemplo da T054, do banco). Dois pontos para o dono saber: o link "Avaliar" no e-mail só sai com a variável opcional `CLIENTE_APP_URL`; o texto do e-mail é neutro ("o seu atendimento de …"). O que a função espera do banco foi repassado à F21 | encerrada |
| F23 | `feat/007-docs-and-catalog-tool` | spec 007, documentos e ferramenta. **Já integrados:** ADR-0035 (`image_picker` 1.2.4 e `in_app_review` 2.0.12 cumprem a regra dos 14 dias; uma parte do `image_picker` para iPhone só a partir de 03/12), arquitetura, README do Supabase, chaves e a permissão de câmera na checagem do Android (T103 a T107). **No ramo, esperando:** `fa57a58` (T108, liga o convite da loja no build `stg`; entra com a T114), `96ef02b` (T101 e T102, ferramenta do admin, 86 testes; entra com a T114, depois do banco da 007 na nuvem) e `578a8ba` (T109: `CLAUDE.md`, `ROADMAP.md`, `WORKFLOW.md` e notas das specs; entra por último, na T119, e tem um `<data>` a preencher na seção 2 do `CLAUDE.md`). Falta um commit pequeno pedido (variável `CLIENTE_APP_URL` e o campo `purgeId`). Os textos para `decisions.md` e este arquivo estão em `specs/007-favoritos-e-avaliacoes/checklists/textos-para-o-orquestrador.md` (no `578a8ba`). O que a ferramenta espera do banco foi repassado à F21 | `session_0184huJP1Pc55UWW1nwodGEf` |
| F24 | `fix/e2e-scenarios` | teste de ponta a ponta: **integrada em 02/12/2026** (`cce9feb`; cliente 2.328 e Negócios 277 testes aqui). Tempo limite por roteiro, isolamento dos roteiros, E23 e E9 eram do roteiro, E5 pulado até a spec 007, E24 e E25 rodaram de verdade no Chrome e passaram. Defeitos do app corrigidos com teste: imagem "sem foto" corrompida, nome de demonstração ao reabrir, sessão de conta apagada na tela de Agendamentos, link novo ignorado na agenda aberta do Negócios. Os roteiros do Android só foram lidos. Sobrou: encaminhar a recusa `account_deleted` nas outras leituras (agendar, avisos, catálogo), no `horelia_data`. Os roteiros E30 a E33 da 006 ainda não existem. **Próxima rodada do `e2e.yml`: uma só, depois que a correção dos bloqueios (F25) estiver na nuvem** | encerrada |
| F25 | `fix/005-slots-respect-blocks` | banco: os horários livres passam a respeitar bloqueios do salão e folgas. **Na nuvem desde 02/12/2026** (push `c764768`, com o "pode enviar" do dono e a revisão independente; no CI a etapa `migrations` aplicou a `20261201130000`). Conferido aqui antes do push, de dia: 53 arquivos, 1.850 testes, lint, disputa e os testes de contrato dos dois apps. Essa migration agora é imutável | encerrada |
| F30 | `fix/005-release-stale-blocks`, `fix/005-refuse-blocks-on-inactive-staff` | banco: ao encerrar o salão ou desativar o cadastro da profissional, as folgas e os bloqueios futuros de lá deixam de valer (decisão do dono de 02/12/2026, opção A). `87cc5ff` (migration `20261202130000`, depois das da 007, e o teste `134`) com **"pode enviar" da revisão independente** (F31, 02/12/2026) e a pilha completa rodada pelo orquestrador com a 007 junto: 64 arquivos, 2.391 testes, lint e disputa limpos. **Não entra na `main`** sem o "pode enviar" próprio do dono. **Complemento pedido em 02/12/2026**, no segundo ramo (migration `20261202130100`): recusar folga ou bloqueio novo em cadastro desativado (`staff_inactive`; é a opção recomendada da pergunta levada ao dono, preparada antes e só sobe com a resposta dele) e cortar no agora, em vez de apagar inteira, a folga que já começou; mais a spec 005 e o modelo de dados descrevendo as regras. Complemento no mesmo ramo (`751c3d3`), com "pode enviar" da reconferência e a pilha completa rodada aqui com a 007 junto (65 arquivos, 2.424 testes, lint e disputa limpos). R1 e R2 corrigidos (`a3fd2f7`) e, na reconferência seguinte, R3 (médio, impedia: bloqueio lançado durante o encerramento do salão entrava e ficava preso; a recusa passa a travar também a linha do salão), corrigido no `297c574` com casos fixos no cenário 11 de disputa. O cenário de disputa passou a `15_deactivate_vs_block.sh`, com salões e cadastros próprios e limpeza ao fim (`dd006d1`, só teste). **Pronto para enviar (02/12/2026):** "pode enviar" da F31 no `297c574`; pilha completa aqui no `dd006d1` sobre a `main` com a 007: 65 arquivos, 2.434 testes, lint limpo e a disputa 6 de 6 verdes (15 cenários, 56 checagens por rodada). São duas migrations novas (`20261202130000` e `20261202130100`), que sobem juntas, depois das da 007; a segunda traz a recusa de folga em cadastro desativado (opção A da pergunta ao dono). **Dono, 02/12/2026: "pode enviar os bloqueios de salão encerrado, recusar como recomendado".** Enviado no mesmo dia (push `60653c0`, junto com as correções do app e os favoritos; banco conferido de novo na árvore final: 65 arquivos, 2.434 testes, lint e disputa 3 de 3); **na nuvem desde 02/12/2026**: o CI `46967919898` aplicou a `20261202130000` e a `20261202130100`, que agora são imutáveis. Ao integrar: `git cherry-pick 8e09a5e..origin/fix/005-release-stale-blocks` (sete commits), pilha completa, push sozinho, conferir `migrations` | encerrada |
| F31 | `docs/005-stale-blocks-review` | revisão independente da F30: **"pode enviar"** no `87cc5ff` e, na reconferência, no complemento (`87cc5ff..751c3d3`). Relatório na `main` (`specs/005-agenda-e-agendamento/checklists/revisao-dos-bloqueios-de-salao-encerrado.md`). **Reconferência de R1, R2 e R3 concluída em 02/12/2026: "pode enviar" no `297c574`.** Pergunta respondida: agendar durante o encerramento já é recusado e nada fica marcado, por efeito da chave estrangeira e não por desenho; reforço opcional (`for share` no salão em `assert_bookable_establishment`) numa próxima migration da agenda. Histórico: dois pontos baixos da reconferência devolvidos à F30 em 02/12/2026: R1, a recusa lia `staff_members.active` sem trava (corrida com a desativação; `for share` resolve, testado pela revisão); R2, a limpeza inicial rodava antes da regra de cortar a folga já começada. Desativar apaga as folgas futuras de vez: pede um aviso no Horélia Negócios e a contagem no resumo da importação (vai para a frente do Negócios) | encerrada |
| F33 | `fix/e2e-round-3` | ponta a ponta, terceira rodada. A rodada `46940035781` (no `c764768`) falhou: 3 passaram, 11 falharam e o E24+E25 também. Causa comum de 10 (e do lado do app do E24+E25): o roteiro esperava a oferta de notificações, que não aparece com o push desligado (spec 006, FR-013); é erro do roteiro, não do app. E4 e E8: causa não achada (o toque em "Concluir" volta rápido demais e a tela seguinte não vem); a frente pôs uma segunda tentativa e um registro do que está na tela. Correção só no roteiro (`2ea20c1`, `apps/cliente/integration_test/support/entry.dart`). Rodada `46951896003` no próprio ramo (02/12/2026, sem passar pela `main`): **10 passaram** (eram 3), E4 e E8 entre eles; falharam E6, E9, E11, E20 (passava antes) e E24+E25; E5 pulado como previsto. **Segunda passada (`1b20212`) achou dois defeitos de verdade do app, corrigidos com teste:** (1) o contador da tela do código seguia rodando depois de o código ser aceito e reabria o cadastro por cima do que a cliente preenchia (E6, E9, E11, E20; por depender do instante, E4 e E8 falharam numa rodada e passaram na outra); (2) `HoreliaRealtime` abria um canal por escuta e o servidor derrubava as escutas repetidas do mesmo tópico, deixando a tela reconectando (o detalhe não mostrava "Cancelado pelo salão" a tempo no E24+E25); agora as escutas do mesmo tópico dividem uma ligação. Vale para os dois apps; `ARCHITECTURE.md` atualizado. Os quatro commits estão na `main` local, conferidos aqui (cliente 2.332, Negócios 285, `horelia_data` 62, `horelia_auth` 58). **Última rodada `46962246641` (02/12/2026, no `1b20212`): VERDE.** Patrol 14 passaram, 0 falharam, E5 pulado como previsto; o teste cruzado E24+E25 passou. É a primeira rodada verde do ponta a ponta. Os quatro commits estão na `main` desde o `60653c0`. Fechou com os dois achados pequenos da revisão F43 (`e1a0a2b`): "reenviar" parado depois do código aceito, e a escuta da conta seguindo a sessão quando outra conta entra no mesmo aparelho; na `main` local, cliente 2.403 testes aqui. CI do `71c0d0e` verde. | encerrada |
| F34 | `feat/007-functions-reviews-2` | spec 007, funções (T057 a T061): **pronta e integrada na `main` em 02/12/2026** (oito commits, `f7b40ae..d7047af`). E-mail do convite para avaliar com a frase neutra do banco e o último dia válido certo (o prazo do banco é exclusivo); limpeza de fotos só da pasta privada `review-media`; teste de contrato com as respostas de exemplo (T060); `contracts/avisos.md` em dia. Deno 82 → 109 testes, rodados pela frente (aqui não há Deno; o CI confere no envio). Não exercitado contra um banco de verdade (o Docker Hub recusou a frente). Variável opcional nova das funções: `CLIENTE_APP_URL` (o botão "Avaliar" do e-mail só sai com ela em https). Sem resposta de exemplo do e-mail `review_invitation` nas fixtures (só a do push): fica para a limpeza dos testes. A publicação continua parada pelo token do CI. CI do `3a456d8`: testes das funções verdes | encerrada |
| F35 | `feat/007-app-favorites` | spec 007, app da cliente, primeira fatia: **pronta e integrada na `main` local em 02/12/2026** (nove commits, `f7b40ae..3781aac`): base (T062, T063 com o bloco inteiro de textos, T065), favoritos na conta com a lista paginada e o "Desfazer" (T066 a T069), convidada que quer favoritar (T070), e as partes de favoritos da demonstração (T090) e do contrato (T091), que seguem sem marcar até a fatia das avaliações. O coração junta toques por 300 ms, vale o último, e volta atrás se o envio falhar. Evento `favorite_set` saindo de todos os corações. Conferido aqui: geração, análise e formato limpos; `horelia_core` 83 e cliente 2.398 testes (com as correções do ponta a ponta juntas). Não rodou contra a nuvem nem no celular. Achado 3.1 da revisão F43 corrigido (`4414ed2`: o coração volta para o que o banco confirmou), na `main` local. CI do `71c0d0e` verde. | encerrada |
| F36 | `feat/007-negocios-reviews` | spec 007, Horélia Negócios (T095 a T099): primeira entrega no `b5bf427` (seis commits; Negócios 285 → 404 testes, cobertura de 95,8% no que mexeu, build da web passando; rota `/e/:id/reviews`, no padrão da agenda; fotos lidas com a chave publicável e a sessão). **Ajustes pedidos em 02/12/2026 para ficar igual à prancha NGW-05:** barras de notas e "As clientes destacam" lidos da mesma leitura pública que o app da cliente usa (sem mexer no banco); ícones novos em `HoreliaIcons` (ADR-0017); contadores dos filtros como selo, com um parâmetro opcional no `HSegmentedControl`; fuso do salão vindo de onde a agenda já pega; fotos conferidas num navegador de verdade, se der. "Pedido de <data>" fica só quando o banco manda: somar `created_at` à lista num lote futuro do banco. A T100 (lado do Negócios do E44) espera a T092 **Ajustes entregues (`a898e61`, 11 commits ao todo):** barras e destaques pela leitura pública `get_public_place_reviews`; seis ícones novos; selo de contagem no controle de filtros; ícone à esquerda no botão e variação de perigo no link (tudo opcional no `horelia_ui`, sem mexer nas imagens de teste que já existiam); fuso do próprio salão. Negócios 417 testes e `horelia_ui` 307. Fotos conferidas no Chromium com um servidor de teste, não contra o Supabase de verdade. Integrar, conferir aqui e enviar **Achados da revisão F43 corrigidos (`74985a6`, 16 commits ao todo):** leitor de tela aciona todos os botões (corrigido também em telas antigas: troca de salão, dias da agenda, bloqueios, convite), a observação do motivo "Outro" some ao trocar o motivo, menus travados enquanto a resposta é publicada, endereço inválido leva a "Escolher outro salão", recusas finais não reabrem o envio, e as fotos em memória são limpas quando a sessão termina. Conferido aqui: geração, análise e formato limpos, Negócios 429 e `horelia_ui` 307 testes, build da web. Na `main` desde o `71c0d0e` (CI verde). Complemento `07df583`: lê `author_account_deleted` (ausente vale falso) e, quando verdadeiro, mostra "A cliente excluiu a conta: esta resposta não aparece mais no app." em vez de prometer o aviso; Negócios 431 testes aqui; na `main` local, no próximo envio. Arquivar depois do CI | `session_0184huJPpVZ7APut9pFia7qa` |
| F37 | `feat/007-catalog-tool-2` | spec 007, ferramenta do admin (T101 e T102): **pronta e integrada na `main` em 02/12/2026** (três commits, `f7b40ae..a2194c7`). Nada mais move arquivo; fotos com `path`/`small_path`; lista de pedidos com a origem (salão ou sistema); avisa quando a resposta do salão está fora do ar; recusas com mensagem; README com os cinco comandos e quem analisa (o dono, em até 2 dias úteis). Testes 86 → 101, rodados aqui também (análise limpa). Não rodou contra a pilha local. As respostas de exemplo das funções do admin são escritas à mão na pasta da ferramenta (o gerador do banco não tem `admin_*`): somar ao gerador fica para a limpeza dos testes. Do ramo antigo ainda faltam entrar: `fa57a58` (T108, com a T114) e `578a8ba` mais `2730510` (T109, por último, na T119). CI do `3a456d8` verde | encerrada |
| F38 | `feat/007-app-reviews` | spec 007, app da cliente, segunda fatia: avaliar um atendimento concluído (T071 a T077), a preferência do convite (T086), o que a exclusão da conta diz das avaliações (T089) e o resto da demonstração e do contrato (T090, T091). Parte do ramo dos favoritos (`3781aac`). Aberta em 02/12/2026. Avisa com uma linha quando a base da feature `reviews` (T071 a T073) estiver no ramo, para a fatia seguinte começar em paralelo: **F39, ver as avaliações de um lugar** (T081 a T085: aba do perfil, nota nos cartões, filtro de nota, tipos de aviso). Fotos (T064, T078 a T080) esperam a prova no celular; T087 espera a segunda rodada do app da 006; T088 espera o pacote da T064 **Pronta no ramo (`5175b87`, 11 commits depois do `a05b63f`; não trouxe os três commits finais dos favoritos):** tela CLI-44 com todos os estados, "Você já avaliou" com apagar, envio travado que guarda o texto na falha, `Appointment` lendo do banco se pode avaliar, preferência do convite (CLI-62), exclusão de conta dizendo o que acontece com as avaliações (CLI-64), demonstração. Cliente 2.397 → 2.545 testes na frente. T091 fica sem marcar: faltam respostas de exemplo de agendamento com avaliação e do resumo da exclusão (pedidas à F46). Entra na `main` pela F51 | encerrada |
| F39 | `feat/007-app-reviews-read` | spec 007, app da cliente, terceira fatia: ver as avaliações de um lugar (T081, T082: aba do perfil, CLI-24), nota nos cartões (T083), filtro de nota (T084, CLI-13) e tipos de aviso (T085, CLI-51). Parte do ramo da F38 depois da base da feature `reviews` (`b7d24b8`); não edita os arquivos da F38. **Pronta no ramo (`6326abe`, oito commits depois do `b7d24b8`):** cliente 2.468 → 2.544 testes na frente, telas iguais às pranchas CLI-24 e CLI-13; miniaturas das fotos lidas com a chave publicável e a sessão. O título do último commit tem 75 caracteres: reescrever ao integrar ("docs(specs): tick the reviews reading tasks of spec 007"). Para a rodada de design: estrela só de contorno no filtro "Nota" e os cartões de avaliação como componentes do `horelia_ui`. Integrar **depois** da F38 | encerrada |
| F40 | `docs/008-negocios-agendar-e-clientes` | **spec 008** (rascunho na `main` local, `specs/008-negocios-agendar-e-clientes/`): Horélia Negócios, marcar para a cliente (com ou sem app), encaixe, remarcar pelo salão e ficha da cliente; oito histórias (US-080 a US-087). **Aprovada pelo dono em 02/12/2026 ("008, 009 e 010 como recomendado").** Oito escolhas levadas ao dono em 02/12/2026 (`checklists/escolhas-do-dono.md`, todas com recomendação A). O que a frente achou: o banco já tem agenda, detalhe, bloqueio, cancelamento, fechamento e falta, folga, regras e métricas; o app do Negócios ainda não usa folga, regras nem métricas; falta marcar pelo salão, remarcar pelo salão, cliente sem conta (hoje a ficha exige conta), lista e busca de clientes e juntar ficha e conta. Não há papel de recepção no banco (dona, gerente, profissional): a spec trata recepção como gerente. Risco: a ficha sem conta mexe em muitas funções da 005, na exclusão e na cópia dos dados. Depois da aprovação: plano, pranchas e tarefas | encerrada (o plano é outra frente) |
| F41 | `docs/009-negocios-catalogo-e-equipe` | **spec 009** (rascunho na `main` local, `specs/009-negocios-catalogo-e-equipe/`): Horélia Negócios, serviços, equipe e horários pelo salão; dez histórias (US-090 a US-099). **Aprovada pelo dono em 02/12/2026 ("008, 009 e 010 como recomendado").** Oito escolhas levadas ao dono em 02/12/2026 (`checklists/escolhas-do-dono.md`; recomendações: 1A, 2A, 3B, 4A, 5A, 6B, 7A, 8A). O que a frente achou: o banco já tem catálogo, equipe, horários, fechamentos, folgas, regras, identidade e fotos (specs 004 e 005, só a dona, limite do plano); faltam todas as telas no Negócios e, no banco, uma prévia do impacto antes de confirmar, a troca de horário e jornadas junta, apagar dados de quem saiu, a trava da importação e o resumo da importação contando folgas perdidas. Passou para a 010: dados cadastrais do salão e o vínculo da profissional com a conta. Depois da aprovação: plano, pranchas e tarefas | encerrada (o plano é outra frente) |
| F42 | `docs/bench-phone-script` | roteiro único da bancada no celular: **pronto e na `main` local** (`docs/engineering/bancada-no-celular.md`, 02/12/2026). Dois modos: dados de demonstração (dá para começar sem nada preparado; código fixo) e dados de verdade (login por código no painel, um salão de teste publicado com o dono como dona, Negócios com dados reais). 56 passos do app em 11 fluxos, 8 com os dois apps juntos, as provas da 006 (T001 a T003) e da 007 (T006, T007) separadas, checklist de design e a tabela de retorno; 12 passos marcados "(conferir)". Na `main` desde o `71c0d0e`; arquivo enviado ao dono | encerrada |
| F43 | `docs/007-second-wave-review` | revisão independente da segunda leva da 007 (funções, ferramenta, favoritos, as duas correções do app e o ramo do Negócios): **nenhum achado alto, nada impede a 007 de chegar às clientes** (02/12/2026). Relatório na `main` local (`specs/007-favoritos-e-avaliacoes/checklists/revisao-da-segunda-leva.md`). Um médio (5.1, botões do Negócios que o leitor de tela anuncia mas não aciona: corrigir antes de ir para a `main`) e baixos devolvidos no mesmo dia: 5.2 a 5.5 e 5.7 à F36; 3.1 à F35; 4.1 e 4.2 à F33; 2.1, 1.1 e 1.2 à F44. Notas para o lote futuro do banco: recusa amigável para motivo com mais de 300 caracteres (2.2) e a lacuna do contrato quando a autora some antes da primeira resposta (5.6). Não rodou Dart nem leitor de tela (leu o código). **Segunda passada feita em 02/12/2026 no ramo `feat/007-app-reviews-all` (`c0b14cf`):** ler avaliações, carregador de fotos e aspecto travado passam; em "avaliar", A1 (médio, impede, regra 17) e achados menores (A2 a A5, B1 a B3 e notas), todos devolvidos à F51. Lembra o que ainda falta antes de liberar para clientes: escolher fotos (T078, T079), foto em tela cheia (T080) e o pedido de avaliação na loja (T088). **Terceira leitura (`5a792a8`): "pode seguir", todos os achados corrigidos.** Sobram um baixo (teste de roteamento do repositório) e duas notas (casos de endereço codificado), pedidos à F51. Para o dono olhar no celular: botões sem ação ficaram mais apagados (aspecto travado) | arquivada em 02/12/2026 |
| F44 | `fix/007-review-tool-and-functions` | correções da revisão F43: **prontas e na `main` local** (`880b0ff`, dois commits, 02/12/2026). 2.1: tudo o que a ferramenta imprime passa por um filtro que tira caracteres de controle (ferramenta 101 → 107 testes, rodados aqui). 1.1 confirmado no código do Storage: falha de acesso vem como 400 com 403 no corpo; agora para a rodada no primeiro arquivo, com um aviso só (Deno 109, conferido pela frente; o CI confere no envio). 1.2 não muda sem o banco: a fila de limpeza não tem como encerrar uma linha (foi para o lote da F46). Na `main` desde o `71c0d0e` (CI verde, testes das funções inclusive). Segunda rodada `7dceb4c`: o teste da ferramenta lê o id da própria resposta (quebrava com as respostas regeneradas do lote), o limite de 300 conta caracteres como o banco e há a mensagem para `reason_too_long`; 109 testes e 7 pulados até o lote entrar; na `main` local. Arquivar depois do CI | `session_0184huJSWyB7RRZD7sKgt4Ju` |
| F45 | `docs/010-negocios-acesso-e-publicacao` | **spec 010** (rascunho na `main` local, `specs/010-negocios-acesso-e-publicacao/`): dez histórias (US-100 a US-109): dona convidada pela Horélia, primeiros passos, convite e papéis da equipe, tirar acesso, segundo passo na entrada e computador compartilhado, resumo do salão, publicação na web, avisos no navegador, dados cadastrais do salão e o vínculo da profissional com a conta. **Aprovada pelo dono em 02/12/2026 ("008, 009 e 010 como recomendado").** Oito escolhas levadas ao dono em 02/12/2026 (todas com recomendação A). O que a frente achou: papéis, convites por e-mail e por link, requisitos que faltam, planos e métricas já existem no banco; nenhum e-mail de convite é enviado hoje e não há convite para a dona (salão só entra pela importação); não há início e fim do teste, segundo passo, CAPTCHA, termos do salão, aviso no navegador nem tratamento de versão nova. Riscos: o CAPTCHA vale para a conta inteira do Supabase (ligar só no Negócios quebra o app da cliente: os dois enviam juntos); aviso no navegador depende do Firebase e, no iPhone, do Negócios instalado. Depende do dono: Cloudflare, domínio, domínio de envio no Resend, termos com o advogado | encerrada (o plano é outra frente) |
| F46 | `fix/007-db-follow-ups` | banco, lote de ajustes depois da 007 (migrations novas, depois da `20261202130100`): data do pedido na lista do salão; recusa amigável para motivo com mais de 300 caracteres; fim para a linha da fila de limpeza que nunca limpa; resposta do salão quando a conta da autora some antes da primeira resposta; trava explícita no salão ao agendar (reforço sugerido pela F31); respostas de exemplo das funções do admin e do e-mail do convite. **Pronto no ramo (`43526d3`, duas migrations: `20261202140000` e `20261202140100`; 67 arquivos e 2.491 testes na frente).** Recusa nova `reason_too_long`; `failed_at` na fila de limpeza; `author_account_deleted` no que o salão recebe; trava do salão só em `book_appointment_at`; respostas de exemplo do admin e do e-mail do convite. Cabeça `31f1d92` com as respostas de exemplo que a T091 precisa (agendamento com avaliação em cada situação e resumo da exclusão com avaliações). **Pilha completa do orquestrador no `43526d3`: 67 arquivos e 2.491 testes, lint, disputa 5 de 5 (68 checagens), Negócios 429 e contrato do cliente 34 com as respostas novas.** **Revisão de segurança (F50): "pode enviar"**, com três achados baixos que o orquestrador mandou fechar no mesmo lote antes de pedir o envio (02/12/2026): trava do salão antes da do agendamento ao remarcar e cancelar (corrida com o encerramento dava erro cru), trava na entrada da lista de espera, e falha geral do armazenamento não contar para o limite de tentativas da fila de fotos, mais leitura e reenvio das falhas pelo admin. **Corrigido no `18ffb17`** (trava do salão antes da do agendamento em todos os caminhos; lista de espera; limite por falhas do próprio arquivo, com `file_failures`, e duas funções do admin para ver e recolocar na fila). **Pilha completa do orquestrador no lote corrigido: 67 arquivos e 2.510 testes, lint, disputa 6 de 6 (93 checagens), Negócios 431, contrato do cliente 42 e ferramenta 116 com as respostas novas.** A F50 reconfere só a diferença; com o veredito, pedir o "pode enviar" ao dono. A ferramenta do admin ainda não tem comandos para as duas funções novas da fila. Ao integrar: o commit de documentos conflita num trecho de `specs/007-favoritos-e-avaliacoes/contracts/rpc-salao-e-admin.md` com a correção da F36 já na `main` (resolver à mão, mantendo os dois). Aberta em 02/12/2026. **Não entra na `main`** sem revisão independente, a pilha completa aqui e o "pode enviar" do dono | `session_0184huJTM5QEGmh7jNTzf1d9` |
| F47 | `docs/009-plan` | **plano da spec 009** (serviços, equipe e horários pelo salão): grava as respostas do dono na spec, escreve `plan.md`, `research.md`, `data-model.md`, `contracts/` e `quickstart.md`, lista as telas novas (NGW-06 em diante) e traz as escolhas do plano, se houver. Sem tarefas nem código antes de o dono aprovar o plano. **Plano pronto e na `main` local (`9d84b40`), levado ao dono em 02/12/2026** com uma escolha (P1, onde a dona decide depois os horários atingidos; recomendação B, lista "Para decidir"). Cerca de 3,5 semanas: banco pequeno (6 migrations: leituras, prévia do impacto em uma função com 10 tipos, troca de horário e jornadas, apagar dados de quem saiu, trava e resumo da importação), Negócios com 6 áreas e 12 telas (NGW-06 a 17), ferramenta e documentos; o app da cliente não muda; ADR-0036. As pranchas travam cerca de 60% do trabalho. Aberta em 02/12/2026. Ordem de construção recomendada: 009, 008, 010 | encerrada |
| F48 | `docs/008-plan` | **plano da spec 008** (marcar para a cliente e ficha da cliente): idem; o ponto difícil é a cliente sem conta (hoje a ficha e o agendamento exigem perfil) e tudo o que lê essas colunas (funções da 005, exclusão de conta, cópia dos dados); telas na faixa NGW-20 a 29; traz o texto exato para trocar nos trechos da spec 005 que a 008 substitui. **Plano pronto e na `main` local (`cf896fc`), levado ao dono em 02/12/2026** com três escolhas (P1 o que o salão marca conta no limite da cliente no app; P2 encaixe dentro do prazo cancelado pela cliente não é "fora do prazo"; P3 a profissional que digita o celular de uma ficha que não vê é levada a ela e vê só o nome; recomendação A nas três). Cerca de 3 semanas; 9 migrations (ficha e agendamento sem conta, com as 23 peças existentes que precisam seguir funcionando listadas no `research.md` R3); telas NGW-20 a 27 e a CLI-47 nova. Aberta em 02/12/2026 | encerrada |
| F49 | `docs/010-plan` | **plano da spec 010** (primeiros passos, acesso da equipe e publicação na web): idem; separa o que dá para construir já do que espera o dono (Cloudflare, domínio, Resend, Turnstile, termos, Firebase), cada espera com uma chave ou um último passo; decide CAPTCHA (vale para o projeto inteiro), segundo passo na entrada, aviso no navegador, aviso de versão nova e os convites que hoje não saem por e-mail; telas na faixa NGW-30 a 39. **Plano pronto e na `main` local (`51f1eef`), levado ao dono em 02/12/2026** com duas escolhas (P1 ponto no mapa sem as chaves do Google, P2 "computador do salão" por aba; recomendação A nas duas). Cerca de 4 semanas em seis frentes; 9 migrations; telas NGW-30 a 38 a desenhar; ADRs 0036 a 0038 (números a confirmar); dependência nova `webview_flutter` no app da cliente para o CAPTCHA. Tudo constrói já, com cada espera do dono atrás de uma chave; aviso no navegador sem Firebase. A frente não pôde gravar as respostas do dono na spec (a permissão da sessão barrou por terem vindo pelo orquestrador): o orquestrador gravou. Correções a aplicar em outras specs e documentos estão no relatório do plano. Aberta em 02/12/2026 | encerrada |
| F50 | `docs/007-db-follow-ups-review` | revisão de segurança independente do lote da F46 (`origin/main...43526d3`), com opinião pedida sobre `author_account_deleted` antes da primeira resposta e sobre deixar a lista de espera e a remarcação sem a trava. Aberta em 02/12/2026 **Veredito final: "pode enviar" no `18ffb17`** (02/12/2026; relatório em `specs/007-favoritos-e-avaliacoes/checklists/revisao-do-lote-de-ajustes.md`, na `main` local). Sobra, sem impedir (R1): excluir conta ao mesmo tempo que um salão encerra pode travar as duas operações uma na outra; conserto no próximo lote do banco | arquivada em 02/12/2026 |
| F51 | `feat/007-app-reviews-all` | junta as duas fatias de avaliações do app num ramo linear em cima da `main`: os 11 commits da F38 e os 8 da F39, resolvendo os conflitos (textos, arquivos gerados, mapeador de avisos), um só carregador das fotos privadas, destaques na demonstração; e o aspecto "travado" de chips, estrelas e botão de fechar no `horelia_ui`, como nas pranchas da CLI-44. **Pronta (`872e3c7`, 24 commits sobre a `main`), na `main` local desde 02/12/2026:** as 19 escolhas entraram sem conflito; um só carregador das fotos privadas (a versão antiga de uma das fatias não mandava a chave do app: corrigido); destaques e estrelas na demonstração; tipos de aviso com nomes coerentes; aspecto "travado" de chip, estrelas e botão de fechar no `horelia_ui`, com dois valores novos de opacidade e o registro no `design-system.md`. Conferido aqui: geração, análise e formato limpos; cliente 2.624, `horelia_ui` 316, `horelia_core` 83, Negócios 431. **Segunda passada da revisão (F43): um achado médio que impede (A1: depois de enviar ou apagar a avaliação, "Anteriores" e o detalhe ficam desatualizados) e outros menores, devolvidos à frente em 02/12/2026.** **Correções entregues (`8587822`, 15 commits) e aprovadas na terceira leitura da F43 ("pode seguir").** A1: uma porta de domínio avisa os agendamentos depois de enviar ou apagar a avaliação; mais A2 a A7, B1 a B7, C1, C2 e D1. Conferido aqui na árvore inteira: geração, análise e formato limpos; cliente 2.640, `horelia_ui` 317, `horelia_core` 83, `horelia_data` 62, `horelia_auth` 58, Negócios 431, ferramenta 109 (7 pulados até o lote do banco), regra do CI 35, build da web. No envio de 02/12/2026. Sobra, sem impedir: três testes e recusar "." como nome de arquivo (pedido à frente) Os três testes e a recusa de "." chegaram (`4eddec1`) e estão na `main` local: cliente 2.642 testes. Arquivar depois do próximo envio | `session_0184huJPTz1AZCg2azoVbimP` |
| F52 | `ci/cheaper-main-runs` | CI mais barato (ADR-0036): cada área (Flutter, banco, funções, Android, migrations, publicação) compara com a última execução em que **ela** passou, por um roteiro próprio (`tools/ci/changes.py`, 35 testes), sem esconder a falha da publicação; erro inesperado faz rodar tudo; um passo só conta como prova se o comando de verdade teve sucesso. **Na `main` local desde 02/12/2026 (`bef8b72`, quatro commits), com "pode integrar" da revisão independente (F53) depois de corrigido um achado alto** (testes do app e da ferramenta leem respostas de exemplo e migrations da pasta do banco: essas pastas agora contam para a área do Flutter). Nos últimos 10 envios, 382 minutos virariam 228; envio só de documentação, 5 a 6. O primeiro envio depois da mudança roda tudo (mexe no próprio CI) e é o teste de verdade; desfazer é reverter o commit `ci(ci)`. Quando o dono corrigir o token, o primeiro envio publica sozinho as funções pendentes das specs 003 a 007. Como o ADR-0036 fica com esta frente, os ADRs propostos nos planos 009 e 010 sobem de número ao gerar as tarefas. Arquivar depois do primeiro CI | `session_0184huJR6racRBYhEvdrmoBr` |
| F53 | `docs/ci-cheaper-runs-review` | revisão independente da mudança do CI: achado alto na primeira passada, **"pode integrar" na reconferência (`f20a3dd`, 02/12/2026)**. Relatório em `docs/engineering/revisoes/revisao-do-ci-mais-barato.md`, na `main` local. Nota que sobra, sem impedir: se a busca do histórico do git falhar, a publicação das funções pode ser pulada (as checagens rodam do mesmo jeito) | encerrada |
| F54 | `test/007-e2e-reviews` | spec 007, ponta a ponta (T092, T093, T100) e o E5 da 003 (T069): **escritos e na `main`** (`baffca3`); E40 a E44 verdes na rodada `47005906149`, E5 falhou e volta para a segunda rodada (ramo `test/e5-back-to-origin`) (quatro commits, `0a97efe`, 03/12/2026). Servidor auxiliar com `POST /visit` (atendimento passado já concluído, com falta ou aberto); E40 a E43 e o lado Android do E44 em `apps/cliente/integration_test/reviews/`; o lado web do E44 em `apps/negocios/integration_test/`; o E42 vai sem foto (T078 a T080 não existem); o E5 deixou de ser pulado; `e2e.yml` com 120 minutos de limite. Passaram no Chrome contra a pilha local; **falta a rodada no emulador: `47005906149`, disparada em 03/12/2026 no `wip/orchestrator-main`**. As tarefas só são marcadas depois dela. Achado: com os dados reais ligados o app mostra também os três salões da demonstração (pergunta levada ao dono) | `session_0184huJNpmtRRyaov6xd65rY` |
| F55 | `docs/open-tasks-audit` | conferência das 34 tarefas abertas das specs 001 a 005: **na `main` local** (`cd0c962`, cinco commits, 02/12/2026). Fechou 16 com evidência (ponta a ponta pela rodada `46962246641`, quickstart da 003 pelo CI `46973827018`, revisões de segurança da 003 e da 004); o `/speckit-converge` acrescentou 4 tarefas na 004 (T092 a T095) e 10 na 005 (T146 a T155). O que falta está na seção 3. Não rodou testes: só leitura. As perguntas vieram em linguagem simples e foram decididas ou guardadas (`decisions.md`, 02/12/2026) | arquivada em 02/12/2026 |
| F56 | `design/009-negocios-boards` | pranchas da spec 009: **54 pranchas (NGW-06 a NGW-17) na `main` local** (03/12/2026), no padrão das NGW-01 a 05, com celular e estados, e a escolha P1-B desenhada (com a A, a NGW-17 sai e o resto fica). Fontes em `docs/design/fontes/claude-design-v2/V2-NGW-06*` a `17*`, prévias leves (WebP, 2,97 MB) e quatro folhas de contato em `docs/design/previas/009/`, aprovação em `specs/009-negocios-catalogo-e-equipe/checklists/pranchas.md` (linha do dono em branco, tabela FR × prancha, 7 perguntas). Os dois commits de prévias da frente entraram juntos num só, para os PNG pesados não ficarem no histórico. Não conferido pela frente: zoom de 200%, fonte grande, leitor de tela (a prova é na tela Flutter). Falta levar o topo novo às NGW-03, 04 e 05. O gerador das pranchas está em `tools/design/ngw/` (`b29f566`; só Python da biblioteca padrão; rodar de novo não muda nada; uma spec nova entra com um módulo e os códigos em `is_ours` e `ORDER`) | arquivada em 03/12/2026 |
| F57 | `docs/009-tasks` | `tasks.md` da spec 009 como **rascunho** (vale quando o dono aprovar o plano; parte das escolhas recomendadas: P1-B e a prova curta da foto dando certo): **104 tarefas, na `main` local** (`0a52356`, dois commits, 02/12/2026); os 54 FR e os 10 SC cobertos. Frentes: A banco (T009 a T042), B Negócios e `horelia_core` (T043 a T086, atrás de `SALON_SETTINGS_ENABLED`), C ferramenta (T087, T088), D documentos e CI (T089 a T092), fase 5 de integração (T093 a T104). A análise corrigiu o plano: logo e capa pelo `add_photo` com a declaração; `image_picker` não está no lockfile (pacote novo, com ADR); ADR da 009 passa a ser o **ADR-0037**. Pranchas em 4 rodadas (NGW-06 e 16; 07 a 10; 11 a 13; 14, 15 e 17) | arquivada em 02/12/2026 |
| F58 | `docs/008-tasks` | `tasks.md` da spec 008 como **rascunho** (parte das escolhas P1A, P2A e P3A): **122 tarefas, na `main` local** (`a85461d`, três commits, 02/12/2026); os 42 FR e os 10 SC cobertos; nenhum ADR novo. Frentes: 0 contratos, A banco (M1 a M9, pgTAP 170 a 178, disputa 19 a 28), B funções, C Negócios (E60, E61 e o lado do salão de E62 e E63), D app da cliente (CLI-47), E ponta a ponta da cliente, F documentos; ordem 0, F, A, B, C, D, E. Depende da 009: `SalonShell`, `get_salon_services`, `get_salon_team`. | arquivada em 02/12/2026 |
| F59 | `docs/010-tasks` | `tasks.md` da spec 010 como **rascunho** (parte das escolhas P1-A e P2-A): **128 tarefas, na `main` local** (`5c66e0e`, três commits, 03/12/2026); os 62 FR e os 13 SC cobertos. Frentes: A banco (T009 a T048, M1 a M9, pgTAP 180 a 189, disputa do 29 em diante), B funções (T049 a T055), D pacotes e app da cliente (T056 a T063), C Negócios (T064 a T092), E ferramenta (T093 a T097), F site, CI e documentos (T098 a T104); ponta a ponta E70 a E75. ADRs 0038 a 0040. A casca e o guarda de texto digitado são da 009; o CAPTCHA nasce desligado na pilha local (liga em T112); chave nova `TURNSTILE_PAGE_URL`; `SALON_SETTINGS_ENABLED` entra no job `negocios-web` (T101) e liga em T116. Espera o dono: "Sair de todos os lugares" em até 1 hora no app da cliente (T008) | arquivada em 03/12/2026 |
| F60 | `fix/cliente-converge-gaps` | app da cliente, lacunas que a conferência achou: **na `main` local** (cinco commits, `bc5adf5`, 03/12/2026; conferido aqui: gen, analyze e format limpos, cliente 2.669 testes). 002 T053 (sobrancelhas da demonstração num dia em que o Ateliê abre), 004 T092 (foto tirada do ar mostra "Esta foto não está mais disponível"), T093 (serviço de outro salão responde não encontrado), T094 (WhatsApp, Instagram e mapa abrem em salão real, sem pacote novo; a prova é no celular), 005 T146 (remarcar relê ao voltar para o app). A T150 (a) já estava no código (`66022fd`). Sobra: tirar a marca de "abre fora do app" do "Como chegar" do detalhe do agendamento, e o "próximo horário" da demonstração que cai em dia fechado | arquivada em 03/12/2026 |
| F61 | `fix/negocios-converge-gaps` | Horélia Negócios, lacunas da 005: **na `main` local** (`da51d22`, quatro commits, 03/12/2026; conferido aqui: gen, analyze e format limpos, Negócios 456 testes, build da web, teste do roteiro). T147: o build de `stg` e `prod` recusa a partida sem `HORELIA_REAL_DATA=true` (`NegociosConfig.ensureFitFor`) e há o roteiro `tools/quality/check_negocios_real_data.sh` (9 casos), que o job de publicação da 010 roda antes do `flutter build web`. T148: salão encerrado e as recusas do convite com texto próprio. T150 (b): cada recusa de cancelar tem o seu texto e o detalhe recarrega; (c) já existia, teste reforçado. Sobra para o banco: quando outra pessoa da equipe já cancelou, o banco devolve sucesso e o motivo digitado não é guardado | arquivada em 03/12/2026 |
| F62 | `design/008-negocios-boards` | pranchas da spec 008: **41 pranchas (NGW-20 a NGW-27 e 10 da CLI-47) na `main` local** (quatro commits, `cb50e51`, 03/12/2026; conferido aqui: gerador repetível, nenhuma prancha da 009 mexida, folhas de contato olhadas, nada cortado). Prévias leves em `docs/design/previas/008/` (2,2 MB, sem PNG); aprovação e seis perguntas em `specs/008-negocios-agendar-e-clientes/checklists/pranchas.md`. A pergunta 3 (cinco abas no celular, faixa que rola) mexe na casca da 009. Sobra pequena: a Juliana faz Manicure em gel na 008 e na NGW-07 da 009 só a Bianca faz (dado de exemplo). | integrada; arquivar depois do push |
| F63 | `test/cliente-discover-and-goldens` | app da cliente: **na `main` local** (cinco commits, `7b62bcad`, 03/12/2026; conferido aqui: gen, analyze e format limpos, cliente 2.760 testes e 30 pulados). 004 T095 (imagens de referência das páginas CLI-20 a CLI-25 com dados no formato real) e o teste Dart das 30 buscas do SC-007 (T078; falta o Patrol, F67). Acertos: "Como chegar" deixa de se marcar como link externo; o horário de exemplo da demonstração cai sempre com o Studio aberto; nome longo cortado no topo recolhido do perfil (achado pelas imagens novas). Para a rodada de design: o texto padrão herda `letterSpacing` 0,25 do Material no `horelia_ui`; ver se é de propósito. | integrada; arquivar depois do push |
| F64 | `test/negocios-edge-cases` | Horélia Negócios, 005 T149: **primeira entrega na `main` local** (três commits, `1330e99`, 03/12/2026; Negócios 456 → 478 testes). Achou e consertou a folha de bloquear que abria num horário passado depois das 23:00. Segunda rodada pedida no mesmo ramo: liberar bloqueio que não existe fecha o painel e avisa; bloquear entre 23:46 e 23:59 abre no dia seguinte; atualizar `checklists/casos-de-borda-T135.md` (decisões em `decisions.md`). | ativa, sessão `session_0184huJNqakL1qQLDywq6hEL` |
| F65 | `docs/004-005-pending-docs` | só documentos: **na `main` local** (nove commits, `af6bd14`, 03/12/2026; 15 arquivos). Fechou 004 T086 e 005 T141; o F14 foi para `decisions.md`. Achado: o job `negocios-web` que o plano da 005 previa no `main.yml` não existe (é da spec 010, T101). | integrada; arquivar depois do push |
| F66 | `design/010-negocios-boards` | pranchas da spec 010 (NGW-30 a NGW-39), pelo gerador, sobre a casca da 009 e a faixa de abas da 008, com P1-A e P2-A; prévias leves em `docs/design/previas/010/`; aprovação em `specs/010-negocios-acesso-e-publicacao/checklists/pranchas.md`; atualiza o parágrafo do gerador em `tools/design/README.md`. Parte de `design/008-negocios-boards`. | ativa, sessão `session_0184huJQV7ztuskqRb8xFMU3` |
| F67 | `test/cliente-midnight-and-discover-e2e` | app da cliente, só testes: meia-noite no fuso do salão nos ViewModels (o que falta da 005 T149) e o cenário Patrol do Descobrir contra a pilha local (o que falta da 004 T078; E26 e E27 se livres). Parte de `test/cliente-discover-and-goldens`. Não mexe em `tasks.md`. O Patrol entra na mesma rodada do `e2e.yml` que reprova ou aprova o E5. | ativa, sessão `session_0184huJPbNm4btGqdKe4r2jX` |
| F32 | `docs/007-db-security-recheck` | reconferência independente das três regras do dono no banco da 007. Primeira passada (`29f7eef..0770857`): um achado médio que impedia (a dona lia no `audit_log` a entrada do sistema `no_show_after_review`). **Segunda passada (`0770857..5ed5895`), 02/12/2026: "pode enviar"**: com o token da dona, da gerente, da profissional e de outro salão, 0 linhas em cada passo do ciclo; o admin lê as 6; o pedido do salão segue gravado como antes; nenhum grant, política ou formato mudou. Relatório completo na `main` (`specs/007-favoritos-e-avaliacoes/checklists/reconferencia-das-tres-regras.md`). | encerrada |

Entraram na `main` em 01/12/2026: F2 (arquitetura, T143), F4 (rascunho da spec 007,
`specs/007-favoritos-e-avaliacoes/spec.md`, com 8 escolhas para o dono no fim) e F5 (no
detalhe do Negócios, a profissional passa a escutar o canal dela; 230 testes no Negócios;
falta conferir com uma conta de profissional na bancada) e F3 (relatório da revisão de
segurança da cadeia da 005, T136, em
`specs/005-agenda-e-agendamento/checklists/revisao-de-seguranca-T136.md`: nenhum
vazamento entre salões; 10 achados, nenhum pede migration agora). As frentes F7 e F8
partiram do ramo do relatório: integrar só os commits delas. Achados da revisão ainda sem
frente: 6 (o app da cliente mantém o canal antigo depois de a sessão cair), 7 (e-mail do
salão vai para um contato não conferido) e 8 (sem teto de agendamentos por conta entre
salões; pede migration, fica para antes do beta aberto). A T136 fechou em 01/12/2026 com a F7 (Negócios na web: a regra de segurança da página
deixa passar os estilos do Flutter e ganhou mais quatro travas; a agenda confere o acesso
a cada 5 minutos e ao voltar para a aba; sair numa aba sai em todas; 266 testes no
Negócios; não foi visto com sessão de verdade em duas abas nem com os cabeçalhos servidos
pelo Cloudflare) e a F8 (entrou em 01/12/2026: a função de avisos não perde mais aviso quando o
Resend recusa a chave ou não está configurado, sem migration; 33 testes Deno, conferidos
pela frente e pelo CI, não nesta sessão, que não tem Deno; o comportamento com o Resend
de verdade ainda não foi visto). A F1 (T142) entrou em 01/12/2026: testes dos casos de borda nos dois apps e
8 correções de fluxo que os testes acharam (voltar e controles presos durante a ação);
cliente 2.181 testes, Negócios 240. Sobraram duas correções pequenas da 005, anotadas no
`decisions.md` 6.3: saída na tela de lembrete aberta por link e o aviso certo ao cancelar
pelo salão um horário que já mudou. A segunda entrou em 01/12/2026 (F16; 276 testes no
Negócios; não foi vista num navegador de verdade). Falta a primeira, em `apps/cliente`:
ela entrou em 02/12/2026 com a F19, junto com o texto do aviso sem preposição e a linha
"Novidades e ofertas" fora da Privacidade (cliente com 2.321 testes aqui). A
primeira execução do `e2e.yml` (46744544614, 01/12/2026) parou aos 8 minutos por falta de
disco na máquina do GitHub, no passo que compila o app e os testes; a F6 corrige. Enquanto o token do CI não for corrigido, cada push roda todas as
áreas: juntar as integrações num push só.

As frentes A (T117), B (Patrol e `e2e.yml`) e C (documentos da 005, T135 e o gerador)
entraram na `main` em 30/11/2026, e a spec 006 (frente D) em 01/12/2026, como rascunho. Os
ramos delas ficaram só no computador do dono e não foram para o remoto.

A validação no aparelho e os painéis ficam com a bancada local, junto com o dono.

## 6. Próximas frentes sugeridas

Uma frente por linha, sem arquivos em comum:

1. **Validação no aparelho** (na bancada local, não é frente do orquestrador): login por código, cadastro, exclusão
   de conta, importar um salão de teste, marcar, remarcar e cancelar no celular com o
   Negócios aberto no Chrome; lista do que falhou.
2. **Primeira execução do `e2e.yml`** pelo `workflow_dispatch` (cerca de 50 minutos),
   depois de a `main` ficar verde; o que falhar vira correção numa frente.
3. **Testes dos buracos da tabela 4.5 da 005** (T142).
4. **Plano da spec 006**, depois de o dono aprovar a spec.
5. **Spec de favoritos e avaliações:** `/speckit-specify`; o dono aprova a spec e o plano
   antes do código.
6. **Refinamento de UX** do Negócios, com a lista do dono.
7. **Arquitetura, seções 2, 4.1 e 4.5** (T143) e a revisão de segurança da cadeia (T136).

## 7. Receitas e armadilhas

- **Commit a mais de uma frente já integrada** (02/12/2026): traga pelo hash exato (`git cherry-pick <hash>`), não por uma faixa. A ordem do `git log` engana, a faixa pode repetir um commit já trazido, e o cherry-pick para no meio com a sequência aberta; confira com `git status` antes de qualquer commit.
- **Cópia de segurança sem gastar CI** (02/12/2026): commits que esperam um envio ficam só nesta máquina, que é temporária. `git push origin HEAD:refs/heads/wip/orchestrator-main` guarda tudo num ramo à parte; ramo que não é a `main` não dispara o `main.yml`. Depois que a `main` receber os commits, o ramo pode ser apagado pelo dono.
- **Rodar os testes do roteiro do CI** (`cd tools/ci && python3 -m unittest discover -p "*test*.py"`) cria `__pycache__`; a pasta está no `.gitignore` desde 02/12/2026.

- **Título de commit de frente não passa pelo gancho daqui** (02/12/2026): `cherry-pick` não roda o `commit-msg`, e nem toda frente tem o lefthook. Um título com 73 caracteres (`1fd5bb3`, favoritos) reprovou a etapa `commits` do CI no push `60653c0`; não segurou as migrations (a etapa `migrations` só depende de `checks`), mas a execução fica vermelha e não dá para corrigir sem reescrever a `main`. Antes de cada push: `npx commitlint --from origin/main --to HEAD`; se reprovar, corrigir o título ainda no local.

- **Imagens fora do Linux:** nos dois apps, os testes com a marca `golden` não rodam no
  Windows nem no Mac (`dart_test.yaml`, `on_os`), porque lá o texto sai com alguns pixels
  de diferença e 108 imagens de página falhavam. Valem no Linux: no CI e na sessão da
  nuvem. Imagem nova ou alterada se gera e se confere no Linux.

- **Antes de `dart run melos …` e de todo `git push`:** `flutter pub get` na raiz. Se o
  Melos disser "version solving failed", apague as pastas `.dart_tool` do worktree e rode
  de novo.
- **Integrar uma frente:** `git cherry-pick <base>..<ramo-da-frente>` sobre a `main`
  (nunca merge, nunca force push); rodar `melos run gen:check`, `melos analyze`,
  `melos run format:check` e os testes dos pacotes tocados; só então `git push`.
- **Banco e app da mesma spec:** primeiro o banco, esperar o CI aplicar, depois o app.
- **Um push por vez na `main`:** esperar a execução do `main.yml` terminar antes do
  próximo, para o GitHub não cancelar a etapa de migrations que ficou na fila.
- **Migration:** ainda não aplicada, corrige no próprio arquivo; aplicada, cria outra. As
  migrations de uma spec nova têm data depois da última aplicada.
- **Sem Docker no computador do dono** (ADR-0021): numa sessão local, o banco é validado
  pelo CI ou por uma frente numa sessão da nuvem; não declare pgTAP rodado sem ter rodado.
- **Docker na sessão da nuvem:** `dockerd` em segundo plano e `SUPABASE_INTERNAL_IMAGE_REGISTRY=docker.io`.
  Se o Docker Hub responder 429, baixar as mesmas imagens de `mirror.gcr.io` e reetiquetar.
  Dois bancos ao mesmo tempo: no segundo, `project_id` diferente e portas +1000 no
  `supabase/config.toml`, com `git update-index --skip-worktree`.
- **Ordem dos testes do banco:** `npx supabase db reset`, `npx supabase test db`, o
  roteiro de disputa (`supabase/tests/concurrency/run.sh`) e, por último, o de desempenho.
- **Frentes em sessões da nuvem:** cada uma parte de um ramo publicado, trabalha no ramo
  dela e nunca reescreve histórico; para mudar de base, ramo novo e cherry-pick.
- **Hook de parada pedindo autor "Claude":** recusar; a regra de autoria do `CLAUDE.md`
  vale sobre ele.
- **Ramos remotos:** os antigos, já integrados, foram apagados em 30/11/2026; ficam só a
  `main` e o ramo do release-please. Apague o ramo de cada frente depois de integrar.
- **Push demora:** o hook de `pre-push` analisa o workspace inteiro e leva de 10 a 20
  minutos nesta máquina; rode o push em segundo plano.
