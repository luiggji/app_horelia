#!/usr/bin/env node
/*
 * Builds every image of the Horélia brand from the reference SVGs, so a new
 * version of the symbol is one command away from the design kit and the apps.
 *
 * Sources (docs/references/logo):
 *   horelia-simbolo.svg   the symbol, as delivered (flower, clock hands and hub)
 *   horelia-logo.svg      symbol + wordmark + tagline
 *
 * Outputs:
 *   docs/design/kit                  symbol, symbol without hands and logo (the V2 screens use them)
 *   packages/horelia_ui/assets/brand symbol and loader flower at 1x, 2x and 3x
 *   apps/cliente/web                 splash symbol and favicon of the web preview
 *   apps/cliente/branding            sources of the launcher icon and of the system splash
 *
 * After it, in apps/cliente (see its README): flutter_launcher_icons and
 * flutter_native_splash, then this script again with --favicon-only, because
 * the icon generator overwrites web/favicon.png.
 *
 * Usage: node tools/design/build_brand.cjs [--favicon-only]
 *
 * Requires the `playwright` package and its Chromium browser (tools/design).
 */
const fs = require('fs');
const path = require('path');
const { chromium } = require('playwright');

const ROOT = path.resolve(__dirname, '..', '..');
const SYMBOL = 'docs/references/logo/horelia-simbolo.svg';
const LOGO = 'docs/references/logo/horelia-logo.svg';

// The flower is not centred in the 1024 box of the source. Every export uses
// this square instead: centred on the drawing, which fills 92.7% of its
// height, as the previous symbol did. The clock of `HBrandLoader`
// (packages/horelia_ui) and of the V2 sheets is positioned in this frame.
const FRAME = { x: -6, y: -6.5, size: 1000 };

const OFF_WHITE = '#F8F5F2';

function read(file) {
  return fs.readFileSync(path.join(ROOT, file), 'utf8');
}

/** The symbol in [FRAME], filling its container. */
function framed(svg) {
  const viewBox = `${FRAME.x} ${FRAME.y} ${FRAME.size} ${FRAME.size}`;
  if (!/viewBox="0 0 1024 1024"/.test(svg)) {
    throw new Error(`${SYMBOL}: expected viewBox "0 0 1024 1024". Review FRAME.`);
  }
  return svg.replace(
    'viewBox="0 0 1024 1024"',
    `viewBox="${viewBox}" width="100%" height="100%" style="display:block"`,
  );
}

/** The symbol without the two hands and the hub: the loader draws them. */
function withoutHands(svg) {
  const hands = /<path[^>]*stroke-linecap="round"[^>]*\/>\s*<circle[^>]*url\(#hub\)[^>]*\/>/g;
  const found = svg.match(hands);
  if (!found || found.length !== 1) {
    throw new Error(`${SYMBOL}: could not find the clock hands (one path and the hub).`);
  }
  return svg.replace(hands, '');
}

async function main() {
  const faviconOnly = process.argv.includes('--favicon-only');
  const symbol = read(SYMBOL);
  const full = framed(symbol);
  const flower = framed(withoutHands(symbol));
  const logo = read(LOGO).replace(/(<svg[^>]*?) width="\d+" height="\d+"/, '$1 width="100%" height="100%"');

  const browser = await chromium.launch();
  const pages = new Map();
  async function pageAt(scale) {
    if (!pages.has(scale)) {
      const context = await browser.newContext({ deviceScaleFactor: scale });
      pages.set(scale, await context.newPage());
    }
    return pages.get(scale);
  }

  /**
   * Writes `file`: a `width` x `height` canvas (CSS px, times `scale`) with
   * `svg` in the square `box` ([left, top, side]; the whole canvas by default).
   */
  async function shot(file, svg, { width, height = width, scale = 1, box, background }) {
    const [left, top, side] = box || [0, 0, width];
    const boxHeight = box ? side : height;
    const page = await pageAt(scale);
    await page.setViewportSize({ width: Math.ceil(width), height: Math.ceil(height) });
    await page.setContent(
      `<html><body style="margin:0;background:${background || 'transparent'}">` +
        `<div style="position:relative;width:${width}px;height:${height}px;overflow:hidden">` +
        `<div style="position:absolute;left:${left}px;top:${top}px;width:${side}px;height:${boxHeight}px">${svg}</div>` +
        '</div></body></html>',
    );
    const target = path.join(ROOT, file);
    fs.mkdirSync(path.dirname(target), { recursive: true });
    await page.screenshot({
      path: target,
      omitBackground: !background,
      clip: { x: 0, y: 0, width, height },
    });
    console.log(`${file}  ${width * scale} x ${height * scale}`);
  }

  // The drawing must stay centred in FRAME, or every export drifts.
  const check = await pageAt(1);
  await check.setContent(`<html><body style="margin:0">${symbol}</body></html>`);
  const drawn = await check.evaluate(() => {
    const b = document.querySelector('svg').getBBox();
    return { cx: b.x + b.width / 2, cy: b.y + b.height / 2, height: b.height };
  });
  const frameCx = FRAME.x + FRAME.size / 2;
  const frameCy = FRAME.y + FRAME.size / 2;
  if (Math.abs(drawn.cx - frameCx) > 1 || Math.abs(drawn.cy - frameCy) > 1) {
    throw new Error(
      `The drawing is centred at ${drawn.cx.toFixed(1)}, ${drawn.cy.toFixed(1)}, ` +
        `not at ${frameCx}, ${frameCy}. Update FRAME (and the clock of HBrandLoader).`,
    );
  }

  // Favicon of the web preview: only the symbol, cropped close.
  const tight = (canvas, margin) => {
    const side = ((canvas - 2 * margin) * FRAME.size) / drawn.height;
    return [(canvas - side) / 2, (canvas - side) / 2, side];
  };
  await shot('apps/cliente/web/favicon.png', full, { width: 64, box: tight(64, 1) });
  if (faviconOnly) {
    await browser.close();
    return;
  }
  await shot('apps/cliente/branding/favicon.png', full, { width: 512, box: tight(512, 12) });

  // Design kit: what the V2 screens and the design tools read.
  await shot('docs/design/kit/horelia-simbolo.png', full, { width: 1024 });
  await shot('docs/design/kit/horelia-simbolo-sem-ponteiros.png', flower, { width: 1024 });
  await shot('docs/design/kit/horelia-logo.png', logo, { width: 1090, height: 1120, box: null });

  // horelia_ui: the static symbol and the flower of the loader.
  for (const [dir, scale] of [['', 1], ['2.0x/', 2], ['3.0x/', 3]]) {
    const brand = `packages/horelia_ui/assets/brand/${dir}`;
    await shot(`${brand}symbol.png`, full, { width: 36, scale });
    await shot(`${brand}symbol_medium.png`, full, { width: 56, scale });
    await shot(`${brand}symbol_without_hands.png`, flower, { width: 72, scale });
    await shot(`${brand}symbol_without_hands_large.png`, flower, { width: 144, scale });
    await shot(`apps/cliente/web/splash/symbol-${scale}x.png`, full, { width: 144, scale });
  }

  // Sources of the launcher icon and of the system splash (apps/cliente/branding).
  const centred = (canvas, side) => [(canvas - side) / 2, (canvas - side) / 2, side];
  await shot('apps/cliente/branding/app_icon.png', full, {
    width: 1024,
    box: centred(1024, 826),
    background: OFF_WHITE,
  });
  // Android adaptive icon: the launcher crops to the middle two thirds.
  await shot('apps/cliente/branding/app_icon_foreground.png', full, {
    width: 1024,
    box: centred(1024, 625),
  });
  // Android 12+: one icon in a circle, in the middle of the screen.
  await shot('apps/cliente/branding/splash_android12.png', full, {
    width: 1152,
    box: centred(1152, 564),
  });
  // 144 dp of symbol at the top of a 144 x 306 dp image (4x): centred on the
  // screen, the symbol lands where the Flutter splash draws it.
  await shot('apps/cliente/branding/splash.png', full, { width: 576, height: 1224, box: [0, 0, 576] });

  await browser.close();
}

main().catch((error) => {
  console.error(error.message || error);
  process.exit(1);
});
