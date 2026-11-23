# Quickstart: validar a spec 003 (conta e acesso de verdade)

Como provar, camada por camada, que a spec funciona. Os detalhes de cada peça estão em
[data-model.md](data-model.md) e [contracts/](contracts/). Nenhum teste automático manda
e-mail de verdade: na pilha local, o Auth entrega no Mailpit.

Pré-requisitos gerais: Node 22.12 ou mais novo e `npm install` na raiz (CLI do Supabase do
`package.json`), Flutter do `.fvmrc` e `melos bootstrap`. A spec 001 precisa estar na base:
as migrations desta spec vêm depois das dela.

## 1. Banco local (pgTAP)

Precisa de Docker. Roda no CI e na sessão do Claude (`dockerd` e
`SUPABASE_INTERNAL_IMAGE_REGISTRY=docker.io`, `CLAUDE.md` seção 5). A máquina do dono não
precisa.

```bash
npx supabase db reset
npx supabase test db
npx supabase db lint --schema public,private --fail-on error
```

Esperado: todos os arquivos de `supabase/tests/database` passam, inclusive os novos `090` a
`093` (e o `094` na fase Apple), e o lint não acusa erro. O que cada arquivo prova está em
[contracts/rpc.md](contracts/rpc.md#testes-pgtap).

Conferência manual rápida da pré-requisição, com a pilha de pé (`npx supabase start`):

1. Criar uma conta pelo código. Pode ser pelo app `dev` apontando para a pilha local, ou
   pela API de Auth local com um e-mail `@example.test`, lendo o código no Mailpit
   (`http://127.0.0.1:54324`).
2. Guardar o token de acesso dela.
3. Excluir a conta com o código recente (`delete_my_account`).
4. Repetir uma leitura de `profiles` com o token antigo. Esperado: erro com
   `account_deleted`, e não os dados.

## 2. Edge Functions

Precisa do Deno 2 (o mesmo do `edge_runtime`).

```bash
deno fmt --check supabase/functions
deno lint supabase/functions
deno test supabase/functions
```

Esperado: os casos de [contracts/edge-functions.md](contracts/edge-functions.md) passam,
com `fetch` e banco falsos, e nenhum e-mail ou token no console.

Com a pilha local de pé, também dá para rodar a função de verdade e chamá-la como o
`pg_cron` chama:

```bash
npx supabase functions serve account-cleanup --env-file supabase/functions/.env.local
```

O `.env.local` fica fora do git e tem só o `ACCOUNT_CLEANUP_SECRET` de teste, sem PostHog.
Esperado: uma exclusão pendente passa para `analytics_status = not_configured`.

## 3. App (testes de unidade, ViewModel e widget)

```bash
melos run gen
melos analyze
melos run format:check
melos run test:coverage
```

Esperado: tudo verde, cobertura de pelo menos 80% em `domain/` e `ui/`. O `horelia_data`
fica perto dos 99% de hoje, com os erros novos do Auth.

## 4. Ponta a ponta (Patrol)

Roda no CI (`e2e.yml`, sob demanda e antes de cada release, P8), num emulador Android, com
a pilha local (banco, Auth, API e Mailpit) e o app `dev` apontando para `10.0.2.2`. O código
de cada passo é lido na API do Mailpit, buscando pelo destinatário. Os e-mails são
`e2e-<aleatório>@example.test`.

| Cenário | Prova |
|---|---|
| E1 Convidada | boas-vindas → "Continuar como convidada" → Início de convidada; fechar e reabrir abre no Início; coração, Agendamentos, Favoritos, sino e "Entrar" no Perfil mostram o convite; nenhuma linha nova em `auth.users` (US-013) |
| E2 Conta nova pelo código | e-mail com maiúsculas e espaço → código errado (erro e dígitos mantidos) → código certo → cadastro → permissões → Início com o primeiro nome (US-014, US-015) |
| E3 Voltar do cadastro | conta nova → cadastro → voltar → Entrar, sem sessão; reabrir → boas-vindas (FR-019) |
| E4 Sessão guardada | entrar, fechar e reabrir → Início com conta; modo avião e reabrir → Início com conta e estado sem conexão nas telas (US-017, cenários 1 e 2) |
| E5 Volta ao ponto de origem | convidada no perfil de um salão → coração → entrar com conta existente → volta ao perfil, coração marcado, voltar não mostra tela de entrada (US-017, cenário 4) |
| E6 Sair | Perfil → Sair → Entrar; nenhum dado da conta nas telas; o selo "Último acesso" continua (US-018) |
| E7 Reenviar código | esperar os 60 s → "Enviar um código novo" → o código anterior é recusado como vencido, o novo entra (US-014, cenário 6) |
| E8 Excluir | Privacidade → Excluir → marcar → folha final → código errado → código certo → boas-vindas; no banco, perfil anônimo e nenhuma linha em `auth.users`; entrar de novo com o mesmo e-mail → cadastro vazio (US-019, cenários 1 a 4 e 8) |
| E9 Sem internet ao excluir | modo avião na folha final → "Não deu para excluir a sua conta. Nada foi apagado."; tudo continua no banco (US-019, cenário 6) |
| E10 Sessão terminada pelo servidor | conta aberta no app; a conta é excluída por fora (SQL na pilha local) → próxima ação → aviso "A sua sessão terminou…" uma vez, app segue como convidada (US-017, cenário 5) |
| E11 Pedido de cópia | Privacidade → Baixar uma cópia → aviso dos 15 dias; tocar de novo → o mesmo pedido, sem duplicar |

Recusa da dona única, rascunho encerrado e o histórico do salão são provados no pgTAP
(`091`). O E2E não monta salões.

## 5. Casos de borda de fluxo (WORKFLOW 4.5)

Cada ação tem teste de widget para os casos que se aplicam. A lista completa e os que não
se aplicam estão no [plan.md](plan.md#casos-de-borda-de-fluxo-workflow-45).

## 6. Roteiro do dono nos aparelhos

Feito pelo dono depois que o CI aplicar as migrations e publicar a function, com a lista de
configuração do [plan.md](plan.md#o-que-o-dono-configura-fora-do-código) cumprida até o
item que cada passo pede.

1. **Código por e-mail (antes do domínio)**:
   - no APK `dev` ou `stg`, entrar com o e-mail do dono (o único que o Resend entrega sem
     domínio);
   - conferir o e-mail em português, sem link, e a contagem de 60 s;
   - medir do toque em "Receber código" até o Início com cadastro: menos de 2 minutos
     (SC-001).
2. **Google no Android**: no `dev` (chave de debug) e no `stg` do CI (chave fixa):
   - conta nova (cadastro com o nome preenchido) e conta existente;
   - fechar a janela sem escolher (volta sem erro);
   - Google com o mesmo e-mail de uma conta criada pelo código entra na mesma conta
     (US-016, cenário 4);
   - menos de 1 minuto (SC-001).
3. **Dois aparelhos**: entrar nos dois, sair em um, o outro continua (FR-026); excluir em
   um, o outro mostra o aviso de sessão terminada na próxima ação.
4. **Exclusão**:
   - com uma conta de teste: confirmar no painel (Table Editor) que o perfil ficou sem
     nome e celular, que a conta sumiu de Authentication → Users e que
     `private.account_deletions` tem a linha;
   - depois de 10 minutos, com o Vault e os segredos cadastrados, os passos externos saem
     de `pending`.
5. **Privacidade (SC-006)**: depois do roteiro completo, buscar o e-mail e o celular de
   teste no Sentry (Issues e Breadcrumbs), no PostHog (Persons e Events) e nos logs das
   Edge Functions. Esperado: nada. No PostHog, a pessoa da conta excluída não existe mais.
6. **Depois do domínio (SC-002)**:
   - 20 envios de código para contas Gmail, Outlook e iCloud;
   - pelo menos 19 na caixa de entrada, fora do spam, em até 1 minuto;
   - conferir no cabeçalho do e-mail que SPF, DKIM e DMARC passam.
7. **Fase Apple** (iPhone, com a conta Apple):
   - Apple com e sem "Ocultar meu e-mail" (Meus dados mostra o endereço da Apple);
   - o botão não aparece no Android;
   - excluir uma conta Apple: em até 10 minutos, `apple_status = done`, e a Horélia some
     de Ajustes → ID Apple → Entrar com a Apple.

## 7. Na nuvem, depois do push

O Claude não aplica nada na nuvem. O CI aplica as migrations e publica as functions só
quando os testes passam, e só com as credenciais do Environment `staging`.

1. No GitHub, aba Actions, a execução da `main` aparece verde, com os jobs `migrations` e
   `functions-deploy` listando o que aplicaram.
2. No painel do Supabase:
   - **Database → Extensions**: `pg_net` ligado;
   - **Integrations → Cron**: os trabalhos `account-cleanup` e `purge-access-logs`;
   - **Project Settings → Data API → Exposed schemas**: sem `private`;
   - **Advisors → Security**: nenhum erro novo.
3. Se a migration da pré-requisição (`alter role authenticator`) ou o trigger em
   `auth.users` forem recusados na nuvem, o job falha nessa migration e não registra nada
   dela. Vale o plano B de cada uma (research R1 e R9), num commit novo.
