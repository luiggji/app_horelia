# AppBarber Cliente no iOS: o que a gravação mostra

- Fonte: gravação de tela enviada pelo dono em 12/11/2026 (2 min 05 s, iPhone, app em
  inglês porque o aparelho está em inglês).
- Versão observada: **AppBarber Cliente 6.2.0**. A splash mostra "appbarber by Zucchetti".
- A gravação fica fora do repositório (tem dados pessoais e material de terceiros).
- Minutos entre parênteses são aproximados (amostragem a cada 1 a 2,5 s).

Tudo abaixo é **observado** na gravação, salvo quando marcado **inferido** ou **desconhecido**.

---

## 1. Navegação

Barra inferior com **4 abas**: Home, Search, Appointments, Menu. Tema escuro com azul
como cor de ação.

## 2. Telas

### Home (0:02)

- Saudação com o primeiro nome e a data do dia.
- Dois ícones no topo: um de pessoa com relógio (função **desconhecida**) e um sino.
- Campo "Find a establishment" (leva à busca).
- "Last appointment": cartão com o estabelecimento e o serviço do último agendamento.
- Carrossel de 4 banners institucionais do próprio app (agendar sem fila, pagar pelo
  app, ganhar pontos, receber lembretes).
- "Last accesses": avatares dos estabelecimentos visitados, com nota, e link "Edit".

A Home é centrada nos estabelecimentos que a pessoa já usa. Não há descoberta por
categoria nem por serviço.

### News (0:07)

- Filtro por estabelecimento, abas "Unread" e "Read", filtro por data inicial e final.
- Vazio: "No news. Here you can see all the news posted by the establishment."
- Como se chega nela (sino ou outro ícone): **inferido**, não dá para ver o toque.

### Search (0:12 e 1:52)

- Três modos em chips: **Name**, **City**, **Near you**.
- "Near you" lista estabelecimentos com avatar, nota, endereço completo e distância em
  metros (270 m, 450 m, 540 m).
- Busca por nome ("Ferrari") retorna resultados do Brasil inteiro (SP, PR, MG), sem
  ordenar por proximidade.
- Vazio com ilustração: "Find a establishment".
- Não há filtro por serviço, preço, nota ou disponibilidade.

### Perfil do estabelecimento (0:57 a 1:22)

- Cabeçalho: galeria de fotos em carrossel, voltar, um ícone de cartão com ponto
  vermelho (função **desconhecida**), coração de favorito, nota em estrelas (5.0), nome,
  endereço com ícone de expandir.
- Tocar no endereço abre o app de mapas do sistema por link (`maps://?q=...&ll=lat,lng`).
  Sem o Apple Maps instalado, o app mostra erro "Unable to open the map". Não há mapa embutido.
- Ao rolar, o cabeçalho encolhe e fica só o nome.
- **8 abas**: Services, Details, Professionals, Products, Loyalty, Bundles,
  Subscriptions, Reviews.

| Aba | Conteúdo |
|---|---|
| Services | busca de serviço; lista simples (sem categorias) com foto, nome, preço, duração e botão "Schedule". Ex.: Cabelo R$ 35,00 · 20 min; Cabelo e Barba R$ 60,00 · 40 min |
| Details | About, Amenities (ícones tocáveis: wi-fi, acessibilidade, estacionamento, infantil), Opening hours por dia com dois turnos e selo "Today", endereço, Payment methods (Dinheiro, Cartão de Crédito, Cartão de Débito), Social networks (WhatsApp, Instagram) |
| Professionals | busca; lista com foto, nome e botão "See more" |
| Products | busca; vazio "No items to display" |
| Loyalty | "My points" (0), "See history", "Available items" com busca e chips All / Products / Services; vazio "No items available for redemption" |
| Bundles | vazio "No bundles found" |
| Subscriptions | busca; vazio "No items to display" |
| Reviews | campo "Rate establishment"; vazio "No reviews found" |

### Agendar (1:23 a 1:41)

1. A cliente toca em "Schedule" **no serviço** (serviço primeiro).
2. Tela única com: mês e ano, botão de calendário, faixa de 7 dias (hoje em destaque),
   "Select the professional" com avatares redondos.
3. Sem profissional escolhida: aviso "Choose a professional to search for available
   times". **Não aparece opção "sem preferência".**
4. Com profissional e dia: "Available times" agrupado por período ("Morning · 7
   schedules", "Afternoon · 16 schedules"), em grade de 3 colunas, de 20 em 20 minutos.
5. Dia sem vaga: "No available time" + botão **"Waiting list"**.
6. Botão flutuante "Layout" (provável troca de visualização: **inferido**).
7. Ao tocar num horário, abre uma folha inferior com: estabelecimento e data; link
   "Change service"; resumo (serviço, profissional, preço, 14:40 - 15:00, 20 min);
   chave **"I don't want to talk during the service"**; "Any observations?";
   botão "Confirm appointment"; botão **"Add to cart"**.

"Add to cart" indica que dá para juntar mais de um serviço antes de confirmar
(**inferido**: o carrinho não foi aberto na gravação). Não apareceu sinal, política de
cancelamento nem pagamento antes de confirmar (pode depender da configuração da barbearia).

### Appointments (1:47)

- Filtro por estabelecimento e ícone de filtros.
- Vazio com ilustração: "No appointments found".

### Menu (0:27 a 0:45)

Cabeçalho com foto, nome, e-mail e engrenagem. Itens:

| Item | Descrição na tela |
|---|---|
| My Data | Change your profile information |
| My Access | métodos de login: conta Google vinculada (com X para desvincular) e "Link access" com Apple e e-mail |
| Address | Change your address |
| Favorites | My Favorites |
| My cards | Manage your cards |
| Subscriptions | Track your subscriptions |
| Bundles | Track your bundles |
| Security | Change your access password |
| History | View your appointment history |
| Frequently asked questions | Find answers to common questions |
| Preferences | Customize your app experience |
| Terms of use | abre link externo |
| Logout | |

Rodapé com nome e versão do app.

### Permissões (0:50)

Câmera e fotos, pedidas ao tocar na foto do perfil, com a justificativa "Para adicionar
foto no perfil".

## 3. O que a gravação não mostra

- Login, cadastro, recuperação de senha e exclusão de conta.
- Carrinho, pagamento, cartões, assinatura e pacote com conteúdo.
- Agendamento confirmado: detalhes, remarcar, cancelar, avaliar.
- Notificações push e a tela de preferências.
- Perfil da profissional ("See more").
- Como a barbearia configura tudo isso (app AppBarber PRO e o painel web, que a ficha do
  PRO na App Store chama de "Webadmin").

Estes itens entram na próxima rodada, com o app no emulador Android.
