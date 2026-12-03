from common import *

# ---------------------------------------------------------------- services data
CATS = [
    ('Cabelo', [
        ('esc', 'Escova modelada', 'R$ 70,00 · 50 min', 'Ana Paula', []),
        ('cabelo', 'Corte feminino', 'R$ 90,00 · 50 min', 'Ana Paula', []),
        ('escova', 'Coloração', 'a partir de R$ 180,00 · 2h a 3h', 'Ana Paula', []),
        ('prog', 'Progressiva', 'Sob avaliação · 3h', 'ninguém', [('warn', 'Ninguém faz este serviço: a cliente não vê', 'user-x')]),
        (None, 'Hidratação profunda', 'R$ 95,00 · 1h', 'Ana Paula', [('mute', 'Pausado', 'pause')]),
    ]),
    ('Unhas', [
        ('mani', 'Manicure em gel', 'R$ 85,00 · 1h30', 'Bianca', []),
        ('along', 'Alongamento em gel', 'a partir de R$ 160,00 · 2h', 'Bianca', []),
        (None, 'Spa dos pés', 'R$ 70,00 · 1h', 'Bianca', [('warn', 'Sem horário para agendar', 'cal-x')]),
    ]),
    ('Estética facial', [
        (None, 'Peeling de diamante', 'R$ 150,00 · 1h', 'Carla', [('err', 'Tirado do ar pela Horélia', 'ban')]),
    ]),
]


def svc_row(th, name, meta, who, tags, mode='list', first=False, focus=False, menu=False, ro=False):
    thumb = f'<img class="th" src="{src(th)}" alt="">' if th else f'<span class="th ni">{ico("image", 22)}</span>'
    tg = ''.join(tag(t, k, i) for k, t, i in tags)
    tg = f'<div class="tags">{tg}</div>' if tg else ''
    whot = '' if who == 'ninguém' else f' · {who}'
    if mode == 'order':
        right = (f'<a class="mv{" off" if first else ""}" href="#" aria-label="Mover {name} para cima"{" aria-disabled=\"true\"" if first else ""}>{ico("arrow-u", 20)}</a>'
                 f'<a class="mv" href="#" aria-label="Mover {name} para baixo">{ico("arrow-d", 20)}</a>')
        lead = f'<span class="drag" aria-hidden="true">{ico("drag", 20)}</span>'
    else:
        right = '' if ro else f'<a class="icb" href="#" aria-label="Mais ações de {name}" aria-haspopup="menu">{ico("dots", 24)}</a>'
        lead = ''
    cls = ''
    fc = ' style="box-shadow:inset 0 0 0 2px #B63B64,0 12px 28px rgba(107,59,82,.18);border-radius:16px;position:relative;z-index:2;" aria-grabbed="true"' if focus else ''
    return (f'<div class="li{cls}" role="listitem"{fc}>{lead}{thumb}<div class="col grow"><a class="lbl" href="V2-NGW-08-Servico.dc.html" style="color:#45243A;">{name}</a>'
            f'<span class="meta">{meta}{whot}</span>{tg}</div>{right}</div>')


def services_list(cats=CATS, mode='list', ro=False, focus_name=None, limit=None):
    out = []
    n = 0
    for cat, rows in cats:
        mvc = ''
        if mode == 'order':
            mvc = (f'<span class="grow"></span><a class="mv{" off" if n == 0 else ""}" href="#" aria-label="Mover a categoria {cat} para cima">{ico("arrow-u", 20)}</a>'
                   f'<a class="mv" href="#" aria-label="Mover a categoria {cat} para baixo" style="margin-right:16px;">{ico("arrow-d", 20)}</a>')
        out.append(f'<div class="cat"{" style=\"height:56px;\"" if mode == "order" else ""}><i style="background:{ACC};"></i><h2 class="hl">{cat}</h2><span class="cap mut">{len(rows)} serviços</span>{mvc}</div>')
        items = []
        for idx, r in enumerate(rows):
            if limit and n >= limit:
                break
            items.append(svc_row(*r, mode=mode, first=idx == 0, focus=r[1] == focus_name, ro=ro))
            n += 1
        out.append(f'<div class="grp" role="list" aria-label="{cat}">{"".join(items)}</div>')
        if limit and n >= limit:
            break
    return ''.join(out)


def services_aside():
    return (f'<aside class="col" style="width:296px;flex:none;gap:16px;" aria-label="Como funciona">'
            f'<section class="card" style="padding:20px;"><h2 class="hl" style="font-size:16px;line-height:22px;">Como a cliente vê</h2>'
            f'<ul style="list-style:none;margin:10px 0 0;padding:0;display:flex;flex-direction:column;gap:8px;">'
            f'<li class="row" style="gap:10px;align-items:flex-start;"><i class="dot"></i><span class="b14">Na mesma ordem desta lista, por categoria.</span></li>'
            f'<li class="row" style="gap:10px;align-items:flex-start;"><i class="dot"></i><span class="b14">Cada mudança aparece no perfil do salão em até 1 minuto.</span></li>'
            f'<li class="row" style="gap:10px;align-items:flex-start;"><i class="dot"></i><span class="b14">Pausado some para a cliente e volta no mesmo lugar quando você reativa.</span></li>'
            f'<li class="row" style="gap:10px;align-items:flex-start;"><i class="dot"></i><span class="b14">Horário já marcado nunca muda de preço nem de duração.</span></li></ul></section>'
            f'<section class="card" style="padding:20px;"><div class="row" style="gap:12px;"><span class="pf" style="font-size:28px;line-height:36px;">9</span>'
            f'<span class="b14">serviços no salão<br><span class="mut">6 aparecem para as clientes</span></span></div></section></aside>')


def services_page(mode='list', ro=False, focus=None, menu=False, extra=''):
    if ro:
        right = ro_badge()
    elif mode == 'order':
        right = btn('Pronto', 'pri', 'check', sm=True)
    else:
        right = btn('Mudar ordem', 'out', 'list', sm=True) + btn('Criar serviço', 'pri', 'plus', sm=True)
    sub = 'Arraste ou use as setas. A cliente vê nesta ordem.' if mode == 'order' else ''
    head = page_head('Serviços', right, sub)
    lst = services_list(mode=mode, ro=ro, focus_name=focus)
    body = (f'<div class="ph-b"><div class="row" style="gap:24px;align-items:flex-start;">'
            f'<div class="col grow">{extra}{lst}</div>{"" if mode == "order" else services_aside()}</div></div>')
    return head + body


# ----------------------------------------------------------------------- NGW-06
def ngw06():
    # Shell with the salon suspended
    doc('V2-NGW-06-Casca.dc.html', 'NGW-06 Casca do salão · dona, salão suspenso',
        desk(services_page(), side='services', banner=banner('suspended')), 1280, 800)

    # Situations sheet: one strip per situation, top of the shell
    def strip(label, nav_html, ban='', side_note=''):
        return labeled(label, f'<div class="card" style="overflow:hidden;">{nav_html}{ban}{side_note}</div>')

    def mini_bar(role='dona', decide=7, ro=False):
        roh = ro_badge() if ro else ''
        items = '<span class="nv">Agenda</span><span class="nv">Avaliações<span class="cnt">3</span></span>'
        if role != 'pro':
            extra = f'<span class="cnt">{decide}</span>' if decide else ''
            items += f'<span class="nv">Para decidir{extra}</span>'
        items += '<span class="nv on">Salão</span>'
        return (f'<div class="row" style="height:56px;padding:0 20px;gap:16px;border-bottom:1px solid #EBDDDC;">{logo()}'
                f'<span class="lbl" style="font-size:14px;white-space:nowrap;">Studio Bela Flor</span><span class="sep"></span>'
                f'<nav class="nav" aria-label="Seções do salão">{items}</nav><span class="grow"></span>{roh}</div>')

    def ban_inline(kind):
        return banner(kind).replace('padding:12px 24px', 'padding:12px 20px')

    rows = [
        strip('Aprovado · dona: o menu com o número de horários para decidir', mini_bar()),
        strip('Suspenso pela Horélia · a dona continua editando', mini_bar(), ban_inline('suspended')),
        strip('Em rascunho ou em análise · pode mudar tudo, nada é público', mini_bar(decide=0), ban_inline('review')),
        strip('Encerrado · só consulta para todos, sem nenhum botão de mudar', mini_bar(ro=True), ban_inline('closed')),
        strip('Gerência e recepção · consulta tudo e lança folgas (o cadeado aparece no menu, menos em Folgas)', mini_bar('gerencia', ro=True)),
        strip('Profissional (depois da spec 010) · sem "Para decidir"', mini_bar('pro', ro=True)),
    ]
    doc('V2-NGW-06-Situacoes.dc.html', 'NGW-06 Casca · situações do salão e papéis',
        sheet(''.join(rows), cols='1fr', style='gap:14px;'), 1280, 800)

    # Phone: Salão hub
    groups = [
        ('scissors', 'Serviços', '9 serviços · 6 aparecem para as clientes', 'V2-NGW-07-Servicos-celular.dc.html'),
        ('users', 'Equipe', '3 de 3 ativas no plano Flor', '#'),
        ('clock', 'Horários', 'Ter a sáb · horário de Brasília', '#'),
        ('cal-x', 'Folgas', '2 marcadas', '#'),
        ('sliders', 'Regras', 'Cancelar sem problema até 24h antes', '#'),
        ('palette', 'Identidade e fotos', 'Logo, capa, cor, frase e 9 fotos', '#'),
    ]
    lis = ''.join(f'<a class="li" href="{h}" style="min-height:64px;">{ico(i, 22)}<div class="col grow"><span class="lbl">{t}</span>'
                  f'<span class="meta">{s}</span></div>{ico("chev-r", 20, "#6B3B52")}</a>' for i, t, s, h in groups)
    content = (f'<div class="col" style="padding:0 20px;"><h1 class="pf t22" style="margin-top:16px;">Salão</h1>'
               f'<p class="b14 mut" style="margin:4px 0 0;">O que a cliente vê e as regras da sua agenda.</p>'
               f'<div class="grp" style="margin-top:16px;">{lis}</div>'
               f'<div class="note n-warn" style="margin-top:16px;">{ico("warn", 20)}<div><strong>Seu salão está suspenso.</strong> As mudanças aparecem quando ele voltar.</div></div></div>')
    doc('V2-NGW-06-Salao-celular.dc.html', 'NGW-06 Casca · Salão no celular',
        phone(content, tabs='salon'), 390, 844)


# ----------------------------------------------------------------------- NGW-07
def ngw07():
    doc('V2-NGW-07-Servicos.dc.html', 'NGW-07 Serviços · dona, tela larga',
        desk(services_page(), side='services'), 1280, 800)

    # order mode + row menu (two halves in one board: order mode page with focus)
    tst = (f'<div style="position:absolute;left:50%;bottom:24px;transform:translateX(-50%);width:520px;z-index:4;">'
           f'{toast("Escova modelada agora é a 1ª de Cabelo.")}</div>')
    doc('V2-NGW-07-Ordem.dc.html', 'NGW-07 Serviços · mudar a ordem (teclado e arrastar)',
        desk(services_page(mode='order', focus='Escova modelada'), side='services', overlay=tst), 1280, 800)

    # menu of a row + taken down detail
    menu = (f'<div class="menu" role="menu" aria-label="Ações de Manicure em gel" style="left:740px;top:418px;">'
            f'<a class="mi" role="menuitem" href="V2-NGW-08-Servico.dc.html">{ico("edit", 20)}Editar</a>'
            f'<a class="mi" role="menuitem" href="V2-NGW-16-Pausar.dc.html">{ico("pause", 20)}Pausar</a>'
            f'<a class="mi" role="menuitem" href="#">{ico("arrow-u", 20)}Mover para cima</a>'
            f'<a class="mi" role="menuitem" href="#">{ico("arrow-d", 20)}Mover para baixo</a><div class="sepl"></div>'
            f'<a class="mi dn" role="menuitem" href="V2-NGW-16-Estados.dc.html">{ico("trash", 20)}Excluir</a></div>')
    doc('V2-NGW-07-Acoes.dc.html', 'NGW-07 Serviços · menu de ações de um serviço',
        desk(services_page(), side='services', overlay=menu), 1280, 800)

    # states sheet
    loading = f'<div class="grp">{sk_rows(4)}</div>'
    empty = f'<div class="card" style="padding:24px 20px;">{state("Seu salão ainda não tem serviços", "Crie o primeiro: a cliente vê assim que você salvar.", "scissors", btn("Criar serviço", "pri", "plus", sm=True))}</div>'
    offline = f'<div class="card" style="padding:24px 20px;">{state("Você está sem conexão", "Os serviços aparecem assim que a internet voltar.", "wifi-off", btn("Tentar de novo", "pri", sm=True))}</div>'
    error = f'<div class="card" style="padding:24px 20px;">{state("Algo deu errado do nosso lado", "Não foi nada que você fez. Tente de novo em instantes.", "warn", btn("Tentar de novo", "pri", sm=True))}</div>'
    ro_rows = ''.join(svc_row(*r, ro=True) for r in CATS[1][1][:2])
    readonly = (f'<div class="col" style="gap:12px;"><div class="row" style="gap:8px;">{ro_badge()}<span class="cap mut">Só a dona muda os serviços.</span></div>'
                f'<div class="grp">{ro_rows}</div></div>')
    down = (f'<div class="grp">{svc_row(*CATS[2][1][0])}<div style="padding:0 16px 14px 82px;margin-top:-6px;">'
            f'<div class="note n-err" style="padding:10px 12px;">{ico("ban", 20)}<div><strong>Motivo:</strong> procedimento fora do que a Horélia atende. '
            f'Você pode editar o serviço, mas não reativar. <a href="#" class="sb">Falar com a Horélia</a></div></div></div></div>')
    body = (labeled('Carregando', loading) + labeled('Vazio', empty) + labeled('Sem internet', offline)
            + labeled('Erro', error) + labeled('Só consulta (gerência e profissional)', readonly) + labeled('Tirado do ar pela Horélia', down))
    doc('V2-NGW-07-Estados.dc.html', 'NGW-07 Serviços · estados', sheet(body), 1280, 800)

    # phone
    lst = services_list(limit=6)
    content = (f'<div class="col" style="padding:0 20px;"><div class="row" style="margin-top:12px;gap:8px;"><h1 class="pf t22 grow">Serviços</h1>'
               f'<a class="icb" href="#" aria-label="Mudar ordem">{ico("list", 24)}</a></div>'
               f'<div style="margin-top:4px;">{lst}</div></div>')
    bottom = f'<div class="pbar">{btn("Criar serviço", "pri", "plus", style="width:100%;")}</div>'
    doc('V2-NGW-07-Servicos-celular.dc.html', 'NGW-07 Serviços · celular',
        phone(content, top=phone_inner_top('', 'Voltar para Salão'), bottom=bottom), 390, 844)


if __name__ == '__main__':
    ngw06()
    ngw07()
