from common import *
from s08_16 import seg, staff_check

NOTES = {
    '09': 'Equipe: na ordem que a cliente vê, com o uso do plano escrito ("3 de 3 ativas no plano Flor"). Adicionar ou reativar além do limite mostra o plano seguinte e o contato da Horélia; nada muda. Plano diminuído pelo admin não desativa ninguém: "4 de 3" e só ativa abaixo do limite. A dona que atende cria o próprio cadastro com "Eu também atendo". Sem foto, as iniciais.',
    '10': 'Profissional: perfil público, serviços que faz, jornada e portfólio, em quatro abas. Desativar abre a folha "O que muda". Desativada: Reativar e "Apagar dados pessoais" (não dá para desfazer; o nome fica só nos horários passados). A profissional com login (spec 010) edita só o próprio perfil e as próprias folgas; serviços e jornada ficam só para consulta.',
}

TEAM = [
    ('ana', 'Ana Paula', 'Cabeleireira · coloração e mechas', '5 serviços · ter a sáb'),
    ('bianca', 'Bianca', 'Manicure · unhas em gel', '4 serviços · ter a sáb'),
    ('carla', 'Carla', 'Sobrancelhas e cílios', '3 serviços · qua a sáb'),
]


def team_row(key, name, spec, meta, tags='', right=None, ro=False, ini=None):
    ph = photo(key, 56) if key else initials(ini or name[:2].upper(), 56, 18)
    r = right if right is not None else ('' if ro else f'<a class="icb" href="#" aria-label="Mais ações de {name}" aria-haspopup="menu">{ico("dots", 24)}</a>')
    lead = '' if ro else f'<span class="drag" aria-hidden="true" style="width:24px;">{ico("drag", 20)}</span>'
    return (f'<div class="li" role="listitem" style="min-height:84px;">{lead}{ph}<div class="col grow"><div class="row" style="gap:8px;flex-wrap:wrap;">'
            f'<a class="lbl" href="V2-NGW-10-Profissional.dc.html" style="color:#45243A;">{name}</a>{tags}</div>'
            f'<span class="b14 mut">{spec}</span><span class="meta">{meta}</span></div>{r}</div>')


def plan_pill(text='3 de 3 ativas no plano Flor', warn=False):
    k = 'warn' if warn else 'pink'
    return f'<span class="tag {k}" style="height:28px;border-radius:14px;padding:0 12px;font-size:12px;">{ico("users", 14)}{text}</span>'


def team_aside(over=False):
    big = '4 de 3' if over else '3 de 3'
    txt = ('O plano mudou e o salão tem uma ativa a mais. Ninguém foi desativado; para ativar outra, desative uma antes ou mude o plano.'
           if over else 'O plano Flor permite 3 profissionais ativas. Para ativar mais uma, o plano Buquê permite 5.')
    return (f'<aside class="col" style="width:296px;flex:none;gap:16px;"><section class="card" style="padding:20px;">'
            f'<h2 class="hl" style="font-size:16px;line-height:22px;">Plano Flor</h2><div class="row" style="gap:12px;margin-top:8px;">'
            f'<span class="pf" style="font-size:28px;line-height:36px;">{big}</span><span class="b14 mut">profissionais<br>ativas</span></div>'
            f'<p class="b14" style="margin:8px 0 0;">{txt}</p><a class="lk" href="#" style="padding:0;margin-top:4px;">{ico("chat", 18)}Falar com a Horélia</a></section>'
            f'<section class="card" style="padding:20px;"><h2 class="hl" style="font-size:16px;line-height:22px;">Como funciona</h2>'
            f'<ul style="list-style:none;margin:10px 0 0;padding:0;display:flex;flex-direction:column;gap:8px;">'
            f'<li class="row" style="gap:10px;align-items:flex-start;"><i class="dot"></i><span class="b14">A cliente vê a equipe nesta ordem.</span></li>'
            f'<li class="row" style="gap:10px;align-items:flex-start;"><i class="dot"></i><span class="b14">Desativar tira a profissional do perfil e guarda o cadastro.</span></li>'
            f'<li class="row" style="gap:10px;align-items:flex-start;"><i class="dot"></i><span class="b14">Horário já marcado com ela continua valendo até você decidir.</span></li></ul></section></aside>')


def team_page(over=False, warn_note=False, ro=False):
    if ro:
        right = plan_pill() + ro_badge()
    else:
        right = plan_pill('4 de 3 ativas no plano Flor' if over else '3 de 3 ativas no plano Flor', warn=over) + btn('Mudar ordem', 'out', 'list', sm=True) + btn('Adicionar profissional', 'pri', 'plus', sm=True)
    head = page_head('Equipe', right)
    wn = ''
    if warn_note:
        wn = note('<strong>Seu plano Flor permite 3 profissionais ativas.</strong> Para ativar mais uma, o plano Buquê permite 5. Fale com a Horélia para mudar de plano. <a href="#" class="sb">Falar com a Horélia</a>', 'warn', style='margin-bottom:16px;')
    rows = ''.join(team_row(*t, tags=tag('Ativa', 'ok'), ro=ro) for t in TEAM)
    if over:
        rows += team_row('juliana', 'Juliana', 'Lash designer · cílios', '2 serviços · ter a sex', tags=tag('Ativa', 'ok'), ro=ro)
    me = ('' if ro else
          f'<div class="card row" style="gap:16px;padding:16px 20px;margin-top:16px;">{initials("MA", 48, 16)}<div class="col grow"><span class="lbl">Você também atende?</span>'
          f'<span class="b14 mut">Crie o seu cadastro de profissional numa ação só. Ele conta para o limite do plano.</span></div>{btn("Eu também atendo", "out", sm=True)}</div>')
    off = '' if over else (
        f'<div class="cat" style="margin-top:20px;"><h2 class="hl">Desativadas</h2><span class="cap mut">não aparecem para as clientes</span></div>'
        f'<div class="grp" role="list">{team_row("juliana", "Juliana", "Lash designer · cílios", "Desativada em 28/11", tags=tag("Desativada", "mute"), right=("" if ro else btn("Reativar", "txt", sm=True)), ro=True)}</div>')
    body = (f'<div class="ph-b"><div class="row" style="gap:24px;align-items:flex-start;"><div class="col grow">{wn}'
            f'<div class="grp" role="list" aria-label="Equipe ativa">{rows}</div>{me}{off}</div>{team_aside(over)}</div></div>')
    return head + body


# ----------------------------------------------------------------------- NGW-09
def ngw09():
    doc('V2-NGW-09-Equipe.dc.html', 'NGW-09 Equipe · dona, tela larga',
        desk(team_page(), side='team'), 1280, 800)
    doc('V2-NGW-09-Limite.dc.html', 'NGW-09 Equipe · limite do plano ao adicionar',
        desk(team_page(warn_note=True), side='team'), 1280, 800)

    loading = f'<div class="grp">{sk_rows(3, pad="16px 20px")}</div>'
    empty = (f'<div class="card" style="padding:24px 20px;">{state("Ninguém na equipe ainda", "Adicione quem atende no salão. Se você também atende, comece por você.", "users", btn("Adicionar profissional", "pri", "plus", sm=True))}'
             f'<div style="text-align:center;">{btn("Eu também atendo", "txt", sm=True)}</div></div>')
    err = f'<div class="card" style="padding:24px 20px;">{state("Algo deu errado do nosso lado", "Não foi nada que você fez. Tente de novo em instantes.", "warn", btn("Tentar de novo", "pri", sm=True))}</div>'
    over = (f'<div class="col" style="gap:12px;"><div>{plan_pill("4 de 3 ativas no plano Flor", warn=True)}</div>'
            f'{note("<strong>O plano do salão mudou.</strong> Ninguém foi desativado. Para ativar outra profissional, desative uma antes ou fale com a Horélia para mudar o plano.", "warn")}</div>')
    noacc = (f'<div class="grp">{team_row("carla", "Carla", "Sobrancelhas e cílios", "A conta dela foi excluída. O cadastro continua na equipe.", tags=tag("Sem acesso", "mute", "lock"))}</div>')
    ro = (f'<div class="col" style="gap:12px;"><div class="row" style="gap:8px;">{ro_badge()}<span class="cap mut">Só a dona muda a equipe.</span></div>'
          f'<div class="grp">{team_row(*TEAM[1], tags=tag("Ativa", "ok"), ro=True)}</div></div>')
    doc('V2-NGW-09-Estados.dc.html', 'NGW-09 Equipe · estados',
        sheet(labeled('Carregando', loading) + labeled('Vazio', empty) + labeled('Erro (sem internet segue o padrão da NGW-07)', err)
              + labeled('Plano diminuído pelo admin: 4 de 3', over) + labeled('Profissional que excluiu a conta', noacc) + labeled('Só consulta', ro)), 1280, 800)

    rows = ''.join(team_row(*t, tags=tag('Ativa', 'ok'), right='', ro=True) for t in TEAM)
    content = (f'<div class="col" style="padding:0 20px;"><div class="row" style="margin-top:12px;gap:8px;"><h1 class="pf t22 grow">Equipe</h1>'
               f'<a class="icb" href="#" aria-label="Mudar ordem">{ico("list", 24)}</a></div><div style="margin:4px 0 12px;">{plan_pill()}</div>'
               f'<div class="grp" role="list">{rows}</div>'
               f'<div class="cat" style="margin-top:16px;"><h2 class="hl">Desativadas</h2></div>'
               f'<div class="grp">{team_row("juliana", "Juliana", "Lash designer", "Desativada em 28/11", tags=tag("Desativada", "mute"), right="", ro=True)}</div></div>')
    bottom = f'<div class="pbar">{btn("Adicionar profissional", "pri", "plus", style="width:100%;")}</div>'
    doc('V2-NGW-09-Equipe-celular.dc.html', 'NGW-09 Equipe · celular',
        phone(content, top=phone_inner_top('', 'Voltar para Salão'), bottom=bottom), 390, 844)


# ----------------------------------------------------------------------- NGW-10
def pro_head(key, name, status, actions, tabs_on='Perfil', tabs=True):
    t = seg(['Perfil', 'Serviços', 'Jornada', 'Portfólio'], tabs_on).replace('role="radiogroup"', 'role="tablist" aria-label="Partes do cadastro"').replace('role="radio"', 'role="tab"').replace('aria-checked', 'aria-selected') if tabs else ''
    return (f'<div class="col" style="padding:8px 24px 16px;flex:none;"><div class="row" style="height:44px;gap:8px;">'
            f'<a class="lk" href="V2-NGW-09-Equipe.dc.html" style="padding:0;">{ico("chev-l", 18)}Equipe</a><span class="grow"></span>{actions}</div>'
            f'<div class="row" style="gap:12px;height:48px;">{photo(key, 44) if key else initials(name[:2].upper(), 44, 16)}<h1 class="pf t22">{name}</h1>{status}<span class="grow"></span>{t}</div></div>')


def actbar(saving=False):
    if saving:
        return f'<div class="actbar"><span class="cap mut grow">Salvando...</span>{spin_btn("Salvando...", style="height:44px;")}</div>'
    return (f'<div class="actbar"><span class="cap mut grow">{ico("edit", 16, style="display:inline-block;vertical-align:-3px;margin-right:6px;")}Mudanças não salvas</span>'
            f'{btn("Descartar mudanças", "txt", sm=True)}{btn("Salvar", "pri", sm=True)}</div>')


def ana_actions():
    return btn('Ver folgas', 'txt', 'cal-x', sm=True, href='V2-NGW-12-Folgas.dc.html') + btn('Desativar', 'dngo', sm=True, href='V2-NGW-16-Desativar.dc.html')


def profile_form(locked=False, who='ana'):
    lk = ' locked' if locked else ''
    left = (f'<section class="sec{lk}" aria-labelledby="p1"><h2 class="hl" id="p1">Perfil público</h2>'
            f'<div class="row" style="gap:16px;margin-top:16px;">{photo("ana", 88)}<div class="col" style="gap:2px;"><span class="b14 sb">Foto</span>'
            f'<span class="cap mut">Rosto bem visível, luz natural.</span><div class="row"><a class="lk" href="V2-NGW-15-Enviar.dc.html" style="padding-left:0;">{ico("upload", 18)}Trocar</a><a class="lk dn" href="#">{ico("trash", 18)}Tirar</a></div></div></div>'
            f'<div class="grid2" style="margin-top:16px;">{field("Nome de exibição", "Ana Paula", counter="9/40")}{field("Especialidade curta", "Cabeleireira · coloração", counter="24/40")}</div>'
            f'<div style="margin-top:16px;">{field("Especialidades", "Coloração, mechas, cortes e escova", counter="34/80", hint="Aparece no perfil dela.")}</div>'
            f'<div class="fl" style="margin-top:16px;"><span class="lb">Apresentação</span><div class="area focus" style="min-height:96px;">Há 12 anos cuidando de cabelos. Adoro transformar a cor sem perder a saúde dos fios.<span class="caret"></span></div>'
            f'<div class="hint"><span>Escreva como ela se apresentaria.</span><span>84/300</span></div></div></section>')
    if who == 'juliana':
        left = left.replace('Coloração, mechas, cortes e escova', 'Extensão de cílios fio a fio e lash lifting').replace('34/80', '42/80').replace(
            'Há 12 anos cuidando de cabelos. Adoro transformar a cor sem perder a saúde dos fios.', 'Cílios naturais e leves, do jeito que você gosta.').replace('84/300', '48/300')
    thumbs = ''.join(f'<img src="{src(k)}" alt="" style="width:72px;height:72px;border-radius:12px;object-fit:cover;display:block;">' for k in ('pa1', 'pa2', 'pa3'))
    right = (f'<section class="sec" style="padding:20px;"><h2 class="hl" style="font-size:16px;line-height:22px;">Como a cliente vê</h2>'
             f'<div class="card" style="margin-top:12px;padding:16px;box-shadow:0 4px 12px rgba(107,59,82,.08);border:1px solid #EBDDDC;">'
             f'<div class="row" style="gap:12px;">{photo("ana", 56)}<div class="col"><span class="lbl">Ana Paula</span><span class="cap mut">Cabeleireira · coloração e mechas</span></div></div>'
             + (f'<div class="row" style="gap:8px;margin-top:12px;">{thumbs}</div>' if who != 'juliana' else '<p class="cap mut" style="margin:10px 0 0;">Ela não aparece para as clientes enquanto estiver desativada.</p>') + '</div>' +
             f'<p class="cap mut" style="margin:10px 0 0;">O anel da foto usa a cor do salão.</p></section>'
             f'<section class="sec" style="padding:20px;margin-top:16px;"><h2 class="hl" style="font-size:16px;line-height:22px;">Portfólio</h2>'
             f'<p class="b14" style="margin:6px 0 8px;">14 de 30 fotos, cada uma ligada a um serviço que ela faz.</p>'
             f'{btn("Abrir o portfólio", "out", "image", sm=True, href="V2-NGW-15-Portfolio.dc.html")}</section>')
    return left, right


def two_col(left, right, w=340):
    return (f'<div class="ph-b"><div class="row" style="gap:24px;align-items:flex-start;"><div class="col grow">{left}</div>'
            f'<div class="col" style="width:{w}px;flex:none;">{right}</div></div></div>')


def week_rows(sat_bad=True, salon=False, ro=False):
    def rng(a, b, bad=False, chg=False):
        c = ' bad' if bad else (' chg' if chg else '')
        return f'<div class="row" style="gap:8px;"><span class="time{c}">{a}</span><span class="mut">às</span><span class="time{c}">{b}</span></div>'
    days = [
        ('Domingo', None), ('Segunda', None),
        ('Terça', [('09:00', '19:00')]), ('Quarta', [('09:00', '12:00'), ('13:00', '20:00')]),
        ('Quinta', [('09:00', '19:00')]), ('Sexta', [('09:00', '19:00')]),
        ('Sábado', [('08:00', '18:00' if sat_bad else '14:00')]),
    ]
    out = []
    for name, ranges in days:
        if not ranges:
            mid = f'<span class="b14 mut" style="height:44px;display:flex;align-items:center;">{"Fechado" if salon else "Não atende"}</span>'
            sw = switch(False)
        else:
            bad = sat_bad and name == 'Sábado' and not salon
            mid = '<div class="col" style="gap:8px;width:100%;">' + ''.join(rng(a, b, bad=bad and i == 0) for i, (a, b) in enumerate(ranges))
            mid += '</div>'
            sw = switch(True)
        add = '' if ro or not ranges else f'<a class="icb" href="#" aria-label="Adicionar faixa na {name.lower()}">{ico("plus", 22)}</a>'
        errh = ''
        if ranges and sat_bad and name == 'Sábado' and not salon:
            errh = f'<span class="err-t" style="flex-basis:100%;padding-left:108px;margin:-2px 0 4px;">{ico("warn", 14)}A jornada precisa caber no horário do salão: no sábado o salão fecha às 14h.</span>'
        out.append(f'<div class="dayrow" style="flex-wrap:wrap;row-gap:6px;"><span class="dn">{name}</span><div style="height:44px;display:flex;align-items:center;">{sw}</div><div class="grow">{mid}</div>{add}{errh}</div>')
    return ''.join(out)


def ngw10():
    l, r = profile_form()
    doc('V2-NGW-10-Profissional.dc.html', 'NGW-10 Profissional · perfil público',
        desk(pro_head('ana', 'Ana Paula', tag('Ativa', 'ok'), ana_actions()) + two_col(l, r) + actbar(), side='team'), 1280, 800)

    # services tab
    def svc(name, on, sub=''):
        s = f'<span class="meta" style="margin-top:0;">{sub}</span>' if sub else ''
        return (f'<div class="row" role="checkbox" aria-checked="{"true" if on else "false"}" style="gap:12px;min-height:52px;border-top:1px solid #EBDDDC;">'
                f'{checkbox(on)}<span class="col grow"><span class="b14 sb">{name}</span>{s}</span></div>')
    left = (f'<section class="sec"><h2 class="hl">Serviços que ela faz</h2><p class="b14 mut" style="margin:4px 0 8px;">Preço e duração são os mesmos para qualquer profissional.</p>'
            f'<div class="cat" style="height:36px;"><i style="background:{ACC};"></i><span class="lbl">Cabelo</span></div>'
            f'{svc("Escova modelada", False, "R$ 70,00 · 50 min")}'
            f'{note("<strong>2 horários marcados</strong> com Ana Paula em Escova modelada continuam valendo e ficam marcados na agenda para você decidir.", "info", style="margin:4px 0 8px 34px;")}'
            f'{svc("Corte feminino", True, "R$ 90,00 · 50 min")}{svc("Coloração", False, "a partir de R$ 180,00")}'
            f'{note("<strong>Ninguém mais faz Coloração:</strong> a cliente deixa de ver este serviço.", "warn", style="margin:4px 0 8px 34px;")}'
            f'{svc("Hidratação profunda", True, "Pausado")}</section>')
    right = (f'<section class="sec" style="padding:20px;"><h2 class="hl" style="font-size:16px;line-height:22px;">Antes de salvar</h2>'
             f'<p class="b14" style="margin:6px 0 0;">Desmarcar um serviço não muda nenhum horário já marcado. Ao salvar, a folha "O que muda" mostra a lista para você confirmar.</p></section>')
    doc('V2-NGW-10-Servicos.dc.html', 'NGW-10 Profissional · serviços que faz (desmarcando)',
        desk(pro_head('ana', 'Ana Paula', tag('Ativa', 'ok'), ana_actions(), 'Serviços') + two_col(left, right) + actbar(), side='team'), 1280, 800)

    # schedule tab
    left = (f'<section class="sec" style="padding:20px 0 4px;"><div class="row" style="padding:0 20px 8px;gap:12px;"><div class="col grow"><h2 class="hl">Jornada da semana</h2>'
            f'<span class="cap mut">{ico("clock", 14, style="display:inline-block;vertical-align:-2px;margin-right:4px;")}Horários no horário de Brasília</span></div>'
            f'{btn("Igual ao horário do salão", "out", sm=True)}</div>{week_rows()}</section>')
    salon = ''.join(f'<div class="row" style="min-height:32px;"><span class="b14 grow">{d}</span><span class="b14 {"mut" if h == "Fechado" else ""}">{h}</span></div>'
                    for d, h in [('Dom e seg', 'Fechado'), ('Ter, qui e sex', '09:00 às 19:00'), ('Quarta', '09:00 às 12:00<br>13:00 às 20:00'), ('Sábado', '08:00 às 14:00')])
    right = (f'<section class="sec" style="padding:20px;"><h2 class="hl" style="font-size:16px;line-height:22px;">Horário do salão</h2>'
             f'<p class="cap mut" style="margin:4px 0 8px;">A jornada precisa caber nele.</p>{salon}'
             f'<a class="lk" href="V2-NGW-11-Horarios.dc.html" style="padding:0;margin-top:8px;">{ico("clock", 18)}Mudar o horário do salão</a></section>')
    doc('V2-NGW-10-Jornada.dc.html', 'NGW-10 Profissional · jornada (erro: passa do horário do salão)',
        desk(pro_head('ana', 'Ana Paula', tag('Ativa', 'ok'), ana_actions(), 'Jornada') + two_col(left, right, 300) + actbar(), side='team'), 1280, 800)

    # deactivated
    acts = btn('Apagar dados pessoais', 'dngo', 'trash', sm=True, href='V2-NGW-10-Apagar.dc.html') + btn('Reativar', 'pri', 'play', sm=True)
    l, r = profile_form(who='juliana')
    l = l.replace('"Cabeleireira · coloração", counter="24/40"', '"Lash designer · cílios", counter="22/40"').replace('Cabeleireira · coloração</span>', 'Lash designer · cílios</span>').replace('>24/40<', '>22/40<').replace('Ana Paula', 'Juliana').replace(src('ana'), src('juliana')).replace('Cabeleireira · coloração e mechas', 'Lash designer · cílios').replace(' focus', '').replace('<span class="caret"></span>', '')
    r = r.replace('Ana Paula', 'Juliana').replace(src('ana'), src('juliana')).replace('Cabeleireira · coloração e mechas', 'Lash designer · cílios')
    banner_d = (f'<div class="banner bn-mute" role="status">{ico("user-x", 20)}<div><strong>Juliana está desativada desde 28/11.</strong> '
                f'Não aparece para as clientes, e o cadastro fica guardado. Folgas e bloqueios que ela tinha não voltam ao reativar.</div></div>')
    doc('V2-NGW-10-Desativada.dc.html', 'NGW-10 Profissional · desativada',
        desk(pro_head('juliana', 'Juliana', tag('Desativada', 'mute'), acts) + two_col(l, r), side='team', banner=banner_d), 1280, 800)

    # erase dialog
    items = ''.join(f'<li class="row" style="gap:10px;min-height:32px;">{ico("trash", 18, "#A3262E")}<span class="b14">{t}</span></li>'
                    for t in ['A foto', 'As especialidades e a apresentação', 'As 14 fotos do portfólio'])
    dlg = (f'<div class="dlg" role="alertdialog" aria-modal="true" aria-labelledby="e1" style="width:560px;">'
           f'<div class="dh"><h2 class="pf t22" id="e1">Apagar os dados pessoais de Juliana?</h2><a class="icb" href="#" aria-label="Fechar">{ico("close", 24)}</a></div>'
           f'<div class="db"><ul style="list-style:none;margin:0;padding:0;">{items}</ul>'
           f'{note("<strong>Isso não dá para desfazer.</strong> Os arquivos saem do armazenamento em até 24 horas. O nome continua só nos horários passados e no histórico do salão.", "warn", style="margin-top:12px;")}</div>'
           f'<div class="df">{btn("Apagar dados", "dng")}{btn("Voltar", "txt")}</div></div>')
    doc('V2-NGW-10-Apagar.dc.html', 'NGW-10 Profissional · apagar dados pessoais',
        desk(pro_head('juliana', 'Juliana', tag('Desativada', 'mute'), acts) + two_col(l, r), side='team', banner=banner_d,
             overlay='<div class="dim2"></div>' + dlg), 1280, 800)

    # states
    loading = (f'<div class="card" style="padding:20px;display:flex;flex-direction:column;gap:12px;"><div class="row" style="gap:12px;">{sk("48px", 48, 24, "flex:none;")}{sk("40%", 18)}</div>'
               f'{sk("100%", 52, 14)}{sk("100%", 52, 14)}{sk("100%", 96, 14)}</div>')
    erased = (f'<div class="card" style="padding:20px;"><div class="row" style="gap:12px;">{initials("JU", 48, 16)}<div class="col grow"><span class="lbl">Juliana</span>'
              f'<span class="cap mut">Dados apagados em 12/01/2026</span></div>{tag("Desativada", "mute")}</div>'
              f'<p class="b14" style="margin:12px 0 12px;">Sem foto, especialidades, apresentação e portfólio. Pode ser reativada, e volta assim.</p>{btn("Reativar", "out", "play", sm=True)}</div>')
    other = f'<div class="card" style="padding:20px;">{state("Não encontramos esta profissional", "Ela pode ser de outro salão ou o endereço está incompleto.", "question", btn("Ver a equipe", "pri", sm=True))}</div>'
    limit = (f'<div class="dlgc"><div class="dh"><h2 class="pf t22">Seu plano está no limite</h2></div><div class="db b14">'
             f'Seu plano Flor permite 3 profissionais ativas. Para ativar mais uma, o plano Buquê permite 5. Fale com a Horélia para mudar de plano.</div>'
             f'<div class="df">{btn("Falar com a Horélia", "pri", "chat")}{btn("Agora não", "txt")}</div></div>')
    refused = (f'<div class="card" style="padding:20px;">{note("<strong>Esta profissional está desativada.</strong> Reative para lançar folgas ou bloqueios.", "err")}'
               f'<p class="cap mut" style="margin:10px 0 0;">Mesma recusa na agenda (bloquear) e em Folgas.</p></div>')
    offline = f'<div class="card" style="padding:20px;">{state("Você está sem conexão", "O cadastro aparece assim que a internet voltar.", "wifi-off", btn("Tentar de novo", "pri", sm=True))}</div>'
    doc('V2-NGW-10-Estados.dc.html', 'NGW-10 Profissional · estados e recusas',
        sheet(labeled('Carregando', loading) + labeled('Dados apagados', erased) + labeled('De outro salão ou não existe, por link', other)
              + labeled('Reativar no limite do plano', limit) + labeled('Folga ou bloqueio numa desativada', refused) + labeled('Sem internet', offline)), 1280, 800)

    # own view on the phone (professional with login, spec 010)
    lockrow = lambda t, v: (f'<div class="row" style="gap:12px;min-height:52px;border-top:1px solid #EBDDDC;"><span class="col grow"><span class="b14 sb">{t}</span>'
                            f'<span class="meta" style="margin-top:0;">{v}</span></span>{ico("lock", 18, "#7A5A67")}</div>')
    content = (f'<div class="col" style="padding:12px 20px 0;gap:14px;"><h1 class="pf t22">Meu perfil</h1>'
               f'<div class="row" style="gap:14px;">{photo("bianca", 64)}<a class="lk" href="#" style="padding-left:0;">{ico("upload", 18)}Trocar foto</a></div>'
               f'{field("Especialidade curta", "Manicure · unhas em gel", counter="23/40")}'
               f'<div class="fl"><span class="lb">Apresentação</span><div class="area" style="min-height:80px;">Unhas delicadas e duradouras, com muito capricho.</div></div>'
               f'<div class="card" style="padding:4px 16px 4px;"><div class="row" style="min-height:44px;"><span class="lbl grow">Definidos pela dona</span></div>'
               f'{lockrow("Serviços que faço", "Manicure em gel, Alongamento, Esmaltação e Spa dos pés")}{lockrow("Minha jornada", "Ter a sáb · 09:00 às 19:00")}</div>'
               f'<a class="li card" href="V2-NGW-12-Propria-celular.dc.html" style="min-height:56px;">{ico("cal-x", 22)}<span class="lbl grow">Minhas folgas</span>{ico("chev-r", 20, "#6B3B52")}</a></div>')
    bottom = f'<div class="pbar">{btn("Salvar", "pri", style="width:100%;")}</div>'
    doc('V2-NGW-10-Propria-celular.dc.html', 'NGW-10 Profissional · a própria profissional, celular',
        phone(content, top=phone_inner_top('', 'Voltar'), bottom=bottom), 390, 844)


# --------------------------------------------------------------- NGW-16 (team)
def deactivate_body(compact=False):
    rows = [('Seg, 08/12', '10:00', 'Fernanda Lima', 'Extensão de cílios'), ('Qua, 10/12', '14:30', 'Camila Rocha', 'Extensão de cílios'),
            ('Sex, 12/12', '09:00', 'Luana Martins', 'Lash lifting')]
    lst = ''.join(appt_row(d, t, c, s, 'Juliana') for d, t, c, s in (rows[:1] if compact else rows))
    more = (f'<a class="lk" href="#" style="padding:0;height:40px;">e mais {15 if compact else 13} horários · Ver na agenda{ico("chev-r", 18)}</a>')
    b1 = (f'<div class="blk"><div class="num"><b>16</b><span class="b14 sb grow">horários marcados continuam valendo</span></div>'
          f'<p class="cap mut" style="margin:2px 0 0 40px;">Ficam marcados na agenda para você decidir: manter ou cancelar com aviso.</p>{lst}{more}</div>')
    b2 = (f'<div class="blk"><div class="num"><b>3</b><span class="b14 sb grow">deixam de valer e não voltam se ela for reativada</span></div>'
          f'<p class="b14" style="margin:4px 0 0 40px;">Folga em 20/12 · bloqueios em 09/12 (14:00 às 15:00) e 16/12 (dia todo)</p></div>')
    b3 = (f'<div class="blk" style="border-color:#FBF0DC;background:#FBF0DC;"><div class="bh">{ico("warn", 20, "#8A5A0B")}'
          f'<span class="b14"><strong style="color:#8A5A0B;">Ninguém mais faz Extensão de cílios:</strong> a cliente deixa de ver este serviço.</span></div></div>')
    b4 = (f'<div class="blk"><div class="bh">{ico("eye-off", 20, "#6B3B52")}<span class="b14">Juliana some do perfil do salão para as clientes. O cadastro fica guardado.</span></div></div>')
    return b1 + b2 + b3 + b4


def ngw16_team():
    from s09_10 import team_page as tp
    dlg = (f'<div class="dlg" role="alertdialog" aria-modal="true" aria-labelledby="dz" style="width:640px;">'
           f'<div class="dh" style="padding-top:20px;"><h2 class="pf t22" id="dz">Desativar Juliana?</h2><a class="icb" href="#" aria-label="Fechar">{ico("close", 24)}</a></div>'
           f'<div class="db" style="padding-top:8px;">{deactivate_body()}</div>'
           f'<div class="df" style="flex-direction:row;justify-content:flex-end;gap:12px;padding-top:16px;padding-bottom:20px;">{btn("Voltar", "txt")}{btn("Desativar Juliana", "dng")}</div></div>')
    page = tp(over=True)
    doc('V2-NGW-16-Desativar.dc.html', 'NGW-16 O que muda · desativar uma profissional (lista longa)',
        desk(page, side='team', overlay='<div class="dim2"></div>' + dlg), 1280, 800)

    sheet_html = (f'<div class="dim" style="z-index:5;"></div><div class="sheet" role="alertdialog" aria-modal="true" aria-labelledby="dc" style="top:96px;">'
                  f'<span class="handle" aria-hidden="true"></span><div class="row" style="padding:12px 12px 0 20px;"><h2 class="pf t22 grow" id="dc">Desativar Juliana?</h2>'
                  f'<a class="icb" href="#" aria-label="Fechar">{ico("close", 24)}</a></div>'
                  f'<div class="col" style="flex:1;min-height:0;overflow:hidden;padding:8px 20px 0;">{deactivate_body(compact=True).replace("margin:2px 0 0 40px", "margin:2px 0 0").replace("margin:4px 0 0 40px", "margin:4px 0 0")}</div>'
                  f'<div class="pbar" style="box-shadow:none;border-top:1px solid #EBDDDC;">{btn("Desativar Juliana", "dng", style="width:100%;")}{btn("Voltar", "txt", style="width:100%;height:44px;")}</div></div>')
    rows = ''.join(team_row(*t, tags=tag('Ativa', 'ok'), right='', ro=True) for t in TEAM)
    content = (f'<div class="col" style="padding:0 20px;"><h1 class="pf t22" style="margin-top:12px;">Equipe</h1><div class="grp" style="margin-top:12px;">{rows}</div></div>')
    doc('V2-NGW-16-Celular.dc.html', 'NGW-16 O que muda · folha no celular',
        f'<main class="scr phone"><div style="height:47px;flex:none;"></div>{phone_inner_top("", "Voltar para Salão")}{content}{sheet_html}</main>', 390, 844)


def ngw16():
    ngw16_team()


if __name__ == '__main__':
    ngw09()
    ngw10()
    ngw16_team()
