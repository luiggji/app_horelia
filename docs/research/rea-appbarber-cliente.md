# Engenharia reversa: AppBarber Cliente (referência para o app Horélia)

Status: **app da cliente concluído** · rodada 1 feita (gravação do iOS, 12/11/2026) · rodada 2 feita (BlueStacks, 25/11/2026: convidada, conta real, um agendamento de teste cancelado e inventário do APK) · passada do REA no APK (26/11/2026) · o que ficou de fora, e por quê, na seção 6

## 1. Alvos

| App | Plataforma | Identificação | Papel na pesquisa |
|---|---|---|---|
| AppBarber: Cliente | iOS | App Store `id6450795073`; versão 6.2.0 observada; splash "by Zucchetti" | principal |
| AppBarber: Cliente | Android | pacote `br.com.starapp.appbarbercli`, versão 6.2.0 (versionCode 126); React Native com Hermes; o mesmo pacote serve a marca AppBeleza | principal, uso real + análise estática |
| AppBarber PRO: Profissionais | iOS/Android | App Store `id1602535418` | apoio: o lado do negócio que alimenta o app da cliente |
| AppBarber Webadmin | navegador | citado na ficha do AppBarber PRO ("agendamento via Webadmin e App") | apoio: painel web de gestão; só a ficha foi vista (16/11/2026) |
| AppBeleza PRO: Profissionais | iOS | App Store `id1615393486` | a avaliar: app de gestão voltado para salões de beleza |

Pelas lojas, o app da cliente cobre agendamento na barbearia, lembretes, novidades e
promoções, histórico de atendimentos, pagamento online e avaliação. Vamos verificar
cada item com evidência.

## 2. Perguntas que a pesquisa precisa responder

1. **Inventário de telas e navegação:** abas, telas, rotas, deep links.
2. **Fluxo de agendamento:** ordem das escolhas, como mostra horários, regras de
   antecedência, confirmação, remarcação, cancelamento, multi-serviço.
3. **Conta:** formas de login, dados pedidos, recuperação, exclusão de conta.
4. **Multi-estabelecimento:** como a cliente escolhe ou troca de barbearia (código,
   busca, link, QR?).
5. **Pagamentos:** métodos, sinal, pacotes, assinatura de cliente, carteira ou créditos.
6. **Fidelidade e marketing:** pontos, cupons, promoções, novidades, indicação.
7. **Notificações:** tipos, canais, momentos.
8. **Avaliações e histórico.**
9. **Permissões e SDKs:** localização, câmera, notificações; analytics, crash, push,
   mapas, pagamento.
10. **Tecnologia:** framework (Flutter, React Native, nativo), backend aparente, padrões
    de API (só inferência estática; nenhuma chamada à API deles).
11. **Textos e estados:** mensagens de erro, estados vazios, onboarding (só para
    inventário de situações; não copiamos o texto).

## 3. Método

### 3.1 Android (estático, com REA)

| Passo | Ferramenta REA | Evidência |
|---|---|---|
| Inventário do pacote (dex, libs nativas, assets, recursos) | `open_binary` / `inspect_artifact` | lista de membros, identificação do framework |
| Manifesto: atividades, permissões, deep links, serviços de push | `inspect_android_package` | declarações |
| Código (Java/Kotlin) e referências | ferramentas Android focadas (exigem JADX + Java) | classes, métodos, chamadas |
| Se for React Native: bundle JS | `analyze_javascript_application` | módulos, telas, rotas |
| Se for Flutter: `libapp.so` (Dart AOT) | `open_binary` + busca de strings | strings, rotas, chaves de tradução; código Dart AOT não é decompilável de forma confiável |
| Recursos de texto (`strings.xml`, ARB, JSON de i18n) | inventário do artefato | lista de funcionalidades e estados |

**Onde roda.** O emulador (BlueStacks) está no computador do dono, e uma sessão do Claude
Code na nuvem não alcança esse computador. A rodada Android acontece numa sessão local do
Claude Code, aberta na pasta do repositório no mesmo computador do emulador. Lá o agente
usa o `adb` (o do BlueStacks ou o do Android Platform-Tools) para:

- tirar captura de cada tela (`adb exec-out screencap -p`)
- ler a árvore de interface com textos e hierarquia (`adb shell uiautomator dump`)
- navegar com toques (`adb shell input tap`), com o dono acompanhando
- copiar o APK instalado (`adb shell pm path <pacote>` e `adb pull`) para a análise estática

Antes: ter o AppBarber: Cliente aberto no BlueStacks e ligar o ADB nas configurações
avançadas do BlueStacks. O passo a passo e o texto para a sessão local estão em
`appbarber/roteiro-android-bluestacks.md`. JADX só é
necessário se o app for nativo (Java/Kotlin). O REA roda pela CLI
(`npx -y rea-agents@latest ...`) ou pelo MCP, se for registrado.

### 3.2 iOS (observação de uso)

O IPA da App Store vem criptografado (FairPlay) e não é analisável sem aparelho
desbloqueado. Por isso, no iOS:

- gravações de tela de cada fluxo (o dono grava com o próprio iPhone)
- capturas de tela de cada estado (vazio, erro, carregando)
- ficha da App Store: descrição, "Privacidade do app", histórico de versões

### 3.3 Registro

Cada achado entra no ledger com: pergunta, conclusão, tipo (**observado**, **inferido**,
**desconhecido**), evidência (ID da evidência REA, arquivo de vídeo + minuto, captura) e
limitações.

## 4. Saídas

```
docs/research/appbarber/
├── 01-observacao-ios.md                       # gravação do iOS (feito)
├── 02-observacao-ios-login-e-agendamentos.md  # segunda gravação do iOS (feito)
├── 02-observacao-android.md                   # emulador: telas, fluxos, estados e regras do FAQ (feito)
├── 03-tecnologia.md                           # framework, SDKs, permissões, deep links (feito)
├── 04-feature-map.md                          # feature AppBarber → decisão Horélia (atualizado com o Android)
├── 05-medidas.md                              # medidas em dp × ADR-0018 (feito)
├── 06-rea-para-horelia.md                     # o que o estudo muda nas specs e no backlog (feito)
└── roteiro-android-bluestacks.md              # como repetir a rodada Android
```

Modelo do `04-feature-map.md`:

| Feature no AppBarber | Evidência | Decisão Horélia | Adaptação para beleza | Prioridade | Spec |
|---|---|---|---|---|---|
| ex.: escolher barbeiro antes do serviço | vídeo 02 @01:12 | adaptar | serviço primeiro, depois profissional (durações variam muito) | P0 | specs/003 |
| ex.: pontos de fidelidade | strings | adiar | fidelidade por estabelecimento | P2 | n/a |

Decisões possíveis: **manter**, **adaptar**, **descartar**, **novo** (o que a Horélia faz e o
AppBarber não: marketplace com descoberta, multi-serviço com profissionais diferentes,
tempo de pausa, anamnese, sinal via Pix com hold, lista de espera automática).

## 5. Limites éticos e legais

- Objetivo: entender funcionalidades e fluxos para desenhar um produto próprio.
- Não copiamos código, textos, imagens, ícones, marca nem layout proprietário.
- Não chamamos a API do AppBarber, não usamos credenciais nem contornamos proteções.
- Os artefatos analisados ficam fora do repositório (só os relatórios entram).
- Dúvida sobre uso comercial dos achados: validar com advogado antes de publicar.

## 6. O que o dono precisa enviar

- [x] Gravação de tela no iPhone: navegação, busca, perfil do estabelecimento, escolha de horário, menu
- [x] AppBarber: Cliente instalado no BlueStacks, aberto como convidado (16/11/2026); conta real para a segunda parte
- [x] ADB ligado no BlueStacks (25/11/2026)
- [x] Sessão local do Claude Code aberta na pasta do repositório (25/11/2026)
- [x] Visto na rodada Android: login e cadastro, carrinho, confirmar, lembrete, cancelar,
      lista de espera, fidelidade, avaliar (até o formulário), preferências, FAQ
- [x] Passada do REA no APK (26/11/2026, pela linha de comando): inventário, assinatura e
      bibliotecas nativas, em `appbarber/03-tecnologia.md`, seção 8. O manifesto pelo REA
      ficou de fora: exige JADX e Java 11 ou mais novo, e as declarações já estão no `dumpsys`
- [x] **Fora do estudo, por decisão do dono (26/11/2026):** confirmação de "Excluir conta",
      push num celular real, pagamento antecipado, cupom e Pix, compra de pacote e
      assinatura, e o estado sem internet. A Horélia desenha essas partes do jeito dela,
      sem precisar copiar o comportamento do AppBarber
- [ ] AppBarber PRO (opcional), para ver como a barbearia configura serviços e agenda
- [ ] AppBeleza (mesma base do AppBarber, voltado para salões): ver a ficha e, se der, o app
