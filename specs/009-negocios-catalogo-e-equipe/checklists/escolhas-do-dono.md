# Escolhas do dono: spec 009 (serviços, equipe e horários pelo salão)

**Para quem**: o dono do produto. **Criado**: 02/12/2026.

Cada escolha é um ponto em que o produto precisa decidir e nenhum documento aprovado
decidiu. A spec está escrita com a recomendação de cada uma, marcada no texto como "(a
confirmar com o dono: escolha N)". Responder "como recomendado" aprova as oito; trocar uma
depois do plano custa refazer a parte que ela toca.

**Respondidas em 02/12/2026**: o dono aprovou as oito como recomendado (1A, 2A, 3B, 4A, 5A,
6B, 7A e 8A).

---

## Escolha 1. Quem muda serviços, preços, equipe, horários e regras

**O que a pessoa vê.** A Carla é da gerência e recepção do Studio Bela Flor. Uma cliente
liga perguntando o preço novo da progressiva, que a dona combinou subir para R$ 280,00. A
Carla abre o Horélia Negócios e vê a progressiva a R$ 250,00, sem botão de editar. Ela
precisa pedir à dona.

| Opção | Como fica |
|---|---|
| **A. Só a dona** (como hoje) | a dona muda tudo; a gerência só consulta e lança folgas; a profissional edita o próprio perfil e as próprias folgas. É o que a spec 001 (FR-014) e a spec 004 (FR-021) já decidiram e o banco já faz |
| B. Dona e gerência | a gerência muda serviços, preços, equipe, horários e regras como a dona; a dona continua sendo a única que convida e mexe na assinatura |
| C. Gerência muda o dia a dia | a gerência muda horários, jornadas, fotos e descrição dos serviços, mas não preço, equipe, regras nem identidade |

**Recomendação: A.** É o que já está aprovado e no banco, e preço e equipe mexem no dinheiro
e no plano da dona; se no beta as donas pedirem, a C entra depois sem refazer nada.

Respondido em 02/12/2026: A.

---

## Escolha 2. Preço diferente por profissional

**O que a pessoa vê.** No Ateliê Íris, a Íris (dona) cobra R$ 120,00 pelo corte e a Júlia,
que acabou de entrar, cobra R$ 90,00. Hoje o serviço tem um preço só. Com preço por
profissional, a cliente que escolhe "Com quem?" vê "Íris · R$ 120,00" e "Júlia · R$ 90,00",
e em "Sem preferência" vê "a partir de R$ 90,00".

| Opção | Como fica |
|---|---|
| **A. Um preço por serviço** (como hoje) | preço e duração iguais para quem atender; a dona que quer preços diferentes cria dois serviços ("Corte com a Íris"). É a Q3 da spec 004, aprovada em 23/11/2026 |
| B. Preço próprio, opcional, por profissional | a dona pode pôr um preço diferente para uma profissional; o resto segue o preço do serviço. Muda o "Com quem?", a revisão do agendamento e o cartão do serviço no app da cliente |
| C. Preço e duração por profissional | como B, e também a duração (a Júlia leva 50 minutos, a Íris 40). Muda também o cálculo dos horários livres da spec 005 |

**Recomendação: A.** Reabrir a Q3 mexe em telas aprovadas do app da cliente e na agenda da
spec 005; a saída de dois serviços resolve o beta, e a B pode entrar depois sem quebrar o
que existe.

Respondido em 02/12/2026: A.

---

## Escolha 3. Diminuir o horário do salão quando há jornadas além dele

**O que a pessoa vê.** O Espaço Dália abre no sábado das 8h às 18h, e a Ana e a Paula
trabalham até 18h. A dona decide fechar às 14h. Hoje o banco recusa: ela teria de abrir a
jornada da Ana, cortar para 14h, salvar, fazer o mesmo com a Paula e só então mudar o
salão.

| Opção | Como fica |
|---|---|
| A. Recusar e pedir uma por uma (como o banco faz hoje) | a tela diz "A jornada de Ana e de Paula passa das 14h no sábado. Ajuste antes", com um atalho para cada jornada |
| **B. Ajustar junto, com confirmação** | a tela mostra "A jornada de Ana e de Paula passa a terminar às 14h no sábado; 5 horários marcados ficam fora da jornada e continuam valendo" e, ao confirmar, muda o salão e as jornadas numa gravação só |

**Recomendação: B.** É uma ação que a dona entende ("o salão fecha às 14h") e a lista antes
de confirmar evita surpresa; a A transforma uma mudança simples em cinco telas.

Respondido em 02/12/2026: B.

---

## Escolha 4. A mudança vale na hora ou só ao "publicar alterações"

**O que a pessoa vê.** A dona do Studio Bela Flor passa a noite arrumando o cardápio: sobe
três preços, cria dois serviços e pausa um. Com "na hora", cada mudança aparece para as
clientes assim que ela salva. Com "publicar", ela vê "4 mudanças não publicadas" e as
clientes só veem quando ela toca em "Publicar".

| Opção | Como fica |
|---|---|
| **A. Vale na hora** | cada "Salvar" já vale para a cliente (em até 60 segundos, como na spec 004); pausar é o jeito de esconder um serviço que ainda está pela metade |
| B. Rascunho e "Publicar alterações" | as mudanças ficam num rascunho do salão até a dona publicar tudo junto; precisa guardar duas versões do catálogo e decidir o que a agenda usa no meio do caminho |

**Recomendação: A.** É como o banco já funciona e como a dona espera ("mudei o preço");
a B dobra o trabalho e cria dúvida sobre qual preço vale para quem agenda no meio.

Respondido em 02/12/2026: A.

---

## Escolha 5. Identidade e fotos passam pela Horélia antes de aparecer?

**O que a pessoa vê.** A dona do Ateliê Íris troca a capa e põe 6 fotos no portfólio da
Júlia. Com "na hora", as clientes já veem as fotos novas. Com "análise antes", a dona vê
"Em análise pela Horélia" e as clientes continuam vendo a capa antiga até o admin aprovar.

| Opção | Como fica |
|---|---|
| **A. Aparece na hora; a Horélia modera depois** (como a spec 004, Q8b) | a Horélia pode tirar do ar qualquer foto ou serviço, com motivo, e a dona vê o motivo |
| B. Análise antes de aparecer | toda foto e toda troca de identidade espera o admin; o antigo continua no ar até a aprovação |
| C. Só a identidade (logo, capa, cor, frase) passa por análise | fotos de serviço e portfólio aparecem na hora |

**Recomendação: A.** Mantém a regra aprovada da spec 004 e não cria fila para o admin no
beta, que tem poucos salões convidados; se aparecer abuso, a C é a próxima.

Respondido em 02/12/2026: A.

---

## Escolha 6. Dados pessoais de quem saiu da equipe

**O que a pessoa vê.** A Paula saiu do Espaço Dália e pediu que tirassem as fotos dela. A
dona desativa a Paula: ela some do app da cliente, mas a foto, a apresentação e as 20 fotos
do portfólio continuam guardadas, e a dona não tem como apagar.

| Opção | Como fica |
|---|---|
| A. Só desativar (como hoje) | os dados ficam guardados, escondidos do público, e voltam se a dona reativar |
| **B. Apagar os dados de uma desativada, quando a dona quiser** | a dona escolhe "Apagar dados pessoais": foto, especialidades, apresentação e portfólio são apagados de vez; o nome fica só nos horários passados |
| C. Apagar sozinho depois de um prazo | 90 dias depois de desativada, o sistema apaga os dados pessoais, com aviso à dona antes |

**Recomendação: B.** Atende o pedido da profissional (LGPD) sem apagar nada que a dona
queira guardar para reativar; o prazo da C pede regra jurídica que ainda não temos (validar
com o advogado).

Respondido em 02/12/2026: B.

---

## Escolha 7. Salão suspenso pela Horélia pode editar?

**O que a pessoa vê.** O admin suspendeu o Studio Bela Flor porque uma foto da galeria tinha
telefone e preço escritos. A dona abre o Negócios para trocar a foto. Com "pode editar", ela
troca e pede para voltar; as clientes não veem nada até o admin reativar. Com "só leitura",
ela vê tudo travado e precisa mandar a foto nova para o admin.

| Opção | Como fica |
|---|---|
| **A. Pode editar; nada aparece até voltar** | a tela diz "Seu salão está suspenso. As mudanças aparecem quando ele voltar"; a agenda segue como a spec 005 manda (os horários marcados continuam) |
| B. Só leitura enquanto suspenso | nada muda até o admin reativar; correções passam pelo admin |

**Recomendação: A.** A suspensão costuma ser para corrigir algo, e deixar a dona corrigir
encurta a volta; nada fica público enquanto isso.

Respondido em 02/12/2026: A.

---

## Escolha 8. A importação do admin depois que o salão edita sozinho

**O que a pessoa vê.** O admin importou o Espaço Dália em novembro. Em dezembro, a dona subiu
três preços e desativou a Paula pelo Negócios. Em janeiro, a dona manda ao admin uma planilha
antiga com um serviço novo, e o admin importa. Sem trava, os três preços voltam ao valor de
novembro, e a Paula volta ativa.

| Opção | Como fica |
|---|---|
| **A. Recusar, salvo confirmação do admin** | a importação de um salão que já editou pelo Negócios é recusada inteira, dizendo desde quando o salão edita; o admin só grava confirmando "substituir o que o salão mudou", e isso fica no histórico |
| B. Importar sempre (como hoje) | a importação grava por cima; cuidar é responsabilidade do admin |
| C. Importar só o que é novo | a importação só acrescenta (serviço ou profissional nova) e nunca muda nem pausa o que existe |

**Recomendação: A.** Protege o trabalho da dona sem tirar do admin a ferramenta para uma
recarga combinada; a C parece segura, mas deixa o salão com metade de cada versão.


Respondido em 02/12/2026: A.