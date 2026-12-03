# Texto para o orquestrador (frente F da spec 008, T107 e T108)

Textos prontos para os arquivos que só o orquestrador edita. Cada bloco diz o arquivo, o lugar
exato e o texto. Nada aqui muda comportamento decidido: são as escolhas já aprovadas pelo dono
(02/12/2026 e 03/12/2026) e o estado da spec 008.

---

## 1. `docs/product/decisions.md` (T107)

### 1.1 Linha AGP (seção 6, "Seções sem resposta: o que adotamos por enquanto")

Trocar a linha inteira:

```
| Agenda (AGP) | Tempo real; encaixe por cima só para dona e profissional, com alerta; comanda no fechamento. |
```

por:

```
| Agenda (AGP) | Tempo real; encaixe é marcar fora das regras públicas (fora do passo, em cima da hora, além do horizonte e, com uma confirmação, fora da jornada), nunca por cima de outro compromisso (spec 008, escolha 1; a mesma correção que a spec 005 já apontou); comanda no fechamento. |
```

### 1.2 As 8 respostas de 02/12/2026

Já estão no `decisions.md`, no bloco **"Dono, 02/12/2026: "008, 009 e 010 como recomendado"."**
(item "Spec 008, escolhas 1 a 8, todas A"). Nada a acrescentar.

### 1.3 As respostas P1 a P3 do plano

Na seção 6, subseção **"Planos 008, 009 e 010 aprovados e primeira onda do Negócios
(03/12/2026)"**, logo depois do primeiro item ("**Aprovação:** ..."), um item novo:

```
- **Spec 008, P1 a P3 (todas A):** o que o salão marca conta no limite de horários futuros
  que a cliente marca pelo app (P1A; o salão continua marcando sem limite); o que o salão
  marca ou remarca já dentro do prazo de cancelamento ganha um prazo menor, igual ao tempo
  que faltava, e a cliente que cancela não fica "fora do prazo" (P2A); a profissional que
  digita o celular de uma ficha que ela não vê recebe "Já existe uma ficha com este celular"
  com o nome e usa essa ficha, que passa a aparecer para ela depois de marcar (P3A).
  Detalhes em `specs/008-negocios-agendar-e-clientes/checklists/escolhas-do-plano.md`.
```

---

## 2. `CLAUDE.md` (T108)

### 2.1 Seção 2, "Estado atual"

No item da fase, o trecho de hoje:

```
specs 008 a 010 (Horélia Negócios do beta: marcar para a cliente e ficha, serviços e equipe pelo salão, primeiros passos e publicação) aprovadas pelo dono em 02/12/2026, com os três planos aprovados em 03/12/2026 e a 009 em implementação (banco, Negócios, ferramenta e documentos em frentes; nada dela na `main` ainda).
```

passa a (ajustar o estado da 009 ao que estiver na `main` na hora de aplicar):

```
specs 008 a 010 (Horélia Negócios do beta: marcar para a cliente e ficha, serviços e equipe pelo salão, primeiros passos e publicação) aprovadas pelo dono em 02/12/2026, com os três planos aprovados em 03/12/2026 (008 com P1A, P2A e P3A); a 009 em implementação e a 008 com os documentos de ligação entre specs na `main` (specs 005, 006, 009 e 010 e a arquitetura, seção 3.3); o banco, o Negócios e o app da 008 esperam o banco da 009 na nuvem.
```

### 2.2 Seção 5, "Comandos", bloco "Contrato entre banco e apps, e disputa de horário"

Trocar o comentário da linha do `run.sh` e somar a medição das fichas (só quando T047 a T049
estiverem na `main`):

```bash
npx supabase db reset && supabase/tests/fixtures/generate.sh   # refaz as respostas de exemplo em supabase/tests/fixtures/rpc
supabase/tests/concurrency/run.sh                              # 10 sessões no mesmo horário: exatamente um vencedor (com os cenários 19 a 28 da spec 008: salão contra app, encaixe, remarcar, juntar e ficha com o mesmo celular)
psql "$DB_URL" -f supabase/tests/bench/measure_clients.psql   # spec 008: 5.000 fichas num salão; lista, ficha, marcar, encaixar e remarcar dentro das metas (SC-003, SC-004)
```

---

## 3. `docs/ROADMAP.md`, Fase 4 (T108)

Trocar as duas linhas:

```
- [ ] Agenda do dia e da semana em tempo real, encaixe, bloqueios
- [ ] Ficha da cliente e cadastro de cliente sem app
```

por:

```
- [ ] Agenda do dia e da semana em tempo real, encaixe, bloqueios (agenda e bloqueios na spec 005; marcar para a cliente, encaixe e remarcar pelo salão na spec 008)
- [ ] Ficha da cliente e cadastro de cliente sem app (spec 008)
```

---

## 4. `docs/engineering/WORKFLOW.md`, seção 4.5 (T108)

A seção 4.5 não tem lista por spec (o plano da 008 diz "casos da 005 a 007", mas eles não
estão lá). Proposta: logo depois da tabela, um parágrafo novo:

```
**Spec 008 (Horélia Negócios: marcar, encaixar, remarcar e ficha).** Os casos que se aplicam
a cada ação estão no [research.md da 008, R20](../../specs/008-negocios-agendar-e-clientes/research.md#r20-testes-e-casos-de-borda-de-fluxo-workflow-45-por-ação):
marcar e encaixar (NGW-22 e NGW-23) travam cliente, serviços, profissional, dia, hora e recado
enquanto enviam, e o pedido repetido devolve a mesma resposta; trocar serviço ou profissional
limpa o horário; o link `book?client=&date=&staff=` confere cada parâmetro; remarcar (NGW-26)
de um horário cancelado ou fechado mostra o estado e sai para a agenda; a observação (NGW-25)
guarda o texto e mostra a versão nova quando outra pessoa salvou antes; o pedido de junção
(CLI-47) aberto sem login convida a entrar e volta, e vencido ou já respondido mostra o
estado. A disputa é provada pelos cenários 19 a 28 de `supabase/tests/concurrency/`, e o fuso
pela hora local do salão (hora que não existe e hora repetida no pgTAP).
```

---

## 5. `specs/008-negocios-agendar-e-clientes/tasks.md`

Marcar T103 a T106 como feitas (commits no ramo `docs/008-cross-spec-notes`), T107 e T108 como
entregues por este arquivo, e aplicar os itens 1 a 4 acima conforme T121.
