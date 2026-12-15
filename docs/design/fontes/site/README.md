# Site da Horélia: protótipo de design

Protótipo local da página de entrada da Horélia, feito com o dono para acertar o visual antes de
qualquer spec. É **uma página só para dois públicos**: a cliente baixa o app; a dona do salão testa
o Horélia Negócios. Não é o site de produção. Quando o dono aprovar o visual, ele vira spec, plano
e ADR, e o site de verdade nasce em Next.js (`apps/site`).

## Como abrir

Na raiz do repositório:

```bash
python -m http.server 5178 --bind 127.0.0.1
```

Depois abra `http://127.0.0.1:5178/docs/design/fontes/site/index.html`. No app do Claude, a
configuração `site-prototipo` de `.claude/launch.json` faz o mesmo.

## Arquivos

| Caminho | O que é |
|---|---|
| `index.html`, `site.css`, `site.js` | a página, sem build: HTML, CSS e JavaScript puros |
| `vendor/` | GSAP 3 com ScrollTrigger, Lenis (rolagem suave) e o gerador de QR code |
| `assets/topo/voo/` | o voo do topo: 480 quadros JPEG em 9 pacotes (`p0.bin` a `p8.bin`) e o índice `voo.json` |
| `assets/topo/topo*.mp4`, `topo-capa*.webp` | o laço do topo no celular (AV1 e H.264) e as capas que aparecem antes dele |
| `assets/mundos/`, `assets/telas/` | fotos dos quatro mundos e telas reais do app usadas na página |
| `assets/painel/`, `assets/equipe/` | telas do painel do salão e fotos da equipe de exemplo (fora da página atual) |
| `screens/` e `build_screens.cjs` | o script gera as páginas de `screens/` a partir das telas V2 do app; as imagens de `assets/telas/` e `assets/painel/` são capturas dessas páginas no Chrome sem janela (390 × 844, escala 2) |
| `video-topo.md` | o roteiro e a receita do vídeo do topo |

## A página, de cima para baixo

1. **Topo:** a rolagem conduz o voo pelos quatro mundos (cabelo, unhas, maquiagem, massagem) e volta ao salão.
2. **Nichos:** uma linha que corre com a rolagem.
3. **Horélia Negócios:** título e a comparação "O mesmo dia, de dois jeitos", que se arrasta.
4. **Hub:** oito ganhos do salão ligados à central por feixes de luz, num globo parado.
5. **As perguntas de sempre:** o que a cliente perguntaria por mensagem e a resposta que o app já mostra.
6. **Feito para cada negócio:** quatro painéis de foto, um por tipo de negócio.
7. **Planos:** Botão, Flor, Buquê e Jardim, com flores que crescem conforme a equipe.
8. **Perguntas frequentes.**
9. **Mapa:** um filme curto em quatro capítulos que termina na vitrine do salão, com o convite para baixar o app.
10. **Baixar:** lojas, QR code e a parede de telas reais. Depois, o rodapé com o nome gigante.

## Regras de conteúdo

- Preços, limites e condições vêm de `docs/product/planos.md`. Nenhum número, depoimento ou logo inventado.
- Sem selo de beta e sem nome de cidade: a página é a de lançamento.
- Toda animação respeita "reduzir movimento": no mapa, cada capítulo vira uma imagem parada.

## O que fica fora do git

`video/` (o material bruto do Kling e os testes, cerca de 65 MB) e `assets/topo/topo-rolagem.mp4`
(uma versão antiga do topo, sem uso) ficam só na máquina do dono. Ver `.gitignore` desta pasta.
