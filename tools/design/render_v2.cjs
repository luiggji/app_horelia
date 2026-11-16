#!/usr/bin/env node
/*
 * Renders the V2 design sources (*.dc.html) to PNG with a headless Chromium.
 *
 * The sources reference canvas assets as /_blob/<id>; assets.json maps each id
 * to a file in docs/design/kit so the screens render offline from the repo.
 * Fonts still come from Google Fonts, so the first run needs network access.
 *
 * Usage:
 *   node tools/design/render_v2.cjs [options] [name-prefix ...]
 *
 * Options (default paths are relative to the repository root):
 *   --src DIR      design sources        (default docs/design/fontes/claude-design-v2)
 *   --kit DIR      local assets          (default docs/design/kit)
 *   --out DIR      output directory      (default build/design/v2)
 *   --scale N      device scale factor   (default 1: 390 x 844 reference images)
 *   --max-px N     split boards taller than N output pixels into tiles (default 0: never)
 *
 * Examples:
 *   node tools/design/render_v2.cjs                      # every board, 1x
 *   node tools/design/render_v2.cjs V2-CLI-3             # only the booking flow
 *   node tools/design/render_v2.cjs --scale 2 --max-px 4096
 *
 * Output: one PNG per board (or per tile) plus manifest.json with the name,
 * page, position and size of each board, taken from canvas.json. Two problems
 * are reported: a root element whose size differs from the frame declared in
 * canvas.json, and a design system sheet whose content is taller than its frame
 * (phone screens are skipped there: they clip decoration and lists on purpose).
 *
 * Requires the `playwright` package and its Chromium browser.
 */
const fs = require('fs');
const path = require('path');
const { chromium } = require('playwright');

// Boards wider than a phone are design system sheets.
const PHONE_MAX_WIDTH = 500;

const ROOT = path.resolve(__dirname, '..', '..');

function parseArgs(argv) {
  const opts = {
    src: path.join(ROOT, 'docs/design/fontes/claude-design-v2'),
    kit: path.join(ROOT, 'docs/design/kit'),
    out: path.join(ROOT, 'build/design/v2'),
    scale: 1,
    maxPx: 0,
    names: [],
  };
  for (let i = 0; i < argv.length; i += 1) {
    const arg = argv[i];
    if (arg === '--src') opts.src = argv[(i += 1)];
    else if (arg === '--kit') opts.kit = argv[(i += 1)];
    else if (arg === '--out') opts.out = argv[(i += 1)];
    else if (arg === '--scale') opts.scale = Number(argv[(i += 1)]);
    else if (arg === '--max-px') opts.maxPx = Number(argv[(i += 1)]);
    else if (arg.startsWith('--')) throw new Error(`Unknown option: ${arg}`);
    else opts.names.push(arg);
  }
  return opts;
}

function toStandaloneHtml(source, kitDir, assets, missing) {
  const helmet = /<helmet>([\s\S]*?)<\/helmet>/.exec(source);
  const body = /<\/helmet>([\s\S]*?)<\/x-dc>/.exec(source);
  if (!helmet || !body) throw new Error('not a design canvas source');
  const withAssets = body[1].replace(/\/_blob\/([0-9a-f]{32})/g, (match, id) => {
    if (!assets[id]) {
      missing.add(id);
      return match;
    }
    return `file://${path.join(kitDir, assets[id])}`;
  });
  return `<!doctype html><html lang="pt-BR"><head><meta charset="utf-8">${helmet[1]}</head><body>${withAssets}</body></html>`;
}

function tilesFor(height, scale, maxPx) {
  if (!maxPx || height * scale <= maxPx) return [{ y: 0, h: height }];
  const count = Math.ceil((height * scale) / maxPx);
  const step = Math.ceil(height / count);
  const tiles = [];
  for (let y = 0; y < height; y += step) tiles.push({ y, h: Math.min(step, height - y) });
  return tiles;
}

async function main() {
  const opts = parseArgs(process.argv.slice(2));
  const src = path.resolve(opts.src);
  const kit = path.resolve(opts.kit);
  const out = path.resolve(opts.out);
  const htmlDir = path.join(out, '.html');
  fs.mkdirSync(htmlDir, { recursive: true });

  const canvas = JSON.parse(fs.readFileSync(path.join(src, 'canvas.json'), 'utf8'));
  const assets = JSON.parse(fs.readFileSync(path.join(src, 'assets.json'), 'utf8'));
  const pageNames = Object.fromEntries(canvas.pages.map((page) => [page.id, page.name]));

  const boards = canvas.order
    .filter((file) => fs.existsSync(path.join(src, file)))
    .filter((file) => !opts.names.length || opts.names.some((name) => file.startsWith(name)))
    .map((file) => ({ file, name: file.replace(/\.dc\.html$/, ''), ...canvas.boards[file] }));
  if (!boards.length) throw new Error('No board matches the given names.');

  const missing = new Set();
  const mismatched = [];
  const overflowing = [];
  const manifest = [];
  const browser = await chromium.launch();
  const context = await browser.newContext({ deviceScaleFactor: opts.scale, reducedMotion: 'reduce' });

  for (const board of boards) {
    const source = fs.readFileSync(path.join(src, board.file), 'utf8');
    const htmlPath = path.join(htmlDir, `${board.name}.html`);
    fs.writeFileSync(htmlPath, toStandaloneHtml(source, kit, assets, missing));

    const page = await context.newPage();
    await page.setViewportSize({ width: board.w, height: board.h });
    await page.goto(`file://${htmlPath}`);
    await page.waitForLoadState('networkidle').catch(() => {});
    await page.evaluate(() => document.fonts.ready);
    await page.waitForTimeout(200);

    const root = await page.evaluate(() => {
      const element = document.body.firstElementChild;
      return {
        w: element.offsetWidth,
        h: element.offsetHeight,
        contentH: element.scrollHeight,
      };
    });
    if (root.w !== board.w || root.h !== board.h) mismatched.push(`${board.name} (${root.w} x ${root.h})`);
    const isSheet = board.w > PHONE_MAX_WIDTH;
    if (isSheet && root.contentH > board.h) overflowing.push(`${board.name} (${root.contentH} tall)`);

    const tiles = tilesFor(board.h, opts.scale, opts.maxPx).map((tile, index, all) => {
      const file = all.length > 1 ? `${board.name}-${index + 1}.png` : `${board.name}.png`;
      return { ...tile, file };
    });
    for (const tile of tiles) {
      await page.screenshot({
        path: path.join(out, tile.file),
        clip: { x: 0, y: tile.y, width: board.w, height: tile.h },
      });
    }
    await page.close();

    manifest.push({
      name: board.name,
      title: board.title,
      page: board.page,
      pageName: pageNames[board.page],
      x: board.x,
      y: board.y,
      w: board.w,
      h: board.h,
      tiles,
    });
  }
  await browser.close();

  fs.writeFileSync(path.join(out, 'manifest.json'), `${JSON.stringify(manifest, null, 1)}\n`);
  console.log(`Rendered ${manifest.length} boards at ${opts.scale}x to ${path.relative(process.cwd(), out) || '.'}`);
  if (missing.size) console.log(`Assets missing from assets.json: ${[...missing].join(', ')}`);
  if (mismatched.length) console.log(`Root size differs from canvas.json: ${mismatched.join(', ')}`);
  if (overflowing.length) console.log(`Sheet content taller than its frame: ${overflowing.join(', ')}`);
  if (missing.size || mismatched.length || overflowing.length) process.exitCode = 1;
}

main().catch((error) => {
  console.error(error.message);
  process.exit(1);
});
