#!/usr/bin/env node
/*
 * Turns the V2 app boards (docs/design/fontes/claude-design-v2/*.dc.html) into
 * standalone pages under ./screens, so the site prototype can show the real
 * app screens inside its phone and browser frames.
 *
 * Canvas assets (/_blob/<id>) are rewritten to relative paths into
 * docs/design/kit, using the same assets.json map as tools/design/render_v2.cjs.
 *
 * Usage: node docs/design/fontes/site/build_screens.cjs
 */
const fs = require('fs');
const path = require('path');

const SITE = __dirname;
const SRC = path.resolve(SITE, '..', 'claude-design-v2');
const OUT = path.join(SITE, 'screens');
const KIT_FROM_OUT = '../../../kit/';

const SCREENS = {
  inicio: 'V2-CLI-10-Inicio',
  descobrir: 'V2-CLI-12-Descobrir',
  mapa: 'V2-CLI-16-Descobrir-mapa',
  lugar: 'V2-CLI-20-Lugar-Servicos',
  servicos: 'V2-CLI-20-Lugar-Servicos-selecao',
  equipe: 'V2-CLI-22-Lugar-Equipe',
  avaliacoes: 'V2-CLI-24-Lugar-Avaliacoes',
  sobre: 'V2-CLI-25-Lugar-Sobre',
  profissional: 'V2-CLI-30-Profissional',
  horario: 'V2-CLI-31-Data-horario',
  revisao: 'V2-CLI-33-Revisao',
  marcado: 'V2-CLI-35-Horario-marcado',
  agendamentos: 'V2-CLI-40-Agendamentos',
  lembrete: 'V2-CLI-46-Lembrete',
  'agenda-dia': 'V2-NGW-03-Agenda-dia',
  'agenda-semana': 'V2-NGW-03-Agenda-semana',
  'agenda-celular': 'V2-NGW-03-Agenda-celular',
  detalhe: 'V2-NGW-04-Detalhe',
};

const assets = JSON.parse(fs.readFileSync(path.join(SRC, 'assets.json'), 'utf8'));
fs.mkdirSync(OUT, { recursive: true });

for (const [slug, board] of Object.entries(SCREENS)) {
  const source = fs.readFileSync(path.join(SRC, `${board}.dc.html`), 'utf8');
  const helmet = /<helmet>([\s\S]*?)<\/helmet>/.exec(source);
  const body = /<\/helmet>([\s\S]*?)<\/x-dc>/.exec(source);
  if (!helmet || !body) throw new Error(`${board}: not a design canvas source`);
  const missing = new Set();
  const html = body[1].replace(/\/_blob\/([0-9a-f]{30,32})/g, (match, id) => {
    if (!assets[id]) {
      missing.add(id);
      return match;
    }
    return KIT_FROM_OUT + assets[id];
  });
  const page = `<!doctype html><html lang="pt-BR"><head><meta charset="utf-8"><meta name="robots" content="noindex">${helmet[1]}<style>html,body{overflow:hidden;background:transparent}::-webkit-scrollbar{display:none}a{pointer-events:none}</style></head><body>${html}</body></html>`;
  fs.writeFileSync(path.join(OUT, `${slug}.html`), page);
  console.log(`${slug.padEnd(15)} <- ${board}${missing.size ? `  (missing: ${[...missing].join(', ')})` : ''}`);
}
