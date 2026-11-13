# ADR-0009: Stripe para a assinatura do estabelecimento

- Status: aceito (12/11/2026, decisão do dono; atualizado em 13/11/2026 com os planos do PRD)
- Data: 12/11/2026

## Contexto

A receita da Horélia é a assinatura mensal do estabelecimento. O dono já opera esse
fluxo com a Stripe em outro produto (7BOX): checkout, webhooks, plano ativo só com
pagamento em dia. Reaproveitar um fluxo conhecido reduz risco e tempo.

Este ADR trata **só da assinatura do salão**. O sinal pago pela cliente ao salão é outro
problema (dinheiro de terceiros, repasse, Pix) e continua em aberto.

## Decisão

- **No beta, a ativação é manual:** o admin da Horélia ativa e troca o plano pelo painel.
  A cobrança automática pela Stripe entra logo depois do MVP.
- Planos e preços cadastrados na Stripe (Products e Prices); a tabela `plans` guarda o
  `stripe_price_id` e os limites de cada plano.
- A dona assina pelo **Checkout hospedado da Stripe**, aberto no navegador. Uma Edge
  Function cria a sessão de checkout e devolve o link.
- Uma Edge Function recebe os webhooks da Stripe, valida a assinatura do evento, grava o
  evento com chave única (idempotência) e atualiza `subscriptions`.
- Estados em `subscriptions`: `trialing` (30 dias, sem cartão), `active`, `past_due`
  (aviso + tolerância), `suspended` (painel bloqueado, menos a tela de pagamento; horários
  já marcados continuam valendo e as clientes não são afetadas), `canceled` (perfil sai do ar; dados guardados por 90 dias).
- Troca de cartão, de plano e cancelamento pelo portal do cliente da Stripe.
- Os apps não vendem a assinatura nem levam para a compra: a contratação acontece na web.

## Alternativas

- Mercado Pago ou outro gateway brasileiro para a assinatura: Pix mais forte, mas um
  fluxo novo para construir e manter, sem o código de referência do 7BOX.
- Compra dentro do app (lojas): comissão de 15% a 30% e regras de loja para um serviço
  B2B que pode ser contratado fora.

## Consequências

- O fluxo do 7BOX vira referência: checkout antes do acesso, webhook, bloqueio sem
  pagamento. Na spec de assinatura, o dono traz esse código para consulta.
- Pix Automático: conferir se a Stripe oferece para contas brasileiras. Se não oferecer,
  o MVP cobra só no cartão recorrente e o Pix fica como evolução.
- A regra das lojas sobre contratação fora do app deve ser revisada antes de publicar o
  app Negócios.
- O gateway do sinal da cliente (Stripe Connect ou Mercado Pago) será decidido em outro
  ADR, depois de uma prova de conceito com subconta, repasse e Pix.
