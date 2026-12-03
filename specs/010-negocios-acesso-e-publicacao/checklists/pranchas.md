# Pranchas da spec 010: aprovação do dono

**Para quem**: o dono do produto. **Criado**: 03/12/2026.

As telas desta spec só começam depois das pranchas aprovadas (item 6 de "O que o dono
configura fora do código" da [`spec.md`](../spec.md) e a coluna "Prancha antes do código?" de
[`contracts/app.md`](../contracts/app.md)). As fontes estão em
`docs/design/fontes/claude-design-v2/V2-NGW-30-*` a `V2-NGW-39-*` e `V2-CLI-48-*`, e as
prévias, com uma linha sobre cada uma, em
[`docs/design/previas/010/LEIA.md`](../../../docs/design/previas/010/LEIA.md). Para ver por
rodada, há uma folha de contato para cada uma: `docs/design/previas/010/contato-rodada-1.jpg`
(NGW-30 a NGW-32 e CLI-48), `-2` (NGW-33 a NGW-36) e `-3` (NGW-37 a NGW-39).

**Aprovação do dono:** 

As escolhas P1 e P2 de [`escolhas-do-plano.md`](escolhas-do-plano.md) ainda esperam a
resposta. As pranchas seguem as recomendações **P1-A** e **P2-A**; com as outras, muda a
`NGW-34-Dados` (P1) e uma frase em três pranchas (P2), com o detalhe no fim do `LEIA.md`.
As pranchas usam a casca da spec 009 (NGW-06) e o topo da 008, ainda não aprovados.

## Pranchas e o que cada uma trava

- [ ] **Espera o dono.** **NGW-30 Convite e entrada** (`NGW-30-Convite`, `-Entrar`,
  `-Estados`, `-Entrada-estados`, `-Convite-celular`), **NGW-31 Segundo passo**
  (`NGW-31-Criar`, `-Codigos`, `-Pedir`, `-Estados`, `-Pedir-celular`) e **NGW-32 Termos do
  estabelecimento** (`NGW-32-Termos`, `-Estados`, `-Termos-celular`). Travam as telas das
  features `access`, `security` e `onboarding` (termos) e os ajustes da NGW-01 e da NGW-02.
- [ ] **Espera o dono.** **NGW-33 Primeiros passos** (`NGW-33-Primeiros-passos`, `-Estados`,
  `-Em-analise`, `-Devolvido`, `-No-ar`, `-Equipe`, `-Primeiros-passos-celular`) e **NGW-34
  Dados do salão** (`NGW-34-Dados`, `-Estados`, `-Dados-celular`). Travam `onboarding` e
  `registration`.
- [ ] **Espera o dono.** **NGW-35 Acesso da equipe** (`NGW-35-Equipe`, `-Convidar`,
  `-Confirmar`, `-Estados`, `-Bloco-profissional`, `-Equipe-celular`) e **NGW-36 Resumo**
  (`NGW-36-Resumo`, `-Estados`, `-Resumo-celular`). Travam `team_access`, o bloco na ficha
  da profissional da 009 e `summary`.
- [ ] **Espera o dono.** **NGW-37 Avisos no navegador** (`NGW-37-Convite`, `-Avisos`,
  `-Estados`, `-Avisos-celular`) e **NGW-38 Faixas, menu e instalar** (`NGW-38-Menu`,
  `-Agenda-faixas`, `-Faixas`, `-Instalar`, `-Instalar-celular`). Travam `web_notifications`
  e o `shell` (o menu é compartilhado com as specs 008 e 009).
- [ ] Ajuste no padrão, revisado pelo orquestrador (o contrato não pede prancha): **NGW-39
  Conta e segurança** (`NGW-39-Conta`, `-Estados`, `-Conta-celular`) e **CLI-48**, no app da
  cliente (`CLI-48-Entrar-conferindo`, `-Entrar-desafio`, `-Entrar-falha`,
  `-Sair-de-todos`).
- [ ] Ajuste pequeno, sem travar: a NGW-01, a NGW-02, a agenda (NGW-03 e NGW-04), a lista
  lateral da 009 e a ficha da profissional (NGW-10) ganham o que está desenhado só dentro
  das pranchas da 010. As pranchas aprovadas não foram mexidas.

## Requisito × prancha

"Sem tela" quer dizer que o requisito é do banco, dos e-mails, da publicação ou dos testes, e
nada nas telas desta rodada o desenha.

| Requisito | O que pede | Pranchas |
|---|---|---|
| FR-001 | só a Horélia abre salão; sem convite, "beta por convite" | NGW-30-Convite ("A Horélia convidou você"), NGW-30-Entrar e NGW-30-Entrada-estados ("só para convidados") |
| FR-002 | convite de dona: 7 dias, uso único, só o e-mail certo | NGW-30-Convite (validade e "Só para"), NGW-30-Estados |
| FR-003 | a planilha preenche antes; envio e busca só da dona | NGW-33-Estados (sem a 009, "A Horélia preenche para você"), NGW-33-No-ar |
| FR-004 | o e-mail do convite | sem tela (molde de e-mail); o que ele diz é o mesmo do NGW-30-Convite |
| FR-005 | sem sessão vai à entrada e volta; estados do link | NGW-30-Entrar, NGW-30-Estados |
| FR-006 | a dona aceita os termos do estabelecimento; versão nova com o que mudou | NGW-32-Termos, NGW-32-Estados |
| FR-007 | a equipe aceita os termos da conta | NGW-32-Estados ("Equipe: termos da conta") |
| FR-008 | primeiros passos como tela inicial, com o progresso | NGW-33-Primeiros-passos, NGW-33-Primeiros-passos-celular |
| FR-009 | o que falta vem do banco e recarrega | NGW-33-Estados ("O banco disse que ainda falta") |
| FR-010 | recomendados à parte, "Pular por enquanto" | NGW-33-Primeiros-passos, NGW-33-Estados (pulado) |
| FR-011 | só a dona envia, só completo | NGW-33-Primeiros-passos (desligado com o motivo), NGW-33-Estados |
| FR-012 | em análise, devolvido, aprovado uma vez | NGW-33-Em-analise, NGW-33-Devolvido, NGW-33-No-ar |
| FR-013 | gerência e profissional veem que a dona está terminando | NGW-33-Equipe |
| FR-014 | convidar por e-mail ou link | NGW-35-Convidar, NGW-35-Estados (e-mail não enviado, "Copiar link") |
| FR-015 | convite de profissional ligado a um cadastro | NGW-35-Convidar ("Cadastro de profissional") |
| FR-016 | o que cada papel vê | NGW-38-Menu, NGW-35-Equipe (quadro ao lado), NGW-34-Estados, NGW-36-Estados |
| FR-017 | permissão do banco; outro salão "não encontrado" | NGW-34-Estados e NGW-36-Estados ("só da dona"), NGW-30-Estados (não encontrado) |
| FR-018 | só a dona mexe na equipe; sempre uma dona | NGW-35-Estados (última dona), NGW-39-Estados (última dona) |
| FR-019 | tirar o acesso vale na hora; a tela sai em até 5 minutos | NGW-35-Estados (tirar, retirado), NGW-38-Instalar (acesso retirado) |
| FR-020 | sair do salão por conta própria | NGW-39-Estados ("Sair deste salão"), NGW-39-Conta-celular |
| FR-021 | limite do plano no convite de profissional | NGW-35-Estados (limite do plano) |
| FR-022 | histórico de cada ação | sem tela (o histórico do salão é da spec 001); citado em NGW-31-Estados e NGW-32-Termos |
| FR-023 | segundo passo para dona e gerência | NGW-31-Criar, NGW-30-Entrada-estados ("Pede o segundo passo") |
| FR-024 | app autenticador e 10 códigos; opcional para a profissional | NGW-31-Criar, NGW-31-Codigos, NGW-31-Estados, NGW-39-Estados |
| FR-025 | 5 erros travam 15 minutos; navegador novo e 30 dias | NGW-31-Estados (travado), NGW-31-Pedir |
| FR-026 | só a Horélia zera o de outra pessoa | NGW-31-Estados ("Perdi tudo: a Horélia zera") |
| FR-027 | segundo passo do admin | sem tela (ferramenta de linha de comando) |
| FR-028 | computador do salão: 8 horas, nada guardado, "Trocar de pessoa" | NGW-30-Entrar, NGW-38-Faixas, NGW-38-Menu, NGW-38-Instalar (sessão terminou), NGW-39-Conta |
| FR-029 | "Sair de todos os lugares" | NGW-39-Conta, NGW-39-Estados, CLI-48-Sair-de-todos |
| FR-030 | verificação de que é uma pessoa, acessível; vale no app | NGW-30-Entrar, NGW-30-Entrada-estados, CLI-48 (três primeiras) |
| FR-031 | o teste começa na aprovação | NGW-33-No-ar, NGW-36-Resumo |
| FR-032 | plano ou teste, limite, sem botão de pagar | NGW-36-Resumo, NGW-36-Estados |
| FR-033 | teste acabando e acabado | NGW-36-Estados, NGW-38-Faixas |
| FR-034 | números do mês no fuso do salão | NGW-36-Resumo, NGW-36-Estados (sem atendimento, trocando o mês) |
| FR-035 | só a dona lê o resumo | NGW-36-Estados ("só da dona") |
| FR-036 a FR-038 | HTTPS, regra de segurança, endereço provisório | sem tela (publicação) |
| FR-039 | instalar, uma vez, e o passo a passo do iPhone | NGW-38-Instalar, NGW-38-Instalar-celular |
| FR-040 | versão nova sem recarregar sozinho; versão que não funciona mais | NGW-38-Faixas, NGW-38-Instalar |
| FR-041 | sem internet, nunca agenda velha | NGW-38-Agenda-faixas, NGW-38-Instalar |
| FR-042 | convite antes do pedido do navegador; negado | NGW-37-Convite, NGW-37-Estados |
| FR-043 | quem recebe o quê | NGW-37-Avisos (texto do interruptor) |
| FR-044 | o aviso sem dado da cliente; abre a situação de agora | NGW-37-Avisos (exemplos), NGW-37-Estados (horário que mudou) |
| FR-045 | onde funciona | NGW-37-Avisos ("Onde funciona"), NGW-37-Avisos-celular |
| FR-046 | o navegador para de receber | NGW-37-Estados ("Saiu ou perdeu o acesso", desligado) |
| FR-047 | salão suspenso | NGW-38-Faixas (dona e equipe), NGW-35-Estados, NGW-30-Entrada-estados |
| FR-048 | salão encerrado | NGW-38-Faixas, NGW-30-Estados, NGW-30-Entrada-estados |
| FR-049 a FR-051 | e-mail apagado em 30 dias, exclusão da conta, nada pessoal em log | sem tela; NGW-30-Estados mostra o e-mail com parte escondida |
| FR-052 | estados, teclado, leitor, zoom, toque de 48, contraste | as pranchas `-Estados` de cada código; os rótulos estão no código; os botões pequenos desenham 44, como nas NGW-01 a 27, e o toque de 48 se prova na tela Flutter |
| FR-053 | ação trava a tela | NGW-30-Estados (aceitando), NGW-31-Estados (conferindo), NGW-32-Estados, NGW-33-Estados (enviando), NGW-34-Estados (salvando), NGW-35-Estados (convidando), NGW-37-Estados (ligando), NGW-39-Estados (saindo) |
| FR-054 | isolamento | sem tela (banco) |
| FR-055 | ver e editar os dados de cadastro | NGW-34-Dados, NGW-34-Dados-celular |
| FR-056 | documento e e-mail só da dona; gerência lê; profissional não vê | NGW-34-Dados (quem vê o quê), NGW-34-Estados |
| FR-057 | vale assim que salva; documento mascarado no histórico | NGW-34-Estados ("Salão no ar"), NGW-34-Dados (quadro ao lado) |
| FR-058 | "Aparecer na busca" | NGW-33-No-ar, NGW-34-Estados |
| FR-059 | acesso de profissional sempre a partir de um cadastro | NGW-35-Convidar |
| FR-060 | um cadastro, uma conta | NGW-35-Confirmar (quem aceitou ao lado do cadastro) |
| FR-061 | tirar mantém o cadastro; devolver religa | NGW-35-Estados (acesso retirado), NGW-35-Bloco-profissional |
| FR-062 | as quatro situações de acesso | NGW-35-Equipe, NGW-35-Bloco-profissional |

## Perguntas para o dono

Perguntas que apareceram ao desenhar. Responder "como recomendado" aprova todas.

1. **Onde ficam as seções novas no computador.** Primeiros passos, Resumo, Dados do salão e
   Acesso da equipe ficaram na lista do lado esquerdo do Salão, num grupo "Seu salão" no
   alto; o topo continua com Agenda, Clientes, Avaliações, Para decidir e Salão. Exemplo: a
   Marina toca em "Salão" e vê "Primeiros passos" em primeiro. A outra opção é pôr Resumo e
   Primeiros passos no topo. **Recomendo a lateral**: o topo já está cheio e é o mesmo para
   os três papéis.
2. **No celular, as seções novas ficam dentro de "Salão".** A faixa de cinco abas da 008 já
   esconde "Salão" à direita; a 010 não acrescenta aba. Exemplo: no celular, a Marina rola a
   faixa até "Salão" e encontra a lista. **Recomendo assim agora** e, com as três specs no ar,
   decidir se o celular ganha uma barra embaixo com ícones.
3. **Limite de profissionais durante o teste.** A spec diz que o resumo mostra "o limite de
   profissionais ativas", mas não diz qual é o limite no teste grátis. Desenhei só "4
   profissionais ativas", sem limite. Exemplo: um salão com 7 profissionais no teste vê "7".
   **Recomendo**: no teste, sem limite (como o Jardim), e o limite aparece quando a Horélia
   ativar o plano.
4. **Base da taxa de cancelamento em cima da hora.** A spec pede a taxa, mas não diz sobre
   o quê. Desenhei "5%: 2 de 40 agendados". **Recomendo sobre os agendados do mês**, que é o
   número que a dona já vê ao lado.
5. **O endereço na web do salão sem o domínio.** Como o domínio da Horélia ainda não existe,
   o campo se chama "Final do link do salão" e mostra só `studio-bela-flor`. **Recomendo
   assim** até o domínio; depois, o campo mostra o endereço inteiro.
6. **"Agora não" no convite de dona.** A spec não diz o que acontece. Desenhei: a Marina
   fecha e o convite continua valendo até vencer, na escolha do salão ("Convite para você").
   **Recomendo assim**; a outra opção seria recusar de vez, e a Horélia teria de convidar de
   novo.
7. **A faixa "Faltam 5 dias do teste" pode ser fechada?** A spec pede um aviso discreto.
   Desenhei uma faixa fina com "Ver o resumo", sempre visível nos últimos 7 dias. **Recomendo
   poder fechar por um dia** (volta no dia seguinte), para não pesar na agenda.
8. **O que a profissional vê na lista do lado.** Desenhei para a Carla só "Meu perfil" e
   "Minhas folgas", sem o grupo "Seu salão". Exemplo: a Carla toca em "Salão" e vê só as duas.
   **Recomendo assim**; o resto é da dona e da gerência.
9. **Uma frase só para "sessão terminou".** Quando passam as 8 horas do computador do salão
   ou alguém usa "Sair de todos os lugares", a tela diz "A sua sessão terminou" e explica os
   dois motivos juntos. **Recomendo assim**: o painel nem sempre sabe qual dos dois foi.
