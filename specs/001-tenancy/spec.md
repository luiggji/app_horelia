# Feature Specification: Tenancy: estabelecimentos, equipe, papéis e auditoria

**Feature Branch**: `001-tenancy` (sem branch: trunk-based, `CLAUDE.md` seção 10)

**Created**: 17/11/2026

**Status**: Aprovada pelo dono em 17/11/2026 (para o MVP)

**Input**: User description: "Tenancy da Horélia (Fase 2, primeira spec de banco):
estabelecimentos como tenant (salão, studio, clínica, autônoma = estabelecimento de uma
pessoa), conta global ligada ao login, organizações (multiunidade só no banco), vínculo de
pessoas com estabelecimentos com papel fixo (dona, gerente/recepção, profissional; mesma
conta com vários papéis e em vários estabelecimentos), convites para a equipe, papéis da
plataforma à parte (admin e suporte Horélia, suporte auditado e avisando a dona), leitura
pública só de estabelecimentos aprovados e listados e só de dados públicos (CPF/CNPJ e
contatos internos à parte), auditoria e isolamento entre estabelecimentos provado por
teste."

**Épico**: Fase 2, Núcleo de agenda (banco) · **Feature**: FT-01 Tenancy

**Fontes**: `docs/architecture/ARCHITECTURE.md` (seções 5 e 6), `docs/product/decisions.md`
(PER-01 a PER-09, EST-01 a EST-10), `CLAUDE.md` (seção 7), constitution (princípios I, II e
VII).

## Clarifications

### Session 2026-11-17

- Q: Gerente e recepção são um papel só ou dois? → A: Um papel só no MVP, "gerência e
  recepção". Financeiro completo e gestão (faturamento total, relatórios, preços,
  serviços, configurações, equipe e assinatura) são só da dona. Gerência e recepção vê e
  encaixa na agenda de todas, cuida das fichas das clientes e do caixa do dia. A
  profissional vê a própria agenda e o próprio faturamento e comissão. Os papéis valem só
  para a equipe do salão (app Negócios); no app Cliente não há papel.
- Q: Como o convite chega à pessoa? → A: Pelos dois caminhos. Por e-mail: só quem entra
  com aquele e-mail aceita, e o acesso vale na hora. Por link de uso único que a dona
  compartilha (por exemplo, no WhatsApp): quem aceita fica aguardando, e o acesso só vale
  depois que a dona confirma.

## User Scenarios & Testing *(mandatory)*

Esta spec é a base de dados e de permissões que todas as outras usam. As telas que
mostram cada fluxo (cadastro do salão no app Negócios, convite da equipe, painel do admin)
vêm nas specs dos apps. Aqui, cada história é provada por testes automatizados do banco,
agindo como cada tipo de pessoa.

### User Story 1 - Dona cria o seu estabelecimento (Priority: P1) · US-001

Uma pessoa com conta na Horélia cria um estabelecimento: um salão, um studio, uma clínica
ou ela mesma como autônoma (um estabelecimento de uma pessoa só). Quem cria vira a dona.
O estabelecimento começa como rascunho, invisível para clientes, e a dona completa os
dados obrigatórios antes de enviar para análise da Horélia.

**Why this priority**: sem estabelecimento não existe tenant, e nada mais da plataforma
funciona: serviços, equipe, agenda e busca dependem dele.

**Independent Test**: uma conta cria um estabelecimento, confere que é a dona, que ele está
em rascunho, que não aparece para visitantes, e que só consegue enviar para análise com os
dados obrigatórios preenchidos.

**Acceptance Scenarios**:

1. **Dado** uma pessoa com conta, **Quando** ela cria um estabelecimento informando nome e
   tipo, **Então** o estabelecimento nasce em rascunho, com endereço na web próprio (único)
   sugerido a partir do nome, e ela fica como dona ativa.
2. **Dado** um estabelecimento em rascunho sem CNPJ, **Quando** a dona informa o próprio
   CPF, **Então** o cadastro aceita o CPF no lugar do CNPJ.
3. **Dado** um rascunho sem algum dado obrigatório (nome, CNPJ ou CPF, endereço com
   localização, WhatsApp de atendimento, e-mail de contato, fuso horário), **Quando** a
   dona envia para análise, **Então** o envio é recusado, indicando o que falta.
4. **Dado** um rascunho completo, **Quando** a dona envia para análise, **Então** ele passa
   para "em análise" e continua invisível para clientes.
5. **Dado** uma pessoa sem conta (visitante), **Quando** tenta criar um estabelecimento,
   **Então** a criação é recusada.

---

### User Story 2 - Cada estabelecimento só enxerga os próprios dados (Priority: P1) · US-002

Uma dona, recepção ou profissional vê e altera apenas os dados do estabelecimento ao
qual pertence. Uma pessoa que trabalha em dois lugares alterna entre eles sem que um
enxergue o outro.

**Why this priority**: é o princípio I da constitution. Um vazamento entre salões
quebra a confiança na plataforma e expõe dados pessoais de clientes (LGPD).

**Independent Test**: com dois estabelecimentos e uma pessoa de cada, cada uma tenta
ler e alterar os dados da outra; toda tentativa é recusada, e as do próprio lugar
funcionam.

**Acceptance Scenarios**:

1. **Dado** a dona do Salão A, **Quando** ela consulta estabelecimentos, vínculos, convites
   ou dados privados, **Então** só vê os do Salão A.
2. **Dado** a dona do Salão A, **Quando** ela tenta alterar qualquer dado do Salão B,
   **Então** a alteração é recusada e nada muda no Salão B.
3. **Dado** uma profissional com vínculo ativo no Salão A e no Salão B, **Quando** ela age
   no Salão A, **Então** vê os dados do Salão A dentro do que o papel dela permite, e nada
   do Salão B nessa ação.
4. **Dado** uma pessoa cujo vínculo com o Salão A foi desativado, **Quando** ela tenta ler
   ou alterar dados do Salão A, **Então** é recusada.

---

### User Story 3 - Dona monta a equipe com papéis fixos (Priority: P1) · US-003

A dona convida pessoas para o estabelecimento com um papel (gerência e recepção, ou
profissional), pelo e-mail da pessoa ou por um link de uso único que ela compartilha.
Quem aceita ganha o acesso do papel: na hora, se o convite foi pelo e-mail dela; depois
da confirmação da dona, se foi pelo link. A dona pode trocar o papel, desativar e
reativar vínculos, e pode haver mais de uma dona, mas nunca nenhuma.

Atualizado pela spec 010: o convite de dona existe, só emitido pelo admin
(`issued_by_platform`), para o rascunho de salão sem dona.

**Why this priority**: o salão com equipe é o caso principal do produto (planos Flor,
Buquê e Jardim); sem papéis, recepção e profissionais não usam a agenda.

**Independent Test**: a dona convida uma pessoa como profissional; a pessoa aceita e passa
a ter acesso de profissional; a dona muda o papel, desativa o vínculo, e cada mudança vale
na hora e fica registrada.

**Acceptance Scenarios**:

1. **Dado** a dona do Salão A, **Quando** ela convida uma pessoa com um papel,
   **Então** fica um convite pendente, com validade de 7 dias, que a dona pode cancelar,
   endereçado a um e-mail ou na forma de um link de uso único.
2. **Dado** um convite por e-mail, pendente e válido, **Quando** a pessoa entra com aquele
   e-mail e aceita, **Então** ela ganha vínculo ativo com o papel do convite, e o convite
   não pode ser usado de novo.
3. **Dado** um convite por e-mail, **Quando** uma pessoa com outro e-mail tenta aceitá-lo,
   **Então** a aceitação é recusada.
4. **Dado** um convite por link, pendente e válido, **Quando** uma pessoa aceita, **Então**
   o link deixa de valer para qualquer outra pessoa, e ela fica aguardando a
   confirmação da dona, ainda sem acesso.
5. **Dado** uma aceitação por link aguardando, **Quando** a dona confirma, **Então** a
   pessoa ganha vínculo ativo com o papel do convite; **Quando** a dona recusa, **Então**
   ela não ganha acesso e o convite termina.
6. **Dado** um convite vencido ou cancelado, **Quando** alguém tenta aceitá-lo, **Então** a
   aceitação é recusada.
7. **Dado** uma pessoa de gerência e recepção ou uma profissional, **Quando** tenta
   convidar alguém, confirmar uma aceitação, mudar papel ou desativar vínculo, **Então**
   é recusada.
8. **Dado** o Salão A com uma única dona ativa, **Quando** alguém tenta desativá-la ou
   rebaixar o papel dela, **Então** a mudança é recusada.
9. **Dado** uma pessoa que já tem vínculo com o Salão A, **Quando** tenta aceitar outro
   convite do mesmo salão, **Então** a aceitação é recusada (uma pessoa tem um papel por
   estabelecimento).

---

### User Story 4 - Cliente e visitante só veem salões aprovados e dados públicos (Priority: P2) · US-004

Qualquer pessoa, com ou sem conta, encontra estabelecimentos aprovados que escolheram
aparecer na busca e vê apenas o que é público: nome, tipo, endereço, localização,
WhatsApp de atendimento, logo, capa, cor e frase do salão. Documento, contatos internos
com a Horélia e outros dados privados nunca aparecem.

**Why this priority**: é a vitrine do marketplace, mas depende das histórias 1 a 3 para
ter o que mostrar.

**Independent Test**: com um salão aprovado e listado, um aprovado e não listado, um em
análise e um suspenso, um visitante consulta estabelecimentos e só vê o primeiro, sem
nenhum dado privado.

**Acceptance Scenarios**:

1. **Dado** um salão aprovado e listado, **Quando** um visitante consulta, **Então** vê os
   dados públicos dele.
2. **Dado** salões em rascunho, em análise, suspensos, encerrados ou aprovados sem
   aparecer na busca, **Quando** um visitante consulta a lista, **Então** nenhum aparece.
3. **Dado** qualquer salão, **Quando** um visitante ou cliente consulta, **Então** CPF,
   CNPJ, e-mail e telefone de contato com a Horélia não vêm em nenhum caso.
4. **Dado** um salão aprovado que não aparece na busca, **Quando** alguém abre o endereço
   na web dele, **Então** vê a página do salão. Não aparecer na busca não esconde de quem
   tem o link.

---

### User Story 5 - Horélia aprova, suspende e dá suporte com rastro (Priority: P2) · US-005

O admin da Horélia analisa os estabelecimentos enviados e aprova, devolve para ajuste
(com motivo) ou suspende. O suporte da Horélia, quando precisa ver os dados de um salão
para ajudar, abre um acesso com motivo e prazo; a dona é avisada, e tudo fica
registrado. Os papéis da plataforma são separados dos papéis dos salões.

**Why this priority**: o beta é por convite e precisa de curadoria. O suporte com rastro
protege a dona e a Horélia (LGPD), mas só é necessário quando houver salões reais.

**Independent Test**: o admin aprova um salão em análise, que passa a aparecer para
visitantes; o suporte abre um acesso a outro salão, lê os dados, não consegue alterar, o
acesso expira, e a dona vê o registro.

**Acceptance Scenarios**:

1. **Dado** um salão em análise, **Quando** o admin aprova, **Então** ele passa a aprovado
   e, se a dona escolheu aparecer na busca, fica visível para clientes.
2. **Dado** um salão em análise, **Quando** o admin devolve com um motivo, **Então** ele
   volta a rascunho, e a dona vê o motivo.
3. **Dado** um salão aprovado, **Quando** o admin suspende com um motivo, **Então** ele some
   para clientes; a equipe continua entrando e vê que está suspenso.
4. **Dado** uma pessoa do suporte, **Quando** abre um acesso ao Salão A com motivo,
   **Então** pode ler os dados do Salão A até o fim do prazo, não pode alterar nada, e o
   acesso aparece no histórico do Salão A, visível para a dona.
5. **Dado** um acesso de suporte vencido, **Quando** o suporte tenta ler o Salão A,
   **Então** é recusado.
6. **Dado** uma pessoa sem papel na plataforma (inclusive uma dona), **Quando** tenta
   aprovar, suspender ou abrir acesso de suporte, **Então** é recusada.

---

### User Story 6 - Tudo o que muda permissões fica registrado (Priority: P3) · US-006

Criação de estabelecimento, mudança de status, convites, vínculos, papéis, papéis da
plataforma, acessos do suporte e mudanças em dados privados ficam num histórico com quem
fez, quando, o que mudou (antes e depois) e o motivo, quando houver. Ninguém edita nem
apaga esse histórico.

**Why this priority**: a constitution (princípio VII) exige auditoria de permissões, e o
histórico resolve disputas ("quem tirou meu acesso?"). Fica por último porque registra o
que as histórias anteriores fazem.

**Independent Test**: cada ação das histórias 1 a 5 gera exatamente um registro com
autor, data e mudança; a dona lê o histórico do salão dela e não o de outro; ninguém
consegue alterar ou apagar um registro.

**Acceptance Scenarios**:

1. **Dado** qualquer ação das histórias 1 a 5, **Quando** ela é concluída, **Então** existe
   um registro com autor, data e hora, o que foi alterado e o antes e depois.
2. **Dado** a dona do Salão A, **Quando** consulta o histórico, **Então** vê apenas os
   registros do Salão A.
3. **Dado** qualquer pessoa, inclusive o admin, **Quando** tenta alterar ou apagar um
   registro, **Então** é recusada.
4. **Dado** uma mudança em CPF ou CNPJ, **Quando** é registrada, **Então** o histórico
   guarda que mudou, sem expor o número completo.

---

### Edge Cases

- **Última dona:** não pode sair, ser desativada nem rebaixada; para isso, outra pessoa
  precisa virar dona antes.
- **Dona que exclui a conta:** a regra é da spec de conta (spec 003, FR-030 a FR-032): a
  conta é anonimizada, e não apagada, e as linhas que outras tabelas usam (vínculos,
  organização, convites, papéis da plataforma, histórico) ficam, apontando para o perfil
  anônimo. Os vínculos são desativados e os papéis da plataforma retirados, com registro
  no histórico. A última dona ativa não exclui a conta sem antes passar o salão para
  outra dona ou encerrá-lo.
- **Endereço na web repetido:** dois salões com o mesmo nome recebem endereços diferentes
  (por exemplo, com a cidade ou um número no fim).
- **Nomes reservados:** o endereço na web não pode usar palavras da plataforma, como
  "admin", "app", "api", "entrar" ou "ajuda".
- **Convite para quem já é da equipe:** recusado. Para mudar o papel, a dona edita o
  vínculo.
- **Convite aceito duas vezes:** a segunda tentativa é recusada.
- **Salão suspenso:** some para clientes, a equipe continua entrando para ver dados e
  histórico, mas não recebe novos agendamentos (regra detalhada na spec de agenda).
- **Salão encerrado:** a dona encerra. Os dados ficam guardados e somente leitura; ele some
  para clientes e não volta a aparecer.
- **Admin que também é dona de um salão:** os dois papéis não se misturam; no próprio
  salão ela age como dona, e as ações de admin ficam registradas como de admin.
- **CPF ou CNPJ inválido:** recusado na hora, com a regra de validação da Horélia (inclui o
  CNPJ alfanumérico).
- **Mesmo CPF ou CNPJ em dois salões:** permitido (uma autônoma pode ter dois endereços),
  mas sinalizado para o admin na análise.

## Requirements *(mandatory)*

### Functional Requirements

**Conta e organização**

- **FR-001**: O sistema DEVE criar automaticamente o perfil da pessoa (conta global, única
  na Horélia) quando ela cria a conta, com nome e celular informados no cadastro.
- **FR-002**: Todo estabelecimento DEVE pertencer a uma organização. Ao criar o primeiro
  estabelecimento, uma organização é criada para a dona. Telas de várias unidades ficam
  para depois (PER-09).

**Estabelecimento**

- **FR-003**: Pessoas com conta DEVEM poder criar estabelecimentos dos tipos salão,
  studio, clínica, autônoma e atendimento em domicílio. Quem cria vira dona ativa.
- **FR-004**: Todo estabelecimento DEVE nascer em rascunho e seguir o ciclo: rascunho → em
  análise → aprovado, com suspensão e encerramento. Só as transições desta spec são
  aceitas:
  - a dona envia o rascunho para análise e encerra o salão;
  - o admin aprova, devolve para rascunho (com motivo), suspende (com motivo) e reativa um
    suspenso.
- **FR-005**: O envio para análise DEVE exigir: nome fantasia, CNPJ ou o CPF da dona
  (EST-01), endereço com localização, WhatsApp de atendimento, e-mail de contato e fuso
  horário. O horário de funcionamento e os nichos (também exigidos pela EST-01) entram nas
  specs de catálogo e de agenda, que acrescentam essa exigência.
- **FR-006**: Cada estabelecimento DEVE ter um endereço na web único (`horelia.com.br/...`,
  EST-04), sugerido a partir do nome, editável pela dona, sem palavras reservadas da
  plataforma.
- **FR-007**: Cada estabelecimento DEVE ter fuso horário próprio, com padrão
  `America/Sao_Paulo`.
- **FR-008**: A dona DEVE poder escolher se o salão aparece na busca (EST-10). A escolha só
  tem efeito quando o salão está aprovado.
- **FR-009**: A identidade do salão (logo, capa, uma cor e uma frase, EST-05) DEVE ser
  guardada com o estabelecimento. A cor só é aceita se passar o contraste mínimo
  definido na DS-02.

**Dados públicos e privados**

- **FR-010**: Visitantes e clientes DEVEM ver apenas estabelecimentos aprovados e
  listados na busca, e apenas os dados públicos (nome, tipo, endereço, localização,
  WhatsApp de atendimento, identidade do salão, endereço na web).
- **FR-011**: Um estabelecimento aprovado e não listado DEVE continuar acessível por quem
  tem o endereço na web dele.
- **FR-012**: CPF, CNPJ, e-mail e telefone de contato com a Horélia DEVEM ficar separados
  dos dados públicos, legíveis só pela dona, pelo admin e pelo suporte com acesso aberto.

**Equipe e papéis**

- **FR-013**: Uma pessoa DEVE ter no máximo um papel por estabelecimento, e PODE ter
  vínculo com vários estabelecimentos (PER-02, PER-03).
- **FR-014**: Os papéis de estabelecimento DEVEM ser fixos no MVP (PER-08): dona, gerência
  e recepção (um papel só) e profissional, com as permissões da matriz da arquitetura
  (seção 5), que as specs seguintes detalham por recurso. Financeiro completo e gestão
  (faturamento total, relatórios, preços, serviços, configurações, equipe e assinatura)
  ficam só com a dona.
- **FR-015**: Só a dona DEVE poder convidar, mudar papéis, desativar e reativar vínculos
  no próprio estabelecimento.
- **FR-016**: Convites DEVEM ter validade de 7 dias, poder ser cancelados pela dona e
  valer para um único uso, em dois formatos:
  - **por e-mail:** só a pessoa que entra com aquele e-mail aceita, e o vínculo fica ativo
    na hora;
  - **por link** compartilhado pela dona: a primeira pessoa que aceita consome o link e
    fica aguardando; o vínculo só fica ativo quando a dona confirma, e a dona pode recusar.
- **FR-017**: Todo estabelecimento DEVE ter sempre pelo menos uma dona ativa; qualquer
  mudança que deixe zero donas DEVE ser recusada.
- **FR-018**: Vínculo desativado DEVE perder o acesso imediatamente, e o vínculo reativado
  DEVE recuperar o mesmo papel.

**Plataforma**

- **FR-019**: Os papéis da plataforma (admin e suporte Horélia) DEVEM ficar separados dos
  papéis de estabelecimento. Só um admin concede ou retira papéis da plataforma. O
  primeiro admin é definido pelo dono da Horélia fora do app.
- **FR-020**: O admin DEVE poder aprovar, devolver, suspender e reativar estabelecimentos,
  e ler todos os dados deles.
- **FR-021**: O suporte DEVE acessar os dados de um estabelecimento apenas por um acesso
  aberto com motivo, com prazo de até 1 hora e somente leitura. A dona DEVE ver no
  histórico que o acesso aconteceu.

**Auditoria e isolamento**

- **FR-022**: O sistema DEVE registrar no histórico, com autor, data e hora, antes e depois
  e motivo (quando houver):
  - criação e mudança de status de estabelecimento;
  - convites (criar, cancelar, aceitar, confirmar e recusar a aceitação por link);
  - vínculos (criar, mudar papel, desativar, reativar);
  - papéis da plataforma;
  - acessos do suporte;
  - mudanças nos dados privados.
- **FR-023**: Registros do histórico NÃO DEVEM poder ser alterados nem apagados por
  ninguém. CPF e CNPJ aparecem mascarados no histórico.
- **FR-024**: A dona DEVE ler o histórico do próprio estabelecimento; o admin lê todos;
  ninguém mais.
- **FR-025**: Toda regra de acesso desta spec DEVE ser aplicada pelo banco, não pelo app,
  e DEVE ter teste automatizado provando que um estabelecimento não lê nem escreve dados
  de outro (constitution, princípio I).

### Key Entities *(include if feature involves data)*

- **Perfil**: a conta global da pessoa na Horélia (nome, celular). Uma por pessoa; pode
  ser cliente, equipe de vários salões e ter papel na plataforma.
- **Organização**: agrupa os estabelecimentos de uma mesma dona ou empresa
  (multiunidade). Uma por dona no MVP, sem telas.
- **Estabelecimento**: o tenant. Nome, tipo, status, se aparece na busca, endereço na web,
  fuso, endereço e localização, WhatsApp de atendimento, identidade do salão.
- **Dados privados do estabelecimento**: CPF ou CNPJ, e-mail e telefone de contato com a
  Horélia. Separados dos dados públicos.
- **Vínculo**: liga uma pessoa a um estabelecimento com um papel e uma situação (ativo,
  desativado).
- **Convite**: papel oferecido por um estabelecimento, endereçado a um e-mail ou na forma
  de link, com validade, uso único e situação (pendente, aguardando confirmação da dona,
  aceito, recusado, cancelado, vencido).
- **Papel da plataforma**: admin ou suporte Horélia, concedido a uma pessoa.
- **Acesso do suporte**: quem, qual estabelecimento, motivo, início e fim.
- **Registro do histórico**: quem, quando, o quê (registro e ação), antes e depois, motivo.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: Em 100% dos testes automatizados de isolamento, nenhuma pessoa de um
  estabelecimento consegue ler ou alterar dado de outro.
- **SC-002**: Em 100% das consultas de visitante e cliente testadas, nenhum dado privado
  (CPF, CNPJ, contatos internos) aparece, e nenhum salão fora de "aprovado e listado"
  aparece na busca.
- **SC-003**: 100% das ações listadas no FR-022 geram exatamente um registro no
  histórico, com autor e data.
- **SC-004**: A pessoa convidada por e-mail passa a ter o acesso do papel assim que aceita,
  e a convidada por link, assim que a dona confirma, sem nenhuma ação manual da Horélia.
- **SC-005**: Uma pessoa com vínculo em dois estabelecimentos alterna entre eles e, em
  100% dos testes, só vê os dados do estabelecimento em que está agindo.
- **SC-006**: Um salão aprovado e listado aparece para clientes na consulta seguinte à
  aprovação, sem intervenção técnica.

## Assumptions

- **Um papel por pessoa em cada estabelecimento.** A dona que também atende clientes ganha
  agenda própria pela spec de Equipe (PER-04), sem segundo papel no mesmo salão.
- **Mais de uma dona por estabelecimento é permitido** (sócias), sempre com pelo menos uma
  ativa.
- **A aprovação é manual pelo admin**, coerente com o beta fechado por convite.
- **Suporte só lê**, por até 1 hora por acesso aberto. Alterar dados em nome da dona fica
  fora do MVP.
- **Convites valem 7 dias**, nos dois formatos.
- **O histórico é guardado sem prazo de exclusão no MVP.** A política de retenção entra
  com a revisão de LGPD (Horélia controladora e operadora, ainda provisório no
  `CLAUDE.md`).
- **Cadastro da pessoa** (nome e celular, sem CPF) e login seguem o ADR-0011 e a spec de
  conta (EP-01). Esta spec só garante que o perfil existe quando a conta nasce.
- **Fora desta spec, cada um na sua:** profissionais sem login, jornadas e serviços
  (specs de Equipe e Catálogo); regras de agenda e o efeito da suspensão nos agendamentos
  (spec de Agenda); planos e cobrança (spec de Assinatura); telas (specs dos apps).
- **Mesmo CPF ou CNPJ em dois salões é aceito** e sinalizado para o admin, porque autônomas
  podem ter mais de um endereço.
