# Research: Conta e acesso de verdade no app Cliente

Decisões técnicas do plano da spec 003. Cada uma tem a decisão, o motivo e o que foi
descartado. O que a spec e os documentos não resolvem virou pergunta ao dono no
[plan.md](plan.md#perguntas-para-o-dono) (P1 a P9); este arquivo segue com a recomendação
de cada uma. Itens marcados **conferir na implementação** dependem de um comportamento do
Supabase ou de um pacote que só se prova rodando; cada um tem o plano B escrito.

Base: a spec 001 (branch `feat/001-tenancy`, ainda fora da `main` e da nuvem), com
`profiles` criado por trigger em `auth.users`, vínculos, convites, papéis da plataforma e o
histórico imutável (ADR-0025).

## R1. Exclusão: a linha de `auth.users` é apagada e o perfil fica anônimo (F10)

- **Decision**:
  - A exclusão apaga a conta de login (`auth.users`) dentro de uma transação do banco. O
    Supabase apaga em cascata as formas de entrar (`auth.identities`), as sessões e os
    tokens de renovação de todos os aparelhos.
  - O perfil (`public.profiles`) **não** é apagado: perde nome, celular e aceite dos
    termos, ganha `deleted_at` e continua como registro anônimo para os vínculos,
    organizações, convites, papéis da plataforma e o histórico.
  - Para isso, a chave estrangeira `profiles.id → auth.users.id on delete cascade` da
    spec 001 sai, e entra um trigger `before delete on auth.users` que chama
    `private.erase_account(id, origem)`.
  - As outras chaves (`memberships.profile_id`, `organizations.owner_profile_id`,
    `invitations.invited_by`, `invitations.accepted_by`, `platform_roles.*`,
    `support_access_grants.support_profile_id`) continuam apontando para `profiles` sem
    cascata: como o perfil nunca é apagado, nenhuma delas barra a exclusão.
  - O trigger vale para qualquer caminho: a função que o app chama, o painel do Supabase
    (Authentication → Users → Delete) e a API de administração. Todos aplicam a mesma
    regra (FR-035: "atendido com as mesmas regras").
  - O FK sai **na mesma migration** que cria o trigger, para nunca existir um momento em
    que apagar a conta no painel deixe o perfil com nome e celular.
- **Rationale**:
  - Apagar a linha de `auth.users` é o caminho que a documentação do Supabase descreve
    ("Deleting users"), e o banco faz a cascata das tabelas do Auth.
  - Tudo o que é da Horélia muda numa transação só, então vale o "tudo ou nada" do
    FR-029.
  - Uma conta nova com o mesmo e-mail ganha outro `id`, logo um perfil novo e vazio
    (FR-033).
- **Alternatives considered**:
  - Exclusão "suave" do Auth (`auth.admin.deleteUser(id, true)`): exige a chave secreta,
    portanto uma Edge Function no caminho crítico, e a exclusão deixa de ser uma transação
    só com o resto. Guarda um hash do e-mail com o id.
  - Manter a linha de `auth.users` e limpar coluna por coluna: mexe em dezenas de colunas
    internas do Auth, que mudam de versão para versão.
  - Manter o FK em cascata e apagar o perfil: a spec 001 barra (vínculos e histórico
    apontam para ele) e o FR-030 pede anonimizar.
- **Conferir na implementação**: que o `postgres` (dono da função) pode apagar em
  `auth.users` e criar o trigger `before delete` também no projeto da nuvem, como já faz
  com o trigger `after insert` da spec 001. Plano B: a Edge Function `account-cleanup`
  ganha uma rota que chama `auth.admin.deleteUser` depois de a função do banco anonimizar,
  e o "tudo ou nada" passa a valer só para a parte da Horélia, com a conta de login apagada
  logo em seguida e repetida até dar certo.

## R2. Reautenticação com o código de 6 dígitos

- **Decision**:
  - A folha final da exclusão pede um código novo pelo mesmo caminho do Entrar:
    `signInWithOtp(email da conta, shouldCreateUser: false)` e
    `verifyOtp(type: email)`. Vale também para quem entrou com Google ou Apple (FR-028).
  - Conferir o código cria uma sessão nova da mesma conta, com um registro do método no
    token (`amr`: método e horário).
  - `public.delete_my_account()` só aceita um token cujo `amr` tenha um método de código
    por e-mail com horário de até **10 minutos** atrás; senão,
    `reauthentication_required`.
  - Os limites são os mesmos do Entrar: um código a cada 60 s, validade de 10 min e as
    tentativas por rede (R10).
- **Rationale**: nenhuma peça nova: o mesmo modelo de e-mail, os mesmos limites, os mesmos
  erros e a mesma tela de código. A regra fica no banco (`CLAUDE.md`, seção 7), não no
  app: chamar a função sem o código recente não exclui nada.
- **Alternatives considered**:
  - `auth.reauthenticate()` do Supabase: o código que ele envia só é aceito na troca de
    senha, que a Horélia não tem.
  - Tabela própria de códigos e envio pelo Resend numa Edge Function: outro modelo de
    e-mail, outro limite de envio e outro ponto de falha, para fazer o que o Auth já faz.
- **Conferir na implementação**: o nome exato do método que o Auth grava no `amr` para o
  código por e-mail (`otp`, `magiclink` ou `email/signup`). A função aceita os três; o
  teste E2E prova o valor real e o pgTAP fixa o caso.

## R3. Quem é a única dona ativa de um salão (Q2 da spec e P1 do plano)

- **Decision**:
  - Antes de enviar o código, o resumo da exclusão (`get_account_deletion_summary`) já diz
    se há salão que impede: a tela mostra o aviso de recusa (DS-06) com o nome de cada
    salão, sem gastar um código.
  - A função da exclusão confere de novo, com a linha do salão travada, e recusa com
    `sole_owner` se ela ainda for a única dona ativa de um salão em análise, aprovado ou
    suspenso.
  - **Salão encerrado** não impede e não muda: é somente leitura e não tem volta (spec
    001).
  - **Rascunho** em que ela é a única dona (recomendação da P1): é encerrado junto com a
    exclusão, com o motivo `owner_account_deleted` no histórico. Nunca foi enviado para
    análise, então não há cliente nem equipe afetada.
  - Os outros vínculos ativos dela são desativados com o motivo `account_deleted`. O
    trigger da spec 001 cancela os convites que ela enviou como dona.
- **Rationale**: é a resposta da Q2 aprovada. O aviso antes do código evita a pior
  experiência (digitar o código e só então saber que não pode).
- **Alternatives considered**: recusar também por rascunho (é a leitura literal da spec,
  mas, sem o app Negócios, ela não tem como encerrar o rascunho e depende do dono);
  desativar a última dona e deixar o salão sem dona (quebra o FR-017 da spec 001).

## R4. O que some, o que fica anônimo e o que fica

- **Decision**: a tabela completa, item por item, com o prazo de cada coisa que fica, está
  no [data-model.md](data-model.md#o-que-a-exclusão-faz-com-cada-dado). Em resumo:
  - **Somem na hora:** conta de login, formas de entrar, sessões, tokens, códigos
    pendentes; nome, celular e aceite dos termos do perfil; e-mail dela nos convites (P2);
    pedidos de cópia pendentes (viram cancelados); registros do Auth com o e-mail dela.
  - **Ficam anônimos, sem prazo no MVP:** o perfil (só `id`, `created_at`, `updated_at` e
    `deleted_at`), vínculos desativados, organização, convites que ela criou, papéis
    retirados, acessos do suporte encerrados e o histórico (herdado da spec 001, "sem prazo
    de exclusão no MVP").
  - **Ficam com prazo:** registros de acesso (data, hora, IP e ação), 6 meses depois da
    exclusão (Q4); o registro da exclusão, sem prazo no beta, como prova.
  - **Fora da Horélia, depois (R7):** perfil e eventos no PostHog; autorização do ID Apple.
- **Rationale**: FR-030 e FR-031, e os itens CHK004, CHK005 e CHK014 do checklist.

## R5. E-mail de quem foi convidada (P2)

- **Decision** (recomendação da P2):
  - O histórico da spec 001 grava o e-mail completo no registro `invitation.created`, e o
    histórico não muda depois. A partir da migration desta spec, o trigger de histórico dos
    convites grava o e-mail mascarado (o mesmo `private.mask_email` que a dona já vê na
    lista de quem aceitou um link). Nenhum convite existe na nuvem antes do app Negócios,
    então nenhum registro antigo fica com e-mail aberto.
  - Na exclusão, o e-mail é apagado dos convites que ela aceitou e dos convites pendentes
    para o e-mail dela; os pendentes são cancelados com o motivo `account_deleted`. A regra
    "exatamente um entre e-mail e link" passa a aceitar nenhum dos dois só em convite já
    fechado (aceito, recusado ou cancelado).
  - A troca também vale em salão encerrado: a exclusão passa pela guarda de "somente
    leitura" só nesse ponto, por uma marca da própria transação (`horelia.erasure`), que o
    app não consegue ligar.
- **Rationale**: sem isso, o SC-005 falha: buscar pelo e-mail dela acharia o convite e o
  histórico, que não estão na lista do FR-031.
- **Alternatives considered**: manter (zero código, mas a spec precisa mudar o FR-031 e o
  SC-005); mascarar em vez de apagar na tabela de convites (sobra um pedaço do e-mail
  ligado ao perfil anônimo).
- **Coordenação**: se a frente da spec 001 ainda puder mudar a migration do histórico antes
  da `main`, a máscara pode entrar lá, e esta spec só faz a parte da exclusão. O
  orquestrador escolhe; o plano segue com a troca nesta spec.

## R6. Registros de acesso por 6 meses (Q4 da spec e P6 do plano)

- **Decision**:
  - A fonte é o histórico do próprio Auth (`auth.audit_log_entries`): cada entrada, saída
    e renovação de sessão tem data, hora, IP e ação. O conteúdo (`payload`) também tem o
    e-mail.
  - Depois da exclusão, as linhas dela são copiadas para
    `private.deleted_account_access_logs` (só `profile_id`, `occurred_at`, `ip_address`,
    `action` e `purge_after`, que é a data da exclusão mais 6 meses) e apagadas do
    histórico do Auth, junto com as que a citam (`traits.user_id`).
  - **Ajuste da revisão de segurança (24/11/2026)**: a cópia e o apagamento saem da
    transação da exclusão e vão para o trabalho diário (`purge-access-logs`, 03:17 UTC). O
    histórico do Auth não tem índice para o `payload`, e com 2 milhões de linhas a busca
    levou cerca de 6 s na máquina local, perto do limite de 8 s das chamadas do app. A
    exclusão marca `private.account_deletions.access_logs_moved_at` como pendente, e o
    trabalho move os registros de todas as pendentes numa passada só. **Consequência**:
    por até 24 horas depois da exclusão, o histórico interno do Auth ainda tem o e-mail
    dela nos registros de acesso (nada fora dele: perfil, convites, sessões e formas de
    entrar somem na hora).
  - Um trabalho diário do `pg_cron` apaga o que passou de `purge_after`.
  - O mesmo trabalho limpa o registro `user_deleted` que o Auth grava quando a conta é
    apagada pelo painel, porque ele leva o e-mail: guarda só data, hora e ação.
  - Recomendação da P6: o mesmo trabalho apaga as linhas do histórico do Auth com mais de 6
    meses, de todas as contas.
- **Rationale**: o Marco Civil (art. 15) pede 6 meses de registro de acesso; o dado mínimo
  pede apagar depois. A Horélia não precisa capturar nada novo: o Auth já registra.
- **Alternatives considered**: registro próprio de cada chamada (mais tráfego e código, sem
  ganho); só os registros da plataforma do Supabase (o plano gratuito guarda 1 dia).
- **Conferir na implementação**: que o projeto grava `auth.audit_log_entries` (há uma
  opção de não gravar no banco) e que o `postgres` pode apagar ali. Plano B: o trabalho
  diário reescreve o `payload` das linhas dela sem o e-mail, em vez de copiar e apagar;
  se nem isso for permitido, o dono registra no relatório da exclusão que os registros do
  Auth ficam na plataforma pelo prazo dela, e a pergunta vai ao advogado.

## R7. Limpeza fora da Horélia: PostHog e Apple, com repetição

- **Decision**:
  - A exclusão grava uma linha em `private.account_deletions` com o estado de cada passo
    externo: perfil de análise de uso (`analytics_status`) e autorização da Apple
    (`apple_status`).
  - Um trabalho do `pg_cron` a cada 10 minutos chama a Edge Function `account-cleanup`
    pela extensão `pg_net`, só quando há passo pendente. O endereço e um segredo
    compartilhado ficam no Vault do Supabase.
  - A function:
    - pega os pendentes por uma função só da `service_role`, sem duas execuções pegarem a
      mesma linha (`for update skip locked`);
    - apaga a pessoa e os eventos no PostHog pelo identificador da conta;
    - revoga o token da Apple (R8);
    - grava o resultado de cada passo.
  - Falha vira nova tentativa com espera crescente (até 1 dia), sem limite. Depois de 20
    tentativas, a linha fica marcada para o dono olhar.
  - A exclusão nunca espera esses passos (FR-029).
- **Rationale**: o PostHog e a Apple só aceitam chamada HTTP com chave secreta, que não pode
  ir no app; o banco não faz HTTP sem extensão; repetir até dar certo precisa de algo que
  acorde sozinho. `pg_cron` + `pg_net` + Vault é o caminho que o Supabase documenta para
  agendar Edge Functions.
- **Alternatives considered**:
  - O app chamar a function logo depois de excluir: sem repetição se falhar ou se o app
    fechar.
  - Workflow agendado no GitHub: cerca de 700 minutos por mês só para isso.
  - Webhook do banco (Database Webhooks): também usa `pg_net`, sem repetição.
  - Fila `pgmq`: já instalada, mas ainda precisaria de algo que acorde e chame a function.

## R8. Revogação do ID Apple (fase Apple)

- **Decision**:
  - A Apple só revoga com um token da própria Apple, e o login nativo entrega ao app um
    código de autorização de uso único, que vale 5 minutos.
  - Logo depois de cada entrada com Apple, o app manda esse código à Edge Function
    `apple-link`. Ela troca o código por um token de renovação na Apple e guarda o token
    **cifrado** (AES-GCM, chave nos segredos das Edge Functions) em
    `private.apple_credentials`, ligado ao perfil.
  - Na exclusão, a `account-cleanup` revoga com esse token e apaga a linha.
  - Sem token guardado (a troca falhou em todas as entradas), o passo fica como
    `no_token`, com registro. A pessoa ainda pode tirar a Horélia em Ajustes → ID Apple no
    iPhone.
  - O segredo do cliente que a Apple pede em cada chamada é gerado na hora pela function,
    a partir da chave `.p8` (segredo das Edge Functions), então não vence a cada 6 meses.
- **Rationale**: o FR-029 pede repetir até dar certo, também quando a exclusão vem do
  Android, do painel ou do pedido por e-mail: só um token guardado permite isso.
- **Alternatives considered**: pedir a janela da Apple de novo na exclusão (só funciona no
  iPhone e na hora; sem repetição); guardar o token sem cifrar (quem lê o banco revoga ou
  usa a autorização).
- **Quando**: junto com a fase Apple (P3), que espera a conta do Apple Developer Program.

## R9. Conta excluída aberta em outro aparelho

- **Decision**:
  - Depois da exclusão, o token de acesso de outro aparelho ainda vale até vencer (até 1
    hora, `jwt_expiry = 3600`), mas não renova: os tokens de renovação sumiram com a conta.
  - Para fechar a janela na API, entra uma função de pré-requisição do PostgREST
    (`public.guard_request()`, ligada por `pgrst.db_pre_request`). Ela roda antes de toda
    chamada à API do banco e recusa com `account_deleted` quem tem o perfil excluído.
  - O trigger de validação do perfil também recusa qualquer escrita num perfil excluído
    (segunda barreira).
  - O app trata `account_deleted` como sessão terminada: sai neste aparelho e mostra o
    aviso.
- **Rationale**: sem isso, por até 1 hora, o outro aparelho poderia gravar algo ligado ao
  perfil anônimo (criar um salão, aceitar um convite e, nas próximas specs, agendar). Uma
  função só cobre todas as chamadas de hoje e das specs seguintes.
- **Alternatives considered**: conferir em cada função (cada spec nova precisa lembrar);
  baixar a validade do token (mais renovações, a janela continua); aceitar a janela (a spec
  aceita "até 1 hora" para perder o acesso, mas não fala de escrita nesse intervalo).
- **Conferir na implementação**: que a migration consegue rodar
  `alter role authenticator set pgrst.db_pre_request` no projeto da nuvem (a documentação
  do Supabase mostra esse uso). Plano B: a mesma checagem como uma função
  `private.assert_active_account()` chamada no começo de cada função que grava, e a regra
  vai para o `ARCHITECTURE.md`. Storage e Realtime não passam pelo PostgREST: as specs que
  os usarem conferem lá.

## R10. Números do Supabase Auth

- **Decision**:

  | Ajuste | Valor | Por quê |
  |---|---|---|
  | Tamanho do código | 6 dígitos | FR-008 |
  | Validade do código | 600 s (10 min) | FR-008 |
  | Intervalo mínimo entre códigos para o mesmo e-mail | 60 s | FR-010; a contagem da tela usa a mesma constante |
  | Conferências de código por IP | 30 a cada 5 min (padrão) | SC-008 |
  | Entradas e cadastros por IP | 30 a cada 5 min (padrão) | |
  | E-mails por hora (projeto) | 20 | R11 |
  | Renovações de sessão por IP | 150 a cada 5 min (padrão) | |
  | Validade do token de acesso | 3600 s (padrão) | "até 1 hora" (CHK012) |
  | Rotação do token de renovação | ligada, reuso por 10 s (padrão) | |
  | Confirmar e-mail | ligado (já está) | FR-005 |
  | Conta anônima, SMS, ligação manual de contas | desligados | fora do escopo |
  | Prazo de sessão e inatividade | sem (os dois são do plano Pro) | Assumptions |

- **SC-008 (conta)**: o código tem 1.000.000 de combinações. Uma rede faz no máximo 30
  conferências a cada 5 minutos, então 60 dentro dos 10 minutos de validade:
  60 ÷ 1.000.000 = 1 em 16.667, abaixo de 1 em 10.000. Pedir um código novo invalida o
  anterior e não soma chance.
- **Limite das tentativas (CHK010)**: passado o limite, o Auth responde 429 e o app mostra
  "Muitas tentativas" até a janela de 5 minutos andar.
- **Risco conhecido**: na rede de celular, muita gente sai pelo mesmo IP. Com o beta
  pequeno, os 30 por 5 minutos bastam; o número sobe se aparecer recusa por engano.
- **CAPTCHA (CHK037)**: entra por ADR (Turnstile ou hCaptcha, que o Auth já aceita) se
  acontecer qualquer um destes: os e-mails do dia passarem de 80 dos 100 do Resend em dois
  dias seguidos, ou um mesmo IP pedir mais de 20 códigos numa hora.

## R11. Resend como SMTP do Auth: antes e depois do domínio

- **Decision**:
  - **Antes do domínio**: SMTP do Resend com o remetente de teste do próprio Resend. O
    Resend só entrega para o e-mail do dono da conta Resend: dá para o dono testar todo o
    fluxo com o e-mail dele; outras contas de teste entram com Google.
  - **Depois do domínio**:
    - domínio confirmado no Resend (SPF, DKIM e DMARC, começando com `p=none` e subindo
      para `quarantine` quando o SC-002 passar);
    - remetente "Horélia" com um endereço de envio do domínio;
    - chave do Resend só de envio, restrita a esse domínio, no SMTP do Supabase;
    - a URL do site do Auth passa a ser a do domínio.
  - Limite de 20 e-mails por hora: aguenta um pico de entradas. Se o dia passar dos 100 do
    plano gratuito, o Resend recusa, o Auth responde erro e a tela diz que não enviou, com
    a sugestão do Google (FR-014). O dono acompanha o painel do Resend. Com a sessão
    guardada, cada cliente pede código poucas vezes.
- **Rationale**: o envio próprio do Supabase só entrega para a equipe do projeto e tem
  limite muito baixo. O Resend já é a escolha da arquitetura (ADR-0011).
- **Alternatives considered**: 4 e-mails por hora, para nunca passar de 100 no dia (trava
  num pico normal de uso); envio padrão do Supabase até o domínio (2 por hora).

## R12. Um modelo de e-mail só, com o código e sem link

- **Decision**:
  - O mesmo conteúdo para os dois modelos que o Auth usa no código: "Confirm signup" (conta
    nova) e "Magic Link" (conta existente, também a reautenticação da exclusão).
  - Assunto "Seu código de acesso à Horélia".
  - Corpo em português:
    - o código `{{ .Token }}` grande;
    - "vale por 10 minutos e só uma vez";
    - "use no app para continuar";
    - "se não foi você, ignore este e-mail: sem o código ninguém entra na sua conta";
    - sem link, sem botão e sem imagem externa até o domínio existir.
  - O arquivo fica em `supabase/templates/access-code.html`, é usado pela pilha
    local (`config.toml`) e é colado pelo dono nos dois modelos do painel.
- **Rationale**: FR-009. O Auth não separa o motivo do pedido (entrar ou excluir) sem truque
  com o endereço de volta. Por isso o texto é neutro ("para continuar").
- **Alternatives considered**: um aviso específico de exclusão no e-mail (precisaria de
  outro caminho de envio, R2); código no assunto (aparece na tela bloqueada).

## R13. Google: login nativo e as credenciais por flavor

- **Decision**:
  - O pacote `google_sign_in` (ADR-0011 já o nomeia) abre a janela do aparelho e entrega o
    `idToken`; o app chama `signInWithIdToken(provider: google)`.
  - O cliente OAuth "web" do Google Cloud é o `serverClientId` do app e o "Client ID"
    conferido pelo Supabase.
  - No Android não há arquivo de configuração do Firebase: vale o cliente "Android" com
    nome do pacote e impressão digital SHA-1, um por flavor e por chave de assinatura:
    - `br.com.horelia.cliente.dev` com a chave de debug da máquina do dono;
    - `br.com.horelia.cliente.stg` com uma chave fixa do `stg`;
    - `br.com.horelia.cliente` com a chave de upload e, depois, a do Google Play.
  - Hoje o APK `stg` do CI é assinado com a chave de debug do próprio runner, que muda a
    cada execução, e o login com Google nunca funcionaria nele. O plano cria uma chave fixa
    para o `stg`, guardada nos segredos do Environment `staging`, com volta para a de debug
    quando o segredo não existe.
  - Sem os serviços do Google no aparelho, o pacote falha. O serviço traduz essa falha em
    `ConflictFailure(provider_unavailable)`, e a tela sugere o código (FR-015). Fechar a
    janela vira o resultado `cancelled`, sem erro.
  - Na prévia web, o botão do Google não aparece (Assumptions).
  - O identificador do cliente web (não é segredo) entra no `config/<flavor>.json`
    (`GOOGLE_WEB_CLIENT_ID`) e nas variáveis do Environment `staging`. O do iPhone
    (`GOOGLE_IOS_CLIENT_ID`) entra com a fase Apple, junto com o esquema de URL invertido no
    `Info.plist`.
  - Nonce: o pacote aceita um nonce na inicialização. O app passa um, e "Skip nonce check"
    fica desligado no Supabase. Só se o iPhone não devolver o nonce no token, a fase Apple
    decide ligar a opção.
- **Rationale**: FR-015 e FR-016. O nome do Google chega em `full_name` nos dados do usuário,
  e o trigger da spec 001 já o copia para o perfil.
- **Alternatives considered**: login do Google pelo navegador (`signInWithOAuth`): precisa
  de link de volta ao app, abre fora do app e é mais lento.
- **Conferir na implementação**: a versão mínima do Android que o pacote pede e se o
  `accessToken` precisa ir junto no Supabase.

## R14. Apple: fase própria (P3)

- **Decision**:
  - Pacote `sign_in_with_apple`. O app gera um nonce, manda o SHA-256 dele à Apple e o
    original ao `signInWithIdToken(provider: apple)`.
  - A Apple só manda o nome na primeira autorização e não o coloca no token. O app guarda
    nome e sobrenome **só na memória** e os entrega ao cadastro (FR-016 e caso de borda).
    Nada vai para os dados do usuário no Auth.
  - Depois da entrada, chama `apple-link` (R8).
  - O botão aparece só no iPhone (já é assim na spec 002).
  - No Supabase, o provedor Apple recebe só os identificadores dos apps (bundle IDs por
    flavor). O segredo de 6 meses do provedor só existe para o login pelo navegador, que a
    Horélia não usa.
  - A fase espera a conta do Apple Developer Program (decisão das lojas, 23/11/2026) e um
    jeito de compilar para o iPhone. Até lá, o iPhone (se rodar) mostra Google e código.
- **Rationale**: sem a conta da Apple não há como ligar o "Sign in with Apple" nem testar.
  O resto da spec funciona sem ela no Android.
- **Também na fase Apple**: o e-mail escondido da Apple só recebe mensagens de remetentes
  registrados no serviço de retransmissão da Apple. Sem isso, quem usa "Ocultar meu e-mail"
  não recebe o código da exclusão.

## R15. Sessão no aparelho: guardar, restaurar, vencer e terminar

- **Decision**:
  - **Guardar**: a sessão e o verificador do PKCE no armazenamento seguro, como no
    ADR-0019. O `detectSessionInUri` passa a falso: nenhum fluxo desta spec usa link.
  - **Restaurar**: na abertura, o Supabase recupera a sessão do armazenamento.
    - Com sessão e a marca local "cadastro completo" daquela conta: Início com conta, mesmo
      sem internet (FR-022). O token vencido renova quando a rede voltar; erro de rede
      nunca encerra a sessão (FR-023).
    - Com sessão e sem a marca: o app lê o perfil. Completo, grava a marca e vai ao Início;
      incompleto, vai ao cadastro (FR-019).
  - **Terminar**: o Supabase avisa `signedOut` também quando o servidor recusa a renovação
    (conta excluída, sessão revogada, token de renovação reusado ou vencido) e quando o
    banco responde `account_deleted` (R9). Se a saída não foi pedida pela cliente, o
    repositório:
    - limpa os dados da conta no aparelho;
    - marca o aparelho como convidada;
    - emite um aviso único, que a casca do app mostra uma vez ("A sua sessão terminou.
      Entre de novo para continuar.") (FR-024).
  - Causas que encerram a sessão (CHK015), e nenhuma outra:
    1. conta excluída neste ou em outro aparelho, ou pelo pedido fora do app;
    2. sessão revogada pelo dono no painel;
    3. token de renovação vencido, reusado ou inexistente;
    4. conta bloqueada (não usado hoje).
  - **Reinstalação no iPhone**: o Keychain sobrevive à desinstalação. Uma marca de
    "primeira abertura" no `shared_preferences`, que some com o app, faz o app limpar o
    armazenamento seguro na primeira abertura depois de instalar. Assim a reinstalação
    volta às boas-vindas, como no Android (CHK032).
  - **Dois aparelhos**: cada um tem a sua sessão; sair é `signOut(scope: local)`, que não
    toca no outro (FR-026).
- **Rationale**: FR-022 a FR-026 com o pacote que o projeto já usa.
- **Alternatives considered**: perguntar o perfil ao servidor a cada abertura (falha sem
  internet); guardar o cadastro inteiro no aparelho (dado pessoal fora do armazenamento
  seguro sem necessidade).

## R16. O que o aparelho guarda (CHK014)

- **Decision**:

  | Dado | Onde | Sair apaga | Excluir apaga | Sessão terminada pelo servidor apaga |
  |---|---|---|---|---|
  | Sessão (tokens) e verificador do PKCE | armazenamento seguro | sim | sim | sim |
  | Marca "cadastro completo", com o id da conta | armazenamento seguro | sim | sim | sim |
  | Escolha "convidada" | `shared_preferences` | sim (volta a nenhuma) | sim | não (vira convidada) |
  | Método do último acesso ("Último acesso") | `shared_preferences` | não (FR-027) | sim (primeira abertura) | não |
  | Marca de primeira abertura | `shared_preferences` | não | não | não |
  | Nome da Apple antes do cadastro | só memória | sim | sim | sim |
  | Identidade no PostHog | SDK do PostHog | `reset` | `reset` | `reset` |
  | Cópias em memória (repositórios, painel de demonstração) | memória | sim | sim | sim |

- **Rationale**: o método do último acesso não é dado pessoal ("só diz o método", US-018),
  e a primeira abertura depois de excluir volta como nova (US-019, cenário 4).

## R17. Demonstração: o que sai e o que fica (Q1)

- **Decision**:
  - Os repositórios de conta passam a ser os reais em todos os builds: `AuthRepository`,
    `ProfileRepository` e `AccountRepository`. Saem `DemoAuthRepository`,
    `DemoProfileRepository` e `DemoAccountRepository`, e o valor
    `AccountDeletion.simulated`.
  - Os outros repositórios de demonstração (Início, Descobrir, perfil do lugar, agendar,
    agendamentos, favoritos, notificações) olham `DemoController.session`. Eles não mudam:
    uma ponte (`app/demo/demo_session_bridge.dart`) copia a sessão real para essa variável
    e o perfil real (nome e celular) para a memória de demonstração. Assim:
    - o Início saúda pelo nome de verdade;
    - "conta sem cadastro completo" conta como convidada nos dados de demonstração
      (FR-019).
  - O painel perde a troca "convidada ou com conta" e mantém os cenários. "Recomeçar"
    limpa só os dados de demonstração, não a sessão.
  - A spec 002 ganha uma nota de que conta e entrada saíram da demonstração (pedido ao
    orquestrador; arquivo de outra spec).
- **Rationale**: decisão do dono (Q1 e `decisions.md`, "Login de demonstração"). A ponte
  evita mexer em sete repositórios que as specs 004 e 005 vão trocar.
- **Alternatives considered**: passar o `AuthRepository` para cada repositório de
  demonstração (sete mudanças descartáveis); manter os dois modos (cerca de 1 dia e
  testes em dobro, recusado na Q1).

## R18. Erros: o que o app recebe e o que a tela diz

- **Decision**: a tradução continua no `guardSupabase` (ADR-0019). O detalhe completo de
  cada caso está em [contracts/app.md](contracts/app.md#falhas-e-o-que-a-tela-mostra).
  - **Mesmo código, mensagens diferentes**: limite de envio e limite de tentativas chegam
    como `ConflictFailure(rate_limited)`. Quem decide a mensagem é o ViewModel da ação:
    - ao pedir o código: "não deu para enviar agora", com a sugestão do Google ou da Apple
      (FR-014);
    - ao conferir: "Muitas tentativas" (FR-013).
  - **E-mail que não saiu**: falha do Resend ou o limite diário chegam como
    `ServerFailure`. Ao pedir código, vira a mesma mensagem de "não enviou". Nunca aparece
    "código enviado" sem a resposta de sucesso do Auth.
  - **Códigos novos em `ConflictCodes`** (`horelia_core`): `account_deleted`,
    `reauthentication_required`, `sole_owner`, `provider_unavailable`.
  - **Erros do Auth que entram no `horelia_data`**:
    - `email_address_not_authorized` (envio recusado antes do domínio) e
      `email_provider_disabled` viram `ServerFailure` com o código;
    - `otp_disabled` (pedir código de exclusão para um e-mail sem conta) vira
      `UnauthenticatedFailure`.
- **Rationale**: o ADR-0019 já separa "regra recusada" de "falha nossa"; a diferença entre
  as duas mensagens de limite é de contexto, não de erro.

## R19. Privacidade em logs, Sentry e PostHog

- **Decision**:
  - **Sentry**:
    - não recebe usuário nenhum, nem o id;
    - um `beforeSend` e um `beforeBreadcrumb` apagam e-mail, telefone, sequência de 6
      dígitos e qualquer coisa com forma de token (JWT, `sb_…`) de mensagens, exceções e
      endereços;
    - erros de `AuthException` vão só com o tipo e o código, porque a mensagem do Auth
      pode trazer o e-mail ("Email address … is invalid");
    - no painel do Sentry, a opção de não guardar IP fica ligada (lista do dono).
  - **PostHog**:
    - `identify(id da conta)` depois de entrar e `reset()` ao sair, ao excluir e quando a
      sessão termina, com `identifiedOnly`, como já está;
    - a opção de descartar o IP do cliente fica ligada no projeto (lista do dono);
    - os eventos do funil estão em
      [contracts/app.md](contracts/app.md#eventos-de-uso-fr-041), sem dado pessoal.
  - **Logs**: o app e as functions registram só o tipo da falha e o id do registro de
    exclusão, nunca nome, e-mail, celular, código, token, `sub` do Google ou da Apple, nem
    IP (CHK033).
  - **SC-006**: testes unitários do filtro do Sentry com cada tipo de dado; teste de
    ViewModel com um `Analytics` falso que guarda os eventos e confere as propriedades;
    `deno test` com o console espionado nas functions; e o roteiro do dono no
    [quickstart.md](quickstart.md#6-roteiro-do-dono-nos-aparelhos), que busca o e-mail de
    teste nos painéis do Sentry, do PostHog e nos logs das functions.
- **Rationale**: FR-040, ADR-0023.

## R20. Termos e Política: versão no banco e link no app

- **Decision**:
  - `private.legal_document_versions` guarda as versões publicadas (tipo, versão, data).
    Cada nova versão entra por migration.
  - `public.accept_legal_terms()` grava no perfil a versão vigente de cada documento e a
    hora do aceite. O app chama a função depois de cada entrada pelo Entrar, onde está o
    texto "ao continuar, você aceita…" (FR-007).
  - Recomendação da P7: não há fluxo de novo aceite para quem já está com a sessão
    guardada. A versão nova é gravada na próxima vez que ela passar pelo Entrar, e um aviso
    de "termos atualizados" entra com a primeira mudança de verdade.
  - Os nomes "Termos de Uso" e "Política de Privacidade" viram links com `url_launcher`, no
    navegador dentro do app. O `decisions.md` pede essa dependência por ADR.
  - Os endereços entram no `config/<flavor>.json` (`TERMS_URL`, `PRIVACY_URL`). Vazios,
    abrem a tela "Em breve" de hoje.
- **Rationale**: o servidor decide o que é vigente; o app não precisa de versão nova para
  trocar o texto do site.
- **Alternatives considered**: versão como constante no app (mudar os termos exigiria nova
  versão do app); WebView embutida (dependência maior, sem ganho).

## R21. Pedido de cópia dos dados (Q3c)

- **Decision**:
  - `public.request_data_copy()` grava em `private.data_copy_requests` e devolve a data do
    pedido. Um pedido aberto por conta: tocar de novo devolve o mesmo pedido, sem duplicar
    (CHK008).
  - A tela mostra o aviso padrão: "Pedido recebido. A cópia chega no e-mail da sua conta em
    até 15 dias."
  - Para o dono responder à mão, entra a função `private.account_data_export(profile_id)`,
    sem acesso pela API. Ela devolve, num JSON, o que a Horélia guarda da conta (perfil,
    e-mail e formas de entrar, vínculos, papéis, aceite dos termos, pedidos). O dono roda no
    SQL Editor e manda por e-mail. Cada spec seguinte acrescenta os dados dela ali, como no
    resumo da exclusão (FR-034).
  - Recomendação da P5: sem aviso automático ao dono no beta. Uma consulta salva no painel
    mostra os pedidos abertos, e o dono confere toda semana.
  - Na exclusão, o pedido aberto vira cancelado: não há mais para onde enviar.
- **Rationale**: a resposta da Q3c (registrar e responder à mão), com o mínimo para o dono
  não errar o conteúdo.

## R22. Testes de ponta a ponta com o Patrol

- **Decision**:
  - O Patrol roda o app `dev` num emulador Android, contra a pilha local do Supabase.
  - O código é lido do servidor de e-mail de teste da pilha local (Mailpit, seção
    `[local_smtp]`, porta 54324), pela API HTTP dele, buscando pelo destinatário.
  - Nenhum e-mail de verdade sai nos testes. Os e-mails de teste são `@example.test`,
    como na spec 001.
  - Os cenários estão no [quickstart.md](quickstart.md#4-ponta-a-ponta-patrol). Google e
    Apple não entram no E2E: precisam de contas reais. Ficam no roteiro manual dos
    aparelhos.
  - O CI ganha `e2e.yml`, que sobe só os serviços necessários da pilha local (banco, Auth,
    API, Mailpit), cabendo na máquina de 7 GB do repositório privado, e um emulador com
    KVM.
  - Recomendação da P8: roda sob demanda e antes de cada release, não toda noite. São
    cerca de 25 minutos por vez; toda noite seriam cerca de 750 dos 2.000 minutos do mês.
- **Rationale**: o `WORKFLOW.md` (4.1) pede E2E de login por código; o `CLAUDE.md` escolhe o
  Patrol, que também mexe nas janelas do sistema (permissões, modo avião).
- **Alternatives considered**: só `integration_test` (não toca nas janelas do sistema);
  E2E contra o projeto da nuvem (o código iria para um e-mail de verdade e gastaria o
  limite do Resend).

## R23. Links e esquemas de URL

- **Decision**: esta spec não usa link de entrada nem endereço de volta ao app:
  - o código vai no e-mail sem link;
  - Google e Apple usam a janela nativa.
  - Por isso não há "Redirect URLs" a cadastrar no Supabase, e o `detectSessionInUri` fica
    desligado (R15).
  - O único esquema de URL é o que o Google exige no iPhone (o identificador invertido do
    cliente iOS), na fase Apple.
  - A "Site URL" do Auth fica com o endereço do domínio quando ele existir. Ela só aparece
    em modelos de e-mail, e o nosso não usa.
- **Rationale**: menos superfície de ataque e nada para configurar antes do domínio.

## R24. Sentry nas Edge Functions

- **Decision**: fica para a spec de notificações, a primeira com várias functions. Aqui, a
  falha de cada passo externo é gravada na própria linha da exclusão (`last_error_code`,
  tentativas) e aparece nos logs da function, sem dado pessoal.
- **Rationale**: o `CLAUDE.md` prevê Sentry nas functions, mas isso pede um pacote novo
  (ADR) para duas functions pequenas, e o FR-029 pede só "com registro". **Desvio do
  `CLAUDE.md`, seção 3**: o orquestrador confirma com o dono ou pede para incluir.

## R25. Nome: o limite é 120 caracteres

- **Decision**: `PersonName.maxLength` (`horelia_core`) sobe de 100 para 120, como o FR-018 e
  o banco da spec 001. As outras regras do nome continuam só no app:
  - pelo menos duas palavras;
  - só letras, acentos, apóstrofo, hífen e ponto.
- O banco mantém a regra da spec 001: de 2 a 120 caracteres. Quem pular o app pela API só
  consegue gravar um nome fora do padrão no próprio perfil.
- **Rationale**: o validador do app estava diferente da spec e do banco.

## Dependências novas (cada uma com ADR)

| Dependência | Onde | Para quê | Alternativa descartada | ADR |
|---|---|---|---|---|
| `google_sign_in` | `apps/cliente` | janela nativa do Google (R13) | login pelo navegador | ADR-0026 (já citada no ADR-0011) |
| `sign_in_with_apple` | `apps/cliente` (fase Apple) | janela nativa da Apple (R14) | login pelo navegador, com segredo que vence | ADR-0026 (já citada no ADR-0011) |
| `crypto` (dart-lang) | `apps/cliente` | SHA-256 do nonce do Google e da Apple | `cryptography` (maior); canal nativo | ADR-0026 |
| `shared_preferences` | `apps/cliente` | marca de primeira abertura, convidada e último acesso (R15, R16) | só o armazenamento seguro (no iPhone sobrevive à desinstalação) | ADR-0026 |
| `url_launcher` | `apps/cliente` | Termos e Política no navegador do app (R20) | `webview_flutter` | ADR-0026 (pedido no `decisions.md`) |
| `patrol` e `patrol_cli` | `apps/cliente` (dev) e CI | E2E com janelas do sistema (R22) | só `integration_test` | ADR-0026 |
| `npm:zod` | `supabase/functions` | validar a entrada das functions (`CLAUDE.md`, seção 7) | validação à mão | ADR-0027 (primeira function) |
| `jsr:@supabase/supabase-js` | `supabase/functions` | chamar as funções do banco com a `service_role` | `fetch` direto no PostgREST | ADR-0027 |
| extensão `pg_net` | banco | `pg_cron` chamar a function (R7) | workflow agendado no GitHub | ADR-0027 |
| Vault (`supabase_vault`, já vem no Supabase) | banco | guardar endereço e segredo que o `pg_cron` usa | segredo numa tabela comum | ADR-0027 |
| Ação de instalar o Deno, fixada pelo hash | CI | `deno fmt`, `lint` e `test` das functions | imagem própria | ADR-0027 (segue o ADR-0022) |
| Ação de emulador Android, fixada pelo hash | CI (`e2e.yml`) | rodar o Patrol | emulador à mão no script | ADR-0026 |

Assinatura do segredo da Apple (ES256) e cifra do token (AES-GCM) usam a Web Crypto do
Deno, sem pacote. Versões: a estável do dia da implementação, fixada no `pubspec.lock` e no
`deno.json`, e escrita no ADR. O número dos ADRs (0026 e 0027) é confirmado pelo
orquestrador, porque o 0025 está na branch da spec 001.

## Rascunho do ADR-0026: pacotes do app para a conta e os testes de ponta a ponta

> **Status**: proposto (plano da spec 003) · **Data**: 23/11/2026
>
> **Contexto.** A spec 003 troca a entrada de demonstração pela de verdade: Google e Apple
> com a janela do aparelho, código por e-mail, sessão que sobrevive ao app fechado, links
> para os Termos e a Política, e testes de ponta a ponta da entrada. O ADR-0011 já previa
> `google_sign_in` e `sign_in_with_apple`, sem versão nem configuração. O `decisions.md`
> pede ADR para abrir páginas do site dentro do app.
>
> **Decisão.**
> - `google_sign_in` (estável do dia): janela nativa; `serverClientId` = cliente web do
>   Google Cloud; um cliente Android por flavor e por chave de assinatura; nonce ligado.
> - `sign_in_with_apple` (estável do dia), só no iPhone, com nonce (SHA-256) e o código de
>   autorização enviado à Edge Function `apple-link`.
> - `crypto` (dart-lang): o SHA-256 do nonce.
> - `shared_preferences`: marcas do aparelho que não são segredo nem identificam ninguém
>   (primeira abertura, convidada, método do último acesso). Na primeira abertura depois de
>   instalar, o app limpa o armazenamento seguro, porque o Keychain do iPhone sobrevive à
>   desinstalação.
> - `url_launcher`: Termos, Política e, depois, Ajuda no navegador dentro do app.
> - `patrol` e `patrol_cli` (desenvolvimento): E2E no emulador Android contra a pilha
>   local; o código vem do servidor de e-mail de teste. Workflow `e2e.yml` sob demanda,
>   com a ação de emulador fixada pelo hash.
>
> **Alternativas.** Login do Google e da Apple pelo navegador (link de volta ao app, mais
> lento, segredo da Apple que vence a cada 6 meses); só o armazenamento seguro para as
> marcas (reinstalar no iPhone traria a sessão de volta); WebView embutida;
> `integration_test` sem Patrol (não toca nas janelas do sistema).
>
> **Consequências.**
> - O APK `stg` passa a ser assinado com uma chave fixa guardada no Environment `staging`,
>   para o login com Google funcionar nele.
> - Cada flavor precisa do seu cliente OAuth Android no Google Cloud.
> - A fase Apple só começa com a conta do Apple Developer Program.
> - Os testes de ponta a ponta não rodam na máquina do dono: rodam no CI.

## Rascunho do ADR-0027: exclusão de conta por anonimização e limpeza fora do banco

> **Status**: proposto (plano da spec 003) · **Data**: 23/11/2026
>
> **Contexto.**
> - As lojas exigem excluir a conta dentro do app, e a spec 003 pede que a exclusão seja
>   imediata e de uma vez só.
> - A spec 001 liga o perfil ao Auth com apagamento em cascata, e as tabelas de equipe
>   barram apagar o perfil (F10).
> - O PostHog e a Apple precisam ser avisados por HTTP, com chaves secretas, e o pedido
>   precisa ser repetido até dar certo.
>
> **Decisão.**
> - **No banco:**
>   - o FK `profiles.id → auth.users` sai, e um trigger `before delete on auth.users`
>     chama `private.erase_account`: anonimiza o perfil, desativa vínculos, retira papéis,
>     apaga o e-mail dos convites, guarda os registros de acesso por 6 meses e grava a
>     exclusão;
>   - qualquer caminho (app, painel, API de administração) segue a mesma regra;
>   - o app chama `delete_my_account()`, que exige um código por e-mail de até 10 minutos
>     (`amr` do token) e apaga a linha de `auth.users`.
> - **Na API**: `public.guard_request()` como pré-requisição do PostgREST recusa toda
>   chamada de uma conta excluída (`account_deleted`).
> - **Fora do banco:**
>   - `pg_cron` a cada 10 minutos chama a Edge Function `account-cleanup` por `pg_net`,
>     com o endereço e o segredo no Vault;
>   - a function apaga a pessoa no PostHog e revoga o token da Apple, com espera crescente
>     e registro de cada tentativa;
>   - o token da Apple fica cifrado (AES-GCM, chave nos segredos das functions).
> - **Functions:**
>   - Deno com `zod` e `supabase-js`, versões fixadas no `deno.json`;
>   - `deno fmt`, `deno lint` e `deno test` no CI quando `supabase/functions/` muda;
>   - publicadas pelo `main.yml` com as credenciais do Environment `staging`;
>   - nenhuma registra dado pessoal.
>
> **Alternativas.**
> - Exclusão suave do Auth pela API de administração (Edge Function no caminho crítico,
>   sem transação única).
> - Limpar as colunas de `auth.users` (internas do Auth).
> - Conferir a conta em cada função em vez da pré-requisição (cada spec precisa lembrar).
> - Workflow agendado no GitHub para repetir (minutos do CI).
> - Pedir a janela da Apple de novo na exclusão (só no iPhone, sem repetição).
>
> **Consequências.**
> - O perfil de uma conta excluída continua existindo, sem dado pessoal.
> - Toda spec que cria dado ligado ao perfil diz o que a exclusão faz com ele e acrescenta
>   isso a `private.erase_account`, ao resumo e à cópia dos dados.
> - Storage e Realtime não passam pela pré-requisição.
> - O dono cadastra dois segredos no Vault e os segredos das functions.
> - Dois pontos dependem do projeto da nuvem aceitar (apagar em `auth.users` e
>   `alter role authenticator`), cada um com plano B no plano da spec 003.
