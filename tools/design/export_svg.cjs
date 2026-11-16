#!/usr/bin/env node
/*
 * Exports the V2 design boards as editable SVG (real text, vectors, images) for Figma.
 *
 * Usage: node tools/design/export_svg.cjs [renderDir] [outDir] [name-prefix ...]
 *   renderDir  output of render_v2.cjs, with .html/ and manifest.json (default build/design/v2)
 *   outDir     where the SVGs go                                   (default build/design/figma)
 *
 * Writes one SVG per board, a PNG of each SVG (to compare with the render) and
 * meta.json: per board, the font of every text in order, letter spacing, and
 * the shadows and rings that SVG cannot carry. The Figma import uses meta.json
 * to switch the imported text to the product fonts and to add those effects.
 *
 * Needs: playwright, the dom-to-svg browser bundle (`npm run bundle` in this
 * folder writes .cache/dom-to-svg.js) and ImageMagick (`convert`, `identify`)
 * to crop the photos the way object-fit does.
 */
const fs = require('fs');
const path = require('path');
const { execFileSync } = require('child_process');
const { chromium } = require('playwright');

const ROOT = path.resolve(__dirname, '..', '..');
const BUNDLE = path.join(__dirname, '.cache', 'dom-to-svg.js');

/* ---------- runs in the page: fix what dom-to-svg cannot read ---------- */
function prepare() {
  const root = document.body.firstElementChild;
  const rootRect = root.getBoundingClientRect();
  const isInnerSvg = (el) => el instanceof SVGElement && el.tagName.toLowerCase() !== 'svg';

  // Form fields keep their text outside the DOM: swap each one for a box with real text.
  for (const el of [...root.querySelectorAll('input, textarea')]) {
    const cs = getComputedStyle(el);
    const rect = el.getBoundingClientRect();
    const shown = el.value || el.placeholder || '';
    const color = el.value ? cs.color : getComputedStyle(el, '::placeholder').color;
    const box = document.createElement('div');
    const copy = ['fontFamily', 'fontSize', 'fontWeight', 'lineHeight', 'letterSpacing', 'textAlign',
      'paddingTop', 'paddingRight', 'paddingBottom', 'paddingLeft',
      'marginTop', 'marginRight', 'marginBottom', 'marginLeft',
      'borderTopWidth', 'borderRightWidth', 'borderBottomWidth', 'borderLeftWidth',
      'borderTopStyle', 'borderRightStyle', 'borderBottomStyle', 'borderLeftStyle',
      'borderTopColor', 'borderRightColor', 'borderBottomColor', 'borderLeftColor',
      'borderTopLeftRadius', 'borderTopRightRadius', 'borderBottomRightRadius', 'borderBottomLeftRadius',
      'backgroundColor', 'boxShadow'];
    for (const prop of copy) box.style[prop] = cs[prop];
    const single = el.tagName === 'INPUT';
    Object.assign(box.style, {
      boxSizing: 'border-box',
      width: `${rect.width}px`,
      height: `${rect.height}px`,
      flex: 'none',
      color,
      overflow: 'hidden',
      whiteSpace: single ? 'nowrap' : 'normal',
      display: single ? 'flex' : 'block',
      alignItems: 'center',
      justifyContent: cs.textAlign === 'center' ? 'center' : 'flex-start',
    });
    box.textContent = shown;
    el.replaceWith(box);
  }
  const all = [root, ...root.querySelectorAll('*')].filter((el) => !isInnerSvg(el));

  // Ellipsis is painted by the browser only: write the truncated text for real.
  for (const el of all) {
    const cs = getComputedStyle(el);
    if (cs.textOverflow !== 'ellipsis' || cs.overflowX === 'visible') continue;
    if (el.scrollWidth <= el.clientWidth) continue;
    const walker = document.createTreeWalker(el, NodeFilter.SHOW_TEXT);
    const nodes = [];
    while (walker.nextNode()) nodes.push(walker.currentNode);
    el.style.textOverflow = 'clip';
    let done = false;
    for (let i = nodes.length - 1; i >= 0 && !done; i -= 1) {
      const node = nodes[i];
      while (node.data.length > 0) {
        const kept = node.data.slice(0, -1);
        node.data = `${kept.replace(/\s+$/, '')}…`;
        if (el.scrollWidth <= el.clientWidth) { done = true; break; }
        node.data = kept;
      }
    }
  }

  // A thick top border on a rounded box is drawn as a straight line: hide it, redraw it as a shape.
  const caps = new Map();
  for (const el of all) {
    const cs = getComputedStyle(el);
    const top = parseFloat(cs.borderTopWidth);
    if (top >= 3 && parseFloat(cs.borderTopLeftRadius) > 0 && parseFloat(cs.borderLeftWidth) === 0) {
      caps.set(el, { bw: top, color: cs.borderTopColor });
      el.style.borderTopColor = 'transparent';
    }
  }

  // Transforms: convert the untransformed box, re-apply the matrix on the SVG group.
  const transforms = new Map();
  for (const el of all) {
    const cs = getComputedStyle(el);
    if (cs.transform && cs.transform !== 'none') {
      const m = cs.transform.match(/matrix\(([^)]+)\)/);
      if (m) transforms.set(el, { m: m[1].split(',').map(Number), origin: cs.transformOrigin.split(' ').map(parseFloat) });
    }
  }
  for (const el of transforms.keys()) el.style.transform = 'none';

  const px = (value, size) => {
    const first = String(value).split(' ')[0];
    const n = parseFloat(first) || 0;
    return first.endsWith('%') ? (size * n) / 100 : n;
  };
  const parseColor = (text) => {
    const m = text.match(/rgba?\(([^)]+)\)/);
    const parts = m[1].split(',').map((p) => parseFloat(p));
    return { r: parts[0], g: parts[1], b: parts[2], a: parts.length > 3 ? parts[3] : 1 };
  };

  const fx = [];
  for (const el of all) {
    const cs = getComputedStyle(el);
    const entry = {};
    if (cs.boxShadow && cs.boxShadow !== 'none') {
      entry.sh = [];
      const re = /(rgba?\([^)]+\))\s+(-?[\d.]+)px\s+(-?[\d.]+)px\s+(-?[\d.]+)px\s+(-?[\d.]+)px(\s+inset)?/g;
      let m;
      while ((m = re.exec(cs.boxShadow))) {
        const c = parseColor(m[1]);
        if (c.a === 0) continue;
        entry.sh.push({ c, x: +m[2], y: +m[3], blur: +m[4], spread: +m[5], inset: Boolean(m[6]) });
      }
      if (!entry.sh.length) delete entry.sh;
    }
    if (cs.backgroundImage.includes('gradient(')) {
      entry.grad = { css: cs.backgroundImage, size: cs.backgroundSize, pos: cs.backgroundPosition };
      el.style.backgroundImage = 'none';
    }
    if (transforms.has(el)) entry.tf = transforms.get(el);
    if (caps.has(el)) entry.cap = caps.get(el);
    const radii = [cs.borderTopLeftRadius, cs.borderTopRightRadius, cs.borderBottomRightRadius, cs.borderBottomLeftRadius];
    const rounded = radii.some((v) => parseFloat(v) > 0);
    if (rounded && cs.overflowX !== 'visible') entry.clip = true;
    if (rounded && el.tagName === 'IMG') entry.img = parseFloat(cs.borderTopWidth) || 0;
    if (el.tagName === 'IMG' && cs.objectPosition !== '50% 50%') entry.pos = cs.objectPosition.split(' ').map((v) => parseFloat(v) / 100);
    if (rounded && new Set(radii).size > 1 && cs.backgroundColor !== 'rgba(0, 0, 0, 0)') entry.bg = true;
    const dashed = ['Top', 'Right', 'Bottom', 'Left'].filter((side) => cs[`border${side}Style`] === 'dashed' && parseFloat(cs[`border${side}Width`]) > 0);
    if (dashed.length && dashed.length < 4) entry.dash = parseFloat(cs[`border${dashed[0]}Width`]);
    if (!Object.keys(entry).length) continue;
    const r = el.getBoundingClientRect();
    entry.i = fx.length;
    entry.x = r.left - rootRect.left;
    entry.y = r.top - rootRect.top;
    entry.w = r.width;
    entry.h = r.height;
    const half = Math.min(r.width, r.height) / 2;
    entry.rad = [cs.borderTopLeftRadius, cs.borderTopRightRadius, cs.borderBottomRightRadius, cs.borderBottomLeftRadius]
      .map((v) => Math.min(px(v, r.width), half));
    el.id = `fx-${entry.i}-`;
    fx.push(entry);
  }
  return fx;
}

/* ---------- runs in the page: convert and repair the SVG ---------- */
async function convert(fx) {
  const root = document.body.firstElementChild;
  const doc = window.__elementToSVG(root);
  const svg = doc.documentElement;
  const NS = 'http://www.w3.org/2000/svg';
  const make = (tag, attrs) => {
    const el = doc.createElementNS(NS, tag);
    for (const [k, v] of Object.entries(attrs)) el.setAttribute(k, String(v));
    return el;
  };
  const round = (n) => Math.round(n * 1000) / 1000;
  const groupOf = (i) => svg.querySelector(`[id^="fx-${i}-"]`);

  const roundedPath = (x, y, w, h, [tl, tr, br, bl]) => [
    `M${round(x + tl)} ${round(y)}`, `H${round(x + w - tr)}`,
    tr ? `A${round(tr)} ${round(tr)} 0 0 1 ${round(x + w)} ${round(y + tr)}` : '',
    `V${round(y + h - br)}`,
    br ? `A${round(br)} ${round(br)} 0 0 1 ${round(x + w - br)} ${round(y + h)}` : '',
    `H${round(x + bl)}`,
    bl ? `A${round(bl)} ${round(bl)} 0 0 1 ${round(x)} ${round(y + h - bl)}` : '',
    `V${round(y + tl)}`,
    tl ? `A${round(tl)} ${round(tl)} 0 0 1 ${round(x + tl)} ${round(y)}` : '',
    'Z',
  ].join('');

  const splitTop = (text) => {
    const parts = [];
    let depth = 0;
    let current = '';
    for (const ch of text) {
      if (ch === '(') depth += 1;
      if (ch === ')') depth -= 1;
      if (ch === ',' && depth === 0) { parts.push(current.trim()); current = ''; } else current += ch;
    }
    if (current.trim()) parts.push(current.trim());
    return parts;
  };
  const parseStops = (parts) => {
    const stops = parts.map((part) => {
      const color = part.match(/rgba?\(([^)]+)\)/)[1].split(',').map((p) => parseFloat(p));
      const pos = part.replace(/rgba?\([^)]+\)/, '').trim();
      return { r: color[0], g: color[1], b: color[2], a: color.length > 3 ? color[3] : 1, pos: pos ? parseFloat(pos) : null };
    });
    if (stops[0].pos === null) stops[0].pos = 0;
    if (stops[stops.length - 1].pos === null) stops[stops.length - 1].pos = 100;
    for (let i = 1; i < stops.length - 1; i += 1) {
      if (stops[i].pos !== null) continue;
      let j = i + 1;
      while (stops[j].pos === null) j += 1;
      const from = stops[i - 1].pos;
      stops[i].pos = from + (stops[j].pos - from) / (j - i + 1);
    }
    return stops;
  };

  // Gradients, with the real direction, size and alpha.
  for (const entry of fx) {
    if (!entry.grad) continue;
    const group = groupOf(entry.i);
    if (!group) continue;
    const css = entry.grad.css;
    const inner = css.slice(css.indexOf('(') + 1, css.lastIndexOf(')'));
    const parts = splitTop(inner);
    const hasConfig = !/^rgba?\(/.test(parts[0]);
    const config = hasConfig ? parts.shift() : '';
    const stops = parseStops(parts);
    const size = entry.grad.size.split(' ');
    const sized = (value, full) => (!value || value === 'auto' ? full : value.endsWith('%') ? (full * parseFloat(value)) / 100 : parseFloat(value));
    const W = sized(size[0], entry.w);
    const H = sized(size[1] || size[0], entry.h);
    const id = `grad-${entry.i}`;
    let gradient;
    if (css.startsWith('radial-gradient')) {
      gradient = make('radialGradient', {
        id, gradientUnits: 'userSpaceOnUse', cx: 0, cy: 0, r: 1,
        gradientTransform: `translate(${round(entry.x + W / 2)} ${round(entry.y + H / 2)}) scale(${round(W / 2)} ${round(H / 2)})`,
      });
    } else {
      const angle = config.endsWith('deg') ? parseFloat(config) : 180;
      const rad = (angle * Math.PI) / 180;
      const dx = Math.sin(rad);
      const dy = -Math.cos(rad);
      const length = Math.abs(W * dx) + Math.abs(H * dy);
      const cx = entry.x + W / 2;
      const cy = entry.y + H / 2;
      gradient = make('linearGradient', {
        id, gradientUnits: 'userSpaceOnUse',
        x1: round(cx - (dx * length) / 2), y1: round(cy - (dy * length) / 2),
        x2: round(cx + (dx * length) / 2), y2: round(cy + (dy * length) / 2),
      });
    }
    for (const stop of stops) {
      gradient.appendChild(make('stop', { offset: `${round(stop.pos)}%`, 'stop-color': `rgb(${stop.r},${stop.g},${stop.b})`, 'stop-opacity': stop.a }));
    }
    const shape = make('path', { d: roundedPath(entry.x, entry.y, entry.w, entry.h, entry.rad), fill: `url(#${id})` });
    const layer = group.querySelector(':scope > g[data-stacking-layer="rootBackgroundAndBorders"]') || group;
    const background = layer.querySelector(':scope > rect');
    if (background) background.after(gradient, shape);
    else layer.prepend(gradient, shape);
  }

  // Rounded shapes dom-to-svg draws square: clip masks, photos, uneven corners, top caps, dashes.
  for (const entry of fx) {
    const group = groupOf(entry.i);
    if (!group) continue;
    const layer = group.querySelector(':scope > g[data-stacking-layer="rootBackgroundAndBorders"]') || group;
    if (entry.clip) {
      const rect = group.querySelector(':scope > mask > rect');
      if (rect) {
        const x = parseFloat(rect.getAttribute('x'));
        const y = parseFloat(rect.getAttribute('y'));
        const w = parseFloat(rect.getAttribute('width'));
        const h = parseFloat(rect.getAttribute('height'));
        const inset = Math.max(0, (entry.w - w) / 2);
        const mask = rect.parentNode;
        rect.replaceWith(make('path', { d: roundedPath(x, y, w, h, entry.rad.map((r) => Math.max(0, r - inset))), fill: '#ffffff' }));
        for (const extra of [...mask.querySelectorAll(':scope > rect')]) extra.remove();
      }
    }
    if (entry.img !== undefined) {
      const image = group.querySelector('image');
      if (image) {
        const x = parseFloat(image.getAttribute('x'));
        const y = parseFloat(image.getAttribute('y'));
        const w = parseFloat(image.getAttribute('width'));
        const h = parseFloat(image.getAttribute('height'));
        const clip = make('clipPath', { id: `clip-${entry.i}` });
        clip.appendChild(make('path', { d: roundedPath(x, y, w, h, entry.rad.map((r) => Math.max(0, r - entry.img))) }));
        image.before(clip);
        image.setAttribute('clip-path', `url(#clip-${entry.i})`);
      }
    }
    if (entry.pos) {
      const image = group.querySelector('image');
      if (image) image.setAttribute('data-pos', entry.pos.join(' '));
    }
    if (entry.bg) {
      const rect = layer.querySelector(':scope > rect');
      if (rect) {
        rect.replaceWith(make('path', { d: roundedPath(entry.x, entry.y, entry.w, entry.h, entry.rad), fill: rect.getAttribute('fill') }));
      }
    }
    if (entry.cap) {
      const { x, y, w } = entry;
      const R = entry.rad[0];
      const inner = Math.max(0, R - entry.cap.bw);
      const d = [
        `M${round(x)} ${round(y + R)}`, `A${round(R)} ${round(R)} 0 0 1 ${round(x + R)} ${round(y)}`,
        `H${round(x + w - R)}`, `A${round(R)} ${round(R)} 0 0 1 ${round(x + w)} ${round(y + R)}`,
        `A${round(R)} ${round(inner)} 0 0 0 ${round(x + w - R)} ${round(y + entry.cap.bw)}`,
        `H${round(x + R)}`, `A${round(R)} ${round(inner)} 0 0 0 ${round(x)} ${round(y + R)}`, 'Z',
      ].join('');
      layer.appendChild(make('path', { d, fill: entry.cap.color }));
    }
    if (entry.dash) {
      for (const line of layer.querySelectorAll(':scope > line')) {
        if (!line.getAttribute('stroke-dasharray')) line.setAttribute('stroke-dasharray', `${entry.dash * 2} ${entry.dash * 2}`);
      }
    }
  }

  // Transforms, around the element's own origin.
  for (const entry of fx) {
    if (!entry.tf) continue;
    const group = groupOf(entry.i);
    if (!group) continue;
    const [a, b, c, d, e, f] = entry.tf.m;
    const ox = entry.x + entry.tf.origin[0];
    const oy = entry.y + entry.tf.origin[1];
    const te = ox - a * ox - c * oy + e;
    const tf = oy - b * ox - d * oy + f;
    group.setAttribute('transform', `matrix(${[a, b, c, d, te, tf].map(round).join(' ')})`);
  }

  // Text: one element per line, alphabetic baseline, a single font family.
  const canvas = document.createElement('canvas').getContext('2d');
  const texts = [];
  // Descent of each product font, as a fraction of the font size (hhea table).
  const DESCENT = { Montserrat: 0.251, 'Playfair Display': 0.251 };
  for (const text of [...svg.querySelectorAll('text')]) {
    const stack = text.getAttribute('font-family') || '';
    const first = stack.split(',')[0].replace(/["']/g, '').trim();
    const size = parseFloat(text.getAttribute('font-size'));
    const weight = text.getAttribute('font-weight') || '400';
    let family = first;
    let descent;
    if (DESCENT[first] !== undefined) {
      descent = DESCENT[first] * size;
    } else {
      // Token names use the system monospace: measure what the page really drew.
      canvas.font = `${weight} ${size}px ${stack}`;
      descent = canvas.measureText('Hg').fontBoundingBoxDescent;
      family = 'Roboto Mono';
    }
    text.setAttribute('font-family', family);
    text.removeAttribute('dominant-baseline');
    const spacing = parseFloat(text.getAttribute('letter-spacing')) || 0;
    const spans = [...text.querySelectorAll('tspan')];
    for (const span of spans) {
      span.removeAttribute('textLength');
      span.removeAttribute('lengthAdjust');
      const baseline = parseFloat(span.getAttribute('y')) - descent;
      span.setAttribute('y', round(baseline));
      let target = text;
      if (spans.length > 1) {
        target = text.cloneNode(false);
        target.appendChild(span);
        text.before(target);
      }
      texts.push({
        f: family === 'Playfair Display' ? 'P' : family === 'Montserrat' ? 'M' : 'C',
        w: Math.round(Number(weight) / 100),
        s: size,
        ls: spacing,
        x: round(parseFloat(span.getAttribute('x'))),
        y: round(baseline),
        t: span.textContent,
      });
    }
    if (spans.length > 1) text.remove();
  }

  // Links carry local paths and mean nothing in a design file.
  for (const link of [...svg.querySelectorAll('a')]) {
    const group = doc.createElementNS(NS, 'g');
    for (const attr of [...link.attributes]) {
      if (!attr.name.endsWith('href')) group.setAttribute(attr.name, attr.value);
    }
    while (link.firstChild) group.appendChild(link.firstChild);
    link.replaceWith(group);
  }
  for (const node of [...svg.childNodes]) {
    if (node.nodeType === Node.COMMENT_NODE) node.remove();
  }
  // rgba() is not valid in SVG 1.1 paint attributes: split it into colour and opacity.
  for (const el of svg.querySelectorAll('[fill^="rgba"], [stroke^="rgba"]')) {
    for (const attr of ['fill', 'stroke']) {
      const value = el.getAttribute(attr);
      if (!value || !value.startsWith('rgba')) continue;
      const parts = value.slice(value.indexOf('(') + 1, value.lastIndexOf(')')).split(',').map((p) => parseFloat(p));
      el.setAttribute(attr, `rgb(${parts[0]},${parts[1]},${parts[2]})`);
      el.setAttribute(`${attr}-opacity`, parts[3]);
    }
  }
  for (const style of [...svg.querySelectorAll('style')]) style.remove();

  return { svg: new XMLSerializer().serializeToString(doc), texts };
}

/* ---------- Node side ---------- */
const imageCache = new Map();
function inlineImages(svg) {
  return svg.replace(/<image\b[^>]*>/g, (tag) => {
    const href = /xlink:href="file:\/\/([^"]+)"/.exec(tag);
    if (!href) return tag;
    const file = decodeURI(href[1]);
    const width = Math.max(1, Math.ceil(parseFloat(/\swidth="([^"]+)"/.exec(tag)[1]) * 2));
    const height = Math.max(1, Math.ceil(parseFloat(/\sheight="([^"]+)"/.exec(tag)[1]) * 2));
    const pos = /\sdata-pos="([^"]+)"/.exec(tag);
    const [px, py] = pos ? pos[1].split(' ').map(Number) : [0.5, 0.5];
    const key = `${file}|${width}x${height}|${px},${py}`;
    if (!imageCache.has(key)) {
      const png = file.toLowerCase().endsWith('.png');
      let args;
      if (png) {
        args = [file, '-resize', `${width}x${height}`, 'PNG:-'];
      } else {
        // object-fit: cover with the element's object-position.
        const [w, h] = execFileSync('identify', ['-format', '%w %h', file]).toString().split(' ').map(Number);
        const scale = Math.max(width / w, height / h);
        const sw = Math.max(width, Math.round(w * scale));
        const sh = Math.max(height, Math.round(h * scale));
        const ox = Math.round((sw - width) * px);
        const oy = Math.round((sh - height) * py);
        args = [file, '-resize', `${sw}x${sh}!`, '-crop', `${width}x${height}+${ox}+${oy}`, '+repage', '-quality', '88', 'JPG:-'];
      }
      const data = execFileSync('convert', args, { maxBuffer: 64 * 1024 * 1024 });
      imageCache.set(key, `data:image/${png ? 'png' : 'jpeg'};base64,${data.toString('base64')}`);
    }
    return tag
      .replace(/xlink:href="[^"]+"/, `xlink:href="${imageCache.get(key)}" preserveAspectRatio="none"`);
  });
}

async function main() {
  const args = process.argv.slice(2);
  const renderDir = path.resolve(args[0] || path.join(ROOT, 'build/design/v2'));
  const outDir = path.resolve(args[1] || path.join(ROOT, 'build/design/figma'));
  const names = args.slice(2);
  if (!fs.existsSync(BUNDLE)) throw new Error('Missing .cache/dom-to-svg.js: run `npm run bundle` in tools/design first.');
  if (!fs.existsSync(path.join(renderDir, 'manifest.json'))) throw new Error(`No manifest.json in ${renderDir}: run render_v2.cjs first.`);
  const htmlDir = path.join(renderDir, '.html');
  fs.mkdirSync(outDir, { recursive: true });
  const manifest = JSON.parse(fs.readFileSync(path.join(renderDir, 'manifest.json'), 'utf8'))
    .filter((board) => !names.length || names.some((name) => board.name.startsWith(name)));

  const browser = await chromium.launch();
  const context = await browser.newContext({ deviceScaleFactor: 1, reducedMotion: 'reduce' });
  const meta = [];
  for (const board of manifest) {
    const page = await context.newPage();
    await page.setViewportSize({ width: board.w, height: board.h });
    await page.goto(`file://${path.join(htmlDir, `${board.name}.html`)}`);
    await page.waitForLoadState('networkidle').catch(() => {});
    await page.evaluate(() => document.fonts.ready);
    await page.addScriptTag({ path: BUNDLE });
    const fx = await page.evaluate(prepare);
    const result = await page.evaluate(convert, fx);
    await page.close();

    const svg = inlineImages(result.svg);
    if (/file:\/\//.test(svg)) throw new Error(`${board.name}: local path left in the SVG`);
    fs.writeFileSync(path.join(outDir, `${board.name}.svg`), svg);

    const check = await browser.newPage({ viewport: { width: board.w, height: board.h }, deviceScaleFactor: 1 });
    await check.goto(`file://${path.join(outDir, `${board.name}.svg`)}`);
    await check.waitForTimeout(250);
    await check.screenshot({ path: path.join(outDir, `${board.name}.svg.png`) });
    await check.close();

    meta.push({
      name: board.name, title: board.title, page: board.page, pageName: board.pageName,
      x: board.x, y: board.y, w: board.w, h: board.h,
      bytes: svg.length,
      texts: result.texts,
      fx: fx.filter((entry) => entry.sh).map((entry) => ({
        i: entry.i, x: entry.x, y: entry.y, w: entry.w, h: entry.h, rad: entry.rad, sh: entry.sh,
      })),
    });
    console.log(`${board.name}: ${Math.round(svg.length / 1024)} KB, ${result.texts.length} texts, ${fx.length} tagged`);
  }
  await browser.close();
  fs.writeFileSync(path.join(outDir, 'meta.json'), JSON.stringify(meta));
}

main().catch((error) => {
  console.error(error);
  process.exit(1);
});
