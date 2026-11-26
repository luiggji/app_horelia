# ADR-0032: Evento no calendário do celular sem permissão de calendário

- Status: aceito
- Data: 26/11/2026
- Origem: emenda FR-071 da spec 005 ("Pôr no calendário do celular"), aprovada pelo dono em
  26/11/2026
- Pacote novo: `add_2_calendar` 3.1.1 (MIT), no app da cliente

## Contexto

No "Horário marcado" (CLI-35) e no detalhe de um horário por vir (CLI-41), a cliente quer
levar o horário para o calendário do celular. A FR-071 pede a tela de novo evento do
próprio sistema, já preenchida (serviços e salão no título, início e fim no fuso do salão,
endereço quando ele pode aparecer), e proíbe pedir permissão de calendário. A Horélia nunca
lê nem muda o evento depois: ao remarcar ou cancelar, a tela lembra a cliente de ajustar a
agenda do celular. Os botões já existiam na V2 e, até aqui, só mostravam o aviso da
demonstração.

## Decisão

**`add_2_calendar` atrás de uma interface.** O domínio de `appointments` ganha
`DeviceCalendarRepository` (só `addEvent`); a implementação `SystemCalendarRepository` usa
um `DeviceCalendarService`, e o `Add2CalendarService` é o único lugar que importa o
pacote. Os testes usam serviço e repositório falsos.

**Sem permissão em nenhum caso**, conferido no código nativo da versão 3.1.1:

- Android: `Intent.ACTION_INSERT` para o app de calendário. Não precisa de permissão; o
  manifesto só declara o `<queries>` desse intent (visibilidade de pacotes, API 30+).
  `WRITE_CALENDAR` e `READ_CALENDAR` **não** entram.
- iOS 17 ou mais novo: o pacote mostra o `EKEventEditViewController` direto, que roda fora
  do app e não pede acesso.
- iOS 15 e 16: ali o pacote pediria acesso total ao calendário antes de mostrar a tela. O
  app **não chama o pacote** nessas versões (lê a versão em `Platform.operatingSystemVersion`)
  e diz "Não deu para abrir o calendário do celular", como a FR-071 manda quando o aparelho
  não consegue abrir. O mesmo vale para a web.

**Respostas.** No Android, `false` quer dizer que nenhum app recebeu o evento: a tela avisa.
No iOS, `false` quer dizer que ela fechou a tela sem salvar: não é erro e nada aparece.

**`NSCalendarsUsageDescription` no `Info.plist`.** O app nunca pede acesso, mas o binário
liga o EventKit do pacote, e a revisão da App Store recusa o envio sem o texto de propósito.
O texto diz o que o app faz e que ele não lê nem muda eventos.

## Alternativas consideradas

- **Arquivo `.ics` aberto pelo sistema**: funciona no iOS 15 e 16 sem permissão, mas pede
  gravar arquivo e um pacote de compartilhamento ou de caminho, e no Android depende do app
  que abrir o arquivo. Mais peças para o mesmo resultado.
- **Canal nativo próprio** (intent no Android, `EKEventEditViewController` no iOS): o mesmo
  comportamento do pacote, com código nativo a manter nos dois sistemas.
- **`device_calendar` e afins**: leem e gravam no calendário com permissão total. O
  contrário do que a FR-071 pede.

## Consequências

- Um pacote a mais no app da cliente, com código nativo; a atualização dele tem de manter o
  comportamento sem permissão (conferir o Swift e o Kotlin a cada versão).
- No iOS 15 e 16 o botão aparece, mas responde que o aparelho não abre o evento. Se a
  versão mínima subir para 17, o caso some.
- Nenhum dado sai do aparelho: o evento é montado no app com o que a cliente já vê.
