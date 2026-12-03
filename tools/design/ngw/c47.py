"""CLI-47 Juntar histórico (spec 008), in the client app: the merge request the salon sent,
as a DS-06 sheet over the notifications, and its states."""
from c008 import *

NOTES = {
    'C47': 'CLI-47 Juntar histórico (nova): o pedido que o salão manda quando acha que a ficha sem app é dela. Abre pela notificação, pelo push ou pelo e-mail, numa folha do DS-06 sobre as notificações. Mostra o salão, os números sem detalhe (6 atendimentos e 1 horário marcado), o prazo de 7 dias e o que muda. "Aceitar" trava a folha até a resposta. Aceito: o histórico entra em Agendamentos, com lembrete. "Agora não": nada muda. Vencido, já respondido em outro aparelho, não encontrado e sem internet têm tela própria. Sem conta: convida a entrar e volta para o pedido (regra 16).',
}
CSS = BOOK_CSS + r"""
.nt{display:flex;gap:12px;padding:14px 16px;align-items:flex-start}
.nt+.nt{border-top:1px solid #EBDDDC}
.nt .ic{width:40px;height:40px;border-radius:50%;background:#FAD8E2;color:#6B3B52;display:flex;align-items:center;justify-content:center;flex:none}
.nt .ic svg{width:20px;height:20px}
.nt .new{width:8px;height:8px;border-radius:50%;background:#B63B64;flex:none;margin-top:6px}
"""


def notif(icon, title, text, when, new=False, extra=''):
    n = '<span class="new" aria-label="Não lida"></span>' if new else ''
    return (f'<div class="nt"><span class="ic">{ico(icon, 20)}</span><div class="col grow"><span class="b14 sb" style="color:#6B3B52;">{title}</span>'
            f'<span class="b14">{text}</span>{extra}<span class="cap mut" style="margin-top:4px;">{when}</span></div>{n}</div>')


def notifications():
    top = (f'<div class="row" style="height:56px;padding:0 16px 0 4px;gap:4px;flex:none;"><a class="icb" href="#" aria-label="Voltar">{ico("back", 24)}</a>'
           f'<span class="lbl grow" style="color:#6B3B52;">Notificações</span><a class="lk" href="#">Marcar como lidas</a></div>')
    items = (notif('merge', 'Juntar o seu histórico', 'O Studio Bela Flor quer juntar o seu histórico de lá à sua conta: 6 atendimentos e 1 horário marcado.', 'Há 5 min', True)
             + notif('cal-p', 'Horário marcado pelo salão', 'O Studio Bela Flor marcou um horário para você: Manicure em gel com Bianca, quinta-feira, 3 de dezembro, às 14:00.', 'Ontem, 18:10'))
    body = (f'<div class="col" style="padding:0 20px;"><span class="b14 sb mut" style="margin:8px 0 8px;">Hoje</span><div class="grp">{items}</div>'
            f'<span class="b14 sb mut" style="margin:20px 0 8px;">Esta semana</span><div class="grp">'
            f'{notif("bell", "Lembrete do seu horário", "Amanhã, às 16:00: Manicure em gel no Studio Bela Flor.", "Segunda, 16:00")}</div></div>')
    return top, body


SALON = (f'<div class="row" style="gap:10px;margin-top:14px;">{logo(40, 14)}<div class="col"><span class="lbl">Studio Bela Flor</span>'
         f'<span class="cap mut">Rua das Acácias, 120 · Centro</span></div></div>')


def bullets(items):
    return '<ul style="list-style:none;margin:12px 0 0;padding:0;display:flex;flex-direction:column;gap:8px;">' + ''.join(
        f'<li class="row" style="gap:10px;align-items:flex-start;">{ico(i, 20, "#6B3B52")}<span class="b14">{t}</span></li>' for i, t in items) + '</ul>'


def request_sheet(sending=False):
    lk = ' locked' if sending else ''
    actions = (f'{spin_btn("Aceitando", style="width:100%;")}<span class="btn txt locked" style="width:100%;height:48px;">Agora não</span>' if sending
               else f'{btn("Aceitar", "pri", style="width:100%;")}{btn("Agora não", "txt", style="width:100%;height:48px;")}')
    return (f'<div class="dim"></div><div class="sheet" role="dialog" aria-modal="true" aria-labelledby="t47" style="padding:0 24px 34px;">'
            f'<div class="handle"></div><div class="{lk.strip()}"><h2 id="t47" class="pf t22" style="margin-top:20px;">Juntar o seu histórico</h2>{SALON}'
            f'<p class="b16" style="margin:14px 0 0;">O Studio Bela Flor quer juntar o seu histórico de lá à sua conta: <strong style="font-weight:600;">6 atendimentos e 1 horário marcado.</strong></p>'
            f'{bullets([("cal", "Os atendimentos e o horário marcado aparecem em Agendamentos, com lembrete."), ("note", "O salão continua com as anotações dele sobre você."), ("shield", "Se você não aceitar, nada muda.")])}'
            f'<div class="note n-info" style="margin-top:14px;">{ico("clock", 20)}<div>Você decide até <strong>9 de dezembro</strong>.</div></div></div>'
            f'<div class="col" style="margin-top:16px;gap:4px;">{actions}</div></div>')


def phone_c(body, top='', bottom=''):
    return phone(body, top=top, bottom=bottom)


def full_state(title, text, icon, button, close_label='Fechar'):
    top = (f'<div class="row" style="height:56px;padding:0 16px 0 4px;flex:none;"><a class="icb" href="#" aria-label="{close_label}">{ico("close", 24)}</a></div>')
    body = f'<div class="col" style="flex:1;justify-content:center;padding:0 32px 80px;">{state(title, text, icon)}</div>'
    bottom = f'<div class="pbar" style="border-top:1px solid #EBDDDC;box-shadow:none;">{button}</div>'
    return phone(body, top=top, bottom=bottom)


def cli47():
    top, body = notifications()
    doc('V2-CLI-47-Juntar-historico.dc.html', 'CLI-47 Juntar histórico · o pedido (folha)', phone_c(body, top, request_sheet()), 390, 844, CSS)
    doc('V2-CLI-47-Juntar-enviando.dc.html', 'CLI-47 Juntar histórico · aceitando (trava)', phone_c(body, top, request_sheet(True)), 390, 844, CSS)

    loading = (f'<div class="dim"></div><div class="sheet" style="padding:0 24px 34px;" aria-busy="true"><div class="handle"></div>'
               f'<div class="col" style="gap:12px;margin-top:24px;">{sk("60%", 22)}<div class="row" style="gap:10px;">{sk("40px", 40, 20, "flex:none;")}{sk("50%", 14)}</div>'
               f'{sk("100%", 14)}{sk("90%", 14)}{sk("80%", 14)}{sk("100%", 48, 16)}{sk("100%", 52, 26)}</div></div>')
    doc('V2-CLI-47-Juntar-carregando.dc.html', 'CLI-47 Juntar histórico · carregando', phone_c(body, top, loading), 390, 844, CSS)

    done = (f'<div class="dim"></div><div class="sheet" role="dialog" aria-modal="true" style="padding:0 24px 34px;align-items:center;text-align:center;">'
            f'<div class="handle"></div><div style="margin-top:24px;">{state("Pronto", "O seu histórico do Studio Bela Flor está em Agendamentos. O horário marcado já tem lembrete.", "check-c")}</div>'
            f'<div class="col" style="margin-top:20px;gap:4px;width:100%;">{btn("Ver agendamentos", "pri", style="width:100%;")}{btn("Fechar", "txt", style="width:100%;height:48px;")}</div></div>')
    doc('V2-CLI-47-Juntar-aceito.dc.html', 'CLI-47 Juntar histórico · aceito', phone_c(body, top, done), 390, 844, CSS)

    tst = f'<div style="position:absolute;left:20px;right:20px;bottom:34px;z-index:4;">{toast("Tudo certo. Nada mudou no seu histórico.")}</div>'
    body2 = body.replace('<span class="new" aria-label="Não lida"></span>', '', 1)
    doc('V2-CLI-47-Juntar-recusado.dc.html', 'CLI-47 Juntar histórico · "Agora não"', phone_c(body2, top, tst), 390, 844, CSS)

    doc('V2-CLI-47-Juntar-vencido.dc.html', 'CLI-47 Juntar histórico · por link, vencido',
        full_state('Este pedido venceu', 'Passaram os 7 dias para responder e nada mudou. Se quiser juntar, fale com o salão.', 'hourglass',
                   btn('Ver notificações', 'pri', style='width:100%;')), 390, 844, CSS)
    doc('V2-CLI-47-Juntar-respondido.dc.html', 'CLI-47 Juntar histórico · já respondido em outro aparelho',
        full_state('Você já respondeu', 'Você aceitou este pedido em 4 de dezembro. O histórico do Studio Bela Flor está em Agendamentos.', 'check-c',
                   btn('Ver agendamentos', 'pri', style='width:100%;')), 390, 844, CSS)
    doc('V2-CLI-47-Juntar-nao-encontrado.dc.html', 'CLI-47 Juntar histórico · por link, não encontrado',
        full_state('Não encontramos este pedido', 'Confira o link ou veja as suas notificações.', 'search',
                   btn('Ver notificações', 'pri', style='width:100%;')), 390, 844, CSS)
    doc('V2-CLI-47-Juntar-sem-internet.dc.html', 'CLI-47 Juntar histórico · sem internet',
        full_state('Você está sem conexão', 'Confira o Wi-Fi ou os dados móveis. Quando a internet voltar, é só tentar de novo.', 'wifi-off',
                   btn('Tentar de novo', 'pri', style='width:100%;')), 390, 844, CSS)
    doc('V2-CLI-47-Juntar-convidada.dc.html', 'CLI-47 Juntar histórico · aberto sem conta (regra 16)',
        full_state('Entre para ver este pedido', 'O pedido do Studio Bela Flor é para a sua conta. Depois de entrar, você volta direto para ele.', 'login',
                   btn('Entrar', 'pri', style='width:100%;')), 390, 844, CSS)
