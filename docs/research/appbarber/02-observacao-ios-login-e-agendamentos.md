# AppBarber Cliente no iOS: login, convidada e agendamentos

- Fontes: segunda gravação de tela do dono (12/11/2026, 1 min, iPhone) e o relato dele
  no chat sobre a tela de agendamentos.
- A gravação fica fora do repositório: mostra contas Google pessoais.
- Complementa `01-observacao-ios.md`.

## 1. Navegar sem conta (observado)

- Sem login, o app abre direto na Home com "Welcome", busca, carrossel e a lista
  "Close to you" (estabelecimentos por perto, com distância). Não há "Last appointment".
- Dá para abrir o perfil do estabelecimento, ver serviços e até escolher dia e
  profissional sem conta.
- O login só aparece quando a pessoa tenta agendar ("Schedule") ou abre a aba Menu.

## 2. Tela de login (observado)

- Logo, título "Log in to continue" e o texto "Schedule online, receive notifications,
  redeem items from the loyalty program and much more...".
- Opções, nesta ordem: Continue with Apple; Continue with Facebook (com o selo "Will be
  discontinued"); Continue with Google (com o selo **"Last access"**, indicando o método
  usado da última vez); Continue with email or phone; Continue with access code.
- Link "New registration".
- Google abre a tela do sistema ("appbarberCli wants to use google.com to Sign In") e o
  consentimento do Google com o nome do projeto **"AppBarber/AppBeleza"**.
- Depois do login, o app volta exatamente para onde a pessoa estava (a tela de escolher
  profissional e horário).

**Inferido:** o mesmo fornecedor tem uma linha para beleza (AppBeleza), o que reforça
que a Horélia compete com um produto existente no mesmo segmento. Vale olhar o AppBeleza
na loja antes do lançamento.

## 3. Pagamento (relato do dono)

Na barbearia usada no teste, não há pagamento dentro do app: só reserva, agendamento e
cancelamento. **Inferido:** pagamento online depende da configuração de cada barbearia.

## 4. Agendamento marcado (relato do dono)

- O menu de agendamentos mostra o horário, o serviço, a profissional e a barbearia.
- Dá para cancelar pelo app.
- Aparece um modal perguntando com quanto tempo de antecedência a pessoa quer ser
  lembrada, com opções como **24 h, 6 h e 30 min**.

**Desconhecido:** se o lembrete é por push, WhatsApp ou e-mail; se dá para remarcar; se
há prazo ou multa no cancelamento. Fica para a rodada no emulador, com um agendamento real.

## 5. O que entra na Horélia

| Achado | Decisão |
|---|---|
| Navegar sem conta, login só para agendar | manter (já estava no plano) |
| Voltar para o ponto do fluxo depois do login | manter: requisito da spec de autenticação |
| Selo "último acesso" no método de login usado antes | manter |
| Login com Facebook | descartar |
| "Access code" | corrigido na rodada Android: é um código de login enviado por e-mail, não um código do estabelecimento; manter (ADR-0011). Ver `02-observacao-android.md` |
| A cliente escolhe a antecedência do lembrete (24 h, 6 h, 30 min) | adaptar: opções de 24 h, 6 h, 2 h e 30 min, dentro do que o salão permitir |
| Pagamento opcional por estabelecimento | manter: sinal é configuração do salão |
