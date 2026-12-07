# Bancada no celular: o roteiro único

Roteiro para a sessão do Claude no computador do dono (a bancada) e para o próprio dono,
seguido linha por linha. A bancada só roda e anota: não integra, não faz commit na `main`
e não faz push. No fim, devolve a tabela da parte 6 ao orquestrador.

Tempo: as partes 1, 2, 3, 5 e 6 levam cerca de 90 minutos. A parte 4 é separada: cada
prova roda em outro dia, quando o que ela espera estiver pronto.

Legenda: **Faça** → **Deve acontecer**. Um passo marcado **(conferir)** pode não bater
com o app de hoje; anote o que apareceu, sem tratar como defeito até o orquestrador olhar.

---

## 1. Antes de começar (10 min)

### 1.1 Duas formas de rodar

O roteiro roda de dois jeitos. Comece hoje pelo primeiro e passe para o segundo quando o
que ele pede estiver pronto.

| | Com dados de demonstração | Com dados de verdade |
|---|---|---|
| O que é | o app usa os salões fictícios (Studio Bela Flor, Espaço Dália e Ateliê Íris), sem rede para os dados; fechar o app volta tudo ao começo | o app e o Negócios falam com o projeto da nuvem |
| `HORELIA_REAL_DATA` no `config/dev.json` | `false` | `true` |
| Código para entrar | sempre `123456`, nenhum e-mail sai | o código chega no e-mail do dono |
| Precisa de conta ou salão na nuvem | não | sim (checklist 1.3) |
| O que roda | partes 2, 4 e 5, com os passos da lista abaixo | todas as partes |

**Com dados de demonstração, rodam:** C1 a C7; C8 e C10 (sem o e-mail: digite `123456`);
C12 e C13; C16 a C18 e C20 a C33 (com um salão da demonstração no lugar do salão de
teste); C34 a C40 e C42 a C46 (o dia lotado e a lista de espera já vêm na demonstração; a
manicure de hoje às 16:00 é o exemplo de horário fora do prazo); C48 a C55. **Não rodam:**
C9, C11, C14, C15, C19, C41 e C43 (precisam do e-mail ou do Negócios); C47 a C47c (nada
fica guardado ao fechar, e o coração da convidada só vale com a conta de verdade); C56 e a
parte 3 inteira (o Negócios na demonstração não fala com o celular). No C13, a
demonstração pode mostrar a tela de notificações **(conferir)**. Na demonstração, Google e Apple entram direto: não conte como passou.

### 1.2 Checklist: com dados de demonstração

- [ ] **Celular Android** com a depuração USB ligada (Configurações → Sobre o telefone →
  tocar 7 vezes em "Número da versão"; depois Opções do desenvolvedor → Depuração USB).
  Ligue no cabo e aceite "Permitir depuração" no celular.
- [ ] **`adb`** em `%LOCALAPPDATA%\Android\Sdk\platform-tools` (fora do PATH nesta
  máquina). `adb devices` lista o celular como `device`, não `unauthorized`.
- [ ] **Flutter** do `.fvmrc` (`fvm install`) e `melos bootstrap` na raiz.
- [ ] **`apps/cliente/config/dev.json`**, copiado de `dev.example.json`, com
  `HORELIA_REAL_DATA` em `false`. O endereço e a chave podem ficar como estão.

### 1.3 Checklist: com dados de verdade

Tudo da 1.2, mais:

- [ ] **Login por código** no painel do Supabase: Authentication → Email com o código de 6
  dígitos, validade 600, os dois modelos com `supabase/templates/access-code.html`, SMTP do
  Resend, telefone desligado (`specs/003-conta-e-acesso/contracts/auth-config.md`). Sem
  isso, nenhum código chega.
- [ ] **Um salão de teste na nuvem**, importado com `tools/catalog_import` (`--env stg`,
  passo a passo no README da ferramenta): a conta do dono como admin, a planilha com o
  e-mail do dono como dona, ao menos duas profissionais e três serviços, depois `approve`
  e `publish`. Sem salão aprovado e publicado, o Descobrir fica vazio.
- [ ] **`apps/cliente/config/dev.json`** preenchido pelo dono com o endereço do projeto e
  a chave **publicável** (`docs/engineering/chaves-e-segredos.md`, seção 1) e
  `HORELIA_REAL_DATA` em `true`.
- [ ] **`apps/negocios/config/dev.json`**, copiado de `dev.example.json`, com os mesmos dois
  valores e `HORELIA_REAL_DATA` trocado para `true` (no exemplo do Negócios ele vem
  `false`, e assim a agenda roda com a demonstração).
- [ ] Nenhuma chave no chat nem no repositório. A bancada nunca imprime o conteúdo desses
  arquivos; só confere que existem.

Até existir o domínio no Resend, o código só chega ao e-mail do dono. Por isso a mesma
conta faz a cliente no celular e a dona no Chrome. **(conferir)** se o banco aceita a dona
marcar horário no próprio salão; se recusar, anote e pule a parte 3.

### 1.4 Pôr o app da cliente no celular

Em `apps/cliente`:

```bash
fvm flutter devices
fvm flutter run --flavor dev -t lib/main_dev.dart --dart-define-from-file=config/dev.json
```

Com mais de um aparelho, acrescente `-d <id do celular>`. O app instalado é o
`br.com.horelia.cliente.dev`.

### 1.5 Abrir o Horélia Negócios no Chrome

Só com dados de verdade.

Em `apps/negocios`:

```bash
fvm flutter run -d chrome -t lib/main_dev.dart --dart-define-from-file=config/dev.json
```

### 1.6 Como saber que está na nuvem

- O canto da tela mostra o selo do ambiente (`dev`).
- O Descobrir mostra o salão de teste importado (checklist 1.3), com o nome da planilha.
  Se aparecerem só Studio Bela Flor, Espaço Dália e Ateliê Íris com os dados de sempre, o
  app está na demonstração: confira `HORELIA_REAL_DATA`.
- Depois do cadastro (parte 2.3), a conta aparece no painel do Supabase em
  Authentication → Users.
- O botão redondo do painel de demonstração continua por cima das telas no `dev`. Com
  dados de verdade, não use esse painel: ele troca os estados das telas e mascara o que é
  real. Com dados de demonstração, ele pode servir para ver os estados de carregando,
  vazio e erro da parte 5.

### 1.7 O que ainda NÃO funciona (não é defeito)

| O que | Por quê |
|---|---|
| Entrar com Google e com Apple | espera o projeto no Google Cloud e a conta Apple (spec 003) |
| Mapa de verdade no Descobrir | só aparece com a chave `GOOGLE_MAPS_ANDROID_KEY` no `config/dev.json` (seção 4.4); sem ela, com dados de verdade a troca Lista e Mapa some, e na demonstração fica o mapa ilustrado |
| Notificação no celular (push) e a tela "Nunca perca um horário" | espera o projeto do Firebase do dono (spec 006); com o push desligado, a oferta não aparece |
| E-mails de aviso (confirmação, lembrete, cancelamento) e o e-mail da cópia dos dados | as Edge Functions não estão publicadas (token do CI) e o domínio do Resend não existe; os avisos aparecem só na lista do app |
| Avaliar um atendimento | chega na próxima fatia da spec 007 (parte 4.3) |
| Atalhos que saem do app (WhatsApp, Instagram, compartilhar) | podem só mostrar um aviso **(conferir)** |

---

## 2. Roteiro geral do app da cliente (55 min)

Faça na ordem. Cada linha tem um código (C1, C2...) para a tabela da parte 6.

### 2.1 Abertura e splash

| # | Faça | Deve acontecer |
|---|---|---|
| C1 | Feche o app de vez e abra pelo ícone | fundo off-white sem símbolo parado; a flor abre, o ponteiro gira, o nome e a barrinha aparecem; a tela fica ao menos 2 s e a seguinte entra esmaecendo |
| C2 | Olhe o ícone na tela inicial do celular | símbolo da Horélia sobre fundo rosé, sem corte |
| C3 | Na tela de entrar | foto no alto, o nome "Horélia" na folha branca, "Entrar ou criar conta" e "Continuar como convidada"; sem as três telas de boas-vindas |

### 2.2 Navegar como convidada

| # | Faça | Deve acontecer |
|---|---|---|
| C4 | Toque em "Continuar como convidada" | Início de convidada, sem dados de conta |
| C5 | Feche e abra o app | volta direto ao Início, sem passar pela tela de entrar |
| C6 | Toque em Agendamentos, Favoritos, o sino e o Perfil | cada um mostra o convite para entrar; o Perfil diz "Você está como convidada" |
| C7 | No perfil do salão de teste, toque no coração | abre o fluxo de entrar (a convidada entra antes de guardar); feche sem entrar: volta ao perfil com o coração vazio |

### 2.3 Entrar com o código e se cadastrar

| # | Faça | Deve acontecer |
|---|---|---|
| C8 | Perfil → Entrar → "Continuar com e-mail" → o e-mail do dono com uma letra maiúscula e um espaço no fim → "Receber código" | tela "Digite o código" com o e-mail certo e a contagem de 60 s para reenviar |
| C9 | Confira a caixa de entrada | e-mail em português, com o código e sem link |
| C10 | Digite um código errado | "Código incorreto ou vencido…" e os dígitos continuam no campo |
| C11 | Espere os 60 s e toque em "Enviar um código novo"; tente o código antigo e depois o novo | o antigo é recusado; o novo entra e a contagem para |
| C12 | Na primeira vez: tela "Vamos nos conhecer"; toque em voltar | volta para Entrar, sem sessão. C12 a C14 só valem se a conta do dono ainda não existe na nuvem; se já existe, o código leva direto ao Início: anote "pulado" **(conferir)** |
| C13 | Preencha nome e sobrenome e um celular de teste no formato `(43) 99999-0000`, devagar, esperando alguns segundos entre os campos; "Concluir" | o que foi digitado nunca se apaga nem volta ao começo enquanto você digita; depois, pedido de localização; sem a tela de notificações (push desligado); Início com o primeiro nome |
| C14 | Meça do toque em "Receber código" até o Início | menos de 2 minutos |
| C15 | Feche e abra o app | Início com a conta, sem pedir código |

### 2.4 Início

| # | Faça | Deve acontecer |
|---|---|---|
| C16 | Olhe o Início com a conta | saudação com o primeiro nome, o próximo horário (se houver), os nichos e os lugares |
| C17 | Toque num nicho e em "Ver no mapa" | o nicho abre o Descobrir filtrado **(conferir)**; o mapa mostra "O mapa chega em breve" com "Ver a lista" |

### 2.5 Descobrir

| # | Faça | Deve acontecer |
|---|---|---|
| C18 | Aba Descobrir, modo Lista | o salão de teste aparece |
| C19 | Busque um serviço da planilha sem acento e com uma letra trocada (ex.: "manicuri") | o salão aparece na primeira página |
| C20 | Busque "botox" | nada encontrado, com o estado vazio |
| C21 | Use um filtro e depois limpe | a lista muda e volta |
| C22 | Toque em Mapa | "O mapa chega em breve" e "Ver a lista" levam de volta |

### 2.6 Perfil do salão

| # | Faça | Deve acontecer |
|---|---|---|
| C23 | Abra o salão de teste | capa inteira, logo no círculo branco com o anel na cor do salão, nome em branco e a frase |
| C24 | Passe pelas abas Serviços, Equipe, Avaliações e Sobre | a cor do salão só em detalhes; botões, abas e chips na paleta Horélia; Avaliações sem nota enquanto houver menos de 3 **(conferir)** |
| C25 | Abra a página de uma profissional | foto com o anel, serviços dela e portfólio |
| C26 | Na aba Sobre | horários, endereço e o link discreto de WhatsApp |

### 2.7 Agendar, do serviço à confirmação

| # | Faça | Deve acontecer |
|---|---|---|
| C27 | Escolha um serviço → "Agendar" → uma profissional | calendário do mês com os dias livres |
| C28 | Escolha um dia e um horário; volte e troque a profissional | o dia e o horário escolhidos somem e a agenda recarrega |
| C29 | Escolha de novo e chegue à conferência | serviço, profissional, dia, hora, preço e "Você pode cancelar ou remarcar pelo app até X h antes" |
| C30 | Ligue o modo avião e confirme | estado sem internet; nada marcado; as escolhas continuam |
| C31 | Desligue o modo avião e toque em confirmar duas vezes seguidas | só um agendamento; "Horário marcado!" com o nome de quem atende; voltar fica travado enquanto confirma |
| C32 | Abra o mesmo dia de novo | o horário marcado sumiu dos livres |
| C33 | Abra o sino | o aviso "Horário confirmado" está na lista |

### 2.8 Meus agendamentos

Para o C37, marque antes um segundo horário para hoje, a menos horas do que o prazo do
salão (o "até X h antes" do C29).

| # | Faça | Deve acontecer |
|---|---|---|
| C34 | Agendamentos → o horário do C31 | detalhe com o serviço, o filete na cor do salão, "Você pode cancelar ou remarcar até…" e o link discreto de WhatsApp |
| C35 | "Confirmar presença", se aparecer | "Presença confirmada." **(conferir)**: o botão só aparece quando o salão pede a confirmação |
| C36 | "Remarcar" para outro dia | "Remarcando…", depois o horário novo no detalhe; o antigo volta a ficar livre |
| C37 | No horário de hoje (fora do prazo): "Cancelar" | folha com "Cancelando agora, é difícil outra cliente ocupar a vaga…", "Prefiro remarcar" e "Cancelar mesmo assim" |
| C38 | Toque em "Cancelar mesmo assim" | o horário vai para Anteriores como cancelado |
| C39 | No horário do C36 (dentro do prazo): "Cancelar" → "Cancelar agendamento" | folha com "A vaga volta para a agenda…"; o horário sai dos próximos |
| C40 | Fora do prazo, remarque uma vez e tente remarcar de novo | na segunda vez, só "Cancelar" |
| C41 | Lista de espera: no Negócios, bloqueie o dia inteiro de uma profissional (ver 3.4); no celular, escolha essa profissional e esse dia | "Todos os horários deste dia já foram reservados…" e "Entrar na lista de espera de …" **(conferir)**: um dia todo bloqueado pode aparecer como "sem horário" em vez de "lotado" |
| C42 | Entre na lista | "Você está na lista de espera."; o cartão "Na lista de espera" em Agendamentos |
| C43 | No Negócios, libere o bloqueio | em até 2 minutos, o aviso da vaga na lista do sino; o toque abre o dia **(conferir)** o tempo, que depende da tarefa do banco |
| C44 | No cartão da lista, "Sair" → "Sair da lista" | o cartão some |

### 2.9 Favoritos

Com dados de verdade, os favoritos ficam guardados na conta (spec 007). Na demonstração,
ficam só na memória.

| # | Faça | Deve acontecer |
|---|---|---|
| C45 | Com a conta, coração no perfil do salão; aba Favoritos | o coração fica cheio na hora; o salão aparece na aba, com o total no título ("1 lugar") |
| C46 | Tire o salão na aba Favoritos | "Lugar tirado dos favoritos" com "Desfazer" por alguns segundos; "Desfazer" devolve |
| C47 | Favorite de novo, feche o app de vez e abra | o salão continua na aba e o coração continua cheio no perfil, no Descobrir e no Início |
| C47a | Saia da conta (Perfil → "Sair da conta"), toque em "Continuar como convidada" e no coração do salão; entre com o código | volta ao perfil do salão com o coração cheio; voltar não passa pelas telas de entrar |
| C47b | Como convidada, abra a aba Favoritos | "Entre para guardar seus lugares", com o convite para entrar |
| C47c | Com a conta e nenhum favorito, abra a aba | "Seus lugares preferidos ficam aqui" e "Descobrir lugares" |

### 2.10 Central de notificações e preferências

| # | Faça | Deve acontecer |
|---|---|---|
| C48 | Toque no sino | a lista com os avisos dos passos anteriores; o número de não lidas no sino |
| C49 | "Marcar como lidas" | o número some do sino |
| C50 | Perfil → preferências de notificação | "Confirmações e lembretes" sempre ligados, a antecedência do lembrete, "Vagas da lista de espera", "Hora de voltar" e o aviso das 21h às 8h **(conferir)** o que a linha da notificação do app mostra com o push desligado |
| C51 | Mude uma chave, feche e abra a tela | a escolha ficou guardada |

### 2.11 Perfil, Meus dados, cópia e exclusão

| # | Faça | Deve acontecer |
|---|---|---|
| C52 | Perfil → Meus dados → troque o celular → salve | "Dados salvos"; o e-mail não se edita ("Para trocar, fale com a ajuda") |
| C53 | Com o modo avião, salve outra mudança | "Não deu para salvar os seus dados. Nada mudou." e o que você digitou continua |
| C54 | Privacidade → "Baixar uma cópia dos meus dados" | aviso dos 15 dias; tocar de novo mostra o mesmo pedido, sem duplicar. O e-mail com a cópia não chega hoje (parte 1.7) |
| C55 | Perfil → "Sair da conta" | tela de entrar; nenhum dado da conta nas telas |
| C56 | Entre de novo; Privacidade → "Excluir minha conta" | como a conta é a única dona do salão de teste: "Você é a única dona de …" e nada é apagado. É o esperado nesta conta |

A exclusão completa (folha final, código, perfil sem nome no painel) só dá para fazer com
uma conta que não é dona, e hoje só o e-mail do dono recebe o código. Ela fica para
quando o domínio do Resend existir, junto com o roteiro da spec 003 (quickstart, seção 6,
passo 4).

---

## 3. Os dois lados juntos (15 min)

Celular com o app da cliente e o Chrome com o Horélia Negócios, lado a lado. Cronometre
cada passo com o relógio do celular.

| # | Faça | Deve acontecer |
|---|---|---|
| N1 | No Chrome, entre com o código no e-mail do dono, escolha o salão de teste e abra o dia | agenda do dia por profissional |
| N2 | No celular, marque um horário para hoje ou amanhã | aparece na agenda do Chrome em até 5 s, sem recarregar |
| N3 | No celular, deixe aberto o detalhe desse horário (Agendamentos → o horário). No Chrome, abra o horário e "Cancelar horário" com um motivo | o detalhe aberto no celular muda sozinho para "Cancelado pelo salão" em até 5 s, sem sair e voltar; a lista de Agendamentos também; o aviso na lista do sino |
| N4 | No Chrome, "Bloquear horário" numa faixa de uma profissional | no celular, os horários dessa faixa somem para essa profissional |
| N5 | No Chrome, abra o bloqueio e libere | os horários voltam no celular |
| N6 | Uma folga da profissional no dia (pela planilha da importação ou pelo que o Negócios oferecer) | no celular, o dia não oferece horário com ela; no Chrome, "Folga" na coluna **(conferir)**: o Negócios mostra folgas, mas pode não ter onde criar |
| N7 | Feche o app da cliente, cancele outro horário no Chrome e abra o app | a situação nova já aparece |
| N8 | Num horário que já começou: "Concluir"; noutro, "Marcar falta" antes da tolerância | "Concluir" vale; a falta antes da tolerância é recusada |

---

## 4. Provas que esperam o celular (separadas)

Cada prova roda sozinha, em outro momento. Nenhuma faz parte dos 90 minutos.

### 4.1 Spec 006: Firebase no aparelho (T001 a T003)

**O dono prepara (T001; nada disso entra no repositório nem no chat):**

1. Projeto "horelia-staging" em console.firebase.google.com, **sem** Google Analytics.
2. App Android `br.com.horelia.cliente.dev`; o `google-services.json` guardado fora do
   repositório.
3. Os quatro valores no `apps/cliente/config/dev.json` local: `FIREBASE_API_KEY`,
   `FIREBASE_APP_ID`, `FIREBASE_PROJECT_ID`, `FIREBASE_MESSAGING_SENDER_ID` (de onde vem
   cada um: quickstart da spec 006, seção 7.1, passo 5).
4. A chave privada da conta de serviço (Configurações do projeto → Contas de serviço →
   "Gerar nova chave privada") num arquivo fora do repositório, só para a prova.
5. Um celular com Android 13 ou mais novo, com a depuração USB ligada.

**A bancada roda (T002):**

1. Cria a branch local `spike/006-firebase-dart`. Ela **nunca** vai para a `main` e não
   sobe para o remoto.
2. Só nessa branch: `firebase_core` e `firebase_messaging`;
   `Firebase.initializeApp(options: FirebaseOptions(...))` com os quatro valores do
   `--dart-define-from-file` em `apps/cliente/lib/main_dev.dart`; **sem** o plugin
   `google-services` no `build.gradle.kts`; o handler de segundo plano numa função de topo
   com `@pragma('vm:entry-point')`.
3. Um script descartável `spike/send_data_message.ts` (Deno, API HTTP v1, JWT RS256 pela
   WebCrypto, a chave lida de um caminho fora do repositório) manda uma mensagem **só de
   dados** com prioridade alta.
4. Prova e anota:
   - (a) o código do aparelho é obtido, sem imprimir o código em log que vá para o
     repositório ou para o chat;
   - (b) a mensagem chega com o app aberto, em segundo plano e fechado pelo gesto (não
     "forçar parada");
   - (c) o handler de segundo plano roda e mostra uma notificação local;
   - (d) o mesmo build sem os quatro valores abre normalmente, sem push.

**O que conta como passou (T003):** (a) a (d) passaram. Então segue o caminho do research
R1, e as tarefas T040 e T069 não rodam. Se falhar, a saída é o plugin `google-services`
só quando o arquivo do flavor existe (T040) e o CI montando o arquivo do `stg` por um
segredo (T069), que o dono cria. A bancada devolve o resultado de cada letra e apaga a
branch `spike/006-firebase-dart` depois do relatório.

### 4.2 Spec 007: prova das fotos (T006 e T007)

**Precisa de:** um Android de verdade no cabo (de entrada, se houver); fotos PNG e WebP
na galeria do celular.

**A bancada roda (T006):**

1. Cria a branch local `spike/007-image-picker`. Ela **nunca** vai para a `main` e não
   sobe para o remoto.
2. `image_picker` com `maxWidth`/`maxHeight` 2048 e qualidade 82; a versão de 800 px com o
   pacote `image` num isolate. A versão de cada pacote segue a regra dos 14 dias.
3. Prova e anota:
   - (a) a galeria com PNG e com WebP devolve JPEG;
   - (b) o tempo da versão de 800 px (meta: menos de 1 s num Android de entrada);
   - (c) no Android 13 ou mais novo, a escolha de fotos do sistema não pede permissão de
     arquivos.

**O que conta como passou (T007):** (a), (b) e (c) passaram. Então segue o research R11.
Se (a) ou (b) falhar, a saída é converter a versão grande também com o `image`, no mesmo
isolate. A bancada devolve o resultado de cada letra, o modelo do celular e a versão do
Android, e apaga a branch `spike/007-image-picker` depois do relatório.

### 4.3 Spec 007 no celular: depois que as avaliações chegarem ao app

Os seis passos do quickstart da spec 007 (seção 6). O passo 4 só funciona com o app
instalado pelo teste interno do Google Play (T116); fora dele, o quadro da loja não
aparece, e isso é esperado.

| # | Faça | Deve acontecer |
|---|---|---|
| A1 | Favorite no celular e confira na prévia web com a mesma conta | os mesmos favoritos nos dois |
| A2 | Peça ao salão de teste que conclua um atendimento seu | "Como foi?" cerca de 2 horas depois do fim, na lista (e por e-mail e push, se ligados); o toque abre a tela de avaliar |
| A3 | Avalie com duas fotos, uma da câmera e uma da galeria; negue a câmera uma vez | a explicação aparece ao negar; as fotos sobem |
| A4 | Envie com nota 5 (app do teste interno do Play) | o quadro do Google Play, ou nada se o Android decidir não mostrar; outra nota 5 no mesmo dia não pede de novo |
| A5 | Desligue "Como foi o atendimento" nas preferências | o próximo convite só aparece na lista |
| A6 | Exclua uma conta de teste com avaliação com foto | a avaliação aparece como "Cliente da Horélia", sem foto; o arquivo some do Storage em até 24 horas |

Anote o tempo até a avaliação aparecer no perfil do salão.

---

### 4.4 Spec 004: mapa de verdade no Descobrir (T079)

Precisa da chave do Google Maps no `apps/cliente/config/dev.json` do computador do dono, no
campo `GOOGLE_MAPS_ANDROID_KEY` (fora do git; nunca no chat). A chave é restrita ao pacote
`br.com.horelia.cliente.dev` e à SHA-1 da chave de debug dessa máquina, com a "Maps SDK for
Android" ligada no projeto do Google Cloud. Rode com dados de verdade (seção 1.3) e
`fvm flutter run --flavor dev -t lib/main_dev.dart --dart-define-from-file=config/dev.json`.
Se o mapa abrir cinza, sem ruas, a chave ou a restrição está errada: anote e siga.

| # | Faça | Deve acontecer |
|---|---|---|
| M1 | Abra o Descobrir | no topo aparece a troca Lista e Mapa |
| M2 | Toque em Mapa | mapa do Google em tons claros, sem ícones de lojas, com os pinos framboesa dos salões; o primeiro em ameixa, com o cartão dele embaixo |
| M3 | Com a localização permitida | bolinha lilás onde você está e o botão "Centralizar em mim", que leva o mapa até ela |
| M4 | Toque em outro pino; depois toque no pino ameixa | o pino tocado vira ameixa e o cartão troca; o pino ameixa abre o perfil do salão |
| M5 | Olhe um salão que atende em casa | o pino fica num ponto aproximado, não no endereço |
| M6 | Arraste o mapa para outro bairro e toque em "Buscar nesta área" | o botão desliga enquanto busca, o mapa não pula, depois só os salões daquela área |
| M7 | Volte para Lista; busque outra palavra | mesma busca e filtros na lista; a palavra nova volta para a cidade inteira |
| M8 | Tire a chave do `dev.json` e rode de novo | a troca some e o link do mapa mostra "O mapa chega em breve" |
| M9 | Olhe o rodapé do mapa | o logo do Google aparece acima do cartão, sem ficar escondido |

Ainda não existe: o mapa no iPhone e na web (o app diz que não há mapa nessas plataformas,
mesmo com chave). Área sem resultado mostra o estado vazio, e o mapa some até limpar os
filtros: anote se isso incomodar.

### 4.5 Spec 010: Turnstile no `WebView` invisível (T006 (d))

**Quando:** depois da publicação no Cloudflare.

**A bancada roda** o roteiro do ADR-0039, "Resultado da prova curta", item (d): token em até
5 s sem nada na tela; desafio forçado; chave que falha; modo avião.

**Anote:** modelo, Android, versão do WebView, tempo até o token.

---

### 4.6 Spec 010: código de recuperação do segundo passo (quando o Negócios tiver o segundo passo)

Não provado: o Supabase pode encerrar as sessões da pessoa quando o fator dela é apagado.
Use um código de recuperação no Negócios e anote se a pessoa continua dentro ou precisa entrar
de novo com o código do e-mail.

---

## 5. O que olhar além de "funciona" (para a rodada de design)

Em cada tela do roteiro, de passagem. Anote só o que estiver errado.

1. **Fonte grande:** Configurações do Android → Tamanho da fonte no máximo. Volte ao app:
   nenhum texto cortado, com reticências ou por baixo de outro.
2. **Rodapé:** o botão fixo, a folha ou os nomes das abas ficam acima da barra do sistema,
   com folga, nos gestos e nos três botões do Android.
3. **Área de toque:** ícones, corações, links e chips fáceis de tocar com o dedo, sem
   acertar o vizinho.
4. **Estados:** carregando (flor ou esqueleto), vazio e erro aparecem com texto e saída;
   nenhuma tela branca ou presa.
5. **Gesto de voltar:** volta uma tela de cada vez; não sai do app no meio de um fluxo;
   travado enquanto confirma, salva ou envia.
6. **Sem internet:** modo avião com a tela aberta e ao abrir uma tela nova. Mensagem
   clara, nada perdido do que foi digitado, volta sozinho ou com "Tentar de novo".
7. **Voltar do segundo plano:** vá para a tela inicial do celular por 5 minutos e volte.
   A tela continua onde estava e os dados se atualizam.
8. **Cor e marca:** a cor do salão só em detalhes; nos topos, só o nome "Horélia".

---

## 6. Como devolver o resultado

A bancada preenche esta tabela (o modo é "demonstração" ou "verdade"), uma linha por passo (C1 a C56 com C47a a C47c, N1 a N8 e, quando rodar,
as letras da parte 4 e A1 a A6). Passo que não deu para fazer entra como "pulado", com o
motivo.

| Passo | Modo | Passou ou falhou | O que apareceu | Celular e Android | Captura |
|---|---|---|---|---|---|
| C1 | demonstração | passou | | modelo, Android 14 | |
| C30 | verdade | falhou | "Algo deu errado" em vez do aviso sem internet; o horário ficou marcado | modelo, Android 14 | c30-sem-internet.png |

E, separada, a lista **Anotações de design**, nas palavras do dono, uma por linha, com a
tela e a captura quando houver. Por exemplo: "Perfil do salão: a frase da capa fica
apertada com fonte grande (cap-perfil-fonte.png)".

As capturas ficam no computador do dono. Só os nomes dos arquivos voltam ao orquestrador.
Nenhuma captura com e-mail, celular ou código à mostra entra no relatório.
