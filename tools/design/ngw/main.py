"""Generate the Negócios boards NGW-06..17 (spec 009) and NGW-20..27 (spec 008), plus the
client app board CLI-47 (spec 008), and register them in canvas.json (pages v2N and v2E).

Usage, from the repository root: python3 tools/design/ngw/main.py

The .dc.html files it writes are the source of truth; this script only helps draw new
boards in the same pattern (salon shell, top bar, sheets, states). Running it again
rewrites these boards and their canvas.json lines, and nothing else.
"""
import sys

sys.dont_write_bytecode = True

import json  # noqa: E402
import re  # noqa: E402
import common  # noqa: E402
import importlib  # noqa: E402

MODULES = ['s06_07', 's08_16', 's09_10', 's11_13', 's14_15_17', 's20_23', 's24_27', 'c47']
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
    '20': 'NGW-20 Marcar: cliente (spec 008)',
    '21': 'NGW-21 Marcar: serviços e profissional (spec 008)',
    '22': 'NGW-22 Marcar: dia, horário e encaixe (spec 008)',
    '23': 'NGW-23 Marcar: revisão (spec 008)',
    '24': 'NGW-24 Clientes (spec 008)',
    '25': 'NGW-25 Ficha da cliente (spec 008)',
    '26': 'NGW-26 Remarcar (spec 008)',
    '27': 'NGW-27 Diálogos da ficha (spec 008)',
    'C47': 'CLI-47 Juntar histórico (spec 008)',
}
ORDER = ['06', '16', '07', '08', '09', '10', '11', '12', '13', '14', '15', '17', '20', '21', '22', '23', '24', '25', '26', '27']
NOTES = {}

for m in MODULES:
    try:
        mod = importlib.import_module(m)
    except ModuleNotFoundError:
        continue
    for fn in sorted(n for n in dir(mod) if re.fullmatch(r'(ngw|cli)\d\d', n)):
        getattr(mod, fn)()
    NOTES.update(getattr(mod, 'NOTES', {}))

path = common.OUT + '/canvas.json'
orig = open(path).read()
# Idempotent: drop the boards and notes this script wrote before, then write them again.
is_ours = re.compile(r'^  "(V2-NGW-(0[6-9]|1[0-7]|2[0-7])-[^"]*|V2-CLI-47-[^"]*|[ts]_v2N_00[89]_\d\d|[ts]_v2E_008)"')
kept = [ln for ln in orig.split('\n') if not is_ours.match(ln)]
orig = '\n'.join(kept)

by_group = {}
cli_boards = [b for b in common.BOARDS if b[0].startswith('V2-CLI-')]
for name, title, w, h in common.BOARDS:
    if name.startswith('V2-CLI-'):
        continue
    g = re.match(r'V2-NGW-(\d\d)-', name).group(1)
    by_group.setdefault(g, []).append((name, title, w, h))

j = lambda o: json.dumps(o, ensure_ascii=False)
board_lines, note_lines, order_lines = [], [], []
y = 5300
for g in ORDER:
    boards = by_group.get(g, [])
    if not boards:
        continue
    spec = '008' if g >= '20' else '009'
    note_lines.append(f'  "t_v2N_{spec}_{g}": ' + j({'x': 0, 'y': y - 140, 'text': GROUP_TITLES[g], 'kind': 'title1', 'maxW': 5400, 'page': 'v2N'}))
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
        note_lines.append(f'  "s_v2N_{spec}_{g}": ' + j({'x': x, 'y': y, 'text': NOTES[g], 'w': 380, 'page': 'v2N', 'fill': 'pink'}))
    y += row_h + 240

# CLI-47 (spec 008) goes to the Agendamentos page (v2E), in a row under the spec 007 row.
cli_lines, cli_order, cli_notes = [], [], []
x, y = 0, 2420
cli_notes.append('  "t_v2E_008": ' + j({'x': 0, 'y': y - 140, 'text': GROUP_TITLES['C47'], 'kind': 'title1', 'maxW': 4620, 'page': 'v2E'}))
for name, title, w, h in cli_boards:
    if x + w > 4700:
        x = 0
        y += h + 100
    cli_lines.append(f'  "{name}": ' + j({'x': x, 'y': y, 'w': w, 'h': h, 'title': title, 'page': 'v2E', 'is_interactive': True}))
    cli_order.append(f'  "{name}"')
    x += w + 80
if 'C47' in NOTES:
    cli_notes.append('  "s_v2E_008": ' + j({'x': x, 'y': y, 'text': NOTES['C47'], 'w': 380, 'page': 'v2E', 'fill': 'pink'}))


def add_after(ln, items):
    more = ln.endswith(',')
    out.append(ln if more else ln + ',')
    out.append(',\n'.join(items) + (',' if more else ''))


lines = orig.split('\n')
out = []
for ln in lines:
    if ln.startswith('  "V2-NGW-05-Profissional-celular.dc.html": {') or ln.startswith('  "V2-NGW-05-Profissional-celular.dc.html"') and not ln.endswith('{') and ':' not in ln:
        more = ln.endswith(',')
        out.append(ln if more else ln + ',')
        out.append(',\n'.join(board_lines if ': {' in ln else order_lines) + (',' if more else ''))
    elif cli_boards and ln.startswith('  "V2-CLI-44-Avaliar-nao-encontrado-007.dc.html"'):
        add_after(ln, cli_lines if ': {' in ln else cli_order)
    elif cli_boards and ln.startswith('  "s_v2E_007": '):
        add_after(ln, cli_notes)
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
