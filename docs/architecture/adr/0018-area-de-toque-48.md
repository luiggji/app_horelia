# ADR-0018: Área de toque de 48 e medidas no padrão de app mobile

- Status: aceito
- Data: 16/11/2026
- Altera: constitution (princípio VI) e `docs/design/design-system.md` (área de toque)

## Contexto

O dono pediu que fontes e componentes sigam o padrão de app mobile, para nada ficar
pequeno nem grande demais. As medidas do design system foram conferidas contra as
diretrizes do Android (Material Design) e do iPhone (Human Interface Guidelines). Tudo é
medido em pontos lógicos (dp no Android, pt no iPhone), que o sistema converte para a
densidade de cada tela; por isso o tamanho físico é o mesmo em qualquer aparelho.

| Medida | Horélia | Android (Material) | iPhone (Apple) | Situação |
|---|---|---|---|---|
| Texto de leitura | 14 | 14 (body medium) | 17 (body) | dentro |
| Texto de campo e de botão | 16 | 16 (body large) / 14 (label) | 17 | dentro |
| Menor texto (legenda, etiqueta, aba) | 12 | 11 a 12 | 11 a 12 | dentro |
| Títulos | 18 a 32 | 22 a 32 | 20 a 34 | dentro |
| Botão | 52 (compacto 44) | 40 a 56 | 44 a 50 | dentro |
| Campo de texto | 52 | 56 | 44 | dentro |
| Barra de topo | 56 | 64 | 44 | dentro |
| Barra de baixo | 64 | 80 | 49 | dentro |
| Área mínima de toque | **44** | **48** | 44 | abaixo do Android |

A tela de referência das telas V2 (390 × 844) é a de um iPhone comum; no Android, as
larguras mais comuns vão de 360 a 412, e os componentes já se ajustam à largura.

## Decisão

- A área mínima de toque passa a ser **48 × 48** em todo componente tocável, nas duas
  plataformas: atende o Android e passa do mínimo da Apple.
- O desenho não muda. Quando a peça desenhada é menor (chip de filtro de 40, chip de
  horário e botão compacto de 44), uma margem invisível completa os 48.
- Textos e alturas ficam como estão: já estão dentro das duas diretrizes.
- Fonte do aparelho aumentada continua valendo (componentes testados em 2×).

## Alternativas

- **Manter 44:** é o mínimo da Apple e o que as telas V2 desenharam, mas fica abaixo do
  Android, que é a maioria dos celulares no Brasil.
- **Aumentar também o desenho (botões e chips maiores):** mudaria as telas aprovadas sem
  ganho de toque, já que a margem invisível resolve.

## Consequências

- Constitution 0.1.2: princípio VI diz 48. `CLAUDE.md` e `design-system.md` também.
- Botões de texto, botões de ícone e chips ocupam até 4 a mais no layout do que nas telas
  V2, por causa da margem invisível. As folhas DS continuam mostrando 44; o código manda.
- Na rodada Android do REA, as medidas do AppBarber (área de toque, altura de botão e de
  texto) entram numa tabela de comparação com esta.
