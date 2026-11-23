# Research: Catálogo, equipe e identidade do salão

Decisões técnicas do plano da spec 004. As decisões de produto são as respostas de Q1 a
Q12 da spec (aprovadas em 23/11/2026, com a recomendação de cada uma). O que nem a spec
nem os documentos fecham está numerado de P1 a P8 no [plan.md](plan.md#perguntas-para-o-dono).
Os nomes das tabelas e colunas que a spec 005 lê foram conferidos com o plano dela
(`specs/005-agenda-e-agendamento/contracts/entradas-da-004.md`) e seguem os que ele
assumiu ([contracts/spec-005.md](contracts/spec-005.md)).

O que não pôde ser conferido nesta etapa: nada foi executado (plano escrito só com
leitura, sem Docker). Os pontos "conferir na primeira tarefa" precisam ser provados no
banco local antes do resto.

## R1. Escrita só por funções, com o documento inteiro

- **Decision**:
  - nenhuma tabela nova recebe `insert`, `update` nem `delete` para `authenticated`. Toda
    escrita passa por uma função `security definer` ([contracts/rpc.md](contracts/rpc.md));
  - as funções de gravar recebem o item com os filhos (o serviço com as opções e os
    adicionais; a semana de horários) e gravam tudo ou nada;
  - item novo pode vir com o `id` gerado pelo cliente, e gravar de novo atualiza a mesma
    linha (sem duplicar no toque duplo);
  - as regras ficam em funções internas (`private.apply_*`), que as funções da dona e a
    importação chamam;
  - exceção: as colunas novas do perfil público em `establishments`, que a dona edita
    direto com grant por coluna e trigger de validação, como os dados comuns da spec 001.
- **Rationale**:
  - a guarda da spec 001 já proíbe `insert` e `delete` diretos para `authenticated` em
    qualquer tabela do `public`, e as regras do serviço ("pelo menos duas opções", "a
    jornada cabe no horário") valem para o conjunto, não para uma linha;
  - uma regra num lugar só, chamada pelos dois caminhos, é o que o FR-057 pede ("passa por
    todas as regras desta spec") e o que deixa a tela do Negócios, na Fase 4, só chamar o
    que existe (Q1).
- **Alternatives considered**: edição direta com triggers por linha e constraints adiadas
  (abriria uma exceção na guarda da spec 001 e espalharia regra de conjunto em triggers);
  uma função por campo (cerimônia, constitution IX); só a importação, sem as funções da
  dona (as histórias US-021 a US-023 pedem testes agindo como dona, gerência e
  profissional, e o Negócios precisaria de tudo de novo).
- **Custo aceito**: as funções da dona não têm tela nesta spec. Elas são o contrato que o
  Negócios vai chamar e o que os testes provam.

## R2. Mesmo salão por construção

- **Decision**: toda tabela filha tem `establishment_id` e aponta para o pai pela chave
  composta (`establishment_id`, `<pai>_id`), com `unique (establishment_id, id)` no pai.
  Serviço aponta para (`service_type_id`, `niche_id`) do tipo.
- **Rationale**: a constitution (I) e o `CLAUDE.md` (seção 7, regra 1) pedem
  `establishment_id` em toda tabela de negócio, e a chave composta impede, no banco, que
  um registro do A aponte para um do B, mesmo que uma função futura esqueça de conferir.
  Também garante que o nicho do serviço é o do tipo.
- **Alternatives considered**: `establishment_id` só no pai, com o filho herdando pela
  junção (as políticas viram subconsultas por linha e o teste de isolamento por tabela
  fica indireto); conferência só nas funções (uma função nova pode errar).

## R3. Quem lê o quê dentro do salão (CHK002, CHK003)

- **Decision**: a matriz de [contracts/policies.md](contracts/policies.md#tabela-por-tabela).
  Em resumo: dona, gerência e suporte com acesso leem tudo do salão; a profissional com
  login lê o catálogo e a equipe do salão, e só a própria jornada e as próprias ausências;
  plano, declarações e importações só a dona (e o admin).
- **Rationale**: PER-07 ("não vê agenda das colegas"); a gerência "vê e encaixa na agenda
  de todas" (spec 001) e lança ausências de qualquer uma (Q5c); o plano é dado comercial
  da dona.
- **Alternatives considered**: a profissional ver tudo do salão (expõe o motivo das
  ausências das colegas); a gerência sem jornadas (não encaixa na agenda).

## R4. Leitura pública por funções, com a visibilidade num lugar só

- **Decision**: oito funções novas, `stable`, `security definer`, para `anon` e
  `authenticated`, que devolvem `jsonb` com chaves fixas
  ([contracts/public-read.md](contracts/public-read.md)). A regra do que aparece para a
  cliente (FR-041, Q9) fica em helpers internos que todas usam. `list_public_establishments`
  (spec 001) passa a exigir serviço visível; `get_public_establishment` não muda.
  Um teste compara as chaves de cada resposta com a lista do contrato.
- **Rationale**: a política de linha não esconde colunas (spec 001, R5) e a visibilidade
  cruza seis tabelas. O `jsonb` traz o serviço com as opções, ou a profissional com o
  portfólio, numa chamada, o que ajuda no SC-005.
- **Alternatives considered**: políticas públicas nas tabelas (vazaria motivo de
  ausência, conta da profissional, jornada, notas de moderação; quebraria a guarda de
  `anon`); views (o Security Advisor do Supabase aponta view que ignora a RLS; view com
  `security_invoker` não resolve as colunas); funções que devolvem `table` (o serviço com
  as opções viraria várias chamadas ou várias linhas por serviço).

## R5. Busca por texto, relevância e cidade de referência

- **Decision**:
  - dobra (`private.search_fold`: minúsculas e `unaccent` com o dicionário fixo, numa
    função `immutable`, para entrar em índice);
  - três caminhos para cada palavra: começo de palavra, trigramas (`word_similarity` de
    pelo menos 0,5, palavras de cinco letras ou mais) e o dicionário `portuguese`
    (plural e variações);
  - índices GIN de trigramas nos nomes dobrados de serviços, tipos (nome e sinônimos) e
    salões;
  - relevância `0,6 × texto + 0,4 × proximidade` (fórmula em
    [public-read.md](contracts/public-read.md)), sem nenhum termo de plano;
  - cidade de referência numa tabela pequena (`cities`), com a cidade padrão do
    lançamento: o título mostra a cidade ativa mais perto da cliente, e sem localização a
    busca mede a partir do centro da padrão.
- **Rationale**:
  - o volume do beta (50 salões e 4.000 serviços por cidade no pior caso) cabe com folga
    no Postgres (arquitetura, seção 10; constitution IX);
  - "manicuri" contra "manicure" tem semelhança de trigramas alta, e o dicionário
    `portuguese` acha "escovas" em "escova";
  - a fórmula escrita deixa o teste dizer se a ordem está certa (CHK012), e os termos de
    disponibilidade e nota entram depois sem mudar a forma;
  - a tabela de cidades dá o nome da cidade da cliente sem pacote de geocodificação nem
    chave de API, e o admin acrescenta Jacarezinho sem migration (MER-01).
- **Alternatives considered**: Typesense ou outro motor (constitution IX, sem evidência);
  só `ILIKE` (não acha erro de digitação); geocodificação reversa no aparelho (pacote
  novo, não funciona na web, e o Android depende do Google Play); centro da cidade fixo no
  código (uma migration a cada cidade nova).

## R6. Distância e localização da cliente

- **Decision**:
  - distância com PostGIS até `establishments.location`, que a spec 001 já gera do ponto
    público (arredondado no `home_service`), mais um índice GIST;
  - a posição chega à função já arredondada a três casas pelo app (cerca de 110 m), e a
    função arredonda de novo. Não é gravada nem devolvida, e as chamadas são por `POST`;
  - no app, o pacote `geolocator` (ADR-0028) pede a permissão e lê a posição, com tempo
    máximo de 5 s; negada, desligada ou demorada, a busca usa a cidade padrão (Q10a).
- **Rationale**: FR-046 e SC-011 (nada da localização em log, Sentry ou PostHog); o
  arredondamento tira precisão que a lista não usa; a distância até o ponto público nunca
  revela a casa de quem atende em casa (spec 001, Q2).
- **Alternatives considered**: `location` (pacote) ou `permission_handler` com a leitura
  à parte (dois pacotes para o mesmo); mandar a posição em `GET` (iria no endereço,
  que entra nos logs da API).

## R7. Horários, feriados e "aberto agora"

- **Decision**:
  - faixas em hora local (`time`, `starts_at` e `ends_at`, com o fim até 24:00), por dia
    da semana ISO, sem passar da meia-noite; sobreposição barrada por exclusion constraint (`btree_gist`), conferida
    antes pela função;
  - "a jornada cabe no horário do salão" por um trigger de constraint adiado nas duas
    tabelas, para a importação e as funções gravarem as duas coisas juntas; as funções
    forçam a conferência antes de responder, para o erro sair com o código;
  - reduzir o horário do salão deixando jornadas de fora é recusado (pergunta P1);
  - feriados numa tabela da plataforma, carregada de 2026 a 2030 pela migration (com a
    data da Páscoa calculada para a Sexta-feira Santa), com a escolha de abrir de cada
    salão em outra tabela; o admin acrescenta e desliga;
  - "aberto agora" escrito duas vezes, no banco (filtro da busca, hora do servidor) e no
    app (topo e aba Sobre, com o `Clock`), com a mesma tabela de casos; a leitura do
    perfil traz os dias fechados dos próximos 14 dias;
  - a jornada da profissional nova é copiada do horário do salão por trigger.
- **Rationale**: são os nomes e o tipo que o plano da spec 005 assumiu; o Postgres aceita
  24:00 em `time`, então "não passa da meia-noite" vira uma `check`; as leituras públicas
  entregam minutos, que é o que o `DayHours` do app usa; o mesmo padrão de "regra no banco, cópia testada no app" do CPF da spec 001;
  14 dias cobrem o "abre às" da semana inteira e um feriado logo depois.
- **Alternatives considered**: minutos em inteiro (o app usa minutos, mas a spec 005 lê
  `time`, e o banco ganharia uma conversão em cada consulta dela);
  "aberto agora" pronto do servidor (fica velho com a tela aberta e o app não consegue
  dizer "abre às 13:00" mais tarde); feriados calculados sempre por função (o admin não
  acrescentaria um feriado novo de lei sem migration).

## R8. Ausências

- **Decision**: `timestamptz` em UTC, dia inteiro gravado de meia-noite a meia-noite
  locais pela função, motivo interno, exclusão lógica, e nenhuma ausência viva cruzando
  outra da mesma profissional (exclusion constraint).
- **Rationale**: a spec 005 transforma cada ausência em bloco da agenda, com a regra de
  não sobrepor (ADR-0006); duas ausências cruzadas virariam conflito lá. Recusar aqui é a
  leitura mais simples. O que acontece com agendamento marcado é da 005 (FR-029), pelo
  ponto de extensão de [contracts/spec-005.md](contracts/spec-005.md).
- **Alternatives considered**: guardar direto em `agenda_blocks` (tabela da 005; o
  motivo e o tipo são dados desta spec, e a 004 sairia antes da 005); aceitar cruzadas
  (empurra a junção para a 005).

## R9. Equipe: registro, conta, vínculo e limite do plano

- **Decision**:
  - **login** = registro ligado à conta + vínculo ativo da spec 001 no mesmo salão. A
    ligação fica quando o vínculo é desativado: a pessoa perde o acesso pela regra do
    vínculo, e reativar devolve tudo (Q5b). A dona liga e desliga à mão;
  - **convite**: `create_invitation` ganha `p_staff_member_id` (obrigatório para
    profissional); um trigger no aceite liga o registro (FR-016), sem mudar as funções de
    aceite da spec 001;
  - **exclusão da conta**: `profile_id` com `on delete set null` e um trigger em
    `profiles` quando `deleted_at` é preenchido (spec 003, migration 10, R1 dela) que
    desliga os registros (Q5d). Fica numa migration própria (C12), que espera a coluna da
    spec 003;
  - **limite do plano**: trigger em `staff_members` que trava a linha do salão, conta as
    ativas e recusa acima do limite; nada roda quando o plano muda, então ninguém é
    desativado sozinho (FR-018).
- **Rationale**:
  - desligar a conta ao desativar o vínculo mudaria o dono da agenda unificada da
    spec 005 a cada desativação, e "reativar religa" ficaria frágil;
  - o trigger no aceite vale para os dois caminhos (e-mail e link) sem tocar nas funções
    aprovadas da 001;
  - a spec 003 decidiu anonimizar o perfil e preencher `deleted_at` (R1 e R4 dela) e pede
    que cada spec acrescente o seu à exclusão; um trigger no perfil não depende do corpo
    de `private.erase_account`;
  - a trava da linha do salão é a mesma técnica da "última dona" da 001.
- **Alternatives considered**: o registro guardar o `membership_id` (o vínculo é por
  pessoa e salão; a conta basta); acrescentar a etapa dentro de `private.erase_account`
  (`create or replace` de uma função de outra spec, com o corpo copiado); limite conferido
  só na função (a importação e uma função futura teriam de lembrar).
- **Coordenação**: se a spec 004 for implementada antes da 003, a migration C12 espera a
  migration 10 da 003; até lá, o `on delete set null` cobre o caso em que a conta é
  apagada de verdade.

## R10. Planos e o plano do salão

- **Decision**: `plans` com código, nome, limite de profissionais ativas e ordem (os
  quatro do `planos.md`), e `subscriptions` com só o plano de cada salão e quem definiu.
  Sem linha, vale o Botão. Admin muda tudo por função.
- **Rationale**: Q4 ("guarda só o necessário") e o modelo da arquitetura (seção 6), que a
  spec de assinatura estende com situação, teste e cobrança sem mover dado.
- **Alternatives considered**: `plan_id` em `establishments` (a equipe toda leria o
  plano, e a assinatura teria de mudar o dado de tabela depois); limite fixo no código (o
  `planos.md` pede mudar sem código).

## R11. Fotos: Storage, versões, moderação e declaração

- **Decision**:
  - um bucket público `catalog-media` para as versões publicadas, com nomes aleatórios
    (`<salão>/<área>/<uuid>.jpg` e `.sm.jpg`), sem listagem para o público; um bucket
    privado `catalog-held` para o que o admin tirou do ar;
  - quem envia prepara as duas versões (2.048 px e 800 px, JPEG); o bucket aceita só JPEG,
    PNG e WebP até 15 MB, com cache de 1 hora;
  - tirar do ar = a função marca a linha (some das leituras na hora) e a ferramenta do
    admin move os arquivos para `catalog-held`; devolver = o inverso; a conferência
    corrige o que ficar no lugar errado;
  - apagar = exclusão lógica da linha e o arquivo apagado do Storage por quem chamou;
  - logo e capa também são linhas de `catalog_photos`; `establishments.logo_path` e
    `cover_path` passam a ser mantidos por trigger, e a dona deixa de editá-los direto;
  - declaração de autorização obrigatória para foto da profissional e do portfólio,
    sempre, numa tabela à parte e nunca pública.
- **Rationale**:
  - o endereço público do Storage é o mais rápido para cartões e listas (cache da rede,
    uma chamada a menos por tela), e o nome aleatório cumpre o FR-038;
  - num bucket público, só tirar o arquivo de lá impede que o endereço continue abrindo;
    mover para um bucket privado deixa devolver sem pedir a foto de novo. Com o cache de
    1 hora, a foto para de abrir muito antes das 24 horas do FR-037 (CHK010: as cópias que
    já estão num aparelho somem quando o app fecha, FR-063);
  - o Postgres não move nem apaga arquivo do Storage (o Supabase recusa apagar
    `storage.objects` por SQL), então o passo do arquivo fica com quem chama, com a
    conferência como rede;
  - um modelo só de foto deixa a moderação, os limites e a declaração iguais para todas;
  - declarar sempre, em vez de "quando aparece alguém", tira a dúvida de quem publica
    (CHK015).
- **Alternatives considered**:
  - bucket privado com endereço assinado em cada leitura: moderação só no banco, mas uma
    chamada a mais por tela, sem cache entre endereços, e um helper que o `anon`
    precisaria executar (exceção na guarda da spec 001);
  - Edge Function agendada que move os arquivos com a chave secreta: automático, mas traz
    deploy de functions e um segredo para um passo raro no beta (fica como evolução
    quando o Negócios moderar pela tela);
  - transformação de imagem do Supabase (só nos planos pagos);
  - limites por plano (arquitetura, seção 11): contradiz o `planos.md` e a Q8d.
- **Consequências**: parte 4 do ADR-0028 (rascunho abaixo), que também registra a leitura da Q8a
  sobre a constitution (pergunta P5). Volume: um salão típico do beta (12 fotos de
  galeria, 30 serviços com foto, 5 profissionais com 15 de portfólio) dá cerca de 120
  fotos, perto de 45 MB com as duas versões; 25 salões ficam perto de 1 GB, o limite do
  plano gratuito. O projeto de produção nasce no Pro (arquitetura, seção 13); o de
  staging recebe só os salões de teste (CHK034).

## R12. Moderação no banco

- **Decision**: `taken_down_at` e `taken_down_reason` na linha (foto e serviço), as
  funções do admin e o histórico `moderation.taken_down` e `moderation.restored`. A dona
  lê o motivo na linha e no histórico; a leitura pública nunca. Sem tabela de moderação
  à parte.
- **Rationale**: FR-036 pede o motivo para a dona e a ação no histórico; o histórico da
  spec 001 já tem autor, data, antes, depois e motivo (ADR-0025).
- **Alternatives considered**: tabela `moderation_actions` (repete o histórico);
  moderação antes de publicar (Q8b decidiu publicar na hora).

## R13. A ferramenta de importação

- **Decision**:
  - um pacote Dart do workspace em `tools/catalog_import/`, com os comandos de
    [contracts/import.md](contracts/import.md#comandos);
  - planilha `.xlsx` com abas e um código por linha; documento `jsonb` com a origem de
    cada item;
  - duas camadas de conferência: a ferramenta confere o formato (célula, tipo, arquivo de
    foto) sem tocar no banco; a função do banco aplica todas as regras e devolve **todos**
    os erros com aba e linha, desfazendo tudo;
  - a função roda cada item num bloco que captura o erro (cada bloco é um ponto de volta
    da transação), junta a lista e, no fim, recusa com `import_invalid` se houver
    qualquer erro;
  - fotos só reenviadas quando o SHA-256 da origem muda;
  - entrada do admin pelo código por e-mail, com a chave publicável; sem chave secreta,
    sem token por parâmetro;
  - a aba "Equipe" pode trazer o e-mail e o papel de quem atende: a importação cria o
    convite por e-mail da spec 001 apontando para o registro, e liga direto o registro
    marcado como o da dona (pergunta P8, que responde à P7 do plano da spec 005).
- **Rationale**:
  - Dart é a linguagem do workspace, roda no Windows do dono com o Flutter do `.fvmrc`,
    entra no `melos analyze` e nos testes do CI;
  - a planilha é o que a dona sabe preencher (Q1); o código por linha é o que torna a
    importação repetível (FR-058);
  - a lista completa de erros evita o vai e volta de um erro por vez com a dona (SC-008);
  - como o código chega só ao e-mail do dono, nenhuma sessão do Claude importa na nuvem.
- **Alternatives considered**: script Node em `tools/` (o `package.json` da raiz é só dos
  hooks, ADR-0014); CSV por aba (dez arquivos para baixar e mandar); importação direto no
  SQL Editor como `postgres` (sem o envio das fotos, e o banco não saberia quem
  importou); a chave secreta numa variável de ambiente (pularia a RLS e o histórico de
  quem importou, e é o tipo de chave que o `CLAUDE.md` tira de qualquer máquina de
  desenvolvimento).
- **Dependência**: entrar na nuvem pelo código exige o e-mail com o código configurado no
  Auth (spec 003, `contracts/auth-config.md` dela). No banco local, o código aparece no
  Mailpit da CLI.

## R14. A exceção à spec 001

- **Decision**: o admin cria o salão em nome da dona, envia para análise e liga "aparecer
  na busca" **só pela importação** e por `admin_set_listed`, sempre com a condição
  `platform_admin` no histórico. Com a P8, também cria os convites da equipe em nome da
  dona (`invited_by` = a dona, para o convite valer pela regra da spec 001 enquanto ela
  for dona ativa). Salão importado nasce com `listed = false`. A exceção
  acaba com a configuração do salão no Negócios (Fase 4), quando a spec dele tira as duas
  funções.
- **Rationale**: Q1 e FR-059, com o rastro que a spec pede; `listed = false` cumpre o
  cenário 5 (a dona confere pelo endereço antes de aparecer).
- **Alternatives considered**: o admin agir como a dona (perderia o rastro de quem fez);
  a dona criar o salão pelo app da cliente antes (não existe tela para isso).

## R15. O app: real e demonstração juntos, atrás da chave

- **Decision**: [contracts/app.md](contracts/app.md). Repositórios reais atrás das
  mesmas interfaces; um repositório que escolhe a fonte pelo id (os três salões de
  demonstração continuam respondendo pela demonstração); **uma chave de build só**,
  `HORELIA_REAL_DATA`, lida do `config/<env>.json`, com padrão por flavor, que liga o
  catálogo agora e a agenda quando a spec 005 for implementada (como o plano da 005
  assumiu); até lá, agendamento num salão real cai no estado "Em breve".
- **Rationale**: Q12a; os agendamentos, favoritos e notificações de demonstração
  continuam funcionando enquanto o catálogo é real; a chave de build não depende de rede
  e é testável; o padrão por flavor dispensa mexer no `config/dev.json` que o dono já tem.
- **Alternatives considered**: chave remota no PostHog (depende de rede e de chave do
  PostHog; o ADR-0023 a deixa para recursos de produto); trocar a demonstração inteira
  (agendamentos e favoritos de demonstração apontariam para salões que não existem);
  misturar salões reais e de demonstração nas listas (a contagem, os filtros e o "sem
  resultado" ficariam errados).

## R16. Mapa real

- **Decision**: `google_maps_flutter` (ADR-0028), com:
  - as chaves por plataforma no `config/<env>.json` (`GOOGLE_MAPS_ANDROID_KEY`,
    `GOOGLE_MAPS_IOS_KEY`, `GOOGLE_MAPS_WEB_KEY`), restritas por app no Google Cloud
    (`chaves-e-segredos.md` já prevê esse lugar);
  - Android lê a chave dos `dart-defines` no Gradle e põe no manifesto; iPhone, por um
    `xcconfig` gerado na compilação; web, o app injeta o script do Maps antes de subir,
    sem a chave no `index.html` versionado;
  - estilo do mapa e pinos no `horelia_ui` (só tokens);
  - sem chave, a troca Lista e Mapa some com o catálogo real.
- **Rationale**: Q11 e US-030; nenhuma chave no git (o gitleaks barraria uma chave do
  Google no `index.html`); o dono já usa o Chrome para ver as telas.
- **Alternatives considered**: `flutter_map` com OpenStreetMap (sem chave, mas o mapa do
  Google é o que a decisão de mercado e o `CLAUDE.md` pedem, e os blocos de mapa gratuitos
  do OSM não servem para app em produção); Mapbox (outra conta e outro faturamento).
- **Fora**: Places API (autocompletar endereço), que o `CLAUDE.md` lista na pilha, não é
  usada nesta spec; entra com a tela de endereço do Negócios.

## R17. Códigos de erro

- **Decision**: os códigos de [contracts/rpc.md](contracts/rpc.md#códigos-novos-p0001).
  Exclusion constraint nunca responde crua: a função confere antes e captura
  `exclusion_violation` para devolver o código desta spec. Só os códigos que o app da
  cliente mostra entram em `ConflictCodes` agora.
- **Rationale**: o ADR-0019 traduz `23P01` como `slot_unavailable`, que é da agenda; uma
  faixa de horário sobreposta não pode chegar ao app como "horário reservado".

## R18. Desempenho

- **Decision**: as metas de [contracts/public-read.md](contracts/public-read.md#metas-de-desempenho-sc-005),
  os índices do [data-model.md](data-model.md#índices) e um script de volume no banco
  local (50 salões, 80 serviços e 20 profissionais por salão), medido com `explain
  analyze` antes de entregar.
- **Rationale**: SC-005 em 2 s no aparelho cabe com uma chamada na lista e duas no
  perfil, se cada função ficar na casa dos 100 ms no banco.

## R19. Privacidade

- **Decision**: localização arredondada, não guardada nem logada (R6); a conta da
  profissional nunca em leitura pública; nenhum dado de pessoa nos eventos do PostHog
  das telas desta spec (só o nome da tela e, na busca, se houve texto, nunca o texto);
  o Sentry mantém as regras do ADR-0023; o motivo das ausências e das moderações nunca
  público.
- **Rationale**: FR-046, FR-052, SC-011; o texto da busca pode ter nome de pessoa.

## R20. Testes do banco

- **Decision**: um arquivo pgTAP por grupo, na faixa 100 a 116 (a 001 usou 000 a 070; a
  003 usa 090 a 094; a 005, 120 a 132), mais as seções novas de `000_foundation`, `030_establishments`,
  `031_public_read`, `040_team` e `070_isolation`. Lista no [plan.md](plan.md#testes).
- **Rationale**: o mesmo padrão da spec 001 (um arquivo por tabela ou grupo de funções,
  cada um com o próprio cenário entre `begin` e `rollback`).
- **Limite conhecido**: o pgTAP não abre duas conexões; o limite do plano e a última
  vaga, com duas ativações ao mesmo tempo, são garantidos pela trava da linha do salão e
  testados em sequência. As políticas do Storage são testadas inserindo e lendo em
  `storage.objects` com o papel da pessoa (conferir na primeira tarefa que a proteção do
  Supabase contra apagar por SQL não atrapalha o teste de `delete`; se atrapalhar, o
  `delete` é provado pela política no catálogo e pelo roteiro manual do quickstart).

## Dependências novas (cada uma com ADR)

| Dependência | Onde | Para quê | Alternativa | ADR |
|---|---|---|---|---|
| `google_maps_flutter` (flutter.dev) | `apps/cliente` | mapa real do Descobrir (US-030) | `flutter_map` + OSM; Mapbox | ADR-0028 |
| `geolocator` (Baseflow) | `apps/cliente` | permissão e posição da cliente (FR-045) | `location`; `permission_handler` + leitura à parte | ADR-0028 |
| `supabase` (Dart, a base do `supabase_flutter` que já está no lockfile) | `tools/catalog_import` | entrar como admin, enviar fotos e chamar as funções | chamadas HTTP à mão | ADR-0028 |
| `image` (já no lockfile, pelo `flutter_native_splash`) | `tools/catalog_import` | gerar as versões de 2.048 e 800 px em JPEG | ImageMagick instalado na máquina | ADR-0028 |
| `excel` | `tools/catalog_import` | ler e gerar a planilha `.xlsx` | leitor próprio sobre `archive` e `xml` (já no lockfile) | ADR-0028 |
| `args` (dart.dev, já no lockfile) | `tools/catalog_import` | os comandos e as opções | leitura à mão de `arguments` | ADR-0028 |

Reaproveitadas, sem ADR novo:

| Dependência | De onde | Uso aqui |
|---|---|---|
| `shared_preferences` | ADR-0026 (plano da spec 003) | buscas recentes no aparelho |
| `url_launcher` | ADR-0026 | "Como chegar", WhatsApp e Instagram do perfil |
| `patrol` e `patrol_cli` | ADR-0026 | ponta a ponta da busca e do perfil |
| `json_annotation` e `json_serializable` | pilha decidida (`CLAUDE.md`, seção 3; ADR-0003) | DTOs das leituras públicas |
| `btree_gist`, `postgis`, `pg_trgm`, `unaccent` | migration `enable_extensions` (ADR-0021) | faixas, distância, busca |

Se a spec 004 for implementada antes da 003, o ADR-0026 é escrito junto com a primeira
dependência dele que entrar.

## Rascunho do ADR-0028: catálogo real (mapa, localização, importação e fotos)

Um ADR só, com quatro partes, porque o número 0028 é o reservado para esta spec (os 0029
a 0031 são do plano da spec 005). Se o orquestrador preferir um ADR por parte, as partes
2 a 4 viram ADRs próprios a partir do próximo número livre, com o mesmo texto.

> **Status**: proposto (spec 004). **Data**: na implementação.
>
> **Contexto**: a spec 004 liga o catálogo real no app da cliente e faz os primeiros
> salões entrarem por planilha (Q1). Isso pede o mapa real (Q11), a posição da cliente
> (FR-045, Q10a), uma ferramenta de importação e as regras das fotos (Q8).
>
> **Parte 1, mapa do Descobrir**: `google_maps_flutter`, o pacote oficial do time do
> Flutter, com o suporte web dele, numa versão fixada. Chaves por plataforma no
> `config/<env>.json`, restritas no Google Cloud (Android pelo pacote e pela impressão da
> chave de assinatura de cada flavor; iPhone pelo bundle; web pelo endereço), nunca no
> git: o Android lê dos `dart-defines` no Gradle, o iPhone por um `xcconfig` gerado na
> compilação, a web injeta o script antes de subir o app. Estilo do mapa e pinos no
> `horelia_ui`, a partir dos tokens. Sem chave, a troca Lista e Mapa some. Alternativas:
> `flutter_map` com OpenStreetMap; Mapbox. Consequências: uma conta de faturamento no
> Google Cloud, com alerta de orçamento (o crédito mensal gratuito deve cobrir o beta;
> conferir no painel); o build web precisa da chave web; um golden dos pinos; o mapa
> ilustrado sai junto com a demonstração.
>
> **Parte 2, localização da cliente**: `geolocator`, numa versão fixada, para a permissão
> e a posição atual (sem acompanhar em segundo plano). Android pede a aproximada e a
> precisa e aceita a aproximada; iPhone, "durante o uso". A posição é arredondada a três
> casas antes de qualquer uso, nunca é guardada no aparelho nem no servidor e nunca vai
> para logs, Sentry ou PostHog. Os textos da permissão do sistema ficam nos arquivos de
> plataforma, em português. Alternativas: `location`; `permission_handler` com a leitura
> à parte. Consequências: textos de permissão revisados para as lojas; sem localização,
> tudo funciona pela cidade padrão.
>
> **Parte 3, ferramenta de importação**: um pacote Dart do workspace,
> `tools/catalog_import`, que nunca vai para uma loja, com `supabase` (Dart), `image`,
> `excel` e `args`, em versões fixadas. Entra com a conta de admin pelo código por e-mail
> e a chave publicável, prepara as fotos, envia para o Storage e chama uma função do banco
> só do admin, que aplica as regras e grava tudo ou nada; cria também os convites da
> equipe que tem e-mail na planilha. Alternativas: script Node (o `package.json` da raiz é
> só dos hooks, ADR-0014); CSV por aba; SQL Editor; chave secreta. Consequências: a
> ferramenta entra no `melos analyze` e nos testes do CI; só o dono roda contra a nuvem; a
> ferramenta e as funções de importação saem (ou ficam só para o suporte) quando o
> Negócios tiver a configuração do salão.
>
> **Parte 4, fotos do catálogo, moderação e autorização**: bucket público
> `catalog-media` com nomes aleatórios e sem listagem para o público; bucket privado
> `catalog-held` para o que foi tirado do ar; duas versões (2.048 e 800 px); limites
> iguais em todos os planos (12 na galeria, 30 por portfólio, uma por serviço, por
> profissional, logo e capa; 15 MB); moderação marcada no banco e o arquivo movido pela
> ferramenta do admin, com conferência; declaração de autorização sempre na foto da
> profissional e do portfólio, guardada à parte com quem declarou, quem gravou e a versão
> do texto. Foto com pessoa, publicada com a autorização declarada, é pública por
> finalidade; foto de rosto sem autorização pública (antes e depois da ficha) segue a
> regra restrita da constitution (VII) e não entra aqui. Alternativas: bucket privado com
> endereço assinado; Edge Function de moderação; limites por plano. Consequências: a
> seção 11 da arquitetura muda (limites iguais, dois buckets do catálogo; o
> `private-media` continua para as specs de ficha); a constitution ganha uma frase no
> princípio VII (pergunta P5); o texto da declaração é validado com o advogado.
