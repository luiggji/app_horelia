"""NGW-20 to NGW-23 (spec 008): the salon books for a client. Client, services and
professional, day and time (with the fit-in), review, and the result on the agenda."""
from c008 import *

NOTES = {
    '20': 'Marcar, passo 1: começa pela cliente. A busca olha só as fichas do salão, por pedaço do nome ou do celular, sem diferença de acento; o Negócios nunca diz se alguém tem conta na Horélia (escolha 5). "Cliente nova" pede nome e celular (escolha 2); o celular que já está numa ficha leva a ela ("Usar esta ficha"). A profissional que digita o celular de uma ficha que ela não vê recebe só o nome (P3A). A ficha nova não manda nada para a cliente.',
    '21': 'Passo 2: até 5 serviços, com opção e adicionais, e quem atende cada um. Dona e gerência escolhem qualquer profissional ativa que faz o serviço, ou "Sem preferência" (a mesma regra do app escolhe). A profissional marca só na própria agenda: o nome dela vem travado. O resumo ao lado acompanha cada escolha.',
    '22': 'Passo 3: os horários livres são os mesmos do app. "Encaixe" aceita qualquer minuto livre, sem o passo, a antecedência, o horizonte nem o limite por cliente (escolha 1). Antes ou depois da jornada, ou em dia fechado, a tela avisa e pede a confirmação ao marcar. O banco decide: por cima de outro compromisso nunca passa, e a recusa mostra o que atrapalha (de outro salão, só "Ocupado").',
    '23': 'Passo 4: a revisão no fuso do salão, com as marcas "Encaixe" e "Fora da jornada" e o recado para a equipe (só a equipe vê). "Marcar" trava a tela até a resposta e o toque duplo não repete. Deu certo: o horário abre na agenda, com "Pelo salão", "Encaixe" e "Sem app" no cartão e no detalhe (os ajustes pequenos da NGW-03 e da NGW-04). A cliente com o app recebe "Horário marcado pelo salão"; a sem app, nada.',
}

LIVIA = CLIENTS[0]
CIDA = CLIENTS[1]
CSS = BOOK_CSS


def sum_rows(client=None, services=None, staff=None, when=None):
    return [
        ('user', 'Cliente', client or empty_val()),
        ('scissors', 'Serviços', services or empty_val()),
        ('users', 'Profissional', staff or empty_val()),
        ('cal', 'Dia e horário', when or empty_val()),
    ]


def cont(enabled=True, text='Continuar'):
    if enabled:
        return btn(text, 'pri', style='width:100%;')
    return (f'<span class="btn pri" aria-disabled="true" style="width:100%;opacity:.48;box-shadow:none;">{text}</span>'
            f'<span class="cap mut" style="text-align:center;margin-top:8px;">Escolha a cliente para continuar.</span>')


LIVIA_VAL = val('Lívia Martins', '(43) 99812-4407 · Tem o app')
CIDA_VAL = val('Aparecida Souza', '(43) 99876-5512 · Sem app')


# ----------------------------------------------------------------------- NGW-20
def ngw20():
    results = ''.join([
        client_row(*LIVIA, selected=True),
        client_row('Lívia Andrade', '(43) 99502-8816', False, '3 out', 'LA', selected=False),
        client_row('Olívia Prado', '(43) 99361-4470', True, '22 set', 'OP', selected=False),
    ])
    main = (f'<section class="card" style="padding:20px 24px;"><h2 class="hl">Para quem é o horário?</h2>'
            f'<p class="b14 mut" style="margin:4px 0 16px;">Busque pelo nome ou por um pedaço do celular. Aparecem só as clientes do seu salão.</p>'
            f'{search_field("liv", focus=True)}'
            f'<div class="row" style="margin:16px 0 8px;gap:8px;"><span class="th8 grow">3 clientes</span></div>'
            f'<div class="grp" role="radiogroup" aria-label="Clientes encontradas" style="box-shadow:none;border:1px solid #EBDDDC;">{results}</div>'
            f'<div class="row" style="margin-top:16px;gap:12px;"><span class="b14 mut">Não achou?</span>{btn("Cliente nova", "out", "user-plus", sm=True)}</div></section>')
    aside = summary(sum_rows(client=LIVIA_VAL), cont())
    doc('V2-NGW-20-Cliente.dc.html', 'NGW-20 Marcar · cliente: busca nas fichas do salão',
        shell(book_page(1, main, aside)), 1280, 800, CSS)

    # new client form
    phone_f = (f'<div class="fl"><span class="lb">Celular com WhatsApp</span><div class="row" style="gap:8px;">'
               f'<div class="sel" style="width:112px;flex:none;"><span class="grow">+55</span>{ico("chev-d", 20)}</div>'
               f'<div class="inp focus grow"><span>(43) 99876-5512<span class="caret"></span></span></div></div>'
               f'<div class="hint"><span>Celular de outro país: troque o código ao lado.</span></div></div>')
    main = (f'<section class="card" style="padding:20px 24px;"><div class="row" style="gap:4px;margin:-8px 0 4px -12px;">'
            f'<a class="lk" href="#">{ico("chev-l", 18)}Buscar nas fichas</a></div>'
            f'<h2 class="hl">Cliente nova</h2>'
            f'<p class="b14 mut" style="margin:4px 0 20px;">A ficha nasce no seu salão, marcada "Sem app". A Horélia não manda mensagem para ela.</p>'
            f'<div class="grid2">{field("Nome", "Aparecida Souza", counter="15/80")}{phone_f}</div>'
            f'{note("O salão é responsável pelos dados que registra. Use nome e celular só para atender a cliente.", "info", "shield", style="margin-top:20px;")}</section>')
    aside = summary(sum_rows(client=val('Aparecida Souza', '(43) 99876-5512 · ficha nova, sem app')), cont())
    doc('V2-NGW-20-Cliente-nova.dc.html', 'NGW-20 Marcar · cliente nova (nome e celular)',
        shell(book_page(1, main, aside)), 1280, 800, CSS)

    # states
    searching = card(search_field('cida', focus=True) + f'<div style="margin:8px -16px -16px;">{sk_rows(3, thumb=False, pad="12px 16px")}</div>')
    nores = card(search_field('Cidinha') + f'<div style="padding:16px 0 4px;text-align:center;" class="col">'
                 f'<span class="b14 sb">Nenhuma cliente com "Cidinha"</span><span class="cap mut" style="margin-top:4px;">Confira o nome ou busque pelo celular.</span>'
                 f'<div style="margin-top:12px;">{btn("Cliente nova", "out", "user-plus", sm=True)}</div></div>')
    offline = card(search_field('cida') + f'<div style="margin-top:12px;">{note("<strong>Você está sem conexão.</strong> A busca volta quando a internet voltar.", "err", "wifi-off")}</div>'
                   f'<div style="margin-top:12px;" class="row">{btn("Tentar de novo", "out", "retry", sm=True)}</div>')
    fielderr = card(field('Nome', '', state='bad', err='Escreva o nome da cliente.') + '<div style="height:12px;"></div>'
                    + field('Celular com WhatsApp', '(43) 9987-551', state='bad', err='Confira o celular: falta um número.'))
    exists = card(field('Celular com WhatsApp', '(43) 99876-5512', state='focus')
                  + f'<div style="margin-top:12px;">{note("<strong>Já existe uma ficha com este celular:</strong> Aparecida Souza.", "info", "users")}</div>'
                  f'<div class="row" style="margin-top:12px;gap:8px;">{btn("Usar esta ficha", "pri", sm=True)}{btn("Corrigir", "txt", sm=True)}</div>')
    pro = card(f'<div class="row" style="gap:8px;margin-bottom:12px;">{initials("BI", 28, 11)}<span class="cap mut">Bianca, profissional</span></div>'
               + field('Celular com WhatsApp', '(43) 99876-5512')
               + f'<div style="margin-top:12px;">{note("<strong>Já existe uma ficha com este celular:</strong> Aparecida Souza. Depois de marcar, ela aparece nas suas clientes.", "info", "users")}</div>'
               f'<div class="row" style="margin-top:12px;">{btn("Usar esta ficha", "pri", sm=True)}</div>')
    sending = card(f'<div class="locked col" style="gap:12px;">{field("Nome", "Aparecida Souza")}{field("Celular com WhatsApp", "(43) 99876-5512")}</div>'
                   f'<div class="col" style="margin-top:16px;">{spin_btn("Criando a ficha")}</div>')
    keep = card(note('<strong>A ficha foi criada, mas o horário foi pego por outra pessoa.</strong> A ficha continua salva e o resto das escolhas também. Escolha outro horário.', 'warn')
                + f'<div class="row" style="margin-top:12px;">{btn("Escolher outro horário", "pri", sm=True)}</div>')
    body = (labeled('Buscando (esqueleto)', searching) + labeled('Busca sem resultado', nores) + labeled('Sem internet', offline)
            + labeled('Erro no campo (o digitado fica)', fielderr) + labeled('Celular já em outra ficha', exists)
            + labeled('Profissional: ficha que ela não vê (P3A)', pro) + labeled('Criando a ficha (trava, regra 13)', sending)
            + labeled('Ficha criada, horário perdido depois', keep))
    doc('V2-NGW-20-Estados.dc.html', 'NGW-20 Marcar · cliente: estados', sheet(body, cols='1fr 1fr 1fr 1fr'), 1280, 800, CSS)

    # phone
    rows = ''.join([client_row(*LIVIA, selected=True, pad='10px 12px'),
                    client_row('Lívia Andrade', '(43) 99502-8816', False, '3 out', 'LA', selected=False, pad='10px 12px'),
                    client_row('Olívia Prado', '(43) 99361-4470', True, '22 set', 'OP', selected=False, pad='10px 12px')])
    content = (f'<div class="col" style="padding:16px 16px 0;"><h2 class="hl">Para quem é o horário?</h2>'
               f'<div style="margin-top:12px;">{search_field("liv", focus=True)}</div>'
               f'<span class="th8" style="margin:16px 0 8px;">3 clientes</span><div class="grp" role="radiogroup">{rows}</div>'
               f'<div class="row" style="margin-top:12px;gap:8px;"><span class="b14 mut">Não achou?</span>{btn("Cliente nova", "out", "user-plus", sm=True)}</div></div>')
    doc('V2-NGW-20-Cliente-celular.dc.html', 'NGW-20 Marcar · cliente, celular',
        phone_book(1, content, btn('Continuar', 'pri', style='width:100%;')), 390, 844, CSS)


# ----------------------------------------------------------------------- NGW-21
def staff_chips(opts, on, locked=False):
    out = []
    for key, name in opts:
        ph = photo(key, 24, ring=False) if key else ''
        cls = 'chip lock' if locked else ('chip on' if name == on else 'chip')
        out.append(f'<a class="{cls}" href="#" role="radio" aria-checked="{"true" if name == on else "false"}" style="padding-left:{"6px" if key else "16px"};">{ph}{name}</a>')
    return '<div class="row" role="radiogroup" aria-label="Quem atende" style="gap:8px;flex-wrap:wrap;">' + ''.join(out) + '</div>'


def chosen_block(name, meta, staff_html, extra=''):
    return (f'<div class="blk" style="padding:14px 16px;"><div class="row" style="gap:10px;"><span class="col grow"><span class="lbl">{name}</span>'
            f'<span class="meta">{meta}</span></span><a class="icb" href="#" aria-label="Tirar {name}">{ico("close", 20)}</a></div>'
            f'{extra}<div class="th8" style="margin:12px 0 8px;">Quem atende</div>{staff_html}</div>')


def ngw21():
    def svc(name, meta, on=False, dis=''):
        st = ' style="opacity:.56;"' if dis else ''
        d = f'<span class="cap mut">{dis}</span>' if dis else ''
        return (f'<div class="svc" role="checkbox" aria-checked="{"true" if on else "false"}"{st}>{checkbox(on)}<span class="col grow">'
                f'<span class="b14 sb">{name}</span><span class="meta" style="margin-top:0;">{meta}</span>{d}</span></div>')
    catalog = (f'<div class="cat" style="margin-top:4px;"><i style="background:{ACC};"></i><h3 class="hl" style="font-size:15px;">Cabelo</h3></div>'
               f'<div class="grp" style="box-shadow:none;border:1px solid #EBDDDC;">{svc("Escova modelada", "R$ 70,00 · 50 min")}{svc("Coloração", "a partir de R$ 180,00 · 2h a 3h", True)}{svc("Corte feminino", "R$ 90,00 · 50 min")}</div>'
               f'<div class="cat"><i style="background:{ACC};"></i><h3 class="hl" style="font-size:15px;">Unhas</h3></div>'
               f'<div class="grp" style="box-shadow:none;border:1px solid #EBDDDC;">{svc("Manicure em gel", "R$ 85,00 · 1h30", True)}{svc("Alongamento em gel", "a partir de R$ 160,00 · 2h")}</div>')
    opt = (f'<div class="th8" style="margin:12px 0 8px;">Comprimento do cabelo</div><div class="row" role="radiogroup" style="gap:8px;">'
           f'<a class="chip" href="#">Curto</a><a class="chip on" href="#" aria-checked="true">Médio · R$ 220,00</a><a class="chip" href="#">Longo</a></div>'
           f'<div class="row" style="gap:10px;margin-top:12px;">{checkbox(True)}<span class="b14">Hidratação <span class="mut">+ R$ 40,00 · 20 min</span></span></div>')
    chosen = (chosen_block('Coloração', 'Médio · 2h30 com a hidratação · R$ 260,00', staff_chips([(None, 'Sem preferência'), ('ana', 'Ana Paula')], 'Ana Paula'), opt)
              + chosen_block('Manicure em gel', 'R$ 85,00 · 1h30', staff_chips([(None, 'Sem preferência'), ('bianca', 'Bianca'), ('juliana', 'Juliana')], 'Sem preferência')))
    main = (f'<section class="card" style="padding:20px 24px;"><div class="row"><h2 class="hl grow">Serviços</h2><span class="pill">2 de 5</span></div>'
            f'<p class="b14 mut" style="margin:4px 0 16px;">Até 5 serviços no mesmo horário, um depois do outro.</p>'
            f'<div class="row" style="gap:20px;align-items:flex-start;"><div class="col" style="width:330px;flex:none;">{search_field(placeholder="Buscar serviço")}<div style="margin-top:8px;">{catalog}</div></div>'
            f'<div class="col grow" style="gap:12px;">{chosen}</div></div></section>')
    aside = summary(sum_rows(client=LIVIA_VAL, services=val('Coloração e Manicure em gel', '4h · R$ 345,00'),
                             staff=val('Ana Paula · Sem preferência', 'na manicure, quem estiver livre')), cont())
    doc('V2-NGW-21-Servicos.dc.html', 'NGW-21 Marcar · serviços e profissional',
        shell(book_page(2, main, aside)), 1280, 800, CSS)

    loading = card(f'{sk("40%", 16)}<div style="height:12px;"></div><div style="margin:0 -16px -16px;">{sk_rows(4, thumb=False, pad="12px 16px")}</div>')
    nosvc = mini_state('Nenhum serviço no ar', 'Sem serviço no ar não dá para marcar. A dona cria ou reativa em Salão.', 'scissors', btn('Ir para Serviços', 'out', sm=True))
    inactive = card(note('<strong>Juliana está desativada.</strong> Os horários dela continuam na agenda. Escolha outra profissional para Manicure em gel.', 'warn')
                    + f'<div style="margin-top:12px;">{staff_chips([(None, "Sem preferência"), ("bianca", "Bianca")], "")}</div>')
    error = mini_state('Algo deu errado do nosso lado', 'Não foi nada que você fez. O que você já escolheu continua aqui.', 'warn', btn('Tentar de novo', 'pri', sm=True))
    limit = card(f'<div class="row"><span class="lbl grow">Serviços</span><span class="pill">5 de 5</span></div>'
                 f'<div class="grp" style="box-shadow:none;border:1px solid #EBDDDC;margin-top:10px;">{svc("Spa dos pés", "R$ 70,00 · 1h", dis="Limite de 5 serviços")}</div>'
                 f'<div style="margin-top:12px;">{note("Um horário leva até 5 serviços. Para mais, marque outro horário depois deste.", "info")}</div>')
    pro = card(f'<div class="row" style="gap:8px;margin-bottom:10px;">{initials("BI", 28, 11)}<span class="cap mut">Bianca, profissional</span></div>'
               + chosen_block('Manicure em gel', 'R$ 85,00 · 1h30', staff_chips([('bianca', 'Bianca (você)')], 'Bianca (você)', locked=True))
               + f'<p class="cap mut" style="margin:10px 0 0;">Você marca só na sua agenda e vê só os serviços que você faz.</p>')
    body = (labeled('Carregando', loading) + labeled('Salão sem serviço no ar', nosvc) + labeled('Profissional desativada (aberto por link)', inactive)
            + labeled('Erro', error) + labeled('Limite de 5 serviços', limit) + labeled('Profissional: só a própria agenda', pro))
    doc('V2-NGW-21-Estados.dc.html', 'NGW-21 Marcar · serviços: estados', sheet(body), 1280, 800, CSS)

    content = (f'<div class="col" style="padding:16px 16px 0;gap:12px;"><div class="row"><h2 class="hl grow">Serviços</h2><span class="pill">1 de 5</span></div>'
               f'{chosen_block("Manicure em gel", "R$ 85,00 · 1h30", staff_chips([(None, "Sem preferência"), ("bianca", "Bianca"), ("juliana", "Juliana")], "Bianca"))}'
               f'{btn("Adicionar serviço", "out", "plus", sm=True, style="align-self:flex-start;")}'
               f'<span class="th8" style="margin-top:4px;">Unhas</span><div class="grp">{svc("Alongamento em gel", "a partir de R$ 160,00 · 2h")}{svc("Spa dos pés", "R$ 70,00 · 1h")}</div></div>')
    doc('V2-NGW-21-Servicos-celular.dc.html', 'NGW-21 Marcar · serviços, celular',
        phone_book(2, content, btn('Continuar', 'pri', style='width:100%;')), 390, 844, CSS)


# ----------------------------------------------------------------------- NGW-22
def tl(items):
    out = []
    for tm, cls, html in items:
        out.append(f'<div class="tl-i"><span class="tm">{tm}</span><div class="bx {cls}">{html}</div></div>')
    return f'<div class="tl">{"".join(out)}</div>'


def ngw22():
    head = seg2(['Horários livres', 'Encaixe'], 'Horários livres')
    main = (f'<section class="card" style="padding:20px 24px;"><div class="row" style="gap:12px;"><h2 class="hl grow">Dia e horário</h2>{head}</div>'
            f'<div class="row" style="gap:32px;align-items:flex-start;margin-top:16px;"><div style="width:330px;flex:none;">{calendar(3)}</div>'
            f'<div class="col grow"><h3 class="hl" style="font-size:16px;line-height:22px;">Quinta, 3 de dezembro</h3>'
            f'<span class="cap mut">Horário de Brasília · os mesmos horários que a cliente vê no app</span>'
            f'<span class="th8" style="margin:16px 0 8px;">Manhã</span>{slots(["10:30", "11:00", "11:30"])}'
            f'<span class="th8" style="margin:16px 0 8px;">Tarde</span>{slots(["13:30", "14:00", "14:30", "15:00", "16:30", "17:00"], "14:00")}'
            f'<div class="note n-info" style="margin-top:20px;">{ico("clock", 20)}<div>Precisa de outro horário? Use <strong>Encaixe</strong>: qualquer minuto livre, mesmo fora das regras do app.</div></div>'
            f'</div></div></section>')
    aside = summary(sum_rows(client=LIVIA_VAL, services=val('Manicure em gel', '1h30 · R$ 85,00'), staff=val('Bianca'),
                             when=val('Quinta, 3 de dezembro', '14:00 às 15:30 · horário de Brasília')), cont())
    doc('V2-NGW-22-Horario.dc.html', 'NGW-22 Marcar · dia e horário livre',
        shell(book_page(3, main, aside)), 1280, 800, CSS)

    # fit-in
    day = tl([
        ('08:30', 'mine', f'<span class="b14 sb">Seu encaixe</span><span class="cap mut" style="display:block;">08:30 às 09:15 · Aparecida Souza</span>'),
        ('09:00', 'blk', '<span class="cap mut">Começa a jornada da Carla</span>'),
        ('09:30', '', '<span class="b14 sb">Débora Nunes</span><span class="cap mut" style="display:block;">09:30 às 10:30 · Design de sobrancelhas</span>'),
        ('11:00', 'blk', f'<span class="row" style="gap:6px;">{ico("lock", 14)}<span class="b14 sb">Bloqueado</span></span><span class="cap mut" style="display:block;">11:00 às 12:00</span>'),
    ])
    times = (f'<div class="row" style="gap:12px;align-items:flex-end;"><div class="fl"><span class="lb">Começa</span>'
             f'<div class="time chg" style="width:132px;">{ico("clock", 18)}<span>08:30<span class="caret"></span></span></div></div>'
             f'<div class="fl"><span class="lb">Termina</span><div class="time" style="width:132px;background:#F6EEED;border-color:#EBDDDC;">{ico("clock", 18)}09:15</div></div>'
             f'<span class="cap mut" style="padding-bottom:14px;">45 min, a duração do serviço</span></div>')
    main = (f'<section class="card" style="padding:20px 24px;"><div class="row" style="gap:12px;"><h2 class="hl grow">Dia e horário</h2>{seg2(["Horários livres", "Encaixe"], "Encaixe")}</div>'
            f'<div class="row" style="gap:32px;align-items:flex-start;margin-top:16px;"><div style="width:330px;flex:none;">{calendar(5)}</div>'
            f'<div class="col grow"><h3 class="hl" style="font-size:16px;line-height:22px;">Sábado, 5 de dezembro · Carla</h3>'
            f'<span class="cap mut">Escolha qualquer hora livre. As regras do app não valem para o encaixe.</span>'
            f'<div style="margin-top:14px;">{times}</div>'
            f'{note("<strong>08:30 é antes da jornada da Carla</strong> (sábado, das 9:00 às 14:00). Ao marcar, a tela pede para você confirmar.", "warn", style="margin-top:14px;")}'
            f'<span class="th8" style="margin:16px 0 4px;">Agenda da Carla no sábado</span>{day}</div></div></section>')
    aside = summary(sum_rows(client=CIDA_VAL, services=val('Design de sobrancelhas', '45 min · R$ 45,00'), staff=val('Carla'),
                             when=val('Sábado, 5 de dezembro', '08:30 às 09:15 · encaixe fora da jornada')), cont())
    doc('V2-NGW-22-Encaixe.dc.html', 'NGW-22 Marcar · encaixe com hora livre, fora da jornada',
        shell(book_page(3, main, aside)), 1280, 800, CSS)

    # refusals
    taken = card(note('<strong>Esse horário acabou de ser marcado.</strong> Nada foi marcado no nome da Lívia. Os mais próximos:', 'err')
                 + f'<div style="margin-top:12px;">{slots(["14:30", "15:00", "16:30"])}</div><span class="cap mut" style="display:block;margin-top:8px;">Quinta, 3 de dezembro · com Bianca</span>')
    conflict = card(f'{note("<strong>Este horário cruza com:</strong>", "err")}<div class="col" style="gap:8px;margin-top:12px;">'
                    f'<div class="blk" style="padding:10px 12px;"><span class="b14 sb">Débora Nunes</span><span class="cap mut" style="display:block;">09:30 às 10:30 · Design de sobrancelhas</span></div>'
                    f'<div class="blk" style="padding:10px 12px;background:repeating-linear-gradient(135deg,#FFFDFB 0 6px,#F6EEED 6px 12px);"><span class="b14 sb">Ocupado</span><span class="cap mut" style="display:block;">09:00 às 09:30 · em outro lugar</span></div></div>'
                    f'<p class="cap mut" style="margin:10px 0 0;">Encaixe por cima não existe. Escolha outra hora ou outra profissional.</p>')
    past = card(f'<div class="fl"><span class="lb">Começa</span><div class="time bad" style="width:132px;">{ico("clock", 18)}09:00</div>'
                f'<div class="hint">{err_line("Este horário já passou. Agora são 10:20.")}</div></div>'
                f'<div class="fl" style="margin-top:16px;"><span class="lb">Começa</span><div class="time bad" style="width:132px;">{ico("clock", 18)}00:15</div>'
                f'<div class="hint">{err_line("Este horário não existe por causa do horário de verão.")}</div></div>')
    overlap = card(note('<strong>Lívia Martins já tem um horário neste salão às 14:00</strong> (Manicure em gel com Bianca). Escolha outra hora.', 'err')
                   + '<p class="cap mut" style="margin:10px 0 0;">Horários dela em outros salões não são conferidos nem mostrados.</p>')
    staff = card(note('<strong>Juliana não faz Coloração.</strong> Volte e escolha outra profissional.', 'err')
                 + '<div style="height:10px;"></div>' + note('<strong>Coloração saiu do ar.</strong> Volte e escolha outro serviço.', 'err')
                 + '<div style="height:10px;"></div>' + note('<strong>Bianca está desativada.</strong> Escolha outra profissional.', 'err'))
    closed = card(note('<strong>O salão não abre aos domingos.</strong> Dá para encaixar mesmo assim: ao marcar, a tela pede para você confirmar.', 'warn'))
    body = (labeled('Horário pego por outra pessoa, com os 3 mais próximos', taken) + labeled('Encaixe que cruza outro compromisso', conflict)
            + labeled('Início no passado e hora que não existe', past) + labeled('Cliente com outro horário no salão', overlap)
            + labeled('Profissional ou serviço que não vale mais', staff) + labeled('Dia em que o salão não abre (encaixe)', closed))
    doc('V2-NGW-22-Recusas.dc.html', 'NGW-22 Marcar · recusas do horário e do encaixe', sheet(body), 1280, 800, CSS)

    loading = card(f'<div class="row" style="gap:16px;align-items:flex-start;"><div class="col" style="gap:10px;width:46%;">{sk("70%", 16)}{sk("100%", 150, 12)}</div>'
                   f'<div class="col grow" style="gap:10px;">{sk("60%", 14)}<div class="row" style="gap:8px;flex-wrap:wrap;">{"".join(sk("68px", 40, 20) for _ in range(6))}</div></div></div>')
    full = mini_state('Quinta, 3 de dezembro está cheia', 'Nenhum horário livre para Manicure em gel com Bianca. Próximo dia com horário: sexta, 4.',
                      'cal-x', f'<div class="row" style="gap:8px;justify-content:center;">{btn("Ver sexta, 4", "out", sm=True)}{btn("Encaixe", "pri", "clock", sm=True)}</div>')
    shut = mini_state('O salão não abre neste dia', 'Domingo é fechado no Studio Bela Flor. Se combinou com a cliente, use o encaixe.', 'cal',
                      btn('Encaixe', 'out', 'clock', sm=True))
    offline = mini_state('Você está sem conexão', 'Os horários aparecem assim que a internet voltar. O que você escolheu continua aqui.', 'wifi-off', btn('Tentar de novo', 'pri', sm=True))
    body = (labeled('Carregando', loading) + labeled('Dia sem horário livre, com "Encaixe" ao lado', full)
            + labeled('Dia fechado', shut) + labeled('Sem internet', offline))
    doc('V2-NGW-22-Estados.dc.html', 'NGW-22 Marcar · dia e horário: estados', sheet(body, cols='1fr 1fr'), 1280, 800, CSS)

    days = [('Q', 3), ('S', 4), ('S', 5), ('D', 6), ('S', 7), ('T', 8)]
    content = (f'<div class="col" style="padding:16px 16px 0;"><div class="row"><h2 class="hl grow">Dia e horário</h2></div>'
               f'<div style="margin-top:12px;">{seg2(["Horários livres", "Encaixe"], "Horários livres", "width:100%;")}</div>'
               f'<div class="row" style="margin:16px 0 8px;"><span class="lbl grow">Dezembro</span><a class="lk" href="#">{ico("cal", 18)}Mês</a></div>'
               f'{week(days, 3, off=(6,))}<span class="cap mut" style="margin-top:12px;">Quinta, 3 de dezembro · horário de Brasília</span>'
               f'<span class="th8" style="margin:12px 0 8px;">Manhã</span>{slots(["10:30", "11:00", "11:30"])}'
               f'<span class="th8" style="margin:16px 0 8px;">Tarde</span>{slots(["13:30", "14:00", "14:30", "15:00", "16:30", "17:00"], "14:00")}</div>')
    doc('V2-NGW-22-Horario-celular.dc.html', 'NGW-22 Marcar · dia e horário, celular',
        phone_book(3, content, btn('Continuar', 'pri', style='width:100%;')), 390, 844, CSS)


# ----------------------------------------------------------------------- NGW-23
def review_main(note_value='Prefere a cadeira perto da janela.', locked=False):
    lk = ' locked' if locked else ''
    return (f'<section class="card{lk}" style="padding:20px 24px;"><h2 class="hl">Confira e marque</h2>'
            f'<div class="row" style="gap:14px;margin-top:16px;">{initials("AS", 48, 16)}<div class="col grow"><span class="lbl">Aparecida Souza</span>'
            f'<span class="meta" style="margin-top:0;">(43) 99876-5512</span></div>{app_tag(False)}</div>'
            f'<div style="height:1px;background:#EBDDDC;margin:16px 0;"></div>'
            f'<span class="ovl">Sábado, 5 de dezembro</span><div class="row" style="gap:12px;margin-top:4px;"><span class="pf t28">08:30 às 09:15</span>'
            f'<span class="cap mut">horário de Brasília</span></div>'
            f'<div class="tags" style="margin-top:10px;">{tag("Encaixe", "pink", "clock")}{tag("Fora da jornada", "warn", "warn")}</div>'
            f'<div class="row" style="gap:12px;margin-top:16px;padding:12px 0;border-top:1px solid #EBDDDC;border-bottom:1px solid #EBDDDC;">'
            f'{photo("carla", 36)}<div class="col grow"><span class="b14 sb">Design de sobrancelhas</span><span class="cap mut">com Carla · 08:30 às 09:15</span></div>'
            f'<span class="b14 sb">R$ 45,00</span></div>'
            f'<div class="fl" style="margin-top:16px;"><span class="lb">Recado para a equipe (opcional)</span>'
            f'<div class="area" style="min-height:72px;">{note_value}</div><div class="hint"><span>Só a equipe vê. Não vai para a cliente.</span><span>{len(note_value)}/300</span></div></div>'
            f'</section>')


def review_aside(sending=False):
    b = spin_btn('Marcando', style='width:100%;') if sending else btn('Marcar', 'pri', 'check', style='width:100%;')
    back = f'<span class="btn txt{" locked" if sending else ""}" style="width:100%;height:48px;">Voltar e mudar</span>'
    nt = note('Ela não recebe aviso: está sem o app. Combine pelo WhatsApp do salão.', 'info', 'chat', style='margin-top:12px;')
    return summary([('clock', 'Duração', val('45 min')), ('cash', 'Valor no salão', val('R$ 45,00', 'pago no salão, como sempre'))],
                   b + back, nt, title='Marcar')


def ngw23():
    doc('V2-NGW-23-Revisao.dc.html', 'NGW-23 Marcar · revisão',
        shell(book_page(4, review_main(), review_aside())), 1280, 800, CSS)

    dlg = dialog('Fora da jornada da Carla. Marcar mesmo assim?',
                 '<p class="b16" style="margin:0;">Sábado, 08:30 às 09:15. A Carla começa às 9:00 no sábado. O horário entra na agenda com a marca "Fora da jornada".</p>',
                 btn('Marcar mesmo assim', 'pri') + btn('Escolher outro horário', 'txt'), 460)
    doc('V2-NGW-23-Confirmar.dc.html', 'NGW-23 Marcar · confirmação de fora da jornada',
        shell(book_page(4, review_main(), review_aside()), overlay=dlg), 1280, 800, CSS)

    sending = card(f'{spin_btn("Marcando", style="width:100%;")}<span class="btn txt locked" style="width:100%;height:48px;">Voltar e mudar</span>'
                   f'<p class="cap mut" style="margin:8px 0 0;">Tudo travado até a resposta, também o voltar do navegador. O segundo toque não marca de novo.</p>')
    refusals = card('<div class="col" style="gap:10px;">' + ''.join(err_line(t) for t in [
        'Você marca só na sua agenda.',
        'O salão está suspenso: não dá para marcar agora.',
        'O salão está encerrado: só consulta.',
        'O painel está bloqueado pelo plano em atraso. Os horários marcados continuam valendo.',
        'Este horário mudou de situação. Abra a agenda de novo.',
        'Sem conexão. Nada foi marcado.',
    ]) + '</div><p class="cap mut" style="margin:12px 0 0;">Cada recusa do banco chega com a frase dela, no lugar do botão. O que foi escolhido e o recado ficam.</p>')
    closedday = dialog_card('O salão não abre neste dia. Marcar mesmo assim?',
                            '<p class="b14" style="margin:0;">Domingo, 6 de dezembro, 10:00 às 10:45. O horário entra na agenda com a marca "Fora da jornada".</p>',
                            btn('Marcar mesmo assim', 'pri', sm=True) + btn('Escolher outro dia', 'txt', sm=True))
    withapp = card(note('<strong>A Lívia tem o app.</strong> Ela recebe "Horário marcado pelo salão" e o horário aparece em Agendamentos, com lembrete. O recado não vai para ela.', 'ok', 'bell'))
    error = card(note('<strong>Não deu para marcar.</strong> Nada foi marcado. O que você escolheu continua aqui. Tente de novo.', 'err')
                 + f'<div class="row" style="margin-top:12px;">{btn("Tentar de novo", "pri", sm=True)}</div>')
    done = card(toast('Horário marcado para Aparecida Souza, sábado às 08:30.', 'Ver') +
                '<p class="cap mut" style="margin:10px 0 0;">A tela fecha e a agenda abre no dia, com o horário selecionado.</p>')
    body = (labeled('Marcando (trava, regra 13)', sending) + labeled('Recusas do banco (FR-032)', refusals) + labeled('Dia fechado', closedday)
            + labeled('Cliente com o app', withapp) + labeled('Falha', error) + labeled('Deu certo', done))
    doc('V2-NGW-23-Estados.dc.html', 'NGW-23 Marcar · revisão: estados', sheet(body), 1280, 800, CSS)

    # success: the agenda with the new appointment open (NGW-03 and NGW-04 small changes)
    events = [
        (0, 9, 10, ev('Fernanda Lima', '09:00 · Escova', check=True), ''),
        (0, 10.5, 11.5, ev('Camila Rocha', '10:30 · Corte'), ''),
        (1, 9, 10.5, ev('Luana Martins', '09:00 · Manicure em gel'), ''),
        (1, 11, 12, ev('Maria Souza', '11:00 · Alongamento', tag('Pelo salão', 'mute')), ''),
        (2, 8.5, 9.25, ev('Aparecida Souza', '08:30 · Design de sobrancelhas', tag('Sem app', 'mute') + tag('Encaixe', 'pink')), 'cur'),
        (2, 9.5, 10.5, ev('Débora Nunes', '09:30 · Sobrancelhas'), ''),
        (2, 11, 12, f'<div class="row" style="gap:6px;">{ico("lock", 14)}<span class="b14 sb">Bloqueado</span></div><div class="cap mut">11:00</div>', 'blk'),
        (3, 10, 12, ev('Gabriela Reis', '10:00 · Extensão de cílios'), ''),
    ]
    ag = agenda(24, 128, 824, 656, 8, 12, STAFF, events, sub=['2 horários', '2 horários', '3 horários', '1 horário'], hour_px=124)
    tb = agenda_toolbar('Sábado, 5 de dezembro', f'<div class="row" style="position:absolute;right:432px;top:70px;gap:12px;">'
                        f'{btn("Bloquear", "out", "lock", sm=True)}{btn("Marcar", "pri", "cal-p", sm=True)}</div>')
    pane = (f'<aside class="pane" aria-label="Detalhe do horário"><div class="pane-h"><span class="lbl grow">Detalhe do horário</span>'
            f'<a class="icb" href="#" aria-label="Fechar">{ico("close", 24)}</a></div><div class="pane-b">'
            f'<div class="row" style="gap:14px;">{initials("AS", 48, 16)}<div class="col grow"><a class="pf t22" href="V2-NGW-25-Ficha.dc.html" style="display:flex;align-items:center;gap:4px;">Aparecida Souza{ico("chev-r", 20, "#6B3B52")}</a>'
            f'<a class="lk" href="#" style="padding:0;height:32px;">{ico("chat", 18)}Conversar no WhatsApp{ico("ext", 16)}</a></div></div>'
            f'<div class="tags" style="margin-top:12px;">{tag("Confirmado", "ok", "check")}{tag("Sem app", "mute")}{tag("Pelo salão", "mute", "store")}{tag("Encaixe", "pink", "clock")}{tag("Fora da jornada", "warn")}</div>'
            f'<span class="ovl" style="display:block;margin-top:16px;">Sábado, 5 de dezembro</span><span class="pf t22" style="display:block;">08:30 às 09:15</span>'
            f'<div style="padding:10px 0;border-top:1px solid #EBDDDC;border-bottom:1px solid #EBDDDC;margin-top:10px;"><span class="b14 sb">Design de sobrancelhas</span>'
            f'<span class="cap mut" style="display:block;">com Carla · 08:30 às 09:15</span></div>'
            f'<span class="ovl" style="display:block;margin-top:14px;">Recado da equipe</span>'
            f'<div class="area" style="min-height:0;padding:10px 14px;font-size:14px;line-height:20px;margin-top:6px;">Prefere a cadeira perto da janela.<span class="cap mut" style="display:block;margin-top:2px;">Só a equipe vê</span></div>'
            f'<span class="ovl" style="display:block;margin-top:14px;">Histórico</span>'
            f'<div class="row" style="gap:10px;align-items:flex-start;margin-top:6px;"><i class="dot" style="background:#6B3B52;"></i>'
            f'<span class="b14">Hoje, 10:20 · Renata Lopes (gerência) marcou pelo salão, como encaixe fora da jornada.</span></div></div>'
            f'<div class="pane-f"><div class="row" style="gap:8px;">{btn("Remarcar", "out", "swap", style="flex:1;")}{btn("Cancelar horário", "dngo", style="flex:1;padding:0 12px;")}</div></div></aside>')
    tst = f'<div style="position:absolute;left:24px;bottom:28px;width:400px;z-index:4;">{toast("Horário marcado para Aparecida Souza.")}</div>'
    body = f'<main class="scr desk">{topbar("agenda", ACTOR, 7, clients=True)}{tb}{ag}{pane}{tst}</main>'
    doc('V2-NGW-23-Na-agenda.dc.html', 'NGW-23 Marcar · deu certo: o horário aberto na agenda (ajustes da NGW-03 e 04)', body, 1280, 800, CSS)

    content = (f'<div class="col" style="padding:16px 16px 0;"><h2 class="hl">Confira e marque</h2>'
               f'<div class="row" style="gap:12px;margin-top:12px;">{initials("AS", 40, 14)}<div class="col grow"><span class="b14 sb">Aparecida Souza</span>'
               f'<span class="cap mut">(43) 99876-5512</span></div>{app_tag(False)}</div>'
               f'<span class="ovl" style="margin-top:16px;">Sábado, 5 de dezembro</span><span class="pf t22">08:30 às 09:15</span><span class="cap mut">horário de Brasília</span>'
               f'<div class="tags" style="margin-top:8px;">{tag("Encaixe", "pink", "clock")}{tag("Fora da jornada", "warn", "warn")}</div>'
               f'<div class="row" style="gap:12px;margin-top:12px;padding:10px 0;border-top:1px solid #EBDDDC;border-bottom:1px solid #EBDDDC;">{photo("carla", 32)}'
               f'<div class="col grow"><span class="b14 sb">Design de sobrancelhas</span><span class="cap mut">com Carla · R$ 45,00</span></div></div>'
               f'<div class="fl" style="margin-top:12px;"><span class="lb">Recado para a equipe (opcional)</span><div class="area" style="min-height:64px;">Prefere a cadeira perto da janela.</div>'
               f'<div class="hint"><span>Só a equipe vê.</span><span>34/300</span></div></div></div>')
    doc('V2-NGW-23-Revisao-celular.dc.html', 'NGW-23 Marcar · revisão, celular',
        phone_book(4, content, btn('Marcar', 'pri', 'check', style='width:100%;')), 390, 844, CSS)
