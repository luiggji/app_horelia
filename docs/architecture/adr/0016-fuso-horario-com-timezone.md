# ADR-0016: Fuso horário do estabelecimento com o pacote `timezone`

- Status: aceito
- Data: 16/11/2026

## Contexto

A regra do projeto é guardar instantes em UTC e ler tudo no fuso do estabelecimento,
nunca no do aparelho (CLAUDE.md, seção 6). O Dart só conhece UTC e o fuso do próprio
aparelho. O Brasil não tem horário de verão desde 2019, mas ele pode voltar por lei, e
uma cliente pode estar viajando com o celular em outro fuso. Fixar "-03:00" no código
quebraria nos dois casos.

## Decisão

- O `horelia_core` usa o pacote [`timezone`](https://pub.dev/packages/timezone) 0.11.2,
  publicado pelo time do Dart (labs.dart.dev), em Dart puro e com suporte a web.
- A base de fusos usada é a de 10 anos (`latest_10y`: cinco anos para trás e cinco para
  a frente), que ocupa cerca de 70 KB no app. A base completa só serviria para datas
  antigas, que a Horélia não usa.
- Dois tipos ficam no core: `EstablishmentTimeZone` (um fuso IANA, como
  `America/Sao_Paulo`) e `ZonedDateTime` (um instante lido nesse fuso). Um `Clock`
  injetável dá a hora atual em UTC, para que os testes fixem o tempo.
- Quando um horário local não existe, porque o relógio adianta, ele é empurrado para a
  frente pelo tamanho do salto (02:30 vira 03:30). Quando um horário local acontece duas
  vezes, porque o relógio atrasa, vale a primeira vez. É o comportamento do pacote, e os
  testes provam isso com fusos que mudam de horário em 2026 (Nova York e Santiago).
- A regra da agenda continua no banco (ADR-0006). O Postgres tem a própria base de
  fusos e calcula os horários livres; o app usa o `ZonedDateTime` para mostrar horários
  e montar os pedidos.

## Alternativas

- **Offset fixo de -03:00:** simples, mas erra se o horário de verão voltar e não serve
  para salões em outro fuso.
- **Base de fusos completa (`latest_all`):** cerca de seis vezes maior, só para datas que
  o app não mostra.
- **Pedir ao servidor a hora local já pronta:** cada tela dependeria da internet até para
  mostrar um horário guardado.

## Consequências

- As regras de fuso vão empacotadas no app. Se a lei mudar, é preciso subir a versão do
  `timezone` e publicar o app de novo, ou o app mostra o horário errado. O banco, que
  decide a agenda, é atualizado pelo Supabase.
- A base de 10 anos precisa ser renovada antes de 2031, subindo a versão do pacote.
