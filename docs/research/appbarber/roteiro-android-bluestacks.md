# Roteiro da rodada Android do REA (BlueStacks)

Rodada 2 do plano `docs/research/rea-appbarber-cliente.md`. O AppBarber: Cliente roda no
BlueStacks do computador do dono. Uma sessão do Claude Code na nuvem não alcança esse
computador, então esta rodada acontece numa **sessão local**, aberta na pasta do
repositório no mesmo computador do BlueStacks.

## 1. Antes de começar (no computador do BlueStacks)

1. No BlueStacks 5: Configurações → Avançado → ligar **Android Debug Bridge (ADB)** e
   anotar o endereço que aparece (normalmente `127.0.0.1:5555`).
2. Ter o `adb`. O BlueStacks já traz um (`HD-Adb.exe`, na pasta de instalação, em geral
   `C:\Program Files\BlueStacks_nxt\`). Outra opção: `winget install Google.PlatformTools`.
3. Atualizar o repositório (`git pull`) e abrir o Claude Code na pasta `app_horelia`: app
   Claude para desktop → Code → escolher a pasta, ou `claude` num terminal dentro dela.
4. Deixar o AppBarber: Cliente aberto como convidado.

## 2. Texto para colar na sessão local

```text
Vamos fazer a rodada Android do REA do AppBarber: Cliente, seguindo o CLAUDE.md (seção 15)
e o roteiro docs/research/appbarber/roteiro-android-bluestacks.md. O app está aberto no
BlueStacks deste computador, como convidado, com ADB ligado em 127.0.0.1:5555.
Comece conectando o adb e me mostrando o pacote, a versão e a densidade da tela. Depois
percorra o fluxo de convidada tela por tela, guardando captura e árvore de interface de
cada uma em research-artifacts/ (fora do git). Quando chegar a hora de entrar com conta,
me avise: eu mesmo digito os dados. No fim, escreva os relatórios da seção 6 do roteiro,
commite só os relatórios (docs(research)) e faça push.
```

## 3. Passos da sessão

1. **Conectar:** `adb connect 127.0.0.1:5555` e `adb devices`.
2. **Identificar:** pacote (`adb shell pm list packages`, procurando por "barber"),
   versão (`adb shell dumpsys package <pacote>`, linha `versionName`), resolução e
   densidade (`adb shell wm size` e `adb shell wm density`).
3. **Cada tela, na ordem do fluxo, com um número e um nome curto:**
   - captura: `adb exec-out screencap -p > research-artifacts/appbarber/android/NN-nome.png`
   - árvore de interface: `adb shell uiautomator dump /sdcard/ui.xml` e
     `adb pull /sdcard/ui.xml research-artifacts/appbarber/android/NN-nome.xml`
   - tela atual: `adb shell dumpsys activity activities` (linha `mResumedActivity`)
4. **Navegar:** o dono toca no BlueStacks, ou a sessão usa `adb shell input tap X Y` com o
   dono acompanhando. Senha, código e dados pessoais: sempre o dono digita, nunca o adb.
5. **Medir:** nos `bounds` do XML, converter pixel em dp com
   `dp = pixels × 160 ÷ densidade`. Medir área de toque dos botões, altura de botão, de
   campo, da barra de baixo e das linhas de texto (dá uma boa ideia do tamanho da fonte).
6. **Ordem do fluxo:**
   1. Convidada: início, busca, perfil do estabelecimento (serviços, equipe, avaliações,
      sobre), escolha de serviço, profissional, dia e horário, até onde o app pede conta.
   2. Com a conta real (o dono entra): agendar de ponta a ponta, detalhe do agendamento,
      remarcar, cancelar, avaliar, notificações, preferências, perfil, pagamento e
      pacotes (se houver) e exclusão de conta **só até a tela de confirmação, sem excluir**.
   3. Estados que aparecerem: vazio, erro, sem internet (modo avião no BlueStacks),
      carregando.
7. **Análise estática (só inventário):** `adb shell pm path <pacote>` e `adb pull` dos
   APKs para `research-artifacts/appbarber/apk/`. Identificar o framework
   (`lib/*/libflutter.so` indica Flutter; `libreactnativejni.so` ou
   `assets/index.android.bundle`, React Native; senão, nativo), as permissões e os SDKs
   pelo manifesto (ferramenta `inspect_android_package` do REA, ou `aapt dump badging`).

## 3.1 O que aprendemos na rodada de 25/11/2026

- O ADB pode estar desligado mesmo depois de ligado uma vez: conferir
  `bst.enable_adb_access` em `C:\ProgramData\BlueStacks_nxt\bluestacks.conf` (precisa ser
  `"1"`, com o BlueStacks fechado na hora de editar). A porta da instância fica na linha
  `bst.instance.<nome>.adb_port`.
- Depois de abrir o BlueStacks, o `adb` pode aparecer como `emulator-5554` e
  `127.0.0.1:5555` ao mesmo tempo. Esperar `getprop sys.boot_completed` dar `1` antes de
  qualquer comando.
- `screencap` sai **preto** se a janela do BlueStacks estiver minimizada. Deixar a janela
  visível.
- `uiautomator dump` trava em tela com animação contínua (o carrossel da Início). Usar
  `timeout 25 uiautomator dump ...` e repetir a captura quando ela falhar.
- O pacote é `br.com.starapp.appbarbercli` e a tela é uma só (`starapp.cliente.MainActivity`).
  Para voltar ao app sem tocar em nada: `am start -n br.com.starapp.appbarbercli/starapp.cliente.MainActivity`.
- Antes de cada toque, conferir que o AppBarber está em primeiro plano
  (`dumpsys window | grep mCurrentFocus`): um "voltar" a mais leva à tela inicial do
  BlueStacks, que tem atalhos de jogos.
- Depois de agendar, o app chama o pedido de avaliação da Play Store. No emulador a janela
  fica invisível e trava o `uiautomator` até ser fechada com "voltar".
- Modo avião derruba o próprio `adb`; o estado sem internet precisa de outro jeito.
- Agendamento de teste: usar uma barbearia que não seja a do dono, marcar com alguns dias
  de folga e cancelar logo depois das capturas. Não tocar em "Confirmar presença".

## 3.2 REA no APK (26/11/2026)

- O REA 6.10.1 exige Node 24.22.1 ou mais novo (ou 22.23.4, ou 26.12.1). Com Node mais
  velho, `npx rea-agents` para na checagem de versão, e foi isso que pareceu "travar" em
  25/11.
- Configurar: `npx -y rea-agents@latest doctor --client claude_code --json` (só lê), depois
  `setup --client claude_code --dry-run --json` para ver o plano e `setup --client
  claude_code --yes` para aplicar. Ele grava em `~/.claude.json` (com cópia
  `.rea.backup`) e põe uma cópia da skill em `~/.claude/skills/`.
- Na sessão do app para desktop, o servidor do REA não carregou mesmo depois de reabrir o
  app. A CLI resolve: `node <cache do npx>/rea-agents/scripts/rea.mjs <comando>`, com
  `--detail summary --evidence_output <arquivo>` para guardar a evidência completa.
- Comandos que funcionam sem programa extra: `inspect-artifact` (inventário do pacote),
  `inspect-apk-signature` e `audit-release-exposure` (este não avalia APK).
  `inspect-android-package` exige o JAR do `jadx-headless-mcp` e Java 11 ou mais novo.
- Guardar as saídas em `research-artifacts/appbarber/rea/`, fora do git.

## 4. Limites (CLAUDE.md, seção 15)

- Não copiar código, textos, imagens, ícones, marca nem layout. A Horélia é original.
- Não chamar a API do AppBarber, não usar proxy nem interceptar tráfego, não contornar
  proteções. Entrar com a conta do dono pelo próprio app é uso normal.
- Capturas, árvores e APKs ficam em `research-artifacts/`, que o git ignora.
- Dados da conta real (nome, celular, e-mail, endereço, histórico) não entram nos
  relatórios: descrever a tela, não o dado.
- Toda conclusão diz se é **observado**, **inferido** ou **desconhecido**, com a captura de
  referência (`NN-nome`).

## 5. Quando acabar

Atualizar o status no plano (`rea-appbarber-cliente.md`, seção 6) e commitar só os
relatórios, no nome do dono:

```text
docs(research): add the android round of the appbarber study
```

## 6. Relatórios

| Arquivo | Conteúdo |
|---|---|
| `02-observacao-android.md` | telas, fluxos e estados, como convidada e com conta, com as capturas de referência |
| `03-tecnologia.md` | framework, SDKs, permissões e deep links |
| `05-medidas.md` | tabela AppBarber × Horélia: área de toque, botão, campo, barra de baixo, texto de leitura e legenda, em dp; entra na revisão do ADR-0018 |
| `04-feature-map.md` | acrescentar o que a rodada Android mostrou, com a decisão Horélia |
