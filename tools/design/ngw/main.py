"""Generate every NGW-06..17 board and register them in canvas.json (page v2N).

Usage, from the repository root: python3 tools/design/ngw/main.py

The .dc.html files it writes are the source of truth; this script only helps draw new
boards in the same pattern (salon shell, top bar, sheets, states). Running it again
rewrites the spec 009 boards and their canvas.json lines, and nothing else.
"""
import sys

sys.dont_write_bytecode = True

import json  # noqa: E402
import re  # noqa: E402
import common  # noqa: E402
import importlib  # noqa: E402

MODULES = ['s06_07', 's08_16', 's09_10', 's11_13', 's14_15_17']
GROUP_TITLES = {
    '06': 'NGW-06 Casca do salão (spec 009)',
    '07': 'NGW-07 Serviços (spec 009)',
    '08': 'NGW-08 Serviço: criar e editar (spec 009)',
    '16': 'NGW-16 Folha "O que muda" (spec 009)',
    '09': 'NGW-09 Equipe (spec 009)',
    '10': 'NGW-10 Profissional (spec 009)',
    '11': 'NGW-11 Horários do salão (spec 009)',
    '12': 'NGW-12 Folgas e ausências (spec 009)',
    '13': 'NGW-13 Regras de agendamento (spec 009)',
    '14': 'NGW-14 Identidade e perfil público (spec 009)',
    '15': 'NGW-15 Fotos (spec 009)',
    '17': 'NGW-17 Para decidir (spec 009, escolha P1-B)',
}
ORDER = ['06', '16', '07', '08', '09', '10', '11', '12', '13', '14', '15', '17']
NOTES = {}

for m in MODULES:
    try:
        mod = importlib.import_module(m)
    except ModuleNotFoundError:
        continue
    for fn in sorted(n for n in dir(mod) if re.fullmatch(r'ngw\d\d', n)):
        getattr(mod, fn)()
    NOTES.update(getattr(mod, 'NOTES', {}))

path = common.OUT + '/canvas.json'
orig = open(path).read()
# Idempotent: drop the boards and notes this script wrote before, then write them again.
is_ours = re.compile(r'^  "(V2-NGW-(0[6-9]|1[0-7])-[^"]*|[ts]_v2N_009_\d\d)"')
kept = [ln for ln in orig.split('\n') if not is_ours.match(ln)]
orig = '\n'.join(kept)

by_group = {}
for name, title, w, h in common.BOARDS:
    g = re.match(r'V2-NGW-(\d\d)-', name).group(1)
    by_group.setdefault(g, []).append((name, title, w, h))

j = lambda o: json.dumps(o, ensure_ascii=False)
board_lines, note_lines, order_lines = [], [], []
y = 5300
for g in ORDER:
    boards = by_group.get(g, [])
    if not boards:
        continue
    note_lines.append(f'  "t_v2N_009_{g}": ' + j({'x': 0, 'y': y - 140, 'text': GROUP_TITLES[g], 'kind': 'title1', 'maxW': 5400, 'page': 'v2N'}))
    x = 0
    row_h = 0
    for name, title, w, h in boards:
        if x + w > 5500:
            x = 0
            y += row_h + 100
            row_h = 0
        board_lines.append(f'  "{name}": ' + j({'x': x, 'y': y, 'w': w, 'h': h, 'title': title, 'page': 'v2N'}))
        order_lines.append(f'  "{name}"')
        x += w + 80
        row_h = max(row_h, h)
    if g in NOTES:
        note_lines.append(f'  "s_v2N_009_{g}": ' + j({'x': x, 'y': y, 'text': NOTES[g], 'w': 380, 'page': 'v2N', 'fill': 'pink'}))
    y += row_h + 240

lines = orig.split('\n')
out = []
for ln in lines:
    if ln.startswith('  "V2-NGW-05-Profissional-celular.dc.html": {') or ln.startswith('  "V2-NGW-05-Profissional-celular.dc.html"') and not ln.endswith('{') and ':' not in ln:
        more = ln.endswith(',')
        out.append(ln if more else ln + ',')
        out.append(',\n'.join(board_lines if ': {' in ln else order_lines) + (',' if more else ''))
    elif ln.startswith('  "s_v2N_007": '):
        out.append(ln if ln.endswith(',') else ln + ',')
        out.append(',\n'.join(note_lines) + (',' if ln.endswith(',') else ''))
    else:
        out.append(ln)
txt = '\n'.join(out)
txt = re.sub(r',\n(\s*[}\]])', r'\n\1', txt)
json.loads(txt)
open(path, 'w').write(txt)
print(len(common.BOARDS), 'boards')
