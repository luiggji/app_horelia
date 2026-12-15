# Vídeo do topo do site

Roteiro do vídeo do topo. O vídeo ocupa o topo inteiro, de ponta a ponta, em 16:9, com o título
e os botões por cima, à esquerda, sobre uma sombra suave.

## Montagem final (no site desde 11/12/2026)

- Os 8 vídeos do Kling (4 cenas + 4 passagens, em `video/brutos/`) emendados sem corte e sem
  acelerar nada: laço de **40 s**, cada ambiente uns 8 s na tela. Cada emenda cai em quadros
  praticamente idênticos, e o fim da passagem 4-1 é o começo da cena 1, então o laço não tem emenda.
- O pico de cada clarão foi suavizado de quase branco para rosa claro. O mestre sem compressão
  fica em `video/testes/laco-mestre.mp4`.
- No site, em `assets/topo/`: `topo-av1.mp4` (computador, 3 MB), `topo-movel-av1.mp4` (celular,
  recorte vertical do centro, 1,8 MB) e as versões comuns `topo.mp4` e `topo-movel.mp4` para os
  aparelhos sem AV1. A capa (`topo-capa.webp` e `topo-capa-movel.webp`) aparece na hora; o vídeo
  só carrega depois que a página abriu, só toca com o topo à vista e entra esmaecendo sobre a capa.
- Quem pede menos movimento no aparelho vê só a capa.
- **No computador, a rolagem conduz o voo** (desde 11/12/2026): o topo fica parado na tela por
  cerca de 4,1 alturas de tela. O voo ocupa 86% dessa rolagem: sai do salão, passa pelo esmalte,
  pelos pincéis e pelas velas e **volta ao salão** (os 40 s todos). Cada ambiente pede mais rolagem
  que cada passagem (peso 1,3 contra 0,78), para a câmera respirar nos lugares e mergulhar rápido nas
  luzes. Os 14% finais são uma pausa no salão com o título de volta, e a imagem escurece até o fundo
  antes de a página seguir.
- **O voo é uma sequência de fotos, não um vídeo** (v12, 11/12/2026). No PC do dono, procurar um
  quadro no vídeo levava de 150 a 800 ms, e a página seguia com o filme pela metade. Agora são 480
  fotos (12 por segundo, 1280 × 720, JPEG, 18,5 MB desde a v13) desenhadas numa tela; entre duas fotos, a de trás
  se funde na da frente. JPEG porque abre 3 a 4 vezes mais rápido que WebP (cerca de 8 ms por foto
  no PC do dono). Só ficam abertas as fotos em volta da câmera, mais à frente no sentido do voo, e a
  primeira e a última, sempre prontas.
- As fotos vêm em 9 pacotes em `assets/topo/voo/` (`p0.bin` a `p8.bin`, com o índice em
  `voo.json`). `p0` traz os 4 primeiros segundos e a última foto. Os outros trazem o resto em
  camadas: primeiro uma foto a cada 8, depois as do meio. Assim o voo inteiro existe cedo e vai
  ficando mais fino. Receita: `ffmpeg -i video/testes/laco-mestre.mp4 -vf "scale=1280:-2,fps=12"
  -pix_fmt yuvj420p -q:v 5 <pasta>/%03d.jpg`, depois `pack12.py` (no scratchpad da sessão) junta os
  pacotes. O site pede os pacotes com `?v=q5` no endereço: ao trocar as fotos, troque essa versão em
  `initHero`, senão o navegador junta o índice novo com um pacote antigo guardado.
- **A câmera anda colada na rolagem** (v13, 12/12/2026): segue o ponto certo do filme com uma inércia
  de 90 ms e voa até 16 s de filme por segundo. Na v12 ela andava no máximo a 5 s/s e, ao chegar ao
  fim da rolagem ainda longe do fim do filme, dissolvia direto na última cena: o dono via o voo
  saltar da terceira cena para o fecho. Agora a dissolução de 0,75 s só acontece em dois extremos, e
  só se a câmera estiver a mais de 5 s do ponto certo: com a rolagem a 97% ou mais (para a cena
  final do salão) ou de volta ao topo (para a primeira cena). Medido com a roda do mouse, em ritmo
  calmo e em ritmo rápido: a câmera fica no máximo uns 0,5 s de filme atrás e a dissolução não
  disparou nenhuma vez.
- Voar depressa aproxima a câmera um pouco. Sem nomes de ambiente na tela (pedido do dono): o título
  sai no começo e volta, linha por linha, quando o voo chega de novo ao salão.
- `topo-rolagem.mp4` (o vídeo de rolagem da v11) não é mais usado e pode sair quando o dono aprovar.
- No celular, o voo toca sozinho em laço (AV1 ou H.264, recorte vertical) e um botão discreto
  pausa.

## A ideia: um universo de beleza, em laço

Quatro cenas de verdade, uma depois da outra, como um voo de drone que sempre anda para a frente:
o salão aceso à noite, o vidro de esmalte, os pincéis com pó no ar e as velas do spa. Em cada
cena a câmera avança devagar e, no fim, mergulha na luz dela (a lâmpada, o vidro, o pó, a chama)
e sai na próxima. Depois do spa, volta para o salão e o laço recomeça.

Regras:

- sem som; no celular toca sozinho em laço, no computador a rolagem conduz;
- o título e os botões das lojas aparecem desde o primeiro segundo;
- sem gente, sem rosto, sem mão e sem texto dentro do vídeo;
- sem celular: o app de verdade aparece no mapa, nos passos e no fim da página.

## As quatro fotos (prontas)

Fotos reais do Pexels, cortadas em 16:9 (1920 × 1080) e tratadas aqui com a mesma cor (sombra
vinho, brilho framboesa), para parecerem a mesma campanha. No salão, as duas pessoas e o adesivo
com a marca do salão foram apagados; a marca do pincel também; a cera verde das velas e as flores
amarelas viraram rosé; a foto do spa foi espelhada para as velas ficarem do lado direito.

| Cena | Arquivo para o Kling | Foto original no Pexels |
|---|---|---|
| 1. Cabelo | `video/quadros-16x9/1-cabelo-16x9.jpg` | https://www.pexels.com/photo/modern-hair-salon-interior-with-stylish-lighting-35844833/ |
| 2. Unhas | `video/quadros-16x9/2-unhas-16x9.jpg` | https://www.pexels.com/photo/nail-polish-bottle-on-surface-1373748/ |
| 3. Maquiagem | `video/quadros-16x9/3-maquiagem-16x9.jpg` | https://www.pexels.com/photo/powder-above-makeup-brushes-22605374/ |
| 4. Estética e bem-estar | `video/quadros-16x9/4-spa-16x9.jpg` | https://www.pexels.com/photo/lighted-candles-on-white-candle-holder-1926811/ |

**Outras fotos da página** (mesmo tratamento de cor, em `assets/mundos/`): as quatro cenas acima
viram as fotos da seção "Feito para cada negócio de beleza" (`salao`, `unhas`, `maquiagem`, `spa`,
1280 × 800). A chegada do mapa (`chegada.webp`, 1800 × 1200) é um salão aceso sozinho na noite,
visto de fora: https://www.pexels.com/photo/light-inside-a-hair-salon-at-night-10361752/. A
primeira ideia (`entrada.webp`, o mesmo salão do topo visto da porta, foto 35844834) foi recusada
por repetir a imagem do começo. Desde a v12 (11/12/2026) o mapa não prende mais a rolagem nem
termina numa foto: os dois arquivos não são usados e podem sair quando o dono aprovar.

A licença do Pexels permite uso comercial e edição, sem crédito obrigatório. As versões
quadradas em `video/quadros/` e `assets/topo/` eram da primeira ideia e não vão para o Kling.

**Telas:** no computador o vídeo cobre o topo inteiro. No celular aparece um recorte vertical do
centro do vídeo (por isso as quatro cenas têm o assunto perto do meio), com o texto embaixo, sobre
o fundo escuro.

## Quantos vídeos e quantos segundos

São **8 vídeos de 5 s**: 4 cenas e 4 passagens, todos feitos no Kling.

- **Cena:** a foto como quadro inicial e o quadro final vazio. A câmera avança devagar e termina
  perto da luz da cena.
- **Passagem:** quadro inicial = o último quadro do vídeo da cena (eu tiro do vídeo e mando);
  quadro final = a foto da cena seguinte. A câmera entra na luz, a luz toma a tela e ela sai do
  outro lado na cena seguinte. A troca acontece dentro da luz, então nada derrete na frente de
  quem assiste.

Ordem do voo: cena 1 → passagem 1-2 → cena 2 → passagem 2-3 → cena 3 → passagem 3-4 → cena 4 →
passagem 4-1 → volta ao começo. Cada vídeo termina no quadro exato em que o seguinte começa, então
não há corte. Na montagem eu acelero o miolo das passagens (onde a tela é só luz): o laço fica com
**25 a 30 s**, uns 5 s de cada ambiente.

## Configuração no Kling

- **Imagem para vídeo**, com a foto como quadro inicial e o campo de quadro final vazio.
- **5 s**, modo **Profissional** (ou alta qualidade), **1080p**, **sem som**.
- Proporção **16:9**.
- Se houver o controle de câmera, deixe em automático: o movimento já está no texto.
- Gere **2 versões** de cada e baixe as duas em MP4, **sem marca d'água** (o plano grátis do Kling
  põe marca d'água; ela não pode ir para o site).
- Cole o texto do **Prompt** no campo principal e o texto do **Negativo** no campo de prompt
  negativo, se houver.

## Os textos das quatro cenas

**Vídeo 1, Cabelo** (`1-cabelo-16x9.jpg`)

```
Cinematic FPV drone shot at night. The camera glides slowly and steadily forward through the open doorway into the softly lit hair salon, moving straight towards the warm pendant light in the center. Constant slow speed, perfectly smooth, no shake. The warm lights glow gently and fine dust floats in the air. Keep the exact same salon, chairs, shelves, colors and lighting as the image; nothing new appears. No people, no text, no logos, no cuts.
```

**Vídeo 2, Unhas** (`2-unhas-16x9.jpg`)

```
Cinematic macro shot. The camera dollies in slowly and smoothly towards the raspberry nail polish bottle lying on the table, ending close to the glowing glass. Soft light ripples across the faceted glass, gentle caustic reflections drift on the table, and the glitter bottle in the background sparkles softly. Keep the exact same bottles, colors and composition as the image; the bottles do not move. No people, no hands, no text, no logos, no cuts.
```

**Vídeo 3, Maquiagem** (`3-maquiagem-16x9.jpg`)

```
Cinematic slow-motion macro shot on a black background. Fine rosé powder drifts and swirls slowly in the air above the fan brush, sparkling in the light, while the camera pushes in very slowly and smoothly towards the brush tips. Both brushes stay perfectly still; the second brush in the lower left corner stays partly out of frame. Keep the exact same brushes, colors and lighting as the image. No people, no hands, no text, no logos, no cuts.
```

**Vídeo 4, Estética e bem-estar** (`4-spa-16x9.jpg`)

```
Cinematic slow dolly shot in a calm spa. The camera glides slowly and steadily forward along the table towards the candle flames. The four flames flicker gently, thin wisps of warm steam rise softly past the folded towel, and the smooth stones rest in the foreground. Constant slow speed, perfectly smooth. Keep the exact same objects, colors and lighting as the image; nothing new appears. No people, no hands, no text, no logos, no cuts.
```

**Negativo (o mesmo nos quatro):**

```
people, person, face, hands, fingers, text, letters, logo, watermark, camera shake, fast motion, zoom out, camera turning, cut, morphing, melting, warping, deformed objects, new objects, flicker, strobing, cartoon, CGI look, oversaturated colors
```

## Os textos das quatro passagens

As quatro cenas já foram geradas e estão em `video/brutos/`. O último quadro de cada uma está em
`video/passagens/`. No Kling, use o modo de **quadro inicial e final**, 5 s, 16:9, 1080p, sem som,
2 versões. Teste a passagem 1-2 primeiro; se funcionar, faça as outras três igual.

| Passagem | Quadro inicial | Quadro final |
|---|---|---|
| 1-2 | `video/passagens/fim-cena-1-cabelo.png` | `video/quadros-16x9/2-unhas-16x9.jpg` |
| 2-3 | `video/passagens/fim-cena-2-unhas.png` | `video/quadros-16x9/3-maquiagem-16x9.jpg` |
| 3-4 | `video/passagens/fim-cena-3-maquiagem.png` | `video/quadros-16x9/4-spa-16x9.jpg` |
| 4-1 | `video/passagens/fim-cena-4-spa.png` | `video/quadros-16x9/1-cabelo-16x9.jpg` |

**Passagem 1-2 (salão → esmalte)**

```
One continuous cinematic FPV drone shot, no cuts. The camera keeps flying slowly forward towards the glowing pendant bulb in the salon until its warm pink light fills the whole frame in a soft bright bloom. Inside the glow the light turns into the reflection on faceted glass, and as the glow fades the camera arrives in a macro view of a raspberry nail polish bottle lying on a table, matching the end frame exactly. Smooth constant forward motion, no shake. No people, no hands, no text, no logos.
```

**Passagem 2-3 (esmalte → pincéis)**

```
One continuous cinematic shot, no cuts. The camera keeps moving slowly forward into the pink highlight on the glass of the nail polish bottle until the rosé light fills the whole frame in a soft bloom. The light breaks into countless fine rosé powder particles floating in the dark, and the camera emerges into a macro view of makeup brushes on a black background with powder drifting in the air, matching the end frame exactly. Smooth constant forward motion, no shake. No people, no hands, no text, no logos.
```

**Passagem 3-4 (pincéis → spa)**

```
One continuous cinematic shot, no cuts. The camera keeps moving slowly forward into the sparkling cloud of rosé powder until the glowing particles fill the frame with a warm soft light. The particles gather into the warm glow of small candle flames, and the camera emerges at a calm spa table with four lit candles, a folded towel and a bowl with a flower, matching the end frame exactly. Smooth constant forward motion, no shake. No people, no hands, no text, no logos.
```

**Passagem 4-1 (spa → salão, fecha o laço)**

```
One continuous cinematic shot, no cuts. The camera keeps moving slowly forward into the nearest candle flame until its warm light fills the whole frame in a soft bloom. The light becomes the glow of a pendant lamp far away, and as the glow fades the camera floats outside at night in front of the open doorway of a softly lit hair salon, matching the end frame exactly. Smooth constant motion, no shake. No people, no hands, no text, no logos.
```

O negativo é o mesmo das cenas.

## O que mandar de volta

Os MP4 baixados, com o nome da cena (por exemplo `1-cabelo-a.mp4` e `1-cabelo-b.mp4`). Eu escolho
a melhor versão de cada, monto o laço com o mergulho na luz, faço as versões de computador
(até 5 MB) e de celular (até 3 MB) e troco a prévia do topo pelo vídeo. A foto do salão continua
como capa: aparece na hora, antes do vídeo carregar, e fica parada para quem pede menos movimento
no aparelho.
