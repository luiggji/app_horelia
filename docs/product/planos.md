# Planos da Horélia (MVP)

Fonte: PRD fechado com o dono. Atualizado em 13/11/2026.

A única receita da Horélia é a **assinatura mensal do estabelecimento**. Não há taxa
sobre o que a cliente paga, nem comissão por cliente nova, nem destaque pago no MVP.

## 1. Planos

| Plano | Código | Preço/mês | Profissionais ativos | Para quem |
|---|---|---|---|---|
| Botão | `botao` | R$ 49 | 1 | autônoma (estabelecimento de uma pessoa) |
| Flor | `flor` | R$ 79 | até 3 | salão pequeno |
| Buquê | `buque` | R$ 99 | até 5 | salão médio |
| Jardim | `jardim` | R$ 149 | ilimitado | salão grande |

Os nomes seguem a ideia da flor, do botão ao jardim.

## 2. O que muda entre os planos

- No MVP, só duas coisas: **número de profissionais ativos** e **franquia mensal de
  mensagens de WhatsApp**. Todos os outros recursos ficam liberados em todos os planos.
- O sistema já nasce com o **liga e desliga de recursos por plano** (`feature_flags`),
  para usar no futuro.
- **Em aberto:** o tamanho da franquia de WhatsApp de cada plano. Entra com um valor
  inicial e é ajustado com o uso real no beta.

Regras para o sistema:

- "Profissional ativo" = registro ativo em `staff_members`, com ou sem login. A dona que
  atende conta como profissional.
- Ao atingir o limite, o app Negócios impede ativar mais uma profissional e mostra o
  plano seguinte. Nada que já existe é desativado sozinho.
- Ao acabar a franquia de WhatsApp, os avisos continuam por push e e-mail. A dona é
  avisada e pode subir de plano.

## 3. Teste e preços

- Teste grátis de **30 dias, sem pedir cartão**.
- São **preços de lançamento**, a confirmar com os salões do piloto.
- O admin muda preços e limites pelo painel, sem mexer no código (tabela `plans`).

## 4. Cobrança

- Contratada e paga **fora do app** (painel web), nunca dentro dele. Assim fica fora das
  regras de compra dentro do app da Apple e do Google.
- Formas de pagamento: cartão recorrente ou Pix Automático (ver ADR-0009: a cobrança
  automática é pela Stripe; o Pix Automático depende de a Stripe oferecer no Brasil).
- **No beta, o admin ativa os planos na mão.** A cobrança automática entra logo depois do MVP.

## 5. Atraso e cancelamento

- **Atraso:** a dona recebe um aviso e tem alguns dias de tolerância. Depois, o painel
  dela é bloqueado, menos a tela de pagamento. Os horários já marcados continuam valendo
  e as clientes não são afetadas.
- **Cancelamento:** o perfil sai do ar e os dados ficam guardados por 90 dias, caso ela
  queira voltar. As clientes com horário marcado são avisadas.

## 6. Metas de 6 meses

- 25 estabelecimentos.
- 1.500 agendamentos por mês.

Com o mix de planos ainda desconhecido, a receita mensal recorrente esperada fica entre
R$ 1.225 (todos no Botão) e R$ 3.725 (todos no Jardim).
