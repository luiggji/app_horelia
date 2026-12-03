"""NGW-37 to NGW-39 (spec 010): browser notifications, the shell banners, menu and install
prompts, and the account and security page."""
from c010 import *

NOTES = {
    '37': 'Avisos no navegador (escolha 7): cada pessoa liga no próprio navegador, depois de um convite que explica o que chega; o pedido do navegador só aparece depois de "Ligar". O aviso traz só o tipo, o dia, a hora e o serviço, nunca o nome, o telefone nem o recado da cliente, porque aparece na tela bloqueada e no computador da recepção. A profissional recebe os dela; dona e gerência, os do salão todo; o que o salão faz não avisa quem fez. Tocar abre o detalhe com a situação de agora. Negado: como reativar, sem pedir de novo. iPhone: só com o painel na tela de início (iOS 16.4 ou mais novo).',
    '38': 'Faixas, menu e instalar. O menu da conta é o mesmo para os três papéis (Conta e segurança, Avisos neste navegador, Trocar de pessoa no computador do salão, Sair deste salão, Sair); o que muda por papel é a lista "Seu salão". Faixas, na ordem: sem internet, atualizando, suspenso, teste acabando ou acabado; no máximo duas ao mesmo tempo. Versão nova: "Atualizar" sem recarregar sozinho (escolha 8); com algo digitado, espera. Versão que não funciona mais: atualiza antes da próxima ação, sem perder o digitado. Acesso retirado: em até 5 minutos ou na próxima ação, sai do salão com o aviso. Instalar: uma vez, com "Agora não"; no iPhone, o passo a passo do Safari.',
    '39': 'Conta e segurança: o segundo passo (ligado desde quando, códigos novos, que é obrigatório para dona e gerência e opcional para a profissional), "Sair de todos os lugares" (Negócios e app da cliente, na consulta seguinte, com confirmação) e "Sair deste salão" (menos a única dona). Com a escolha P2-A, a sessão do computador do salão vale só para a aba em que entrou; a tela diz isso.',
}
CSS = CSS10


def agenda_bg(role='dona', banner='', overlay='', tb_right=''):
    events = [
        (0, 9, 10, ev('Fernanda Lima', '09:00 · Escova', check=True), 'done'),
        (0, 13, 14, ev('Camila Rocha', '13:00 · Corte'), ''),
        (1, 9, 10.5, ev('Luana Martins', '09:00 · Manicure em gel', check=True), ''),
        (1, 14, 15.5, ev('Lívia Martins', '14:00 · Manicure em gel'), ''),
        (2, 10.5, 11.5, ev('Débora Nunes', '10:30 · Sobrancelhas'), ''),
        (3, 13.5, 15, ev('Gabriela Reis', '13:30 · Extensão de cílios'), ''),
    ]
    off = 52 if banner else 0
    bh = banner.count('class="banner') * 68
    tb = (f'<div class="row" style="position:absolute;left:24px;top:{70 + bh}px;gap:12px;height:44px;">{btn("Hoje", "out", sm=True)}'
          f'<a class="rnd" href="#" aria-label="Dia anterior">{ico("chev-l", 20)}</a><a class="rnd" href="#" aria-label="Próximo dia">{ico("chev-r", 20)}</a>'
          f'<h1 class="pf t22" style="margin-left:6px;">Quinta, 3 de dezembro</h1></div>{tb_right}')
    ag = agenda(24, 128 + bh, 1232, 656 - bh, 9, 15, STAFF, events, now=10.33, hour_px=84 if not bh else 76, sub=['2 horários', '2 horários', '1 horário', '1 horário'])
    bnr = f'<div style="position:absolute;left:0;right:0;top:56px;z-index:2;">{banner}</div>' if banner else ''
    return f'<main class="scr desk">{topbar("agenda", role, 7, clients=True)}{bnr}{tb}{ag}{overlay}</main>'


# ----------------------------------------------------------------------- NGW-37
def invite_push(locked=False):
    acts = (spin_btn('Ligando') + '<span class="btn txt locked">Agora não</span>') if locked else (btn('Ligar', 'pri', 'bell') + btn('Agora não', 'txt'))
    return (f'<div class="card" role="dialog" aria-labelledby="pu" style="position:absolute;right:24px;top:72px;width:400px;padding:20px 22px;z-index:5;box-shadow:0 16px 40px rgba(69,36,58,.2);">'
            f'<div class="row" style="gap:12px;align-items:flex-start;"><div style="width:44px;height:44px;border-radius:50%;background:#FAD8E2;display:flex;align-items:center;justify-content:center;flex:none;">{ico("bell", 22, "#6B3B52")}</div>'
            f'<div class="col grow"><h2 id="pu" class="pf t18">Saiba na hora quando uma cliente marcar ou cancelar</h2>'
            f'<p class="b14" style="margin:6px 0 0;">O aviso mostra o dia, a hora e o serviço. O nome da cliente não aparece, porque o aviso fica à vista na tela.</p></div></div>'
            f'<div class="row" style="gap:8px;margin-top:14px;justify-content:flex-end;">{acts}</div></div>')


WHERE = [('monitor', 'Chrome e Edge no computador e no Android', 'Com o navegador aberto, mesmo com o Negócios fechado.'),
         ('mobile', 'iPhone', 'Só com o Negócios na tela de início, no iOS 16.4 ou mais novo.'),
         ('mail', 'Com o navegador fechado', 'O aviso chega quando ele abrir. O e-mail ao salão continua.')]


def where_list():
    return ''.join(f'<div class="row" style="gap:12px;align-items:flex-start;padding:10px 0;{"border-top:1px solid #EBDDDC;" if i else ""}">{ico(ic, 22, "#6B3B52")}'
                   f'<div class="col"><span class="b14 sb">{t}</span><span class="cap mut">{s}</span></div></div>' for i, (ic, t, s) in enumerate(WHERE))


def notif_page(on=True):
    head = page_head('Avisos neste navegador', '', 'Vale só para este navegador. Cada aparelho liga o seu.')
    sw = (f'<section class="sec"><div class="row" role="switch" aria-checked="{"true" if on else "false"}" style="gap:14px;"><span class="col grow">'
          f'<span class="b16 sb">Novo horário e cancelamento pela cliente</span><span class="cap mut">Você recebe os do salão todo. A profissional recebe só os dela.</span></span>{switch(on)}</div>'
          f'<div style="margin-top:16px;"><span class="th8">Como chega</span><div class="col" style="gap:10px;margin-top:8px;">'
          f'{push_card("Novo horário", "Terça 10/12, 14:30 · Escova")}{push_card("Horário cancelado pela cliente", "Terça 10/12, 14:30", "há 2 min")}</div></div></section>')
    side = f'<section class="sec" style="width:380px;flex:none;"><h2 class="hl" style="font-size:16px;line-height:22px;">Onde funciona</h2><div style="margin-top:6px;">{where_list()}</div></section>'
    return head + f'<div class="ph-b"><div class="row" style="gap:24px;align-items:flex-start;"><div class="col grow">{sw}</div>{side}</div></div>'


def ngw37():
    doc('V2-NGW-37-Convite.dc.html', 'NGW-37 Convite para ligar os avisos · primeira vez na agenda', agenda_bg(overlay=invite_push()), 1280, 800, CSS)
    doc('V2-NGW-37-Avisos.dc.html', 'NGW-37 Avisos neste navegador · ligado, com o exemplo do aviso', desk10(notif_page(), 'start', sidebar=False, nav='agenda'), 1280, 800, CSS)

    def small(title, text, icon, button='', kind=None):
        b = f'<div class="row" style="margin-top:12px;gap:8px;flex-wrap:wrap;">{button}</div>' if button else ''
        return card(f'<div class="row" style="gap:10px;">{ico(icon, 24, "#6B3B52")}<span class="pf t18">{title}</span></div><p class="b14" style="margin:8px 0 0;">{text}</p>{b}')
    denied = small('Os avisos estão bloqueados', 'Você negou o pedido neste navegador. Para ligar: clique no cadeado ao lado do endereço, em Notificações, e escolha Permitir. Não pedimos de novo sozinhos.', 'bell-off')
    ios = small('No iPhone, instale primeiro', 'Os avisos só funcionam com o Negócios na tela de início (iOS 16.4 ou mais novo).', 'mobile', btn('Ver o passo a passo', 'pri', sm=True))
    nosup = small('Este navegador não manda avisos', 'Use o Chrome ou o Edge. O e-mail ao salão continua chegando.', 'ban')
    turning = card(f'<div class="row" role="switch" aria-checked="false" style="gap:14px;"><span class="b14 sb grow">Novo horário e cancelamento</span><i class="spin" style="border-color:rgba(182,59,100,.25);border-top-color:#B63B64;"></i></div>'
                   '<p class="cap mut" style="margin:8px 0 0;">Esperando a resposta do navegador. O interruptor fica travado.</p>')
    off = card(f'<div class="row" role="switch" aria-checked="false" style="gap:14px;"><span class="col grow"><span class="b14 sb">Avisos desligados</span>'
               f'<span class="cap mut">Este navegador não recebe mais nada do salão.</span></span>{switch(False)}</div>')
    stale = card(push_card('Novo horário', 'Terça 10/12, 14:30 · Escova', 'ontem') + '<p class="cap mut" style="margin:10px 0 0;">Tocar abre o detalhe com a situação de agora:</p>'
                 + f'<div class="row" style="gap:8px;margin-top:6px;">{tag("Cancelado pela cliente", "mute", "cal-x")}</div>')
    fail = card(note('<strong>Não deu para ligar os avisos.</strong> Tente de novo em instantes.', 'err') + f'<div class="row" style="margin-top:12px;">{btn("Tentar de novo", "pri", sm=True)}</div>')
    loading = card(f'{sk("60%", 14)}<div style="height:10px;"></div>{sk("100%", 64, 16)}')
    lost = small('Avisos parados', 'Você saiu da conta ou perdeu o acesso ao salão: este navegador não recebe mais nada dele.', 'bell-off')
    body = (f'<div class="col" style="gap:12px;">{labeled("Negado: como reativar", denied)}{labeled("Navegador sem suporte", nosup)}</div>'
            + f'<div class="col" style="gap:12px;">{labeled("iPhone no Safari", ios)}{labeled("Ligando (trava)", turning)}{labeled("Desligado", off)}</div>'
            + f'<div class="col" style="gap:12px;">{labeled("Aviso de um horário que mudou", stale)}{labeled("Saiu ou perdeu o acesso", lost)}</div>'
            + f'<div class="col" style="gap:12px;">{labeled("Falha", fail)}{labeled("Carregando", loading)}</div>')
    doc('V2-NGW-37-Estados.dc.html', 'NGW-37 Avisos · estados', sheet(body, cols='repeat(4,minmax(0,1fr))', style='gap:16px 20px;'), 1280, 800, CSS)

    content = (f'<div class="col" style="padding:12px 16px 0;gap:12px;"><h1 class="pf t22">Avisos neste navegador</h1>'
               f'{note("<strong>No iPhone, os avisos só funcionam com o Negócios na tela de início</strong> (iOS 16.4 ou mais novo).", "info", "mobile")}'
               f'<div class="card" style="padding:16px;"><span class="th8">Como instalar</span>{ios_steps()}</div></div>')
    doc('V2-NGW-37-Avisos-celular.dc.html', 'NGW-37 Avisos · iPhone no Safari (instalar primeiro)', phone10(content, 'agenda'), 390, 844, CSS)


def ios_steps():
    steps = [('share', 'Toque em Compartilhar', 'O quadrado com a seta, na barra do Safari.'),
             ('plus-sq', 'Escolha "Adicionar à Tela de Início"', 'Role a lista para baixo se não aparecer.'),
             ('check-c', 'Toque em Adicionar', 'O Horélia Negócios aparece na tela, com o ícone da Horélia.')]
    return ''.join(f'<div class="row" style="gap:12px;align-items:flex-start;padding:10px 0;{"border-top:1px solid #EBDDDC;" if i else ""}">'
                   f'<span class="stp on" aria-hidden="true" style="margin-top:2px;">{i + 1}</span><div class="col grow"><span class="b14 sb">{t}</span><span class="cap mut">{s}</span></div>{ico(ic, 22, "#6B3B52")}</div>'
                   for i, (ic, t, s) in enumerate(steps))


# ----------------------------------------------------------------------- NGW-38
def account_menu(shared=False, role='dona'):
    sw = f'<a class="mi" role="menuitem" href="#">{ico("switch", 20)}Trocar de pessoa</a>' if shared else ''
    leave = '' if role == 'dona' else f'<a class="mi" role="menuitem" href="#">{ico("logout", 20)}Sair deste salão</a>'
    return (f'<div class="menu" role="menu" aria-label="Menu da conta" style="position:static;min-width:0;box-shadow:0 12px 28px rgba(69,36,58,.16);">'
            f'<a class="mi" role="menuitem" href="V2-NGW-39-Conta.dc.html">{ico("shield", 20)}Conta e segurança</a>'
            f'<a class="mi" role="menuitem" href="V2-NGW-37-Avisos.dc.html">{ico("bell", 20)}Avisos neste navegador</a>{sw}<div class="sepl"></div>{leave}'
            f'<a class="mi" role="menuitem" href="#">{ico("logout", 20)}Sair</a></div>')


def ngw38():
    def sideblock(role, draft=False):
        return f'<div style="position:relative;height:520px;width:100%;">{side10("", role, draft).replace("position:absolute;left:0;top:56px;bottom:0;width:240px;", "")}</div>'
    def mk(role, draft=False):
        return f'<div class="card" style="padding:0;overflow:hidden;">{side10("", role, draft)}</div>'
    css_fix = '<style>.board .side{position:static;width:auto;border-right:0;background:#FFFDFB;}</style>'
    body = (css_fix + labeled('Dona, salão em rascunho', mk('dona', True)) + labeled('Dona, salão no ar', mk('dona'))
            + labeled('Gerência e recepção', mk('gerencia')) + labeled('Profissional', mk('pro'))
            + labeled('Menu da conta (computador do salão)', account_menu(shared=True, role='gerencia')))
    doc('V2-NGW-38-Menu.dc.html', 'NGW-38 Menu por papel · a lista "Seu salão" e o menu da conta',
        sheet(body, cols='repeat(5,minmax(0,1fr))', style='gap:16px;'), 1280, 800, CSS)

    two = banners10('offline') + banners10('trial-ending')
    doc('V2-NGW-38-Agenda-faixas.dc.html', 'NGW-38 Agenda com duas faixas · sem internet e teste acabando', agenda_bg(banner=two), 1280, 800, CSS)

    rows = [('Sem internet', banners10('offline')), ('Versão nova (não recarrega sozinho)', banners10('version')), ('Atualizando', banners10('updating')),
            ('Suspenso, para a dona (com o motivo)', banners10('suspended')), ('Suspenso, para a equipe', banners10('suspended-team')),
            ('Encerrado: só consulta', banners10('closed')), ('Teste acabando', banners10('trial-ending')), ('Teste acabado sem plano', banners10('trial-ended')),
            ('Computador do salão', banners10('shared'))]
    body = ''.join(f'<section class="col"><h2 class="sheetlbl">{t}</h2><div style="border-radius:12px;overflow:hidden;">{b}</div></section>' for t, b in rows)
    doc('V2-NGW-38-Faixas.dc.html', 'NGW-38 Faixas do painel · cada uma sozinha', sheet(body, cols='repeat(2,minmax(0,1fr))', style='gap:16px 24px;'), 1280, 800, CSS)

    install = card(f'<div class="row" style="gap:12px;align-items:flex-start;"><img src="/_blob/{BLOB["wordmark"]}" alt="" style="display:none;">'
                   f'<div style="width:48px;height:48px;border-radius:12px;background:#B63B64;display:flex;align-items:center;justify-content:center;flex:none;color:#FFFFFF;">{ico("cal", 24)}</div>'
                   f'<div class="col grow"><span class="pf t18">Instalar na tela inicial</span><span class="b14" style="margin-top:4px;">O Horélia Negócios abre como um app, em tela própria, sem a barra do navegador.</span></div></div>'
                   f'<div class="row" style="gap:8px;margin-top:14px;justify-content:flex-end;">{btn("Agora não", "txt", sm=True)}{btn("Instalar", "pri", "download", sm=True)}</div>')
    ios = card(f'<span class="pf t18">Adicionar à Tela de Início</span><p class="b14" style="margin:6px 0 4px;">No iPhone, pelo Safari:</p>{ios_steps()}'
               f'<div class="row" style="margin-top:8px;">{btn("Entendi", "pri", sm=True)}</div>')
    removed = card(f'<div class="row" style="gap:10px;">{ico("user-x", 24, "#6B3B52")}<span class="pf t18">O seu acesso ao Studio Bela Flor foi retirado</span></div>'
                   '<p class="b14" style="margin:8px 0 0;">Nada do salão fica na tela. Se for engano, fale com a dona.</p>'
                   f'<div class="row" style="margin-top:12px;">{btn("Ir para a escolha do salão", "pri", sm=True)}</div>')
    outdated = card(f'<div class="row" style="gap:10px;">{ico("refresh", 24, "#6B3B52")}<span class="pf t18">Atualizando antes de continuar</span></div>'
                    '<p class="b14" style="margin:8px 0 0;">Esta versão não funciona mais. O que você digitou fica guardado e volta depois.</p>'
                    f'<div class="row" style="margin-top:12px;">{spin_btn("Atualizando")}</div>')
    waiting = card(banners10('version', phone_=True).replace('class="banner bn-info"', 'class="banner bn-info" style="border-radius:12px;padding:12px 14px;"')
                   + '<p class="cap mut" style="margin:10px 0 0;">Com um texto digitado ou um envio em andamento, o painel espera você terminar. "Atualizar" volta para a mesma tela.</p>')
    offline = card(state('Você está sem internet', 'Não mostramos uma agenda velha como se fosse a de agora.', 'wifi-off', btn('Tentar de novo', 'pri', sm=True)), '20px 16px')
    ended = card(f'<div class="row" style="gap:10px;">{ico("logout", 24, "#6B3B52")}<span class="pf t18">A sua sessão terminou</span></div>'
                 '<p class="b14" style="margin:8px 0 0;">Computador do salão: passaram 8 horas, ou alguém usou "Sair de todos os lugares". Entre de novo.</p>'
                 f'<div class="row" style="margin-top:12px;">{btn("Entrar", "pri", sm=True)}</div>')
    body = (f'<div class="col" style="gap:12px;">{labeled("Instalar (Chrome e Edge), uma vez", install)}{labeled("Acesso retirado", removed)}</div>'
            + f'<div class="col" style="gap:12px;">{labeled("iPhone: passo a passo do Safari", ios)}{labeled("Sessão terminou", ended)}</div>'
            + f'<div class="col" style="gap:12px;">{labeled("Versão nova com algo digitado", waiting)}{labeled("Versão que não funciona mais", outdated)}</div>'
            + labeled('Sem internet ao abrir', offline))
    doc('V2-NGW-38-Instalar.dc.html', 'NGW-38 Instalar, acesso retirado, versão nova e sem internet', sheet(body, cols='repeat(4,minmax(0,1fr))', style='gap:16px 20px;'), 1280, 800, CSS)

    sheet_html = (f'<div class="dim"></div><div class="sheet" role="dialog" aria-modal="true" aria-label="Adicionar à Tela de Início" style="padding:0 20px 34px;">'
                  f'<div class="handle"></div><h2 class="pf t22" style="margin-top:18px;">Adicionar à Tela de Início</h2>'
                  f'<p class="b14" style="margin:6px 0 4px;">Abre como um app, com o ícone da Horélia.</p>{ios_steps()}'
                  f'<div class="col" style="margin-top:12px;gap:4px;">{btn("Entendi", "pri", style="width:100%;")}{btn("Agora não", "txt", style="width:100%;height:48px;")}</div></div>')
    doc('V2-NGW-38-Instalar-celular.dc.html', 'NGW-38 Instalar no iPhone · folha com o passo a passo',
        phone10('<div class="col" style="padding:12px 16px;"><h1 class="pf t22">Agenda</h1></div>', 'agenda', banner=banners10('version', phone_=True), bottom=sheet_html), 390, 844, CSS)


# ----------------------------------------------------------------------- NGW-39
def account_page(role='dona', mfa=True):
    ini, name, mail = ME[role]
    head = page_head('Conta e segurança', '', f'{name} · {mail}')
    if mfa:
        sf = (f'<div class="row" style="gap:10px;"><h2 class="hl grow">Segundo passo</h2>{tag("Ligado", "ok", "check")}</div>'
              f'<p class="b14" style="margin:6px 0 0;">Com o app autenticador desde 2 de dezembro. Restam 9 códigos de recuperação.</p>'
              f'<p class="cap mut" style="margin:6px 0 0;">Obrigatório para dona e gerência e recepção.</p>'
              f'<div class="row" style="gap:8px;margin-top:14px;">{btn("Gerar códigos novos", "out", "key", sm=True)}{btn("Trocar de celular", "txt", "mobile", sm=True)}</div>')
    else:
        sf = (f'<div class="row" style="gap:10px;"><h2 class="hl grow">Segundo passo</h2>{tag("Desligado", "mute")}</div>'
              f'<p class="b14" style="margin:6px 0 0;">Opcional para a profissional. Protege a sua conta com um código do celular na entrada.</p>'
              f'<div class="row" style="margin-top:14px;">{btn("Ligar o segundo passo", "pri", "shield", sm=True)}</div>')
    out = (f'<h2 class="hl">Onde você está conectada</h2><p class="b14" style="margin:6px 0 0;">Termina as sessões no Horélia Negócios e no app da Horélia, em todos os aparelhos.</p>'
           f'<div class="row" style="margin-top:14px;">{btn("Sair de todos os lugares", "dngo", "logout", sm=True)}</div>')
    shared = (f'<h2 class="hl">Computador do salão</h2><p class="b14" style="margin:6px 0 0;">Nesta aba, a sessão termina ao fechar ou em 8 horas, e nada fica guardado. Outra aba pede para entrar de novo.</p>')
    leave = ('' if role == 'dona' else f'<section class="sec"><h2 class="hl">Studio Bela Flor</h2><p class="b14" style="margin:6px 0 0;">Você deixa de ver a agenda do salão. A dona vê que você saiu.</p>'
             f'<div class="row" style="margin-top:14px;">{btn("Sair deste salão", "out", "logout", sm=True)}</div></section>')
    left = f'<div class="col grow" style="gap:16px;"><section class="sec">{sf}</section><section class="sec">{out}</section>{leave}</div>'
    right = f'<div class="col" style="width:340px;flex:none;gap:16px;"><section class="sec">{shared}</section></div>'
    return head + f'<div class="ph-b"><div class="row" style="gap:24px;align-items:flex-start;">{left}{right}</div></div>'


def ngw39():
    doc('V2-NGW-39-Conta.dc.html', 'NGW-39 Conta e segurança · dona com segundo passo', desk10(account_page(), 'start', sidebar=False, nav='agenda', banner=banners10('shared')), 1280, 800, CSS)

    conf = dialog_card('Sair de todos os lugares?', '<p class="b14" style="margin:0;">As sessões no Horélia Negócios e no app da Horélia terminam em todos os aparelhos, na próxima vez que eles conversarem com a Horélia. Esta também.</p>',
                       btn('Sair de todos', 'dng', sm=True) + btn('Cancelar', 'txt', sm=True))
    going = dialog_card('Sair de todos os lugares?', '<p class="b14 locked" style="margin:0;">As sessões terminam em todos os aparelhos.</p>',
                        spin_btn('Saindo') + '<span class="btn txt locked" style="height:48px;">Cancelar</span>', close=False)
    newcodes = dialog_card('Gerar códigos novos?', '<p class="b14" style="margin:0;">Os 9 códigos de hoje deixam de valer. Os novos aparecem uma vez, para guardar.</p>',
                           btn('Gerar códigos novos', 'pri', sm=True) + btn('Cancelar', 'txt', sm=True))
    leave = dialog_card('Sair do Studio Bela Flor?', '<p class="b14" style="margin:0;">Você perde o acesso agora. Para voltar, a dona precisa convidar de novo.</p>',
                        btn('Sair deste salão', 'dng', sm=True) + btn('Ficar', 'txt', sm=True))
    last = card(note('<strong>Você é a única dona.</strong> Não dá para sair do salão. Convide outra dona antes ou peça à Horélia para encerrar.', 'err'))
    pro = card(account_page('pro', mfa=False).split('<section class="sec">')[1].split('</section>')[0], '20px')
    loading = card(f'{sk("40%", 14)}<div style="height:10px;"></div>{sk("100%", 40, 12)}<div style="height:16px;"></div>{sk("40%", 14)}<div style="height:10px;"></div>{sk("60%", 44, 22)}')
    error = card(note('<strong>Não deu para sair de todos os lugares.</strong> Nada mudou. Tente de novo.', 'err') + f'<div class="row" style="margin-top:12px;">{btn("Tentar de novo", "pri", sm=True)}</div>')
    body = (f'<div class="col" style="gap:12px;">{labeled("Confirmar a saída de todos", conf)}{labeled("Saindo (trava)", going)}</div>'
            + f'<div class="col" style="gap:12px;">{labeled("Profissional: segundo passo opcional", pro)}{labeled("Códigos novos", newcodes)}</div>'
            + f'<div class="col" style="gap:12px;">{labeled("Sair deste salão (gerência e profissional)", leave)}{labeled("Última dona", last)}</div>'
            + f'<div class="col" style="gap:12px;">{labeled("Falha", error)}{labeled("Carregando", loading)}</div>')
    doc('V2-NGW-39-Estados.dc.html', 'NGW-39 Conta e segurança · estados', sheet(body, cols='repeat(4,minmax(0,1fr))', style='gap:16px 20px;'), 1280, 800, CSS)

    content = (f'<div class="col" style="padding:12px 16px 0;gap:12px;"><h1 class="pf t22">Conta e segurança</h1>'
               f'<section class="card" style="padding:16px;"><div class="row" style="gap:10px;"><h2 class="hl grow" style="font-size:16px;">Segundo passo</h2>{tag("Desligado", "mute")}</div>'
               f'<p class="b14" style="margin:6px 0 0;">Opcional para a profissional.</p><div class="row" style="margin-top:12px;">{btn("Ligar", "pri", "shield", sm=True)}</div></section>'
               f'<section class="card" style="padding:16px;"><h2 class="hl" style="font-size:16px;">Onde você está conectada</h2><p class="b14" style="margin:6px 0 0;">Termina as sessões no Negócios e no app, em todos os aparelhos.</p>'
               f'<div class="row" style="margin-top:12px;">{btn("Sair de todos os lugares", "dngo", "logout", sm=True)}</div></section>'
               f'<section class="card" style="padding:16px;"><h2 class="hl" style="font-size:16px;">Studio Bela Flor</h2><div class="row" style="margin-top:8px;">{btn("Sair deste salão", "out", "logout", sm=True)}</div></section></div>')
    doc('V2-NGW-39-Conta-celular.dc.html', 'NGW-39 Conta e segurança · profissional, celular', phone10(content, 'agenda', avatar='CA'), 390, 844, CSS)
