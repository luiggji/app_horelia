from common import *
from s06_07 import services_page

NOTES = {
    '08': 'Serviço: o mesmo formulário cria e edita. Preço e duração valem para qualquer profissional (escolha 2). Mudou preço ou duração de um serviço com horários marcados: o aviso diz quantos seguem com o valor antigo, antes de salvar. "Quem faz" fica no mesmo formulário; sem ninguém marcado, a cliente não vê o serviço. Ao salvar, tudo trava até a resposta e nada do que a dona digitou se perde.',
    '16': 'Folha "O que muda": o padrão único de confirmação das mudanças que atingem horários, folgas ou jornadas (serviço, profissional, horário do salão, folga). Mostra números e nomes calculados pelo banco na hora; se nada é atingido, a mudança salva direto, sem folha. Se entrou um horário novo entre a prévia e o confirmar, o banco confere de novo e a folha mostra a lista nova. Na tela larga é um diálogo; no celular, uma folha de baixo.',
}


def seg(opts, on):
    return '<div class="seg" role="radiogroup">' + ''.join(
        f'<span class="{"on" if o == on else ""}" role="radio" aria-checked="{"true" if o == on else "false"}">{o}</span>' for o in opts) + '</div>'


def staff_check(key, name, on, sub='', disabled=False):
    ph = photo(key, 36) if key else initials(name[:2].upper(), 36, 12)
    s = f'<span class="cap mut">{sub}</span>' if sub else ''
    op = ' style="opacity:.56;"' if disabled else ''
    return (f'<div class="row" role="checkbox" aria-checked="{"true" if on else "false"}" style="gap:12px;min-height:56px;border-top:1px solid #EBDDDC;"{op}>'
            f'{checkbox(on)}{ph}<span class="col grow"><span class="b14 sb">{name}</span>{s}</span></div>')


def service_form_top(price='R$ 80,00', price_state='focus', price_note=True, locked=False, errors=False):
    lk = ' locked' if locked else ''
    name_f = field('Nome', 'Escova modelada', counter='15/60', state='bad' if errors else '',
                   err='Já existe Escova modelada em Cabelo. Use outro nome.' if errors else '')
    price_f = field('Preço', price if not errors else '<span class="mut">R$ 0,00</span>', state='bad' if errors else price_state,
                    err='Informe o preço. No preço fixo, ele precisa ser maior que zero.' if errors else '')
    pn = note('<strong>3 horários já marcados</strong> continuam com o preço de quando foram marcados (R$ 70,00). Quem agendar depois de salvar vê R$ 80,00.', 'info', style='margin-top:12px;') if price_note and not errors else ''
    left = (f'<section class="sec{lk}" aria-labelledby="s1"><h2 class="hl" id="s1">O serviço</h2>'
            f'<div class="grid2" style="margin-top:16px;">{select("Categoria", "Cabelo")}{select("Tipo de serviço", "Escova")}</div>'
            f'<div style="margin-top:16px;">{name_f}</div></section>'
            f'<section class="sec{lk}" aria-labelledby="s2" style="margin-top:16px;"><h2 class="hl" id="s2">Preço e duração</h2>'
            f'<div class="fl" style="margin-top:16px;"><span class="lb">Como a cliente vê o preço</span>{seg(["Fixo", "A partir de", "Sob avaliação"], "Fixo")}</div>'
            f'<div class="grid2" style="margin-top:16px;">{price_f}{field("Duração", "50", unit="min")}</div>{pn}'
            f'<div class="grid2" style="margin-top:16px;">{field("Intervalo de limpeza", "10", unit="min", hint="A cliente não vê. Ocupa só a profissional.")}'
            f'{field("Ciclo de manutenção (opcional)", "<span class=mut>Sem ciclo</span>", unit="dias", hint="Para lembrar a cliente de voltar.")}</div></section>')
    right = (f'<section class="sec{lk}" aria-labelledby="s3" style="padding:20px;"><h2 class="hl" id="s3" style="font-size:16px;line-height:22px;">Foto</h2>'
             f'<img src="{src("esc")}" alt="Foto do serviço: escova modelada em cabelo castanho" style="width:100%;height:150px;object-fit:cover;border-radius:12px;display:block;margin-top:12px;">'
             f'<div class="row" style="gap:4px;margin-top:8px;"><a class="lk" href="V2-NGW-15-Enviar.dc.html">{ico("upload", 18)}Trocar</a><a class="lk dn" href="#">{ico("trash", 18)}Tirar</a></div>'
             f'<p class="cap mut" style="margin:4px 0 0;">Sem foto, a cliente vê a imagem da categoria.</p></section>'
             f'<section class="sec{lk}" aria-labelledby="s4" style="padding:20px 20px 8px;margin-top:16px;"><h2 class="hl" id="s4" style="font-size:16px;line-height:22px;">Quem faz</h2>'
             f'<p class="cap mut" style="margin:4px 0 8px;">Só quem está marcada aparece para a cliente neste serviço.</p>'
             f'{staff_check("ana", "Ana Paula", True, "Cabeleireira")}{staff_check("bianca", "Bianca", False, "Manicure")}{staff_check("carla", "Carla", True, "Sobrancelhas e cílios")}</section>')
    return left, right


def form_page(left, right, title='Escova modelada', status=tag('Ativo', 'ok'), bar=True, locked=False, top_note=''):
    head = (f'<div class="ph-h" style="height:84px;"><div class="col"><a class="lk" href="V2-NGW-07-Servicos.dc.html" style="height:32px;padding:0;">{ico("chev-l", 18)}Serviços</a>'
            f'<div class="row" style="gap:12px;"><h1 class="pf t22">{title}</h1>{status}</div></div><span class="grow"></span></div>')
    body = (f'<div class="ph-b">{top_note}<div class="row" style="gap:24px;align-items:flex-start;"><div class="col grow">{left}</div>'
            f'<div class="col" style="width:340px;flex:none;">{right}</div></div></div>')
    if bar == 'saving':
        b = (f'<div class="actbar"><span class="cap mut grow" role="status">Salvando. Não feche esta página.</span>'
             f'<span class="btn sm txt locked">Descartar mudanças</span>{spin_btn("Salvando...", style="height:44px;")}</div>')
    elif bar:
        b = (f'<div class="actbar"><span class="cap mut grow">{ico("edit", 16, style="display:inline-block;vertical-align:-3px;margin-right:6px;")}Mudanças não salvas</span>'
             f'{btn("Descartar mudanças", "txt", sm=True)}{btn("Salvar", "pri", sm=True)}</div>')
    else:
        b = ''
    return head + body + b


def service_form_bottom():
    def opt(name, dur, price):
        return (f'<div class="row" style="gap:12px;min-height:56px;border-top:1px solid #EBDDDC;"><span class="b14 sb grow">{name}</span>'
                f'<span class="b14 mut" style="width:72px;">{dur}</span><span class="b14" style="width:88px;text-align:right;">{price}</span>'
                f'<a class="icb" href="#" aria-label="Editar a opção {name}">{ico("edit", 20)}</a><a class="icb" href="#" aria-label="Apagar a opção {name}" style="color:#A3262E;">{ico("trash", 20)}</a></div>')
    left = (f'<section class="sec" aria-labelledby="s5"><div class="row"><h2 class="hl grow" id="s5">Opções</h2><span class="cap mut">opcional</span></div>'
            f'<p class="b14 mut" style="margin:4px 0 12px;">A cliente escolhe uma. Com opções, valem o preço e a duração da opção escolhida.</p>'
            f'{field("Pergunta que apresenta as opções", "Escolha o comprimento do cabelo")}'
            f'<div style="margin-top:12px;">{opt("Curto", "2h", "R$ 180,00")}{opt("Médio", "2h30", "R$ 220,00")}{opt("Longo", "3h", "R$ 260,00")}</div>'
            f'{btn("Adicionar opção", "txt", "plus", sm=True, style="padding:0 4px;")}</section>'
            f'<section class="sec" aria-labelledby="s6" style="margin-top:16px;"><div class="row"><h2 class="hl grow" id="s6">Adicionais</h2><span class="cap mut">opcional</span></div>'
            f'<p class="b14 mut" style="margin:4px 0 4px;">A cliente pode somar quantos quiser.</p>'
            f'{opt("Tonalizante", "+20 min", "+R$ 40,00")}{btn("Adicionar adicional", "txt", "plus", sm=True, style="padding:0 4px;")}</section>'
            f'<section class="sec" aria-labelledby="s7" style="margin-top:16px;"><h2 class="hl" id="s7">Para a cliente ler</h2>'
            f'<div class="fl" style="margin-top:16px;"><span class="lb">Descrição (opcional)</span><div class="area" style="min-height:76px;">Coloração completa com produtos sem amônia.</div>'
            f'<div class="hint"><span></span><span>44/300</span></div></div></section>')
    right = (f'<section class="sec" aria-labelledby="s8" style="padding:20px;"><h2 class="hl" id="s8" style="font-size:16px;line-height:22px;">Antes de vir</h2>'
             f'<p class="cap mut" style="margin:4px 0 8px;">Aparece para a cliente antes de confirmar.</p>'
             f'<div class="area" style="min-height:96px;">Venha com o cabelo seco e sem química nos últimos 15 dias.</div><div class="hint" style="margin-top:8px;"><span></span><span>58/200</span></div></section>'
             f'<section class="sec" aria-labelledby="s9" style="padding:20px;margin-top:16px;"><h2 class="hl" id="s9" style="font-size:16px;line-height:22px;">Tirar do ar</h2>'
             f'<p class="b14" style="margin:8px 0 12px;">Pausado, o serviço some para a cliente e volta no mesmo lugar quando você reativar.</p>'
             f'{btn("Pausar serviço", "out", "pause", sm=True, href="V2-NGW-16-Pausar.dc.html", style="width:100%;")}'
             f'<div class="sepl" style="margin:16px 0 12px;"></div>'
             f'<p class="b14" style="margin:0 0 8px;">Excluído não volta. Os horários já marcados continuam valendo.</p>'
             f'{btn("Excluir serviço", "dngo", "trash", sm=True, style="width:100%;")}</section>')
    return left, right


# ----------------------------------------------------------------------- NGW-08
def ngw08():
    l, r = service_form_top()
    doc('V2-NGW-08-Servico.dc.html', 'NGW-08 Serviço · editar, preço mudado',
        desk(form_page(l, r), side='services'), 1280, 800)
    l, r = service_form_bottom()
    doc('V2-NGW-08-Servico-rolando.dc.html', 'NGW-08 Serviço · rolando: opções, adicionais e tirar do ar',
        desk(form_page(l, r, title='Coloração'), side='services'), 1280, 800)

    # errors / saving / failure sheet
    errs = (f'<div class="card" style="padding:20px;">{note("<strong>Confira os 3 campos marcados.</strong> O resto do que você digitou continua aqui.", "err")}'
            f'<div style="margin-top:16px;">{field("Nome", "Escova modelada", state="bad", err="Já existe Escova modelada em Cabelo. Use outro nome.", counter="15/60")}</div>'
            f'<div style="margin-top:12px;">{field("Preço", "<span class=mut>R$ 0,00</span>", state="bad", err="No preço fixo, informe um valor maior que zero.")}</div>'
            f'<div class="fl" style="margin-top:12px;"><span class="lb">Descrição</span><div class="area" style="min-height:64px;border:1.5px solid #A3262E;">Escova com efeito botox capilar.</div>'
            f'<div class="hint"><span class="err-t">{ico("warn", 14)}"Botox" é um termo que a Horélia não aceita. Tire para salvar.</span></div></div></div>')
    saving = (f'<div class="card" style="padding:20px;"><div class="locked">{field("Nome", "Escova modelada", counter="15/60")}'
              f'<div class="grid2" style="margin-top:12px;">{field("Preço", "R$ 80,00")}{field("Duração", "50", unit="min")}</div>'
              f'<div class="fl" style="margin-top:12px;"><span class="lb">Como a cliente vê o preço</span>{seg(["Fixo", "A partir de", "Sob avaliação"], "Fixo")}</div></div>'
              f'<div style="margin-top:20px;">{spin_btn("Salvando...", style="width:100%;")}</div>'
              f'<p class="cap mut" style="margin:8px 0 0;text-align:center;">Campos e voltar do navegador travados até a resposta.</p></div>')
    fail = (f'<div class="card" style="padding:20px;">{note("<strong>Não deu para salvar.</strong> Confira a internet e tente de novo. O que você digitou continua aqui.", "err", icon="wifi-off")}'
            f'<div style="margin-top:16px;">{field("Nome", "Escova modelada", counter="15/60")}</div>'
            f'<div class="grid2" style="margin-top:12px;">{field("Preço", "R$ 80,00")}{field("Duração", "50", unit="min")}</div>'
            f'<div style="margin-top:20px;">{btn("Tentar de novo", "pri", "retry", style="width:100%;")}</div></div>')
    doc('V2-NGW-08-Erros.dc.html', 'NGW-08 Serviço · erros por campo, salvando e falha',
        sheet(labeled('Erros por campo e recusa do banco', errs) + labeled('Salvando (regra 13)', saving) + labeled('Falha ao salvar', fail)), 1280, 800)

    # states sheet
    loading = (f'<div class="card" style="padding:20px;display:flex;flex-direction:column;gap:12px;">{sk("40%", 18)}'
               f'{sk("100%", 52, 14)}{sk("100%", 52, 14)}<div class="row" style="gap:12px;">{sk("50%", 52, 14)}{sk("50%", 52, 14)}</div>{sk("70%", 12)}</div>')
    deleted = f'<div class="card" style="padding:20px;">{state("Este serviço foi excluído", "Ele não aparece mais para as clientes e não pode voltar.", "trash", btn("Ver serviços", "pri", sm=True))}</div>'
    notfound = f'<div class="card" style="padding:20px;">{state("Não encontramos este serviço", "O endereço pode estar incompleto ou o serviço é de outro salão.", "question", btn("Ver serviços", "pri", sm=True))}</div>'
    down = (f'<div class="card" style="padding:20px;"><div class="row" style="gap:8px;"><span class="lbl grow">Peeling de diamante</span>{tag("Tirado do ar", "err", "ban")}</div>'
            f'{note("<strong>A Horélia tirou este serviço do ar:</strong> procedimento fora do que a Horélia atende. Você pode editar, mas não reativar.", "err", icon="ban", style="margin-top:12px;")}'
            f'<div style="margin-top:12px;">{btn("Falar com a Horélia", "out", "chat", sm=True)}</div></div>')
    ro = (f'<div class="card" style="padding:20px;"><div class="row" style="gap:8px;">{ro_badge()}<span class="cap mut">Só a dona muda os serviços.</span></div>'
          f'<dl style="margin:12px 0 0;display:grid;grid-template-columns:auto 1fr;gap:6px 16px;" class="b14"><dt class="mut">Preço</dt><dd style="margin:0;">R$ 70,00, fixo</dd>'
          f'<dt class="mut">Duração</dt><dd style="margin:0;">50 min</dd><dt class="mut">Quem faz</dt><dd style="margin:0;">Ana Paula e Carla</dd></dl></div>')
    leave = (f'<div class="dlgc"><div class="dh"><h2 class="pf t22">Sair sem salvar?</h2></div><div class="db b14">Você tem mudanças não salvas neste serviço. Se sair agora, elas se perdem.</div>'
             f'<div class="df">{btn("Continuar editando", "pri")}{btn("Sair sem salvar", "txt")}</div></div>')
    doc('V2-NGW-08-Estados.dc.html', 'NGW-08 Serviço · estados e abertura por link',
        sheet(labeled('Carregando', loading) + labeled('Excluído, aberto por link', deleted) + labeled('Não existe ou é de outro salão', notfound)
              + labeled('Tirado do ar pela Horélia', down) + labeled('Só consulta', ro) + labeled('Sair com mudanças (fechar a aba, voltar)', leave)), 1280, 800)

    # phone
    content = (f'<div class="col" style="padding:16px 20px 0;gap:16px;">'
               f'{select("Categoria", "Cabelo")}{select("Tipo de serviço", "Escova")}{field("Nome", "Escova modelada", counter="15/60")}'
               f'<div class="fl"><span class="lb">Como a cliente vê o preço</span>{seg(["Fixo", "A partir de", "Sob avaliação"], "Fixo").replace("min-width:84px", "")}</div>'
               f'<div class="grid2" style="gap:12px;">{field("Preço", "R$ 80,00", state="focus")}{field("Duração", "50", unit="min")}</div>'
               f'{note("<strong>3 horários já marcados</strong> continuam com o preço de quando foram marcados.", "info")}</div>')
    top = (f'<div class="row" style="height:56px;padding:0 12px 0 4px;gap:4px;flex:none;border-bottom:1px solid #EBDDDC;">'
           f'<a class="icb" href="#" aria-label="Fechar sem salvar">{ico("close", 24)}</a><span class="lbl grow">Editar serviço</span>{tag("Ativo", "ok")}</div>')
    bottom = f'<div class="pbar">{btn("Salvar", "pri", style="width:100%;")}</div>'
    doc('V2-NGW-08-Servico-celular.dc.html', 'NGW-08 Serviço · celular',
        phone(content, top=top, bottom=bottom), 390, 844)


# ----------------------------------------------------------------------- NGW-16
SVC_APPTS = [
    ('Ter, 09/12', '09:00', 'Fernanda Lima', 'Escova modelada', 'Ana Paula'),
    ('Qui, 11/12', '15:00', 'Maria Souza', 'Escova modelada', 'Carla'),
    ('Sex, 12/12', '10:30', 'Camila Rocha', 'Escova modelada', 'Ana Paula'),
    ('Sáb, 13/12', '08:00', 'Luana Martins', 'Escova modelada', 'Ana Paula'),
]


def appts_block(rows, count_text, icon='cal', right_fn=None, more=''):
    lst = ''.join(appt_row(d, t, c, s, p, right_fn(i) if right_fn else '') for i, (d, t, c, s, p) in enumerate(rows))
    return (f'<div class="blk"><div class="num"><b>{len(rows) if not more else 16}</b><span class="b14 sb grow">{count_text}</span></div>'
            f'<div style="margin-top:4px;">{lst}</div>{more}</div>')


def ngw16():
    pause_dlg = (f'<div class="dlg" role="dialog" aria-modal="true" aria-labelledby="d1" style="width:600px;">'
                 f'<div class="dh"><h2 class="pf t22" id="d1">Pausar Escova modelada?</h2><a class="icb" href="#" aria-label="Fechar">{ico("close", 24)}</a></div>'
                 f'<div class="db"><p class="b14" style="margin:0 0 12px;">O serviço some do perfil do salão para as clientes e volta no mesmo lugar quando você reativar.</p>'
                 f'{appts_block(SVC_APPTS, "horários já marcados continuam valendo")}'
                 f'{note("Eles ficam marcados na agenda como <strong>serviço indisponível</strong>, e você decide em cada um: manter ou cancelar com aviso à cliente.", "info", style="margin-top:12px;")}</div>'
                 f'<div class="df">{btn("Pausar serviço", "pri")}{btn("Voltar", "txt")}</div></div>')
    doc('V2-NGW-16-Pausar.dc.html', 'NGW-16 O que muda · pausar um serviço com horários',
        desk(services_page(), side='services', overlay='<div class="dim2"></div>' + pause_dlg), 1280, 800)

    # after confirming: decide each
    def acts(i):
        if i == 0:
            return tag('Cancelado · cliente avisada', 'mute', 'check')
        if i == 1:
            return tag('Mantido', 'ok', 'check')
        return btn('Manter', 'out', sm=True) + btn('Cancelar com aviso', 'dngo', sm=True)
    after = (f'<div class="dlg" role="dialog" aria-modal="true" aria-labelledby="d2" style="width:760px;">'
             f'<div class="dh"><h2 class="pf t22" id="d2">Escova modelada está pausada</h2><a class="icb" href="#" aria-label="Fechar">{ico("close", 24)}</a></div>'
             f'<div class="db"><p class="b14" style="margin:0 0 12px;">Decida agora ou depois, em <strong>Para decidir</strong>. Ao cancelar, a cliente recebe o aviso do salão e o horário fica livre.</p>'
             f'<div class="blk" style="padding:4px 16px;">{"".join(appt_row(d, t, c, s, p, "<div class=row style=gap:8px;>" + acts(i) + "</div>") for i, (d, t, c, s, p) in enumerate(SVC_APPTS))}</div></div>'
             f'<div class="df" style="flex-direction:row;justify-content:flex-end;gap:12px;">{btn("Ver em Para decidir", "txt", href="V2-NGW-17-Para-decidir.dc.html")}{btn("Fechar", "pri")}</div></div>')
    doc('V2-NGW-16-Depois.dc.html', 'NGW-16 O que muda · depois de confirmar, decidir cada horário',
        desk(services_page(), side='services', overlay='<div class="dim2"></div>' + after), 1280, 800)

    # states
    loading = (f'<div class="dlgc"><div class="dh"><h2 class="pf t22">Pausar Escova modelada?</h2></div><div class="db">'
               f'<div class="row" style="gap:10px;" role="status"><span class="spin" style="border-color:rgba(182,59,100,.25);border-top-color:#B63B64;"></span><span class="b14 mut">Conferindo o que esta mudança atinge...</span></div>'
               f'<div class="col" style="gap:10px;margin-top:16px;">{sk("60%", 14)}{sk("90%", 10)}{sk("80%", 10)}{sk("85%", 10)}</div></div>'
               f'<div class="df"><span class="btn pri locked">Pausar serviço</span>{btn("Voltar", "txt")}</div></div>')
    perr = (f'<div class="dlgc"><div class="dh"><h2 class="pf t22">Pausar Escova modelada?</h2></div><div class="db">'
            f'{note("<strong>Não deu para conferir os horários marcados.</strong> Sem essa conferência, a mudança não é feita. Tente de novo.", "err")}</div>'
            f'<div class="df">{btn("Tentar de novo", "pri", "retry")}{btn("Voltar", "txt")}</div></div>')
    confirming = (f'<div class="dlgc"><div class="dh"><h2 class="pf t22">Pausar Escova modelada?</h2></div><div class="db locked">'
                  f'<div class="blk"><div class="num"><b>4</b><span class="b14 sb">horários já marcados continuam valendo</span></div></div></div>'
                  f'<div class="df">{spin_btn("Pausando...")}<span class="btn txt locked">Voltar</span></div></div>')
    doc('V2-NGW-16-Estados.dc.html', 'NGW-16 O que muda · carregando, erro e confirmando',
        sheet(labeled('Carregando a prévia', loading) + labeled('Erro da prévia', perr) + labeled('Confirmando (trava, regra 13)', confirming)), 1280, 800)

    # refusals
    refuse = (f'<div class="dlgc"><div class="dh"><h2 class="pf t22">Não dá para fechar nesses dias</h2></div><div class="db">'
              f'<p class="b14" style="margin:0 0 12px;">Há horários marcados no recesso de 24/12 a 02/01. Remarque ou cancele antes de lançar.</p>'
              f'<div class="blk" style="padding:4px 16px;">{appt_row("Sex, 26/12", "10:00", "Débora Nunes", "Corte feminino", "Ana Paula")}{appt_row("Sáb, 27/12", "09:00", "Paula Ramos", "Manicure em gel", "Bianca")}</div></div>'
              f'<div class="df">{btn("Entendi", "pri")}{btn("Ver na agenda", "txt", "ext")}</div></div>')
    newone = (f'<div class="dlgc"><div class="dh"><h2 class="pf t22">Pausar Escova modelada?</h2></div><div class="db">'
              f'{note("<strong>Um horário acabou de ser marcado.</strong> Confira a lista de novo.", "warn")}'
              f'<div class="blk" style="padding:4px 16px;margin-top:12px;">{appt_row("Ter, 09/12", "09:00", "Fernanda Lima", "Escova modelada", "Ana Paula")}'
              f'{appt_row("Ter, 09/12", "16:00", "Sônia Mendes", "Escova modelada", "Carla", tagx=tag("Novo", "pink"))}</div></div>'
              f'<div class="df">{btn("Pausar serviço", "pri")}{btn("Voltar", "txt")}</div></div>')
    nothing = (f'<div class="col" style="gap:12px;"><p class="b14" style="margin:0;">Nada atingido: a mudança salva direto, sem folha, e o aviso rápido confirma.</p>'
               f'{toast("Hidratação profunda pausada. Ela some para as clientes em até 1 minuto.")}'
               f'<div style="height:12px;"></div>{toast("Preço salvo. Nenhum horário marcado foi atingido.")}</div>')
    doc('V2-NGW-16-Recusas.dc.html', 'NGW-16 O que muda · recusa, lista nova e nada atingido',
        sheet(labeled('Vai ser recusado: mostra o que atrapalha', refuse) + labeled('Lista nova (regra 17)', newone) + labeled('Nada atingido', nothing)), 1280, 800)


if __name__ == '__main__':
    ngw08()
    ngw16()
