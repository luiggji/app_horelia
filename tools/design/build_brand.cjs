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
 *   apps/cliente/branding            sources of the launcher icon and the blank image of the
 *                                    system splash
 *   apps/cliente/android/.../res     ic_stat_horelia, the small icon of the notifications
 *                                    (spec 006): the silhouette of the symbol in one colour
 *
 * After it, in apps/cliente (see its README): flutter_launcher_icons and
 * flutter_native_splash, then this script again with --favicon-only, because
 * the icon generator overwrites web/favicon.png.
 *
 * The launcher icon is the symbol on ICON_BACKGROUND. To try another
 * background, change that constant and run everything again.
 *
 * Usage: node tools/design/build_brand.cjs [--favicon-only | --notification-icon-only]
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

// Launcher icon: the symbol on one of these backgrounds. Each layer is
// written for the tile a person sees (percentages of its side), topmost first,
// as in CSS: a radial gradient (radii, centre, stops) or a linear one (angle,
// stops).
const ICON_BACKGROUND = 'roseForte';
const ICON_BACKGROUNDS = {
  // Medium rosé: each stop halfway between `rose` and `roseForte`.
  roseMedio: [{ radial: [120, 120, 30, 20], stops: [['#FCECEF', 0], ['#F6CDD8', 55], ['#EBACC0', 100]] }],
  // A tone lighter than the medium rosé.
  rose: [{ radial: [120, 120, 30, 20], stops: [['#FDF1F3', 0], ['#F8D6DF', 55], ['#EFB7C8', 100]] }],
  // The first proposal, lighter still.
  roseClaro: [{ radial: [120, 120, 30, 20], stops: [['#FFFDFB', 0], ['#FCE7EC', 55], ['#F6C9D6', 100]] }],
  // Deep rosé, the owner's choice (23/11/2026).
  roseForte: [{ radial: [120, 120, 30, 20], stops: [['#FBE6EA', 0], ['#F3C3D0', 55], ['#E6A1B7', 100]] }],
  creme: [{ radial: [75, 75, 50, 46], stops: [['#FFFFFF', 0], ['#FBF3F0', 60], ['#F3E4E2', 100]] }],
  // Dark options, set aside by the owner.
  ameixa: [
    { radial: [70, 70, 50, 46], stops: [['rgba(214,116,152,.55)', 0], ['rgba(214,116,152,0)', 100]] },
    { linear: 150, stops: [['#7C3F60', 0], ['#5A2C47', 50], ['#3D1F33', 100]] },
  ],
  framboesa: [
    { radial: [70, 70, 50, 45], stops: [['rgba(255,214,226,.45)', 0], ['rgba(255,214,226,0)', 100]] },
    { linear: 150, stops: [['#CE5580', 0], ['#B63B64', 50], ['#8E2449', 100]] },
  ],
};

// Side of the symbol's frame, as a share of the tile a person sees. The
// drawing reaches 0.51 of the frame from its centre, so at 0.82 it stays 8%
// of the tile away from a round mask.
const ICON_SYMBOL_SHARE = 0.82;

// A soft shadow lifts the symbol from the background (offset, blur and color;
// the lengths are shares of the tile).
const ICON_SHADOW = { dy: 0.012, blur: 0.03, color: 'rgba(40,10,30,.28)' };

// Small icon of the notifications on Android (spec 006): 24 dp, white on
// transparent (Android reads only its alpha), at each density.
const NOTIFICATION_ICON_DENSITIES = [['mdpi', 1], ['hdpi', 1.5], ['xhdpi', 2], ['xxhdpi', 3], ['xxxhdpi', 4]];
const NOTIFICATION_ICON_DIR = 'apps/cliente/android/app/src/main/res';

// Android adaptive icon: the launcher shows the middle 72 of a 108 dp canvas.
const ADAPTIVE_VISIBLE = 72 / 108;
const ADAPTIVE_ICON_XML = 'apps/cliente/android/app/src/main/res/mipmap-anydpi-v26/ic_launcher.xml';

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

/**
 * CSS of the icon background on a square canvas where the visible tile is the
 * middle `share` of the side. Outside the tile the colors go on.
 */
function iconBackground(share) {
  const layers = ICON_BACKGROUNDS[ICON_BACKGROUND];
  if (!layers) {
    const names = Object.keys(ICON_BACKGROUNDS).join(', ');
    throw new Error(`ICON_BACKGROUND "${ICON_BACKGROUND}" is not one of ${names}.`);
  }
  const at = (position) => ((1 - share) / 2) * 100 + position * share;
  return layers
    .map((layer) => {
      if (layer.radial) {
        const [rx, ry, cx, cy] = layer.radial;
        const stops = layer.stops.map(([color, position]) => `${color} ${position}%`);
        return `radial-gradient(${rx * share}% ${ry * share}% at ${at(cx)}% ${at(cy)}%, ${stops.join(', ')})`;
      }
      const stops = layer.stops.map(([color, position]) => `${color} ${at(position)}%`);
      return `linear-gradient(${layer.linear}deg, ${stops.join(', ')})`;
    })
    .join(', ');
}

/**
 * How much of the adaptive foreground image the generated icon shows: the
 * icon generator insets the image (16% a side today), so the whole image
 * lands on about the visible tile. Read from the generated file, so a
 * generator that changes the inset changes the size here too.
 */
function adaptiveForegroundShare() {
  const file = path.join(ROOT, ADAPTIVE_ICON_XML);
  const inset = fs.existsSync(file) ? /android:inset="([\d.]+)%"/.exec(fs.readFileSync(file, 'utf8')) : null;
  return 1 - 2 * (inset ? Number(inset[1]) / 100 : 0);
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
  const notificationIconOnly = process.argv.includes('--notification-icon-only');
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
   * `background` is any CSS background and `shadow` a CSS filter for the box.
   * Without `svg` the image is only the background.
   */
  async function shot(file, svg, { width, height = width, scale = 1, box, background, shadow }) {
    const [left, top, side] = box || [0, 0, width];
    const boxHeight = box ? side : height;
    const page = await pageAt(scale);
    await page.setViewportSize({ width: Math.ceil(width), height: Math.ceil(height) });
    const filter = shadow ? `;filter:${shadow}` : '';
    const art = svg
      ? `<div style="position:absolute;left:${left}px;top:${top}px;width:${side}px;height:${boxHeight}px${filter}">${svg}</div>`
      : '';
    await page.setContent(
      '<html><body style="margin:0;background:transparent">' +
        `<div style="position:relative;width:${width}px;height:${height}px;overflow:hidden;` +
        `background:${background || 'transparent'}">${art}</div></body></html>`,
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
  // Small icon of the notifications: the petals and the hands in white;
  // the light outlines between the petals and the dial stay clear, so the
  // flower and the clock still read at 24 dp. Android uses only the alpha.
  for (const [density, scale] of NOTIFICATION_ICON_DENSITIES) {
    const file = `${NOTIFICATION_ICON_DIR}/drawable-${density}/ic_stat_horelia.png`;
    await shot(file, full, { width: 24, scale, box: tight(24, 1) });
    const page = await pageAt(scale);
    const target = path.join(ROOT, file);
    const white = await page.evaluate(async (png) => {
      const image = new Image();
      image.src = `data:image/png;base64,${png}`;
      await image.decode();
      const canvas = document.createElement('canvas');
      canvas.width = image.naturalWidth;
      canvas.height = image.naturalHeight;
      const context = canvas.getContext('2d');
      context.drawImage(image, 0, 0);
      const pixels = context.getImageData(0, 0, canvas.width, canvas.height);
      const data = pixels.data;
      for (let i = 0; i < data.length; i += 4) {
        const light = (0.2126 * data[i] + 0.7152 * data[i + 1] + 0.0722 * data[i + 2]) / 255;
        // Clear from 0.92 up, solid below 0.84, a soft edge between.
        const keep = Math.min(1, Math.max(0, (0.92 - light) / 0.08));
        data[i] = 255;
        data[i + 1] = 255;
        data[i + 2] = 255;
        data[i + 3] = Math.round(data[i + 3] * keep);
      }
      context.putImageData(pixels, 0, 0);
      return canvas.toDataURL('image/png').split(',')[1];
    }, fs.readFileSync(target).toString('base64'));
    fs.writeFileSync(target, Buffer.from(white, 'base64'));
  }
  if (notificationIconOnly) {
    await browser.close();
    return;
  }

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
  const iconShadow = (tile) =>
    `drop-shadow(0 ${tile * ICON_SHADOW.dy}px ${tile * ICON_SHADOW.blur}px ${ICON_SHADOW.color})`;
  // iPhone, old Android and the web: the whole image is the tile.
  await shot('apps/cliente/branding/app_icon.png', full, {
    width: 1024,
    box: centred(1024, 1024 * ICON_SYMBOL_SHARE),
    background: iconBackground(1),
    shadow: iconShadow(1024),
  });
  // Android adaptive icon, in two layers. The generator insets the foreground,
  // so its tile is the visible 72 dp over what is left of the 108 dp canvas.
  const foregroundTile = (1024 * ADAPTIVE_VISIBLE) / adaptiveForegroundShare();
  await shot('apps/cliente/branding/app_icon_foreground.png', full, {
    width: 1024,
    box: centred(1024, foregroundTile * ICON_SYMBOL_SHARE),
    shadow: iconShadow(foregroundTile),
  });
  await shot('apps/cliente/branding/app_icon_background.png', null, {
    width: 1024,
    background: iconBackground(ADAPTIVE_VISIBLE),
  });
  // System splash: only the off-white, with no symbol, so nothing still shows
  // before the Flutter splash, which plays its whole entrance from its first
  // frame. The splash generator gets a transparent image: Android 12+ always
  // shows an icon in the middle of its splash (else the launcher icon), on a
  // 288 dp canvas (4x), and without an image the iPhone gets a black dot.
  await shot('apps/cliente/branding/splash_blank.png', null, { width: 1152 });

  await browser.close();
}

main().catch((error) => {
  console.error(error.message || error);
  process.exit(1);
});
