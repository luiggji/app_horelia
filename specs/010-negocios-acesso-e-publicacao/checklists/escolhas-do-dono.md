# Escolhas do dono: spec 010 (Negócios: primeiros passos, acesso da equipe e publicação)

Para cada escolha, um exemplo com gente de verdade. Uso sempre o mesmo salão: o **Studio Bela
Flor**, em Santo Antônio da Platina, com a **Marta** (dona), a **Júlia** (fica na recepção e
organiza a agenda de todas), a **Carla** (manicure, vai usar o Negócios) e a **Rosa**
(cabeleireira, não quer usar o Negócios). A spec já está escrita com a minha recomendação em
cada uma; basta dizer "como recomendado" ou trocar a letra de alguma. São 8.

**Respondido pelo dono em 02/12/2026: as oito escolhas na opção A** ("008, 009 e 010 como
recomendado"). A spec já está escrita com essas respostas.

---

## Escolha 1. Como um salão do beta nasce no Negócios

Hoje os primeiros salões entram pela planilha: a Marta manda os dados, você importa e liga
tudo em nome dela. Com o Negócios no ar, alguém precisa abrir o salão.

**O que o salão vê:** a Marta recebe um e-mail "A Horélia convidou você para o Horélia
Negócios · Studio Bela Flor", toca em "Abrir", entra com o código e já encontra o Studio Bela
Flor em rascunho, com a lista do que falta.

- **A.** Você cria o rascunho (só com nome e e-mail da Marta, ou já preenchido pela planilha) e
  o sistema manda o convite de dona. A Marta completa e envia para análise sozinha.
- **B.** Você manda um convite "abra o seu salão" para o e-mail da Marta, e ela mesma cria o
  salão do zero no Negócios.
- **C.** Qualquer pessoa entra no Negócios e cria um salão; a análise da Horélia filtra.

**Recomendo A:** o beta continua fechado, a planilha segue útil para adiantar o cadastro de quem
pede ajuda, e a Marta já cai num salão com nome, sem tela de criar a mais.

---

## Escolha 2. Recepção é um papel separado da gerência?

A spec 001 juntou "gerência e recepção" num papel só. A pergunta é se a Júlia, que só fica na
recepção, deveria ver menos que uma gerente.

**O que o salão vê:** a Marta convida a Júlia e escolhe o papel. Com um papel só, a lista mostra
"Gerência e recepção: vê e organiza a agenda de todas e as fichas das clientes" e
"Profissional: vê a própria agenda". Com dois, aparece também "Recepção".

- **A.** Manter um papel só, "gerência e recepção". A dona continua sendo a única que vê o
  resumo, a equipe, os convites e o cadastro do salão.
- **B.** Separar: a recepção vê a agenda de todas e as fichas, mas não lança ausências nem
  corrige "concluído" para "faltou"; a gerência faz isso.
- **C.** Deixar a dona ligar e desligar cada permissão por pessoa.

**Recomendo A:** no MVP a diferença entre as duas seria só lançar ausências e corrigir a falta;
um papel a mais é mais uma linha em cada regra e em cada teste, e as permissões são fixas no
beta (PER-08).

**O que muda nas fichas das clientes (spec 008):** a 008 decidiu, com o papel único, que a dona e
a gerência veem todas as fichas e a profissional só as das clientes dela. Com a A, nada muda.
Com a B, a recepção entra do lado da gerência nas fichas (vê e edita todas, porque é quem
recebe a cliente no balcão), e a matriz da 008 ganha uma coluna "recepção" igual à da gerência.
Com a C, cada salão decide, e a 008 teria de tratar a ficha como permissão ligável por pessoa.

---

## Escolha 3. Quem precisa do segundo passo na entrada

O `CLAUDE.md` exige o segundo fator para a dona e para o admin. Ele é um código de 6 números de
um app autenticador no celular, que muda a cada 30 segundos, pedido depois do código do e-mail.

**O que o salão vê:** na primeira entrada, a Marta lê "Você vê os dados de todas as suas
clientes. Um segundo passo na entrada protege esses dados.", lê um QR com o app autenticador do
celular e guarda 10 códigos de recuperação. Daí em diante, em cada navegador novo (e a cada 30
dias no mesmo), digita o código do app. Errou 5 vezes seguidas, espera 15 minutos.

- **A.** Obrigatório para a dona e para a gerência e recepção; opcional para a profissional.
- **B.** Obrigatório só para a dona (e o admin); opcional para o resto.
- **C.** Obrigatório para toda a equipe.

**Recomendo A:** a Júlia vê as mesmas clientes e telefones que a Marta, muitas vezes no
computador da recepção; a Carla vê só as clientes dela, e obrigar a profissional afasta quem
menos usa o Negócios. Os números (10 códigos, 30 dias, 5 tentativas, 15 minutos) vão junto.

---

## Escolha 4. O computador da recepção, que várias pessoas usam

**O que o salão vê:** na entrada, a Júlia vê a caixa "Este é o computador do salão". Marcada, a
sessão termina quando ela fecha o navegador ou depois de 8 horas, e o topo mostra "Trocar de
pessoa". No celular dela, ela não marca, e a sessão fica aberta como no app da cliente. Em
qualquer aparelho existe "Sair de todos os lugares".

- **A.** A caixa "computador do salão" na entrada, com fim ao fechar o navegador e em 8 horas
  (um dia de trabalho).
- **B.** Toda sessão do Negócios termina depois de 30 minutos sem uso, em qualquer aparelho.
- **C.** Nada a mais: cada uma sai quando quiser.

**Recomendo A:** a recepção deixa a agenda aberta o dia todo, e 30 minutos sem uso derrubaria a
Júlia no meio do expediente; a caixa protege o computador comum sem atrapalhar o celular de
cada uma.

---

## Escolha 5. O teste de 30 dias: quando começa e o que acontece no fim

No beta não há cobrança: você ativa o plano à mão. Hoje o banco não guarda quando o teste
começa.

**O que o salão vê:** no resumo, a Marta lê "Teste grátis: faltam 20 dias (até 31/12)". Com 7
dias ou menos, aparece um aviso discreto, e você recebe um e-mail. No fim, sem plano ativado,
ela lê "O seu teste acabou. A Horélia vai falar com você para ativar o plano.", e o salão segue
funcionando.

- **A.** Começa no dia em que você aprova o salão; no fim, nada trava, só o aviso para a Marta e
  para você.
- **B.** Começa no primeiro acesso da Marta ao Negócios; no fim, nada trava.
- **C.** Começa na aprovação; no fim sem plano, o Negócios fica só para leitura (a agenda
  continua valendo para as clientes) até você ativar.

**Recomendo A:** o salão só ganha cliente pelo app depois de aprovado, então o teste conta os 30
dias em que ele está de fato no ar; travar no beta, sem a cobrança pronta, só daria trabalho a
você.

---

## Escolha 6. Por quanto tempo guardar o e-mail de quem foi convidada e não entrou

**O que o salão vê:** a Marta convidou "carla@…", mas a Carla nunca aceitou. Na equipe, o
convite aparece como "vencido". Depois de um tempo, o histórico passa a mostrar só "c***@gmail.com".

- **A.** O e-mail some 30 dias depois de o convite vencer, ser cancelado ou recusado; o histórico
  guarda só a forma escondida.
- **B.** O e-mail fica enquanto o salão existir.
- **C.** O e-mail some no mesmo dia em que o convite vence ou é cancelado.

**Recomendo A:** é dado de alguém que não tem conta nem aceitou nada (LGPD: só o necessário);
30 dias dão tempo para a Marta mandar de novo para o mesmo endereço sem redigitar.

---

## Escolha 7. Avisos no navegador: quem recebe o quê

**O que o salão vê:** uma cliente marca uma escova com a Carla pelo app. Aparece no navegador
"Novo horário · terça 10/12, 14:30 · Escova", sem o nome da cliente. Tocar abre o detalhe no
Negócios.

- **A.** A Carla recebe os dos horários dela; a Marta e a Júlia recebem os do salão todo. Só
  novo agendamento e cancelamento feitos pela cliente.
- **B.** Só a dona recebe, de todo o salão.
- **C.** Cada pessoa escolhe: só os meus ou os do salão todo (a profissional, só os dela).

**Recomendo A:** cada uma recebe o que pode ver na agenda, sem tela de configuração a mais; a
escolha C pode vir depois se alguém da recepção achar que é aviso demais.

---

## Escolha 8. Versão nova publicada com a página aberta

Uma correção no Negócios chega aos salões em minutos (ADR-0013). Mas a recepção deixa a página
aberta o dia todo e continuaria na versão antiga.

**O que o salão vê:** no meio da tarde, aparece no alto "Nova versão do Horélia Negócios ·
Atualizar". Se a Júlia estiver digitando o motivo de um cancelamento, nada recarrega até ela
terminar.

- **A.** O aviso com "Atualizar", nunca recarregando sozinho com algo em andamento; quando a
  versão antiga não funciona mais com o servidor, o painel atualiza antes da próxima ação,
  explicando, sem perder o que foi digitado.
- **B.** Recarregar sozinho quando a página fica 10 minutos sem uso, sem aviso.
- **C.** Só na próxima vez que ela abrir o Negócios.

**Recomendo A:** a Júlia decide a hora, nada do que ela digitou se perde, e a correção urgente
ainda chega a todos no mesmo dia.
