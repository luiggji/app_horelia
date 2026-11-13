# ADR-0010: MVP sem pagamento da cliente dentro do app

- Status: aceito (13/11/2026, decisão do dono na curadoria das telas)
- Data: 13/11/2026
- Substitui: a parte de "sinal via Pix ou cartão" dos planos anteriores

## Contexto

O plano inicial previa sinal pago pela cliente no app (Pix ou cartão), com reserva de
15 minutos, retenção em cancelamento tardio e reembolso. Isso exige uma conta de
recebimento para cada salão no gateway, tratamento de estorno e de contestação, e põe a
Horélia no meio de disputas de dinheiro entre cliente e salão. O app de referência
(AppBarber) funciona só com reserva na barbearia observada. O dono decidiu não assumir
essa responsabilidade na primeira versão.

## Decisão

- No MVP a cliente **reserva** pelo app e **paga no salão**. Não há sinal, Pix, cartão,
  reembolso nem crédito dentro do app.
- O valor recebido é registrado pelo salão no fechamento do atendimento (comanda), no app
  Negócios: forma de pagamento e valor. É daí que saem faturamento, caixa e comissão.
- Proteção contra falta sem dinheiro envolvido: lembrete na antecedência escolhida,
  confirmação de presença, lista de espera para a vaga que abrir, e bloqueio de
  agendamento online depois de um número de faltas definido pelo salão.
- O modelo de dados continua preparado (`payments`, política aceita guardada no
  agendamento), para ligar o sinal depois sem migração destrutiva.

## Alternativas

- Sinal via Pix já no MVP: reduz faltas com mais força, mas custa semanas de integração,
  cadastro de cada salão no gateway e suporte a estornos.
- Pagamento total antecipado: mesma complexidade, com mais atrito para a cliente.

## Consequências

- Saem do MVP as telas de pagamento por Pix, a linha de sinal na revisão, as opções de
  estorno no cancelamento e o "sinal pago" nos detalhes.
- O cadastro da cliente fica mínimo: nome e celular. CPF deixa de ser necessário.
- A escolha do gateway para o sinal (Stripe Connect ou Mercado Pago) sai do caminho
  crítico e vira decisão de depois do MVP.
- A assinatura do salão continua como no ADR-0009.
- Métrica a acompanhar no beta: taxa de faltas. Se ficar alta, o sinal volta para a fila.
