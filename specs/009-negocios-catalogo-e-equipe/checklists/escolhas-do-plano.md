# Escolhas do plano: spec 009 (serviços, equipe e horários pelo salão)

**Para quem**: o dono do produto. **Criado**: 02/12/2026.

A passagem do `/speckit-clarify` achou um ponto de produto que nenhum documento aprovado
decide. As outras dúvidas eram técnicas e estão decididas no
[`research.md`](../research.md). Responder "como recomendado" aprova a recomendação.

---

## P1. Onde a dona decide, depois, os horários atingidos por uma mudança

**O que a pessoa vê.** A Paula saiu do Espaço Dália com 9 horários marcados nas próximas três
semanas. A dona desativa a Paula, lê a lista na confirmação, cancela 2 na hora e fecha a
tela para ligar para as outras clientes. Dois dias depois, ela quer ver quais dos 7 ainda
faltam resolver.

A spec 005 (Q5) diz que "o salão vê a lista para decidir", e a 009 mostra a lista antes e logo
depois de confirmar, mas nenhuma das duas diz onde a lista fica depois. Hoje cada horário só
aparece marcado na agenda ("profissional desativada"), dia por dia.

| Opção | Como fica |
|---|---|
| A. Só na agenda | depois de fechar a folha, a dona procura na agenda, dia a dia, os horários com a marca. Nada novo para desenhar |
| **B. Lista "Para decidir"** | um item no menu do salão com o número ("Para decidir · 7") abre a lista de todos os horários futuros com marca ("profissional desativada", "fora da jornada", "serviço indisponível", "não faz mais este serviço"), com "Cancelar com aviso" e "Manter" em cada um; "Manter" tira o horário da lista e a marca continua na agenda. Uma tela a mais (NGW-17) e uma leitura no banco, com uma marca de "mantido" por horário |

**Recomendação: B.** Sem a lista, uma desativação com muitos horários vira caça na agenda e
algum fica esquecido até a cliente chegar; o custo é uma tela simples e cerca de 1 dia.
