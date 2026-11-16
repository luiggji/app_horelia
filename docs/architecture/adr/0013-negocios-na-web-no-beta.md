# ADR-0013: Horélia Negócios na web no beta, lojas depois

- Status: aceito
- Data: 16/11/2026
- Altera: ADR-0002 (só a forma de distribuir o app Negócios no beta)

## Contexto

O ADR-0002 prevê dois apps Flutter, cada um com ficha própria nas lojas. Para o app
Negócios, três pontos pesam contra publicar nas lojas já no beta fechado:

- O beta tem poucos salões, convidados, e o Negócios vai mudar muito nessa fase. Cada
  versão nas lojas passa por revisão, principalmente na Apple.
- A assinatura do salão é contratada na web, nunca dentro do app (ADR-0009). A Apple só
  libera um app grátis de um serviço pago fora dele se o app não vender nem levar a
  pessoa para a compra (regra 3.1.3(f) das diretrizes da App Store). O cadastro do salão, o
  checkout da Stripe e a tela de assinatura atrasada vão existir na web de qualquer jeito.
- A dona e a recepção usam muito o computador, onde uma agenda cheia cabe melhor. O
  AppBarber tem os dois: o app "AppBarber PRO" nas lojas e um painel web, que a ficha da
  App Store chama de "Webadmin".

## Decisão

- `apps/negocios` continua sendo um app Flutter, com o alvo web ligado desde o início.
  É o mesmo código para web, Android e iOS.
- **No beta fechado, o Negócios é publicado só na web:** painel no navegador, que pode
  ser instalado na tela inicial do celular (PWA). A hospedagem é escolhida na Fase 4.
- **Android e iOS do Negócios vão para as lojas quando o beta abrir**, ou antes, se a
  falta de notificação no iPhone atrapalhar o beta. Não há reescrita, só publicação.
- O app Cliente não muda: vai para as lojas, com TestFlight e teste fechado do Google
  Play durante o beta.
- Os pacotes que o Negócios usa (`horelia_core`, `horelia_ui`, `horelia_data`) precisam
  rodar na web. Antes de entrar, toda dependência nova é conferida também na web.

## Alternativas

- **Negócios nas lojas desde o beta (o ADR-0002 como estava):** notificação confiável e
  cara de app desde o início, mas cada correção espera a revisão da loja, e é uma ficha
  a mais para preparar antes do beta.
- **Painel web em outra tecnologia (Next.js):** bom para a web, mas é uma segunda stack
  para uma pessoa manter, e o código não vai para as lojas depois.
- **Painel web só para a dona, com o app nas lojas para as profissionais:** duas
  superfícies para manter já no beta.

## Consequências

- Uma correção no Negócios chega aos salões em minutos, sem revisão de loja.
- Notificação no navegador: funciona no Android (Chrome) e no computador. No iPhone, só
  quando o painel é adicionado à tela inicial (iOS 16.4 ou mais novo). O aviso de novo
  agendamento também vai por e-mail ou WhatsApp, como reforço.
- O Flutter web demora mais na primeira abertura (carrega alguns MB). Para um painel de
  uso diário, isso é aceitável.
- A sessão fica guardada no navegador, que protege menos que o armazenamento seguro do
  celular. O 2FA obrigatório no painel da dona (já decidido) cobre parte disso. A
  hospedagem precisa de HTTPS e de cabeçalhos de segurança (CSP).
- No navegador, o login do Negócios é Google ou código por e-mail. O botão da Apple
  continua só no iPhone (ADR-0011).
- O design do Negócios precisa de layout para tela larga (computador) e para celular,
  desde o inventário `NEG-xx`.
- O trabalho de loja do Negócios fica para a abertura do beta: fotos da ficha, conta de
  teste para o revisor, exclusão de conta no app, informações de privacidade e a revisão
  da regra de contratação fora do app (ADR-0009). Quando estiver nas lojas, o app no
  iPhone não mostra preço, botão nem link de compra.
- No release, a tag `negocios-v*` publica a web enquanto o Negócios não estiver nas lojas.
- Contas de desenvolvedor: o beta pode começar com contas pessoais. A Apple aceita conta
  individual (o vendedor aparece com o nome do dono) e permite converter para organização
  depois, com CNPJ e D-U-N-S. No Google Play, conta pessoal nova precisa de um teste
  fechado com 12 pessoas por 14 dias seguidos antes da produção, o que cabe no beta. O
  CNPJ é obrigatório antes da primeira cobrança de um salão (conta da Stripe, nota
  fiscal e termos).
