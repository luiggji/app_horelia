"""Shared pieces for the spec 008 boards (NGW-20..27 and CLI-47): booking steps, client
rows, a compact agenda grid and the salon shell with "Clientes" in the top bar.

Every name and phone number here is fictitious."""
from common import *
import common

ICONS.update({
    'search': '<circle cx="11" cy="11" r="6.5"/><path d="m16 16 4 4"/>',
    'user-plus': '<circle cx="10" cy="8.5" r="3.8"/><path d="M3 20c1.3-3.3 4-5 7-5 1.5 0 2.9.4 4 1.1M18 14v6M15 17h6"/>',
    'phone': '<path d="M7.5 3.5h2.2l1.3 4-2 1.3a10.5 10.5 0 0 0 6.2 6.2l1.3-2 4 1.3v2.2A2 2 0 0 1 18.4 19 15.5 15.5 0 0 1 5 5.6a2 2 0 0 1 2.5-2.1z"/>',
    'merge': '<circle cx="6.5" cy="5.5" r="2"/><circle cx="6.5" cy="18.5" r="2"/><circle cx="17.5" cy="12" r="2"/><path d="M6.5 7.5v9M6.5 7.5c0 3 3 4.5 9 4.5"/>',
    'swap': '<path d="M7 7.5h12M15.5 4 19 7.5 15.5 11M17 16.5H5M8.5 13 5 16.5 8.5 20"/>',
    'note': '<path d="M6 3.5h8.5L19 8v12.5H6z"/><path d="M14 3.5V8.5h5M9 12.5h7M9 16h5"/>',
    'history': '<path d="M4.5 12a7.5 7.5 0 1 0 2.2-5.3L4.5 9"/><path d="M4.5 4.5V9H9M12 8v4.5l3 1.8"/>',
    'bell': '<path d="M6.5 16.5V11a5.5 5.5 0 0 1 11 0v5.5l1.5 2h-14z"/><path d="M10 20.5a2 2 0 0 0 4 0"/>',
    'login': '<path d="M14 4.5h4a1.5 1.5 0 0 1 1.5 1.5v12a1.5 1.5 0 0 1-1.5 1.5h-4M10 8l4 4-4 4M14 12H4.5"/>',
})

ACTOR = 'gerencia'  # Renata Lopes, gerência e recepção, books in the examples

# Clients (fictitious): name, phone, has app, last visit, initials
CLIENTS = [
    ('Lívia Martins', '(43) 99812-4407', True, '12 nov', 'LM'),
    ('Aparecida Souza', '(43) 99876-5512', False, '14 nov', 'AS'),
    ('Aparecida Souza', '(43) 99876-5512', True, '28 nov', 'AS'),
    ('Fernanda Lima', '(43) 99134-2208', True, '27 nov', 'FL'),
    ('Paula Ramos', '(43) 99645-7731', False, '27 nov', 'PR'),
    ('Camila Rocha', '(43) 99258-0193', True, '26 nov', 'CR'),
    ('Maria Souza', '(43) 99707-3365', True, '25 nov', 'MS'),
    ('Beatriz Costa', '(43) 99381-9024', False, '21 nov', 'BC'),
    ('Gabriela Reis', '(43) 99920-6617', True, '19 nov', 'GR'),
    ('Débora Nunes', '(43) 99473-1150', False, '18 nov', 'DN'),
]


def app_tag(has_app):
    return tag('Tem o app', 'pink', 'phone') if has_app else tag('Sem app', 'mute')


def shell(content, nav='agenda', role=ACTOR, overlay=''):
    """Salon shell (NGW-06) with "Clientes" in the top bar, without the Salão side list."""
    return (f'<main class="scr desk">{topbar(nav, role, 7, clients=True)}'
            f'<div class="main" style="left:0;">{content}</div>{overlay}</main>')


def phone_tabs8(active, role=ACTOR):
    """Phone section tabs with "Clientes": five do not fit in 390, so the row scrolls."""
    def nv(key, text, extra=''):
        on = ' on' if key == active else ''
        cur = ' aria-current="page"' if key == active else ''
        return f'<a class="nv{on}" href="#" style="height:48px;"{cur}>{text}{extra}</a>'
    items = [nv('agenda', 'Agenda'), nv('clients', 'Clientes'), nv('reviews', 'Avaliações', '<span class="cnt" aria-label="3 sem resposta">3</span>')]
    if role != 'pro':
        items.append(nv('decide', 'Para decidir', '<span class="cnt" aria-label="7 horários para decidir">7</span>'))
    items.append(nv('salon', 'Salão'))
    return (f'<div style="position:relative;flex:none;border-bottom:1px solid #EBDDDC;">'
            f'<nav class="nav" aria-label="Seções do salão" style="height:48px;padding:0 16px;margin:0;gap:18px;overflow:hidden;">'
            f'{"".join(items)}</nav><span aria-hidden="true" style="position:absolute;right:0;top:0;bottom:0;width:40px;'
            f'background:linear-gradient(90deg,rgba(248,245,242,0),#F8F5F2);"></span></div>')


def seg2(opts, on, style=''):
    fl = ' style="flex:1;"' if 'width:100%' in style else ''
    return f'<div class="seg" role="radiogroup" style="{style}">' + ''.join(
        f'<span class="{"on" if o == on else ""}"{fl} role="radio" aria-checked="{"true" if o == on else "false"}">{o}</span>' for o in opts) + '</div>'


def card(inner, pad='16px', style=''):
    return f'<div class="card" style="padding:{pad};{style}">{inner}</div>'


def mini_state(title, text, icon, button=''):
    return card(state(title, text, icon, button), '24px 16px')


def search_field(value='', placeholder='Buscar por nome ou celular', focus=False, style=''):
    v = value + '<span class="caret"></span>' if focus and value else (value or f'<span class="mut">{placeholder}</span>')
    return (f'<div class="inp{" focus" if focus else ""}" role="search" style="{style}">{ico("search", 20)}<span class="grow">{v}</span>'
            + (f'<a class="icb" href="#" aria-label="Limpar a busca" style="width:40px;height:40px;margin-right:-8px;">{ico("close", 20)}</a>' if value else '')
            + '</div>')


def client_row(name, phone_n, has_app, last, ini, selected=None, dup=False, right=None, pad='12px 16px'):
    """One client in a list. selected: None (link row), True/False (radio row)."""
    radio = ''
    if selected is not None:
        radio = f'<span class="rd" aria-hidden="true" style="{"border-color:#B63B64;" if selected else ""}">' + \
            ('<span style="width:12px;height:12px;border-radius:50%;background:#B63B64;display:block;"></span>' if selected else '') + '</span>'
    d = tag('Pode ser a mesma cliente', 'warn', 'users') if dup else ''
    r = right if right is not None else (f'<span class="col" style="align-items:flex-end;flex:none;"><span class="cap mut">Última visita</span>'
                                         f'<span class="b14 sb">{last}</span></span>' + (ico('chev-r', 20, '#6B3B52') if selected is None else ''))
    sel_style = 'background:#FFF4F7;box-shadow:inset 0 0 0 2px #B63B64;' if selected else ''
    role = f' role="radio" aria-checked="{"true" if selected else "false"}"' if selected is not None else ''
    return (f'<div class="li"{role} style="min-height:64px;padding:{pad};gap:12px;{sel_style}">{initials(ini, 40, 14)}'
            f'<div class="col grow"><span class="b14 sb">{name}</span><span class="meta" style="margin-top:0;">{phone_n}</span>'
            f'<div class="tags" style="margin-top:4px;">{app_tag(has_app)}{d}</div></div>{r}{radio}</div>')


# ------------------------------------------------------------------ booking frame
STEPS = ['Cliente', 'Serviços', 'Dia e horário', 'Revisão']


def stepper(cur):
    out = []
    for i, s in enumerate(STEPS, 1):
        if i < cur:
            dot = f'<span class="stp done" aria-hidden="true">{ico("check", 14)}</span>'
        else:
            dot = f'<span class="stp{" on" if i == cur else ""}" aria-hidden="true">{i}</span>'
        cur_attr = ' aria-current="step"' if i == cur else ''
        out.append(f'<li class="row" style="gap:8px;"{cur_attr}>{dot}<span class="b14{" sb" if i == cur else " mut"}" style="{"color:#6B3B52;" if i == cur else ""}">{s}</span></li>')
        if i < len(STEPS):
            out.append('<li aria-hidden="true" style="width:24px;height:1px;background:#C9A7A3;"></li>')
    return f'<ol class="row" aria-label="Passo {cur} de 4" style="list-style:none;margin:0;padding:0;gap:10px;">{"".join(out)}</ol>'


BOOK_CSS = r"""
/* marcar pelo salão (NGW-20 a NGW-23, spec 008) */
.stp{width:24px;height:24px;border-radius:50%;display:flex;align-items:center;justify-content:center;font-size:12px;line-height:16px;font-weight:600;border:1.5px solid #C9A7A3;color:#7A5A67;flex:none}
.stp.on{background:#B63B64;border-color:#B63B64;color:#FFFFFF}
.stp.done{background:#FAD8E2;border-color:#FAD8E2;color:#6B3B52}
.sum-r{display:flex;gap:12px;align-items:flex-start;padding:12px 0}
.sum-r+.sum-r{border-top:1px solid #EBDDDC}
.sum-r>svg{width:20px;height:20px;color:#6B3B52;margin-top:2px}
.slot{height:44px;border-radius:22px;border:1px solid #EBDDDC;background:#FFFDFB;display:inline-flex;align-items:center;justify-content:center;padding:0 16px;font-size:14px;line-height:20px;font-weight:600;color:#6B3B52;min-width:76px;flex:none;font-variant-numeric:tabular-nums}
.slot.on{background:#B63B64;border-color:#B63B64;color:#FFFFFF;box-shadow:0 8px 20px rgba(182,59,100,.24)}
.slots{display:flex;flex-wrap:wrap;gap:8px}
.cal{display:grid;grid-template-columns:repeat(7,1fr);gap:4px 0;text-align:center}
.cal .wd{font-size:12px;line-height:16px;font-weight:600;color:#7A5A67;height:24px;display:flex;align-items:center;justify-content:center}
.cal .d{height:44px;display:flex;align-items:center;justify-content:center}
.cal .d span{width:40px;height:40px;border-radius:50%;display:flex;align-items:center;justify-content:center;font-size:14px;line-height:20px;font-weight:600;color:#45243A;font-variant-numeric:tabular-nums}
.cal .d.past span,.cal .d.closed span{color:#7A5A67;font-weight:400}
.cal .d.closed span{text-decoration:line-through}
.cal .d.today span{box-shadow:inset 0 0 0 1.5px #B63B64}
.cal .d.on span{background:#B63B64;color:#FFFFFF;box-shadow:0 6px 16px rgba(182,59,100,.24)}
.wk{display:flex;gap:4px}
.wk a{flex:1;height:64px;border-radius:32px;display:flex;flex-direction:column;align-items:center;justify-content:center;gap:2px;color:#45243A}
.wk a .cap{color:#7A5A67;font-weight:600}
.wk a b{font-size:16px;line-height:22px;font-weight:600}
.wk a.on{background:#B63B64;color:#FFFFFF;box-shadow:0 8px 20px rgba(182,59,100,.24)}
.wk a.on .cap{color:#FFFFFF}
.wk a.off{opacity:.56}
.svc{display:flex;align-items:center;gap:12px;min-height:56px;padding:6px 16px}
.svc+.svc{border-top:1px solid #EBDDDC}
.pill{height:28px;border-radius:14px;padding:0 12px;display:inline-flex;align-items:center;font-size:12px;line-height:16px;font-weight:600;background:#FAD8E2;color:#6B3B52}
.tl{position:relative;border-left:2px solid #EBDDDC;margin-left:52px;padding:2px 0}
.tl-i{position:relative;display:flex;align-items:flex-start;gap:12px;padding:8px 0 8px 16px;min-height:44px}
.tl-i .tm{position:absolute;left:-58px;top:8px;width:48px;text-align:right;font-size:12px;line-height:16px;font-weight:600;color:#7A5A67;font-variant-numeric:tabular-nums}
.tl-i .bx{flex:1;border-radius:12px;padding:8px 12px;background:#FFFDFB;border:1px solid #EBDDDC}
.tl-i .bx.mine{border:1.5px dashed #B63B64;background:#FFF4F7}
.tl-i .bx.blk{background:#EBDDDC;border-color:#EBDDDC}
.tl-i .bx.busy{border:1px dashed #C9A7A3;background:repeating-linear-gradient(135deg,#FFFDFB 0 6px,#F6EEED 6px 12px)}
.stat{display:flex;flex-direction:column;gap:2px;padding:14px 16px;border-radius:16px;background:#FFFDFB;box-shadow:0 8px 24px rgba(107,59,82,.08);flex:1;min-width:0}
.stat b{font-family:'Playfair Display',Georgia,serif;font-weight:600;font-size:28px;line-height:36px;color:#6B3B52;font-variant-numeric:lining-nums}
.hr{display:flex;align-items:center;gap:12px;min-height:60px;padding:8px 16px}
.hr+.hr{border-top:1px solid #EBDDDC}
.th8{font-size:12px;line-height:16px;font-weight:600;letter-spacing:.6px;text-transform:uppercase;color:#7A5A67}
/* agenda compacta (sucesso e remarcar) */
.ag{position:absolute;background:#FFFDFB;border-radius:20px;box-shadow:0 8px 24px rgba(107,59,82,.08);overflow:hidden}
.ag .hd{position:absolute;top:0;height:60px;display:flex;align-items:center;gap:10px;padding:0 12px;border-bottom:1px solid #EBDDDC;border-left:1px solid #F3E6E6}
.ag .hrl{position:absolute;left:0;right:0;border-top:1px solid #F3E6E6}
.ag .hrt{position:absolute;left:0;width:56px;text-align:center;font-size:12px;line-height:16px;color:#7A5A67;font-variant-numeric:tabular-nums}
.ag .colb{position:absolute;top:60px;bottom:0;border-left:1px solid #F3E6E6}
.ag .ev{position:absolute;border-radius:12px;padding:6px 10px;background:#FFFDFB;border:1px solid #EBDDDC;border-left:4px solid #5E7A64;overflow:hidden}
.ag .ev.done{background:#F6EEED;border-left-color:#C9A7A3}
.ag .ev.blk{background:#EBDDDC;border-color:#EBDDDC;border-left-color:#EBDDDC}
.ag .ev.cur{box-shadow:0 0 0 2px #B63B64}
.ag .ev.ghost{border:1.5px dashed #B63B64;border-left:1.5px dashed #B63B64;background:#FFF4F7}
.ag .now{position:absolute;left:0;right:0;border-top:2px solid #B63B64}
"""


def summary(rows, button='', note_html='', title='Resumo'):
    """Right column of the booking steps."""
    rs = ''.join(f'<div class="sum-r">{ico(i, 20)}<div class="col grow"><span class="cap mut">{k}</span>{v}</div></div>' for i, k, v in rows)
    b = f'<div style="margin-top:16px;" class="col">{button}</div>' if button else ''
    return (f'<aside class="card" aria-label="{title}" style="width:344px;flex:none;padding:20px 20px;">'
            f'<h2 class="hl" style="font-size:16px;line-height:22px;">{title}</h2><div style="margin-top:4px;">{rs}</div>{note_html}{b}</aside>')


def empty_val(text='Ainda não escolhido'):
    return f'<span class="b14 mut">{text}</span>'


def val(main, sub=''):
    s = f'<span class="cap mut">{sub}</span>' if sub else ''
    return f'<span class="b14 sb">{main}</span>{s}'


def book_page(step, main, aside, title='Marcar horário', back='Voltar para a agenda'):
    head = (f'<div class="ph-h" style="padding:0 24px 0 12px;"><a class="icb" href="V2-NGW-03-Agenda-dia.dc.html" aria-label="{back}">{ico("back", 24)}</a>'
            f'<h1 class="pf t22">{title}</h1><span class="grow"></span>{stepper(step)}</div>')
    body = f'<div class="ph-b"><div class="row" style="gap:24px;align-items:flex-start;"><div class="col grow" style="gap:16px;">{main}</div>{aside}</div></div>'
    return head + body


def phone_book(step, content, bottom_btn, title='Marcar horário', role=ACTOR):
    top = (f'<div class="row" style="height:56px;padding:0 16px 0 4px;gap:4px;flex:none;">'
           f'<a class="icb" href="#" aria-label="Voltar">{ico("back", 24)}</a><span class="lbl grow">{title}</span>'
           f'<span class="cap mut sb">{step} de 4 · {STEPS[step - 1]}</span></div>'
           f'<div class="prog" style="margin:0 16px;flex:none;" role="progressbar" aria-valuemin="1" aria-valuemax="4" aria-valuenow="{step}"><i style="width:{step * 25}%;"></i></div>')
    bottom = f'<div class="pbar">{bottom_btn}</div>'
    return phone(content, top=top, bottom=bottom)


def calendar(selected, today=3, first_wd=2, days=31, closed_wd=(0,), past_before=3, title='Dezembro de 2026'):
    """Month grid, Sunday first. first_wd: weekday of day 1 (0 = Sunday)."""
    cells = ''.join(f'<span class="wd" aria-hidden="true">{w}</span>' for w in 'DSTQQSS')
    cells += ''.join('<span class="d"></span>' for _ in range(first_wd))
    for d in range(1, days + 1):
        wd = (first_wd + d - 1) % 7
        cls = []
        if d < past_before:
            cls.append('past')
        elif wd in closed_wd:
            cls.append('closed')
        if d == today:
            cls.append('today')
        if d == selected:
            cls.append('on')
        lab = f'{d} de dezembro' + (', fechado' if 'closed' in cls else '') + (', hoje' if d == today else '')
        cells += f'<a class="d {" ".join(cls)}" href="#" aria-label="{lab}"{" aria-pressed=\"true\"" if d == selected else ""}><span>{d}</span></a>'
    return (f'<div class="row" style="gap:8px;margin-bottom:8px;"><h3 class="hl grow" style="font-size:16px;line-height:22px;">{title}</h3>'
            f'<a class="rnd" href="#" aria-label="Mês anterior">{ico("chev-l", 20)}</a><a class="rnd" href="#" aria-label="Próximo mês">{ico("chev-r", 20)}</a></div>'
            f'<div class="cal" role="grid" aria-label="{title}">{cells}</div>')


def week(days, on, off=()):
    """days: list of (weekday letter, number)."""
    return '<div class="wk" role="radiogroup" aria-label="Dia">' + ''.join(
        f'<a href="#" class="{"on" if n == on else ""}{" off" if n in off else ""}" role="radio" aria-checked="{"true" if n == on else "false"}">'
        f'<span class="cap">{w}</span><b>{n}</b></a>' for w, n in days) + '</div>'


def slots(times, on=None):
    return '<div class="slots" role="radiogroup">' + ''.join(
        f'<a class="slot{" on" if t == on else ""}" href="#" role="radio" aria-checked="{"true" if t == on else "false"}">{t}</a>' for t in times) + '</div>'


def dialog(title, body, foot, width=440, style=''):
    return (f'<div class="dim2"></div><div class="dlg" role="dialog" aria-modal="true" aria-label="{title}" style="width:{width}px;{style}">'
            f'<div class="dh"><h2 class="pf t22">{title}</h2><a class="icb" href="#" aria-label="Fechar" style="margin:-10px -12px 0 0;">{ico("close", 24)}</a></div>'
            f'<div class="db">{body}</div><div class="df">{foot}</div></div>')


def dialog_card(title, body, foot, close=True):
    c = f'<a class="icb" href="#" aria-label="Fechar" style="margin:-10px -12px 0 0;">{ico("close", 24)}</a>' if close else ''
    return f'<div class="dlgc"><div class="dh"><h2 class="pf t22">{title}</h2>{c}</div><div class="db">{body}</div><div class="df">{foot}</div></div>'


def err_line(text):
    return f'<span class="err-t">{ico("warn", 14)}{text}</span>'


# ------------------------------------------------------------------ compact agenda
STAFF = [('ana', 'Ana Paula'), ('bianca', 'Bianca'), ('carla', 'Carla'), ('juliana', 'Juliana')]


def agenda(x, y, w, h, start, end, cols, events, now=None, hour_px=64, sub=None):
    """events: (col, start_h, end_h, html, cls). Times as floats (8.5 = 08:30)."""
    colw = (w - 56) / len(cols)
    out = []
    for i, (key, name) in enumerate(cols):
        s = sub[i] if sub else ''
        out.append(f'<div class="hd" style="left:{56 + i * colw:.0f}px;width:{colw:.0f}px;">{photo(key, 36)}<span class="col"><span class="b14 sb">{name}</span>'
                   f'<span class="cap mut">{s}</span></span></div>')
        out.append(f'<div class="colb" style="left:{56 + i * colw:.0f}px;"></div>')
    for k, hh in enumerate(range(start, end + 1)):
        top = 60 + 12 + k * hour_px
        out.append(f'<div class="hrl" style="top:{top}px;"></div><div class="hrt" style="top:{top - 8}px;background:#FFFDFB;">{hh:02d}:00</div>')
    for col, a, b, html, cls in events:
        top = 60 + 12 + (a - start) * hour_px + 2
        hh = (b - a) * hour_px - 4
        out.append(f'<div class="ev {cls}" style="left:{56 + col * colw + 6:.0f}px;width:{colw - 12:.0f}px;top:{top:.0f}px;height:{hh:.0f}px;">{html}</div>')
    if now is not None:
        top = 60 + 12 + (now - start) * hour_px
        out.append(f'<div class="now" style="top:{top:.0f}px;left:56px;"></div>')
    return f'<div class="ag" style="left:{x}px;top:{y}px;width:{w}px;height:{h}px;" role="grid" aria-label="Agenda">{"".join(out)}</div>'


def ev(name, sub, tags_html='', check=False):
    c = f'<span style="position:absolute;right:8px;top:7px;color:#2F6B4F;">{ico("check-c", 16)}</span>' if check else ''
    t = f'<div class="tags" style="margin-top:4px;">{tags_html}</div>' if tags_html else ''
    return f'{c}<div class="b14 sb" style="white-space:nowrap;overflow:hidden;text-overflow:ellipsis;">{name}</div><div class="cap mut">{sub}</div>{t}'


def agenda_toolbar(day, right=''):
    return (f'<div class="row" style="position:absolute;left:24px;top:70px;gap:12px;height:44px;">'
            f'{btn("Hoje", "out", sm=True)}<a class="rnd" href="#" aria-label="Dia anterior">{ico("chev-l", 20)}</a>'
            f'<a class="rnd" href="#" aria-label="Próximo dia">{ico("chev-r", 20)}</a><h1 class="pf t22" style="margin-left:6px;">{day}</h1></div>{right}')
