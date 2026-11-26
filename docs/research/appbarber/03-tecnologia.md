# AppBarber Cliente no Android: tecnologia, SDKs, permissões e deep links

- Fonte: o app instalado no BlueStacks do dono, lido em 25/11/2026 numa sessão local do
  Claude Code, via `adb`.
- Pacote `br.com.starapp.appbarbercli`, versão **6.2.0** (versionCode 126), minSdk 21,
  targetSdk 35. Instalado a partir da Play Store como app bundle (base + splits de
  idioma `pt` e `es`, densidade `hdpi` e arquitetura `x86`).
- Evidência (fora do git): em `research-artifacts/appbarber/apk/`, os cinco APKs
  copiados do aparelho, `dumpsys-package.txt` (declarações que o Android registrou na
  instalação) e a lista de textos do bundle JavaScript; em `research-artifacts/appbarber/rea/`,
  os registros de evidência do REA (seção 8).
- Método: só inventário. Lemos a lista de arquivos do pacote, as declarações registradas
  pelo gerenciador de pacotes e os textos guardados no bundle. Não decompilamos código,
  não executamos nada fora do uso normal do app e não chamamos a API deles.
- Em 25/11 o inventário foi feito com `adb` e leitura do ZIP, porque o REA não rodou
  (Node antigo demais para ele). Em 26/11 o REA 6.10.1 rodou pela linha de comando e
  confirmou o inventário (seção 8).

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
| 16 famílias de ícones empacotadas (seção 8) | descartar: uma família só, Phosphor, com ícones próprios para os nichos (ADR-0017) |
| Dados de fuso e calendário dentro do app (seção 8) | adaptar: a regra de agenda usa o fuso do estabelecimento e é decidida no banco; o app só mostra (CLAUDE.md, regras 7 e 17) |

## 8. Passada do REA (26/11/2026)

- Ferramenta: REA (`rea-agents` 6.10.1), pela linha de comando. O servidor MCP foi
  registrado no Claude Code, mas não carregou na sessão do app para desktop; a CLI dá o
  mesmo resultado.
- Alvo: `base.apk` (SHA-256 `bde0b6dd…d3d7`, 27 MB) e `split_config.x86.apk`, os mesmos
  copiados em 25/11. Nada foi executado.
- Registros de evidência em `research-artifacts/appbarber/rea/`: `artifact.evidence.json`
  (inventário, `ev_bf9286d3…`), `signature.evidence.json` (assinatura, `ev_12c38cba…`),
  `x86.evidence.json` (bibliotecas nativas) e `exposure.json`.

| Achado | Tipo | Evidência |
|---|---|---|
| O `base.apk` tem **1.983 arquivos**: três `classes*.dex`, `resources.arsc`, 598 recursos, 1.271 assets e 62 arquivos de versão de bibliotecas em `META-INF` | observado | `inspect_artifact`, cobertura completa do índice do ZIP |
| Os assets são quase todos (1.251) dados da **Time4J**, biblioteca Java de datas, fusos e calendários | observado | `assets/net/time4j/` |
| A Time4J serve a algum módulo nativo que trata data e fuso; qual módulo, não se sabe | inferido / desconhecido | só o inventário; o código Java não foi lido |
| **16 fontes de ícones** de famílias diferentes (Material, FontAwesome 4 e 5, Ionicons, Feather, AntDesign, Entypo e outras) | observado | `assets/fonts/*.ttf` |
| Quais dessas famílias aparecem nas telas | desconhecido | a árvore de interface não diz a fonte do ícone |
| A parte x86 traz **56 bibliotecas nativas**: React Native (arquitetura nova), Hermes, Yoga, Fresco (imagens), Sentry e uCrop | observado | `x86.evidence.json` |
| Assinatura nos esquemas v1, v2 e v3, com o mesmo certificado nos três, sem troca de chave declarada, e com o **carimbo de origem** da Play | observado (declarado no APK; o REA não confere a criptografia) | `inspect_apk_signature` |
| O app instalado veio da Play Store | inferido | carimbo de origem e o instalador visto no `dumpsys` |
| `location`, `fido`, `auth-api-phone`, `cloud-messaging` e `review` entre os módulos do Play Services | observado | arquivos `play-services-*.properties` e `review.properties` |

O que o REA **não** fez, e por quê:

- **Manifesto e componentes pelo REA** (`inspect_android_package`): o comando exige o JADX
  (o JAR do `jadx-headless-mcp`), que o REA não instala, e o JADX pede Java 11 ou mais
  novo; este computador tem Java 8. Não instalamos. As declarações do manifesto já estão
  no `dumpsys-package.txt` (seções 3 e 5), e o código Java de um app React Native é quase
  todo de bibliotecas.
- **Código do app:** fica no bytecode Hermes (`index.android.bundle`). A CLI 6.10.1 não tem
  comando para bytecode Hermes; a leitura do app continua pelos textos do bundle (seção 6).
- **Auditoria de exposição** (`audit_release_exposure`): todas as verificações voltaram
  "desconhecido" ou "não avaliado", porque elas miram apps de desktop, Electron e binários
  nativos. Não dá para concluir nada sobre mapas de código ou chaves no APK.

Nada disso muda as conclusões das seções 1 a 6; o REA confirmou o que o `adb` mostrou.
