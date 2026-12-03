"""NGW-35 and NGW-36 (spec 010): who has access to the salon (invite, confirm, change role,
remove and give back access) and the salon summary (trial, plan and the month numbers)."""
from c010 import *

NOTES = {
    '35': 'Acesso da equipe (só a dona): cada pessoa com a situação "com acesso", "convite enviado" (com a validade), "aguardando a sua confirmação" (aceitou por link) ou "sem acesso". Convidar para a gerência e recepção ou como profissional, por e-mail (padrão) ou por link de uso único; o de profissional sai sempre ligado a um cadastro, existente ou criado no mesmo passo. Por link, a dona confirma vendo o nome e o e-mail de quem aceitou ao lado do cadastro. Tirar o acesso vale na hora e mantém o cadastro e a agenda; devolver religa o mesmo. A última dona não sai nem muda o próprio papel. Limite do plano conta só profissionais; salão suspenso não convida. O bloco "Acesso ao Negócios" entra na ficha da profissional da spec 009.',
    '36': 'Resumo (só a dona): o teste grátis de 30 dias, que começa no dia da aprovação (escolha 5), com os dias que faltam e a data de fim, e que nenhum cartão foi pedido; ou o plano que a Horélia ativou, com o limite de profissionais ativas e quantas estão ativas. Nunca botão de pagamento, preço a pagar nem link de compra. Os números do mês escolhido no fuso do salão: agendados, concluídos, faltas, cancelados pela cliente (e quantos em cima da hora) e pelo salão, a taxa de faltas sobre os atendimentos que terminaram e a de cancelamento em cima da hora. Teste acabado sem plano: tudo segue, com o aviso para a dona.',
}
CSS = CSS10

PEOPLE = [
    ('MA', None, 'Marina Alves', 'Dona · você', 'marina@studiobelaflor.com.br', tag('Com acesso', 'ok', 'check'), ''),
    ('RL', None, 'Renata Lopes', 'Gerência e recepção', 'renata.lopes@email.com', tag('Com acesso', 'ok', 'check'), ''),
    (None, 'carla', 'Carla', 'Profissional · sobrancelhas', 'carla.souza@email.com', tag('Com acesso', 'ok', 'check'), ''),
    (None, 'bianca', 'Bianca', 'Profissional · unhas', 'Aceitou pelo link: bianca.reis@email.com', tag('Aguardando a sua confirmação', 'warn', 'hourglass'), 'confirm'),
    (None, 'juliana', 'Juliana', 'Profissional · cílios', 'juliana.m@email.com', tag('Convite enviado · vale até 10/12', 'pink', 'mail'), 'invited'),
    (None, 'ana', 'Ana Paula', 'Profissional · cabelo', 'Não usa o Negócios. A agenda dela continua normal.', tag('Sem acesso', 'mute'), 'none'),
]


def person_row(ini, ph, name, role, sub, status, kind, compact=False):
    av = initials(ini, 40, 14) if ini else photo(ph, 40)
    if kind == 'confirm':
        act = btn('Confirmar', 'pri', sm=True) + btn('Recusar', 'txt', sm=True)
    elif kind == 'invited':
        act = btn('Mandar de novo', 'txt', sm=True)
    elif kind == 'none':
        act = btn('Dar acesso', 'out', 'key', sm=True)
    else:
        act = ''
    dots = f'<a class="icb" href="#" aria-label="Mais ações de {name}" aria-haspopup="menu">{ico("dots", 24)}</a>' if 'você' not in role else '<span style="width:48px;"></span>'
    if compact:
        return (f'<div class="li" style="min-height:64px;padding:10px 12px 10px 16px;gap:12px;align-items:flex-start;">{av}<div class="col grow">'
                f'<span class="b14 sb">{name}</span><span class="cap mut">{role}</span><div class="tags">{status}</div></div></div>')
    return (f'<div class="li" role="listitem" style="min-height:72px;padding:10px 12px 10px 20px;gap:14px;">{av}<div class="col grow" style="min-width:0;">'
            f'<div class="row" style="gap:8px;flex-wrap:wrap;"><span class="b14 sb">{name}</span>{status}</div>'
            f'<span class="cap mut">{role} · {sub}</span></div><div class="row" style="gap:4px;flex:none;">{act}</div>{dots}</div>')


def team_page(overlay_menu=False):
    head = page_head('Acesso da equipe', btn('Convidar', 'pri', 'user-plus', sm=True), 'Quem entra no Horélia Negócios do Studio Bela Flor e o que cada uma vê')
    rows = ''.join(person_row(*p) for p in PEOPLE)
    aside = (f'<aside class="col" style="width:296px;flex:none;gap:12px;"><section class="card" style="padding:20px;"><h2 class="hl" style="font-size:16px;line-height:22px;">O que cada papel vê</h2>'
             f'<div class="col" style="gap:10px;margin-top:10px;">'
             f'<div><span class="b14 sb">Gerência e recepção</span><p class="cap mut" style="margin:2px 0 0;">A agenda de todas e as fichas das clientes. Não vê o resumo nem a equipe.</p></div>'
             f'<div><span class="b14 sb">Profissional</span><p class="cap mut" style="margin:2px 0 0;">Só a agenda dela e as clientes que atende. Edita o próprio perfil e as folgas.</p></div></div></section>'
             f'<section class="card" style="padding:20px;"><h2 class="hl" style="font-size:16px;line-height:22px;">Profissionais ativas</h2>'
             f'<p class="b14" style="margin:6px 0 0;">4 na agenda. Gerência e recepção que não atende não conta.</p></section></aside>')
    menu = ''
    if overlay_menu:
        menu = (f'<div class="menu" role="menu" aria-label="Ações de Carla" style="right:392px;top:268px;">'
                f'<a class="mi" role="menuitem" href="#">{ico("swap", 20)}Mudar o papel</a>'
                f'<a class="mi" role="menuitem" href="V2-NGW-10-Profissional.dc.html">{ico("user", 20)}Abrir o cadastro</a><div class="sepl"></div>'
                f'<a class="mi dn" role="menuitem" href="#">{ico("user-x", 20)}Tirar acesso</a></div>')
    body = f'<div class="ph-b"><div class="row" style="gap:24px;align-items:flex-start;"><div class="grp grow" role="list">{rows}</div>{aside}</div></div>'
    return head + body, menu


def invite_dialog(locked=False):
    lk = ' locked' if locked else ''
    body = (f'<div class="{lk.strip()}"><span class="lb" style="font-size:14px;font-weight:600;">Como mandar</span><div style="margin-top:8px;">{seg2(["Por e-mail", "Copiar link"], "Por e-mail", "width:100%;")}</div>'
            f'<div style="margin-top:16px;">{field("E-mail", "juliana.m@email.com", icon="mail", state="focus")}</div>'
            f'<span class="lb" style="display:block;margin-top:16px;font-size:14px;font-weight:600;">Papel</span>'
            f'<div class="opt" role="radio" aria-checked="false"><span><span class="b16">Gerência e recepção</span><br><span class="cap mut">Agenda de todas e fichas das clientes</span></span><span class="rd"></span></div>'
            f'<div class="opt" role="radio" aria-checked="true"><span><span class="b16 sb">Profissional</span><br><span class="cap mut">Só a agenda dela</span></span><span class="rd"></span></div>'
            f'<div style="margin-top:12px;">{select("Cadastro de profissional", "Juliana · cílios (sem acesso)", hint="A agenda desse cadastro passa a ser da conta dela. Ou crie um cadastro novo.")}</div></div>')
    foot = (spin_btn('Convidando') + '<span class="btn txt locked" style="height:48px;">Cancelar</span>') if locked else (btn('Mandar convite', 'pri', 'send') + btn('Cancelar', 'txt'))
    return dialog('Convidar para o Studio Bela Flor', body, foot, 520, 'top:52%;')


def access_block(state_):
    title = '<div class="row" style="gap:10px;">' + ico('key', 20, '#6B3B52') + '<h3 class="hl grow" style="font-size:16px;line-height:22px;">Acesso ao Negócios</h3>'
    if state_ == 'none':
        return card(title + tag('Sem acesso', 'mute') + '</div><p class="b14" style="margin:8px 0 0;">A Ana Paula aparece na agenda sem usar o Negócios. O acesso é opção, nunca obrigação.</p>'
                    + f'<div class="row" style="margin-top:12px;">{btn("Dar acesso", "out", "key", sm=True)}</div>')
    if state_ == 'invited':
        return card(title + tag('Convite enviado', 'pink', 'mail') + '</div><p class="b14" style="margin:8px 0 0;">Para juliana.m@email.com. Vale até 10 de dezembro.</p>'
                    + f'<div class="row" style="margin-top:12px;gap:8px;">{btn("Mandar de novo", "out", sm=True)}{btn("Cancelar convite", "txt", sm=True)}</div>')
    if state_ == 'confirm':
        return card(title + tag('Aguardando você', 'warn', 'hourglass') + '</div><p class="b14" style="margin:8px 0 0;">Alguém aceitou pelo link: <strong class="sb">Bianca Reis</strong>, bianca.reis@email.com.</p>'
                    + f'<div class="row" style="margin-top:12px;gap:8px;">{btn("Confirmar", "pri", sm=True)}{btn("Recusar", "txt", sm=True)}</div>')
    return card(title + tag('Com acesso', 'ok', 'check') + '</div><p class="b14" style="margin:8px 0 0;">Ligado à conta carla.souza@email.com desde 2 de dezembro.</p>'
                + f'<div class="row" style="margin-top:12px;">{btn("Tirar acesso", "dngo", "user-x", sm=True)}</div>')


def ngw35():
    page, menu = team_page(overlay_menu=True)
    doc('V2-NGW-35-Equipe.dc.html', 'NGW-35 Acesso da equipe · as quatro situações, com o menu de uma pessoa', desk10(page, 'access', overlay=menu), 1280, 800, CSS)

    page, _ = team_page()
    doc('V2-NGW-35-Convidar.dc.html', 'NGW-35 Convidar · por e-mail, profissional ligada a um cadastro', desk10(page, 'access', overlay=invite_dialog()), 1280, 800, CSS)

    conf = dialog('Confirmar o acesso de Bianca Reis?',
                  f'<p class="b14" style="margin:0;">Quem aceitou o link de convite:</p>'
                  f'<div class="row" style="gap:8px;align-items:stretch;margin-top:10px;">'
                  f'<div class="blk grow" style="padding:12px 14px;"><span class="th8">Quem aceitou</span><span class="b14 sb" style="display:block;margin-top:4px;">Bianca Reis</span><span class="cap mut">bianca.reis@email.com</span></div>'
                  f'<span style="align-self:center;color:#6B3B52;">{ico("chev-r", 20)}</span>'
                  f'<div class="blk grow" style="padding:12px 14px;"><span class="th8">Cadastro que será ligado</span><div class="row" style="gap:8px;margin-top:4px;">{photo("bianca", 28)}<span class="b14 sb">Bianca · unhas</span></div></div></div>'
                  + note('Se não for ela, recuse: o link não vale mais e ninguém ganha acesso.', 'info', style='margin-top:12px;'),
                  btn('Confirmar acesso', 'pri') + btn('Não é ela, recusar', 'txt'), 560)
    page, _ = team_page()
    doc('V2-NGW-35-Confirmar.dc.html', 'NGW-35 Confirmar quem aceitou pelo link', desk10(page, 'access', overlay=conf), 1280, 800, CSS)

    inviting = dialog_card('Convidar', f'<div class="locked">{field("E-mail", "juliana.m@email.com", icon="mail")}</div>', spin_btn('Convidando') + '<span class="btn txt locked" style="height:48px;">Cancelar</span>', close=False)
    nomail = card(note('<strong>Convite criado, mas o e-mail não saiu.</strong> Mande o link você mesma, pelo WhatsApp.', 'warn')
                  + f'<div class="row" style="gap:8px;margin-top:12px;">{btn("Copiar link", "pri", "copy", sm=True)}</div>'
                  + '<p class="cap mut" style="margin:8px 0 0;">Uso único, vale 7 dias. Quem aceitar espera você confirmar.</p>')
    limit = card(note('<strong>O plano Flor permite até 3 profissionais ativas</strong> e o salão já tem 3. Para mais uma, fale com a Horélia sobre o Buquê (até 5).', 'warn')
                 + '<p class="cap mut" style="margin:8px 0 0;">A gerência e recepção não conta.</p>')
    last = card(note('<strong>Você é a única dona.</strong> Para sair ou mudar o seu papel, convide outra pessoa e mude o papel dela para dona antes, ou peça à Horélia para encerrar o salão.', 'err'))
    susp = card(note('<strong>Salão suspenso pela Horélia.</strong> Novos convites ficam fechados até ele voltar. Quem já tem acesso continua entrando.', 'warn'))
    remove = dialog_card('Tirar o acesso de Carla?',
                         '<p class="b14" style="margin:0;">Ela deixa de entrar no salão agora. O cadastro e os horários marcados continuam na agenda, sem login.</p>'
                         f'<div style="margin-top:12px;"><div class="fl"><span class="lb">Motivo (opcional)</span><div class="area" style="min-height:56px;padding:10px 14px;font-size:14px;line-height:20px;">Saiu do salão.</div></div></div>',
                         btn('Tirar acesso', 'dng', sm=True) + btn('Manter', 'txt', sm=True))
    role = dialog_card('Mudar o papel de Renata Lopes',
                       '<div class="opt" role="radio" aria-checked="false"><span>Gerência e recepção</span><span class="rd"></span></div>'
                       '<div class="opt" role="radio" aria-checked="true"><span>Dona</span><span class="rd"></span></div>'
                       + note('Como dona, ela passa a ver o resumo e a equipe e precisa do segundo passo.', 'info', 'shield', style='margin-top:10px;'),
                       btn('Mudar papel', 'pri', sm=True) + btn('Cancelar', 'txt', sm=True))
    already = card(f'<div class="hint">{err_line("renata.lopes@email.com já é da equipe. Para mudar o papel, use o menu dela.")}</div>')
    removed = card(toast('Acesso de Carla retirado.', 'Desfazer') + '<p class="cap mut" style="margin:10px 0 0;">Ela aparece como "Sem acesso", com a mesma agenda. "Dar acesso" religa o mesmo cadastro.</p>')
    loading = card(f'<div style="margin:-16px;">{sk_rows(1, pad="12px 16px")}</div>')
    error = card(note('<strong>Não deu para carregar a equipe.</strong> Tente de novo em instantes.', 'err') + f'<div class="row" style="margin-top:12px;">{btn("Tentar de novo", "pri", sm=True)}</div>')
    body = (f'<div class="col" style="gap:10px;">{labeled("Convidando (trava)", inviting)}{labeled("E-mail não enviado", nomail)}</div>'
            + f'<div class="col" style="gap:12px;">{labeled("Tirar acesso, com motivo", remove)}{labeled("Acesso retirado", removed)}</div>'
            + f'<div class="col" style="gap:12px;">{labeled("Mudar o papel", role)}{labeled("Já é da equipe", already)}{labeled("Erro", error)}</div>'
            + f'<div class="col" style="gap:12px;">{labeled("Limite do plano", limit)}{labeled("Última dona", last)}{labeled("Salão suspenso", susp)}{labeled("Carregando", loading)}</div>')
    doc('V2-NGW-35-Estados.dc.html', 'NGW-35 Acesso da equipe · estados e recusas', sheet(body, cols='repeat(4,minmax(0,1fr))', style='gap:12px 20px;padding-top:16px;'), 1280, 800, CSS)

    body = (labeled('Sem acesso', access_block('none')) + labeled('Convite enviado', access_block('invited'))
            + labeled('Aguardando a sua confirmação', access_block('confirm')) + labeled('Com acesso', access_block('on')))
    doc('V2-NGW-35-Bloco-profissional.dc.html', 'NGW-35 Bloco "Acesso ao Negócios" na ficha da profissional (spec 009)',
        sheet(body, cols='repeat(2,minmax(0,420px))', style='gap:20px 32px;justify-content:center;padding-top:96px;'), 1280, 800, CSS)

    rows = ''.join(person_row(*p, compact=True) for p in PEOPLE[1:])
    content = (f'<div class="col" style="padding:12px 16px 0;gap:12px;"><div class="row"><h1 class="pf t22 grow">Acesso da equipe</h1></div><div class="grp">{rows}</div></div>')
    doc('V2-NGW-35-Equipe-celular.dc.html', 'NGW-35 Acesso da equipe · celular',
        phone10(content, 'salon', bottom=f'<div class="pbar">{btn("Convidar", "pri", "user-plus", style="width:100%;")}</div>'), 390, 844, CSS)


# ----------------------------------------------------------------------- NGW-36
def stat(n, label, sub=''):
    s = f'<span class="cap mut">{sub}</span>' if sub else ''
    return f'<div class="stat"><b>{n}</b><span class="b14">{label}</span>{s}</div>'


def month_numbers(empty=False):
    if empty:
        row1 = stat('3', 'agendados') + stat('0', 'concluídos')
        rates = (f'<div class="stat"><span class="b14">Taxa de faltas</span><span class="b14 sb" style="margin-top:6px;">Ainda sem atendimentos neste mês</span></div>')
        return f'<div class="row" style="gap:12px;">{row1}</div><div class="row" style="gap:12px;margin-top:12px;">{rates}</div>'
    row1 = stat('40', 'agendados') + stat('22', 'concluídos') + stat('2', 'faltas')
    row2 = stat('5', 'cancelados pela cliente', '2 em cima da hora') + stat('1', 'cancelado pelo salão') + ''
    rates = (stat('8%', 'taxa de faltas', '2 faltas em 24 atendimentos que terminaram') + stat('5%', 'cancelados em cima da hora', '2 de 40 agendados'))
    return (f'<div class="row" style="gap:12px;">{row1}</div><div class="row" style="gap:12px;margin-top:12px;">{row2}</div>'
            f'<div class="row" style="gap:12px;margin-top:12px;">{rates}</div>')


def month_picker(m='Dezembro de 2026'):
    return (f'<div class="row" style="gap:8px;"><a class="rnd" href="#" aria-label="Mês anterior">{ico("chev-l", 20)}</a>'
            f'<span class="b16 sb" style="min-width:170px;text-align:center;">{m}</span><a class="rnd" href="#" aria-label="Próximo mês">{ico("chev-r", 20)}</a></div>')


def trial_card(kind='trial'):
    if kind == 'trial':
        head, big, sub = 'Teste grátis', 'faltam 20 dias', 'Até 31 de dezembro. Nenhum cartão foi pedido.'
    elif kind == 'ending':
        head, big, sub = 'Teste grátis', 'faltam 5 dias', 'Até 31 de dezembro. A Horélia vai combinar o plano com você.'
    elif kind == 'ended':
        head, big, sub = 'Teste grátis', 'acabou', 'A Horélia vai falar com você para ativar o plano. Tudo segue funcionando.'
    else:
        head, big, sub = 'Plano', 'Flor', 'Ativado pela Horélia em 2 de janeiro.'
    return (f'<section class="card" style="padding:20px 24px;"><span class="th8">{head}</span><div class="big" style="font-size:32px;line-height:40px;margin-top:4px;">{big}</div>'
            f'<p class="b14" style="margin:4px 0 0;">{sub}</p></section>')


def staff_card(kind='trial'):
    if kind == 'plan':
        return (f'<section class="card" style="padding:20px 24px;"><span class="th8">Profissionais ativas</span><div class="big" style="font-size:32px;line-height:40px;margin-top:4px;">3 de 3</div>'
                f'<p class="b14" style="margin:4px 0 0;">O plano Flor permite até 3 profissionais ativas.</p></section>')
    if kind == 'over':
        return (f'<section class="card" style="padding:20px 24px;"><span class="th8">Profissionais ativas</span><div class="big" style="font-size:32px;line-height:40px;margin-top:4px;">4 de 3</div>'
                f'{note("O salão está acima do limite do plano Flor. Ninguém foi desativado; novas ativações ficam fechadas.", "warn", style="margin-top:8px;")}</section>')
    return (f'<section class="card" style="padding:20px 24px;"><span class="th8">Profissionais ativas</span><div class="big" style="font-size:32px;line-height:40px;margin-top:4px;">4</div>'
            f'<p class="b14" style="margin:4px 0 0;">Na agenda do salão.</p></section>')


def summary_page():
    head = page_head('Resumo', month_picker(), 'Studio Bela Flor · no horário de Brasília')
    left = f'<div class="col" style="width:300px;flex:none;gap:12px;">{trial_card()}{staff_card()}</div>'
    right = (f'<section class="col grow"><h2 class="hl" style="font-size:16px;line-height:22px;margin-bottom:12px;">Comparecimento em dezembro</h2>{month_numbers()}</section>')
    return head + f'<div class="ph-b"><div class="row" style="gap:24px;align-items:flex-start;">{left}{right}</div></div>'


def ngw36():
    doc('V2-NGW-36-Resumo.dc.html', 'NGW-36 Resumo · teste grátis e números do mês', desk10(summary_page(), 'summary'), 1280, 800, CSS)

    switching = card(f'{month_picker("Novembro de 2026")}<div class="row" style="gap:12px;margin-top:14px;">{sk("33%", 84, 16)}{sk("33%", 84, 16)}{sk("33%", 84, 16)}</div>'
                     '<p class="cap mut" style="margin:10px 0 0;">Trocar o mês recarrega os números.</p>')
    empty = card(month_numbers(empty=True), '16px')
    only = card(f'<div class="row" style="gap:10px;">{ico("lock", 24, "#6B3B52")}<span class="pf t18">O resumo é só da dona</span></div>'
                f'<p class="b14" style="margin:8px 0 0;">Aberto por link, leva de volta para a agenda.</p><div class="row" style="margin-top:12px;">{btn("Ir para a agenda", "pri", sm=True)}</div>')
    error = card(note('<strong>Não deu para carregar o resumo.</strong> Tente de novo em instantes.', 'err') + f'<div class="row" style="margin-top:12px;">{btn("Tentar de novo", "pri", sm=True)}</div>')
    body = (f'<div class="col" style="gap:12px;">{labeled("Teste acabando (7 dias ou menos)", trial_card("ending"))}{labeled("Teste acabado sem plano", trial_card("ended"))}{labeled("Erro", error)}</div>'
            + f'<div class="col" style="gap:12px;">{labeled("Plano ativado pela Horélia", trial_card("plan"))}{labeled("No limite do plano", staff_card("plan"))}</div>'
            + f'<div class="col" style="gap:12px;">{labeled("Acima do limite (plano diminuído)", staff_card("over"))}{labeled("Gerência e profissional", only)}</div>'
            + f'<div class="col" style="gap:12px;">{labeled("Trocando o mês", switching)}{labeled("Mês sem atendimento terminado", empty)}</div>')
    doc('V2-NGW-36-Estados.dc.html', 'NGW-36 Resumo · estados', sheet(body, cols='repeat(4,minmax(0,1fr))', style='gap:16px 20px;'), 1280, 800, CSS)

    content = (f'<div class="col" style="padding:12px 16px 0;gap:12px;"><h1 class="pf t22">Resumo</h1>{trial_card()}'
               f'<div class="row" style="justify-content:center;">{month_picker()}</div>'
               f'<div class="row" style="gap:10px;">{stat("40", "agendados")}{stat("22", "concluídos")}</div>'
               f'<div class="row" style="gap:10px;">{stat("2", "faltas")}{stat("8%", "taxa de faltas")}</div></div>')
    doc('V2-NGW-36-Resumo-celular.dc.html', 'NGW-36 Resumo · celular', phone10(content, 'salon'), 390, 844, CSS)
