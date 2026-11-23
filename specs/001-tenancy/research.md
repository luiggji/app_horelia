# Research: Tenancy

Decisões técnicas do plano da spec 001. Nenhum ponto técnico ficou em aberto. As
decisões de produto que a spec não fecha estão numeradas (Q1 a Q9) no
[plan.md](plan.md); o dono aprovou a recomendação de cada uma em 23/11/2026. A Q2 mudou
o R5; a Q1 virou o ADR-0025.

O que não pôde ser conferido nesta etapa: nada foi executado. O plano foi escrito sem
Docker, só com leitura. Os pontos marcados "conferir na primeira tarefa" precisam ser
provados no banco local antes do resto.

## R1. Funções internas num schema `private`, fora da API

- **Decision**: as tabelas e as funções que o app chama ficam em `public`. Tudo o que é
  interno (helpers das políticas, funções de trigger, validadores, gravação do histórico,
  o comando do primeiro admin) fica num schema `private`, que não está na lista de
  schemas expostos pela API. `authenticated` recebe `USAGE` no schema e `EXECUTE` só nos
  helpers que as políticas chamam. `anon` não recebe nada: a única política de visitante
  não usa helper.
- **Rationale**: uma função em `public` com `EXECUTE` para `authenticated` vira um
  endpoint (`/rpc/nome`). Os helpers das políticas precisam desse `EXECUTE`, porque a
  política roda com o papel de quem consulta. No `private` eles continuam chamáveis pelas
  políticas e somem da API, dos tipos gerados e da superfície de ataque. É a
  recomendação do Supabase para funções `SECURITY DEFINER`.
- **Alternatives considered**: `public.has_role`, como está no ADR-0005 e na
  arquitetura (funciona, mas expõe cada helper como RPC e mistura contrato com
  encanamento); schema por domínio (`tenancy`): mais nomes para manter, sem ganho.
- **Consequência**: o ADR-0005 muda de `public.has_role` para `private.has_role` na
  implementação. As guardas de `000_foundation` e o lint do CI passam a olhar também o
  `private`. O painel do projeto na nuvem precisa continuar sem `private` nos "Exposed
  schemas" (conferência manual no quickstart).

## R2. Padrão de RLS e GRANT

- **Decision**:
  - toda tabela: `enable row level security` na migration que a cria, com as políticas e
    os `grant` logo abaixo;
  - cada política declara o papel (`to anon, authenticated` ou `to authenticated`), para
    que regra de equipe nunca seja avaliada para visitante;
  - políticas usam `(select auth.uid())` e helpers dentro de subconsulta, para o Postgres
    calcular uma vez por consulta;
  - `GRANT` mínimo: `select` onde há leitura direta; `update` só nas colunas editáveis
    (grant por coluna); nenhum `insert` nem `delete` direto em nenhuma tabela desta spec;
  - nenhuma tabela recebe `GRANT` para `service_role` agora.
- **Rationale**: é a regra 2 da seção 7 do `CLAUDE.md` e o ADR-0021. Sem `insert` e
  `delete` diretos, criar e remover só existe pelos caminhos testados. O grant por
  coluna impede, por construção, que alguém mude `status`, `organization_id` ou `id`
  por edição direta.
- **Alternatives considered**: políticas `for all` (uma só regra para ler e escrever:
  mais curtas, mas deixam passar escrita onde só a leitura era a intenção); dar tudo a
  `service_role` por padrão (nenhuma function usa; fica para quem precisar).

## R3. Como o banco sabe o que cada pessoa pode

- **Decision**: três helpers, todos `stable`, `security definer`, `set search_path = ''`:
  - `private.has_role(p_establishment_id uuid, p_roles public.membership_role[])`:
    verdadeiro se quem chama tem vínculo **ativo** naquele salão com um dos papéis;
  - `private.establishment_ids_for(p_roles public.membership_role[])`: o conjunto dos
    salões em que quem chama tem um dos papéis. As políticas usam esta forma
    (`establishment_id in (select private.establishment_ids_for('{owner}'))`);
  - `private.has_support_access(p_establishment_id uuid)`: papel de suporte ativo e um
    acesso aberto e dentro do prazo. Mais `private.is_platform_admin()` e
    `private.is_platform_support()`.
- **Rationale**:
  - o papel é sempre avaliado **por estabelecimento**. Ser dona do Salão A não dá nada no
    Salão B (US-002, SC-005);
  - o papel não vai dentro do token de login. Ele é lido da tabela a cada consulta, então
    desativar um vínculo vale na consulta seguinte (FR-018), sem esperar o token vencer;
  - a forma em conjunto é resolvida uma vez por consulta, em vez de uma vez por linha.
    Não faz diferença com 25 salões; é o padrão que as tabelas de agenda vão herdar.
- **Alternatives considered**:
  - papéis dentro do token (claims): mais rápido, mas a mudança só vale quando o token
    renova (até 1 hora), o que quebra o FR-018;
  - "salão ativo" no servidor (cabeçalho ou claim que diz em qual salão a pessoa está
    agindo): não acrescenta segurança, porque a pessoa de fato pode ler os dois salões em
    que trabalha; acrescenta estado para sincronizar entre app e banco. Em vez disso,
    toda RPC recebe o id do estabelecimento e toda consulta filtra por ele. O teste da
    pessoa com dois vínculos prova que, com o filtro, só vem o salão pedido, e que o
    papel de um não vale no outro.

## R4. Papéis e tipos enumerados

- **Decision**: tipos `enum` do Postgres:
  - `membership_role`: `owner`, `manager`, `professional`;
  - `membership_status`: `active`, `inactive`;
  - `establishment_kind`: `salon`, `studio`, `clinic`, `solo`, `home_service`;
  - `establishment_status`: `draft`, `pending_review`, `approved`, `suspended`, `closed`;
  - `invitation_status`: `pending`, `awaiting_confirmation`, `accepted`, `declined`,
    `cancelled`, `expired`;
  - `platform_role`: `admin`, `support`.
- **Rationale**: a spec fechou "gerência e recepção" como um papel só (clarificação de
  17/11/2026), então `manager` cobre os dois e não existe `receptionist`. Enum dá erro
  na hora para valor errado e aparece como tipo nos clientes.
- **Alternatives considered**: `text` com `check` (mais fácil de remover valor, mas sem
  tipo); tabela de papéis (permissões configuráveis ficam para depois do MVP, PER-08).
- **Consequência**: a arquitetura (seção 5) ainda lista quatro papéis e uma coluna
  "Recepção" na matriz. Ajuste na implementação.

## R5. Dado público e dado privado

- **Decision** (revista com a resposta da Q2, 23/11/2026):
  - `establishments` guarda o que a equipe do salão vê. CPF ou CNPJ, e-mail e telefone
    de contato com a Horélia ficam em `establishments_private` (1 para 1), que gerência
    e recepção e profissional não leem (Q5);
  - motivo de devolução e de suspensão não ficam em `establishments`: ficam no
    histórico, que só a dona e o admin leem;
  - visitante e cliente **não leem a tabela**. Leem por duas funções
    `security definer`, `stable`, com `EXECUTE` para `anon` e `authenticated`:
    `list_public_establishments()` (aprovados e listados, FR-010) e
    `get_public_establishment(p_slug)` (aprovado, listado ou não, FR-011);
  - as duas devolvem a mesma forma, só com as colunas públicas. No `home_service` (Q2),
    CEP, rua, número e complemento vêm nulos e `latitude` e `longitude` vêm arredondados
    a duas casas (cerca de 1 km). O arredondamento é fixo: repetir a consulta não
    aproxima do ponto exato;
  - `location` (para as consultas de distância) é gerada a partir desse ponto público,
    então nenhuma busca futura mede a distância até a casa da profissional;
  - dois testes listam as colunas da tabela e as da leitura pública e falham se surgir
    uma coluna sem classificação.
- **Rationale**: a política de linha não esconde colunas. Com uma política pública na
  tabela, a rua e o ponto exato do atendimento em domicílio sairiam para qualquer
  visitante. A política também não sabe se a consulta veio de uma listagem ou de um
  link: se fosse só "aprovado", qualquer pessoa listaria os não listados. A função
  resolve os dois casos num lugar só, e a API continua aceitando filtro e ordenação no
  resultado. A busca do Descobrir também será uma função (distância e texto), então
  nenhuma tela futura precisa da leitura direta.
- **Alternatives considered**:
  - política pública direta na tabela, como no plano antes da Q2 (expõe a casa da
    profissional);
  - levar rua, número, CEP e ponto exato do `home_service` para `establishments_private`
    (o endereço mudaria de tabela conforme o tipo, com cópia ao trocar o tipo e duas
    regras de "endereço completo");
  - view pública com as colunas liberadas (view que ignora a RLS é apontada como erro
    pelo Security Advisor do Supabase; view com `security_invoker` não resolve o caso do
    não listado nem esconde colunas por linha);
  - grant de `select` por coluna (vale por papel, não por linha, então a dona também
    perderia as colunas);
  - deslocamento aleatório do ponto (consultas repetidas permitem tirar a média e chegar
    perto do ponto exato).

## R6. O que é função e o que é edição direta

- **Decision**:
  - **só por RPC** (`security definer`, valida quem chama, `grant execute` para
    `authenticated`): criar estabelecimento, toda mudança de situação, convites,
    vínculos, papéis da plataforma, acesso do suporte;
  - **edição direta** com RLS e grant por coluna: a pessoa edita nome e celular do
    próprio perfil; a dona edita os dados comuns do salão (nome, tipo, endereço,
    localização, WhatsApp, fuso, aparecer na busca, endereço na web, cor, frase, logo e
    capa) e os dados privados (documento e contatos);
  - validação da edição direta por trigger `before insert or update`, que recusa com um
    código (`RAISE EXCEPTION 'slug_reserved'`). As mesmas funções sustentam `check`
    constraints como segunda barreira;
  - defesa em profundidade nas regras que não podem falhar: um trigger em
    `establishments` recusa qualquer transição de situação fora da lista, e um trigger em
    `memberships` recusa deixar o salão sem dona ativa, mesmo que uma função futura erre;
  - salão encerrado é somente leitura: um trigger recusa escrita em `establishments`,
    `establishments_private`, `memberships` e `invitations` com `establishment_closed`.
- **Rationale**: a constitution (II) pede RPC para mudança de situação e de permissão.
  Trocar o telefone do salão não é regra crítica: uma RPC por campo seria só cerimônia
  (IX). O erro por trigger chega ao app como `ConflictFailure(código)` (ADR-0019); uma
  `check` constraint violada chegaria como erro de servidor sem código.
- **Alternatives considered**: tudo por RPC (mais superfície, sem ganho de segurança
  para campos simples); tudo por edição direta com políticas (não dá para garantir
  transição de situação nem efeito em várias tabelas numa política).
- **Códigos de recusa**: regra de negócio usa `P0001` com o código na mensagem; falta de
  permissão usa `42501` (o app recebe `PermissionFailure`); registro inexistente usa
  `P0002` (`NotFoundFailure`). Lista em [contracts/rpc.md](contracts/rpc.md).

## R7. Convites

- **Decision**:
  - **por e-mail**: `create_invitation` com `p_email`. Só aceita quem está logada com
    aquele e-mail, conferido dentro da função contra `auth.users` (e-mail confirmado),
    sem diferenciar maiúsculas. O vínculo nasce ativo;
  - **por link**: `create_invitation` sem e-mail devolve um token aleatório, **uma única
    vez**. O banco guarda só o SHA-256 do token. Quem abre o link chama
    `accept_invitation_link(p_token)`;
  - o token são dois `gen_random_uuid()` concatenados (244 bits aleatórios), com
    `sha256()` nativo do Postgres. Não precisa de extensão;
  - uso único por `update ... where status = 'pending' and expires_at > now()`: a
    primeira transação consome, a segunda altera zero linhas e recebe
    `invitation_not_pending`;
  - validade de 7 dias em `expires_at`. "Vencido" não é gravado: é calculado
    (`pending` com validade passada) e exposto na coluna calculada `effective_status`.
    A coluna `status` nunca guarda `expired`;
  - convite só com papel `manager` ou `professional`. Quem já tem vínculo com o salão
    (ativo ou desativado) não aceita outro: `already_member`.
- **Rationale**: guardar só o hash faz com que nem quem lê o banco consiga usar um
  convite. Calcular o vencimento dispensa tarefa agendada, e a recusa não depende de um
  job ter rodado. Uma exceção desfaz a transação, então "marcar como vencido e recusar"
  na mesma chamada não funciona; por isso o cálculo.
- **Alternatives considered**: `pg_cron` marcando convites vencidos (mais uma peça para
  operar); token em texto puro (vaza com qualquer leitura da tabela); link mágico do
  Supabase Auth (é login, não convite, e não carrega o papel).
- **Limite**: quem entra com "Ocultar meu e-mail" da Apple tem outro e-mail na conta.
  Para essa pessoa vale o convite por link.

## R8. Histórico

- **Decision**:
  - tabela `audit_log` com: quando, estabelecimento (nulo nas ações da plataforma), quem
    (`actor_id`), em que condição agiu (`actor_capacity`: `owner`, `manager`,
    `professional`, `platform_admin`, `platform_support`, `self`, `system`), ação
    (`establishment.status_changed`, `invitation.accepted`, ...), tabela e registro,
    antes, depois e motivo;
  - gravação por **trigger** em cada tabela, chamando uma única função
    `private.write_audit(...)`. Cada trigger diz quais colunas contam: só grava quando
    uma delas muda, e guarda só essas colunas no antes e depois;
  - o motivo e a condição chegam ao trigger por configuração da transação, que a RPC
    define (`set_config('horelia.audit_reason', ..., true)` e
    `horelia.actor_capacity`). Na edição direta, o trigger descobre a condição pelo
    vínculo;
  - imutável para os papéis da API: nenhum `grant` de escrita para `anon`,
    `authenticated` nem `service_role`, e triggers `before update`, `before delete` e
    `before truncate` que recusam também a escrita comum do `postgres` (o dono do banco
    pode desligá-los; ADR-0025);
  - máscara: `document_number` entra no histórico só com o tipo e os dois últimos
    caracteres;
  - leitura: a dona lê os registros do salão dela; o admin lê todos; ninguém mais
    (FR-024). O suporte não lê o histórico;
  - leitura dos dados privados pela equipe Horélia gera o registro
    `establishment_private.read` (Q1). Decisão registrada no ADR-0025.
- **Rationale**: o `CLAUDE.md` (seção 7, regra 9) pede auditoria por trigger: nenhum
  caminho de escrita escapa, nem um futuro. Guardar só as colunas que contam é o que
  permite o SC-003 ("exatamente um registro por ação"): editar o telefone do salão não
  gera registro de situação. A condição separa o que a mesma pessoa faz como admin do
  que faz como dona (caso de borda da spec).
- **Alternatives considered**: a RPC grava o histórico (uma função nova pode esquecer);
  trigger genérico com a linha inteira (grava ruído e dado pessoal sem necessidade);
  extensão `pgaudit` ou `supa_audit` (dependência nova e sem motivo nem máscara).
- **Leitura do SC-003**: "exatamente um registro" vale para cada ação da lista. Criar o
  estabelecimento gera um registro `establishment.created` e, como a dona ganha vínculo,
  um `membership.created`. São duas ações da lista, cada uma com o seu registro.

## R9. O perfil nasce com a conta

- **Decision**: trigger `after insert` em `auth.users` chama
  `private.handle_new_user()`, que cria a linha de `profiles` com o mesmo `id`. Se o
  login já trouxer o nome (Google e Apple), ele é copiado; o celular começa vazio. A
  tela de cadastro (spec de conta, EP-01) completa nome e celular por edição direta do
  próprio perfil.
- **Rationale**: no fluxo do ADR-0011 a conta é criada no momento do código ou do
  Google, antes da tela que pede nome e celular. Então "o perfil existe quando a conta
  nasce" (o que esta spec garante) e "com nome e celular informados no cadastro" são
  dois momentos. O trigger é mínimo de propósito: se ele falhar, ninguém cria conta.
- **Alternatives considered**: o app cria o perfil depois do login (um app antigo ou uma
  falha de rede deixa conta sem perfil, e todas as chaves estrangeiras quebram); nome e
  celular obrigatórios no banco (impediria a própria criação da conta).
- **Conferir na primeira tarefa**: criar trigger em `auth.users` por migration, no banco
  local e no CI.

## R10. Validações

- **Decision**:
  - **CPF e CNPJ**: funções imutáveis `private.is_valid_cpf` e `private.is_valid_cnpj`
    com a mesma regra do `horelia_core` (dígitos verificadores, repetidos recusados,
    CNPJ alfanumérico). O banco guarda sem pontuação e em maiúsculas. Os testes usam os
    mesmos exemplos dos testes Dart;
  - **endereço na web** (`slug`): minúsculas, números e hífen, de 3 a 60 caracteres,
    único, fora da lista de palavras reservadas (função, não tabela). Sugerido a partir
    do nome com `unaccent`; se já existe, ganha `-2`, `-3`... Na criação ainda não há
    cidade, então o desempate é o número;
  - **cor do salão**: formato `#RRGGBB` e contraste mínimo de 4,5:1 contra o fundo
    off-white (`#F8F5F2`), calculado pela fórmula da WCAG, a mesma de
    `HoreliaColors.contrastRatio`. O app escurece o tom antes de salvar (DS-02); o banco
    só aceita o que passa;
  - **fuso**: precisa existir em `pg_timezone_names`; padrão `America/Sao_Paulo`;
  - **localização**: o app lê e grava `latitude` e `longitude` como números; a coluna
    `location` (`geography`) é gerada a partir do ponto público (exato, ou arredondado
    no `home_service`, R5), para as consultas de distância;
  - **telefones**: E.164 do Brasil (`+55` e 10 ou 11 dígitos); o celular do perfil exige
    o 9. A conferência do DDD continua no app.
- **Rationale**: FR-025 pede a regra no banco: nenhum canal grava documento inválido.
  Números simples para a localização poupam o app de ler o formato binário do PostGIS.
  A DS-02 diz "contraste AA" sem número; 4,5:1 é o AA de texto comum, e a frase do salão
  na aba Sobre é texto comum na cor dele. O off-white é o fundo mais escuro em que a cor
  aparece, então é o caso mais exigente.
- **Alternatives considered**: validar só no app (outro canal burla); tabela de palavras
  reservadas (precisaria de RLS, GRANT e tela, para uma lista que muda raramente);
  gravar a cor escolhida e a cor escurecida (duas colunas para um valor que o salão já
  viu antes de salvar).
- **Conferir na migration 4**: coluna gerada com funções do PostGIS, que ficam no schema
  `extensions`. Se o Postgres recusar, `location` passa a ser preenchida por trigger; o
  contrato para o app (ler e gravar `latitude` e `longitude`) não muda.

## R11. Sem dependência nova

- **Decision**: nenhuma extensão, nenhum pacote, nenhuma Edge Function e nenhuma tarefa
  agendada nesta spec. O bucket de mídia e as regras de upload não entram: aqui ficam só
  as colunas `logo_path` e `cover_path`.
- **Rationale**: princípios VIII e IX. Upload só faz sentido com a tela que envia o
  arquivo (app Negócios); e-mail e push só fazem sentido com quem os dispara (Q6).
- **Alternatives considered**: criar o bucket agora (regra de acesso sem uso e sem como
  testar de ponta a ponta).

## R12. Entrega e nuvem

- **Decision**: desenvolver as 9 migrations numa worktree, validar tudo no banco local e
  só então levar para a `main`, de uma vez. O CI aplica na nuvem depois de o pgTAP
  passar (`main.yml`, job `migrations`, que depende do `checks`). O seed fica só no
  banco local.
- **Rationale**: todo push na `main` com migration aplica na nuvem, e migration aplicada
  não se edita. Levar a cadeia inteira de uma vez evita migrations de correção logo no
  nascimento. O projeto da nuvem ainda não tem dado real (ADR-0021), então o risco é
  baixo.
- **Alternatives considered**: um push por migration (cada ajuste descoberto na
  migration seguinte vira uma migration de correção); aplicar à mão pelo painel
  (proibido pela seção 7 do `CLAUDE.md`).
- **Se o job da nuvem falhar**: a migration que falhou não fica registrada. O arquivo é
  corrigido num commit novo; as anteriores, já aplicadas, não são tocadas.

## R13. Como os testes agem como cada pessoa

- **Decision**: um arquivo de preparação (`001_helpers.test.sql`) cria, num schema
  `tests` que só existe no banco local e no CI, funções como `tests.create_user(email)`,
  `tests.act_as(user_id)`, `tests.act_as_anon()` e `tests.act_as_postgres()`. Elas
  trocam o papel da sessão e as claims do token, como a API faz. O arquivo pode rodar
  várias vezes no mesmo banco sem erro. Cada arquivo de teste monta o próprio cenário
  dentro de `begin` e `rollback`, sem depender do seed.
- **Rationale**: testar a regra exige rodar a consulta com o papel `authenticated` ou
  `anon` e a identidade da pessoa, não como `postgres`. Um conjunto único de helpers
  evita cada arquivo repetir (e errar) essa troca.
- **Alternatives considered**: a extensão `supabase_test_helpers` (dependência nova, via
  dbdev); helpers numa migration (código de teste iria para a nuvem).
- **Conferir na primeira tarefa**: que o arquivo de preparação roda antes dos outros no
  `supabase test db` e que o schema `tests` fica visível para os arquivos seguintes. Se
  não ficar, cada arquivo inclui os helpers no começo.
- **Primeiro admin**: `private.bootstrap_platform_admin(p_email)` não tem `grant` para
  nenhum papel da API. O dono roda uma vez no SQL Editor do painel, depois de criar a
  própria conta pelo app. A função recusa se já existir um admin ativo e grava o
  registro no histórico como `system`.
