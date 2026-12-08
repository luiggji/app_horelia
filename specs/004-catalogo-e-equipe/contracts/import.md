# Contrato: importação do catálogo no beta (Q1, US-025)

Enquanto o app Negócios não tem a configuração do salão, a dona preenche o modelo de
planilha da Horélia e manda as fotos; o admin roda a ferramenta de importação na máquina
dele. A ferramenta lê a planilha, prepara as fotos e chama uma função do banco só do
admin, que passa pelas mesmas regras das funções da dona ([rpc.md](rpc.md)) e grava tudo
ou nada (FR-057, FR-058).

## Quem roda, onde e como

- **Quem**: o dono, com o papel de admin (spec 001, `bootstrap_platform_admin`), na
  máquina dele (Windows, ADR-0014), com o Flutter do `.fvmrc` já instalado.
- **Onde**: `tools/catalog_import/`, um pacote Dart do workspace (fora dos apps, nunca
  vai para uma loja; research R13, ADR-0028).
- **Como entra**: com a conta de admin dele, pelo código de 6 dígitos por e-mail
  (ADR-0011): a ferramenta pede o e-mail e o código no terminal. Usa só a URL e a chave
  publicável do projeto, lidas de `apps/cliente/config/<env>.json` (o mesmo arquivo do
  app). **Nunca** a chave secreta.
- **Ambientes**: `--env local` (pilha local da CLI, usada pelo Claude e pelos testes) e
  `--env stg` (o projeto da nuvem). O Claude nunca roda contra `stg`: o código chega só ao
  e-mail do dono, e a ferramenta não aceita token nem chave por parâmetro.
- **Rastro**: cada importação grava `catalog_imports` e o histórico
  `catalog_import.applied`, com o admin como autor, na condição `platform_admin`.

## Comandos

| Comando | Faz |
|---|---|
| `template` | gera o modelo `catalogo-horelia.xlsx`, com as abas, as colunas, as listas de escolha (nichos, tipos, dias, modos de preço) e a aba "Como preencher" |
| `check --sheet <arquivo> --photos <pasta>` | só confere a planilha e as fotos, sem entrar no banco; lista cada erro com aba, linha e coluna |
| `import --env <env> --sheet <arquivo> --photos <pasta> [--submit]` | confere, prepara e envia as fotos, chama `admin_import_catalog` e mostra o resumo; com `--submit`, envia o salão para análise na mesma transação |
| `list --env <env> --slug <endereço>` | mostra o salão como o app da cliente vê (para a conferência com a dona) |
| `plan --env <env> --slug <endereço> --plan <código>` | define o plano do salão (`admin_set_establishment_plan`, Q4) |
| `approve --env <env> --slug <endereço>` | aprova o salão em análise (`approve_establishment` da spec 001), já que o painel do admin ainda não existe |
| `publish --env <env> --slug <endereço>` | liga "aparecer na busca" em nome da dona, depois que ela confirmou (`admin_set_listed`) |
| `takedown`, `restore --env <env> --photo <id> \| --service <id> [--reason <texto>]` | moderação: chama a função do banco e move os arquivos entre `catalog-media` e `catalog-held` |
| `reconcile --env <env>` | compara o Storage com o banco: arquivo de foto excluída ou tirada do ar ainda público, arquivo sem linha (sobra de importação que falhou), linha sem arquivo; corrige o que é seguro e lista o resto |
| `niche-images --env <env> --folder <pasta>` | envia as imagens dos 15 nichos (`<code>.jpg`) e grava o caminho em `niches` |

## A planilha

Um arquivo `.xlsx` (a dona pode preencher no Google Planilhas e o admin baixa como Excel),
com estas abas. Os nomes das colunas ficam na primeira linha; a ferramenta lê pelo nome, e
a ordem das colunas não importa. Toda linha de serviço, opção, adicional, profissional e
foto tem um **código** (`S01`, `P01`, `F01`...) que a dona inventa e não muda depois: é
ele que faz a importação de novo atualizar em vez de duplicar.

Um arquivo pode trazer mais de um salão (a planilha de exemplo traz os três da
demonstração): uma linha por salão na aba "Salão", e a coluna `salao` (o endereço web)
diz em cada linha das outras abas de qual salão ela é. Com um salão só, a coluna fica
vazia. Cada salão é importado na sua transação; um recusado não impede os outros. As abas
que citam fotos ("Salão", "Serviços", "Equipe" e "Fotos") têm a declaração na linha 1 e o
cabeçalho na linha 2.

### Aba "Salão" (uma linha)

| Coluna | Obrigatória | Vai para |
|---|---|---|
| `endereco_web` | sim | `slug` (spec 001: formato, palavras reservadas); identifica o salão nas próximas importações |
| `email_da_dona` | sim | a conta dela na Horélia, que precisa existir (spec 003) |
| `nome`, `tipo` (salão, studio, clínica, autônoma, atende em casa) | sim | `name`, `kind` |
| `plano` (botão, flor, buquê, jardim) | não | `subscriptions` (sem plano: limite do Botão, Q4) |
| `documento_tipo`, `documento_numero`, `email_contato`, `telefone_contato` | para análise | `establishments_private` |
| `whatsapp`, `cep`, `rua`, `numero`, `complemento`, `bairro`, `cidade`, `uf` | para análise | `establishments` |
| `latitude`, `longitude` | para análise | o admin copia do Google Maps (clique com o botão direito no lugar) |
| `fuso` | não | padrão `America/Sao_Paulo` |
| `cor`, `frase`, `iniciais` | cor para análise | identidade (DS-02); cor sem leitura é recusada com a sugestão do tom que passa (US-028, cenário 1) |
| `descricao`, `instagram`, `comodidades`, `pagamentos`, `vai_ate_a_cliente` | não | perfil público (FR-030); comodidades: wi-fi, café, estacionamento, acessível, espaço para crianças, sala reservada (as duas últimas desde 26/11/2026) |
| `logo`, `capa`, `descricao_capa` | capa para análise | nomes dos arquivos na pasta de fotos |
| `autorizacao_logo`, `autorizacao_capa` (sim) | com o logo, com a capa | a declaração de cada foto (FR-035) |
| `ordem_categorias` | não | nomes dos nichos separados por vírgula (FR-011) |

### Aba "Horários"

`quem` (`salão` ou o código da profissional), `dia` (segunda a domingo), `abre`, `fecha`
(`HH:MM`). Várias linhas no mesmo dia são várias faixas (o almoço fica entre elas). Dia
sem linha é fechado. Profissional sem linhas fica com a jornada igual ao horário do salão
(FR-024).

### Aba "Fechamentos e feriados"

`de`, `ate` (datas), `motivo` (interno) para os fechamentos; e linhas com `feriado`
(a data de um feriado nacional) e `abre` = `sim` para os feriados em que o salão abre
(Q6c).

### Aba "Serviços"

`codigo`, `categoria` (nome do nicho), `tipo` (nome do tipo da Horélia, ou `Outro`),
`nome`, `descricao`, `modo_preco` (fixo, a partir de, sob avaliação), `preco` (em reais,
`120,00`), `duracao` (`1h30` ou minutos), `antes_de_vir`, `limpeza_min`,
`manutencao_dias`, `pergunta_opcoes`, `foto`, `descricao_foto`, `autorizacao_foto` (sim,
com a foto), `situacao` (ativo ou pausado; padrão ativo). A ordem das linhas é a ordem do serviço dentro do nicho.

### Abas "Opções" e "Adicionais"

`servico` (código do serviço), `codigo`, `nome`, `duracao`, `preco`. Nos adicionais, a
duração e o preço são os que a escolha acrescenta.

### Aba "Equipe"

`codigo`, `nome`, `especialidade`, `especialidade_longa`, `apresentacao`, `foto`,
`descricao_foto`, `autorizacao_foto` (sim), `servicos` (códigos separados por vírgula: o
"quem faz o quê"), `situacao` (ativa ou desativada), e três colunas para o acesso à
agenda do salão da spec 005 (pergunta P8 do plano; P7 do plano da 005):

- `e_a_dona` (sim): o registro é o da própria dona, e a importação o liga direto à conta
  dela (PER-04);
- `email` e `papel` (profissional, ou gerência e recepção): a importação cria o convite
  por e-mail da spec 001, apontando para o registro, em nome da dona. Quem entra no app
  Negócios com aquele e-mail vê o convite e aceita; o registro fica ligado (Q5a);
- sem `email` e sem `e_a_dona`, a profissional entra sem login, como dizia a Q1.

### Aba "Fotos"

`codigo`, `tipo` (galeria ou portfólio), `arquivo`, `descricao`, `profissional` (código,
no portfólio), `servico` (código, no portfólio), `titulo`, `rotulo`, `autorizacao` (sim,
em toda foto, da galeria e do portfólio). A ordem das linhas é a ordem da galeria e de cada portfólio.

As abas que citam fotos trazem no topo o texto da declaração (Q8a, versão
`2026-11`): "Declaro que tenho a autorização de quem aparece nesta foto para publicá-la
na Horélia." Toda foto publicada precisa dela (decisão do dono em 26/11/2026): foto
citada sem o `sim` na coluna da declaração é um erro da linha, e nada é gravado. O `sim`
na coluna é a declaração da dona; a linha de
`photo_authorizations` guarda a dona como quem declarou e o admin como quem gravou.

## As fotos

- Ficam numa pasta, com os nomes que a planilha cita. A ferramenta aceita JPEG, PNG e
  WebP de até 15 MB (Q8d); HEIC, pergunta P6 do plano. Foto citada que não está na pasta,
  em outro formato, maior que o limite ou que não abre é erro com aba e linha (CHK006),
  e nada é enviado.
- A ferramenta gera as duas versões (2.048 px e 800 px, JPEG) e o SHA-256 do arquivo de
  origem. Se a foto com o mesmo código já está no banco com o mesmo SHA-256, não envia de
  novo e manda o mesmo `path`. Com outro SHA-256, envia com nome novo: o banco exclui a foto
  antiga daquele código (os caminhos voltam em `replaced_paths`) e grava uma linha nova,
  porque uma foto nunca muda de arquivo (revisão de segurança, achado B).
- Envia as versões novas para `catalog-media/<id do salão>/...` com nomes aleatórios.
  Salão novo: a ferramenta gera o `id` do salão antes e o manda no documento.
- Se a função do banco recusar, a ferramenta apaga o que acabou de enviar. Se a rede cair
  no meio, a importação pode ser repetida (CHK027): o banco não gravou nada, e o
  `reconcile` apaga as sobras.

## O documento que a ferramenta envia

`admin_import_catalog(p_document jsonb, p_submit boolean default false) returns jsonb`.
O documento é a planilha já traduzida para os nomes do banco, com a origem de cada item
para os erros:

```text
{
  "format_version": 1,
  "file_name": "...", "document_hash": "...", "import_id": "<uuid>",
  "establishment": { "id": "<uuid>", "slug": "...", "owner_email": "...", "plan_code": "...",
                     ...colunas da aba Salão..., "logo": {photo}, "cover": {photo} },
  "business_hours": [ { "weekday": 1, "starts_at": "09:00", "ends_at": "19:00", "source": {"sheet": "Horários", "row": 2} } ],
  "closures": [...], "holiday_openings": [...],
  "services": [ { "key": "S01", ..., "variants": [ { "key": "S01-O1", ... } ], "addons": [...], "photo": {photo}, "source": {...} } ],
  "staff": [ { "key": "P01", ..., "service_keys": ["S01"], "work_schedule": [...], "photo": {photo}, "source": {...} } ],
  "photos": [ { "key": "F01", "kind": "gallery", ..., "staff_key": "P01", "service_key": "S01", "authorization": true, "source": {...} } ]
}
```

`{photo}` = `path`, `width`, `height`, `byte_size`, `source_hash`, `description`; no
logo, na capa e na foto do serviço, também `authorization` (`true` com o `sim` da
planilha). Na profissional, `authorization` fica no item, ao lado de `photo`.

## Funções do banco

Todas exigem o papel `admin` ativo (`42501` para qualquer outra pessoa, inclusive a dona,
US-025 cenário 4).

### `admin_get_import_state(p_slug text) returns jsonb`

O `id` do salão com aquele endereço, se ele nasceu por importação; e, para cada código já
importado, o `id`, o `source_hash`, o `path` e `taken_down` da foto em que a importação
grava (a publicada, ou a tirada do ar quando não há outra). Salão com o endereço criado fora da
importação: `establishment_not_imported` (a importação não toma um salão que a dona criou
pelo app).

> **Nota (spec 009):** a partir da spec 009, a ferramenta chama `admin_import_salon_catalog`, com a trava de salão editado (`salon_edited_since_import`) e a opção `--replace-salon-edits`; a `admin_import_catalog` perde o `execute` de `authenticated`.

### `admin_import_catalog(p_document jsonb, p_submit boolean default false) returns jsonb`

Numa transação só:

1. **Dona**: acha a conta pelo `owner_email` (e-mail confirmado, conta não excluída).
   Sem conta: `owner_account_not_found`, pedindo que ela entre no app antes (cenário 6);
   conta excluída ou de SSO: `owner_account_not_eligible`.
2. **Salão novo**: cria a organização da dona (ou usa a dela), o salão em `draft` com o
   `id` do documento e `listed = false`, a linha de dados privados e o vínculo `owner`
   ativo da dona. Histórico `establishment.created` e `membership.created`, autor o admin,
   condição `platform_admin` (FR-059).
3. **Cada item**, na ordem salão, horários, serviços, equipe, jornadas, fotos, chama a
   mesma regra interna das funções da dona (`private.apply_*`) dentro de um bloco que
   captura o erro: o erro vira `{sheet, row, field, code}` numa lista, e a importação
   continua conferindo o resto, para devolver **todos** os erros de uma vez.
4. **Regras de conjunto**, depois dos itens: limite de profissionais ativas do plano (o
   erro vai para as linhas que passaram do limite, cenário 2), jornadas dentro do horário,
   limites de fotos.
5. **Convites da equipe** (P8): para cada profissional com `email` e sem conta ligada,
   se não houver convite pendente para aquele e-mail, cria o convite por e-mail com o
   papel da planilha e o registro, com `invited_by` = a dona e a condição
   `platform_admin` no histórico; convite pendente para um e-mail que mudou é cancelado e
   trocado. Erros: `invalid_email`, `already_member` (a pessoa já é da equipe; a dona liga
   com `link_staff_member`). `e_a_dona` liga o registro à conta da dona
   (`staff_member.linked`).
6. **O que saiu da planilha** (cenário 3): serviço que existia e não veio fica `paused`;
   profissional fica `inactive` (sem contar para o limite); opção e adicional são
   excluídos logicamente; foto, pergunta P7 do plano. Nada é apagado de verdade.
7. Com `p_submit`, envia para análise com a lista do que falta (FR-060). Sem completar,
   o erro `establishment_incomplete` entra na lista.
8. Se a lista de erros não está vazia: `raise exception 'import_invalid' using detail =
   <a lista em JSON>`. Tudo é desfeito, inclusive o salão novo (cenário 2, SC-008).
9. Senão, grava `catalog_imports` e devolve o resumo (criados, atualizados, pausados,
   excluídos de cada tipo) e os caminhos das fotos substituídas, que a ferramenta apaga
   do Storage.

A cliente vê o catálogo de antes ou o de depois, nunca metade (caso de borda da spec): é
uma transação só.

### `admin_set_listed(p_establishment_id uuid, p_listed boolean, p_reason text)`

Liga ou desliga "aparecer na busca" de um salão importado, em nome da dona, quando ela
confirmou o perfil (cenário 5). Motivo obrigatório ("confirmado pela dona por WhatsApp em
24/11"). Histórico `establishment.updated` com a condição `platform_admin` e o motivo.

## A exceção à spec 001 (FR-059)

Na spec 001, quem cria o salão e o envia para análise é a dona (FR-003, FR-004), aparecer
na busca é escolha dela (FR-008), e o admin não edita os dados do salão (leitura do plano
da 001). Esta spec abre uma exceção, **só pela importação**:

| O que o admin faz | Onde fica o rastro |
|---|---|
| cria o salão e o vínculo de dona em nome dela | `establishment.created`, `membership.created`, `catalog_import.applied` |
| grava e corrige dados, catálogo, equipe, horários e fotos | `catalog_import.applied`, com o resumo |
| convida quem atende, em nome da dona, e liga o registro da dona (P8) | `invitation.created` e `staff_member.linked`, condição `platform_admin` |
| envia para análise | `establishment.status_changed`, condição `platform_admin` |
| liga "aparecer na busca" quando ela confirma | `establishment.updated`, condição `platform_admin`, com o motivo |

Fora da importação, nada muda: o admin continua sem editar o salão pelas outras funções.
**Fim da exceção**: quando o app Negócios tiver a configuração do salão (Fase 4), a spec
dele tira `admin_import_catalog` e `admin_set_listed` (ou as deixa só para o suporte, se o
dono decidir naquela spec). Fica registrado como tarefa de acompanhamento.

## Conferência

O `reconcile` roda depois de cada importação e de cada moderação, e pode rodar quando o
admin quiser, ao menos uma vez por dia (prazo de 24 horas do FR-037). Ele pede o plano a
`admin_plan_media_reconcile` ([rpc.md](rpc.md#fotos-us-028)), mostra o que vai fazer e
faz, com confirmação (ou `--yes`), o que um passo fora da transação pode ter deixado: arquivo público de foto excluída ou tirada do ar (move ou apaga), arquivo
órfão com mais de uma hora (`admin_list_unregistered_media`, apaga), arquivo de salão
encerrado (`admin_list_closed_media`, apaga), linha cujo arquivo sumiu (avisa; salão
encerrado fora).

## Testes

- Dart (`tools/catalog_import/test`): leitura da planilha (colunas fora de ordem, célula
  vazia, número com vírgula, hora `9:00` e `09:00`, duração `1h30`), erros com aba e
  linha, preparo das fotos (tamanho, formato, SHA-256), montagem do documento, `check`
  sem banco. Planilha de exemplo: os três salões da demonstração.
- pgTAP (`116_import`): planilha completa cria tudo; com erro não grava nada e devolve
  todos os erros; de novo com correções atualiza sem duplicar e pausa o que saiu; quem não
  é admin é recusado; dona sem conta é recusada; endereço de salão criado pelo app é
  recusado; histórico com a condição `platform_admin`; limite do plano na planilha;
  convite criado para quem tem e-mail, não repetido na importação seguinte, trocado quando
  o e-mail muda; aceite do convite liga o registro; `e_a_dona` liga direto.
- Ponta a ponta local: `import --env local` com a planilha de exemplo e as fotos de
  demonstração, conferido no app ([quickstart.md](../quickstart.md)).
