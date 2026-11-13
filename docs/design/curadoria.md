# Curadoria das telas: o melhor do Stitch e do Claude Design

Primeira rodada de design do app da cliente (13/11/2026). As duas versões estão em `fontes/` (imagem e código). Para cada tela: a **decisão do dono**, a recomendação técnica, o que aproveitar da outra versão e o que ajustar. Direção de estilo em [`direcao-visual.md`](direcao-visual.md); regras de polimento em [`padroes-ux.md`](padroes-ux.md).

## Situação

- O dono revisou 39 das 41 telas na página de curadoria em 13/11/2026.
- Decisões de escopo que saíram da revisão: **sem pagamento no app no MVP** (ADR-0010), sem selo "Verificado", sem estrelas por profissional, **mapa dentro do app**. Contato com o salão: só um link discreto de WhatsApp. Login sem SMS (ADR-0011).
- Segunda rodada (v2): fluxo A refeito no Claude Design, na página "V2 · A · Primeira experiência", e aprovado pelo dono (splash neutra; login por Google, Apple e código por e-mail). Fluxo B completo na página "V2 · B · Início e descoberta": Início (topo, rolando e convidada), Descobrir (lista e mapa), filtros, busca com sugestões e os quatro estados da busca. Fluxo C completo na página "V2 · C · Estabelecimento": perfil do lugar (serviços, com e sem seleção), detalhe do serviço, equipe, perfil da profissional, avaliações (com e sem) e sobre. Fluxo D completo na página "V2 · D · Agendar" (sem pagamento). A identidade do salão está na folha "DS-02 Identidade do salão". Código em `fontes/claude-design-v2/`. Próximos: E e F.

## Resumo das escolhas do dono

| Base escolhida | Telas |
|---|---|
| Stitch | 25 |
| Mistura | 13 |
| Claude Design | 1 |
| Nenhuma (refazer) | 1 |

## Ajustes que valem para todas as telas do Stitch

1. Tirar a barra de topo quebrada das telas internas do Stitch (texto "horelia-logo.png", título e ícone de perfil). Telas internas usam a barra do DS-00: voltar + título, ou voltar + "Passo X de 3". Só o Início tem o cabeçalho de marca do mockup.
2. Nunca mostrar o código da tela na interface ("Cli 30 Profissional").
3. Texto mínimo de 12 px. O Stitch usa 10 e 11 px em vários lugares, e tamanhos fora da escala (13 e 15 px).
4. Voltar às cores da marca: fundo #F8F5F2, texto #45243A, ação #B63B64. O Stitch gerou tons próprios (#FCF9F6, #1C1C1A, #96214C).
5. Não desenhar teclado do sistema nem teclado numérico.
6. Datas de exemplo em 2026 (o Stitch usou 2024).
7. Sem emoji na interface.
8. Barra inferior sempre com Início, Agendamentos, Descobrir, Favoritos e Perfil.
9. Um botão principal por tela, em pílula de 52 px.
10. As fotos do Stitch são ilustrativas. No app, as fotos vêm dos salões; o estilo (luz quente, mulheres reais e diversas) vira regra de curadoria.

## O que o Stitch inventou e não entra no MVP

| Item | Onde | Decisão |
|---|---|---|
| Clube Horélia Privilège, pontos e resgate | CLI-60 | Fora do MVP (fidelidade é P2). Tirar. |
| Selo "Cliente VIP" no perfil da cliente | CLI-60, CLI-61 | Etiqueta interna do salão. Nunca mostrar para a cliente. |
| "Crédito no Horélia +5% bônus" no cancelamento | CLI-42 | Não existe. O crédito é para usar no próprio salão, sem bônus. |
| "Falar no chat" | CLI-22 | Chat no app é P2. No MVP, link discreto de WhatsApp do salão (aba Sobre e detalhe do agendamento). |
| "Exibir elogio no perfil do salão" | CLI-44 | Toda avaliação é pública. Tirar a chave. |
| "Profissionais combinadas · Compatível" e "Horário duplo" | CLI-31 | Rótulos confusos. Trocar por um texto simples quando houver duas profissionais. |

## Design system

### DS-00 Fundamentos

- **Recomendação:** base Claude Design. O do Claude Design está completo e coerente: paleta, tipografia, botões em todos os estados, campos, chips, cartões, barras, folhas e estados de tela.
- **Aproveitar:** Do Stitch: título de tela em Playfair, cartão de lugar com foto grande, selos como "Recomendado" e "Mais procurado", fundo com degradê rosado suave só em splash e cabeçalhos.
- **Ajustar:** Incluir os novos elementos do Stitch como componentes oficiais
- **Ajustar:** Manter fundo #F8F5F2 e texto #45243A (o Stitch trocou por #FCF9F6 e #1C1C1A)
- Referências: [Stitch](fontes/stitch/telas/DS-00-Fundamentos__9c4d1e.jpg) · [Claude Design](fontes/claude-design/telas/Main.jpg)

## A · Entrada e conta

### CLI-01 Splash

- **Decisão do dono:** base nenhuma. Não gostou de nenhuma das versões: fundo e logo não encaixam. Quer uma splash mais profissional e um carregamento padrão.
- **Recomendação:** base Stitch. O "CLI-01 Splash" do Stitch (degradê rosado liso, logo e "Beleza no seu tempo") é mais elegante e continua simples, como uma splash deve ser.
- **Aproveitar:** As variações "Refinado Liso", "Redesign" e "PRO" são telas de boas-vindas, não de splash: as boas ideias delas vão para a CLI-02.
- **Ajustar:** Splash sem botões nem texto além do logo e da frase
- **Ajustar:** Animação: a flor abre e o ponteiro gira (até 1,5 s)
- **V2:** feita na v2; o dono escolheu a versão neutra (A).
- Referências: [Stitch](fontes/stitch/telas/CLI-01-Splash__f9d230.jpg) · [Claude Design](fontes/claude-design/telas/CLI-01-Splash.jpg)

### CLI-02 Boas-vindas

- **Decisão do dono:** base Mistura. Limpa como a do Claude Design, sem selos sobre a foto, mas com foto real. Fundo neutro com um tom suave. Rever o indicador "1 de 3".
- **Recomendação:** base Stitch. O Stitch tem foto real, título em Playfair e selos de confiança. Está mais perto do mockup aprovado.
- **Aproveitar:** Da variação PRO do Stitch: a frase "Seu tempo também é beleza". Do Claude Design: a ordem dos botões e o link "Continuar como convidada".
- **Ajustar:** Selos "100% verificados" só se a aprovação de salões estiver ativa (está: MER-05)
- **Ajustar:** Indicador de 3 páginas com conteúdo real nas páginas 2 e 3
- **V2:** feita na v2.
- Referências: [Stitch](fontes/stitch/telas/CLI-02-Boas-vindas__0d5b73.jpg) · [Claude Design](fontes/claude-design/telas/CLI-02-Boas-vindas.jpg)

### CLI-03 Entrar

- **Decisão do dono:** base Stitch. Precisa de refino. Corrigir o topo quebrado (vale para quase todas as telas do Stitch). Avaliar o código por SMS e se vale ter login com Apple. Telas no tamanho real do celular, sem esticar.
- **Recomendação:** base Stitch. O Stitch é mais acolhedor: título em Playfair, bandeira e +55, selo "Último acesso" e a linha de ambiente seguro.
- **Aproveitar:** Do Claude Design: a variação para quando a convidada toca em Agendar ("Entre para agendar seu horário").
- **Ajustar:** Tirar a barra de topo quebrada (texto "horelia-logo.png" e ícone de perfil)
- **Ajustar:** Usar o símbolo da marca no lugar do círculo vazio
- **Ajustar:** Botões do Google e da Apple no padrão oficial de cada um
- **V2:** feita na v2: Google, Apple (só no iPhone) e código por e-mail, sem SMS (ADR-0011).
- Referências: [Stitch](fontes/stitch/telas/CLI-03-Entrar__3c7c40.jpg) · [Claude Design](fontes/claude-design/telas/CLI-03-Entrar.jpg)

### CLI-04 Código de verificação

- **Decisão do dono:** base Mistura. Nenhuma das duas agradou. Quer limpa, mas com propriedade.
- **Recomendação:** base Claude Design. O Claude Design é mais limpo e já tem o estado de erro como tela separada.
- **Aproveitar:** Do Stitch: o ícone no topo, o link "Trocar número" com ícone e o contador em formato de selo.
- **Ajustar:** Não desenhar teclado numérico: o celular mostra o teclado do sistema
- **Ajustar:** Conferir o código sozinho no sexto dígito (o código chega por e-mail)
- **V2:** feita na v2: código por e-mail, com a tela de erro.
- Referências: [Stitch](fontes/stitch/telas/CLI-04-C-digo-de-verifica-o__a63477.jpg) · [Claude Design](fontes/claude-design/telas/CLI-04-Codigo.jpg)

### CLI-05 Completar cadastro

- **Decisão do dono:** base Stitch. Rever o que o cadastro pede. Para a cliente, algo prático. Para o negócio, o que passa confiança (CNPJ, documento).
- **Recomendação:** base Stitch. O Stitch explica cada campo ("Para notas fiscais", "Presente no seu aniversário") e tem um cartão de privacidade que passa confiança.
- **Aproveitar:** Do Claude Design: a caixa de marketing separada e desmarcada, e o rodapé fixo com o botão.
- **Ajustar:** Tirar a barra de topo quebrada
- **Ajustar:** Trocar "convites VIP e ofertas exclusivas de spas parceiros" por "Quero receber novidades e ofertas"
- **Ajustar:** Nenhum texto abaixo de 12 px
- **V2:** feita na v2 (nome e celular com WhatsApp, sem conferência por código).
- Referências: [Stitch](fontes/stitch/telas/CLI-05-Completar-cadastro__5455da.jpg) · [Claude Design](fontes/claude-design/telas/CLI-05-Completar-cadastro.jpg)

### CLI-06 Permissões

- **Decisão do dono:** base Mistura. Uma permissão por tela, como no Claude Design, com conteúdo mais elaborado e ícone melhor.
- **Recomendação:** base Claude Design. Pedir uma permissão por vez, logo antes do pedido do sistema, aumenta a aceitação. O Claude Design faz assim; o Stitch junta as duas numa tela.
- **Aproveitar:** Do Stitch: o ícone em cartão, a prévia da localização ("12 salões a menos de 1,5 km") e a lista de benefícios das notificações.
- **Ajustar:** Corrigir "Lembrete pontual 2h antes" para o lembrete escolhido pela cliente (CLI-46)
- **V2:** feita na v2.
- Referências: [Stitch](fontes/stitch/telas/CLI-06-Permiss-es__949a94.jpg) · [Claude Design](fontes/claude-design/telas/CLI-06-Permissoes-passo-1.jpg)

## B · Início e descoberta

### CLI-10 Início

- **Decisão do dono:** base Stitch. Mais próxima do mockup, bem lúdica. Barra inferior sempre fixa.
- **Recomendação:** base Stitch. O Stitch está mais perto do mockup: seletor de cidade, "Olá, Marina" em Playfair, próximo horário, lembrete de manutenção, "Agendar de novo" com Repetir e cartões com foto.
- **Aproveitar:** Do mockup: o banner editorial "Seu tempo também é beleza". Do Claude Design: a hierarquia mais enxuta do topo.
- **Ajustar:** Cabeçalho como no mockup: símbolo + Horélia, sino e foto de perfil (hoje aparece o texto "horelia-logo.png")
- **Ajustar:** Lista de nichos com rótulo de 12 px
- **V2:** feita na v2 (topo e rolando; nome colado no símbolo).
- Referências: [Stitch](fontes/stitch/telas/CLI-10-In-cio__892158.jpg) · [Claude Design](fontes/claude-design/telas/CLI-10-Inicio.jpg)

### CLI-11 Início para convidada

- **Decisão do dono:** base Stitch. Ícones de serviço mais reais, que chamem atenção. App lúdico e intuitivo. Corrigir o topo.
- **Recomendação:** base Stitch. O Stitch mostra lugares com foto e um cartão de entrada que convida, sem bloquear.
- **Aproveitar:** Do Claude Design: a saudação "Bem-vinda" sem nome.
- **Ajustar:** Tirar a barra de topo quebrada
- **V2:** feita na v2 (cartão de entrar que não trava a tela).
- Referências: [Stitch](fontes/stitch/telas/CLI-11-In-cio-para-convidada__d6803b.jpg) · [Claude Design](fontes/claude-design/telas/CLI-11-Inicio-convidada.jpg)

### CLI-12 Descobrir

- **Decisão do dono:** base Mistura. Mais equilibrada e limpa: o cartão deve dar vontade de entrar no perfil, sem mostrar tudo. Busca e filtro refinados. Menos rosa sobre rosa.
- **Recomendação:** base Stitch. O cartão do Stitch (foto, serviço buscado com preço e próximos horários) responde "onde, quanto e quando" de uma vez.
- **Aproveitar:** Do Claude Design: a linha de chips (Hoje, Perto de mim, Nota 4,5+) com o botão de filtros no fim.
- **Ajustar:** Tirar a barra de topo quebrada
- **Ajustar:** Cartão um pouco mais baixo para caberem dois por tela
- **V2:** feita na v2 (lista e mapa, com o mesmo topo).
- Referências: [Stitch](fontes/stitch/telas/CLI-12-Descobrir__4133f3.jpg) · [Claude Design](fontes/claude-design/telas/CLI-12-Descobrir.jpg)

### CLI-13 Filtros

- **Decisão do dono:** base Claude Design. Cuidado com filtro por estrelas. O design guia, mas as funções finais são decididas aos poucos.
- **Recomendação:** base Claude Design. Filtro é folha inferior, como pede a spec. O Claude Design acertou o formato e a ordem.
- **Aproveitar:** Do Stitch: ícones nos títulos das seções, a média de preço no controle de faixa e os cartões de comodidades com descrição.
- **V2:** feita na v2 (folha inferior, sem filtro por estrelas).
- Referências: [Stitch](fontes/stitch/telas/CLI-13-Filtros__d0c35f.jpg) · [Claude Design](fontes/claude-design/telas/CLI-13-Filtros.jpg)

### CLI-14 Busca com sugestões

- **Decisão do dono:** base Stitch. Padronizar o campo de busca, mais delicado.
- **Recomendação:** base Stitch. O Stitch sugere enquanto ela digita e mostra quantos lugares há em cada nicho.
- **Aproveitar:** Do Claude Design: a lista de nichos mais simples.
- **Ajustar:** Não desenhar o teclado
- **Ajustar:** Tirar a barra de topo quebrada
- **V2:** feita na v2 (serviços, lugares e buscas recentes).
- Referências: [Stitch](fontes/stitch/telas/CLI-14-Busca-com-sugest-es__62d90c.jpg) · [Claude Design](fontes/claude-design/telas/CLI-14-Busca-sugestoes.jpg)

### CLI-15 Estados da busca

- **Decisão do dono:** base Stitch. Gostou da ilustração animada do Stitch. Padronizar a cor dos chips entre as telas. O vazio do Claude Design é limpo, mas precisa explicar o motivo.
- **Recomendação:** base Claude Design. O Claude Design tem os quatro estados como telas separadas e iguais entre si. O Stitch misturou os estados numa tela de apresentação.
- **Aproveitar:** Do Stitch: a ilustração do estado vazio (círculo com brilho) e as "buscas sugeridas na região".
- **V2:** feita na v2 (quatro telas: carregando, sem resultado, sem internet e erro).
- Referências: [Stitch](fontes/stitch/telas/CLI-15-Estados-da-busca__3de50b.jpg) · [Claude Design](fontes/claude-design/telas/CLI-15a-Busca-carregando.jpg)

## C · Estabelecimento

### CLI-20 Perfil do lugar · Serviços

- **Decisão do dono:** base Stitch. Sem botão de WhatsApp (o app existe para automatizar isso). Sem selo "Verificado". Tela muito importante: refinar bem.
- **Recomendação:** base Stitch. Foto grande, selo de verificado, "Aberto até 19:00" e serviços com foto: é aqui que a cliente decide.
- **Aproveitar:** Do Claude Design: serviços agrupados por categoria, "a partir de" e a barra fixa com total.
- **Ajustar:** Uma só barra de topo (hoje há duas sobrepostas)
- **Ajustar:** Espaço para a cor de destaque do salão (personalização B)
- **V2:** feita na v2 (capa inteira com logo, nome e frase do salão; a cor do salão só em detalhes; abas e barra com total).
- Referências: [Stitch](fontes/stitch/telas/CLI-20-Perfil-do-lugar__60f962.jpg) · [Claude Design](fontes/claude-design/telas/CLI-20-Lugar-Servicos.jpg)

### CLI-21 Detalhe do serviço

- **Decisão do dono:** base Stitch. O estabelecimento configura fotos e serviços: arquitetar isso no app Negócios. No MVP, salões-piloto.
- **Recomendação:** base Stitch. O Stitch valoriza o serviço: foto grande, "Mais pedido do mês", nota e título em Playfair.
- **Aproveitar:** Do Claude Design: a lista de comprimentos mais limpa, com preço e duração alinhados.
- **V2:** feita na v2 (variações e adicionais, sem sinal).
- Referências: [Stitch](fontes/stitch/telas/CLI-21-Detalhe-do-servi-o__29681f.jpg) · [Claude Design](fontes/claude-design/telas/CLI-21-Detalhe-servico.jpg)

### CLI-22 Equipe

- **Decisão do dono:** base Stitch. Sem estrelas por profissional (ou avaliar).
- **Recomendação:** base Stitch. Cada profissional com foto, especialidade, próximo horário e os botões Ver perfil e Agendar.
- **Aproveitar:** Do Claude Design: a lista compacta quando houver muitas profissionais.
- **Ajustar:** Trocar "Falar no chat" por WhatsApp do salão (chat no app está fora do MVP)
- **V2:** feita na v2 (prévia do portfólio em cada cartão, sem estrelas por profissional).
- Referências: [Stitch](fontes/stitch/telas/CLI-22-Aba-Equipe__39e75f.jpg) · [Claude Design](fontes/claude-design/telas/CLI-22-Lugar-Equipe.jpg)

### CLI-23 Perfil da profissional

- **Decisão do dono:** base Stitch. Avaliar se a tela é necessária. Sem o selo "Disponível hoje". Rever comentários.
- **Recomendação:** base Stitch. Foto, "Disponível hoje", especialidades, portfólio e avaliações: passa confiança.
- **Ajustar:** Tirar a barra de topo quebrada
- **V2:** feita na v2 (portfólio com o serviço em cada foto e "Agendar este serviço").
- Referências: [Stitch](fontes/stitch/telas/CLI-23-Perfil-da-profissional__1ea029.jpg) · [Claude Design](fontes/claude-design/telas/CLI-23-Perfil-profissional.jpg)

### CLI-24 Avaliações

- **Decisão do dono:** base Stitch.
- **Recomendação:** base Stitch. Filtros (Todas, Com fotos, por nicho), fotos e a resposta do salão destacada.
- **Ajustar:** O cartão "Já visitou? Avaliar" só aparece para quem concluiu atendimento ali
- **V2:** feita na v2 (fotos de clientes, resposta do salão e estado sem avaliações).
- Referências: [Stitch](fontes/stitch/telas/CLI-24-Aba-Avalia-es__ccc6dd.jpg) · [Claude Design](fontes/claude-design/telas/CLI-24-Lugar-Avaliacoes.jpg)

### CLI-25 Sobre

- **Decisão do dono:** base Stitch.
- **Recomendação:** base Stitch. Seções em cartões, com fotos do espaço e comodidades em grade.
- **Aproveitar:** Do Claude Design: as políticas em lista curta e o mapa pequeno com "Como chegar".
- **V2:** feita na v2 (link discreto de WhatsApp e pagamento no salão).
- Referências: [Stitch](fontes/stitch/telas/CLI-25-Aba-Sobre__5e9c45.jpg) · [Claude Design](fontes/claude-design/telas/CLI-25-Lugar-Sobre.jpg)

## D · Agendar

### CLI-30 Profissional

- **Decisão do dono:** base Stitch.
- **Recomendação:** base Stitch. Uma seção por serviço, "Sem preferência" primeiro, foto e próximo horário de cada profissional.
- **Aproveitar:** Do Claude Design: o topo do fluxo com "Passo 1 de 3" e a barra de progresso.
- **Ajustar:** Tirar o código da tela do título ("Cli 30 Profissional") e o ícone de perfil
- **V2:** feita na v2 (um serviço por tela, cartões grandes, "Sem preferência" primeiro).
- Referências: [Stitch](fontes/stitch/telas/CLI-30-Profissional__d80952.jpg) · [Claude Design](fontes/claude-design/telas/CLI-30-Profissional.jpg)

### CLI-31 Data e horário

- **Decisão do dono:** base Mistura. A data e o horário do Claude Design são mais objetivos. Acrescentar detalhes do Stitch.
- **Recomendação:** base Stitch. Dias com "Melhor dia" e "Poucas vagas", períodos com ícone e "Mais procurado".
- **Aproveitar:** Do Claude Design: o rodapé fixo com dia e horário escolhidos.
- **Ajustar:** Ano 2024 → 2026
- **Ajustar:** Explicar ou tirar o rótulo "Horário duplo"
- **Ajustar:** Tirar o código da tela do título
- **V2:** feita na v2 (calendário do mês com bolinha de vagas e horários por período).
- Referências: [Stitch](fontes/stitch/telas/CLI-31-Data-e-hor-rio__36f8b0.jpg) · [Claude Design](fontes/claude-design/telas/CLI-31-Data-horario.jpg)

### CLI-32 Dia sem horários

- **Decisão do dono:** base Mistura.
- **Recomendação:** base Stitch. O Stitch já oferece a vaga mais próxima e a lista de espera na mesma tela: menos toques.
- **Ajustar:** Tirar o código da tela do título
- **V2:** feita na v2 (calendário do mês, motivo, vagas mais próximas e lista de espera).
- Referências: [Stitch](fontes/stitch/telas/CLI-32-Dia-sem-hor-rios__144d3d.jpg) · [Claude Design](fontes/claude-design/telas/CLI-32-Dia-sem-horarios.jpg)

### CLI-33 Revisão

- **Decisão do dono:** base Mistura. Valor ao lado do R$, não embaixo. Pagar antes pode ser um problema: decidir a regra geral de pagamento.
- **Recomendação:** base Stitch. O "roteiro de cuidados" em linha do tempo e o resumo financeiro deixam tudo claro antes de pagar.
- **Aproveitar:** Do Claude Design: a variação sem sinal.
- **Ajustar:** Tirar o emoji de "Quase lá"
- **Ajustar:** Tirar o código da tela do título
- **Escopo:** No MVP só existe a versão sem sinal.
- **V2:** feita na v2 (sem sinal: roteiro, total e "você paga no salão"; cartão com logo e filete do salão).
- Referências: [Stitch](fontes/stitch/telas/CLI-33-Revis-o__3136fd.jpg) · [Claude Design](fontes/claude-design/telas/CLI-33-Revisao.jpg)

### CLI-34 Pagamento por Pix

- **Decisão do dono:** base Stitch.
- **Recomendação:** base Stitch. Tempo de reserva em destaque, valor em Playfair, QR code, copiar código e os 3 passos.
- **Ajustar:** Tirar o código da tela do título e o ícone de perfil
- **Escopo:** Fora do MVP (ADR-0010: sem pagamento no app).
- Referências: [Stitch](fontes/stitch/telas/CLI-34-Pagamento-por-Pix__7db5d9.jpg) · [Claude Design](fontes/claude-design/telas/CLI-34-Pagamento-Pix.jpg)

### CLI-35 Horário marcado

- **Decisão do dono:** base Stitch.
- **Recomendação:** base Stitch. Comemora o momento: confirmação, serviços com foto, sinal pago, "Antes de vir" e o lembrete com Alterar.
- **Aproveitar:** Do Claude Design: a variação "Pedido enviado" (aguardando aprovação), redesenhada no estilo do Stitch.
- **Ajustar:** Tirar o código da tela do título
- **Escopo:** Sem a linha "sinal pago".
- **V2:** feita na v2 (cartão com logo e filete do salão; variação "Pedido enviado").
- Referências: [Stitch](fontes/stitch/telas/CLI-35-Hor-rio-marcado__0499fa.jpg) · [Claude Design](fontes/claude-design/telas/CLI-35-Horario-marcado.jpg)

### CLI-36 Lista de espera

- **Decisão do dono:** base Stitch.
- **Recomendação:** base Stitch. Explica como a lista funciona e por onde ela será avisada.
- **Ajustar:** Tirar o código da tela do título
- **V2:** feita na v2 (três passos, dias e períodos).
- Referências: [Stitch](fontes/stitch/telas/CLI-36-Lista-de-espera__305780.jpg) · [Claude Design](fontes/claude-design/telas/CLI-36-Lista-de-espera.jpg)

### CLI-37 Horário indisponível

- **Decisão do dono:** base Mistura.
- **Recomendação:** base Stitch. Sugere o horário mais próximo e a mesma hora com outra profissional.
- **Ajustar:** A opção "mesma hora com outra profissional" só aparece se ela tiver escolhido "Sem preferência" ou aceitar trocar
- **V2:** feita na v2 (horários mais próximos).
- Referências: [Stitch](fontes/stitch/telas/CLI-37-Hor-rio-indispon-vel__4ec352.jpg) · [Claude Design](fontes/claude-design/telas/CLI-37-Horario-indisponivel.jpg)

## E · Agendamentos

### CLI-40 Agendamentos

- **Decisão do dono:** base Mistura.
- **Recomendação:** base Mistura. Os cartões do Stitch são mais ricos; as abas Próximos e Anteriores do Claude Design são mais claras.
- **Aproveitar:** Abas e estrutura do Claude Design + cartões, selos e "Confirmar presença" do Stitch.
- **Ajustar:** Título da tela continua "Agendamentos" (igual à aba); "Meus rituais" pode virar subtítulo
- **V2:** feita na v2 (abas Próximos e Anteriores, lista de espera, "Confirmar presença", agendar de novo e avaliar).
- Referências: [Stitch](fontes/stitch/telas/CLI-40-Agendamentos__32cee9.jpg) · [Claude Design](fontes/claude-design/telas/CLI-40-Agendamentos.jpg)

### CLI-41 Detalhe do agendamento

- **Decisão do dono:** base Stitch.
- **Recomendação:** base Stitch. Data em Playfair, lugar com foto, procedimentos em linha do tempo, resumo do pagamento e lembrete com Alterar.
- **Escopo:** Sem resumo de sinal; mostra o valor a pagar no salão.
- **V2:** feita na v2 (cartão do horário, como chegar, lembrete, calendário, link de WhatsApp; variação "Presença confirmada").
- Referências: [Stitch](fontes/stitch/telas/CLI-41-Detalhe-do-agendamento__d3151e.jpg) · [Claude Design](fontes/claude-design/telas/CLI-41-Detalhe-agendamento.jpg)

### CLI-42 Cancelar

- **Decisão do dono:** base Mistura. Sem reembolso e sem Pix antecipado: é responsabilidade que não precisamos ter.
- **Recomendação:** base Mistura. O visual do Stitch é melhor, mas ele inventou um "Crédito no Horélia +5% bônus" que não existe.
- **Aproveitar:** Folha do Stitch + opções e variação fora do prazo do Claude Design (crédito para usar no próprio salão).
- **Ajustar:** Tirar o "+5% bônus"
- **Ajustar:** Ação principal é "Manter horário"; cancelar fica como ação secundária
- **Escopo:** No MVP o cancelamento não tem estorno nem crédito: só confirma e libera o horário.
- **V2:** feita na v2 (folha com "Manter meu horário" como ação principal; variação fora do prazo que sugere remarcar; sem estorno).
- Referências: [Stitch](fontes/stitch/telas/CLI-42-Cancelar-agendamento__3e9765.jpg) · [Claude Design](fontes/claude-design/telas/CLI-42-Cancelar.jpg)

### CLI-43 Remarcar

- **Decisão do dono:** base Mistura.
- **Recomendação:** base Stitch. Mostra o horário atual, a remarcação grátis disponível e que o sinal passa para a nova data.
- **Ajustar:** Ano 2024 → 2026
- **V2:** feita na v2 (mesmo calendário do mês, com o horário atual lembrado).
- Referências: [Stitch](fontes/stitch/telas/CLI-43-Remarcar-hor-rio__41e005.jpg) · [Claude Design](fontes/claude-design/telas/CLI-43-Remarcar.jpg)

### CLI-44 Avaliar atendimento

- **Decisão do dono:** base Stitch.
- **Recomendação:** base Stitch. Nota geral e por profissional, chips de pontos altos e fotos do resultado.
- **Ajustar:** Tirar a chave "Exibir elogio no perfil do salão": toda avaliação é pública
- **V2:** feita na v2 (nota do lugar, o que mais gostou, comentário e fotos; sem chave de exibição).
- Referências: [Stitch](fontes/stitch/telas/CLI-44-Avaliar-atendimento__58fbc6.jpg) · [Claude Design](fontes/claude-design/telas/CLI-44-Avaliar-atendimento.jpg)

### CLI-45 Sem agendamentos

- **Decisão do dono:** base Stitch.
- **Recomendação:** base Stitch. Além do estado vazio, sugere os serviços mais procurados da semana.
- **V2:** feita na v2 (explica e leva para o Descobrir).
- Referências: [Stitch](fontes/stitch/telas/CLI-45-Sem-agendamentos__df8bc1.jpg) · [Claude Design](fontes/claude-design/telas/CLI-45-Sem-agendamentos.jpg)

### CLI-46 Lembrete

- **Decisão do dono:** base Stitch.
- **Recomendação:** base Stitch. Cada opção mostra o dia e a hora exatos do aviso, com "Recomendado" na de 24 horas.
- **Aproveitar:** Do Claude Design: o formato de folha inferior sobre o detalhe do agendamento.
- **V2:** feita na v2 (folha com 24 h, 6 h, 2 h e 30 min).
- Referências: [Stitch](fontes/stitch/telas/CLI-46-Lembrete__6a0f9c.jpg) · [Claude Design](fontes/claude-design/telas/CLI-46-Lembrete.jpg)

## F · Favoritos, notificações e perfil

### CLI-50 Favoritos

- **Decisão do dono:** base Stitch.
- **Recomendação:** base Stitch. Cartões com foto, próximo horário e "Ver horários".
- **Aproveitar:** Do Claude Design: o estado vazio.
- **Ajustar:** Barra inferior com "Agendamentos" (no Stitch aparece "Agendas")
- **Ajustar:** Tirar a barra de topo quebrada
- **V2:** feita na v2 (cartão de lugar com o próximo horário; estado vazio).
- Referências: [Stitch](fontes/stitch/telas/CLI-50-Favoritos__e3b812.jpg) · [Claude Design](fontes/claude-design/telas/CLI-50-Favoritos.jpg)

### CLI-51 Notificações

- **Decisão do dono:** base Stitch.
- **Recomendação:** base Stitch. A vaga aberta vem com "Quero esse horário" ali mesmo, sem trocar de tela.
- **Aproveitar:** Do Claude Design: o estado vazio.
- **Ajustar:** Tirar a barra de topo quebrada
- **V2:** feita na v2 (por período, com ação dentro da notificação; estado vazio).
- Referências: [Stitch](fontes/stitch/telas/CLI-51-Notifica-es__024d1e.jpg) · [Claude Design](fontes/claude-design/telas/CLI-51-Notificacoes.jpg)

### CLI-60 Perfil

- **Decisão do dono:** base Stitch.
- **Recomendação:** base Stitch. Foto, números (agendamentos e cuidados) e seções agrupadas.
- **Aproveitar:** Do Claude Design: a variação para convidada.
- **Ajustar:** Tirar o selo "Cliente VIP": etiqueta interna do salão nunca aparece para a cliente
- **Ajustar:** Tirar o cartão "Clube Horélia Privilège" (fidelidade está fora do MVP)
- **V2:** feita na v2 (sem selo VIP e sem clube; variação para convidada).
- Referências: [Stitch](fontes/stitch/telas/CLI-60-Perfil__2189c5.jpg) · [Claude Design](fontes/claude-design/telas/CLI-60-Perfil.jpg)

### CLI-61 Meus dados

- **Decisão do dono:** base Stitch.
- **Recomendação:** base Stitch. Selos de verificado e o cartão de privacidade.
- **Ajustar:** Tirar o selo "Cliente VIP"
- **Ajustar:** Tirar o emoji de presente
- **V2:** feita na v2 (nome e celular editáveis, e-mail travado, formas de entrar).
- Referências: [Stitch](fontes/stitch/telas/CLI-61-Meus-dados__0f0ee3.jpg) · [Claude Design](fontes/claude-design/telas/CLI-61-Meus-dados.jpg)

### CLI-62 Preferências de notificação

- **Decisão do dono:** base Mistura.
- **Recomendação:** base Claude Design. O Claude Design segue a regra combinada: cada tipo de aviso com chave por canal, e lembretes sempre ligados em ao menos um.
- **Aproveitar:** Do Stitch: o título em Playfair e a explicação curta no topo.
- **V2:** feita na v2 (lembretes travados, ofertas desligadas por padrão, canais separados, horário de silêncio).
- Referências: [Stitch](fontes/stitch/telas/CLI-62-Prefer-ncias-de-notifica-o__145494.jpg) · [Claude Design](fontes/claude-design/telas/CLI-62-Preferencias-notificacao.jpg)

### CLI-63 Privacidade

- **Decisão do dono:** base Mistura.
- **Recomendação:** base Mistura. A estrutura do Stitch é melhor (consentimentos, seus dados, zona de exclusão), mas os consentimentos certos são os do Claude Design (marketing por canal).
- **Aproveitar:** Estrutura do Stitch + consentimentos por canal do Claude Design.
- **V2:** feita na v2 (o que a Horélia guarda, permissões, consentimento de ofertas, cópia dos dados e excluir conta).
- Referências: [Stitch](fontes/stitch/telas/CLI-63-Privacidade__7058f6.jpg) · [Claude Design](fontes/claude-design/telas/CLI-63-Privacidade.jpg)

### CLI-64 Excluir conta

- **Decisão do dono:** base Stitch.
- **Recomendação:** base Stitch. Explica o que acontece antes da confirmação, e "Manter minha conta" é a ação principal.
- **V2:** feita na v2 (lista o que acontece antes de confirmar).
- Referências: [Stitch](fontes/stitch/telas/CLI-64-Excluir-conta__2723d1.jpg) · [Claude Design](fontes/claude-design/telas/CLI-64-Excluir-conta.jpg)
