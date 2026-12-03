"""NGW-24 to NGW-27 (spec 008): client list, client record, reschedule by the salon and
the record dialogs (merge request and erase)."""
from c008 import *

NOTES = {
    '24': 'Clientes: item novo no topo, para os três papéis. As fichas do salão, com e sem o app, da última visita mais recente para a mais antiga, com busca por pedaço do nome ou do celular, sem diferença de acento. Duas fichas com o mesmo celular (uma sem app e uma com) ganham "Pode ser a mesma cliente", só para a dona e a gerência; nada é juntado sozinho. A profissional vê só as clientes que atendeu ou vai atender (escolha 4).',
    '25': 'Ficha: celular com o WhatsApp do salão, "Tem o app" ou "Sem app", desde quando, os números e o histórico no salão (cada item abre o detalhe). A observação é do salão: até 500, com quem mudou e quando, e o aviso de que a cliente pode pedir uma cópia e de que dado de saúde não vai ali (escolha 8). Sem app: dona e gerência corrigem nome e celular; com o app, os dados são da conta. "Apagar dados da cliente" só para a dona.',
    '26': 'Remarcar pelo salão: troca o dia, a hora e a profissional de cada serviço; os serviços ficam (escolha 7). Livres como no app ou encaixe, com as mesmas recusas. O antigo sai e o novo entra juntos. A cliente com o app recebe "Seu horário mudou"; não conta como remarcação fora do prazo dela. Já começou, fechado ou cancelado: não remarca, e a tela diz a situação.',
    '27': 'Diálogos da ficha. Juntar: só para o par sugerido (mesmo celular), dona e gerência; a cliente recebe no app o pedido com os números, sem detalhe, e tem 7 dias. Recusou ou venceu: novo pedido só depois de 30 dias (escolha 3). Apagar: só a dona, só na ficha sem app; mostra antes quantos horários futuros são cancelados e o que fica sem nome. Na ficha com o app, só a observação é apagada.',
}
CSS = BOOK_CSS

LIVIA = CLIENTS[0]


# ----------------------------------------------------------------------- NGW-24
def clients_table(rows, role='dona', head=True):
    hd = ('<div class="row" style="height:44px;padding:0 16px 0 20px;gap:12px;border-bottom:1px solid #EBDDDC;">'
          '<span class="th8" style="width:52px;"></span><span class="th8 grow">Nome</span><span class="th8" style="width:170px;">Celular</span>'
          '<span class="th8" style="width:220px;">App</span><span class="th8" style="width:110px;">Última visita</span><span style="width:20px;"></span></div>') if head else ''
    out = []
    for i, (name, ph, app, last, ini) in enumerate(rows):
        dup = role != 'pro' and name == 'Aparecida Souza'
        d = tag('Pode ser a mesma cliente', 'warn', 'users') if dup else ''
        out.append(f'<a class="row" href="V2-NGW-25-Ficha.dc.html" style="min-height:56px;padding:6px 16px 6px 20px;gap:12px;color:#45243A;{"border-top:1px solid #EBDDDC;" if i else ""}">'
                   f'<span style="width:52px;">{initials(ini, 36, 12)}</span><span class="b14 sb grow">{name}</span><span class="b14" style="width:170px;">{ph}</span>'
                   f'<span class="row" style="width:220px;gap:6px;flex-wrap:wrap;">{app_tag(app)}{d}</span><span class="b14" style="width:110px;">{last}</span>{ico("chev-r", 20, "#6B3B52")}</a>')
    return f'<div class="grp" role="list">{hd}{"".join(out)}</div>'


def ngw24():
    head = page_head('Clientes', btn('Marcar', 'pri', 'cal-p', sm=True), '312 clientes no salão, com e sem o app')
    aside = (f'<aside class="col" style="width:296px;flex:none;gap:16px;">'
             f'<section class="card" style="padding:20px;"><div class="row" style="gap:10px;">{ico("users", 22, "#8A5A0B")}<h2 class="hl" style="font-size:16px;line-height:22px;">Pode ser a mesma cliente</h2></div>'
             f'<p class="b14" style="margin:8px 0 0;">1 par de fichas com o mesmo celular: uma sem app e uma com o app. Nada é juntado sem a cliente aceitar.</p>'
             f'<a class="lk" href="V2-NGW-25-Ficha.dc.html" style="margin:6px 0 0 -10px;">Ver o par{ico("chev-r", 18)}</a></section>'
             f'<section class="card" style="padding:20px;"><h2 class="hl" style="font-size:16px;line-height:22px;">Como as clientes chegam aqui</h2>'
             f'<ul style="list-style:none;margin:10px 0 0;padding:0;display:flex;flex-direction:column;gap:8px;">'
             f'<li class="row" style="gap:10px;align-items:flex-start;"><i class="dot"></i><span class="b14">Quando marcam pelo app no seu salão.</span></li>'
             f'<li class="row" style="gap:10px;align-items:flex-start;"><i class="dot"></i><span class="b14">Quando você marca para uma cliente nova.</span></li>'
             f'<li class="row" style="gap:10px;align-items:flex-start;"><i class="dot"></i><span class="b14">A Horélia nunca mostra quem tem conta e nunca marcou aqui.</span></li></ul></section></aside>')
    body = (f'<div class="ph-b"><div class="row" style="gap:24px;align-items:flex-start;"><div class="col grow" style="gap:16px;">'
            f'{search_field(style="max-width:520px;")}{clients_table(CLIENTS[:9])}</div>{aside}</div></div>')
    doc('V2-NGW-24-Clientes.dc.html', 'NGW-24 Clientes · dona e gerência, tela larga',
        shell(head + body, nav='clients', role='dona'), 1280, 800, CSS)

    def mini_list(rows, role='dona'):
        return '<div class="grp">' + ''.join(client_row(*r, dup=(role != 'pro' and r[0] == 'Aparecida Souza'), pad='10px 14px',
                                                       right=f'<span class="cap mut" style="flex:none;">{r[3]}</span>') for r in rows) + '</div>'
    loading = f'<div class="grp">{sk_rows(4, pad="12px 16px")}</div>'
    empty = mini_state('Nenhuma cliente ainda', 'Elas aparecem aqui quando marcam pelo app ou quando você marca para elas.', 'users', btn('Marcar para uma cliente', 'pri', sm=True))
    found = (search_field('cída', focus=True) + '<div style="height:8px;"></div>'
             + mini_list([CLIENTS[1], ('Cida Ferreira', '(43) 99218-3340', False, '2 out', 'CF')]))
    nores = card(search_field('Cidinha') + '<div class="col" style="text-align:center;padding:16px 0 4px;"><span class="b14 sb">Nenhuma cliente com "Cidinha"</span>'
                 f'<span class="cap mut" style="margin-top:4px;">Confira o nome ou busque por um pedaço do celular.</span><div style="margin-top:12px;">{btn("Marcar para uma cliente nova", "out", "user-plus", sm=True)}</div></div>')
    offline = mini_state('Você está sem conexão', 'A lista volta quando a internet voltar.', 'wifi-off', btn('Tentar de novo', 'pri', sm=True))
    end = mini_list(CLIENTS[7:9]) + '<p class="cap mut" style="text-align:center;margin:12px 0 0;">Fim da lista · 312 clientes</p>'
    pro = (note('Você vê as clientes que você atendeu ou vai atender.', 'info', 'eye') + '<div style="height:8px;"></div>'
           + mini_list([CLIENTS[0], CLIENTS[6]], role='pro'))
    phone_search = card(f'{search_field("9876")}<p class="cap mut" style="margin:8px 0 0;">Pedaço do celular também acha: 1 cliente.</p>')
    body = (labeled('Carregando (esqueleto)', loading) + labeled('Vazio', empty) + labeled('Busca sem acento: "cída" acha "Aparecida"', found)
            + labeled('Busca sem resultado', nores) + labeled('Sem internet', offline) + labeled('Fim da lista', end)
            + labeled('Profissional: só as clientes dela', pro) + labeled('Busca por pedaço do celular', phone_search))
    doc('V2-NGW-24-Estados.dc.html', 'NGW-24 Clientes · estados', sheet(body, cols='1fr 1fr 1fr 1fr', style='row-gap:12px;'), 1280, 800, CSS)

    rows = ''.join(client_row(*r, dup=r[0] == 'Aparecida Souza', pad='10px 14px') for r in CLIENTS[:6])
    content = (f'<div class="col" style="padding:12px 16px 0;"><div class="row"><h1 class="pf t22 grow">Clientes</h1>'
               f'{btn("Marcar", "pri", "cal-p", sm=True)}</div><div style="margin-top:12px;">{search_field()}</div>'
               f'<span class="th8" style="margin:16px 0 8px;">312 clientes</span><div class="grp">{rows}</div></div>')
    doc('V2-NGW-24-Clientes-celular.dc.html', 'NGW-24 Clientes · celular',
        phone(content, top=phone_salon_row('RL'), bottom='') .replace('<div class="col" style="flex:1', phone_tabs8('clients') + '<div class="col" style="flex:1', 1), 390, 844, CSS)


# ----------------------------------------------------------------------- NGW-25
HIST = [
    ('Sáb, 05/12', '08:30', 'Design de sobrancelhas', 'Carla', tag('Confirmado', 'ok', 'check') + tag('Encaixe', 'pink')),
    ('Sex, 14/11', '10:00', 'Manicure em gel', 'Bianca', tag('Concluído', 'mute', 'check')),
    ('Sex, 24/10', '15:00', 'Manicure em gel', 'Juliana', tag('Faltou', 'mute')),
    ('Qui, 02/10', '09:30', 'Design de sobrancelhas', 'Carla', tag('Cancelou', 'mute')),
    ('Sáb, 13/09', '10:00', 'Escova modelada', 'Ana Paula', tag('Concluído', 'mute', 'check')),
]


def hist_rows(items):
    return ''.join(f'<a class="hr" href="V2-NGW-04-Detalhe.dc.html" style="color:#45243A;"><span class="col" style="width:92px;flex:none;"><span class="b14 sb">{d}</span>'
                   f'<span class="cap mut">{t}</span></span><span class="col grow"><span class="b14 sb">{s}</span><span class="cap mut">com {p}</span></span>'
                   f'<span class="tags" style="margin:0;justify-content:flex-end;">{tg}</span>{ico("chev-r", 20, "#6B3B52")}</a>' for d, t, s, p, tg in items)


def stats(items):
    return '<div class="row" style="gap:12px;">' + ''.join(f'<div class="stat"><b>{n}</b><span class="cap mut">{t}</span></div>' for n, t in items) + '</div>'


NOTE_TEXT = 'Prefere horários de manhã e esmalte claro. Gosta de conversar pouco durante o atendimento.'
NOTICE = 'A cliente pode pedir uma cópia do que você escrever aqui. Não escreva dado de saúde: a ficha de saúde não é aqui.'


def note_card(text=NOTE_TEXT, state_='saved', compact=False):
    cnt = f'{len(text)}/500'
    area_cls = 'area focus' if state_ == 'edit' else 'area'
    if state_ == 'edit':
        foot = f'<div class="row" style="gap:8px;margin-top:12px;">{btn("Salvar", "pri", sm=True)}{btn("Desfazer", "txt", sm=True)}</div>'
        caret = '<span class="caret"></span>'
    else:
        foot = '<p class="cap mut" style="margin:10px 0 0;">Mudou por último: Renata Lopes, 28 nov, 16:10</p>'
        caret = ''
    return (f'<section class="card" style="padding:20px;"><div class="row" style="gap:10px;">{ico("note", 20, "#6B3B52")}<h2 class="hl grow" style="font-size:16px;line-height:22px;">Observação do salão</h2></div>'
            f'<div class="{area_cls}" style="margin-top:12px;min-height:{96 if compact else 120}px;">{text}{caret}</div>'
            f'<div class="hint" style="margin-top:6px;"><span>Só a equipe com acesso à ficha vê.</span><span>{cnt}</span></div>'
            f'{note(NOTICE, "info", "shield", style="margin-top:12px;font-size:13px;line-height:18px;")}{foot}</section>')


def record_header(role='dona', name='Aparecida Souza', has_app=False, ph='(43) 99876-5512', ini='AS', since='Cliente desde 14 de março de 2026'):
    acts = btn('Marcar', 'pri', 'cal-p', sm=True)
    if role in ('dona', 'gerencia') and not has_app:
        acts += btn('Corrigir nome e celular', 'out', 'edit', sm=True)
    dots = f'<a class="icb" href="#" aria-label="Mais ações da ficha" aria-haspopup="menu" style="align-self:flex-start;">{ico("dots", 24)}</a>' if role == 'dona' else ''
    return (f'<section class="card" style="padding:20px 24px;"><div class="row" style="gap:16px;">{initials(ini, 64, 20)}'
            f'<div class="col grow"><div class="row" style="gap:10px;"><h1 class="pf t28">{name}</h1>{app_tag(has_app)}</div>'
            f'<div class="row" style="gap:4px;margin-top:2px;white-space:nowrap;"><span class="b14">{ph}</span><a class="lk" href="#">{ico("chat", 18)}Conversar no WhatsApp{ico("ext", 16)}</a></div>'
            f'<span class="cap mut">{since}</span></div>{dots}</div>'
            f'<div class="row" style="gap:8px;margin-top:16px;padding-top:16px;border-top:1px solid #EBDDDC;">{acts}</div></section>')


def record_page(role='dona', overlay='', menu=False):
    back = f'<div class="row" style="height:56px;padding:0 24px 0 14px;flex:none;"><a class="lk" href="V2-NGW-24-Clientes.dc.html">{ico("chev-l", 18)}Clientes</a></div>'
    dup = (f'<div class="note n-warn">{ico("users", 20)}<div class="row grow" style="gap:12px;"><div class="grow"><strong>Pode ser a mesma cliente.</strong> '
           f'Aparecida Souza tem o app e o mesmo celular. Se ela aceitar, o histórico vira um só.</div>{btn("Juntar", "out", "merge", sm=True)}</div></div>') if role != 'pro' else ''
    left = (f'<div class="col grow" style="gap:16px;">{record_header(role)}{dup}'
            f'{stats([("6", "atendimentos concluídos"), ("1", "falta"), ("1", "cancelou"), ("0", "cancelados pelo salão")])}'
            f'<section class="grp"><div class="row" style="padding:14px 16px 6px 20px;"><h2 class="hl grow" style="font-size:16px;line-height:22px;">No Studio Bela Flor</h2>'
            f'<span class="cap mut">9 agendamentos</span></div>{hist_rows(HIST[:3])}</section></div>')
    right = f'<div class="col" style="width:344px;flex:none;gap:16px;">{note_card()}</div>'
    mn = ''
    if menu:
        mn = (f'<div class="menu" role="menu" aria-label="Mais ações da ficha" style="right:416px;top:180px;">'
              f'<a class="mi dn" role="menuitem" href="V2-NGW-27-Apagar.dc.html">{ico("trash", 20)}Apagar dados da cliente</a></div>')
    content = back + f'<div class="ph-b"><div class="row" style="gap:24px;align-items:flex-start;">{left}{right}</div></div>'
    return shell(content, nav='clients', role=role, overlay=overlay + mn)


def ngw25():
    doc('V2-NGW-25-Ficha.dc.html', 'NGW-25 Ficha da cliente · dona, sem app, com o par sugerido',
        record_page('dona', menu=True), 1280, 800, CSS)

    # note states
    editing = note_card(NOTE_TEXT + ' Vem com a filha às vezes.', 'edit', compact=True)
    saving = (f'<section class="card" style="padding:20px;"><div class="area locked" style="min-height:96px;">{NOTE_TEXT}</div>'
              f'<div class="col" style="margin-top:12px;">{spin_btn("Salvando")}</div><p class="cap mut" style="margin:8px 0 0;">Campo travado até a resposta.</p></section>')
    saved = card(toast('Observação salva.') + '<p class="cap mut" style="margin:10px 0 0;">Mudou por último: você, agora. O histórico do salão registra que mudou, sem o texto.</p>')
    conflict = card(note('<strong>Renata Lopes mudou esta observação enquanto você escrevia.</strong>', 'warn')
                    + '<span class="th8" style="display:block;margin:12px 0 6px;">A versão dela</span>'
                    + '<div class="area" style="min-height:0;padding:10px 14px;font-size:14px;line-height:20px;background:#F6EEED;">Prefere horários de manhã. Vem sempre de bicicleta.</div>'
                    + '<span class="th8" style="display:block;margin:12px 0 6px;">O seu texto</span>'
                    + '<div class="area focus" style="min-height:0;padding:10px 14px;font-size:14px;line-height:20px;">Prefere horários de manhã e esmalte claro.</div>'
                    + f'<div class="row" style="gap:8px;margin-top:12px;flex-wrap:wrap;">{btn("Salvar o meu", "pri", sm=True)}{btn("Ficar com o dela", "out", sm=True)}</div>')
    limit = card(f'<div class="area" style="min-height:72px;border:1.5px solid #A3262E;">Prefere horários de manhã e esmalte claro...</div>'
                 f'<div class="hint" style="margin-top:6px;">{err_line("Passou de 500 caracteres. Tire 12.")}<span style="color:#A3262E;">512/500</span></div>')
    fail = card(note('<strong>Não deu para salvar.</strong> O seu texto continua no campo. Tente de novo.', 'err')
                + f'<div class="row" style="margin-top:12px;">{btn("Tentar de novo", "pri", sm=True)}</div>')
    body = (labeled('Escrevendo (com o aviso e o contador)', editing) + labeled('Salvando (trava, regra 13)', saving) + labeled('Salva', saved)
            + labeled('Mudou enquanto você escrevia', conflict) + labeled('Passou do limite', limit) + labeled('Falha ao salvar', fail))
    doc('V2-NGW-25-Observacao.dc.html', 'NGW-25 Ficha · observação: estados', sheet(body, style='row-gap:12px;'), 1280, 800, CSS)

    # record states
    loading = card(f'<div class="row" style="gap:14px;">{sk("56px", 56, 28, "flex:none;")}<div class="col grow" style="gap:8px;">{sk("60%", 18)}{sk("80%", 12)}</div></div>'
                   f'<div class="row" style="gap:8px;margin-top:16px;">{sk("25%", 56, 12)}{sk("25%", 56, 12)}{sk("25%", 56, 12)}{sk("25%", 56, 12)}</div>'
                   f'<div style="margin:12px -16px -16px;">{sk_rows(2, thumb=False, pad="12px 16px")}</div>')
    error = card(note('<strong>Algo deu errado do nosso lado.</strong> Não foi nada que você fez. Tente de novo em instantes.', 'err')
                 + f'<div class="row" style="margin-top:12px;">{btn("Tentar de novo", "pri", sm=True)}</div>')
    withapp = card(f'<div class="row" style="gap:12px;">{initials("LM", 48, 16)}<div class="col grow"><span class="lbl">Lívia Martins</span><span class="cap mut">(43) 99812-4407</span><div class="tags">{app_tag(True)}</div></div></div>'
                   + note('Nome e celular vêm da conta dela. Só ela muda, pelo app.', 'info', 'lock', style='margin-top:12px;'))
    closed = card(f'<div class="row" style="gap:12px;">{initials("?", 48, 16)}<div class="col grow"><span class="lbl">Cliente que excluiu a conta</span><span class="cap mut">Sem contato</span></div></div>'
                  + '<p class="b14" style="margin:12px 0 0;">Os atendimentos feitos continuam nos números do salão, sem nome. Não dá para marcar nem escrever observação.</p>')
    notfound = card(f'<div class="row" style="gap:12px;">{ico("search", 28, "#6B3B52")}<span class="pf t22">Não encontramos esta cliente</span></div>'
                    '<p class="b14" style="margin:8px 0 0;">Ela pode ter sido apagada, ou o link é de outro salão.</p>'
                    f'<div class="row" style="margin-top:12px;">{btn("Ver a lista de clientes", "pri", sm=True)}</div>')
    fix = dialog_card('Corrigir nome e celular',
                      field('Nome', 'Aparecida Souza') + '<div style="height:12px;"></div>'
                      + field('Celular com WhatsApp', '(43) 99134-2208', state='bad', err='Este celular já está na ficha de Fernanda Lima.'),
                      btn('Salvar', 'pri', sm=True) + btn('Cancelar', 'txt', sm=True))
    merged = card(toast('Esta ficha foi juntada à de Aparecida Souza.') + '<p class="cap mut" style="margin:10px 0 0;">Aberta por um link antigo, a ficha juntada leva direto para a nova.</p>')
    body = (labeled('Carregando', loading) + labeled('Ficha com o app', withapp) + labeled('Conta excluída', closed) + labeled('Corrigir nome e celular (sem app)', fix)
            + labeled('Erro', error) + labeled('Não encontrada (link)', notfound) + labeled('Ficha juntada (link antigo)', merged))
    doc('V2-NGW-25-Estados.dc.html', 'NGW-25 Ficha · estados', sheet(body, cols='1fr 1fr 1fr 1fr'), 1280, 800, CSS)

    # phone, the professional's view
    hist = hist_rows([HIST[1]])
    content = (f'<div class="col" style="padding:12px 16px 0;gap:12px;"><div class="row" style="gap:12px;">{initials("AS", 48, 16)}<div class="col grow">'
               f'<span class="pf t22">Aparecida Souza</span><span class="b14">(43) 99876-5512</span></div></div>'
               f'<div class="row" style="gap:8px;">{app_tag(False)}<a class="lk" href="#" style="padding:0 6px;">{ico("chat", 18)}Conversar no WhatsApp</a></div>'
               f'{note("Você vê só os seus atendimentos com ela.", "info", "eye")}'
               f'<div class="grp">{hist}</div>{note_card(compact=True).replace("<section class=\"card\" style=\"padding:20px;\">", "<section class=\"card\" style=\"padding:16px;\">")}</div>')
    top = phone_inner_top('Ficha da cliente', 'Voltar para Clientes')
    doc('V2-NGW-25-Ficha-celular.dc.html', 'NGW-25 Ficha · profissional, celular (sem Corrigir, Juntar e Apagar)',
        phone(content, top=top, bottom=f'<div class="pbar">{btn("Marcar", "pri", "cal-p", style="width:100%;")}</div>'), 390, 844, CSS)


# ----------------------------------------------------------------------- NGW-26
def resched_pane(locked=False):
    lk = ' locked' if locked else ''
    cur = (f'<div class="blk" style="padding:12px 14px;"><div class="row" style="gap:10px;">{initials("LM", 36, 12)}<div class="col grow">'
           f'<span class="b14 sb">Lívia Martins</span><span class="cap mut">Hoje, 14:00 às 15:30</span></div>{app_tag(True)}</div></div>')
    svc = (f'<div class="row" style="gap:8px;margin-top:16px;"><span class="lbl grow">Manicure em gel</span>{ico("lock", 16, "#7A5A67")}<span class="cap mut">1h30</span></div>'
           f'<span class="th8" style="display:block;margin:8px 0 6px;">Quem atende</span>'
           f'<div class="row" style="gap:8px;"><a class="chip" href="#" style="padding-left:6px;">{photo("bianca", 24, False)}Bianca</a>'
           f'<a class="chip on" href="#" style="padding-left:6px;">{photo("juliana", 24, False)}Juliana</a></div>'
           f'<p class="cap mut" style="margin:8px 0 0;">Para trocar o serviço, cancele e marque de novo.</p>')
    when = (f'<div class="row" style="gap:8px;margin-top:16px;"><span class="lbl grow">Dia e hora</span>{seg2(["Livres", "Encaixe"], "Livres", "height:40px;padding:3px;")}</div>'
            f'<div style="margin-top:10px;">{week([("Q", 3), ("S", 4), ("S", 5), ("D", 6), ("S", 7), ("T", 8)], 4, off=(6,))}</div>'
            f'<span class="cap mut" style="display:block;margin:10px 0 8px;">Sexta, 4 de dezembro · com Juliana</span>{slots(["09:00", "10:00", "10:30", "13:00", "15:30"], "10:00")}')
    foot = (f'<div class="row" style="gap:8px;"><span class="b14 mut">Antes</span><span class="b14" style="text-decoration:line-through;color:#7A5A67;">qui, 3/12, 14:00 · Bianca</span></div>'
            f'<div class="row" style="gap:8px;margin-bottom:8px;"><span class="b14 mut">Agora</span><span class="b14 sb">sex, 4/12, 10:00 · Juliana</span></div>'
            + (spin_btn('Remarcando', style='width:100%;') if locked else btn('Remarcar', 'pri', 'swap', style='width:100%;'))
            + '<span class="cap mut" style="text-align:center;margin-top:6px;">A Lívia recebe o aviso "Seu horário mudou".</span>')
    return (f'<aside class="pane" aria-label="Remarcar horário"><div class="pane-h"><a class="icb" href="#" aria-label="Voltar para o detalhe" style="margin-left:-14px;">{ico("back", 24)}</a>'
            f'<span class="lbl grow">Remarcar horário</span><a class="icb" href="#" aria-label="Fechar">{ico("close", 24)}</a></div>'
            f'<div class="pane-b{lk}" style="padding:16px 24px;">{cur}{svc}{when}</div><div class="pane-f">{foot}</div></aside>')


def thursday_agenda():
    events = [
        (0, 9, 10, ev('Fernanda Lima', '09:00 · Escova', check=True), 'done'),
        (0, 13, 14, ev('Camila Rocha', '13:00 · Corte'), ''),
        (1, 9, 10.5, ev('Luana Martins', '09:00 · Manicure em gel', check=True), ''),
        (1, 14, 15.5, ev('Lívia Martins', '14:00 · Manicure em gel', tag('Pelo salão', 'mute')), 'cur'),
        (2, 10.5, 11.5, ev('Débora Nunes', '10:30 · Sobrancelhas'), ''),
        (3, 9, 10, f'<div class="row" style="gap:6px;">{ico("lock", 14)}<span class="b14 sb">Bloqueado</span></div><div class="cap mut">09:00</div>', 'blk'),
        (3, 13.5, 15, ev('Gabriela Reis', '13:30 · Extensão de cílios'), ''),
    ]
    tb = agenda_toolbar('Quinta, 3 de dezembro', f'<div class="row" style="position:absolute;right:432px;top:70px;gap:12px;">{btn("Marcar", "pri", "cal-p", sm=True)}</div>')
    return tb + agenda(24, 128, 824, 656, 9, 15, STAFF, events, now=10.33, hour_px=84, sub=['2 horários', '2 horários', '1 horário', '1 horário'])


def ngw26():
    body = f'<main class="scr desk">{topbar("agenda", ACTOR, 7, clients=True)}{thursday_agenda()}{resched_pane()}</main>'
    doc('V2-NGW-26-Remarcar.dc.html', 'NGW-26 Remarcar · troca de dia, hora e profissional (serviço fixo)', body, 1280, 800, CSS)

    loading = card(f'{sk("70%", 14)}<div style="height:12px;"></div>{sk("100%", 64, 32)}<div class="row" style="gap:8px;margin-top:12px;">{sk("70px", 40, 20)}{sk("70px", 40, 20)}{sk("70px", 40, 20)}</div>')
    started = mini_state('Este horário já começou', 'Começou às 14:00. No detalhe, dá para concluir ou marcar falta.', 'clock', btn('Ver o detalhe', 'pri', sm=True))
    cancelled = mini_state('Este horário foi cancelado', 'Cancelado pela cliente hoje, 09:12. Não dá para remarcar.', 'cal-x', btn('Ver o detalhe', 'pri', sm=True))
    refused = card(note('<strong>Esse horário acabou de ser marcado.</strong> O horário da Lívia continua como estava. Os mais próximos:', 'err')
                   + f'<div style="margin-top:12px;">{slots(["10:30", "13:00", "15:30"])}</div>'
                   + note('<strong>Este horário cruza com:</strong> Débora Nunes, 10:30 às 11:30.', 'err', style='margin-top:12px;'))
    inactive = card(note('<strong>Juliana foi desativada</strong> e tem 3 horários à frente. Remarque cada um para outra profissional que faz o serviço.', 'warn')
                    + f'<div class="row" style="gap:8px;margin-top:12px;"><a class="chip on" href="#" style="padding-left:6px;">{photo("bianca", 24, False)}Bianca</a></div>')
    fit = card(f'<div class="row" style="gap:12px;align-items:flex-end;"><div class="fl"><span class="lb">Começa</span><div class="time chg" style="width:120px;">{ico("clock", 18)}19:30</div></div>'
               f'<div class="fl"><span class="lb">Termina</span><div class="time" style="width:120px;background:#F6EEED;border-color:#EBDDDC;">{ico("clock", 18)}21:00</div></div></div>'
               + note('<strong>19:30 é depois da jornada da Juliana</strong> (sexta, até 19:00). Ao remarcar, a tela pede para você confirmar.', 'warn', style='margin-top:12px;'))
    done = card(toast('Horário remarcado. A Lívia recebe o aviso no app.') + '<p class="cap mut" style="margin:10px 0 0;">O horário antigo fica livre na hora e vai para a lista de espera.</p>')
    body = (labeled('Carregando', loading) + labeled('Já começou (link ou outra aba)', started) + labeled('Cancelado', cancelled)
            + labeled('Recusas: pego por outra pessoa e conflito', refused) + labeled('Profissional desativada com horários', inactive)
            + labeled('Encaixe na remarcação', fit) + labeled('Remarcado', done) + labeled('Remarcando (trava, regra 13)', card(spin_btn('Remarcando', style='width:100%;') + '<p class="cap mut" style="margin:8px 0 0;">Tudo travado até a resposta; o antigo e o novo mudam juntos.</p>')))
    doc('V2-NGW-26-Estados.dc.html', 'NGW-26 Remarcar · estados', sheet(body, cols='1fr 1fr 1fr 1fr'), 1280, 800, CSS)

    content = (f'<div class="col" style="padding:12px 16px 0;">'
               + resched_pane().split('<div class="pane-b" style="padding:16px 24px;">')[1].split('</div><div class="pane-f">')[0] + '</div>')
    bottom = (f'<div class="pbar"><div class="row" style="gap:8px;"><span class="cap mut">Antes</span><span class="b14" style="text-decoration:line-through;color:#7A5A67;">qui, 3/12, 14:00 · Bianca</span></div>'
              f'<div class="row" style="gap:8px;margin-top:-4px;"><span class="cap mut">Agora</span><span class="b14 sb">sex, 4/12, 10:00 · Juliana</span></div>'
              f'{btn("Remarcar", "pri", "swap", style="width:100%;")}</div>')
    doc('V2-NGW-26-Remarcar-celular.dc.html', 'NGW-26 Remarcar · celular',
        phone(content, top=phone_inner_top('Remarcar horário', 'Voltar para o detalhe'), bottom=bottom), 390, 844, CSS)


# ----------------------------------------------------------------------- NGW-27
def merge_body():
    def side(title, sub, lines):
        ls = ''.join(f'<span class="cap mut">{l}</span>' for l in lines)
        return f'<div class="blk grow" style="padding:12px 14px;"><span class="th8">{title}</span><span class="b14 sb" style="display:block;margin-top:4px;">{sub}</span><div class="col">{ls}</div></div>'
    return (f'<div class="row" style="gap:8px;align-items:stretch;">{side("Ficha sem app", "Aparecida Souza", ["(43) 99876-5512", "6 atendimentos", "1 horário marcado"])}'
            f'<span style="align-self:center;color:#6B3B52;">{ico("chev-r", 20)}</span>{side("Ficha com o app", "Aparecida Souza", ["(43) 99876-5512", "2 atendimentos"])}</div>'
            f'<p class="b16" style="margin:16px 0 0;">A Aparecida Souza vai receber no app um pedido para juntar 6 atendimentos e 1 horário marcado. Nada muda até ela aceitar.</p>'
            f'{note("Ela tem 7 dias para responder. Se aceitar, o histórico vira um só e a observação do salão continua.", "info", "clock", style="margin-top:12px;")}')


def erase_body():
    return (f'<div class="blk"><div class="bh">{ico("cal-x", 20, "#A3262E")}<span class="b14 sb">1 horário marcado será cancelado pelo salão</span></div>'
            f'<span class="cap mut" style="display:block;margin:6px 0 0 30px;">Sáb, 05/12, 08:30 · Design de sobrancelhas com Carla</span></div>'
            f'<div class="blk"><div class="bh">{ico("trash", 20, "#6B3B52")}<span class="b14 sb">Somem agora: nome, celular e observação</span></div></div>'
            f'<div class="blk"><div class="bh">{ico("history", 20, "#6B3B52")}<span class="b14 sb">Ficam sem nome: 6 atendimentos feitos</span></div>'
            f'<span class="cap mut" style="display:block;margin:6px 0 0 30px;">Continuam nos números do salão pelo prazo legal, sem identificar ninguém.</span></div>'
            f'{note("<strong>Não dá para desfazer.</strong>", "warn", style="margin-top:12px;")}')


def ngw27():
    dlg = dialog('Juntar as fichas de Aparecida Souza?', merge_body(), btn('Pedir para juntar', 'pri', 'merge') + btn('Agora não', 'txt'), 520)
    doc('V2-NGW-27-Juntar.dc.html', 'NGW-27 Diálogo · juntar (pedido à cliente)', record_page('dona', overlay=dlg), 1280, 800, CSS)

    dlg = dialog('Apagar os dados de Aparecida Souza?', erase_body(), btn('Apagar dados e cancelar 1 horário', 'dng') + btn('Manter a ficha', 'txt'), 520)
    doc('V2-NGW-27-Apagar.dc.html', 'NGW-27 Diálogo · apagar dados da cliente (só a dona)', record_page('dona', overlay=dlg), 1280, 800, CSS)

    sending = dialog_card('Juntar as fichas?', '<p class="b14 locked" style="margin:0;">A Aparecida Souza vai receber no app um pedido para juntar 6 atendimentos e 1 horário marcado.</p>',
                          spin_btn('Pedindo') + '<span class="btn txt locked" style="height:48px;">Agora não</span>', close=False)
    error = dialog_card('Juntar as fichas?', note('<strong>Não deu para pedir.</strong> Nada mudou. Tente de novo.', 'err'),
                        btn('Tentar de novo', 'pri', sm=True) + btn('Agora não', 'txt', sm=True))
    pending = card(f'<div class="note n-info">{ico("hourglass", 20)}<div><strong>Aguardando a cliente até 10 de dezembro.</strong> Ela recebeu o pedido no app. As duas fichas continuam até ela responder.</div></div>')
    declined = card(note('<strong>A cliente não aceitou.</strong> Você pode pedir de novo a partir de 9 de janeiro.', 'info', 'info')
                    + '<p class="cap mut" style="margin:10px 0 0;">Vale também quando o pedido vence em 7 dias sem resposta.</p>'
                    + f'<div style="margin-top:10px;">{err_line("Já existe um pedido aberto para esta cliente.")}</div>')
    withapp = dialog_card('Apagar a observação de Lívia Martins?',
                          '<p class="b14" style="margin:0;">A conta é dela: o salão não apaga a ficha. Ela pode excluir a própria conta pelo app. A observação some agora e não dá para desfazer.</p>',
                          btn('Apagar observação', 'dng', sm=True) + btn('Manter', 'txt', sm=True))
    erased = card(toast('Dados apagados. 1 horário foi cancelado.') + '<p class="cap mut" style="margin:10px 0 0;">A ficha sai da lista e da busca; a tela volta para Clientes.</p>')
    body = (labeled('Pedindo (trava, regra 13)', sending) + labeled('Falha ao pedir', error) + labeled('Aguardando a cliente (na ficha)', pending)
            + labeled('A cliente não aceitou ou venceu', declined) + labeled('Ficha com o app: só a observação', withapp) + labeled('Dados apagados', erased))
    doc('V2-NGW-27-Estados.dc.html', 'NGW-27 Diálogos da ficha · estados', sheet(body), 1280, 800, CSS)

    sheet_html = (f'<div class="dim"></div><div class="sheet" role="dialog" aria-modal="true" aria-label="Juntar as fichas" style="padding:0 20px 34px;">'
                  f'<div class="handle"></div><h2 class="pf t22" style="margin-top:18px;">Juntar as fichas de Aparecida Souza?</h2>'
                  f'<div style="margin-top:14px;">{merge_body()}</div><div class="col" style="margin-top:16px;gap:4px;">{btn("Pedir para juntar", "pri", "merge")}{btn("Agora não", "txt")}</div></div>')
    content = (f'<div class="col" style="padding:12px 16px;gap:12px;"><div class="row" style="gap:12px;">{initials("AS", 48, 16)}<div class="col grow">'
               f'<span class="pf t22">Aparecida Souza</span><span class="b14">(43) 99876-5512</span></div></div>{stats([("6", "concluídos"), ("1", "falta")])}</div>')
    doc('V2-NGW-27-Juntar-celular.dc.html', 'NGW-27 Diálogo · juntar, celular (folha de baixo)',
        phone(content, top=phone_inner_top('Ficha da cliente', 'Voltar para Clientes'), bottom=sheet_html), 390, 844, CSS)
