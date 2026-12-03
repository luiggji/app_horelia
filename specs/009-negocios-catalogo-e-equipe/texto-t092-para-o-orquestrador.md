# Texto da T092 para o orquestrador (spec 009)

Frente D, 03/12/2026. Texto pronto para os arquivos que são do orquestrador. Cada bloco diz
onde entra. Depois de aplicado (T103), este arquivo pode sair.

## 1. `CLAUDE.md`

**Seção 2, estado** (no lugar de "specs 008 a 010 (...) com os três planos escritos e
esperando a aprovação dele"):

> specs 008 a 010 (Horélia Negócios do beta: marcar para a cliente e ficha, serviços e equipe
> pelo salão, primeiros passos e publicação) aprovadas pelo dono em 02/12/2026; o plano da
> 009 aprovado em 03/12/2026 (P1 = B, lista "Para decidir"), com as pranchas NGW-06 a 17
> desenhadas e o ADR-0037 escrito (fotos do salão na web pelo `canvas` do navegador, sem o
> pacote `image` no Negócios); os planos da 008 e da 010 esperando a aprovação dele.

**Seção 5, importação do catálogo** (depois da linha do `import`):

```bash
fvm dart run bin/catalog.dart import --env <env> --sheet <xlsx> --photos <pasta> --submit --replace-salon-edits   # só quando o salão já editou pelo Negócios (spec 009)
```

E uma frase abaixo do bloco: "Num salão que já editou pelo Negócios, a importação é recusada
e nada é gravado, a menos que venha `--replace-salon-edits` (spec 009, escolha 8A)."

**Seção 5, testes de ponta a ponta** (na linha do `run.sh`, quando a T091 entrar):

> `bash tools/e2e/run.sh e5` roda só os cenários E50 a E53 da spec 009 (Negócios no Chrome).

**Seção 3, Stack**: nada muda (o `image_picker` já está no ADR-0035; o ADR-0037 só estende ao
Negócios). Se quiser citar: na linha "Negócios no beta", acrescentar "fotos do catálogo pelo
`canvas` do navegador (ADR-0037)".

## 2. `docs/ROADMAP.md`, Fase 4

Trocar a linha `- [ ] Serviços, equipe e horários` por:

> - [ ] Serviços, equipe, horários, folgas, regras da agenda, identidade e fotos pelo salão
>   (spec 009: plano aprovado em 03/12/2026, tarefas em andamento)

## 3. `docs/product/decisions.md`

Novo parágrafo depois do "Dono, 02/12/2026: 008, 009 e 010 como recomendado":

> **Dono, 03/12/2026: plano da 009 aprovado, P1 = B.** Os horários que uma mudança do salão
> deixa com aviso (profissional que não faz mais o serviço, fora da jornada, desativada) vão
> para a lista "Para decidir" do Negócios (NGW-17): a dona cancela com aviso à cliente ou
> mantém, e uma marca nova faz o horário voltar à lista.

Nas decisões técnicas do orquestrador (03/12/2026):

> - fotos do catálogo pelo Negócios na web (ADR-0037, prova T006): o `image_picker` só escolhe
>   o arquivo; as duas versões (2048 e 800 px) saem pelo `canvas` do navegador em JPEG 0,82, e
>   o pacote `image` não entra no Negócios. Na prova, com o processador desacelerado 4x, o
>   caminho do research (o `image` na linha principal) levou de 1,6 s (JPEG) a 4,1 s (WebP)
>   só na versão pequena, e o `image_picker` na web devolve PNG e WebP sem converter; pelo
>   `canvas`, as duas versões ficaram prontas em 1,1 a 1,8 s, sempre em JPEG. A confirmação
>   num notebook de verdade fica para o roteiro com as donas (T102).

## 4. Notas nas outras specs (tabela "Contradições e ajustes" do plano da 009)

Uma nota curta no lugar indicado, sem mudar o resto do texto:

| Arquivo | Onde | Nota |
|---|---|---|
| `specs/004-catalogo-e-equipe/contracts/import.md` (e o `rpc.md` da 004, onde cita `admin_import_catalog`) | onde a ferramenta chama `admin_import_catalog` | "A partir da spec 009, a ferramenta chama `admin_import_salon_catalog`, com a trava de salão editado (`salon_edited_since_import`) e a opção `--replace-salon-edits`; a `admin_import_catalog` perde o `execute` de `authenticated`." |
| `specs/005-agenda-e-agendamento/contracts/rpc-salao.md` | lista de `flags` (linha 65) e a explicação logo abaixo (linha 84) | "A spec 009 soma `staff_service_removed`: horário confirmado de uma profissional que não faz mais o serviço daquele item." |
| `specs/005-agenda-e-agendamento/spec.md` | Q5 (linha 147) e o cenário de "o salão vê a lista para decidir" (linha 648) | "A lista fica no Negócios, na tela 'Para decidir' (NGW-17, spec 009, P1 = B)." |
| `specs/008-negocios-agendar-e-clientes/spec.md` | tabela "O que já existe", linha "Regras da agenda do salão" (linha 73) | trocar "fica com a spec 009 ou 010" por "fica com a spec 009 (NGW-13)". |
| `specs/008-negocios-agendar-e-clientes/spec.md` | linha "Detalhe do horário (...)" com "ganha 'Remarcar'" (linha 68) e US-083 | "As listas da 009 (prévia e 'Para decidir') abrem o detalhe da NGW-04; o 'Remarcar' da 008 aparece ali sem tela nova." |
| `specs/010-negocios-acesso-e-publicacao/spec.md` | US-109 (o convite cria o cadastro, linha 506) | "O cadastro reusa o formulário da NGW-10 da spec 009." |
| `specs/010-negocios-acesso-e-publicacao/spec.md` | FR-016 (linha 653) | "A tabela bate com a escolha 1A da 009: só a dona edita catálogo, equipe, horários, regras e identidade; a gerência consulta e lança folgas; a profissional edita o próprio perfil público e as próprias folgas." |
| `specs/010-negocios-acesso-e-publicacao/` (plano, onde fala do resumo do salão) | resumo e limite do plano | "O uso do plano vem de `private.plan_usage`, criada pela 009." |

## 5. Spec 009, as três linhas da F30

`specs/009-negocios-catalogo-e-equipe/spec.md`:

- Tabela "O que já existe" (linha 73), coluna do banco: trocar "pronto num ramo, esperando o
  'pode enviar' do dono (frente F30)" por "**existe** (frente F30, na nuvem desde 02/12/2026)".
- "O que o dono providencia", item 2 (linha 839): trocar por "**'Pode enviar' da frente F30**:
  dado em 02/12/2026; as migrations `20261202130000` e `20261202130100` estão na nuvem."
- Dependências (linha 848): trocar "Frente F30 na `main`: ..." por "Frente F30 (na nuvem desde
  02/12/2026): desativar apaga as folgas e os bloqueios futuros e recusa novos num cadastro
  desativado."

## 6. `docs/engineering/ORQUESTRADOR.md`

Linha da frente na seção 5a:

> | F71 | `docs/009-adr-architecture` | spec 009, frente D (T006, T007, T089, T090, T092): prova da
> foto no Chromium da nuvem (12 MP; JPEG, PNG e WebP; 1x e 4x). O caminho do research R11 passou
> de 2 s em PNG e WebP com 4x, e o `image_picker` na web não converte para JPEG; decidida a
> saída do R11 (as duas versões pelo `canvas`, sem o `image` no Negócios). ADR-0037, nota no
> ADR-0035, `ARCHITECTURE.md` (seção 3.2 nova, tabelas, funções, mídia) e este texto da T092.
> A branch da prova ficou só local e foi apagada. Falta da frente D a T091 (espera a T085) | encerrada quando integrada |

Seção 3, item da 009: trocar "planos esperando o dono" por "plano aprovado em 03/12/2026
(P1 = B); ADR-0037 e arquitetura escritos (F71)".

Para a frente B: T072 soma `image_picker: 1.2.4` e `web: 1.1.2` (sem o `image`); T075 faz o
`CatalogPhotoUploader` pelo `canvas`; T077 não muda. A T008 também não muda: o cabeçalho do
`tasks.md` diz que a saída do R11 mexe em "T008, T075 e T077", mas a marca **(Saída R11)** está
na T072, não na T008 (vale corrigir o cabeçalho para "T072, T075 e T077"). O lockfile não
ganha versão nova do `web`.
