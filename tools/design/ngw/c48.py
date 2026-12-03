"""CLI-48 (spec 010), in the client app: the human check when asking for the e-mail code
(the same account as the Negócios) and "Sair de todos os lugares" in Meus dados."""
from c010 import *

NOTES = {
    'C48': 'CLI-48 (ajuste, spec 010): como a conta é a mesma do Negócios, o pedido do código por e-mail no app da cliente passa pela verificação de que é uma pessoa. Quase sempre ela não pede nada ("Conferindo que é uma pessoa" e o código sai); quando pede, é um desafio simples, em folha; fora do ar, "Não conseguimos confirmar agora. Tente de novo em instantes." e o código não sai. Em Meus dados entra "Sair de todos os lugares", com confirmação, que termina as sessões no app e no Negócios.',
}
CSS = CSS10


def client_top(title='', back=True):
    b = f'<a class="icb" href="#" aria-label="Voltar">{ico("back", 24)}</a>' if back else ''
    return f'<div class="row" style="height:56px;padding:0 16px 0 4px;flex:none;gap:4px;">{b}<span class="lbl grow" style="color:#6B3B52;">{title}</span></div>'


def email_screen(check):
    if check == 'auto':
        act = human_check('auto')
        btn_ = '<span class="btn pri locked" style="width:100%;">Receber código</span>'
    else:
        act = note('<strong>Não conseguimos confirmar agora.</strong> Tente de novo em instantes.', 'err')
        btn_ = btn('Tentar de novo', 'pri', 'refresh', style='width:100%;')
    content = (f'<div class="col" style="padding:8px 24px 0;"><h1 class="pf t28">Entrar com e-mail</h1>'
               f'<p class="b16" style="margin:8px 0 0;">Enviamos um código de 6 números, sem senha.</p>'
               f'<div class="fl" style="margin-top:24px;"><label>E-mail</label><div class="inp">{ico("mail", 20)}<span class="grow">marina@email.com</span></div></div>'
               f'<div style="margin-top:16px;">{act}</div></div>')
    return phone(content, top=client_top(), bottom=f'<div class="pbar">{btn_}</div>')


def cli48():
    doc('V2-CLI-48-Entrar-conferindo.dc.html', 'CLI-48 Entrar com e-mail · conferindo que é uma pessoa', email_screen('auto'), 390, 844, CSS)
    doc('V2-CLI-48-Entrar-falha.dc.html', 'CLI-48 Entrar com e-mail · verificação fora do ar', email_screen('fail'), 390, 844, CSS)

    challenge = (f'<div class="dim"></div><div class="sheet" role="dialog" aria-modal="true" aria-label="Verificação de segurança" style="padding:0 20px 34px;">'
                 f'<div class="handle"></div><h2 class="pf t22" style="margin-top:18px;">Só mais uma coisa</h2>'
                 f'<p class="b14" style="margin:6px 0 14px;">Confirme que você é uma pessoa para receber o código.</p>{human_check("challenge")}'
                 f'<div class="col" style="margin-top:12px;">{btn("Cancelar", "txt", style="width:100%;height:48px;")}</div></div>')
    content = (f'<div class="col" style="padding:8px 24px 0;"><h1 class="pf t28">Entrar com e-mail</h1>'
               f'<div class="fl" style="margin-top:24px;"><label>E-mail</label><div class="inp">{ico("mail", 20)}<span class="grow">marina@email.com</span></div></div></div>')
    doc('V2-CLI-48-Entrar-desafio.dc.html', 'CLI-48 Entrar com e-mail · a verificação pede um desafio (folha)', phone(content, top=client_top(), bottom=challenge), 390, 844, CSS)

    content = (f'<div class="col" style="padding:4px 20px 0;gap:12px;">'
               f'<div class="fl"><span class="lb">E-mail</span><div class="inp" style="background:#F8F5F2;border-color:#EBDDDC;color:#7A5A67;">marina@email.com</div></div>'
               f'<h2 class="b14 sb" style="margin:8px 0 0;color:#6B3B52;">Onde você está conectada</h2>'
               f'<div class="card" style="padding:16px;"><p class="b14" style="margin:0;">Termina as sessões no app da Horélia e no Horélia Negócios, em todos os aparelhos.</p>'
               f'<div class="row" style="margin-top:12px;">{btn("Sair de todos os lugares", "dngo", "logout", sm=True)}</div></div></div>')
    sheet_html = (f'<div class="dim"></div><div class="sheet" role="alertdialog" aria-modal="true" aria-label="Sair de todos os lugares" style="padding:0 20px 34px;">'
                  f'<div class="handle"></div><h2 class="pf t22" style="margin-top:18px;">Sair de todos os lugares?</h2>'
                  f'<p class="b14" style="margin:8px 0 0;">Você sai da conta em todos os aparelhos, aqui também, na próxima vez que eles abrirem. Para voltar, é só entrar de novo.</p>'
                  f'<div class="col" style="margin-top:16px;gap:4px;">{btn("Sair de todos", "dng", style="width:100%;")}{btn("Cancelar", "txt", style="width:100%;height:48px;")}</div></div>')
    doc('V2-CLI-48-Sair-de-todos.dc.html', 'CLI-48 Meus dados · sair de todos os lugares (confirmação)',
        phone(content, top=client_top('Meus dados'), bottom=sheet_html), 390, 844, CSS)
