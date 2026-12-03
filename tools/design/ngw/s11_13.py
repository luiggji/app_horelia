from common import *

NOTES = {
    '11': 'Horários do salão: uma ou mais faixas por dia, ou fechado, sempre com o fuso escrito ("horário de Brasília"); o computador da dona nunca decide. Diminuir um dia em que jornadas ficariam de fora mostra a folha "O que muda" e grava o salão e as jornadas juntos (escolha 3). Fechamento ou feriado sobre horário marcado é recusado com a lista. Feriado nacional começa fechado; a dona abre nos que quiser.',
    '12': 'Folgas e ausências: dona e gerência lançam para qualquer profissional ativa; a profissional com login, só para si. Motivo é interno: a cliente nunca vê a folga nem o motivo, só o horário ocupado. Sobre horário marcado é recusado com a lista. Cancelar uma folga que já começou encerra só o resto, e a lista de espera é avisada.',
    '13': 'Regras: as sete regras da agenda, cada uma com a frase do que faz para a cliente, o padrão da Horélia e "Voltar ao padrão". O limite aparece escrito no erro. Antes de salvar: "Vale para os agendamentos novos". Toda mudança vai para o histórico do salão (quem, quando, antes e depois). Gerência e profissional só consultam.',
}

TZ = f'<span class="cap mut">{ico("clock", 14, style="display:inline-block;vertical-align:-2px;margin-right:4px;")}Horários no horário de Brasília</span>'


def rng(a, b, cls=''):
    return f'<div class="row" style="gap:8px;"><span class="time {cls}">{a}</span><span class="mut">às</span><span class="time {cls}">{b}</span></div>'


def salon_week(sat_change=True, errors=False, ro=False):
    days = [('Domingo', None), ('Segunda', None), ('Terça', [('09:00', '19:00')]),
            ('Quarta', [('09:00', '12:00'), ('13:00', '20:00')]), ('Quinta', [('09:00', '19:00')]),
            ('Sexta', [('09:00', '19:00')]), ('Sábado', [('08:00', '14:00' if sat_change else '18:00')])]
    out = []
    for name, ranges in days:
        err = ''
        if not ranges:
            mid = '<span class="b14 mut" style="height:44px;display:flex;align-items:center;">Fechado</span>'
            sw = switch(False)
        else:
            rows = []
            for i, (a, b) in enumerate(ranges):
                cls = ''
                if name == 'Sábado' and sat_change and not errors:
                    rows.append(f'<div class="row" style="gap:8px;"><span class="time">{a}</span><span class="mut">às</span><span class="time chg">{b}</span>'
                                f'<span class="cap mut" style="margin-left:4px;">antes: 18:00</span></div>')
                    continue
                if errors and name == 'Terça':
                    cls = 'bad'
                    a, b = '19:00', '09:00'
                if errors and name == 'Quarta' and i == 1:
                    cls = 'bad'
                    a = '11:30'
                if errors and name == 'Sexta':
                    cls = 'bad'
                    b = '01:00'
                rows.append(rng(a, b, cls))
            mid = '<div class="col" style="gap:8px;">' + ''.join(rows) + '</div>'
            sw = switch(True)
            msg = {'Terça': 'A faixa termina antes de começar.', 'Quarta': 'As faixas da quarta se sobrepõem: a segunda começa às 11:30, antes da primeira terminar.',
                   'Sexta': 'A faixa passa da meia-noite. Termine até as 23:59.'}
            if errors and name in msg:
                err = f'<span class="err-t" style="flex-basis:100%;padding-left:108px;margin:-2px 0 4px;">{ico("warn", 14)}{msg[name]}</span>'
        add = '' if ro or not ranges else f'<a class="icb" href="#" aria-label="Adicionar faixa na {name.lower()}">{ico("plus", 22)}</a>'
        out.append(f'<div class="dayrow" style="flex-wrap:wrap;row-gap:6px;"><span class="dn">{name}</span><div style="height:44px;display:flex;align-items:center;">{sw}</div>'
                   f'<div class="grow">{mid}</div>{add}{err}</div>')
    return ''.join(out)


def closures_card(ro=False):
    def cl(t, d):
        tr = '' if ro else f'<a class="icb" href="#" aria-label="Remover {t}" style="color:#A3262E;">{ico("trash", 20)}</a>'
        return (f'<div class="row" style="gap:12px;min-height:56px;border-top:1px solid #EBDDDC;">{ico("cal-x", 20, "#6B3B52")}'
                f'<span class="col grow"><span class="b14 sb">{t}</span><span class="meta" style="margin-top:0;">{d}</span></span>{tr}</div>')
    add = '' if ro else btn('Lançar fechamento', 'out', 'plus', sm=True, style='margin-top:12px;')
    return (f'<section class="sec" style="padding:20px;"><h2 class="hl" style="font-size:16px;line-height:22px;">Fechamentos</h2>'
            f'<p class="cap mut" style="margin:4px 0 8px;">Recessos e feriados da cidade.</p>'
            f'{cl("Recesso de fim de ano", "24/12 a 02/01")}{cl("Aniversário da cidade", "13/06 · feriado municipal")}{add}</section>')


def holidays_card(ro=False):
    hs = [('25/12', 'Natal', False), ('01/01', 'Confraternização Universal', False), ('26/03', 'Sexta-feira Santa', False), ('21/04', 'Tiradentes', True)]
    rows = ''.join(f'<div class="row" role="switch" aria-checked="{"true" if o else "false"}" style="gap:12px;min-height:52px;border-top:1px solid #EBDDDC;">'
                   f'<span class="b14 sb" style="width:48px;">{d}</span><span class="b14 grow">{n}</span><span class="cap {"" if o else "mut"}" style="width:52px;text-align:right;">{"Aberto" if o else "Fechado"}</span>{switch(o)}</div>'
                   for d, n, o in hs)
    return (f'<section class="sec" style="padding:20px;margin-top:16px;"><h2 class="hl" style="font-size:16px;line-height:22px;">Feriados nacionais</h2>'
            f'<p class="cap mut" style="margin:4px 0 8px;">Fechado por padrão. Ligue para abrir neste dia.</p>{rows}</section>')


def hours_page(errors=False, ro=False, bar=True):
    right = ro_badge() if ro else ''
    head = f'<div class="ph-h"><div class="col"><h1 class="pf t22">Horários do salão</h1>{TZ}</div><span class="grow"></span>{right}</div>'
    left = (f'<section class="sec" style="padding:16px 0 4px;"><div class="row" style="padding:0 20px 8px;"><h2 class="hl grow">Semana</h2>'
            f'<span class="cap mut">A cliente vê na aba Sobre</span></div>{salon_week(sat_change=not errors, errors=errors, ro=ro)}</section>')
    right_col = closures_card(ro) + holidays_card(ro)
    body = (f'<div class="ph-b"><div class="row" style="gap:24px;align-items:flex-start;"><div class="col grow">{left}</div>'
            f'<div class="col" style="width:340px;flex:none;">{right_col}</div></div></div>')
    b = ''
    if bar and not ro:
        msg = 'Confira as 3 faixas marcadas.' if errors else 'Mudanças não salvas'
        cls = 'err-t' if errors else 'cap mut'
        b = (f'<div class="actbar"><span class="{cls} grow" style="font-size:12px;">{ico("warn" if errors else "edit", 16, style="display:inline-block;vertical-align:-3px;margin-right:6px;")}{msg}</span>'
             f'{btn("Descartar mudanças", "txt", sm=True)}{btn("Salvar", "pri", sm=True)}</div>')
    return head + body + b


# ----------------------------------------------------------------------- NGW-11
def ngw11():
    doc('V2-NGW-11-Horarios.dc.html', 'NGW-11 Horários do salão · sábado diminuído',
        desk(hours_page(), side='hours'), 1280, 800)

    def jrow(name, key, before, after):
        return (f'<div class="row" style="gap:12px;min-height:52px;border-top:1px solid #EBDDDC;">{photo(key, 32)}<span class="b14 sb grow">{name}</span>'
                f'<span class="b14 mut" style="text-decoration:line-through;">{before}</span>{ico("back", 16, "#7A5A67", "transform:rotate(180deg);")}<span class="b14 sb">{after}</span></div>')
    out_rows = [('Sáb, 13/12', '15:00', 'Maria Souza', 'Coloração', 'Ana Paula'), ('Sáb, 13/12', '16:30', 'Aline Duarte', 'Lash lifting', 'Carla'),
                ('Sáb, 20/12', '14:00', 'Paula Ramos', 'Escova modelada', 'Ana Paula')]
    dlg = (f'<div class="dlg" role="dialog" aria-modal="true" aria-labelledby="h1x" style="width:620px;">'
           f'<div class="dh" style="padding-top:20px;"><h2 class="pf t22" id="h1x">Diminuir o sábado?</h2><a class="icb" href="#" aria-label="Fechar">{ico("close", 24)}</a></div>'
           f'<div class="db" style="padding-top:8px;"><p class="b14" style="margin:0 0 12px;">O salão passa a fechar às 14:00 no sábado, no horário de Brasília.</p>'
           f'<div class="blk" style="padding:12px 16px 4px;"><div class="num" style="margin-bottom:8px;"><b>2</b><span class="b14 sb">A jornada de Ana Paula e de Carla passa a terminar às 14:00 no sábado</span></div>'
           f'{jrow("Ana Paula", "ana", "08:00 às 18:00", "08:00 às 14:00")}{jrow("Carla", "carla", "10:00 às 18:00", "10:00 às 14:00")}</div>'
           f'<div class="blk"><div class="num"><b>5</b><span class="b14 sb">horários marcados ficam fora da jornada e continuam valendo</span></div>'
           f'{"".join(appt_row(*r) for r in out_rows)}<a class="lk" href="#" style="padding:0;height:36px;">e mais 2 horários · Ver na agenda{ico("chev-r", 18)}</a></div></div>'
           f'<div class="df" style="flex-direction:row;justify-content:flex-end;gap:12px;padding-top:16px;padding-bottom:20px;">{btn("Voltar", "txt")}{btn("Salvar horário e jornadas", "pri")}</div></div>')
    doc('V2-NGW-11-Ajuste.dc.html', 'NGW-11 Horários · diminuir o sábado ajusta as jornadas (escolha 3B)',
        desk(hours_page(), side='hours', overlay='<div class="dim2"></div>' + dlg), 1280, 800)

    doc('V2-NGW-11-Erros.dc.html', 'NGW-11 Horários · faixas com erro',
        desk(hours_page(errors=True), side='hours'), 1280, 800)

    # dialogs: closure form, holiday refusal, read-only, loading
    closure = (f'<div class="dlgc"><div class="dh"><h2 class="pf t22">Lançar fechamento</h2><a class="icb" href="#" aria-label="Fechar">{ico("close", 24)}</a></div>'
               f'<div class="db"><div class="fl"><span class="lb">Tipo</span><div class="row" style="gap:8px;"><span class="chip on">Recesso</span><span class="chip">Feriado da cidade</span></div></div>'
               f'<div style="margin-top:12px;">{field("Nome", "Recesso de fim de ano")}</div>'
               f'<div class="grid2" style="margin-top:12px;gap:12px;">{field("De", "24/12/2026", icon="cal")}{field("Até", "02/01/2027", icon="cal")}</div>'
               f'<p class="cap mut" style="margin:8px 0 0;">O salão aparece fechado nesses dias, e os horários livres somem.</p></div>'
               f'<div class="df">{btn("Lançar fechamento", "pri")}</div></div>')
    holiday = (f'<div class="dlgc"><div class="dh"><h2 class="pf t22">Não dá para fechar em 21/04</h2></div><div class="db">'
               f'<p class="b14" style="margin:0 0 12px;">Você abriu em Tiradentes e já há horários marcados nesse dia. Remarque ou cancele antes de fechar.</p>'
               f'<div class="blk" style="padding:4px 16px;">{appt_row("Qua, 21/04", "10:00", "Débora Nunes", "Corte feminino", "Ana Paula")}{appt_row("Qua, 21/04", "14:00", "Sônia Mendes", "Manicure em gel", "Bianca")}</div></div>'
               f'<div class="df">{btn("Entendi", "pri")}{btn("Ver na agenda", "txt", "ext")}</div></div>')
    ro = (f'<div class="card" style="padding:20px;"><div class="row" style="gap:8px;">{ro_badge()}<span class="cap mut">Só a dona muda os horários.</span></div>'
          f'<div class="col" style="margin-top:12px;">' + ''.join(f'<div class="row" style="min-height:36px;border-top:1px solid #EBDDDC;"><span class="b14 grow">{d}</span><span class="b14 {"mut" if h == "Fechado" else ""}">{h}</span></div>'
                                                             for d, h in [('Dom e seg', 'Fechado'), ('Ter, qui e sex', '09:00 às 19:00'), ('Quarta', '09:00 às 12:00 e 13:00 às 20:00'), ('Sábado', '08:00 às 14:00')]) +
          f'</div><p class="cap mut" style="margin:8px 0 0;">Horários no horário de Brasília</p></div>')
    doc('V2-NGW-11-Folhas.dc.html', 'NGW-11 Horários · lançar fechamento, recusa e só consulta',
        sheet(labeled('Lançar fechamento', closure) + labeled('Fechar um feriado com horário marcado', holiday) + labeled('Só consulta', ro)), 1280, 800)

    # phone
    days = [('Domingo', 'Fechado'), ('Segunda', 'Fechado'), ('Terça', '09:00 às 19:00'), ('Quarta', '09:00 às 12:00 e 13:00 às 20:00'),
            ('Quinta', '09:00 às 19:00'), ('Sexta', '09:00 às 19:00'), ('Sábado', '08:00 às 14:00')]
    lis = ''.join(f'<a class="li" href="#" style="min-height:56px;"><span class="col grow"><span class="b14 sb">{d}</span>'
                  f'<span class="meta" style="margin-top:0;">{h}</span></span>{ico("chev-r", 20, "#6B3B52")}</a>' for d, h in days)
    content = (f'<div class="col" style="padding:0 20px;"><h1 class="pf t22" style="margin-top:12px;">Horários do salão</h1>{TZ}'
               f'<div class="grp" style="margin-top:12px;">{lis}</div>'
               f'<div class="grp" style="margin-top:16px;"><a class="li" href="#" style="min-height:56px;">{ico("cal-x", 22)}<span class="col grow"><span class="lbl">Fechamentos</span>'
               f'<span class="meta">2 lançados</span></span>{ico("chev-r", 20, "#6B3B52")}</a><a class="li" href="#" style="min-height:56px;">{ico("calendar-days", 22)}'
               f'<span class="col grow"><span class="lbl">Feriados nacionais</span><span class="meta">aberto em 1</span></span>{ico("chev-r", 20, "#6B3B52")}</a></div></div>')
    doc('V2-NGW-11-Horarios-celular.dc.html', 'NGW-11 Horários · celular (cada dia abre uma folha)',
        phone(content, top=phone_inner_top('', 'Voltar para Salão')), 390, 844)


# ----------------------------------------------------------------------- NGW-12
TIMEOFF = [
    ('carla', 'Carla', 'Férias', '01/12 a 05/12 · dia inteiro', 'viagem', True),
    ('bianca', 'Bianca', 'Folga', 'Sáb, 13/12 · dia inteiro', '', False),
    ('bianca', 'Bianca', 'Outra ausência', 'Qui, 18/12 · 14:00 às 17:00', 'consulta médica', False),
    ('ana', 'Ana Paula', 'Férias', '06/01 a 15/01 · dia inteiro', 'viagem', False),
]


def to_row(key, name, kind, when, reason, current, ro=False):
    rs = f'<span class="meta" style="margin-top:2px;">{ico("lock", 12, style="display:inline-block;vertical-align:-1px;margin-right:4px;")}Motivo interno: {reason}</span>' if reason else ''
    cur = tag('Em curso', 'warn', 'clock') if current else ''
    act = '' if ro else (btn('Encerrar', 'txt', sm=True) if current else btn('Cancelar', 'txt', sm=True))
    return (f'<div class="li" role="listitem">{photo(key, 44)}<div class="col grow"><div class="row" style="gap:8px;"><span class="lbl">{name}</span>{tag(kind, "pink")}{cur}</div>'
            f'<span class="b14">{when}</span>{rs}</div>{act}</div>')


def timeoff_list(ro=False):
    cur = to_row(*TIMEOFF[0], ro=ro)
    nxt = ''.join(to_row(*t, ro=ro) for t in TIMEOFF[1:])
    return (f'<div class="cat"><h2 class="hl">Em curso</h2></div><div class="grp" role="list">{cur}</div>'
            f'<div class="cat"><h2 class="hl">Próximas</h2><span class="cap mut">3</span></div><div class="grp" role="list">{nxt}</div>')


def chips(on='Todas'):
    return '<div class="row" style="gap:8px;margin-bottom:8px;">' + ''.join(
        f'<span class="chip{" on" if c == on else ""}" role="radio" aria-checked="{"true" if c == on else "false"}">{c}</span>' for c in ['Todas', 'Ana Paula', 'Bianca', 'Carla']) + '</div>'


def timeoff_form(locked=False, refused=False, staff='Ana Paula', inactive=False):
    lk = ' locked' if locked else ''
    sel = select('Profissional', 'Juliana · desativada' if inactive else staff, icon=None, state='bad' if inactive else '')
    inact = f'<div class="err-t" style="margin-top:6px;">{ico("warn", 14)}Esta profissional está desativada.</div>' if inactive else ''
    kinds = '<div class="row" style="gap:8px;flex-wrap:wrap;">' + ''.join(
        f'<span class="chip{" on" if k == "Férias" else ""}">{k}</span>' for k in ['Folga', 'Férias', 'Bloqueio do dia', 'Outra ausência']) + '</div>'
    ref = ''
    if refused:
        ref = (f'<div class="note n-err" role="alert" style="margin-top:12px;">{ico("alert", 20)}<div><strong>Há horários marcados nesse período.</strong> Remarque ou cancele antes.'
               f'<div style="margin-top:6px;"><span class="sb">Qui, 08/01, 10:00</span> · Fernanda Lima, Coloração</div>'
               f'<a href="#" class="sb">Ver na agenda</a></div></div>')
    return (f'<div class="{lk}">{sel}{inact}<div class="fl" style="margin-top:14px;"><span class="lb">Tipo</span>{kinds}</div>'
            f'<div class="row" style="gap:12px;margin-top:14px;min-height:48px;" role="switch" aria-checked="true">{switch(True)}<span class="b14 sb">Dia inteiro</span></div>'
            f'<div class="grid2" style="gap:12px;margin-top:8px;">{field("De", "06/01/2027", icon="cal", state="bad" if refused else "")}{field("Até", "15/01/2027", icon="cal", state="bad" if refused else "")}</div>'
            f'{ref}<div class="fl" style="margin-top:14px;"><span class="lb">Motivo interno (opcional)</span><div class="inp">viagem</div>'
            f'<div class="hint"><span>Só a equipe vê. A cliente nunca vê a folga nem o motivo.</span></div></div></div>')


def ngw12():
    pane = (f'<aside class="pane" aria-labelledby="tf"><div class="pane-h"><h2 class="hl grow" id="tf" style="font-size:16px;">Lançar folga</h2>'
            f'<a class="icb" href="#" aria-label="Fechar">{ico("close", 24)}</a></div><div class="pane-b">{timeoff_form()}</div>'
            f'<div class="pane-f">{btn("Lançar folga", "pri")}</div></aside>')
    head = page_head('Folgas e ausências', '', '')
    body = f'<div class="ph-b" style="padding-right:432px;">{chips()}{timeoff_list()}</div>'
    doc('V2-NGW-12-Folgas.dc.html', 'NGW-12 Folgas e ausências · lançar folga (painel ao lado)',
        desk(head + body, side='timeoff', overlay=pane), 1280, 800)

    # refusals sheet
    refuse = f'<div class="card" style="padding:20px;">{timeoff_form(refused=True)}</div>'
    inactive = f'<div class="card" style="padding:20px;">{timeoff_form(inactive=True)}</div>'
    end = (f'<div class="dlgc"><div class="dh"><h2 class="pf t22">Encerrar as férias de Carla?</h2></div><div class="db b14">'
           f'As férias já começaram. Só o restante deixa de valer: de quarta, 03/12, em diante. Os horários livres voltam a aparecer, e quem está na lista de espera desses dias é avisada.</div>'
           f'<div class="df">{btn("Encerrar férias", "pri")}{btn("Voltar", "txt")}</div></div>')
    doc('V2-NGW-12-Recusas.dc.html', 'NGW-12 Folgas · recusa por horário marcado, desativada e encerrar',
        sheet(labeled('Sobre horário marcado', refuse) + labeled('Profissional desativada', inactive) + labeled('Cancelar uma folga que já começou', end)), 1280, 800)

    loading = f'<div class="grp">{sk_rows(3, pad="16px 20px")}</div>'
    empty = f'<div class="card" style="padding:24px 20px;">{state("Nenhuma folga marcada", "Lance folgas, férias e ausências da equipe. A cliente só vê o horário ocupado.", "cal-x", btn("Lançar folga", "pri", "plus", sm=True))}</div>'
    offline = f'<div class="card" style="padding:24px 20px;">{state("Você está sem conexão", "As folgas aparecem assim que a internet voltar.", "wifi-off", btn("Tentar de novo", "pri", sm=True))}</div>'
    error = f'<div class="card" style="padding:24px 20px;">{state("Algo deu errado do nosso lado", "Não foi nada que você fez. Tente de novo em instantes.", "warn", btn("Tentar de novo", "pri", sm=True))}</div>'
    saving = (f'<div class="card" style="padding:20px;"><div class="locked">{select("Profissional", "Ana Paula")}<div class="grid2" style="gap:12px;margin-top:12px;">{field("De", "06/01/2027", icon="cal")}{field("Até", "15/01/2027", icon="cal")}</div></div>'
              f'<div style="margin-top:16px;">{spin_btn("Lançando...", style="width:100%;")}</div></div>')
    filt = f'<div class="card" style="padding:24px 20px;">{state("Nenhuma folga da Bianca", "Ela não tem folga nem ausência marcada.", "cal", btn("Ver todas", "pri", sm=True))}</div>'
    doc('V2-NGW-12-Estados.dc.html', 'NGW-12 Folgas · estados',
        sheet(labeled('Carregando', loading) + labeled('Vazio', empty) + labeled('Salvando (trava)', saving)
              + labeled('Sem internet', offline) + labeled('Erro', error) + labeled('Filtro sem folga', filt), style='grid-template-rows:auto auto;'), 1280, 800)

    # own view on the phone
    rows = (f'<div class="li" role="listitem"><div class="col grow"><div class="row" style="gap:8px;"><span class="lbl">Folga</span></div><span class="b14">Sáb, 13/12 · dia inteiro</span></div>{btn("Cancelar", "txt", sm=True)}</div>'
            f'<div class="li" role="listitem"><div class="col grow"><div class="row" style="gap:8px;"><span class="lbl">Outra ausência</span></div><span class="b14">Qui, 18/12 · 14:00 às 17:00</span>'
            f'<span class="meta">{ico("lock", 12, style="display:inline-block;vertical-align:-1px;margin-right:4px;")}Motivo interno: consulta médica</span></div>{btn("Cancelar", "txt", sm=True)}</div>')
    content = (f'<div class="col" style="padding:0 20px;"><h1 class="pf t22" style="margin-top:12px;">Minhas folgas</h1>'
               f'<p class="b14 mut" style="margin:4px 0 0;">Só a equipe vê. A cliente vê só o horário ocupado.</p>'
               f'<div class="grp" style="margin-top:16px;">{rows}</div>'
               f'{note("A dona e a gerência também podem lançar e cancelar as suas folgas.", "info", style="margin-top:16px;")}</div>')
    bottom = f'<div class="pbar">{btn("Lançar folga", "pri", "plus", style="width:100%;")}</div>'
    doc('V2-NGW-12-Propria-celular.dc.html', 'NGW-12 Folgas · a própria profissional, celular',
        phone(content, top=phone_inner_top('', 'Voltar'), bottom=bottom), 390, 844)


# ----------------------------------------------------------------------- NGW-13
RULES = [
    ('Antecedência para marcar', '2', 'horas', 'A cliente marca até 2 horas antes do horário.', '30 min', True, 'De 0 a 24 horas'),
    ('Até quando dá para marcar', '60', 'dias', 'A cliente vê horários até 60 dias à frente.', '60 dias', False, 'De 1 a 365 dias'),
    ('Passo dos horários', '30', 'min', 'Os horários aparecem de 30 em 30 minutos: 09:00, 09:30...', '30 min', False, 'De 5 a 120 minutos'),
    ('Cancelar e remarcar sem problema', '48', 'horas', 'A cliente cancela ou remarca sem problema até 48 horas antes.', '24 horas', True, 'De 0 a 168 horas'),
    ('Tolerância de atraso', '15', 'min', 'O salão espera a cliente até 15 minutos depois do horário.', '15 min', False, 'De 0 a 120 minutos'),
    ('Horários futuros por cliente', '3', 'horários', 'Cada cliente pode ter até 3 horários marcados no salão.', '3 horários', False, 'De 1 a 20'),
]


def rule_card(title, val, unit, sentence, default, changed, rng_txt, err=False, ro=False):
    cls = ' bad' if err else (' focus' if changed and not ro else '')
    if ro:
        ctl = f'<span class="pf" style="font-size:22px;line-height:28px;">{val} <span class="b14 mut" style="font-family:Montserrat,sans-serif;">{unit}</span></span>'
    else:
        ctl = f'<div class="inp{cls}" style="width:150px;"><span class="grow">{val}</span><span class="unit">{unit}</span></div>'
    errh = f'<span class="err-t" style="margin-top:6px;">{ico("warn", 14)}{rng_txt}</span>' if err else ''
    foot = ''
    if not ro:
        foot = (f'<div class="row" style="gap:4px;margin-top:8px;min-height:32px;"><span class="cap mut grow">Padrão da Horélia: {default}</span>'
                + (f'<a class="lk" href="#" style="height:32px;padding:0 4px;font-size:12px;line-height:16px;">Voltar ao padrão</a>' if changed else '') + '</div>')
    return (f'<section class="sec" style="padding:16px 20px;"><h2 class="lbl" style="margin:0;font-size:14px;line-height:20px;">{title}</h2>'
            f'<div style="margin-top:10px;">{ctl}</div>{errh}<p class="b14" style="margin:10px 0 0;">{sentence}</p>{foot}</section>')


def nopref_card(ro=False, strip=False):
    if strip:
        return (f'<section class="sec row" style="padding:16px 20px;gap:16px;grid-column:1 / -1;"><div class="col grow"><h2 class="lbl" style="margin:0;font-size:14px;line-height:20px;">"Sem preferência" de profissional</h2>'
                f'<p class="b14" style="margin:4px 0 0;">A cliente pode deixar o salão escolher quem atende: vai a profissional menos ocupada no dia.</p>'
                + ('' if ro else '<span class="cap mut" style="margin-top:4px;">Padrão da Horélia: ligado</span>') + '</div>'
                f'<div class="row" style="gap:12px;min-height:48px;" role="switch" aria-checked="true">{"" if ro else switch(True)}<span class="b14 sb">Ligado</span></div></section>')
    return (f'<section class="sec" style="padding:16px 20px;"><h2 class="lbl" style="margin:0;font-size:14px;line-height:20px;">"Sem preferência" de profissional</h2>'
            f'<div class="row" style="gap:12px;margin-top:10px;min-height:52px;" role="switch" aria-checked="true">{switch(True) if not ro else ""}<span class="b14 sb">Ligado</span></div>'
            f'<p class="b14" style="margin:10px 0 0;">A cliente pode deixar o salão escolher quem atende: vai a profissional menos ocupada no dia.</p>'
            + ('' if ro else '<div class="row" style="margin-top:8px;min-height:32px;"><span class="cap mut">Padrão da Horélia: ligado</span></div>') + '</section>')


def rules_page(err=False, ro=False):
    right = ro_badge() if ro else btn('Histórico', 'txt', 'clock', sm=True)
    head = page_head('Regras de agendamento', right)
    cards = []
    for r in RULES:
        if err and r[0] == 'Até quando dá para marcar':
            r = (r[0], '400', r[2], 'A cliente vê horários até 400 dias à frente.', r[4], True, r[6])
            cards.append(rule_card(*r, err=True))
        else:
            cards.append(rule_card(*r, ro=ro))
    cards.append(nopref_card(ro, strip=True))
    body = f'<div class="ph-b"><div class="grid3" style="gap:16px;">{"".join(cards)}</div></div>'
    bar = '' if ro else (f'<div class="actbar">{ico("info", 18, "#6B3B52")}<span class="b14 grow">Vale para os agendamentos novos. Os já marcados seguem a regra de quando foram marcados.</span>'
                         f'{btn("Descartar mudanças", "txt", sm=True)}{btn("Salvar", "pri", sm=True)}</div>')
    return head + body + bar


def ngw13():
    doc('V2-NGW-13-Regras.dc.html', 'NGW-13 Regras de agendamento · duas regras mudadas',
        desk(rules_page(), side='rules'), 1280, 800)

    def ch(t, a, b):
        return (f'<div class="row" style="gap:10px;min-height:44px;border-top:1px solid #EBDDDC;"><span class="b14 grow">{t}</span><span class="b14 mut" style="text-decoration:line-through;">{a}</span>'
                f'{ico("back", 16, "#7A5A67", "transform:rotate(180deg);")}<span class="b14 sb">{b}</span></div>')
    confirm = (f'<div class="dlgc"><div class="dh"><h2 class="pf t22">Salvar as regras novas?</h2></div><div class="db">'
               f'{ch("Antecedência para marcar", "30 min", "2 horas")}{ch("Cancelar e remarcar", "24 horas", "48 horas")}'
               f'{note("Vale para os agendamentos novos. Os já marcados seguem a regra de quando foram marcados.", "info", style="margin-top:12px;")}</div>'
               f'<div class="df">{btn("Salvar regras", "pri")}{btn("Voltar", "txt")}</div></div>')
    err = rule_card('Até quando dá para marcar', '400', 'dias', 'A cliente vê horários até 400 dias à frente.', '60 dias', True, 'De 1 a 365 dias', err=True)
    hist = (f'<div class="card" style="padding:20px;"><h2 class="hl" style="font-size:16px;line-height:22px;">Histórico das regras</h2>'
            + ''.join(f'<div class="col" style="padding:10px 0;border-top:1px solid #EBDDDC;margin-top:{8 if i == 0 else 0}px;"><span class="b14"><span class="sb">{w}</span> · {t}</span><span class="cap mut">{d}</span></div>'
                      for i, (w, t, d) in enumerate([('Marina Alves', 'Cancelar e remarcar: de 24 horas para 48 horas', 'Hoje, 10:42'),
                                                     ('Marina Alves', 'Antecedência: de 30 minutos para 2 horas', 'Hoje, 10:42'),
                                                     ('Horélia', 'Regras padrão do salão', '20/11/2026, 09:00')])) + '</div>')
    ro = (f'<div class="col" style="gap:12px;"><div class="row" style="gap:8px;">{ro_badge()}<span class="cap mut">Só a dona muda as regras.</span></div>'
          f'{rule_card(*RULES[3], ro=True)}</div>')
    loading = (f'<div class="card" style="padding:20px;display:flex;flex-direction:column;gap:12px;">{sk("50%", 14)}{sk("150px", 52, 14)}{sk("90%", 10)}{sk("70%", 10)}</div>')
    saving = (f'<div class="card" style="padding:20px;"><div class="locked"><div class="inp" style="width:150px;"><span class="grow">2</span><span class="unit">horas</span></div></div><div style="margin-top:12px;">{spin_btn("Salvando...", style="width:100%;")}</div></div>')
    doc('V2-NGW-13-Estados.dc.html', 'NGW-13 Regras · erro, confirmar, histórico e estados',
        sheet(labeled('Valor fora do limite', err) + labeled('Confirmar antes de salvar', confirm) + labeled('Histórico (dona e suporte)', hist)
              + labeled('Só consulta', ro) + labeled('Carregando', loading) + labeled('Salvando', saving)), 1280, 800)

    cards = rule_card(*RULES[0]) + '<div style="height:12px;"></div>' + rule_card(*RULES[3])
    content = f'<div class="col" style="padding:0 20px;"><h1 class="pf t22" style="margin:12px 0 12px;">Regras de agendamento</h1>{cards}</div>'
    bottom = (f'<div class="pbar"><span class="cap mut">Vale para os agendamentos novos.</span>{btn("Salvar", "pri", style="width:100%;")}</div>')
    doc('V2-NGW-13-Regras-celular.dc.html', 'NGW-13 Regras · celular',
        phone(content, top=phone_inner_top('', 'Voltar para Salão'), bottom=bottom), 390, 844)


if __name__ == '__main__':
    ngw11()
    ngw12()
    ngw13()
