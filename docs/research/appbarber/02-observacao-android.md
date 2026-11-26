# AppBarber Cliente no Android: telas, fluxos e estados

- Fonte: o app rodando no BlueStacks do dono, percorrido em 25/11/2026 numa sessão local
  do Claude Code, por `adb` (captura de tela, árvore de interface com `uiautomator` e
  toques com `input tap`). Primeiro como convidada, depois com a conta real do dono, que
  ele mesmo digitou.
- Versão **6.2.0** (a mesma do iOS), Android 7.1, tela de 600 × 1067 dp (densidade 240,
  fonte do sistema em 1,0).
- Capturas e árvores ficam fora do git, em `research-artifacts/appbarber/android/r2/`.
  Cada achado cita a captura pelo número (`NN-nome`).
- Dados pessoais da conta, nomes de profissionais e de quem avaliou não entram aqui.
  Os estabelecimentos aparecem como "barbearia A", "barbearia B" e "barbearia do dono".
- Complementa `01-observacao-ios.md` e `02-observacao-ios-login-e-agendamentos.md`. O que
  as gravações do iOS já mostraram e o Android confirmou fica resumido; o foco é o que é
  novo ou corrige o que se pensava.

Tudo abaixo é **observado**, salvo quando marcado **inferido** ou **desconhecido**.

---

## 1. Como convidada

### Início (01, 22 a 24)

- "Seja bem-vindo", data do dia, dois ícones no topo (lista de espera e notícias), campo
  "Encontre um estabelecimento" e carrossel de 4 banners do próprio app.
- "Próximos a você": lista ordenada por distância, sem fim aparente (passou de 30 km e
  de outras cidades). Cada linha tem logo, nota, nome, endereço completo e distância.
- Sem "Último agendamento" nem "Últimos acessos" (só aparecem com conta, seção 2).

### Buscar (04 a 06)

- Campo de busca e três chips: **Nome**, **Cidade**, **Próximas**. O chip escolhido
  troca o ícone e o texto de ajuda do campo.
- Sem chip escolhido: estado vazio com "Encontre um estabelecimento" e uma linha de ajuda.
- Carregando: **esqueleto** (círculos e barras cinza no lugar de cada linha) (05).

### Ícones do topo para convidada (07, 08)

- O **sino** leva direto à tela de login.
- O ícone de **pessoa com relógio** abre uma tela em branco (08c). Com conta, ele mostra
  a lista de espera (seção 2). **Inferido:** falta tratar o caso sem login.

### Perfil do estabelecimento (09 a 16, 25 a 27)

- Cabeçalho com foto, voltar, nota em estrelas, nome, endereço e ícone de expandir.
  Na aba Detalhes aparece um botão de mapa no canto superior direito.
- **As abas mudam de um estabelecimento para outro.** A barbearia A mostrou Serviços,
  Detalhes, Profissionais, Produtos, Pacotes, Assinaturas e Avaliações (Produtos, Pacotes
  e Assinaturas vazios: "Nenhum item para exibir"). A barbearia B mostrou só Serviços,
  Detalhes, Profissionais, Pacotes e Avaliações. A barbearia do dono tem também
  **Fidelidade**. **Inferido:** cada aba é ligada pelo estabelecimento ou pelo plano dele.
- **Serviços:** busca e lista sem categorias. Cada linha: nome, preço (às vezes "A partir
  de:"), ícone de relógio com duração e botão "Agendar". Houve serviço de R$ 0,00 "a partir
  de" (consultoria).
- **Detalhes:** Sobre, Comodidades (4 ícones riscados quando não há: wi-fi,
  acessibilidade, estacionamento, espaço infantil; "toque no item para mais
  informações"), Horário de atendimento, Meu endereço, Formas de pagamento em chips,
  Redes sociais (WhatsApp). Campos vazios mostram "Não informado".
- **Profissionais:** busca, lista com foto, nome e "Ver mais". "Ver mais" abre uma **folha
  inferior** com foto grande, nome e descrição ("Sem observações para esse profissional"
  quando vazia). Não há botão de agendar com a profissional (16).
- **Pacotes:** cartão com logo, nome, descrição curta e a linha informativa "Comprar agora
  por R$ X" (com ícone de informação, não é botão). Tocar no cartão abre o detalhe: a
  regra do pacote e cada serviço incluído com "De R$ X por R$ Y" e a quantidade ("4x")
  (25 a 27). Para convidada não aparece botão de compra.
- **Avaliações:** lista com nome de quem avaliou, data, estrelas e comentário opcional.

### Agendar como convidada (17, 18)

1. "Agendar" na linha do serviço abre a tela de agendar: mês e ano, botão de calendário,
   faixa de 7 dias a partir de hoje e "Selecione o profissional" com avatares.
2. Sem profissional: aviso "Escolha um profissional para buscar os horários disponíveis".
3. **Ao tocar na profissional, o app pede login.** A convidada vê serviço, dia e equipe,
   mas não vê horários.

No iOS, o login apareceu ao tocar em "Agendar". No Android, aparece um passo depois,
ao buscar horários.

### Entrar e cadastrar (02, 19 a 21)

- Tela "Faça login para continuar": Facebook (selo "Será descontinuado"), Google, "email
  ou telefone", **"Código de acesso único"** e "Novo cadastro". Sem Apple no Android.
- **E-mail ou telefone:** um campo para os dois e senha; botões "Acessar" e "Recuperar senha".
- **Código de acesso único:** pede o e-mail e envia um código por e-mail ("Solicitar
  código"). **Isso corrige o relatório 02 do iOS**, que tomou "access code" por um código
  do estabelecimento. É um login sem senha por código no e-mail, o mesmo caminho que a
  Horélia escolheu no ADR-0011.
- **Novo cadastro:** nome completo, celular com seletor de país (bandeira), e-mail e senha
  com botão de mostrar. Rodapé: "Acessando você concorda com os termos de uso".
  Nascimento e gênero ficam para depois, em "Meus dados".

---

## 2. Com conta

### Início (30, 54)

- "Olá" com o primeiro nome.
- **Último agendamento:** cartão com o logo, o estabelecimento e o serviço. **Tocar nele
  abre a tela de agendar com o mesmo serviço e a mesma profissional já escolhidos e os
  horários carregados** (agendar de novo em um toque).
- **Últimos acessos:** avatares com nota e o link "Editar".
- A aba Agendamentos ganha um **selo com o número** de agendamentos futuros (81).

### Lista de espera e notícias (31, 32)

- **Pessoa com relógio = Lista de espera.** Vazia: "Nenhum item para exibir".
- **Sino = Notícias:** filtro por estabelecimento, abas "Não lidas" e "Lidas"; vazio
  "Nenhuma notícia". É o mural de avisos do estabelecimento, não uma central de
  notificações do app.

### Agendar (54 a 63, 74 a 76)

- Carregando: esqueleto nos avatares e três pontos animados no lugar dos horários (54).
- Com profissional e dia: "Horários disponíveis", agrupados por período ("Manhã · 5
  horários", "Tarde · 11 horários") em grade de 3 colunas. Só aparecem horários livres:
  um horário ocupado some da grade.
- **O passo dos horários muda por estabelecimento:** 20 min na barbearia do dono, 15 min
  na barbearia B (74).
- **Botão "Layout"** (flutuante): troca para a lista vertical de **todas as profissionais,
  cada uma com os seus horários**, com o aviso "Layout com lista de profissionais em modo
  vertical" (56). Funciona como "qualquer profissional", embora o app não use esse nome.
- **Botão de calendário:** abre os meses em rolagem vertical (novembro, dezembro,
  janeiro...). Os dias não mostram disponibilidade nem ficam apagados no passado (59).
- **Dia sem vaga:** "Nenhum horário disponível" com a explicação e o botão **"Lista de
  espera"**. O botão abre a confirmação "Deseja ser adicionado na Lista de Espera para
  <serviço> com <profissional> em <data>?" com SIM e NÃO (57, 58). Não confirmamos.
- **Folha de confirmação** ao tocar num horário (62): estabelecimento e data por extenso,
  cartão com serviço, profissional, preço, faixa de horário com duração e a data grande à
  direita; "Alterar serviço"; chave "Não quero conversar durante o atendimento"; "Alguma
  observação?" (recolhida); "Confirmar agendamento" e "Adicionar ao carrinho".
- **Carrinho (Checkout)** (63 a 65, 70 a 72): "Confira os itens adicionados e confirme seu
  agendamento", cada item com X para remover, "Adicionar mais serviços" (volta ao perfil do
  estabelecimento), Total e "Agendar". No perfil, uma barra fixa "Ver itens no carrinho"
  com contador. "Cancelar" no topo pede confirmação e esvazia tudo.

### Agendamento confirmado (76 a 89)

Para ver esta parte, o dono autorizou um agendamento real. Ele pediu para não usar a
barbearia dele, então foi marcado na barbearia B, para quatro dias depois, e **cancelado
logo após as capturas**.

1. "Confirmar agendamento" leva à tela **"Meus itens"**, com o aviso "Horário agendado com
   sucesso!", o estabelecimento com botão de mapa, e três ações: **Criar lembrete**,
   **Adicionar lembrete ao calendário do celular** e **Confirmar presença**. Abaixo, os
   itens (serviço, horário, profissional, data, preço com lixeira), o total e a faixa
   "Este estabelecimento não aceita pagamento online".
2. Na mesma hora abre a folha **"Lembrete de agendamento · Quanto tempo antes?"**, com
   opções de 15 a 60 min (de 5 em 5), 2 a 10 h, 12 h e 24 h, e "Voltar" (77, 78). A opção
   escolhida vira "Remover lembrete". **Inferido:** é um lembrete local do aparelho
   (Notifee, ver `03-tecnologia.md`).
3. "Adicionar lembrete ao calendário do celular" grava o evento direto no calendário,
   **sem abrir a tela do sistema** (usa a permissão de calendário), e vira "Remover
   lembretes no calendário" (80).
4. Logo depois, o app chamou o **pedido de avaliação da Play Store** (In-App Review). No
   emulador a janela não desenhou, mas ficou na frente até ser fechada (81).
5. **Agendamentos** mostra o cartão: logo, estabelecimento, preço, "Itens: <serviço> -
   <hora>", data grande, "Ver detalhes" (volta a "Meus itens") e **lixeira** (81, 82).
6. **Cancelar:** lixeira → "Tem certeza que deseja cancelar esse agendamento?" → SIM →
   aviso "Comanda cancelada com sucesso!" e lista vazia (88, 89). **Não pede motivo** e não
   mostrou prazo nem multa (o FAQ diz que o prazo depende do estabelecimento).
7. **Remarcar não aparece** no cartão nem em "Meus itens": o FAQ manda cancelar e marcar
   de novo. O bundle tem textos de "reagendar" ligados ao histórico (`03-tecnologia.md`),
   então pode existir para atendimentos passados (**inferido**).
8. Nenhuma notificação do app chegou no emulador depois de agendar nem de cancelar.
   **Desconhecido:** se num celular de verdade chega push de confirmação. O emulador tem o
   Google Play Services instalado.

"Confirmar presença" não foi tocado, porque avisa o estabelecimento.

### Fidelidade e avaliar (66 a 69)

- **Fidelidade** (na barbearia do dono): "Meus pontos" com o saldo, "Ver histórico"
  ("Histórico de Fidelidade", vazio), "Itens disponíveis" com busca e chips Todos /
  Produtos / Serviços; vazio "Nenhum item disponível para resgate".
- **Favoritar:** coração no cabeçalho do perfil, só com conta.
- **Avaliar estabelecimento** abre uma folha com estrelas (o rótulo muda com a nota, ex.:
  "Excelente"), comentário opcional com exemplo, "Não avaliar" e "Confirmar". O app deixou
  abrir sem atendimento concluído. **Desconhecido:** se aceita a nota sem atendimento.
  Não enviamos.

### Menu (34 a 53)

Itens iguais aos do iOS. O que cada um mostrou:

| Item | O que tem |
|---|---|
| Engrenagem no cabeçalho | atalho para Preferências |
| Meus Dados | nome, celular, data de nascimento, gênero (Masculino, Feminino, Outros), "Salvar" e **"Excluir conta"** (o toque em "Excluir conta" foi bloqueado pela proteção do modo automático do agente; a confirmação não foi vista) |
| Meus Acessos | método vinculado (Google) e "Vincular acesso" com e-mail |
| Endereço | país, CEP, endereço, número, bairro, complemento, estado e cidade |
| Favoritos | vazio "Nenhum estabelecimento encontrado" |
| Meus cartões | ilustração e "Adicionar novo cartão" (não aberto) |
| Assinaturas | filtro por período; vazio |
| Pacotes ("Meus Pacotes") | vazio |
| Segurança | senha atual, nova senha, confirmar |
| Histórico | **filtro por período** (data inicial e final, seletor de data do Android) e "Pesquisar". Com um ano de período não achou o último agendamento do dono (36 a 38). **Inferido:** o histórico só lista atendimentos concluídos ou um tipo de registro que a conta não tinha |
| Perguntas frequentes | acordeão em 4 grupos (seção 3) |
| Preferências | **Aparência** (claro, escuro ou do aparelho), **Idioma** e **Privacidade** com a chave "Coleta de dados de uso" **ligada por padrão**. Não há preferências de notificação |
| Termos de uso | link externo |
| Sair, nome do app e versão | |

**Corrige o feature map:** o app não é "só tema escuro". Ele segue o tema do aparelho e
deixa escolher; o iOS do dono estava em modo escuro.

---

## 3. Regras que o FAQ do app declara (41, 42)

O FAQ é do próprio app e vale como regra declarada (não verificada):

- Sem horário: entrar na lista de espera ou chamar a barbearia pelo WhatsApp do perfil.
- **Remarcar ou cancelar:** cancelar pela lixeira em Agendamentos e marcar de novo. Cada
  barbearia pode ter **prazo limite de cancelamento** (exemplo dado: até 2 horas antes);
  sem o botão, a pessoa tem que falar com o estabelecimento.
- **Agendar para outra pessoa:** escrever na observação quem vai ser atendido. Duas
  pessoas no mesmo horário: dois agendamentos separados.
- **Avaliar:** depois do atendimento o app manda uma notificação pedindo avaliação; também
  dá para avaliar pelo histórico.
- **Assinatura:** recorrente, com renovação automática nas condições do estabelecimento.
  Excluir o cartão não cancela a assinatura. Serviço fora do plano é cobrado. O acúmulo de
  serviços não usados é regra de cada estabelecimento.
- Cobrança depois de cancelar pode acontecer se o ciclo já foi faturado; a orientação é
  falar com o estabelecimento.

---

## 4. Estados vistos

| Estado | Onde | Como aparece |
|---|---|---|
| Carregando | busca, agendar | esqueleto; três pontos animados (05, 54) |
| Vazio | busca, abas do perfil, agendamentos, favoritos, pacotes, assinaturas, lista de espera, notícias, fidelidade | texto curto, às vezes com ilustração ("Nenhum item para exibir", "Você não possui agendamentos.") |
| Sem vaga | agendar | título, explicação e botão de lista de espera (57) |
| Erro | início, ao voltar ao app | "Oops! Ocorreu um problema ao buscar os dados. Deseja tentar novamente?" com "Tentar novamente", e **a mensagem técnica do erro na tela** (73) |
| Sucesso | agendar, cancelar | faixa verde no topo e aviso na tela (76, 89) |
| Confirmações | lista de espera, esvaziar carrinho, remover lembrete, cancelar | diálogo nativo do Android com SIM e NÃO |
| Sem conta | agendar, menu, agendamentos, sino | tela de login inteira |

Sem internet não foi testado: ligar o modo avião no BlueStacks derruba o próprio `adb`.

## 5. Mercado

- Há pelo menos uma barbearia no AppBarber em **Santo Antônio da Platina**, cidade do beta
  da Horélia, com fidelidade e pacotes ligados.
- A barbearia mais próxima do emulador (Itapetininga/SP) e várias outras têm nota 5,0.
  **Inferido:** a nota média quase sempre perto de 5 diz pouco para escolher.

## 6. O que ficou de fora

Por decisão do dono (26/11/2026), estes itens saem do estudo: a Horélia desenha cada um do
jeito dela, sem precisar ver como o AppBarber faz.

- Confirmação de "Excluir conta" (o toque foi bloqueado pela proteção do agente).
- Push num celular real: confirmação, lembrete, pedido de avaliação.
- Pagamento antecipado, cupom e Pix: a barbearia testada não aceita pagamento online.
- Comprar pacote e assinar plano com conta (não testado para não gerar cobrança).
- Sem internet (o modo avião derruba o próprio `adb`).
