# Design da Horélia: do prompt ao Flutter

Passo a passo para gerar as telas no Stitch e no Claude Design, escolher as melhores e
fazer o app ficar igual a elas.

## 1. Visão geral

```mermaid
flowchart LR
  K["Kit<br/>anexos + prompts"] --> G["Stitch e Claude Design<br/>geram as telas"]
  G --> E["Você escolhe<br/>uma versão por tela"]
  E --> X["Exporta PNG + código<br/>de cada tela escolhida"]
  X --> R["Repositório<br/>docs/design/telas/"]
  X -. opcional .-> F["Figma<br/>organização visual"]
  R --> C["Claude implementa<br/>com tokens e componentes"]
  F -. plano pago .-> C
  C --> V["Comparação lado a lado<br/>app x referência"]
  V --> A["Você aprova a tela"]
```

**Situação em 13/11/2026:** primeira rodada feita nas duas ferramentas. As fontes estão em
[`fontes/`](fontes/) (46 telas do Stitch e 58 do Claude Design, com imagem e código), a
recomendação tela por tela em [`curadoria.md`](curadoria.md) e a direção de estilo em
[`direcao-visual.md`](direcao-visual.md). A escolha final de cada tela é feita na página de
curadoria (https://claude.ai/artifact/ExbWibE7ZBz2ET8YrosYtp).

**Segunda rodada (v2):** as telas finais são redesenhadas no Claude Design, em páginas
"V2" do mesmo canvas, seguindo [`padroes-ux.md`](padroes-ux.md). O fluxo A está feito e
aprovado, B e C estão revisados, e os fluxos D (refeito depois da revisão), E e F estão
feitos, à espera da revisão do dono (código em `fontes/claude-design-v2/`). Todas as
telas do app da cliente já têm versão v2. Cada tela é conferida renderizada em
390 × 844 antes de ir para o canvas. As fotos vêm do projeto do Stitch.

**Design system da v2:** os tokens e os componentes finais estão em
[`design-system.md`](design-system.md) e desenhados na página "V2 · Design system" do
canvas (folhas DS-00 a DS-06). Saíram de uma conferência das 60 telas V2 e são a
especificação do pacote `horelia_ui`.

A fonte da verdade é o **código da tela V2**, guardado no repositório em
`fontes/claude-design-v2/` e visível no canvas. Ele já traz os valores exatos de cor,
fonte, espaço e raio, então dá para implementar no Flutter sem passar pelo Figma. O
Figma tem uma cópia de todas as telas e do design system, como vitrine (seção 5).

---

## 2. Etapa 1: gerar as telas

### O que você precisa ter em mãos

| Item | Onde está | Para quê |
|---|---|---|
| `horelia-guia-visual.png` | `docs/design/kit/` | mostra paleta, fontes, botões, chips e cartões |
| `horelia-logo.png` | `docs/design/kit/` | logo completo, fundo transparente |
| `horelia-simbolo.png` | `docs/design/kit/` | só a flor com o relógio |
| Mockup original | com você | referência do estilo que você já aprovou (opcional) |
| Prompts | `prompts-telas-cliente.md` | os textos para colar |

### No Stitch

1. Crie um projeto novo e escolha **App** (mobile).
2. Anexe as três imagens do kit (e o mockup, se quiser).
3. Cole o **Prompt de abertura**. Ele gera só a folha `DS-00 Fundamentos`.
   Se o Stitch cortar o texto, cole até antes de "PRIMEIRA ENTREGA" numa mensagem e o
   resto na seguinte.
4. Confira cores, fontes e botões contra o guia visual. Se algo saiu errado, cole o
   **Prompt de correção**.
5. Cole o **Fluxo A**. Espere terminar. Depois B, C, D, E e F, um por mensagem.
   O Stitch trabalha melhor com poucas telas por vez: se ele gerar só parte de um fluxo,
   peça o resto ("Agora gere CLI-33 e CLI-34 no mesmo estilo").

### No Claude Design

1. Crie um projeto novo de app mobile.
2. Anexe as mesmas imagens.
3. Cole o **Prompt de abertura**.
4. Depois do DS-00, cole os fluxos A a F, um por mensagem.
5. Use o **Prompt de correção** quando precisar.

Fazer nas duas ferramentas é útil porque cada uma acerta coisas diferentes. Você não
precisa terminar todas as telas nas duas.

---

## 3. Etapa 2: escolher

Para cada tela do inventário (seção 7), fique com **uma** versão: a do Stitch ou a do
Claude Design. Misturar as duas ferramentas é normal; o que unifica o app é o design
system no código.

Critérios: segue a paleta e as fontes; o fluxo faz sentido; os textos estão certos;
tem todos os estados pedidos (vazio, erro, carregando).

## 4. Etapa 3: exportar e me entregar

Para cada tela escolhida, exporte:

1. **A imagem** (PNG) da tela.
2. **O código** que a ferramenta gera (o Stitch exporta HTML; no Claude Design, exporte
   o código ou o HTML da tela, se houver). O código traz os valores exatos de espaço,
   tamanho e cor, e isso aumenta muito a fidelidade.

Nomeie cada arquivo pelo código da tela: `CLI-31.png`, `CLI-31.html`.
Mande tudo aqui no chat (pode ser um `.zip`) ou suba no repositório em:

```
docs/design/telas/
├── DS-00/            # folha de fundamentos
├── CLI-01/           # referencia.png, referencia.html, notas.md (opcional)
├── CLI-02/
└── ...
```

Pode entregar por fluxo: assim que o Fluxo A estiver escolhido, eu já começo.

## 5. O Figma

**Arquivo:** "Horélia · App da cliente (V2)",
https://www.figma.com/design/6UWXXucDwVZwoYSscSCEEW (importado em 16/11/2026).

| Página | Conteúdo |
|---|---|
| `Design system` | as folhas DS-00 a DS-06, lado a lado |
| `Telas · V2` | as 60 telas, um frame de 390 × 844 por tela, com o código no nome (`CLI-31 Data e horário · mês inteiro`), uma linha por fluxo (A a F) com o título do fluxo |

As telas entraram como camadas editáveis: texto de verdade em Montserrat e Playfair
Display, ícones em vetor, fotos recortadas e sombras. Não há componentes nem variáveis
do Figma: o arquivo é uma vitrine para ver, comentar e mostrar, e a fonte da verdade
continua sendo o código V2 no repositório. O plano Starter permite só 3 páginas por
arquivo, por isso os fluxos estão em linhas, não em páginas.

O passo a passo para refazer a importação, com os scripts, está em
[`tools/design/README.md`](../../tools/design/README.md) (ADR-0012).

**Limite do conector:** na conta atual (plano Starter, assento View), o conector do Figma
permite até 20 chamadas de **leitura** por mês; escrever no arquivo não conta. Por isso
o desenvolvimento lê as telas do repositório, não do Figma. Só vale subir para um plano
pago com assento Dev ou Full (até 200 chamadas por dia) se o Figma virar a fonte da
verdade (pergunta Q15).

## 6. Etapa 4: como eu implemento cada tela

1. **Tokens primeiro.** Cores, fontes, espaços, raios e sombras viram constantes em
   `packages/horelia_ui` (`HoreliaColors.raspberry`, `HoreliaSpacing.md`...), com os
   mesmos nomes do guia visual.
2. **Componentes.** Cada componente da folha DS-00 vira um widget `H*`, com golden test
   em fonte normal e ampliada.
3. **Tela.** Leio a imagem e o código da referência, monto a tela só com tokens e
   componentes, e ligo aos dados de exemplo.
4. **Comparação.** Gero a captura da tela no Flutter (390 × 844) e coloco lado a lado
   com a referência, mais uma imagem de diferença. Ajusto até as duas baterem.
5. **Sua aprovação.** Você vê a comparação e aprova. A captura aprovada vira golden
   test: se alguém mudar a tela sem querer, o teste falha.

**Sobre "100% fiel".** O layout, as cores, as fontes e os espaços ficam iguais à
referência. Duas diferenças são de propósito e ficam registradas na tela:

- Valores fora do design system (um cinza qualquer, uma fonte de 13 px que a ferramenta
  inventou) são trocados pelo token mais próximo.
- Detalhes que a ferramenta desenha mas o Flutter faz diferente (barra de status,
  teclado, rolagem) seguem o padrão do sistema operacional.

---

## 7. Inventário de telas do app Cliente

Lista usada na primeira rodada, guardada como histórico. A lista final, com as variações
de cada tela, é a das páginas V2 do canvas e de [`curadoria.md`](curadoria.md): o login
ficou sem celular e sem SMS (ADR-0011) e o pagamento por Pix (CLI-34) saiu do MVP
(ADR-0010). Prioridade provisória, a confirmar na matriz P0/P1/P2.

| Código | Tela | Estados e variações | Prioridade |
|---|---|---|---|
| DS-00 | Fundamentos do design system | | P0 |
| CLI-01 | Splash | animação da flor e do ponteiro | P0 |
| CLI-02 | Boas-vindas | 3 páginas | P0 |
| CLI-03 | Entrar | celular, Google, Apple, e-mail; selo "Último acesso"; versão "Entre para agendar" | P0 |
| CLI-04 | Código de verificação | erro, reenvio | P0 |
| CLI-05 | Completar cadastro | erro de CPF | P0 |
| CLI-06 | Permissões | localização, notificações | P0 |
| CLI-10 | Início | carregando | P0 |
| CLI-11 | Início para convidada | | P0 |
| CLI-12 | Descobrir | | P0 |
| CLI-13 | Filtros | | P0 |
| CLI-14 | Busca com sugestões | | P0 |
| CLI-15 | Estados da busca | carregando, vazio, sem internet, erro | P0 |
| CLI-20 | Perfil do lugar: Serviços | com e sem seleção | P0 |
| CLI-21 | Detalhe do serviço | variações, adicionais, sinal | P0 |
| CLI-22 | Equipe | | P0 |
| CLI-23 | Perfil da profissional | | P0 |
| CLI-24 | Avaliações | vazio | P0 |
| CLI-25 | Sobre | | P0 |
| CLI-30 | Profissional | um ou vários serviços | P0 |
| CLI-31 | Data e horário | carregando | P0 |
| CLI-32 | Dia sem horários | | P0 |
| CLI-33 | Revisão | com e sem sinal | P0 |
| CLI-34 | Pagamento por Pix | cartão, tempo esgotado | P0 |
| CLI-35 | Horário marcado | pedido enviado (aguardando aprovação) | P0 |
| CLI-36 | Lista de espera | | P0 |
| CLI-37 | Horário indisponível | | P0 |
| CLI-40 | Agendamentos | próximos, anteriores | P0 |
| CLI-41 | Detalhe do agendamento | por status | P0 |
| CLI-42 | Cancelar | dentro e fora do prazo | P0 |
| CLI-43 | Remarcar | | P0 |
| CLI-44 | Avaliar atendimento | | P0 |
| CLI-45 | Sem agendamentos | | P0 |
| CLI-46 | Lembrete | 24 h, 6 h, 2 h, 30 min | P0 |
| CLI-50 | Favoritos | vazio | P0 |
| CLI-51 | Notificações | vazio | P0 |
| CLI-60 | Perfil | convidada | P0 |
| CLI-61 | Meus dados | | P0 |
| CLI-62 | Preferências de notificação | | P0 |
| CLI-63 | Privacidade | | P0 |
| CLI-64 | Excluir conta | | P0 |

Telas de P1 que ainda não têm prompt: mapa na busca, perfil de beleza, formas de
entrar, endereços, cartões salvos, pagamento do restante, pacotes.

O app Negócios terá o próprio inventário (`NEG-xx`) quando a fase dele começar.
