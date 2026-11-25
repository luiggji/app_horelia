# AppBarber Cliente no Android: tecnologia, SDKs, permissões e deep links

- Fonte: o app instalado no BlueStacks do dono, lido em 25/11/2026 numa sessão local do
  Claude Code, via `adb`.
- Pacote `br.com.starapp.appbarbercli`, versão **6.2.0** (versionCode 126), minSdk 21,
  targetSdk 35. Instalado a partir da Play Store como app bundle (base + splits de
  idioma `pt` e `es`, densidade `hdpi` e arquitetura `x86`).
- Evidência (fora do git, em `research-artifacts/appbarber/apk/`): os cinco APKs
  copiados do aparelho, `dumpsys-package.txt` (declarações que o Android registrou na
  instalação) e a lista de textos do bundle JavaScript.
- Método: só inventário. Lemos a lista de arquivos do pacote, as declarações registradas
  pelo gerenciador de pacotes e os textos guardados no bundle. Não decompilamos código,
  não executamos nada fora do uso normal do app e não chamamos a API deles.
- As ferramentas MCP do REA não estavam registradas nesta sessão, e a CLI
  (`npx rea-agents`) não respondeu dentro do tempo. O inventário foi feito com `adb`
  e leitura do ZIP. Uma passada com `inspect_android_package` fica para quando o MCP do
  REA estiver ligado.

Cada linha diz se é **observado** (está no pacote ou nas declarações), **inferido**
(conclusão a partir do observado) ou **desconhecido**.

## 1. Framework

| Achado | Tipo | Evidência |
|---|---|---|
| **React Native** com a arquitetura nova (Fabric e TurboModules) | observado | `lib/x86/libreactnativejni.so`, `libfabricjni.so`, `libturbomodulejsijni.so`, `librrc_*.so` |
| Motor JavaScript **Hermes**; o código do app vem compilado em bytecode | observado | `libhermes.so`; `assets/index.android.bundle` (7,3 MB) começa com a assinatura do bytecode Hermes |
| Partes do Expo (módulos nativos) | observado | 61 ocorrências de `expo` nos textos do bundle |
| Navegação com React Navigation; calendário com `react-native-calendars` | observado | textos do bundle; os IDs de teste da tela de agendar (`weekCalendar.day_AAAA-MM-DD`, `calendarList.item_...`) são os desse componente |
| Estado e dados: Redux, TanStack Query, Axios | observado | textos do bundle |
| Uma única tela nativa (`starapp.cliente.MainActivity`); todo o resto é React Native | observado | `dumpsys`; árvore de interface (`ReactRootView`) |
| Três idiomas: português, espanhol e inglês | observado | splits `pt` e `es`; textos em espanhol no bundle; a gravação do iOS saiu em inglês |

## 2. Um app, duas marcas (AppBarber e AppBeleza)

| Achado | Tipo | Evidência |
|---|---|---|
| O mesmo pacote abre links do **AppBarber** e do **AppBeleza** | observado | filtros de intent com `appbarbercliente.page.link`, `appbelezacliente.page.link`, `sites.appbarber.com.br/link*` e `sites.appbeleza.com.br/link*` |
| O código tem um sinalizador de marca | observado | texto `IsInAppBarber` no bundle |
| A marca AppBeleza (salões de beleza) usa a mesma base, com outra pele | inferido | os dois itens acima e o consentimento do Google "AppBarber/AppBeleza" visto no iOS (`02-observacao-ios-login-e-agendamentos.md`) |

Para a Horélia: o concorrente direto no segmento de beleza é o AppBeleza, com as mesmas
funções do AppBarber. Isso reforça a nota do relatório 02 de olhar o AppBeleza na loja.

## 3. Deep links

| Esquema | Para quê (tipo) |
|---|---|
| `https://appbarbercliente.page.link` e `appbelezacliente.page.link` | Firebase Dynamic Links (observado pelo domínio `page.link`). Uso provável: compartilhar o estabelecimento e campanhas (inferido) |
| `https://sites.appbarber.com.br/link...` e `sites.appbeleza.com.br/link...` | link do site do estabelecimento que abre o app (observado o filtro; o conteúdo do link é desconhecido) |
| `appbarbercli://` | esquema próprio, sem caminho declarado (observado) |
| `fbconnect://cct.br.com.starapp.appbarbercli` | retorno do login com Facebook (observado) |

Nenhum filtro tem `autoVerify`, então os links `https` não são App Links verificados: o
Android pode perguntar com que app abrir (inferido pela declaração).

Para a Horélia: o Firebase Dynamic Links foi descontinuado pelo Google em 2025. A página
pública do estabelecimento (link da bio) deve abrir o app por App Links e Universal Links
verificados, sem depender dele.

## 4. SDKs e serviços

| SDK | Uso | Tipo |
|---|---|---|
| Firebase Cloud Messaging | push | observado (`FirebaseMessagingService`, permissão `c2dm.RECEIVE`) |
| Notifee | notificações locais agendadas e lembretes | observado (`app.notifee.core.*`, 38 ocorrências) |
| Sentry | erros e desempenho | observado (`libsentry.so`, 231 ocorrências) |
| Microsoft Clarity | gravação de sessão e mapas de calor | observado (`assets/clarity.js`, 29 ocorrências) |
| Facebook SDK | login com Facebook (com selo "Será descontinuado" na tela) | observado |
| Login com Apple | botão no iOS; textos `appleAuth` no bundle | observado |
| Google Sign-In e Play Services Auth/FIDO | login com Google | observado (`play-services-auth*`, `play-services-fido`) |
| Google Play In-App Review | pedir avaliação na loja; chamado logo depois de um agendamento confirmado | observado (`review.properties`; a janela abriu após agendar, `02-observacao-android.md`) |
| Play Install Referrer | atribuição de instalação | observado (permissão `BIND_GET_INSTALL_REFERRER_SERVICE`) |
| Android Ad Services (ID de anúncio, atribuição, tópicos) | publicidade e atribuição | observado (permissões `ACCESS_ADSERVICES_*`) |
| uCrop | recortar a foto do perfil | observado (`libucrop.so`) |
| WorkManager e Room | tarefas em segundo plano e banco local | observado |
| CodePush | atualização do JavaScript sem passar pela loja | **inferido** (só 2 ocorrências no bundle; pode ser resto de dependência) |
| Gateway de pagamento | **desconhecido**: há fluxo de cartão e Pix (seção 6), mas o nome do provedor não aparece nos textos lidos |

## 5. Permissões

| Permissão | Para quê (inferido pela tela ou pelo SDK) |
|---|---|
| Localização aproximada e precisa | lista "Próximos a você" e busca "Próximas", com distância |
| Notificações (`POST_NOTIFICATIONS`), vibrar, `WAKE_LOCK`, `RECEIVE_BOOT_COMPLETED`, `SCHEDULE_EXACT_ALARM`, `USE_FULL_SCREEN_INTENT`, `FOREGROUND_SERVICE` | push e lembretes locais exatos do Notifee, que sobrevivem ao reinício do aparelho |
| `ACCESS_NOTIFICATION_POLICY` | ler o modo "não perturbe" |
| **Ler e escrever no calendário** | botão de lembrete que cria o evento no calendário do aparelho (textos `comanda.lembrete.criar` e "Lembrete adicionado com sucesso!") |
| Armazenamento e `READ_MEDIA_IMAGES` | escolher foto de perfil (pedido com justificativa, visto no iOS) |
| Rede e Wi-Fi | conexão |
| `CHECK_LICENSE` | verificação de licença da Play |
| IDs e tópicos de anúncio (`ACCESS_ADSERVICES_*`) | vêm dos SDKs de anúncio e atribuição |

Câmera não aparece entre as permissões do Android (no iOS a foto de perfil pediu câmera
e fotos).

## 6. Funções que o bundle revela e que a navegação ainda não mostrou

Os textos do bundle são chaves de tradução e mensagens. Servem como inventário de
situações (não copiamos texto). Tudo aqui é **inferido** a partir dos textos e precisa
de confirmação na rodada com a conta real.

| Função | Indícios no bundle |
|---|---|
| "Agendamento" se chama **comanda** no código | aba `tab_bar_comandas` (é a aba Agendamentos), chaves `comanda.*` |
| **Pagamento antecipado** do agendamento, por cartão de crédito ou **Pix**, com termos para aceitar | `pagamentoAntecipado.*` ("aguardar pagamento", "confirmar", "continuar"), "Comanda paga online via PIX", "termos da comanda", `comanda.naoAceita...` |
| **Cupom de desconto** no agendamento | "Possui cupom de desconto?", `CupomSuccess`, `CupomError` |
| Lembrete no **calendário do aparelho** | `comanda.lembrete.criar / remover / confirmar` |
| **Reagendar** pelo histórico | `historico.reagendar`, "Serviço indisponível para reagendar" |
| **Lista de espera** com entrada e saída | "Deseja ser adicionado na Lista de Espera para...", "Removido da lista de espera com sucesso." |
| **Fidelidade** com pontos, histórico e resgate de itens | `fidelidade.meusPontos`, `fidelidade.historico.qtdAgendamento`, "Resgate Fidelidade" |
| **Assinatura** da cliente paga por Pix, com comprovante e motivo de cancelamento | `pay-subscription-with-pix`, `assinaturas.comprovante`, `assinaturas.detalhes.motivoCancelamento` |
| **Cartões salvos** com apelido e CVV | `placeholder.apelidoCartao`, `placeholder.cvv` |
| **Excluir cadastro** pelo app | `excluirCadastro.titulo / mensagem / desfeito` |

## 7. O que entra na Horélia

| Achado | Decisão |
|---|---|
| App em React Native com Hermes | sem impacto: a Horélia é Flutter (ADR existente) |
| Sentry para erros | manter: a Horélia já usa Sentry |
| Gravação de sessão (Clarity) e SDKs de anúncio | descartar: não gravar a tela da cliente nem usar ID de anúncio (LGPD e confiança) |
| Notificação local exata para lembrete, além do push | manter: lembrete chega mesmo sem rede |
| Escrever no calendário do aparelho | adaptar: botão "Adicionar à agenda" que abre o evento pronto pelo sistema, sem pedir permissão de calendário |
| Firebase Dynamic Links | descartar: App Links e Universal Links verificados |
| Pedido de avaliação da loja logo depois de agendar | adaptar: pedir só depois de um atendimento concluído e bem avaliado no app |
| Uma base para duas marcas | sem impacto direto: a Horélia é uma marca só |
