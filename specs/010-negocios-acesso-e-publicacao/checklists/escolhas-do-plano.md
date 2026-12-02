# Escolhas do dono: plano da spec 010

Só duas. O resto são decisões técnicas, com o porquê em [research.md](../research.md). O plano
está escrito com a recomendação de cada uma; basta dizer "como recomendado" ou trocar a letra.
Os exemplos usam o Studio Bela Flor, a Marta (dona) e a Júlia (gerência e recepção).

---

## P1. O ponto no mapa enquanto as chaves do Google Maps não existem

Para o salão ir para a análise, o banco exige o ponto no mapa (é por ele que a busca mede a
distância). Na tela "Dados do salão", a Marta arrastaria o ponto até a porta do salão. Só que o
mapa no navegador precisa das chaves do Google Maps, que ainda esperam você (ORQUESTRADOR,
seção 4, item 8).

**O que o salão vê, com a A:** a Marta digita o endereço e lê "A Horélia confere o ponto no mapa
para você". Na análise, você põe o ponto pela ferramenta (`salon set-location`) e aprova. Quando
as chaves entrarem, o mapa aparece na mesma tela, sem mudar mais nada.

- **A.** Publicar a tela sem o mapa; até as chaves, a Horélia põe o ponto na análise.
- **B.** Segurar a tela de dados do salão até as chaves; até lá, os dados entram pela planilha.
- **C.** Pedir à Marta a latitude e a longitude num campo de texto.

**Recomendo A:** o resto da lista anda sem esperar o Google, e o ponto é conferido por você de
qualquer jeito na análise.

---

## P2. O "computador do salão" vale para uma aba ou para o navegador inteiro

Com a caixa "Este é o computador do salão" marcada (escolha 4 da spec), a sessão termina ao
fechar o navegador e em 8 horas. O jeito simples e seguro de "terminar ao fechar" guarda a
sessão só naquela aba.

**O que o salão vê, com a A:** a Júlia entra no computador da recepção com a caixa marcada. Se
ela abrir o Negócios numa segunda aba, a segunda aba pede para entrar de novo. Fechar a aba já
encerra a sessão.

- **A.** A sessão do computador do salão vale só para a aba em que ela entrou.
- **B.** Vale para todas as abas até fechar o navegador (mais código para passar a sessão de uma
  aba para outra, e alguns navegadores reabrem as abas ao abrir de novo, o que mantém a sessão).

**Recomendo A:** no computador comum, entrar de novo numa segunda aba é raro e mais seguro; no
celular de cada uma (sem a caixa), as abas continuam juntas como hoje.
