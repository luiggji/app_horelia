"""NGW-30 to NGW-32 (spec 010): the invitation and the entry (with the human check and the
salon computer), the second step (create and ask) and the establishment terms."""
from c010 import *

NOTES = {
    '30': 'Convite e entrada. O convite (por e-mail ou por link) mostra o salão, quem convidou, o papel em palavras simples e a validade no fuso do salão; o de dona vem da Horélia (escolha 1). Sem sessão, leva à entrada com o e-mail já escrito e volta ao convite sem telas de entrada na pilha (regra 16). Vencido, cancelado, já usado, de outro e-mail (mostrado com parte escondida), de salão encerrado e não encontrado: só o nome do salão, nunca outro dado. Por link, quem aceita fica aguardando a dona confirmar. A entrada ganha a verificação de que é uma pessoa (quase sempre invisível), "Este é o computador do salão" (escolha 4) e o aviso de que o beta é por convite. A escolha do salão ganha rascunho, suspenso, o convite de dona e o "segundo passo" ao lado do salão que pede.',
    '31': 'Segundo passo (escolha 3): dona e gerência criam antes de abrir o salão; a profissional pode ligar se quiser. Criar: o porquê em uma frase, o QR e a chave para digitar no app autenticador, o código de 6 números para confirmar e os 10 códigos de recuperação mostrados uma vez, com Copiar e Baixar. Pedir: em cada navegador novo e a cada 30 dias. Cinco erros seguidos travam por 15 minutos, com a hora em que volta. Código de recuperação usado deixa de valer e a tela sugere criar de novo; sem nenhum, a Horélia confere a identidade fora do app e zera.',
    '32': 'Termos do estabelecimento: a dona aceita os termos e a política de privacidade da versão em vigor antes de usar o salão; o aceite guarda a versão, a data e quem aceitou. Versão nova: pede de novo, com o resumo do que mudou. A equipe aceita os termos da conta (os mesmos do app da cliente), uma vez por versão. Os textos ficam nas páginas da Horélia, abertas daqui.',
}
CSS = CSS10

INV_SALON = (f'<div class="row" style="gap:14px;">{logo(56, 20)}<div class="col grow"><span class="pf t22">Studio Bela Flor</span>'
             f'<span class="b14 mut">Centro, Santo Antônio da Platina</span></div></div>')


def invite_card(kind='owner', locked=False):
    lk = ' locked' if locked else ''
    if kind == 'owner':
        who = 'A <strong class="sb">Horélia</strong> convidou você para ser a <strong class="sb">dona</strong> do Studio Bela Flor.'
        role = [('store', 'Você cuida do cadastro do salão e envia para a Horélia analisar.'),
                ('users', 'Você convida a equipe e decide o que cada pessoa vê.'),
                ('shield', 'Você vê os dados de todas as clientes do salão.')]
    else:
        who = '<strong class="sb">Marina Alves</strong> convidou você para a equipe do Studio Bela Flor como <strong class="sb">profissional</strong>.'
        role = [('cal', 'Você vê a sua agenda e os horários marcados com você.'),
                ('user', 'Você edita o seu perfil e lança as suas folgas.')]
    bl = ''.join(f'<li class="row" style="gap:10px;align-items:flex-start;">{ico(i, 20, "#6B3B52")}<span class="b14">{t}</span></li>' for i, t in role)
    acts = (f'{spin_btn("Aceitando", style="width:100%;")}<span class="btn txt locked" style="width:100%;height:48px;">Agora não</span>' if locked
            else f'{btn("Aceitar convite", "pri", style="width:100%;")}{btn("Agora não", "txt", style="width:100%;height:48px;")}')
    return (f'<section class="card" style="padding:28px;"><div class="{lk.strip()}">{INV_SALON}'
            f'<p class="b16" style="margin:20px 0 0;">{who}</p>'
            f'<ul style="list-style:none;margin:14px 0 0;padding:0;display:flex;flex-direction:column;gap:10px;">{bl}</ul>'
            f'<div class="row" style="gap:8px;margin-top:16px;flex-wrap:wrap;">{tag("Vale até 10 de dezembro", "pink", "clock")}{tag("Só para " + ("marina@studiobelaflor.com.br" if kind == "owner" else "carla.souza@email.com"), "mute", "mail")}</div></div>'
            f'<div class="col" style="margin-top:20px;gap:4px;">{acts}</div></section>')


def entry_form(prefilled=True, check='auto', shared=True, from_invite=True, err='', compact=False):
    email = 'marina@studiobelaflor.com.br' if prefilled else '<span class="mut">seu e-mail</span>'
    inv = (note('Entre com o e-mail do convite para o <strong>Studio Bela Flor</strong>. Depois do código, você volta para o convite.', 'info', 'mail', style='margin-top:20px;')
           if from_invite else '')
    bad = 'bad' if err else ''
    errh = f'<div class="hint">{err_line(err)}</div>' if err else ''
    if check == 'challenge':
        action = human_check('challenge') + '<p class="cap mut" style="margin:8px 0 0;">Depois da verificação, o código sai sozinho.</p>'
    elif check == 'fail':
        action = (note('<strong>Não conseguimos confirmar agora.</strong> Tente de novo em instantes.', 'err')
                  + f'<div class="col" style="margin-top:12px;">{btn("Tentar de novo", "pri", "refresh", style="width:100%;")}</div>')
    elif check == 'sending':
        action = human_check('ok') + f'<div class="col" style="margin-top:12px;">{spin_btn("Enviando o código", style="width:100%;")}</div>'
    else:
        action = human_check('auto') + f'<div class="col" style="margin-top:12px;"><span class="btn pri locked" style="width:100%;">Receber código</span></div>'
    sh = (f'<div class="row" role="checkbox" aria-checked="{"true" if shared else "false"}" style="gap:12px;min-height:48px;margin-top:16px;">{checkbox(shared)}'
          f'<span class="col"><span class="b14 sb">Este é o computador do salão</span><span class="cap mut">A sessão termina ao fechar a aba ou em 8 horas, e nada fica guardado.</span></span></div>')
    brand = '' if compact else f'<div class="row" style="gap:10px;margin-bottom:32px;"><img class="wm" src="{src("wordmark")}" alt="Horélia"><span class="prod">Negócios</span></div>'
    beta = '' if compact else ('<p class="b14 mut" style="margin:20px 0 0;">O Horélia Negócios é só para convidados no beta. Quer o seu salão aqui? '
                               '<a class="sb" href="#" style="color:#B63B64;">Fale com a Horélia</a>.</p>')
    return (f'<div class="col" style="width:400px;">{brand}'
            f'<h1 class="pf {"t22" if compact else "t28"}">Entrar</h1><p class="b16" style="margin:8px 0 0;">Enviamos um código de 6 números para o seu e-mail, sem senha.</p>{inv}'
            f'<div class="fl" style="margin-top:20px;"><label>E-mail</label><div class="inp {bad}">{ico("mail", 20)}<span class="grow">{email}</span></div>{errh}</div>'
            f'{sh}<div style="margin-top:16px;">{action}</div>{beta}</div>')


def entry_page(**kw):
    return (f'<main class="scr desk" style="flex-direction:row;"><div style="width:520px;flex:none;position:relative;overflow:hidden;">'
            f'<img src="{src("esp2")}" alt="" style="position:absolute;inset:0;width:100%;height:100%;object-fit:cover;">'
            f'<div aria-hidden="true" style="position:absolute;inset:0;background:linear-gradient(180deg,rgba(69,36,58,0) 40%,rgba(69,36,58,.62) 100%);"></div>'
            f'<div style="position:absolute;left:44px;right:44px;bottom:44px;color:#FFFFFF;"><p class="pf" style="color:#FFFFFF;font-size:28px;line-height:34px;margin:0;">Sua agenda, ao vivo<br>e no seu tempo.</p></div></div>'
            f'<div class="col grow" style="align-items:center;justify-content:center;position:relative;">{entry_form(**kw)}'
            f'<div class="row" style="position:absolute;bottom:20px;gap:24px;"><a class="b14 sb" href="#" style="height:48px;display:flex;align-items:center;">Privacidade</a>'
            f'<a class="b14 sb" href="#" style="height:48px;display:flex;align-items:center;">Termos de uso</a></div></div></main>')


def mini(title, text, icon, button='', extra=''):
    b = f'<div class="row" style="margin-top:14px;gap:8px;flex-wrap:wrap;">{button}</div>' if button else ''
    return card(f'<div class="row" style="gap:12px;">{ico(icon, 26, "#6B3B52")}<span class="pf t18">{title}</span></div>'
                f'<p class="b14" style="margin:8px 0 0;">{text}</p>{extra}{b}')


def salon_li(ini, color, name, sub, tags_='', right=None, dim=False):
    r = right if right is not None else ico('chev-r', 20, '#6B3B52')
    nc = '#7A5A67' if dim else '#45243A'
    return (f'<div class="li" style="min-height:68px;">{logo(44, 16, ini, color)}<span class="col grow"><span class="row" style="gap:8px;flex-wrap:wrap;">'
            f'<span class="lbl" style="color:{nc};">{name}</span>{tags_}</span><span class="b14 mut">{sub}</span></span>{r}</div>')


# ----------------------------------------------------------------------- NGW-30
def ngw30():
    content = (f'<p class="ovl" style="margin:0 0 10px;">Convite</p>{invite_card("owner")}'
               f'<p class="cap mut" style="margin:14px 0 0;text-align:center;">Você entrou como marina@studiobelaflor.com.br. Não é você? <a class="sb" href="#" style="color:#B63B64;">Sair e entrar com outro e-mail</a></p>')
    doc('V2-NGW-30-Convite.dc.html', 'NGW-30 Convite de dona · aberto pelo e-mail, já com sessão', gate(content, top=40), 1280, 800, CSS)

    doc('V2-NGW-30-Entrar.dc.html', 'NGW-30 Entrar · vindo do convite, com a verificação e o computador do salão', entry_page(), 1280, 800, CSS)

    accepting = card(f'<div class="locked"><div class="row" style="gap:10px;">{logo(40, 14)}<span class="lbl">Studio Bela Flor</span></div>'
                     f'<p class="b14" style="margin:10px 0 0;">Marina Alves convidou você como <strong class="sb">profissional</strong>.</p></div>'
                     f'<div class="col" style="margin-top:14px;gap:4px;">{spin_btn("Aceitando", style="width:100%;")}<span class="btn txt locked" style="width:100%;height:48px;">Agora não</span></div>'
                     '<p class="cap mut" style="margin:6px 0 0;">Voltar e o toque duplo ficam desligados até a resposta.</p>')
    expired = mini('Este convite não vale mais', 'O convite do <strong class="sb">Studio Bela Flor</strong> venceu em 26 de novembro. Peça um novo a Marina Alves.', 'clock', btn('Escolher o salão', 'out', sm=True))
    cancelled = mini('Este convite foi cancelado', 'Quem convidou cancelou este convite. Se foi engano, peça um novo.', 'ban', btn('Escolher o salão', 'out', sm=True))
    used = mini('Este convite já foi usado', 'Você já faz parte do Studio Bela Flor.', 'check-c', btn('Ir para o salão', 'pri', sm=True))
    other = mini('Este convite é para outro e-mail', 'Ele foi enviado para <strong class="sb">ma•••@studiobelaflor.com.br</strong>. Você entrou como renata.lopes@email.com.', 'mail',
                 btn('Trocar de e-mail', 'pri', 'logout', sm=True))
    closed = mini('Este salão foi encerrado', 'O Studio Bela Flor não usa mais o Horélia Negócios. O convite não vale mais.', 'lock', btn('Escolher o salão', 'out', sm=True))
    waiting = mini('Aguardando Marina Alves confirmar', 'Você aceitou pelo link. Quando ela confirmar, o Studio Bela Flor aparece na sua escolha de salão. Avisamos por e-mail.', 'hourglass',
                   btn('Escolher o salão', 'out', sm=True))
    notfound = mini('Não encontramos este convite', 'O link pode estar incompleto. Abra de novo pelo e-mail ou peça outro.', 'search', btn('Escolher o salão', 'out', sm=True))
    loading = card(f'<div class="row" style="gap:12px;">{sk("40px", 40, 20, "flex:none;")}<div class="col grow" style="gap:8px;">{sk("70%", 14)}{sk("40%", 10)}</div></div>'
                   f'<div style="margin-top:14px;">{sk("100%", 44, 22)}</div>')
    offline = mini('Você está sem conexão', 'O convite continua valendo. Abra de novo quando a internet voltar.', 'wifi-off', btn('Tentar de novo', 'pri', sm=True))
    body = (labeled('Aceitando (trava, regra 13)', accepting) + labeled('Vencido (só o nome do salão)', expired) + labeled('Cancelado', cancelled)
            + labeled('Já usado, e ela já é da equipe', used) + labeled('De outro e-mail (parte escondida)', other) + labeled('Salão encerrado', closed)
            + labeled('Por link: aguardando a dona confirmar', waiting) + labeled('Não encontrado', notfound)
            + f'<div class="col" style="gap:12px;">{labeled("Carregando", loading)}{labeled("Sem internet", offline)}</div>')
    doc('V2-NGW-30-Estados.dc.html', 'NGW-30 Convite · estados', sheet(body, cols='repeat(5,minmax(0,1fr))', style='gap:16px 16px;'), 1280, 800, CSS)

    # entry states and the salon choice
    chal = card(entry_form(check='challenge', from_invite=False, compact=True).replace('width:400px;', 'width:100%;'), '20px')
    fail = card(entry_form(check='fail', from_invite=False, shared=False, compact=True).replace('width:400px;', 'width:100%;'), '20px')
    choice = ('<div class="grp">'
              + salon_li('BF', ACC, 'Studio Bela Flor', 'Dona · ainda não está no ar', tag('Rascunho', 'pink') + tag('Pede o segundo passo', 'mute', 'shield'))
              + salon_li('ED', '#3F6A86', 'Espaço Dália', 'Profissional · Vila Claro')
              + salon_li('AÍ', '#8C5A3C', 'Ateliê Íris', 'Gerência e recepção · Vila Claro', tag('Suspenso', 'warn'))
              + salon_li('SP', '#C9A7A3', 'Salão Primavera', 'Só consulta: dá para ver o histórico', tag('Encerrado', 'mute'), dim=True) + '</div>'
              + '<h2 class="hl" style="margin-top:16px;font-size:16px;line-height:22px;">Convite para você</h2><div class="grp" style="margin-top:8px;">'
              + salon_li('CL', '#7A5C8E', 'Clínica Lírio', 'A Horélia convidou você para ser a dona. Vale até 10/12.', right=btn('Abrir', 'pri', sm=True)) + '</div>')
    beta = mini('O Horélia Negócios é só para convidados', 'No beta, os salões entram a convite da Horélia. Este e-mail ainda não tem convite nem salão.', 'inbox',
                btn('Falar com a Horélia', 'pri', 'chat', sm=True) + btn('Entrar com outro e-mail', 'txt', sm=True))
    body = (f'<div class="col" style="gap:16px;">{labeled("Verificação pede um desafio (teclado e leitor de tela)", chal)}{labeled("Sem convite nem salão", beta)}</div>'
            f'<div class="col" style="gap:16px;">{labeled("Verificação fora do ar: não pede o código", fail)}</div>'
            + labeled('Escolher o salão: rascunho, suspenso, encerrado, segundo passo e convite de dona', choice))
    doc('V2-NGW-30-Entrada-estados.dc.html', 'NGW-30 Entrada e escolha do salão · ajustes da NGW-01 e da NGW-02',
        sheet(body, cols='minmax(0,1fr) minmax(0,1fr) minmax(0,1.4fr)', style='gap:16px 20px;'), 1280, 800, CSS)

    content = (f'<div class="col" style="padding:8px 20px 0;gap:14px;"><p class="ovl" style="margin:0;">Convite</p>{INV_SALON}'
               f'<p class="b16" style="margin:0;">A <strong class="sb">Horélia</strong> convidou você para ser a <strong class="sb">dona</strong> do Studio Bela Flor.</p>'
               f'<ul style="list-style:none;margin:0;padding:0;display:flex;flex-direction:column;gap:10px;">'
               f'<li class="row" style="gap:10px;align-items:flex-start;">{ico("store", 20, "#6B3B52")}<span class="b14">Você cuida do cadastro e envia para a Horélia analisar.</span></li>'
               f'<li class="row" style="gap:10px;align-items:flex-start;">{ico("users", 20, "#6B3B52")}<span class="b14">Você convida a equipe e decide o que cada pessoa vê.</span></li>'
               f'<li class="row" style="gap:10px;align-items:flex-start;">{ico("shield", 20, "#6B3B52")}<span class="b14">Você vê os dados de todas as clientes do salão.</span></li></ul>'
               f'<div class="row" style="gap:8px;flex-wrap:wrap;">{tag("Vale até 10 de dezembro", "pink", "clock")}</div></div>')
    bottom = f'<div class="pbar">{btn("Aceitar convite", "pri", style="width:100%;")}{btn("Agora não", "txt", style="width:100%;height:48px;")}</div>'
    doc('V2-NGW-30-Convite-celular.dc.html', 'NGW-30 Convite de dona · celular', phone_gate(content, back=False, bottom=bottom), 390, 844, CSS)


# ----------------------------------------------------------------------- NGW-31
WHY = 'Você vê os dados de todas as suas clientes. Um segundo passo na entrada protege esses dados.'


def enroll_page():
    left = (f'<ol style="list-style:none;margin:0;padding:0;display:flex;flex-direction:column;gap:20px;">'
            f'<li class="row" style="gap:14px;align-items:flex-start;"><span class="stp on" aria-hidden="true">1</span><div class="col"><span class="b16 sb">Abra um app autenticador no celular</span>'
            f'<span class="b14 mut">Qualquer um serve: o do Google, o da Microsoft ou o que você já usa.</span></div></li>'
            f'<li class="row" style="gap:14px;align-items:flex-start;"><span class="stp on" aria-hidden="true">2</span><div class="col"><span class="b16 sb">Leia o código QR com o app</span>'
            f'<span class="b14 mut">Sem câmera? Digite a chave no app.</span>'
            f'<div class="row" style="gap:8px;margin-top:8px;"><span class="inp" style="height:44px;font-family:ui-monospace,Menlo,monospace;font-size:14px;letter-spacing:.5px;">JBSW Y3DP EHPK 3PXP</span>'
            f'{btn("Copiar", "out", "copy", sm=True)}</div></div></li>'
            f'<li class="row" style="gap:14px;align-items:flex-start;"><span class="stp on" aria-hidden="true">3</span><div class="col"><span class="b16 sb">Digite o código de 6 números que aparece no app</span>'
            f'<span class="b14 mut">Ele muda a cada 30 segundos.</span><div style="margin-top:10px;">{code6("4827")}</div></div></li></ol>')
    body = (f'<p class="ovl" style="margin:0;">Segundo passo · 1 de 2</p><h1 class="pf t28" style="margin-top:6px;">Proteja a entrada no salão</h1>'
            f'<p class="b16" style="margin:8px 0 0;">{WHY}</p>'
            f'<section class="card" style="padding:24px;margin-top:20px;"><div class="row" style="gap:28px;align-items:flex-start;">{qr(176)}<div class="grow">{left}</div></div></section>'
            f'<div class="row" style="gap:12px;margin-top:20px;">{btn("Confirmar", "pri")}<span class="grow"></span><span class="cap mut">Sem o segundo passo, o salão não abre para dona e gerência.</span></div>')
    return gate(body, width=760, top=32)


def ngw31():
    doc('V2-NGW-31-Criar.dc.html', 'NGW-31 Segundo passo · criar (dona e gerência, antes de abrir o salão)', enroll_page(), 1280, 800, CSS)

    body = (f'<p class="ovl" style="margin:0;">Segundo passo · 2 de 2</p><h1 class="pf t28" style="margin-top:6px;">Guarde os códigos de recuperação</h1>'
            f'<p class="b16" style="margin:8px 0 0;">Se perder o celular, cada código abre a entrada uma vez. Eles aparecem só agora.</p>'
            f'<section class="card" style="padding:24px;margin-top:20px;">{rcodes()}'
            f'<div class="row" style="gap:8px;margin-top:16px;">{btn("Copiar", "out", "copy", sm=True)}{btn("Baixar", "out", "download", sm=True)}</div>'
            f'{note("Guarde num lugar só seu, fora deste computador. A Horélia não consegue ver estes códigos depois.", "warn", style="margin-top:16px;")}'
            f'<div class="row" role="checkbox" aria-checked="true" style="gap:12px;min-height:48px;margin-top:12px;">{checkbox(True)}<span class="b14 sb">Guardei os códigos</span></div></section>'
            f'<div class="row" style="margin-top:20px;">{btn("Abrir o salão", "pri")}</div>')
    doc('V2-NGW-31-Codigos.dc.html', 'NGW-31 Segundo passo · os 10 códigos de recuperação', gate(body, width=640, top=32), 1280, 800, CSS)

    ask = (f'<div style="width:56px;height:56px;border-radius:50%;background:#FAD8E2;display:flex;align-items:center;justify-content:center;">{ico("shield", 26, "#6B3B52")}</div>'
           f'<h1 class="pf t28" style="margin-top:18px;">Segundo passo</h1><p class="b16" style="margin:8px 0 0;">Digite o código de 6 números do app autenticador para abrir o <strong class="sb">Studio Bela Flor</strong>.</p>'
           f'<div style="margin-top:20px;">{code6("31")}</div>'
           f'<p class="cap mut" style="margin:12px 0 0;">Pedimos de novo em cada navegador novo e a cada 30 dias.</p>'
           f'<a class="lk" href="#" style="margin:12px 0 0 -10px;align-self:flex-start;">{ico("key", 18)}Usar um código de recuperação</a>'
           f'<a class="lk" href="#" style="margin:0 0 0 -10px;align-self:flex-start;">{ico("chat", 18)}Perdi o celular e os códigos</a>')
    doc('V2-NGW-31-Pedir.dc.html', 'NGW-31 Segundo passo · pedir na entrada', gate(ask, width=420, top=72), 1280, 800, CSS)

    confirming = card(f'<p class="b14 sb" style="margin:0;">Digite o código do app</p><div class="locked" style="margin-top:10px;">{code6("482731", active=False)}</div>'
                      f'<div class="col" style="margin-top:14px;">{spin_btn("Conferindo", style="width:100%;")}</div>')
    wrong = card(f'<p class="b14 sb" style="margin:0;">Digite o código do app</p><div style="margin-top:10px;">{code6("", bad=True)}</div>'
                 f'<div class="hint" style="margin-top:8px;">{err_line("Código errado. Confira o app e digite de novo. Restam 3 tentativas.")}</div>'
                 '<p class="cap mut" style="margin:8px 0 0;">Só o código é apagado; o resto continua.</p>')
    locked = mini('Muitas tentativas', 'Por segurança, novas tentativas voltam às <strong class="sb">10:47</strong>. Enquanto isso, dá para usar um código de recuperação.', 'lock',
                  btn('Usar um código de recuperação', 'out', 'key', sm=True))
    recovery = card(f'<p class="b14 sb" style="margin:0;">Código de recuperação</p><div style="margin-top:10px;">{field("Um dos 10 códigos", "7KQ2-M9XD", state="focus")}</div>'
                    f'<div class="col" style="margin-top:12px;">{btn("Entrar", "pri", style="width:100%;")}</div>')
    used = mini('Você entrou com um código de recuperação', 'Esse código não vale mais. Restam 9. Se trocou de celular, crie o segundo passo de novo.', 'key',
                btn('Criar de novo', 'pri', sm=True) + btn('Agora não', 'txt', sm=True))
    help_ = mini('Sem o celular e sem códigos', 'Fale com a Horélia. Conferimos que é você pelo WhatsApp e pelo e-mail do salão e zeramos o segundo passo. Você recebe um e-mail quando acontecer.', 'chat',
                 btn('Falar com a Horélia', 'pri', 'chat', sm=True))
    offline = mini('Você está sem conexão', 'O código não foi conferido. Tente de novo quando a internet voltar.', 'wifi-off', btn('Tentar de novo', 'pri', sm=True))
    enrolled = card(toast('Segundo passo criado.') + '<p class="cap mut" style="margin:10px 0 0;">O histórico do salão registra que você criou. Os códigos não aparecem mais.</p>')
    pro = mini('Proteja a sua conta', 'Para a profissional o segundo passo é opcional. Você liga quando quiser, em Conta e segurança.', 'shield', btn('Ligar agora', 'out', sm=True) + btn('Agora não', 'txt', sm=True))
    body = (labeled('Conferindo (trava)', confirming) + labeled('Código errado (limpa só o código)', wrong) + labeled('Travado por 15 minutos', locked)
            + labeled('Usar um código de recuperação', recovery) + labeled('Recuperação usada', used) + labeled('Perdi tudo: a Horélia zera', help_)
            + labeled('Sem internet', offline) + labeled('Criado', enrolled) + labeled('Profissional: opcional', pro))
    doc('V2-NGW-31-Estados.dc.html', 'NGW-31 Segundo passo · estados', sheet(body, cols='1fr 1fr 1fr', style='row-gap:12px;'), 1280, 800, CSS)

    content = (f'<div class="col" style="padding:8px 24px 0;"><div style="width:56px;height:56px;border-radius:50%;background:#FAD8E2;display:flex;align-items:center;justify-content:center;">{ico("shield", 26, "#6B3B52")}</div>'
               f'<h1 class="pf t28" style="margin-top:18px;">Segundo passo</h1><p class="b16" style="margin:8px 0 0;">Digite o código de 6 números do app autenticador.</p>'
               f'<div style="margin-top:20px;transform:scale(.94);transform-origin:left;">{code6("31")}</div>'
               f'<a class="lk" href="#" style="margin:16px 0 0 -10px;align-self:flex-start;">{ico("key", 18)}Usar um código de recuperação</a>'
               f'<a class="lk" href="#" style="margin:0 0 0 -10px;align-self:flex-start;">{ico("chat", 18)}Perdi o celular e os códigos</a></div>')
    doc('V2-NGW-31-Pedir-celular.dc.html', 'NGW-31 Segundo passo · pedir, celular', phone_gate(content), 390, 844, CSS)


# ----------------------------------------------------------------------- NGW-32
def terms_body(kind='first', locked=False, phone_=False):
    if kind == 'new':
        intro = ('<h1 class="pf t28" style="margin-top:6px;">Os termos mudaram</h1>'
                 '<p class="b16" style="margin:8px 0 0;">Leia o que mudou na versão de 1 de dezembro e aceite para continuar.</p>')
        extra = (f'<section class="blk" style="margin-top:16px;"><span class="th8">O que mudou</span><ul style="list-style:none;margin:8px 0 0;padding:0;display:flex;flex-direction:column;gap:8px;">'
                 f'<li class="row" style="gap:10px;align-items:flex-start;"><i class="dot"></i><span class="b14">O teste grátis começa no dia em que a Horélia aprova o salão.</span></li>'
                 f'<li class="row" style="gap:10px;align-items:flex-start;"><i class="dot"></i><span class="b14">O e-mail de quem foi convidada e não entrou é apagado em 30 dias.</span></li></ul></section>')
    else:
        intro = ('<h1 class="pf t28" style="margin-top:6px;">Antes de começar</h1>'
                 '<p class="b16" style="margin:8px 0 0;">Como dona do Studio Bela Flor, você aceita os termos do estabelecimento e a política de privacidade.</p>')
        extra = ''
    docs = (f'<div class="grp" style="margin-top:16px;"><a class="li" href="#" style="min-height:64px;">{ico("doc", 22, "#6B3B52")}<span class="col grow"><span class="lbl">Termos de uso do estabelecimento</span>'
            f'<span class="cap mut">Versão de 1 de dezembro de 2026</span></span>{ico("ext", 20, "#6B3B52")}</a>'
            f'<a class="li" href="#" style="min-height:64px;">{ico("shield", 22, "#6B3B52")}<span class="col grow"><span class="lbl">Política de privacidade</span>'
            f'<span class="cap mut">O que a Horélia faz com os dados do salão e das clientes</span></span>{ico("ext", 20, "#6B3B52")}</a></div>')
    chk = (f'<div class="row" role="checkbox" aria-checked="true" style="gap:12px;min-height:48px;margin-top:14px;align-items:flex-start;">{checkbox(True)}'
           f'<span class="b14">Li e aceito os termos do estabelecimento e a política de privacidade em nome do Studio Bela Flor.</span></div>')
    act = spin_btn('Aceitando', style='width:100%;' if phone_ else '') if locked else btn('Aceitar e continuar', 'pri', style='width:100%;' if phone_ else '')
    lk = ' locked' if locked else ''
    return (f'<p class="ovl" style="margin:0;">Studio Bela Flor</p>{intro}<div class="{lk.strip()}">{extra}{docs}{chk}</div>'
            f'<div class="row" style="gap:12px;margin-top:20px;">{act}</div>'
            f'<p class="cap mut" style="margin:12px 0 0;">Guardamos a versão, o dia e quem aceitou.</p>')


def ngw32():
    doc('V2-NGW-32-Termos.dc.html', 'NGW-32 Termos do estabelecimento · primeira vez (dona)', gate(terms_body(), width=600, top=40), 1280, 800, CSS)

    newv = card(terms_body('new').replace('t28', 't22'), '20px')
    accepting = card(f'<div class="row locked" role="checkbox" aria-checked="true" style="gap:12px;align-items:flex-start;">{checkbox(True)}'
                     f'<span class="b14">Li e aceito os termos do estabelecimento e a política de privacidade.</span></div>'
                     f'<div class="row" style="margin-top:14px;">{spin_btn("Aceitando")}</div><p class="cap mut" style="margin:8px 0 0;">Tudo travado até a resposta.</p>')
    changed = card(note('<strong>Os termos mudaram enquanto você lia.</strong> Mostramos a versão nova; leia e aceite de novo.', 'warn')
                   + f'<div class="row" style="margin-top:12px;">{btn("Ver a versão nova", "pri", sm=True)}</div>')
    team = card(f'<p class="ovl" style="margin:0;">Equipe</p><h2 class="pf t22" style="margin-top:6px;">Termos da sua conta</h2>'
                f'<p class="b14" style="margin:8px 0 0;">São os mesmos do app da Horélia. Você aceita uma vez por versão.</p>'
                f'<div class="row" role="checkbox" aria-checked="false" style="gap:12px;min-height:48px;margin-top:10px;align-items:flex-start;">{checkbox(False)}'
                f'<span class="b14">Li e aceito os <a class="sb" href="#" style="color:#B63B64;">termos de uso</a> e a <a class="sb" href="#" style="color:#B63B64;">política de privacidade</a>.</span></div>'
                f'<div class="row" style="margin-top:12px;"><span class="btn pri locked">Continuar</span></div>')
    fail = card(note('<strong>Não deu para registrar o aceite.</strong> Nada mudou. Tente de novo.', 'err') + f'<div class="row" style="margin-top:12px;">{btn("Tentar de novo", "pri", sm=True)}</div>')
    loading = card(f'{sk("40%", 12)}<div style="height:10px;"></div>{sk("80%", 22)}<div style="height:16px;"></div>{sk("100%", 64, 16)}<div style="height:8px;"></div>{sk("100%", 64, 16)}')
    body = (labeled('Versão nova, com o que mudou', newv)
            + f'<div class="col" style="gap:16px;">{labeled("Aceitando (trava)", accepting)}{labeled("Mudou no meio", changed)}{labeled("Falha", fail)}</div>'
            + f'<div class="col" style="gap:16px;">{labeled("Equipe: termos da conta", team)}{labeled("Carregando", loading)}</div>')
    doc('V2-NGW-32-Estados.dc.html', 'NGW-32 Termos · estados', sheet(body, cols='repeat(3,minmax(0,1fr))'), 1280, 800, CSS)

    content = f'<div class="col" style="padding:8px 20px 0;">{terms_body(phone_=True).replace("t28", "t22")}</div>'
    doc('V2-NGW-32-Termos-celular.dc.html', 'NGW-32 Termos do estabelecimento · celular', phone_gate(content, back=False), 390, 844, CSS)
