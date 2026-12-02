# Quickstart: como provar serviços, equipe e horários pelo salão

**Plano**: [plan.md](plan.md) · **Contratos**: [contracts/](contracts/)

Guia de conferência, não de implementação. Os comandos são os do `CLAUDE.md` (seção 5).

## 1. Pré-requisitos

- Pilha local do Supabase (Docker; na sessão do Claude na nuvem, `dockerd` e
  `SUPABASE_INTERNAL_IMAGE_REGISTRY=docker.io`). Sem Docker, o pgTAP roda no CI e o relatório
  diz que não rodou aqui.
- `apps/negocios/config/dev.json` copiado do exemplo, apontando para a pilha local.
- O `seed.sql` com os salões de exemplo: **Salão A** (Studio Bela Flor, plano Flor, três
  profissionais ativas, horários marcados na semana, um serviço sem ninguém), **Salão B**
  (Espaço Dália, com Paula, que também atende no A, PER-03) e um salão **suspenso** e um
  **encerrado**. Contas: dona, gerência e profissional de cada salão, suporte e admin.

## 2. Banco local

```bash
npx supabase db reset                 # migrations + seed
npx supabase test db                  # pgTAP, incluindo 160 a 167 e 070, 116, 131 ampliados
npx supabase db lint --schema public,private --fail-on error
supabase/tests/fixtures/generate.sh   # respostas de exemplo das funções novas
supabase/tests/concurrency/run.sh     # cenários 16 a 18 junto com os antigos
```

O que cada arquivo prova está em [contracts/policies.md](contracts/policies.md#4-o-que-o-pgtap-prova).

## 3. Negócios no Chrome, à mão (cada história)

```bash
cd apps/negocios && flutter run -d chrome -t lib/main_dev.dart --dart-define-from-file=config/dev.json
```

Entre como a dona do Salão A, com o app da cliente aberto no mesmo salão (prévia web ou
celular), e o relógio do computador num fuso diferente do salão.

| História | Passos | Esperado |
|---|---|---|
| US-090 serviços | criar "Escova modelada" (fixo, R$ 70,00, 50 min) com Ana; salvar outro sem ninguém; mudar o preço de um serviço com 3 horários; pausar um com horários; excluir um sem horários; mover um para cima pelo teclado | o novo aparece no fim de Cabelo e para a cliente em até 60 s; o sem ninguém mostra o aviso e a cliente não vê; a prévia diz "3 horários já marcados continuam com o preço…"; a pausa mostra a lista, e a agenda marca "serviço indisponível"; a ordem vale para a cliente |
| US-091 equipe | tentar a quarta ativa no Flor; desativar Paula (4 horários, 1 folga, 2 bloqueios); lançar folga para ela; reativar; "Eu também atendo" | aviso do plano Buquê; a prévia lista os 4 horários, a folga e os 2 bloqueios; a folga é recusada ("Esta profissional está desativada"); reativada sem a folga e os bloqueios; a dona entra na equipe e ocupa vaga |
| US-091 serviços da profissional | desmarcar um serviço de Ana com 2 horários nele | a prévia lista os 2; a agenda mostra "Não faz mais este serviço" |
| US-092 horários | quarta 9h às 12h e 13h às 20h; sábado de 8h–18h para 8h–14h com Ana e Paula até 18h; recesso de 24/12 a 02/01 com horário em 26/12; abrir o Natal e fechar de novo com horário | horário vale para a cliente; a prévia "A jornada de Ana e de Paula passa a terminar às 14h no sábado"; confirmado, as jornadas mudam juntas e o histórico tem `work_schedule.trimmed`; o recesso é recusado com o horário de 26/12; tudo escrito em "horário de Brasília", nunca no fuso do computador |
| US-093 folgas | como gerência: férias de Ana de 06/01 a 15/01 com "viagem"; férias sobre um horário; cancelar uma folga que já começou | aceita e os horários livres de Ana somem; a sobreposta é recusada com a lista; a começada encerra só o resto; a cliente nunca vê o motivo |
| US-094 regras | antecedência 2 h; prazo 48 h; horizonte 400 dias | a cliente não vê horário a menos de 2 h; o aviso "Vale para os agendamentos novos" antes de salvar; 400 recusado com "de 1 a 365 dias"; o histórico mostra antes e depois |
| US-095 identidade e fotos | escolher uma cor clara; frase com 81 caracteres; foto sem a declaração; a 13ª da galeria; uma foto do portfólio sem serviço | tom sugerido com o código escrito e a prévia do topo e do cartão; contador recusa; foto não publicada; recusa do limite; recusa sem serviço |
| US-096 papéis e salões | como gerência, tentar editar preço; como dona do A, abrir o endereço de um serviço do B; trocar de salão com um formulário aberto; abrir as telas no salão suspenso e no encerrado; abrir como suporte | só consulta; estado "não encontrado" com saída; a tela recarrega com o salão novo e pergunta antes de perder o digitado; suspenso edita com o aviso e nada aparece para a cliente; encerrado só lê; suporte só lê |
| US-097 a cliente | com a sacola aberta no app da cliente, pausar o serviço; abrir um link antigo de profissional desativada | a confirmação confere e mostra o que mudou; estado da 004 com saída para o perfil |
| US-098 dados de quem saiu | apagar os dados de Paula desativada; tentar numa ativa; abrir um horário passado com Paula; reativar | foto, especialidades, apresentação e portfólio somem; ativa não tem a opção; o passado mostra o nome sem foto; volta sem dados |

## 4. Ferramenta do admin

Dentro de `tools/catalog_import` (passo a passo no README dela):

```bash
fvm dart run bin/catalog.dart check  --sheet <xlsx> --photos <pasta>                  # avisa "o salão edita pelo Negócios desde …"
fvm dart run bin/catalog.dart import --env local --sheet <xlsx> --photos <pasta>      # recusa salon_edited_since_import, nada gravado
fvm dart run bin/catalog.dart import --env local --sheet <xlsx> --photos <pasta> --replace-salon-edits
fvm dart run bin/catalog.dart reconcile --env local                                  # apaga os arquivos dos dados apagados que sobraram
```

Esperado: salão nunca editado importa como na 004; editado recusa com a data; com a opção
grava, e o resumo mostra `time_off_released`, `blocks_released` e a substituição, que também
fica no histórico.

## 5. Ponta a ponta no Chrome

No `e2e.yml`, ao lado do E24 e do E25, contra a pilha local do runner (nunca a nuvem):

| Cenário | Fluxo |
|---|---|
| **E50** | a dona cria um serviço, muda o preço de outro com horário marcado (prévia), pausa um com horário; o horário segue com o preço antigo e a agenda marca "serviço indisponível" |
| **E51** | a dona desativa uma profissional com horários e folga (prévia com números), cancela um dos horários pela folha, reativa; a folga não volta |
| **E52** | a dona diminui o sábado com ajuste das jornadas; o horário marcado fora fica "fora da jornada"; um recesso sobre horário é recusado com a lista |
| **E53** | a gerência só consulta serviços e lança uma folga; a dona do outro salão não abre nada por link |

```bash
bash tools/e2e/run.sh e5      # só os cenários desta spec
```

## 6. Com pessoas

Roteiro do SC-001: três donas do beta, cada uma muda um preço, cria um serviço, desativa uma
profissional e muda um horário sozinha, cronometrado (meta: até 10 minutos no total), no
computador e no celular. O SC-002 é medido no beta (30 dias sem pedido de recarga ao admin).

## 7. Na nuvem

Igual às specs anteriores: o orquestrador leva para a `main` só com a cadeia verde no local; o
`main.yml` aplica as migrations no projeto único (ADR-0021). O Claude nunca aplica migration
na nuvem. O banco da 009 sobe antes do Negócios da 009, porque as telas chamam funções novas.

Depois do deploy, o dono confere no SQL Editor:

```sql
select count(*) from private.salon_catalog_edits;                       -- 0 antes de qualquer salão editar
select proname from pg_proc where proname in
  ('get_salon_services', 'preview_salon_change', 'update_business_hours', 'erase_staff_member_data');  -- 4 linhas
select pg_get_function_arguments('public.admin_import_salon_catalog'::regproc);  -- com p_replace_salon_edits
```

E, no Negócios publicado (spec 005/010), entra como dona de um salão de teste e repete os
passos da US-090 e da US-092 do item 3. Nenhuma chave nova é necessária.
