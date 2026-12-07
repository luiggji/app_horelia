# Feature Specification: Catálogo, equipe e identidade do salão de verdade

**Feature Branch**: `004-catalogo-e-equipe` (sem branch do Spec Kit: trunk-based, `CLAUDE.md` seção 10)

**Created**: 23/11/2026

**Status**: Aprovada pelo dono em 23/11/2026, com a recomendação de cada pergunta (o dono pediu para revisar juntos o que for preciso).

**Input**: User description: "Spec 004 (catálogo e equipe de verdade): tornar real o que um
salão oferece. Categorias e a taxonomia fixa de nichos; serviços com modos de preço,
duração, opções, adicionais, aviso de preparo e fotos; profissionais com ou sem login,
ligadas aos vínculos quando têm conta; quem faz cada serviço; jornada por profissional e
horário do salão; folgas e ausências; identidade do salão (logo, capa, cor e frase, regras
da DS-02) e o armazenamento das fotos; portfólio ligado a serviços; a leitura pelo app da
cliente (lista e busca, perfil do lugar, equipe, página da profissional); e como os dados
entram no beta. Agenda, horários livres, agendar, remarcar, cancelar, lista de espera,
situações do agendamento, lembretes, tempo real e o próximo horário livre dos cartões
ficam na spec 005."

**Épico**: Fase 2, Núcleo (Catálogo e Equipe), e Fase 3, EP-03 Descobrir e EP-04 Perfil do
estabelecimento · **Feature**: FT-04 Catálogo e equipe de verdade

**Fontes**: `CLAUDE.md` (seções 1, 3, 6 com as regras de fluxo 13 a 17, 7, 8 e 13),
constitution (princípios I, II, IV, VI, VII e IX), `docs/product/decisions.md` (VIS-04,
VIS-05, NEG-02, NEG-06, MER-01, MER-04, MER-06, PER-03 a PER-08, EST-01, EST-02, EST-05 a
EST-10, seções 6 e 6.1), `docs/product/planos.md`, `docs/architecture/ARCHITECTURE.md`
(seções 6, 7, 10 e 11), ADR-0005, ADR-0006, ADR-0010, ADR-0013, ADR-0016, ADR-0019,
ADR-0021 e ADR-0023, `docs/design/design-system.md` e a folha DS-02, `docs/design/padroes-ux.md`
(seções 6, 6.1 e 7), `docs/engineering/WORKFLOW.md` (4.5), specs 001 (estabelecimento,
vínculos, identidade e privacidade de quem atende em casa), 002 (telas CLI-10 a CLI-25 e
CLI-30, `data-model.md` e `contracts/repositories.md`) e 003 (conta e exclusão), dados de
demonstração em `apps/cliente/lib/demo/` e entidades em
`apps/cliente/lib/features/*/domain/`, `docs/research/appbarber/04-feature-map.md`.

## Contexto

A spec 002 deixou as telas do app da cliente navegáveis com três salões de demonstração
(Studio Bela Flor, Espaço Dália e Ateliê Íris), atrás das interfaces de repositório que os
dados reais vão usar. A spec 001 (validada no banco local, a caminho da nuvem) criou o
estabelecimento, os vínculos e os papéis, a cor, a frase e o caminho do logo e da capa do
salão, e a regra de privacidade do endereço de quem atende em casa. A spec 003 (rascunho)
torna a conta real.

Esta spec torna real o que um salão oferece: os serviços e as escolhas de cada um, a
equipe e quem faz o quê, os horários do salão e de cada profissional, as folgas e
ausências, a identidade e as fotos. Com ela, o Início, o Descobrir, a busca, o perfil do
lugar e a página da profissional leem dados reais, sem redesenhar telas. Os estados que a
V2 não desenhou (salão sem serviços, serviço sem foto, foto tirada do ar) usam os avisos
padrão do design system (DS-06), sem prancha nova.

O app Horélia Negócios ainda não tem nenhuma tela desenhada. Por isso esta spec define as
regras no banco (quem cadastra o quê, o que é aceito, o que é público), valendo para
qualquer tela ou caminho que grave os dados, e escolhe como os primeiros salões entram no
beta (Q1).

A spec está escrita com a recomendação de cada pergunta (marcada com Qn no texto).

## Fronteira com a spec 005

| Assunto | Spec 004 (esta) | Spec 005 (agenda e agendamento) |
|---|---|---|
| Serviços, opções, adicionais, duração, preço, intervalo de limpeza | cadastra, valida e publica | lê para calcular a duração e o preço de cada escolha, e congela no agendamento |
| Profissionais e quem faz o quê | cadastra, liga à conta, aplica o limite do plano | escolhe quem atende e resolve o "sem preferência" |
| Horário do salão, jornadas, fechamentos, feriados e ausências | cadastra e guarda | transforma em horários livres e em bloqueios da agenda (ADR-0006) |
| Próximo horário livre (cartão do lugar, equipe, página da profissional), filtros "Horário hoje" e "Quando", sugestões "com horário hoje" | deixa o campo na leitura, vazio | calcula e preenche, sem mudar a forma da leitura |
| Prazo de cancelamento, tolerância de atraso, antecedência, horizonte, intervalo padrão (EST-06) | mostra na aba Sobre quando existir | define e guarda |
| Agendar, remarcar, cancelar, lista de espera, situações, lembretes, tempo real | não faz | faz |
| Catálogo que muda com agendamento marcado (serviço pausado, profissional desativada, ausência sobre um horário marcado) | não recusa nada por causa da agenda | decide o que acontece |

A interface exata está em [Interface com a spec 005](#interface-com-a-spec-005).

## Clarifications

### Perguntas abertas para o dono (23/11/2026)

Trocar a resposta depois do plano custa refazer a parte afetada. As estimativas contam o
trabalho de uma pessoa com o Claude Code.

**Q1. Como o catálogo de cada salão entra no sistema no beta.** A decisão de 13/11/2026
(`decisions.md`, 6.1) diz que o próprio salão configura catálogo, fotos e equipe no app
Negócios, com ajuda no início. Mas o Negócios não tem nenhuma tela desenhada, e o app da
cliente só fica dinâmico quando houver salões reais no banco.

| Opção | Como funciona | Custo | Risco |
|---|---|---|---|
| A. Configuração mínima no Negócios (web) | a dona entra no Negócios pelo navegador e preenche, num passo a passo: dados do salão, serviços, equipe, horários e fotos | desenhar de 12 a 15 telas novas (não existe inventário NEG), login do Negócios, publicação web com HTTPS e CSP (ADR-0013), envio de fotos: de 3 a 4 semanas antes do primeiro dado real | atrasa o app da cliente com dados reais; é o caminho final de qualquer jeito (MER-04, 6.1) |
| B. Cadastro pelo admin em telas do painel | você digita tudo num painel interno, sem prancha da V2 | de 1,5 a 2 semanas; o painel do admin já vai ser preciso para aprovar salões (a spec 001 não tem tela) | exceção à spec 001, em que o admin não edita dados do salão; você digita cada serviço |
| C. Importação por planilha | a dona preenche um modelo de planilha da Horélia e manda as fotos; você importa com um comando que chama uma função do banco só do admin | de 2 a 3 dias (modelo, importação, testes), mais 1 a 2 horas suas por salão | a mesma exceção da B; cada ajuste da dona passa por você; dá conta de 10 a 15 salões |
| **D. C agora, A na Fase 4** | os primeiros salões entram pela planilha; quando o Negócios tiver a configuração, a dona passa a editar sozinha | o da C agora e o da A depois, sem retrabalho: os dois caminhos usam as mesmas regras do banco | a exceção é temporária e acaba quando o Negócios ficar pronto |

- **Recomendação: D.** O app da cliente ganha dados reais em dias, e nada se perde: as
  regras ficam no banco, e a tela do Negócios, quando vier, só chama as mesmas regras. No
  beta, todas as profissionais entram sem login (ninguém usa o Negócios ainda); a ligação
  com a conta (Q5) passa a valer com o Negócios. A dona precisa ter conta na Horélia (ela
  entra pelo app da cliente, spec 003) antes da importação.
- **A exceção, por escrito:** o admin cria o salão em nome da dona, envia para análise,
  importa o catálogo e liga "aparecer na busca" quando ela confirmar, tudo no histórico do
  salão. Isso abre uma exceção na spec 001, só para a importação e só até o Negócios ter
  a configuração: lá, quem cria o salão e o envia para análise é a dona (FR-003 e FR-004
  dela), a escolha de aparecer na busca é dela (FR-008), e o plano adotou que o admin não
  edita os dados do salão.

**Q2. Taxonomia: categorias e tipos de serviço.** A seção 6 do `decisions.md` assume a
"taxonomia híbrida (nicho e tipo da Horélia, nome livre do salão)"; as telas mostram as
categorias da aba Serviços com o nome dos nichos (Cabelo, Unhas, Sobrancelhas) e as
sugestões da busca contam lugares por serviço ("Escova modelada · 8 lugares").

- **Recomendação:**
  - a) as categorias da aba Serviços são os nichos da Horélia, na ordem que a dona
    escolher; os nichos do salão (no cartão e no topo do perfil) são os dos serviços que
    aparecem para a cliente; os nichos do Início são os que têm pelo menos um salão
    listado;
  - b) cada serviço aponta para um tipo de serviço da Horélia dentro do nicho (por
    exemplo, Unhas → manicure, pedicure, esmaltação em gel, alongamento), com sinônimos
    para a busca e um tipo "Outro" em cada nicho. As sugestões contam salões por tipo. A
    lista inicial (cerca de 10 tipos por nicho, VIS-05) é escrita no plano e aprovada por
    você.
- **Custo:** recomendado: escrever e revisar a lista inicial (cerca de 1 dia, mais a sua
  revisão). Categorias livres do salão: uma tabela e uma ordem a mais (meio dia a 1 dia),
  e o perfil passa a ter categorias diferentes de salão para salão. Sem tipos: zero agora,
  mas "Escova modelada" e "Escova com lavagem" viram coisas diferentes, e a contagem das
  sugestões não fecha.

**Q3. Preço e duração por profissional.** A seção 6 assume "preço e duração por
profissional", e a arquitetura prevê essa coluna opcional; as telas da V2 mostram um preço
e uma duração por serviço, iguais em "Com quem?" (CLI-30) para qualquer profissional.

- **Recomendação:** não no MVP. Preço e duração são do serviço (ou da opção), iguais para
  quem atender. Fica para depois, sem quebrar nada (entra como um valor opcional por
  profissional).
- **Custo:** recomendado: zero. Com preço por profissional: o "Com quem?" e a revisão
  precisam mostrar o preço de cada uma, e o "sem preferência" passa a ter preço "a partir
  de" (1 a 2 dias, mais o desenho). Só a duração por profissional: as telas não mudam,
  mas a duração da revisão só fica certa depois de saber quem atende (meio dia aqui e
  mais trabalho na spec 005).

**Q4. De onde vem o limite de profissionais ativas antes da spec de assinatura, e qual
vale no teste de 30 dias.** O `planos.md` fixa o limite (Botão 1, Flor 3, Buquê 5, Jardim
sem limite) e a regra ("impede ativar mais uma; nada que já existe é desativado
sozinho"), mas a tabela de planos e a assinatura do salão são de outra spec, e o teste de
30 dias não diz qual limite vale.

- **Recomendação:** esta spec guarda só o necessário: a lista dos quatro planos com o
  limite de cada um (que o admin muda sem código, `planos.md` 3) e o plano escolhido por
  cada salão, que o admin define na aprovação (no beta, à mão: NEG-06). O limite vale
  desde o teste; enquanto o salão não tem plano definido, vale o do Botão. Cobrança,
  situação da assinatura e franquia de WhatsApp ficam na spec de assinatura, que estende
  o que existir.
- **Custo:** recomendado: cerca de 1 dia (os planos, o plano do salão, a regra e os
  testes). Sem limite até a spec de assinatura: zero agora, mas salões do beta podem
  passar do plano, e a regra "nada é desativado sozinho" deixa assim. Teste com limite do
  Jardim: o salão que escolher um plano menor no fim do teste fica acima do limite.

**Q5. Equipe: login, vínculo e quem edita o quê.**

- **Recomendação:**
  - a) **ligar a conta:** o convite de profissional da spec 001 aponta para um registro de
    profissional que a dona já criou. Ao aceitar (por e-mail) ou quando a dona confirma
    (por link), o registro fica ligado à conta. Uma conta liga a no máximo um registro por
    salão;
  - b) **desativar o vínculo** (spec 001) só tira o acesso: o registro continua na equipe,
    sem login, até a dona desativá-lo. Reativar o vínculo religa;
  - c) **quem edita:** a profissional com login edita o próprio perfil público (foto,
    especialidade, apresentação, portfólio) e lança as próprias ausências, sem aprovação
    da dona; gerência e recepção lança ausências de qualquer profissional ("vê e encaixa na
    agenda de todas", spec 001); o resto (serviços, preços, quem faz o quê, jornadas,
    horários e identidade) é só da dona (spec 001, FR-014);
  - d) **exclusão da conta** (spec 003): o registro perde a ligação e continua no salão,
    sem login, como dado do salão;
  - e) a pessoa de gerência e recepção que também atende ganha um registro de
    profissional ligado à conta, como a dona (a PER-04 só fala da dona; a spec 001 dá um
    papel por pessoa em cada salão).
- **Custo:** cada item é pequeno (horas). Desativar o registro junto com o vínculo: a
  agenda dela some na hora, inclusive quando a dona só queria tirar o acesso. Aprovação da
  dona para o perfil da profissional: uma situação "aguardando" e uma fila para a dona (1
  dia, sem tela no Negócios ainda).

**Q6. Jornada e feriados.** A seção 6 assume "turnos e escalas"; a arquitetura fala em
"escala (semana A/B)"; a EST-07 assume "feriados nacionais automáticos".

- **Recomendação:**
  - a) jornada semanal com uma ou mais faixas por dia (por exemplo, com pausa para o
    almoço), sem escala de semana A e B no MVP; trocas pontuais viram ausência;
  - b) a jornada de cada profissional nasce igual ao horário do salão e precisa caber
    dentro dele. Para atender fora (uma noiva às 6h), a dona amplia o horário do salão
    naquele dia da semana; uma abertura extra num dia só fica para depois;
  - c) feriados nacionais carregados e mantidos pela Horélia, com o salão fechado por
    padrão e a opção de abrir em cada um; feriado municipal e recesso, a dona lança como
    fechamento do salão.
- **Custo:** recomendado: zero além do previsto. Escala A/B: meio dia aqui e mais regra na
  spec 005. Jornada fora do horário do salão: zero aqui, mas o perfil pode dizer "Fechado"
  com horário livre para agendar. Feriado aberto por padrão: o salão que esquece de fechar
  recebe agendamento num dia em que não abre.

**Q7. "Atende a domicílio" e "atende em casa" são coisas diferentes.** A spec 001 tem o
tipo "atendimento em domicílio" e, no plano dela (Q2) e no `decisions.md` (6.1, "Endereço
de quem atende em casa"), esse tipo é tratado como a casa da profissional, onde a cliente
vai, com o endereço escondido até agendar. Já o filtro "Atende a domicílio" das telas
(CLI-13) é para lugares que vão até a casa da cliente. A MER-06 lista as duas coisas:
"studio ou casa da profissional" e "atendimento a domicílio".

- **Recomendação:** separar as duas coisas. O tipo da spec 001 passa a se chamar "atende
  em casa" (o endereço é a casa dela, com a regra de privacidade de sempre). "Vai até a
  cliente" vira uma marca que qualquer salão pode ligar, e é o que o filtro usa. O
  endereço da cliente para esse atendimento é combinado no recado do agendamento (spec
  005) ou pelo WhatsApp; área atendida e taxa de deslocamento ficam para depois.
- **Custo:** recomendado: uma marca, o filtro e um texto (meio dia), sem migration de
  nome (o código interno do tipo continua). Tirar o filtro das telas: zero aqui, e a CLI-13
  muda. Completo (área atendida, taxa, endereço da cliente no agendamento): de 3 a 5 dias
  entre esta spec e a 005, mais desenho.

**Q8. Fotos: autorização, moderação, conteúdo e limites.** O `CLAUDE.md` (13) pede foto de
cliente só com autorização registrada; a constitution (VII) põe "fotos de rosto" entre os
dados sensíveis, em tabelas restritas com registro de acesso; a arquitetura (11) prevê o
"portfólio autorizado" em mídia pública e "limites por plano"; o `planos.md` diz que, no
MVP, os planos só diferem em profissionais e WhatsApp.

- **Recomendação:**
  - a) **autorização:** quem publica uma foto em que aparece uma pessoa (portfólio, foto
    da profissional) declara que tem a autorização dela; a declaração fica guardada com
    quem declarou e quando. Foto publicada com autorização é pública por finalidade; foto
    de rosto sem autorização pública (antes e depois da ficha) não entra nesta spec e
    seguirá a regra restrita da constitution. Validar com o advogado.
    Decisão do dono em 26/11/2026: toda foto publicada (galeria, capa, foto do serviço,
    logo, foto da profissional e portfólio) leva a declaração, sem perguntar se aparece
    alguém;
  - b) **moderação no beta:** a foto aparece ao ser publicada; o admin pode tirar do ar
    qualquer foto ou serviço, com motivo, no histórico, e a dona vê o motivo;
  - c) **regras de conteúdo** (você aprova o texto): sem nudez nem partes íntimas, sem
    procedimento fora do escopo (harmonização e injetáveis), sem telefone, preço ou
    endereço escrito na foto, sem foto de outro salão ou de banco de imagens no portfólio;
  - d) **limites iguais em todos os planos:** galeria do salão até 12 fotos, portfólio até
    30 por profissional, uma foto por serviço; arquivo de até 15 MB, em JPEG, PNG, WebP ou
    HEIC;
  - e) **foto do portfólio sempre ligada a um serviço** que a profissional faz (6.1, "a
    confirmar na spec"). Se o serviço sair do ar, a foto continua, sem "Agendar este
    serviço".
- **Custo:** recomendado: a declaração e a moderação somam cerca de 1 dia. Moderação
  antes de publicar: uma situação "aguardando", e cada foto espera por você. Limites por
  plano: contradiz o `planos.md`. Foto sem serviço permitida: zero, e parte do portfólio
  não leva ao agendamento.

**Q9. O que o salão precisa ter para ir para análise, e a identidade mínima.** A spec 001
(FR-005) deixou para esta spec os nichos e o horário de funcionamento que a EST-01 exige.

- **Recomendação:**
  - a) para enviar para análise, além da spec 001: pelo menos um serviço ativo com uma
    profissional ativa que o faça (isso dá os nichos), horário de funcionamento com pelo
    menos um dia aberto, capa e cor do salão. Logo é opcional (entram as iniciais);
  - b) iniciais sugeridas a partir do nome (primeira letra da primeira e da última
    palavra) e editáveis pela dona, de 1 a 3 letras (o "BF" do Studio Bela Flor não sai do
    nome sozinho);
  - c) só aparece para a cliente o serviço ativo com pelo menos uma profissional ativa, e a
    profissional ativa com pelo menos um serviço ativo;
  - d) um salão aprovado que fica sem nenhum serviço que apareça para a cliente sai da
    busca e das listas até voltar a ter; pelo endereço dele, o perfil mostra o estado
    "sem serviços no momento".
- **Custo:** recomendado: quatro chaves a mais na lista do que falta (spec 001) e as regras
  de leitura (meio dia). Cor com padrão (ameixa) em vez de obrigatória: zero, mas o salão
  pode ficar com cara de Horélia.

**Q10. Regras da busca que as telas não fixam.**

- **Recomendação:**
  - a) **sem localização** (permissão negada ou desligada): a referência é o centro da
    cidade do lançamento, Santo Antônio da Platina (MER-01); o cartão esconde a distância;
    "Mais perto" e "Distância de você" ficam desligados, com o convite para ligar a
    localização;
  - b) **faixa de preço e "Menor preço":** com texto que encontra serviços, valem os
    serviços encontrados; sem texto, o serviço mais barato do salão. Serviço "sob
    avaliação" não entra na conta, e o fim da faixa (R$ 300,00) vale como "ou mais";
  - c) **relevância:** combina o quanto o texto bate e a distância; a disponibilidade
    (spec 005) e a nota (spec de avaliações) entram nos pesos quando existirem. Plano pago
    nunca muda a ordem (arquitetura 10, NEG-12);
  - d) **"Melhor avaliados" sem avaliações:** ordena como "Mais perto" até a spec de
    avaliações.
- **Custo:** recomendado: zero além do previsto. Escolher a cidade na mão (lista das
  cidades com salões): cerca de 1 dia, mais uma tela.

**Q11. O mapa de verdade entra nesta spec?** O mapa dentro do app é MVP (6.1), e a spec 002
deixou o mapa ilustrado "até a spec do Descobrir". O mapa real pede um pacote novo (ADR),
uma conta de faturamento no Google Cloud e chaves por plataforma.

- **Recomendação:** sim, como história P3 (US-030), com o ADR do pacote de mapa. Se a conta
  do Google Cloud não estiver pronta quando a história chegar, ela fica para depois e, com
  dados reais, a alternância Lista e Mapa fica desligada: o mapa ilustrado com salões
  reais mostraria ruas que não existem.
- **Custo:** recomendado: cerca de 2 dias, mais a sua configuração do Google Cloud (o
  crédito mensal gratuito deve cobrir o beta; conferir na hora). Spec própria depois:
  zero agora, e o Descobrir fica sem mapa com dados reais.

**Q12. Entre a spec 004 e a 005, e salões de teste na nuvem.** Com o catálogo real e a
agenda ainda de demonstração, agendar um salão real usaria horários inventados.

- **Recomendação:**
  - a) uma chave (flag, constitution VIII) liga o catálogo real. Ligada só nos builds
    `dev` e `stg` até a spec 005 ficar pronta; nesses builds, "Agendar" num salão real
    mostra "Em breve". Com a 005 pronta, a chave liga para todos, e os dados de
    demonstração do catálogo saem do app (a spec 002, FR-010, já pede que não cheguem às
    lojas);
  - b) salões de teste no projeto da nuvem são aceitos enquanto o app não estiver com
    clientes de fora, criados pela importação (Q1), com nome que deixa claro que são de
    teste, e encerrados (spec 001) antes da primeira cliente de fora. Nunca vão para o
    projeto de produção (Q23 do `decisions.md`).
- **Custo:** recomendado: a chave e o estado "Em breve" (meio dia). Entregar a 004 e a 005
  juntas: zero de chave, e você só vê dados reais quando as duas estiverem prontas. Salões
  de teste só no banco local: zero, e o app no seu celular (que usa a nuvem) fica vazio até
  o primeiro salão-piloto.

## User Scenarios & Testing *(mandatory)*

As histórias US-021 a US-025 e US-029 são provadas por testes automatizados do banco,
agindo como cada tipo de pessoa (dona, gerência e recepção, profissional, cliente,
visitante, admin e suporte), como na spec 001. As histórias US-026 a US-028 e US-030 são
provadas no app da cliente com dados reais na nuvem, além dos testes de cada camada. Os
casos de borda de fluxo do `WORKFLOW.md` (4.5) valem para toda tela desta spec.

### User Story 1 - A dona monta o catálogo de serviços (Priority: P1) · US-021

A dona cadastra os serviços do salão: cada um num nicho e num tipo de serviço da Horélia,
com o nome que ela quiser, o modo de preço, a duração, as opções obrigatórias (como o
comprimento do cabelo), os adicionais, o aviso "Antes de vir", a foto e a ordem em que
aparecem. Pode pausar e excluir. Tudo passa pelas regras do banco, seja qual for o caminho
de entrada (Q1).

**Why this priority**: sem serviço não há o que buscar nem agendar, e é o dado que a spec
005 mais usa.

**Independent Test**: num salão de teste, cadastrar um serviço de cada modo de preço, um com
opções e adicionais, pausar e excluir, conferindo cada recusa, agindo como cada tipo de
pessoa.

**Acceptance Scenarios**:

1. **Dado** a dona do Salão A, **Quando** cadastra um serviço com nicho, tipo de serviço,
   nome, preço fixo e duração, **Então** o serviço fica ativo, na categoria do nicho, no fim
   da ordem dessa categoria.
2. **Dado** um serviço "a partir de", **Quando** a cliente vê o cartão, **Então** vê "a
   partir de" com o preço informado.
3. **Dado** um serviço "sob avaliação", **Quando** a dona salva sem preço, **Então** é
   aceito, com a duração obrigatória, e o cartão mostra "sob avaliação" no lugar do preço.
4. **Dado** um serviço com opções, **Quando** a dona salva com menos de duas opções, ou com
   uma opção sem nome, duração ou preço, **Então** é recusado, dizendo o que falta.
5. **Dado** um serviço com opções de preços diferentes, **Quando** a cliente vê o cartão,
   **Então** vê o menor preço com "a partir de"; no detalhe, nenhuma opção vem marcada e o
   botão fica desligado até ela escolher (decisão "Serviço com escolha obrigatória").
6. **Dado** um serviço com a opção "Médio" (2h30, R$ 220,00) e o adicional "Hidratação"
   (20 min, R$ 40,00), **Quando** a cliente escolhe os dois, **Então** vê 2h50 e R$ 260,00.
7. **Dado** um serviço ativo, **Quando** a dona pausa, **Então** ele some do app da cliente
   na próxima leitura; **Quando** reativa, volta no mesmo lugar da ordem.
8. **Dado** um serviço, **Quando** a dona exclui, **Então** ele some de vez do app da
   cliente e não pode ser reativado.
9. **Dado** uma pessoa de gerência e recepção ou uma profissional, **Quando** tenta criar,
   mudar o preço, pausar ou excluir um serviço, **Então** é recusada (spec 001, FR-014).
10. **Dado** qualquer pessoa, **Quando** procura um nicho ou tipo para harmonização facial
    ou injetáveis, **Então** não encontra (VIS-04); um serviço desses cadastrado com outro
    nome pode ser tirado do ar pelo admin (US-028).

---

### User Story 2 - A dona monta a equipe e diz quem faz o quê, dentro do plano (Priority: P1) · US-022

A dona cadastra quem atende, com ou sem login (PER-06), com nome, foto, especialidade e
apresentação, e marca os serviços que cada uma faz. Ela mesma pode ser uma das
profissionais (PER-04). O número de profissionais ativas nunca passa do limite do plano do
salão.

**Why this priority**: sem profissional não há quem atenda; o limite de profissionais é
uma das duas coisas que separam os planos (NEG-02).

**Independent Test**: num salão de teste no plano Flor, cadastrar três profissionais,
tentar a quarta, ligar uma à conta por convite, desativar o vínculo dela e conferir cada
efeito, agindo como cada tipo de pessoa.

**Acceptance Scenarios**:

1. **Dado** a dona, **Quando** cadastra uma profissional sem login com o nome de exibição,
   **Então** ela fica ativa na equipe, sem acesso a nada, e conta para o limite do plano.
2. **Dado** uma profissional, **Quando** a dona marca os serviços que ela faz, **Então** a
   profissional aparece só nesses serviços na escolha de quem atende (spec 005) e na
   equipe do salão.
3. **Dado** o salão no limite do plano (3 ativas no Flor), **Quando** a dona tenta ativar
   mais uma, **Então** é recusada com um código que o app traduz, sugerindo o plano
   seguinte, e nada do que existe muda (`planos.md`).
4. **Dado** um salão que passou para um plano com limite menor do que o número de
   profissionais ativas, **Quando** o plano muda, **Então** ninguém é desativado sozinho, e
   ativar outra só volta a ser possível abaixo do limite.
5. **Dado** a dona que também atende, **Quando** cria o próprio registro de profissional,
   **Então** ele fica ligado à conta dela e conta para o limite (no Botão, ela ocupa a
   única vaga).
6. **Dado** um convite de profissional (spec 001) que aponta para um registro sem login,
   **Quando** a pessoa aceita por e-mail, ou a dona confirma o aceite por link, **Então** o
   registro fica ligado à conta dela (Q5).
7. **Dado** uma profissional com login, **Quando** o vínculo dela é desativado, **Então**
   ela perde o acesso na hora, e o registro continua na equipe, sem login, até a dona
   desativá-lo (Q5).
8. **Dado** uma profissional desativada, **Quando** a cliente abre o salão, **Então** ela não
   aparece na equipe, na escolha de quem atende nem no portfólio; o registro fica guardado.
9. **Dado** uma profissional com login, **Quando** edita a própria foto, especialidade,
   apresentação ou portfólio, **Então** a mudança é aceita sem aprovação da dona; **Quando**
   tenta mudar serviços, preços ou o registro de outra profissional, **Então** é recusada
   (Q5).
10. **Dado** uma pessoa que atende no Salão A e no Salão B, **Quando** cada dona cadastra a
    profissional, **Então** há um registro em cada salão, e nenhum dos dois vê o registro,
    a jornada ou as ausências que o outro tem dela (PER-03).

---

### User Story 3 - Horários do salão, jornadas, folgas e ausências (Priority: P1) · US-023

A dona diz quando o salão abre e quando cada profissional atende. A equipe lança folgas,
férias e bloqueios. A cliente vê o horário de funcionamento e se o lugar está aberto
agora; a spec 005 usa tudo isso para calcular os horários livres.

**Why this priority**: o horário de funcionamento é exigido para o salão ir para análise
(EST-01), e sem jornada não existe horário livre na spec 005.

**Independent Test**: num salão de teste, definir o horário com pausa de almoço, um
feriado, um recesso e a folga de uma profissional, e conferir o "Aberto agora" e as
recusas em horários de vários fusos, com o relógio controlado.

**Acceptance Scenarios**:

1. **Dado** o salão aberto de segunda a sábado das 9h às 19h e fechado no domingo,
   **Quando** a cliente abre a aba Sobre numa quarta às 10h no fuso do salão, **Então** vê
   "Hoje, quarta · 09:00 às 19:00 · Aberto", calculado no fuso do salão e não no do
   aparelho.
2. **Dado** um dia com duas faixas (9h às 12h e 13h às 18h), **Quando** são 12h30 no fuso
   do salão, **Então** o salão aparece fechado e "abre às 13:00".
3. **Dado** faixas sobrepostas, invertidas ou que passam da meia-noite, **Quando** a dona
   salva, **Então** é recusado.
4. **Dado** uma profissional nova, **Quando** é cadastrada, **Então** a jornada dela nasce
   igual ao horário do salão; **Quando** a dona define uma jornada fora do horário do
   salão, **Então** é recusada (Q6).
5. **Dado** um feriado nacional, **Quando** chega o dia, **Então** o salão aparece fechado,
   a menos que a dona tenha escolhido abrir nele (Q6).
6. **Dado** um recesso de 24/12 a 02/01, **Quando** a dona cadastra, **Então** o salão
   aparece fechado nesses dias.
7. **Dado** uma profissional com login, **Quando** ela lança uma folga ou um bloqueio para
   si, ou a dona ou a gerência e recepção lançam para ela, **Então** a ausência fica
   guardada com o motivo interno; **Quando** ela tenta lançar para outra, **Então** é
   recusada (Q5).
8. **Dado** uma ausência com motivo, **Quando** uma cliente ou um visitante consulta
   qualquer coisa do salão, **Então** não vê a ausência nem o motivo.
9. **Dado** uma mudança de horário, jornada, fechamento ou ausência, **Quando** é salva,
   **Então** vale dali em diante para os horários livres (spec 005); nenhum agendamento
   marcado é mudado por esta spec.

---

### User Story 4 - Cada salão só mexe no próprio catálogo; o público só vê o que é público (Priority: P1) · US-024

Dona, gerência e recepção e profissional veem e mudam só o catálogo, a equipe, os horários,
as ausências e as fotos do próprio salão, dentro do papel. Visitantes e clientes veem só
salões aprovados e só os dados públicos.

**Why this priority**: é o princípio I da constitution, e o catálogo é a parte do banco que
mais aparece para o público.

**Independent Test**: com Salão A e Salão B, uma pessoa de cada papel em cada um, um salão
em cada situação e um do tipo "atende em casa", cada pessoa tenta ler e mudar os dados do
outro salão, e o visitante consulta tudo; toda tentativa indevida é recusada.

**Acceptance Scenarios**:

1. **Dado** a dona do Salão A, **Quando** consulta serviços, profissionais, jornadas,
   ausências ou fotos, **Então** vê os do Salão A e, do Salão B, só o que é público.
2. **Dado** a dona do Salão A, **Quando** tenta criar, mudar ou apagar qualquer dado do
   Salão B, inclusive enviar ou apagar um arquivo de foto, **Então** é recusada e nada muda
   no B.
3. **Dado** um salão aprovado e listado, **Quando** um visitante consulta, **Então** vê os
   serviços e as profissionais que aparecem para a cliente (FR-041), o horário do salão, a
   identidade, as fotos e o perfil público, e nunca a conta ligada a uma profissional, as
   jornadas, as ausências, as declarações de autorização nem as notas de moderação.
4. **Dado** um salão em rascunho, em análise, suspenso ou encerrado, **Quando** um visitante
   consulta o catálogo dele, **Então** nada aparece; um salão aprovado e não listado aparece
   só para quem abre pelo endereço dele (spec 001, FR-011).
5. **Dado** um salão do tipo "atende em casa" (Q7), **Quando** um visitante consulta,
   **Então** vê só bairro e cidade e um ponto arredondado para cerca de 1 km, também na
   distância da busca, e nunca a rua e o número.
6. **Dado** uma pessoa com vínculo desativado no Salão A, **Quando** tenta ler ou mudar
   dados internos do A, **Então** é tratada como quem não tem vínculo.
7. **Dado** o suporte com acesso aberto ao Salão A (spec 001), **Quando** consulta o
   catálogo, **Então** lê tudo do A e não consegue mudar nada.
8. **Dado** um salão encerrado, **Quando** qualquer pessoa tenta mudar o catálogo dele,
   **Então** é recusada.

---

### User Story 5 - Os primeiros salões entram com o catálogo completo (Priority: P1) · US-025 · Q1

Enquanto o app Negócios não tem a configuração do salão, a dona preenche um modelo de
planilha da Horélia e manda as fotos, e o admin importa. A importação passa pelas mesmas
regras das histórias US-021 a US-023 e fica no histórico. Na Fase 4, a dona passa a
editar sozinha pelo Negócios, com as mesmas regras.

**Why this priority**: sem um caminho de entrada, nenhum dado real chega ao app da
cliente.

**Independent Test**: importar a planilha de um salão de teste com 30 serviços, 5
profissionais e 40 fotos; importar de novo com correções; importar uma com erros; conferir
o histórico e o perfil pelo endereço no app da cliente.

**Acceptance Scenarios**:

1. **Dado** uma planilha completa e a dona com conta na Horélia (spec 003), **Quando** o
   admin importa, **Então** o salão nasce com ela como dona ativa, com serviços, equipe,
   quem faz o quê, horários e fotos, e a importação fica no histórico do salão.
2. **Dado** uma planilha com erro (preço vazio num serviço de preço fixo, profissionais
   acima do limite do plano, horário inválido), **Quando** o admin importa, **Então** nada é
   gravado, e o resultado diz a linha e o motivo de cada erro.
3. **Dado** um salão já importado, **Quando** o admin importa a planilha corrigida,
   **Então** o que já existe é atualizado, nada é duplicado, e o que saiu da planilha fica
   pausado, não excluído.
4. **Dado** uma pessoa que não é admin, inclusive a dona, **Quando** tenta importar,
   **Então** é recusada.
5. **Dado** o salão importado e aprovado sem aparecer na busca, **Quando** a dona confere o
   perfil pelo endereço dele no app da cliente e confirma, **Então** o admin liga
   "aparecer na busca" em nome dela, e isso fica no histórico.
6. **Dado** a dona sem conta na Horélia, **Quando** o admin importa, **Então** a importação
   é recusada, pedindo que ela entre no app antes.

---

### User Story 6 - A cliente encontra salões de verdade no Início e no Descobrir (Priority: P2) · US-026

A cliente, com ou sem conta, vê no Início os nichos e os salões perto dela, e no Descobrir
busca por serviço ou lugar, usa filtros e sugestões, com os salões reais.

**Why this priority**: é a vitrine do marketplace, mas depende das histórias US-021 a
US-025 para ter o que mostrar.

**Independent Test**: com salões de teste na nuvem, buscar por tipo de serviço, por nome do
salão, sem acento e com um erro de digitação, aplicar cada filtro e cada ordem, negar a
localização e provocar sem internet e erro.

**Acceptance Scenarios**:

1. **Dado** salões aprovados e listados perto da cliente, **Quando** ela abre o Início,
   **Então** vê os nichos que esses salões oferecem, na ordem da Horélia, e "Perto de você"
   com os salões do mais perto ao mais longe.
2. **Dado** o Descobrir em lista, **Quando** abre, **Então** vê os salões listados, com o
   total e a cidade de referência; cada cartão tem capa, nome, nichos, distância, sem nota
   enquanto não houver avaliações e sem próximo horário até a spec 005.
3. **Dado** a busca "progressiva", "estetica" (sem acento) ou "manicuri" (um erro de
   digitação), **Quando** a cliente busca, **Então** encontra os salões com serviços daquele
   tipo, nome ou nicho, e os salões com aquele nome.
4. **Dado** "es" digitado, **Quando** a cliente espera as sugestões, **Então** vê os tipos de
   serviço que têm uma palavra começando com "es", com o número de salões que os oferecem,
   os salões com nome assim e as buscas recentes, guardadas só no aparelho dela.
5. **Dado** os filtros de distância, faixa de preço, "Atende a domicílio", "Acessível para
   cadeira de rodas" e "Aberto agora", **Quando** a cliente aplica, **Então** só sobram os
   salões que atendem a todos, e o botão diz quantos ("Ver 8 lugares").
6. **Dado** a ordem "Mais perto", "Menor preço" ou "Relevância", **Quando** a cliente escolhe,
   **Então** a lista segue a regra da Q10; "Melhor avaliados" ordena como "Mais perto" até a
   spec de avaliações.
7. **Dado** uma busca sem resultado, **Quando** termina, **Então** a cliente vê a CLI-15b com
   outras buscas que têm resultado perto dela.
8. **Dado** a internet caída ou um erro do servidor, **Quando** a busca falha, **Então** a
   cliente vê a CLI-15c ou a CLI-15d, com tentar de novo, e nunca "sem resultado".
9. **Dado** a localização negada, **Quando** a cliente abre o Descobrir, **Então** a busca
   usa a cidade do lançamento, os cartões não mostram distância, e "Mais perto" e
   "Distância de você" ficam desligados, com o convite para ligar a localização (Q10).

---

### User Story 7 - A cliente vê o perfil do lugar e da profissional de verdade (Priority: P2) · US-027

A cliente abre um salão e vê os serviços, o detalhe de cada um, a equipe, a página e o
portfólio de cada profissional e a aba Sobre, com os dados reais e a identidade do salão.

**Why this priority**: é onde a cliente decide agendar; depende da busca para chegar e das
histórias US-021 a US-023 para ter conteúdo.

**Independent Test**: abrir pelo endereço um salão de teste com cada tipo de serviço e
cada estado vazio, passar por todas as abas, pelos detalhes e pelas fotos, e abrir links
de salão, serviço, profissional e foto que não valem mais.

**Acceptance Scenarios**:

1. **Dado** um salão aprovado, **Quando** a cliente abre o perfil, **Então** vê no topo a
   capa, o logo (ou as iniciais) com anel na cor do salão, o nome e a frase; logo abaixo,
   os nichos, a distância, "Aberto · fecha às 19:00" e "Como chegar", menos em quem atende
   em casa (FR-047).
2. **Dado** a aba Serviços, **Quando** a cliente rola, **Então** vê as categorias (nichos) e
   os serviços na ordem da dona, cada um com foto (ou a imagem do nicho), duração e preço;
   no detalhe, as opções, os adicionais e o "Antes de vir".
3. **Dado** a aba Equipe, **Quando** a cliente abre, **Então** vê as profissionais na ordem
   da dona, com foto (ou iniciais) e anel na cor do salão, especialidade e três fotos do
   portfólio; o próximo horário fica vazio até a spec 005.
4. **Dado** a página de uma profissional, **Quando** a cliente toca numa foto do portfólio,
   **Então** vê a foto grande com o serviço, a duração e o preço, e "Agendar este serviço"
   leva ao agendamento com o serviço e a profissional escolhidos (decisão "Agendar com a
   profissional já escolhida"); até a spec 005, mostra "Em breve" (FR-050).
5. **Dado** a aba Sobre, **Quando** a cliente rola, **Então** vê a descrição, o horário de
   hoje e de todos os dias, o endereço (ou bairro e cidade), o link discreto do WhatsApp,
   o Instagram, as comodidades, as formas de pagamento no salão e, quando a spec 005
   existir, os combinados do salão.
6. **Dado** um salão sem avaliações (todos, até a spec de avaliações), **Quando** a cliente
   abre a aba Avaliações, **Então** vê o estado vazio (CLI-24 vazio).
7. **Dado** um link para um salão que não está aprovado, um serviço pausado ou excluído,
   uma profissional desativada ou uma foto tirada do ar, **Quando** a cliente abre,
   **Então** vê um estado claro com saída (para o perfil do salão, quando ele existe),
   nunca uma tela quebrada (regra 15).
8. **Dado** a cliente com serviços escolhidos na aba Serviços, **Quando** o salão muda o
   preço ou pausa um deles antes de ela confirmar, **Então** a spec 005 confere de novo ao
   agendar; esta spec mostra o que valia na última leitura.

---

### User Story 8 - Identidade do salão e fotos, com autorização e moderação (Priority: P2) · US-028

O salão escolhe logo, capa, cor e frase (DS-02), escreve a descrição, monta a galeria e
publica as fotos dos serviços, da equipe e do portfólio. Quem publica foto com pessoa
declara a autorização. O admin pode tirar do ar o que fere as regras.

**Why this priority**: o salão ter cara própria é decisão do dono (EST-05), mas o perfil
funciona com o mínimo (capa e cor) enquanto o resto chega.

**Independent Test**: publicar e tirar do ar uma foto de cada tipo, tentar uma cor sem
leitura, um arquivo grande demais e uma foto com pessoa sem a declaração, e conferir o que
o público vê em cada passo.

**Acceptance Scenarios**:

1. **Dado** uma cor sem leitura sobre o fundo claro, **Quando** a dona escolhe numa tela,
   **Então** a tela escurece o tom até dar leitura e mostra o resultado antes de salvar
   (DS-02); na importação, a cor é recusada com a sugestão do tom que passa. O banco só
   aceita a cor que passa o contraste (spec 001).
2. **Dado** a frase com mais de 80 caracteres, **Quando** a dona salva, **Então** é recusada
   (decisão de 23/11/2026).
3. **Dado** um salão sem logo, **Quando** a cliente abre o perfil, **Então** vê as iniciais
   escolhidas pela dona, na cor do salão sobre branco (Q9).
4. **Dado** a galeria, **Quando** a dona muda a ordem, **Então** o app da cliente mostra
   nessa ordem, com a capa primeiro.
5. **Dado** um arquivo em formato não aceito, maior que o limite ou além da quantidade
   (Q8), **Quando** é enviado, **Então** é recusado com o motivo; numa tela, o resto do que
   foi preenchido continua lá (regra 13); na importação, nada é gravado e o resultado
   aponta a foto.
6. **Dado** qualquer foto (galeria, capa, logo, serviço, profissional ou portfólio),
   **Quando** quem publica não declara a autorização de quem aparece, **Então** a foto não
   é publicada (Q8; decisão do dono em 26/11/2026: toda foto publicada).
7. **Dado** uma foto ou um serviço contra as regras de conteúdo, **Quando** o admin tira do
   ar com motivo, **Então** some do app da cliente, a dona vê o motivo, e a ação fica no
   histórico; **Quando** o admin devolve, volta a aparecer.
8. **Dado** uma foto apagada pelo salão ou tirada do ar, **Quando** alguém usa o endereço
   antigo do arquivo, **Então** ele deixa de abrir em até 24 horas.

---

### User Story 9 - Nichos e tipos de serviço da Horélia (Priority: P3) · US-029

A Horélia mantém a lista fixa de nichos e os tipos de serviço de cada um, que os salões
usam e a busca entende.

**Why this priority**: a lista inicial nasce com a spec e já basta para o beta; manter a
lista pelo admin é o que vem depois.

**Independent Test**: conferir os 15 nichos e os tipos iniciais, criar e desativar um tipo
como admin e tentar o mesmo como dona.

**Acceptance Scenarios**:

1. **Dado** o banco novo, **Quando** é consultado, **Então** tem os 15 nichos da VIS-04, com
   nome, imagem e ordem, e nenhum de harmonização ou injetáveis.
2. **Dado** cada nicho, **Quando** é consultado, **Então** tem os tipos iniciais aprovados,
   com sinônimos para a busca e um "Outro" (Q2).
3. **Dado** o admin, **Quando** cria, renomeia, reordena ou desativa um tipo, **Então** a
   mudança vale para os salões; desativar impede serviços novos naquele tipo, sem mexer nos
   que já existem.
4. **Dado** qualquer pessoa que não é admin, **Quando** tenta mudar nichos ou tipos,
   **Então** é recusada.
5. **Dado** um visitante, **Quando** consulta, **Então** lê os nichos e os tipos ativos.

---

### User Story 10 - Mapa de verdade no Descobrir (Priority: P3) · US-030 · Q11

A cliente troca a lista pelo mapa e vê os salões da busca nos lugares reais.

**Why this priority**: o mapa é MVP (6.1), mas a lista já resolve a busca; depende da
configuração do Google Cloud pelo dono.

**Independent Test**: com salões de teste em pontos conhecidos, abrir o mapa com e sem
localização, tocar nos marcadores, usar "Buscar nesta área" e conferir o ponto arredondado
de quem atende em casa.

**Acceptance Scenarios**:

1. **Dado** uma busca com resultados, **Quando** a cliente troca para o mapa, **Então** vê os
   mesmos salões, com os mesmos filtros, nos lugares reais; o marcador tocado fica em
   ameixa e o cartão dele aparece embaixo (`padroes-ux.md`, 6).
2. **Dado** o mapa movido, **Quando** a cliente toca em "Buscar nesta área", **Então** a
   busca é refeita na área visível.
3. **Dado** um salão do tipo "atende em casa", **Quando** aparece no mapa, **Então** está no
   ponto arredondado, nunca no endereço.
4. **Dado** o mapa sem configuração (chave ou conta do Google Cloud), **Quando** o app usa
   dados reais, **Então** a alternância Lista e Mapa fica desligada (Q11).

---

### Edge Cases

- **Salão aprovado que fica sem nada para mostrar:** sai da busca e das listas até voltar a
  ter um serviço que apareça; pelo endereço, o perfil mostra "sem serviços no momento"
  (Q9).
- **Serviço sem profissional ativa e profissional sem serviço ativo:** não aparecem para a
  cliente (Q9).
- **Foto do portfólio cujo serviço saiu do ar ou que a profissional deixou de fazer:** a
  foto continua, sem "Agendar este serviço".
- **Tipo de serviço desativado pela Horélia:** os serviços que já usam o tipo continuam; o
  salão só não cria serviço novo nele.
- **Mesmo nome de serviço no mesmo nicho do salão:** recusado, para a cliente não ver dois
  "Corte" iguais; em nichos diferentes, aceito.
- **Salão que muda de fuso:** os horários continuam no relógio local (9h continua 9h no fuso
  novo); a conversão segue o fuso IANA do salão (ADR-0016).
- **Profissional que atende em dois salões com jornadas que se cruzam:** aceito aqui, porque
  nenhum salão vê a jornada do outro; a agenda unificada da spec 005 impede dois
  atendimentos ao mesmo tempo (PER-03, ADR-0006).
- **Duas pessoas editando o mesmo perfil** (a dona e a profissional): vale a última gravação.
- **Endereço do salão trocado** (spec 001, Q3): o link antigo deixa de funcionar e mostra o
  estado de não encontrado.
- **Foto que não carrega na tela:** aparece o fundo neutro do esqueleto (DS-01), sem
  ícone de erro sobre o conteúdo.
- **Salão listado em outra cidade:** aparece pela distância; o app não trava por cidade
  (MER-01).
- **Profissional que exclui a conta** (spec 003): o registro perde a ligação e continua no
  salão, sem login (Q5).
- **Salão encerrado pela dona:** o catálogo fica guardado, somente leitura, e some para o
  público (spec 001).
- **Salão suspenso:** o catálogo some para o público; a equipe continua lendo (spec 001).
- **Importação no meio de uma consulta da cliente:** a cliente vê o catálogo de antes ou o de
  depois, nunca metade de cada (a importação grava tudo de uma vez).
- **Ausência lançada sobre um horário já marcado:** quem decide é a spec 005; esta spec não
  recusa por causa da agenda.

## Requirements *(mandatory)*

### Functional Requirements

**Taxonomia da Horélia** (US-029, EP-03)

- **FR-001**: A Horélia DEVE manter a lista fixa de nichos do lançamento (os 15 da VIS-04),
  cada um com nome, imagem e ordem. Harmonização facial e injetáveis NÃO DEVEM existir como
  nicho nem como tipo de serviço, e os termos vetados (data-model.md) NÃO DEVEM ser gravados
  em serviço, profissional nem no nome, na descrição ou na frase do salão. Decisões do dono
  em 26/11/2026: "preenchimento de sobrancelha(s)" (design com henna ou lápis) é permitido,
  com a palavra de sobrancelha ou "henna" em qualquer ordem no mesmo campo;
  "preenchimento" sozinho ou com lábio ou rosto e "botulínica" continuam vetados; o nome do
  salão também passa pelo veto.
- **FR-002**: Cada nicho DEVE ter tipos de serviço da Horélia, com sinônimos para a busca e
  um tipo "Outro" (Q2b). A lista inicial é aprovada pelo dono antes do plano.
- **FR-003**: Só o admin DEVE criar, renomear, ordenar e desativar nichos e tipos.
  Desativar um tipo impede serviços novos nele e não muda os que já existem.

**Serviços** (US-021, EP-04)

- **FR-004**: Todo serviço DEVE pertencer a um salão, a um nicho e a um tipo de serviço
  desse nicho, e ter o nome dado pelo salão (taxonomia híbrida, Q2). O mesmo nome não se
  repete no mesmo nicho do salão.
- **FR-005**: Todo serviço DEVE ter um modo de preço: fixo, a partir de ou sob avaliação.
  Fixo e a partir de exigem preço em centavos maior que zero; sob avaliação não tem preço
  nem opções. A duração é sempre obrigatória.
- **FR-006**: Um serviço PODE ter opções, das quais a cliente escolhe exatamente uma: pelo
  menos duas, cada uma com nome, duração e preço, e uma pergunta que as apresenta ("Escolha
  o comprimento"). Com opções, o serviço vale o preço e a duração da opção escolhida, e o
  cartão mostra o menor preço com "a partir de" quando as opções têm preços diferentes.
- **FR-007**: Um serviço PODE ter adicionais opcionais, cada um com nome, duração a mais e
  preço a mais (zero ou mais). A cliente escolhe qualquer combinação; a duração e o preço
  da escolha são os da opção (ou do serviço) mais os dos adicionais.
- **FR-008**: Um serviço PODE ter descrição, aviso "Antes de vir", foto (Q8d), intervalo de
  limpeza depois do atendimento (em minutos, não mostrado à cliente, usado pela spec 005)
  e ciclo de manutenção em dias (usado pelo lembrete do Início, em outra spec).
- **FR-009**: Preço e duração DEVEM ser os mesmos para qualquer profissional que faça o
  serviço (Q3).
- **FR-010**: Um serviço DEVE estar ativo, pausado ou excluído. Pausado some do app da
  cliente e volta ao reativar; excluído some de vez, não volta e continua guardado para o
  que já foi agendado com ele (exclusão lógica, `CLAUDE.md` seção 7).
- **FR-011**: A dona DEVE poder ordenar as categorias (nichos) do salão e os serviços dentro
  de cada uma; o app da cliente mostra nessa ordem.
- **FR-012**: Serviço sem foto DEVE aparecer com a imagem do nicho dele.

**Equipe** (US-022, EP-04)

- **FR-013**: A dona DEVE poder cadastrar profissionais com ou sem login (PER-06), com nome
  de exibição, foto (sem foto, entram as iniciais), especialidade curta ("Cabeleireira · cor
  e cachos"), especialidade longa para a página dela, apresentação e situação (ativa ou
  desativada).
- **FR-014**: A dona DEVE marcar os serviços que cada profissional faz; um serviço pode ter
  várias profissionais.
- **FR-015**: A dona ou a pessoa de gerência e recepção que também atende DEVE poder ter
  um registro de profissional ligado à própria conta (PER-04, Q5e). Uma conta liga a no
  máximo um registro por salão, e um registro a no máximo uma conta.
- **FR-016**: O convite de profissional da spec 001 DEVE apontar para um registro de
  profissional; ao virar vínculo ativo (aceite por e-mail ou confirmação da dona no link),
  o registro fica ligado à conta (Q5a).
- **FR-017**: Desativar o vínculo DEVE tirar só o acesso; o registro continua na equipe,
  sem login, até a dona desativá-lo, e reativar o vínculo religa (Q5b). A exclusão da conta
  (spec 003) DEVE desligar o registro da conta e mantê-lo no salão (Q5d).
- **FR-018**: O número de profissionais ativas de um salão (com ou sem login, contando a
  dona que atende) NÃO DEVE passar do limite do plano do salão. Ativar além do limite DEVE
  ser recusado com um código que o app traduz e que leva ao plano seguinte. Mudar para um
  plano menor NUNCA DEVE desativar ninguém; só impede ativar até ficar abaixo do limite
  (`planos.md`).
- **FR-019**: Os quatro planos e o limite de cada um DEVEM ser editáveis pelo admin sem
  mudar código, e o plano de cada salão DEVE ser definido pelo admin, valendo desde o teste
  de 30 dias; sem plano definido, vale o limite do Botão (Q4).
- **FR-020**: Profissional desativada DEVE sumir do app da cliente (equipe, escolha de quem
  atende, portfólio); o registro fica guardado.
- **FR-021**: Quem edita o quê (Q5c): a dona, tudo desta spec no próprio salão; a
  profissional com login, o próprio perfil público (foto, especialidades, apresentação,
  portfólio) e as próprias ausências; a gerência e recepção, as ausências de qualquer
  profissional. Serviços, preços, quem faz o quê, jornadas, horários e identidade são só da
  dona (spec 001, FR-014).
- **FR-022**: Uma pessoa que atende em dois salões DEVE ter um registro em cada, e nenhum
  salão DEVE ver o registro, a jornada nem as ausências que o outro tem dela (PER-03).

**Horários e ausências** (US-023, EP-04)

- **FR-023**: O salão DEVE ter horário de funcionamento por dia da semana, com uma ou mais
  faixas por dia ou o dia fechado, em horário local do fuso do salão (spec 001). As faixas
  de um dia não se sobrepõem, terminam depois de começar e não passam da meia-noite.
- **FR-024**: Cada profissional DEVE ter jornada por dia da semana no salão, nas mesmas
  regras de faixa; nasce igual ao horário do salão e cabe dentro dele, sem escala de
  semana A e B (Q6a, Q6b).
- **FR-025**: A dona DEVE poder lançar fechamentos do salão inteiro (recesso, feriado
  municipal) por dia ou período.
- **FR-026**: Os feriados nacionais DEVEM ser carregados e mantidos pela Horélia; em cada
  um, o salão fica fechado, a menos que a dona escolha abrir (Q6c, EST-07).
- **FR-027**: Ausências de profissional (folga, férias, bloqueio ou outra) DEVEM ter início
  e fim (dia inteiro ou horas) e um motivo interno opcional; quem lança segue o FR-021.
- **FR-028**: O "Aberto agora", o horário de hoje e o "fecha às" DEVEM considerar faixas,
  fechamentos e feriados, no fuso do salão e nunca no fuso do aparelho (`CLAUDE.md` seção
  6, regra 7). O filtro "Aberto agora" da busca usa a hora do servidor.
- **FR-029**: Mudanças de horário, jornada, fechamento e ausência DEVEM valer para os
  horários livres dali em diante; esta spec NÃO DEVE mudar nem recusar nada por causa de
  agendamento marcado (spec 005).

**Identidade, perfil público e fotos** (US-028, EP-04)

- **FR-030**: O perfil público do salão DEVE ter, além do que a spec 001 guarda: descrição,
  Instagram (nome de usuário), comodidades da lista da Horélia (Wi-Fi, café,
  estacionamento, acessível, espaço para crianças e sala reservada; as duas últimas por
  decisão do dono em 26/11/2026, sem filtro na busca) e formas de pagamento no salão (Pix, cartão, dinheiro),
  sempre "no salão, depois do atendimento" (EST-02, ADR-0010).
- **FR-031**: A identidade DEVE seguir a DS-02 e a spec 001: logo opcional, capa, uma cor
  que passa o contraste e uma frase de até 80 caracteres. A tela escurece a cor sem leitura
  e mostra o resultado antes de salvar. As iniciais são sugeridas a partir do nome e
  editáveis, de 1 a 3 letras (Q9b).
- **FR-032**: A galeria DEVE ter as fotos do espaço na ordem da dona, com a capa primeiro.
- **FR-033**: As fotos (galeria, serviço, profissional, portfólio) DEVEM seguir os formatos,
  o tamanho e as quantidades da Q8d, iguais em todos os planos (`planos.md`); a foto
  publicada tem no máximo 2048 pixels no lado maior, com uma versão pequena para cartões e
  listas. Cada foto pode ter uma descrição para leitor de tela; sem ela, vale um texto
  automático ("Foto 2 de 8 do Studio Bela Flor").
- **FR-034**: Cada foto do portfólio DEVE pertencer a uma profissional, ter um título curto,
  um rótulo opcional e apontar para um serviço do mesmo salão que ela faz (Q8e).
- **FR-035**: Quem publica qualquer foto (galeria, capa, foto do serviço, logo, foto da
  profissional ou portfólio) DEVE declarar "Tenho autorização de quem aparece nesta foto";
  sem a declaração, a foto não é publicada (`photo_authorization_required`). A declaração
  fica guardada, sem mudança, com quem declarou e quando (Q8a, `CLAUDE.md` seção 13;
  decisão do dono em 26/11/2026: toda foto publicada).
- **FR-036**: O admin DEVE poder tirar do ar e devolver qualquer foto ou serviço, com
  motivo; a dona DEVE ver o motivo, e a ação DEVE ficar no histórico (Q8b). As regras de
  conteúdo são as da Q8c.
- **FR-037**: Foto apagada pelo salão ou tirada do ar DEVE deixar de abrir para o público em
  até 24 horas; a apagada também DEVE sair do armazenamento.
- **FR-038**: O endereço de cada arquivo de foto NÃO DEVE ser adivinhável, e nenhuma
  leitura pública DEVE listar fotos de salão que não está aprovado.

**Leitura pelo app da cliente** (US-026, US-027, US-030, EP-03, EP-04)

- **FR-039**: As telas do Início, do Descobrir (lista, busca, sugestões, filtros e mapa) e do
  perfil do lugar (CLI-10 a CLI-25) DEVEM ler os dados reais pelas mesmas interfaces de
  repositório da spec 002, com as mudanças listadas em
  [O que muda nas interfaces da spec 002](#o-que-muda-nas-interfaces-da-spec-002).
- **FR-040**: Listas, busca, sugestões e Início DEVEM mostrar só salões aprovados e
  listados; um salão aprovado e não listado DEVE abrir só pelo endereço dele (spec 001,
  FR-010 e FR-011).
- **FR-041**: Para a cliente DEVEM aparecer só os serviços ativos com uma profissional ativa
  que os faça, as profissionais ativas com um serviço ativo, as fotos publicadas e não
  tiradas do ar, e o salão com pelo menos um serviço assim (Q9c, Q9d).
- **FR-042**: A busca por texto DEVE encontrar tipos de serviço (com sinônimos), nomes de
  serviço, nichos e nomes de salão, sem diferença de acento e de maiúscula e com um erro de
  digitação (arquitetura, seção 10). A relevância segue a Q10c.
- **FR-043**: As sugestões DEVEM trazer os tipos de serviço com o número de salões listados
  que os oferecem, os salões pelo nome e as buscas recentes. As buscas recentes DEVEM
  ficar só no aparelho e poder ser apagadas. Uma busca sem resultado DEVE trazer até três
  tipos de serviço com resultado perto da cliente (CLI-15b); as sugestões "com horário
  hoje" são da spec 005.
- **FR-044**: Os filtros e as ordens desta spec DEVEM ser: distância (1, 3, 5 e 10 km),
  faixa de preço e "Menor preço" (Q10b), "Atende a domicílio" (a marca "vai até a cliente",
  Q7), "Acessível para cadeira de rodas" (a comodidade "acessível"), "Aberto agora"
  (FR-028), "Mais perto", "Relevância" e "Melhor avaliados" (Q10d). "Horário hoje",
  "Quando" e o próximo horário livre são da spec 005.
- **FR-045**: Sem a localização da cliente, a busca DEVE seguir a Q10a. O título da lista
  DEVE mostrar a cidade de referência: a da cliente, quando o app sabe onde ela está, ou a
  do lançamento.
- **FR-046**: A localização da cliente DEVE servir só para a consulta: não é guardada no
  servidor e NUNCA vai para logs nem para os serviços de erro e de análise de uso
  (ADR-0023, constitution VII).
- **FR-047**: No salão do tipo "atende em casa", toda leitura pública (perfil, busca,
  distância, mapa) DEVE mostrar só bairro, cidade e o ponto arredondado para cerca de 1 km,
  e "Como chegar" NÃO DEVE aparecer; o endereço completo é entregue pela spec 005 depois
  de a cliente agendar (decisão de 23/11/2026, spec 001 Q2).
- **FR-048**: Uma mudança salva pelo salão DEVE aparecer para a cliente na próxima vez que
  a tela abre, até 60 segundos depois. Esta spec não tem atualização ao vivo (spec 005).
- **FR-049**: Visitantes (sem conta) DEVEM ler tudo desta seção, como as clientes
  (`CLAUDE.md` seção 8).
- **FR-050**: Enquanto a spec 005 não estiver pronta, o catálogo real DEVE ficar atrás de
  uma chave, ligada só nos builds `dev` e `stg`, e "Agendar" num salão real DEVE mostrar
  "Em breve" (Q12a).

**Isolamento, acesso e histórico** (US-024, todas)

- **FR-051**: Toda regra de acesso desta spec DEVE ser aplicada pelo banco, não pelo app, e
  DEVE ter teste automatizado provando, para cada tipo de dado com salão (serviços,
  opções, adicionais, profissionais, quem faz o quê, horários, jornadas, fechamentos,
  ausências, fotos e seus arquivos, declarações), que um salão não lê nem escreve dados de
  outro (constitution, princípio I; spec 001, FR-025).
- **FR-052**: NUNCA DEVEM ser públicos: a conta ligada a uma profissional e qualquer dado
  dessa conta, as jornadas, as ausências e os motivos, as declarações de autorização, as
  notas de moderação, os itens pausados ou excluídos, o plano do salão e o endereço
  completo de quem atende em casa. As jornadas e as ausências só chegam à cliente como
  horário livre ou ocupado, pela spec 005.
- **FR-053**: O catálogo de salão em rascunho, em análise, suspenso ou encerrado NÃO DEVE
  ser público; o de salão encerrado DEVE ser somente leitura para todos (spec 001).
- **FR-054**: O suporte com acesso aberto DEVE ler o catálogo do salão sem mudar nada, e o
  admin DEVE ler o de todos (spec 001, FR-020 e FR-021).
- **FR-055**: Só quem pode editar um dado do salão (FR-021) DEVE enviar ou apagar arquivos
  de foto daquele salão, e nunca de outro.
- **FR-056**: DEVEM ficar no histórico do salão (spec 001), com autor, data, antes e
  depois: ligar e desligar a conta de uma profissional, ativar e desativar profissional, o
  plano definido pelo admin, tirar do ar e devolver, e cada importação (Q1). As edições
  comuns do catálogo (nome, preço, foto) não entram no histórico no MVP; o preço que vale
  para a cliente é congelado no agendamento pela spec 005.

**Entrada no beta** (US-025, Q1)

- **FR-057**: Os primeiros salões DEVEM entrar com o catálogo completo (dados do salão,
  serviços, equipe, quem faz o quê, horários, fotos e declarações) por uma importação de
  planilha feita só pelo admin, que passa por todas as regras desta spec e da spec 001.
- **FR-058**: A importação DEVE gravar tudo ou nada; com erro, DEVE dizer a linha e o
  motivo de cada um. Importar de novo DEVE atualizar o que existe, sem duplicar, e pausar
  o que saiu da planilha.
- **FR-059**: Na importação, o admin DEVE poder criar o salão em nome da dona (que já tem
  conta), enviar para análise e, quando ela confirmar, ligar "aparecer na busca", tudo no
  histórico. Essa exceção à spec 001 vale só até o app Negócios ter a configuração do
  salão (Fase 4).

  Atualizado pela spec 010: a importação não envia mais para análise (`p_submit = true` é
  recusado com `submit_is_owner_only`) e aceita e-mail sem conta, convidando a dona.

**Envio para análise** (US-021 a US-023, US-028)

- **FR-060**: O envio do salão para análise (spec 001, FR-005) DEVE exigir também: pelo
  menos um serviço ativo com uma profissional ativa que o faça (o que dá os nichos da
  EST-01), horário de funcionamento com pelo menos um dia aberto, capa e cor do salão
  (Q9a). A lista do que falta ganha uma chave para cada item, que o app traduz pelo ARB.

**Estados e regras de fluxo** (US-026, US-027, US-028)

- **FR-061**: Toda tela desta spec DEVE ter os estados de carregando, vazio, sem internet e
  erro (CLI-15a a CLI-15d, CLI-24 vazio; DS-06 para o que a V2 não desenhou: salão sem
  serviços, profissional sem portfólio, foto tirada do ar), com os textos do ARB. Sem
  internet e erro nunca aparecem como "não existe" (`padroes-ux.md`, 7). As telas seguem o
  princípio VI da constitution (leitor de tela, fonte ampliada, área de toque de 48,
  contraste AA) também com textos reais, mais longos que os da demonstração.
- **FR-062**: As telas desta spec DEVEM abrir por link e se virar sozinhas (regra 15):
  salão, serviço, profissional e foto que não existem, não são públicos ou saíram do ar
  mostram um estado claro com saída.
- **FR-063**: O app NÃO DEVE guardar o catálogo entre aberturas: o que já carregou continua
  na tela, e uma nova leitura sem internet mostra o estado sem internet.
- **FR-064**: Os casos do `WORKFLOW.md` 4.5 DEVEM ter teste em cada tela que os tem; para as
  telas só de leitura, valem "aberta por link", "link com parâmetro ruim" e "fuso", e a
  entrega lista os que não se aplicam.

### Key Entities *(include if feature involves data)*

- **Nicho**: a lista fixa da Horélia (15 no lançamento): nome, imagem e ordem.
- **Tipo de serviço**: o que se faz dentro de um nicho (manicure, progressiva), com
  sinônimos; mantido pelo admin. Cada nicho tem um "Outro".
- **Serviço**: o que o salão oferece, num nicho e num tipo: nome, descrição, modo de preço,
  preço, duração, "Antes de vir", foto, intervalo de limpeza, ciclo de manutenção,
  situação e ordem.
- **Opção do serviço**: uma das escolhas obrigatórias (nome, duração, preço), com a
  pergunta que as apresenta.
- **Adicional**: um extra opcional (nome, duração a mais, preço a mais).
- **Profissional**: quem atende no salão: nome de exibição, foto, especialidades,
  apresentação, situação, ordem e a conta ligada, quando há.
- **Quem faz o quê**: profissional × serviço.
- **Horário do salão**: faixas por dia da semana, no fuso do salão.
- **Jornada**: faixas por dia da semana de cada profissional no salão.
- **Fechamento do salão**: dia ou período em que o salão todo fecha.
- **Feriado nacional**: lista da Horélia, com a escolha de cada salão (abre ou fecha).
- **Ausência**: folga, férias ou bloqueio de uma profissional, com início, fim e motivo
  interno.
- **Perfil público do salão**: descrição, Instagram, comodidades, formas de pagamento, a
  marca "vai até a cliente" (Q7) e as iniciais, além da identidade da spec 001.
- **Foto**: da galeria, do serviço, da profissional ou do portfólio; ordem, descrição,
  situação (publicada, tirada do ar) e, no portfólio, título, rótulo e serviço.
- **Declaração de autorização**: quem declarou, quando e para qual foto.
- **Ação de moderação**: o que foi tirado do ar ou devolvido, por quem, quando e o motivo.
- **Plano e plano do salão**: o limite de profissionais ativas de cada plano e o plano
  escolhido para cada salão (Q4).
- **Importação**: qual planilha, para qual salão, quem importou, quando e o resultado
  (Q1).

### O que muda nas interfaces da spec 002

As entidades de `apps/cliente/lib/features/*/domain/` cabem nos dados reais, com estas
mudanças. A spec 002 permite acrescentar métodos; as mudanças de forma abaixo pedem o
ajuste das telas que as usam, que entra no plano desta spec.

| Entidade | Muda | Por quê |
|---|---|---|
| `PlaceSummary`, `Place` | `distanceMeters` passa a poder faltar | sem localização, o cartão esconde a distância (Q10a) |
| `PlaceAddress` | `street` passa a poder faltar; ganha a cidade | quem atende em casa mostra só bairro e cidade (FR-047) |
| `PlaceIdentity` | `tagline` passa a poder faltar | a frase é opcional na spec 001 |
| `Place` | o "Aberto agora" e o horário de hoje passam a considerar fechamentos e feriados (FR-028): ou `Place` traz os fechamentos dos próximos dias, ou recebe o "aberto agora" pronto; o plano escolhe | hoje `openStatus` só lê `weekHours`, no aparelho |
| `Place` | ganha a marca "vai até a cliente" (Q7) | o filtro e a aba Sobre |
| `Service` | `imageRef` recebe a imagem do nicho quando o serviço não tem foto | FR-012 |
| `Professional` | `role` e `bio` podem vir vazios, e a tela esconde o que vier vazio | campos opcionais no cadastro |
| `PortfolioItem` | `serviceId` vem vazio quando o serviço saiu do ar ou ela deixou de fazê-lo | edge case do portfólio |
| `PlacePhoto` | `description` recebe o texto automático quando o salão não escreveu | FR-033 |
| `Niche`, `ServiceSuggestion` | `Niche.id` é o código do nicho da Horélia; `ServiceSuggestion.name` é o nome do tipo de serviço | Q2 |
| `DayHours` (acrescentado pelo plano) | troca `opensAt` e `closesAt` por `ranges` (uma ou mais faixas) | o horário tem pausa de almoço (FR-023; US-023, cenário 2) |
| `Place` (acrescentado pelo plano) | ganha `hasServices` | o salão aprovado sem serviço visível abre com "sem serviços no momento" (Q9d) |
| `SearchResults` (acrescentado pelo plano) | ganha `locationKnown` | sem localização, "Mais perto" e "Distância de você" ficam desligados, com o convite para ligar (Q10a) |
| `SearchFilters` (acrescentado pelo plano) | ganha `area` (centro e raio), opcional | "Buscar nesta área" no mapa (US-030) |

Sem mudança de forma, mas com outra origem: `rating` e `reviewCount` vêm da spec de
avaliações (vazios até lá; os cartões já escondem); `nextFreeSlot` (lugar e profissional)
vem da spec 005 (vazio até lá); `freeCancelHours` e `lateToleranceMinutes` vêm da spec 005
(a aba Sobre já esconde os combinados quando faltam); `isFavorite` vem da spec de
favoritos.

### Interface com a spec 005

O que esta spec entrega à 005, para leitura pelas funções do banco dela (nunca pela cliente
direto). Os nomes entre parênteses são os da arquitetura (seção 6) e se confirmam no
plano.

| Dado | O que a 004 garante | Como a 005 usa |
|---|---|---|
| Salão (`establishments`, spec 001) | situação, fuso IANA, a marca "vai até a cliente" (Q7) | quem pode receber agendamento; conversão de horário local |
| Serviço (`services`) | ativo, pausado ou excluído; duração; modo de preço e preço em centavos; intervalo de limpeza em minutos | serviço agendável; duração e preço da escolha; bloco de limpeza |
| Opção (`service_variants`) e adicional (`service_addons`) | duração e preço de cada um; exatamente uma opção quando o serviço tem opções | duração da escolha = opção (ou serviço) + adicionais; preço igual (como `ServiceChoice` no app) |
| Profissional (`staff_members`) | ativa ou desativada; conta ligada, quando há (um registro tem no máximo uma conta, e uma conta tem no máximo um registro em cada salão) | quem pode atender; dono da agenda unificada (ADR-0006: a conta, quando ligada, senão o registro) |
| Quem faz o quê (`staff_services`) | profissional × serviço, sem preço nem duração próprios (Q3) | quem aparece em "Com quem?" e no "sem preferência" |
| Horário do salão (`business_hours`) | faixas por dia da semana, hora local, sem passar da meia-noite | limite externo dos horários livres |
| Jornada (`work_schedules`) | faixas por dia da semana de cada profissional, dentro do horário do salão | base dos horários livres |
| Fechamentos e feriados (`holidays` e fechamentos do salão) | dias ou períodos fechados, com a escolha do salão em cada feriado nacional | dias fechados no calendário |
| Ausências | início e fim em UTC (lançadas no fuso do salão), tipo, motivo interno | bloqueios da agenda (`time_off`, ADR-0006); o que fazer com agendamento já marcado é dela |
| Endereço completo de quem atende em casa | guardado e nunca público (FR-047) | mostra à cliente depois que ela agenda |
| Leituras públicas desta spec | cartão do lugar, equipe, página da profissional e busca, com o campo do próximo horário livre vazio | preenche o próximo horário livre e acrescenta os filtros "Horário hoje" e "Quando" e as sugestões "com horário hoje", sem mudar a forma das leituras |

A 005 não muda dado do catálogo. Se ela precisar recusar ou avisar a desativação de uma
profissional ou de um serviço com agendamento futuro, acrescenta essa regra à ação desta
spec; até lá, a desativação é aceita.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: Em 100% dos testes automatizados de isolamento, nenhuma pessoa de um salão lê
  ou altera serviços, equipe, horários, ausências, fotos ou arquivos de outro. (US-024)
- **SC-002**: Em 100% das consultas de visitante e cliente testadas, nenhum dado do FR-052
  aparece, nenhum catálogo de salão fora de "aprovado" aparece, e o endereço de quem
  atende em casa aparece só como bairro, cidade e ponto arredondado. (US-024, US-026,
  US-027)
- **SC-003**: 100% das tentativas de passar do limite do plano são recusadas, e nenhuma
  profissional é desativada por mudança de plano. (US-022)
- **SC-004**: Com um salão de teste na nuvem, as telas CLI-10 a CLI-25 mostram os dados dele
  sem mudança de estrutura além das listadas em "O que muda nas interfaces". (US-026,
  US-027)
- **SC-005**: Numa rede móvel 4G e num aparelho intermediário, a lista do Descobrir e o
  perfil do lugar aparecem em até 2 segundos em 95% das aberturas, com 50 salões na cidade
  e até 80 serviços e 20 profissionais por salão. (US-026, US-027)
- **SC-006**: Uma mudança salva pelo salão (preço, serviço pausado, foto nova, profissional
  desativada) aparece para a cliente na próxima abertura da tela, no máximo 60 segundos
  depois. (US-021, US-022, US-028)
- **SC-007**: Numa lista de 30 buscas de teste com acento faltando, maiúsculas trocadas e um
  erro de digitação, 100% trazem o salão ou o tipo de serviço esperado na primeira página.
  (US-026)
- **SC-008**: Um salão com 30 serviços, 5 profissionais e 40 fotos entra pela importação em
  até 2 horas do trabalho do admin, a partir da planilha preenchida, e nenhuma importação com
  erro grava qualquer parte. (US-025)
- **SC-009**: 100% das fotos publicadas no beta têm a declaração de autorização,
  e 100% das fotos apagadas ou tiradas do ar deixam de abrir pelo endereço em até 24 horas.
  (US-028)
- **SC-010**: 100% das telas desta spec têm teste de carregando, vazio, sem internet e erro
  e de cada caso do `WORKFLOW.md` 4.5 que se aplica; a entrega lista os que não se aplicam.
  (US-026, US-027, US-028)
- **SC-011**: Num roteiro completo de busca e perfil, nenhum log e nenhum evento enviado aos
  serviços de erro e de análise de uso contém a localização da cliente nem dado da conta
  de uma profissional. (US-026, US-027)

## Assumptions

- **Tamanhos de texto** (conferir com as pranchas no plano): nome do serviço de 2 a 60
  caracteres; descrição do serviço até 300; "Antes de vir" até 200; nome de exibição da
  profissional de 2 a 40; especialidade curta até 40 e longa até 80; apresentação até 300;
  título da foto do portfólio até 40 e rótulo até 16; descrição do salão até 300; Instagram
  com as regras de nome de usuário do Instagram.
- **Validações e padrões assumidos** (trocar antes do plano não custa nada): o mesmo nome
  de serviço não se repete no mesmo nicho do salão; serviço "sob avaliação" não tem
  opções; faixa de horário não passa da meia-noite (o salão que fecha depois divide em duas
  faixas, uma em cada dia); serviço sem foto usa a imagem do nicho; foto sem descrição
  ganha um texto automático para o leitor de tela.
- **Medidas**: duração de 5 minutos a 12 horas; intervalo de limpeza de 0 a 120 minutos;
  ciclo de manutenção de 1 a 365 dias; preço em reais com centavos, guardado em centavos
  inteiros (constitution V).
- **Comodidades e formas de pagamento** são as listas fixas das telas (Wi-Fi, café,
  estacionamento, acessível; Pix, cartão, dinheiro). Outras entram por decisão do dono:
  espaço para crianças e sala reservada entraram em 26/11/2026.
- **Redes sociais**: só o Instagram, como nas telas (EST-02 fala em "redes sociais").
- **Perfil da profissional** (6.1, assumido): entra no MVP, como a spec 002 já desenhou.
- **Ordem da equipe** escolhida pela dona; padrão, a ordem de cadastro.
- **Imagens dos nichos**: fotos com licença de uso, escolhidas pelo dono (as do kit da V2
  são só de demonstração).
- **Sem histórico das edições comuns do catálogo** no MVP (FR-056): o que importa para a
  cliente (o preço que ela aceitou) é congelado pela spec 005.
- **Seed local**: os três salões de demonstração, com o catálogo de `apps/cliente/lib/demo/`,
  só no banco local e nos testes, como na spec 001.
- **Volume do beta**: até 50 salões por cidade, 80 serviços e 20 profissionais por salão;
  nada aqui precisa de motor de busca à parte (arquitetura, seção 10; constitution IX).
- **Avaliações e favoritos** continuam como estão até as specs deles: o perfil mostra o
  estado vazio de avaliações, e os corações seguem em memória.
- **"Compartilhar"** no topo do perfil depende do domínio e da página pública (EST-03), fora
  desta spec.

## Fora do escopo

- Tudo da spec 005: horários livres, agendar, remarcar, cancelar, lista de espera, situações
  do agendamento, lembretes, tempo real, próximo horário livre, filtros por
  disponibilidade e os combinados do salão (EST-06).
- Avaliações e a nota do salão (EP-08), favoritos (EP-08) e o lembrete de manutenção do
  Início (que só lê o ciclo guardado aqui).
- Telas do app Negócios (Fase 4) e do painel do admin; nesta spec, a importação (Q1).
- Preço e duração por profissional (Q3), escala de semana A e B (Q6), tempo de pausa no
  meio do serviço e recursos físicos (P1 na arquitetura), cuidados depois do atendimento.
- Área atendida, taxa de deslocamento e endereço da cliente para "vai até a cliente" (Q7).
- Pacotes, combos, produtos, fidelidade, assinatura da cliente, comissões e salão-parceiro.
- Vídeos, fotos de antes e depois privadas, anamnese e ficha da cliente.
- Cobrança e situação da assinatura do salão, franquia de WhatsApp (spec de assinatura).
- Página pública na web, compartilhar o perfil e banner editorial do Início.
- Categorias livres do salão (Q2) e escolha de cidade na mão (Q10).

## O que o dono providencia fora do código

1. **Lista inicial de tipos de serviço** de cada nicho (Q2), que o plano propõe e você
   aprova.
2. **Imagens dos 15 nichos**, com licença de uso.
3. **Modelo de planilha** (Q1): você revisa o modelo que o plano entrega, antes de mandar
   para a primeira dona.
4. **Dados e fotos dos salões-piloto**, com a declaração de autorização de quem aparece
   nas fotos, e a conta de cada dona criada no app (spec 003).
5. **Texto das regras de conteúdo das fotos** (Q8c) e a validação da autorização com o
   advogado.
6. **Plano de cada salão-piloto** (Q4), definido na aprovação.
7. **Google Cloud** (só se a US-030 entrar): conta de faturamento, chaves do mapa por
   plataforma, restritas ao app.

## Dependências

- **Spec 001 aplicada na nuvem**: estabelecimento, vínculos, convites, papéis, histórico e
  a regra de privacidade de quem atende em casa.
- **Spec 003**: a conta da dona (para a importação) e a exclusão de conta (FR-017).
- **Spec 005**: próximo horário livre, filtros por disponibilidade, "Agendar" de verdade e
  os combinados do salão; até ela, a chave da Q12.
- **Spec de avaliações** e **spec de favoritos**: nota, ordem "Melhor avaliados" e corações.
- **Spec de assinatura**: estende os planos e o plano do salão desta spec (Q4).
- **Respostas de Q1 a Q12** antes do plano, ou o plano segue com as recomendações.
