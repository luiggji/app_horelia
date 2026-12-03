"""Shared pieces for the spec 010 boards (NGW-30..39 and CLI-48): the entry pages without
the salon shell, the salon shell with the new "Seu salão" items in the side list, the
phone frame with the five tabs of spec 008, the human check, the QR code and the banners.

Every name, e-mail and phone number here is fictitious."""
from c008 import *
import common

ICONS.update({
    'key': '<circle cx="8" cy="15" r="3.8"/><path d="m10.8 12.3 8.2-8.2M16 7l2.5 2.5M13.8 9.2l2 2"/>',
    'chart': '<path d="M4.5 19.5h15"/><path d="M7 16v-5M11 16V7M15 16v-7M19 16v-3"/>',
    'copy': '<rect x="8.5" y="8.5" width="11" height="11" rx="2"/><path d="M15.5 8.5V6a1.5 1.5 0 0 0-1.5-1.5H6A1.5 1.5 0 0 0 4.5 6v8A1.5 1.5 0 0 0 6 15.5h2.5"/>',
    'download': '<path d="M12 4.5V15M12 15l-4-4M12 15l4-4"/><path d="M5 17v1.5A1.5 1.5 0 0 0 6.5 20h11a1.5 1.5 0 0 0 1.5-1.5V17"/>',
    'mail': '<rect x="3.5" y="6" width="17" height="12" rx="2"/><path d="m4 7.5 8 6 8-6"/>',
    'link': '<path d="M10 14a3.5 3.5 0 0 0 5 0l3-3a3.5 3.5 0 0 0-5-5l-1 1"/><path d="M14 10a3.5 3.5 0 0 0-5 0l-3 3a3.5 3.5 0 0 0 5 5l1-1"/>',
    'pin': '<path d="M12 20.5s-6-5.4-6-10.5a6 6 0 0 1 12 0c0 5.1-6 10.5-6 10.5z"/><circle cx="12" cy="10" r="2.2"/>',
    'mobile': '<rect x="7" y="3.5" width="10" height="17" rx="2.5"/><path d="M11 17.5h2"/>',
    'monitor': '<rect x="3.5" y="4.5" width="17" height="11.5" rx="2"/><path d="M9 20h6M12 16v4"/>',
    'logout': '<path d="M10 4.5H6.5A1.5 1.5 0 0 0 5 6v12a1.5 1.5 0 0 0 1.5 1.5H10M14 8l4 4-4 4M18 12H9.5"/>',
    'switch': '<circle cx="9" cy="8.5" r="3.3"/><path d="M3.5 19c1-2.8 3-4.3 5.5-4.3 1.2 0 2.3.3 3.2.9M15 13.5h6M18.5 11l2.5 2.5-2.5 2.5M21 18.5h-6M17.5 16 15 18.5l2.5 2.5"/>',
    'share': '<path d="M12 14.5V4M8.5 7.5 12 4l3.5 3.5"/><path d="M8 10.5H6.5A1.5 1.5 0 0 0 5 12v6.5A1.5 1.5 0 0 0 6.5 20h11a1.5 1.5 0 0 0 1.5-1.5V12a1.5 1.5 0 0 0-1.5-1.5H16"/>',
    'plus-sq': '<rect x="4.5" y="4.5" width="15" height="15" rx="3"/><path d="M12 8.5v7M8.5 12h7"/>',
    'bell-off': '<path d="M6.5 16.5V11a5.5 5.5 0 0 1 8.8-4.4M17.5 10.5v6l1.5 2h-14"/><path d="M10 20.5a2 2 0 0 0 4 0M4 4l16 16"/>',
    'refresh': '<path d="M19 12.5a7 7 0 1 1-2-5.4"/><path d="M19.5 4.5V9H15"/>',
    'doc': '<path d="M6.5 3.5h7.5L18 7.5v13H6.5z"/><path d="M13.5 3.5V8H18M9.5 12h6M9.5 15.5h6"/>',
    'send': '<path d="M20 4 4 10.5l6.5 2.5L13 19.5z"/><path d="m10.5 13 4.5-4.5"/>',
    'globe': '<circle cx="12" cy="12" r="8.5"/><path d="M3.5 12h17M12 3.5c2.3 2.4 3.5 5.2 3.5 8.5s-1.2 6.1-3.5 8.5c-2.3-2.4-3.5-5.2-3.5-8.5s1.2-6.1 3.5-8.5z"/>',
    'id': '<rect x="3.5" y="5.5" width="17" height="13" rx="2"/><circle cx="9" cy="11" r="2"/><path d="M6 15.5c.6-1.3 1.7-2 3-2s2.4.7 3 2M14 10h4M14 13h3"/>',
    'user-plus': '<circle cx="10" cy="8.5" r="3.8"/><path d="M3 20c1.3-3.3 4-5 7-5 1.5 0 2.9.4 4 1.1M18 14v6M15 17h6"/>',
})

ME = {'dona': ('MA', 'Marina Alves', 'marina@studiobelaflor.com.br'),
      'gerencia': ('RL', 'Renata Lopes', 'renata.lopes@email.com'),
      'pro': ('CA', 'Carla', 'carla.souza@email.com')}

CSS10 = BOOK_CSS + r"""
/* primeiros passos, acesso e segurança (NGW-30 a NGW-39, spec 010) */
.gate{position:absolute;left:0;right:0;top:56px;bottom:0;overflow:hidden}
.step{display:flex;align-items:flex-start;gap:14px;min-height:64px;padding:12px 16px 12px 20px;color:#45243A}
.step+.step{border-top:1px solid #EBDDDC}
.step .st{width:28px;height:28px;border-radius:50%;display:flex;align-items:center;justify-content:center;flex:none;margin-top:2px}
.step .st svg{width:18px;height:18px}
.st.done{background:#E4F0E8;color:#2F6B4F}
.st.todo{border:1.5px solid #C9A7A3;background:#FFFDFB}
.st.rec{background:#FAD8E2;color:#6B3B52}
.code6{display:flex;gap:8px}
.code6>span{width:48px;height:58px;border-radius:14px;background:#FFFDFB;border:1px solid #C9A7A3;display:flex;align-items:center;justify-content:center;font-size:22px;line-height:28px;font-weight:600;color:#45243A;flex:none;font-variant-numeric:tabular-nums}
.code6>span.on{border:1.5px solid #B63B64;box-shadow:0 0 0 4px rgba(182,59,100,.12)}
.code6.bad>span{border:1.5px solid #A3262E}
.rcodes{display:grid;grid-template-columns:1fr 1fr;gap:8px 16px;padding:16px;border-radius:16px;background:#F8F5F2;border:1px dashed #C9A7A3}
.rcodes span{font-family:ui-monospace,Menlo,Consolas,monospace;font-size:15px;line-height:22px;color:#45243A;letter-spacing:.5px}
.qr{background:#FFFFFF;border-radius:16px;border:1px solid #EBDDDC;padding:12px;flex:none}
.human{display:flex;align-items:center;gap:12px;height:64px;padding:0 16px;border-radius:14px;border:1px solid #EBDDDC;background:#FFFDFB;font-size:14px;line-height:20px;color:#45243A}
.human .spin{border-color:rgba(182,59,100,.25);border-top-color:#B63B64}
.big{font-family:'Playfair Display',Georgia,serif;font-weight:600;color:#6B3B52;font-variant-numeric:lining-nums}
.push{display:flex;gap:12px;padding:14px 16px;border-radius:18px;background:#FFFDFB;box-shadow:0 12px 32px rgba(69,36,58,.18);align-items:flex-start}
.push .ap-ic{width:36px;height:36px;border-radius:10px;background:#B63B64;display:flex;align-items:center;justify-content:center;flex:none;color:#FFFFFF}
.kv{display:flex;gap:12px;align-items:flex-start;padding:12px 0}
.kv+.kv{border-top:1px solid #EBDDDC}
.kv .k{width:180px;flex:none;font-size:14px;line-height:20px;color:#7A5A67}
.kv .v{flex:1;font-size:14px;line-height:20px;color:#45243A;font-weight:600}
.mapoff{border-radius:16px;border:1px dashed #C9A7A3;background:#F8F5F2;display:flex;align-items:center;gap:14px;padding:16px}
.foc{box-shadow:0 0 0 2px #FFFDFB,0 0 0 4px #B63B64!important}
"""

SIDE10_TOP = [
    ('start', 'Primeiros passos', 'flag', 'V2-NGW-33-Primeiros-passos.dc.html'),
    ('summary', 'Resumo', 'chart', 'V2-NGW-36-Resumo.dc.html'),
    ('registration', 'Dados do salão', 'store', 'V2-NGW-34-Dados.dc.html'),
    ('access', 'Acesso da equipe', 'key', 'V2-NGW-35-Equipe.dc.html'),
]


def side10(active, role='dona', draft=False, count=None):
    """Salon side list (NGW-06) with the spec 010 items on top, by role."""
    def item(key, text, icon, href, extra=''):
        on = ' on' if key == active else ''
        cur = ' aria-current="page"' if key == active else ''
        return f'<a class="si{on}" href="{href}"{cur}>{ico(icon, 20)}{text}{extra}</a>'
    rows = []
    if role == 'dona':
        rows.append('<span class="ovl">Seu salão</span>')
        for key, text, icon, href in SIDE10_TOP:
            if key == 'start' and not draft:
                continue
            if key == 'summary' and draft:
                continue
            extra = f'<span class="cnt" aria-label="{count}">{count.split()[0]}</span>' if key == 'start' and count else ''
            rows.append(item(key, text, icon, href, extra))
    elif role == 'gerencia':
        rows.append('<span class="ovl">Seu salão</span>')
        rows.append(item('registration', 'Dados do salão', 'store', 'V2-NGW-34-Dados.dc.html'))
    rows.append('<span class="ovl" style="margin-top:8px;">Cadastro</span>')
    items = SIDE_ITEMS if role != 'pro' else [('profile', 'Meu perfil', 'user', 'V2-NGW-10-Profissional.dc.html'), ('timeoff', 'Minhas folgas', 'cal-x', 'V2-NGW-12-Folgas.dc.html')]
    for key, text, icon, href in items:
        rows.append(item(key, text, icon, href))
    return f'<nav class="side" aria-label="Salão">{"".join(rows)}</nav>'


def desk10(content, side='start', role='dona', banner='', overlay='', draft=False, nav='salon', decide=7, count=None, sidebar=True):
    sd = side10(side, role, draft, count) if sidebar else ''
    left = '' if sidebar else ' style="left:0;"'
    return (f'<main class="scr desk">{topbar(nav, role, decide, clients=True)}{sd}'
            f'<div class="main"{left}>{banner}{content}</div>{overlay}</main>')


def gate_bar(user='dona', switch=False):
    """Top bar of the pages outside a salon (NGW-02): brand, person and Sair."""
    if user is None:
        right = ''
    else:
        ini, name, _ = ME[user]
        sw = btn('Trocar de pessoa', 'txt', 'switch', sm=True, style='padding:0 12px;') if switch else ''
        right = (f'<span class="row" style="gap:8px;">{initials(ini, 32, 12)}<span class="b14 sb">{name}</span></span>{sw}'
                 f'{btn("Sair", "txt", "logout", sm=True, style="padding:0 12px;")}')
    return (f'<header class="bar"><img class="wm" src="{src("wordmark")}" alt="Horélia"><span class="prod">Negócios</span>'
            f'<span class="grow"></span>{right}</header>')


def gate(content, user='dona', width=560, top=48, switch=False, overlay=''):
    return (f'<main class="scr desk">{gate_bar(user, switch)}<div class="gate"><div class="col" style="width:{width}px;margin:{top}px auto 0;">'
            f'{content}</div></div>{overlay}</main>')


def phone_brand_row(back=True, right=''):
    b = f'<a class="icb" href="#" aria-label="Voltar">{ico("back", 24)}</a>' if back else '<span style="width:12px;"></span>'
    return (f'<div class="row" style="height:56px;padding:0 12px 0 4px;flex:none;gap:4px;">{b}'
            f'<span class="row grow" style="gap:8px;"><img class="wm" src="{src("wordmark")}" alt="Horélia" style="height:20px;"><span class="prod">Negócios</span></span>{right}</div>')


def phone_gate(content, back=True, bottom='', right=''):
    return phone(content, top=phone_brand_row(back, right), bottom=bottom)


def phone10(content, tabs='salon', avatar='MA', bottom='', banner=''):
    """Phone with the salon row and the five tabs of spec 008 (the row scrolls)."""
    return (f'<main class="scr phone"><div style="height:47px;flex:none;"></div>{phone_salon_row(avatar)}{phone_tabs8(tabs)}{banner}'
            f'<div class="col" style="flex:1;min-height:0;overflow:hidden;">{content}</div>{bottom}</main>')


def human_check(state='auto'):
    """Generic human check box (Turnstile): never the vendor's look."""
    if state == 'auto':
        return (f'<div class="human" role="status" aria-live="polite"><i class="spin" aria-hidden="true"></i>'
                f'<span class="grow">Conferindo que é uma pessoa</span>{ico("shield", 20, "#6B3B52")}</div>')
    if state == 'ok':
        return (f'<div class="human" role="status"><span style="color:#2F6B4F;">{ico("check-c", 22)}</span>'
                f'<span class="grow">Pronto, conferido</span>{ico("shield", 20, "#6B3B52")}</div>')
    if state == 'challenge':
        return (f'<div class="human foc" role="group" aria-label="Verificação de segurança" style="height:72px;">{checkbox(False)}'
                f'<span class="grow"><span class="b14 sb" style="display:block;">Confirme que você é uma pessoa</span>'
                f'<span class="cap mut">Toque na caixa ou aperte Espaço</span></span>{ico("shield", 20, "#6B3B52")}</div>')
    return ''


def qr(size=168, seed=7):
    """A made-up, fixed QR-like pattern (the real one comes from the authenticator setup)."""
    n = 25
    cell = size / n
    def on(i, j):
        for (a, b) in ((0, 0), (0, n - 7), (n - 7, 0)):
            if a <= i < a + 7 and b <= j < b + 7:
                ii, jj = i - a, j - b
                return ii in (0, 6) or jj in (0, 6) or (2 <= ii <= 4 and 2 <= jj <= 4)
            if a - 1 <= i <= a + 7 and b - 1 <= j <= b + 7:
                return False
        return ((i * 31 + j * 17 + seed) * (i + 3) * (j + 5)) % 7 < 3
    rects = ''.join(f'<rect x="{j * cell:.2f}" y="{i * cell:.2f}" width="{cell:.2f}" height="{cell:.2f}"/>'
                    for i in range(n) for j in range(n) if on(i, j))
    return (f'<div class="qr" role="img" aria-label="Código QR para o app autenticador"><svg width="{size}" height="{size}" viewBox="0 0 {size} {size}" '
            f'fill="#45243A" shape-rendering="crispEdges" style="display:block;">{rects}</svg></div>')


def code6(digits='4827', active=True, bad=False):
    cells = []
    for k in range(6):
        if k < len(digits):
            cells.append(f'<span aria-label="Dígito {k + 1}">{digits[k]}</span>')
        elif k == len(digits) and active:
            cells.append(f'<span class="on" aria-label="Dígito {k + 1}, campo ativo"><span class="caret" style="height:24px;"></span></span>')
        else:
            cells.append(f'<span aria-label="Dígito {k + 1}" style="border-color:#EBDDDC;"></span>')
    return f'<div class="code6{" bad" if bad else ""}" role="group" aria-label="Código de 6 números">{"".join(cells)}</div>'


RCODES = ['7KQ2-M9XD', 'H4TP-2WZN', 'R8LC-6VJA', 'B3NF-Q7YE', 'W5GD-K2PS',
          'T9XH-4MRB', 'C6JV-8ZLQ', 'P2YA-N5FK', 'E7SM-3HDW', 'L4RB-9GTC']


def rcodes(used=()):
    out = ''.join(f'<span style="{"text-decoration:line-through;color:#7A5A67;" if c in used else ""}">{c}</span>' for c in RCODES)
    return f'<div class="rcodes" role="list" aria-label="10 códigos de recuperação">{out}</div>'


def bn(kind, html, icon, action='', role='status'):
    cls = {'warn': 'bn-warn', 'mute': 'bn-mute', 'info': 'bn-info', 'err': 'bn-warn'}[kind]
    a = f'<span class="grow"></span>{action}' if action else ''
    return f'<div class="banner {cls}" role="{role}">{ico(icon, 20)}<div>{html}</div>{a}</div>'


def banners10(kind, phone_=False):
    """The spec 010 banners of the salon shell (NGW-38)."""
    if kind == 'offline':
        return bn('mute', '<strong>Sem internet.</strong> A agenda volta quando a conexão voltar.', 'wifi-off', btn('Tentar de novo', 'txt', sm=True))
    if kind == 'version':
        return bn('info', '<strong>Nova versão do Horélia Negócios.</strong>' + ('' if phone_ else ' Atualize quando terminar o que está fazendo.'), 'sparkle', btn('Atualizar', 'pri', sm=True))
    if kind == 'updating':
        return bn('info', '<strong>Atualizando.</strong> Volta em instantes, no mesmo lugar.', 'refresh')
    if kind == 'suspended':
        return bn('warn', '<strong>O Studio Bela Flor está suspenso pela Horélia.</strong> Motivo: documento em conferência. A agenda e os horários marcados seguem.', 'warn',
                  f'<a class="lk" href="#">Falar com a Horélia{ico("ext", 18)}</a>')
    if kind == 'suspended-team':
        return bn('warn', '<strong>O Studio Bela Flor está suspenso pela Horélia.</strong> A agenda e os horários marcados seguem.', 'warn')
    if kind == 'closed':
        return bn('mute', '<strong>Salão encerrado: só consulta.</strong> Nada daqui pode ser mudado.', 'lock')
    if kind == 'trial-ending':
        return bn('info', '<strong>Faltam 5 dias do teste grátis</strong> (até 31/12). A Horélia vai combinar o plano com você.', 'hourglass',
                  f'<a class="lk" href="V2-NGW-36-Resumo.dc.html">Ver o resumo{ico("chev-r", 18)}</a>')
    if kind == 'trial-ended':
        return bn('warn', '<strong>O seu teste acabou.</strong> A Horélia vai falar com você para ativar o plano. Tudo segue funcionando.', 'hourglass')
    if kind == 'shared':
        return bn('mute', '<strong>Computador do salão.</strong> A sessão termina ao fechar esta aba ou em 8 horas.', 'monitor',
                  btn('Trocar de pessoa', 'out', 'switch', sm=True))
    if kind == 'review':
        return banner('review')
    return ''


def step_row(status, title, sub='', href='#', right=None):
    icon = {'done': ico('check', 18), 'todo': '', 'rec': ico('sparkle', 18)}[status]
    lab = {'done': 'Pronto', 'todo': 'Falta', 'rec': 'Recomendado'}[status]
    r = right if right is not None else ico('chev-r', 20, '#6B3B52')
    s = f'<span class="cap mut">{sub}</span>' if sub else ''
    if right is not None:  # a row with its own action: the title is the link, never a link inside a link
        return (f'<div class="step" style="align-items:center;"><span class="st {status}" aria-hidden="true" style="margin-top:0;">{icon}</span>'
                f'<a class="col grow" href="{href}" aria-label="{title}. {lab}" style="color:#45243A;"><span class="b14 sb">{title}</span>{s}</a>{r}</div>')
    return (f'<a class="step" href="{href}" aria-label="{title}. {lab}"><span class="st {status}" aria-hidden="true">{icon}</span>'
            f'<span class="col grow"><span class="b14 sb">{title}</span>{s}</span>{r}</a>')


def kv(rows):
    return ''.join(f'<div class="kv"><span class="k">{k}</span><span class="v">{v}</span></div>' for k, v in rows)


def push_card(title, text, when='agora'):
    return (f'<div class="push" role="img" aria-label="Exemplo de aviso no navegador: {title}. {text}"><span class="ap-ic">{ico("cal", 20)}</span>'
            f'<div class="col grow"><div class="row" style="gap:8px;"><span class="cap sb mut">Horélia Negócios</span><span class="grow"></span><span class="cap mut">{when}</span></div>'
            f'<span class="b14 sb">{title}</span><span class="b14">{text}</span></div></div>')


def center_state(title, text, icon, button=''):
    return f'<div style="padding:24px 0;">{state(title, text, icon, button)}</div>'
