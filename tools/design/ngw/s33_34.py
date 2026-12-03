"""NGW-33 and NGW-34 (spec 010): the first steps list up to the review, and the salon
registration data (with the map off until the Google keys, choice P1-A)."""
from c010 import *

NOTES = {
    '33': 'Primeiros passos: a tela inicial da dona enquanto o salão está em rascunho. Os obrigatórios vêm do banco (nunca de uma conta na tela), em palavras simples, com o progresso; cada um abre a tela que resolve e, ao voltar, a lista recarrega sozinha. Os recomendados (convidar a equipe, avisos, instalar, conferir as regras) ficam à parte, com "Pular por enquanto", e nunca travam o envio. "Enviar para a Horélia analisar" só liga com tudo pronto; o banco recusa o incompleto dizendo o que falta. Em análise: o prazo de 2 dias úteis. Devolvido: o motivo no alto e a lista de novo. Aprovado: uma vez "está no ar" e "Aparecer na busca"; depois, a agenda. Gerência e profissional veem só que a dona está terminando o cadastro.',
    '34': 'Dados do salão: nome, tipo, CPF ou CNPJ (o CPF da dona quando não há CNPJ), endereço com o ponto no mapa, WhatsApp de atendimento, e-mail de contato com a Horélia, fuso e endereço na web. Com a escolha P1-A, enquanto as chaves do Google Maps não chegam, o mapa não aparece e a Horélia confere o ponto na análise. Documento inválido e endereço na web já usado são recusados na hora, com o motivo, e o digitado fica. A gerência lê só nome, endereço e WhatsApp; a profissional não vê a tela. Com o salão no ar, "Aparecer na busca" fica aqui, e cada mudança vale assim que salva.',
}
CSS = CSS10

REQ = [
    ('done', 'Dados do salão', 'Nome, documento, WhatsApp, e-mail e fuso', 'V2-NGW-34-Dados.dc.html'),
    ('todo', 'Endereço e ponto no mapa', 'Falta o número da rua', 'V2-NGW-34-Dados.dc.html'),
    ('done', 'Serviços', '8 serviços no ar', 'V2-NGW-07-Servicos.dc.html'),
    ('done', 'Equipe', '4 profissionais, cada uma com pelo menos um serviço', 'V2-NGW-09-Equipe.dc.html'),
    ('done', 'Horário de funcionamento', 'Segunda a sábado', 'V2-NGW-11-Horarios.dc.html'),
    ('todo', 'Capa do salão', 'A foto grande do alto do perfil', 'V2-NGW-14-Identidade.dc.html'),
    ('todo', 'Cor do salão', 'Aparece só em detalhes', 'V2-NGW-14-Identidade.dc.html'),
]
REC = [
    ('Convidar a equipe', 'Cada uma vê a própria agenda', 'V2-NGW-35-Equipe.dc.html'),
    ('Ligar os avisos neste navegador', 'Saiba na hora quando uma cliente marcar', 'V2-NGW-37-Avisos.dc.html'),
    ('Instalar na tela inicial', 'Abre como um app, sem a barra do navegador', 'V2-NGW-38-Instalar.dc.html'),
    ('Conferir as regras da agenda', 'Antecedência e prazo de cancelamento', 'V2-NGW-13-Regras.dc.html'),
]


def req_list(items, done_all=False):
    rows = ''.join(step_row('done' if done_all else s, t, sub if not done_all or s == 'done' else 'Pronto', h) for s, t, sub, h in items)
    return f'<div class="grp" role="list" aria-label="Obrigatórios para a análise">{rows}</div>'


def rec_row(title, sub, href, skipped=False):
    act = f'<span style="align-self:flex-start;margin-top:4px;">{tag("Pulado", "mute")}</span>' if skipped else f'<a class="lk" href="#" style="margin:2px 0 -8px -10px;align-self:flex-start;">Pular por enquanto</a>'
    return (f'<div class="step"><span class="st rec" aria-hidden="true">{ico("sparkle", 18)}</span><div class="col grow">'
            f'<a class="b14 sb" href="{href}" style="color:#45243A;">{title}</a><span class="cap mut">{sub}</span>{act}</div>'
            f'<a class="icb" href="{href}" aria-label="Abrir: {title}" style="width:40px;height:40px;">{ico("chev-r", 20)}</a></div>')


def rec_list(skipped=False):
    rows = ''.join(rec_row(t, s, h) for t, s, h in REC)
    return f'<div class="grp" role="list" aria-label="Recomendados">{rows}</div>'


def progress(done, total):
    return (f'<div class="row" style="gap:12px;"><span class="b14 sb">{done} de {total} prontos</span><div class="prog grow" role="progressbar" aria-valuemin="0" '
            f'aria-valuemax="{total}" aria-valuenow="{done}"><i style="width:{done * 100 // total}%;"></i></div></div>')


def send_box(ready=False, sending=False):
    if sending:
        b = spin_btn('Enviando', style='width:100%;')
        s = 'Tudo travado até a resposta.'
    elif ready:
        b = btn('Enviar para a Horélia analisar', 'pri', 'send', style='width:100%;white-space:normal;text-align:center;height:auto;min-height:52px;padding:10px 20px;')
        s = 'A Horélia analisa em até 2 dias úteis e avisa por e-mail.'
    else:
        b = f'<span class="btn pri locked" style="width:100%;" aria-disabled="true">{ico("send", 20)}Enviar para a Horélia analisar</span>'
        s = 'Faltam 3 itens obrigatórios: endereço, capa e cor.'
    return (f'<section class="card" style="padding:20px;"><h2 class="hl" style="font-size:16px;line-height:22px;">Pronto para a análise?</h2>'
            f'<p class="b14" style="margin:6px 0 14px;">Nada aparece para as clientes até a Horélia aprovar. Você pode mudar tudo depois.</p>{b}'
            f'<p class="cap mut" style="margin:8px 0 0;">{s}</p></section>')


def start_page(ready=False, returned=False):
    done = 7 if ready else 4
    head = page_head('Primeiros passos', '', 'O que falta para o Studio Bela Flor aparecer para as clientes')
    ret = (note('<strong>A Horélia devolveu o salão em 4 de dezembro.</strong> Motivo: "A capa mostra outro salão. Troque por uma foto do Studio Bela Flor."', 'warn', 'flag',
                style='margin-bottom:12px;') if returned else '')
    left = (f'<div class="col grow" style="gap:12px;">{ret}{progress(done, 7)}<span class="th8" style="margin-top:4px;">Obrigatórios para a análise</span>'
            f'{req_list(REQ, done_all=ready)}</div>')
    right = (f'<div class="col" style="width:360px;flex:none;gap:12px;">{send_box(ready)}<span class="th8" style="margin-top:4px;">Recomendados</span>{rec_list()}</div>')
    return head + f'<div class="ph-b"><div class="row" style="gap:24px;align-items:flex-start;">{left}{right}</div></div>'


def ngw33():
    doc('V2-NGW-33-Primeiros-passos.dc.html', 'NGW-33 Primeiros passos · dona, rascunho com 3 itens faltando',
        desk10(start_page(), 'start', draft=True, decide=0, count='3 faltam'), 1280, 800, CSS)

    ready = card(progress(7, 7) + '<div style="height:12px;"></div>' + send_box(ready=True).replace('class="card" style="padding:20px;"', 'style=""'), '20px')
    sending = card(send_box(sending=True).replace('class="card" style="padding:20px;"', 'style=""'), '20px')
    refused = card(note('<strong>O banco disse que ainda falta:</strong> horário de funcionamento. Alguém mudou em outra aba.', 'err')
                   + '<div class="grp" style="margin-top:12px;box-shadow:none;border:1px solid #EBDDDC;">' + step_row('todo', 'Horário de funcionamento', 'Nenhum dia aberto', 'V2-NGW-11-Horarios.dc.html') + '</div>')
    nospec = card('<div class="grp" style="box-shadow:none;border:1px solid #EBDDDC;">'
                  + step_row('todo', 'Serviços', 'A Horélia preenche para você', right='')
                  + step_row('todo', 'Horário de funcionamento', 'A Horélia preenche para você', right='') + '</div>'
                  + '<p class="cap mut" style="margin:10px 0 0;">Enquanto as telas de cadastro não chegam, a Horélia preenche pela planilha.</p>')
    loading = card(f'{sk("50%", 14)}<div style="height:12px;"></div><div style="margin:0 -16px -16px;">{sk_rows(2, thumb=False, pad="12px 16px")}</div>')
    error = card(note('<strong>Não deu para carregar o que falta.</strong> Tente de novo em instantes.', 'err') + f'<div class="row" style="margin-top:12px;">{btn("Tentar de novo", "pri", sm=True)}</div>')
    offline = mini_state('Você está sem conexão', 'A lista volta quando a internet voltar.', 'wifi-off', btn('Tentar de novo', 'pri', sm=True))
    skipped = card('<div class="grp" style="box-shadow:none;border:1px solid #EBDDDC;">' + rec_row('Convidar a equipe', 'Você pulou. Dá para fazer quando quiser.', '#', skipped=True) + '</div>'
                   + '<p class="cap mut" style="margin:10px 0 0;">Pular vale só para você e nunca trava o envio.</p>')
    body = (labeled('Tudo pronto: o botão liga', ready) + labeled('Enviando (trava)', sending) + labeled('Recusado: o que o banco disse', refused)
            + labeled('Recomendado pulado', skipped) + labeled('Sem as telas da spec 009 no ar', nospec)
            + f'<div class="col" style="gap:12px;">{labeled("Carregando", loading)}{labeled("Erro", error)}</div>' + labeled('Sem internet', offline))
    doc('V2-NGW-33-Estados.dc.html', 'NGW-33 Primeiros passos · estados', sheet(body, cols='repeat(4,minmax(0,1fr))', style='row-gap:16px;'), 1280, 800, CSS)

    review = (page_head('Primeiros passos') + '<div class="ph-b"><div class="col" style="max-width:720px;gap:16px;">'
              + card(f'<div class="row" style="gap:16px;align-items:flex-start;"><div style="width:56px;height:56px;border-radius:50%;background:#FAD8E2;display:flex;align-items:center;justify-content:center;flex:none;">{ico("hourglass", 26, "#6B3B52")}</div>'
                     '<div class="col grow"><h2 class="pf t22">A Horélia está analisando o seu salão</h2><p class="b16" style="margin:6px 0 0;">Enviado em 3 de dezembro. A resposta chega em até 2 dias úteis, por e-mail e aqui.</p>'
                     '<p class="b14 mut" style="margin:8px 0 0;">Pode continuar mudando: a análise usa o que estiver gravado.</p></div></div>', '24px')
              + '<span class="th8">Enquanto isso</span>' + rec_list() + '</div></div>')
    doc('V2-NGW-33-Em-analise.dc.html', 'NGW-33 Primeiros passos · em análise', desk10(review, 'start', draft=True, decide=0, banner=banners10('review')), 1280, 800, CSS)

    approved = dialog('O Studio Bela Flor está no ar',
                      '<p class="b16" style="margin:0;">A Horélia aprovou o salão. As clientes já podem marcar pelo app.</p>'
                      f'<div class="row" role="switch" aria-checked="true" style="gap:14px;margin-top:16px;padding:14px 16px;border-radius:16px;border:1px solid #EBDDDC;">'
                      f'<span class="col grow"><span class="b16 sb">Aparecer na busca</span><span class="cap mut">Desligado, o salão abre só por quem tem o link.</span></span>{switch(True)}</div>'
                      f'{note("O teste grátis de 30 dias começou hoje e vai até 2 de janeiro. Nenhum cartão é pedido.", "info", "hourglass", style="margin-top:12px;")}',
                      btn('Ir para a agenda', 'pri'), 520)
    doc('V2-NGW-33-No-ar.dc.html', 'NGW-33 Aprovado · "está no ar" (uma vez) e aparecer na busca',
        desk10(start_page(ready=True), 'start', draft=True, decide=0, overlay=approved), 1280, 800, CSS)

    returned = desk10(start_page(returned=True), 'start', draft=True, decide=0, count='1 falta')
    doc('V2-NGW-33-Devolvido.dc.html', 'NGW-33 Devolvido · o motivo da Horélia no alto e a lista de novo', returned, 1280, 800, CSS)

    other = (f'<div class="ph-b" style="padding-top:48px;">{state("O salão ainda não está no ar", "A dona está terminando o cadastro. Quando a Horélia aprovar, a agenda aparece aqui.", "hourglass")}</div>')
    doc('V2-NGW-33-Equipe.dc.html', 'NGW-33 Rascunho visto pela gerência e pela profissional',
        desk10(other, 'registration', role='gerencia', decide=0, nav='agenda', sidebar=False), 1280, 800, CSS)

    rows = ''.join(step_row(s, t, sub, h) for s, t, sub, h in REQ[:5])
    content = (f'<div class="col" style="padding:12px 16px 0;gap:10px;"><h1 class="pf t22">Primeiros passos</h1>{progress(4, 7)}'
               f'<span class="th8">Obrigatórios</span><div class="grp">{rows}</div></div>')
    bottom = (f'<div class="pbar"><span class="btn pri locked" style="width:100%;" aria-disabled="true">Enviar para a Horélia analisar</span>'
              f'<span class="cap mut" style="text-align:center;">Faltam 3: endereço, capa e cor.</span></div>')
    doc('V2-NGW-33-Primeiros-passos-celular.dc.html', 'NGW-33 Primeiros passos · celular', phone10(content, 'salon', bottom=bottom), 390, 844, CSS)


# ----------------------------------------------------------------------- NGW-34
def reg_form(ro=False, saving=False, approved=False):
    lk = ' locked' if saving else ''
    if ro:
        body = (f'<section class="sec"><h2 class="hl">O salão</h2><div style="margin-top:8px;">'
                + kv([('Nome', 'Studio Bela Flor'), ('Endereço', 'Rua das Acácias, 120 · Centro, Santo Antônio da Platina (PR)'), ('WhatsApp de atendimento', '(43) 99901-2233')])
                + '</div></section>' + note('O documento e o e-mail de contato com a Horélia são só da dona.', 'info', 'lock', style='margin-top:12px;'))
        return body
    srch = ''
    if approved:
        srch = (f'<section class="sec" style="margin-top:16px;"><div class="row" role="switch" aria-checked="true" style="gap:14px;"><span class="col grow">'
                f'<span class="b16 sb">Aparecer na busca</span><span class="cap mut">Desligado, o salão some da busca e continua abrindo por quem tem o link.</span></span>{switch(True)}</div></section>')
    return (f'<div class="{lk.strip()}"><section class="sec"><h2 class="hl">O salão</h2><div class="grid3" style="margin-top:16px;grid-template-columns:repeat(3,minmax(0,1fr));">'
            f'{field("Nome do salão", "Studio Bela Flor")}{select("Tipo", "Salão de beleza")}'
            f'{field("CPF ou CNPJ", "12.345.678/0001-90", hint="Sem CNPJ, o seu CPF. Só você vê.")}{field("WhatsApp", "(43) 99901-2233", icon="chat")}'
            f'{field("E-mail para a Horélia", "contato@belaflor.com.br", hint="Só você e a Horélia veem.")}{select("Fuso", "Horário de Brasília")}</div></section>'
            f'<section class="sec" style="margin-top:16px;"><h2 class="hl">Endereço</h2><div class="grid2" style="margin-top:16px;grid-template-columns:minmax(0,2fr) minmax(0,1fr) minmax(0,1.4fr) minmax(0,1.2fr);">'
            f'{field("Rua", "Rua das Acácias")}{field("Número", "120", state="focus")}{field("Bairro", "Centro")}{field("CEP", "86430-000")}</div>'
            f'<div class="mapoff" style="margin-top:14px;">{ico("pin", 24, "#6B3B52")}<div class="col grow"><span class="b14 sb">A Horélia confere o ponto no mapa para você</span>'
            f'<span class="cap mut">Na análise, a Horélia marca a porta do salão. É por ele que a busca mede a distância.</span></div></div></section>'
            f'<section class="sec" style="margin-top:16px;"><h2 class="hl">Endereço na web</h2><div style="margin-top:12px;">'
            f'{field("Final do link do salão", "studio-bela-flor", hint="Sugerido a partir do nome. Dá para trocar.", icon="globe")}</div></section>{srch}</div>')


def ngw34():
    act = btn('Salvar', 'pri', sm=True)
    head = page_head('Dados do salão', act, 'O que as clientes veem e o que só a Horélia vê')
    page = head + f'<div class="ph-b" style="overflow:hidden;"><div class="row" style="gap:24px;align-items:flex-start;"><div class="col grow">{reg_form()}</div>' \
        f'<aside class="col" style="width:260px;flex:none;gap:12px;"><section class="card" style="padding:20px;"><h2 class="hl" style="font-size:16px;line-height:22px;">Quem vê o quê</h2>' \
        f'<ul style="list-style:none;margin:10px 0 0;padding:0;display:flex;flex-direction:column;gap:8px;">' \
        f'<li class="row" style="gap:10px;">{ico("eye", 18, "#6B3B52")}<span class="b14">As clientes: nome, endereço e WhatsApp.</span></li>' \
        f'<li class="row" style="gap:10px;">{ico("lock", 18, "#6B3B52")}<span class="b14">Só você e a Horélia: documento e e-mail de contato.</span></li>' \
        f'<li class="row" style="gap:10px;">{ico("history", 18, "#6B3B52")}<span class="b14">Mudar o documento fica no histórico, com o número escondido.</span></li></ul></section></aside></div></div>'
    doc('V2-NGW-34-Dados.dc.html', 'NGW-34 Dados do salão · dona editando, mapa desligado (P1-A)', desk10(page, 'registration', draft=True, decide=0, count='3 faltam'), 1280, 800, CSS)

    saving = card(f'<div class="locked">{field("CPF ou CNPJ", "12.345.678/0001-90")}</div><div class="row" style="margin-top:12px;">{spin_btn("Salvando")}</div>'
                  '<p class="cap mut" style="margin:8px 0 0;">Campos travados até a resposta.</p>')
    bad_doc = card(field('CPF ou CNPJ', '123.456.789-00', state='bad', err='Este CPF não é válido. Confira os números.') + '<p class="cap mut" style="margin:8px 0 0;">O que você digitou continua no campo.</p>')
    slug = card(field("Final do link do salão", 'bela-flor', state='bad', err='Este endereço já é de outro salão.', icon='globe')
                + f'<div class="row" style="gap:8px;margin-top:10px;flex-wrap:wrap;"><span class="cap mut">Que tal:</span><a class="chip" href="#">studio-bela-flor</a><a class="chip" href="#">bela-flor-platina</a></div>')
    reserved = card(field("Final do link do salão", 'negocios', state='bad', err='Esta palavra é reservada da Horélia. Escolha outra.', icon='globe'))
    home = card(note('<strong>Atendimento em domicílio.</strong> Antes de agendar, a cliente vê só o bairro e a cidade. O endereço completo aparece depois que ela marca.', 'info', 'home'))
    ro = card(''.join(f'<div class="col" style="padding:8px 0;{"border-top:1px solid #EBDDDC;" if i else ""}"><span class="cap mut">{k}</span><span class="b14 sb">{v}</span></div>'
                      for i, (k, v) in enumerate([('Nome', 'Studio Bela Flor'), ('Endereço', 'Rua das Acácias, 120 · Centro'), ('WhatsApp de atendimento', '(43) 99901-2233')]))
              + f'<div style="margin-top:8px;">{ro_badge()}</div>' + note('O documento e o e-mail de contato são só da dona.', 'info', 'lock', style='margin-top:10px;'))
    pro = card(f'<div class="row" style="gap:10px;">{ico("lock", 24, "#6B3B52")}<span class="pf t18">Esta tela é só da dona</span></div>'
               f'<p class="b14" style="margin:8px 0 0;">Aberta por link, ela leva de volta para a agenda.</p><div class="row" style="margin-top:12px;">{btn("Ir para a agenda", "pri", sm=True)}</div>')
    approved = card(f'<div class="row" role="switch" aria-checked="true" style="gap:14px;"><span class="col grow"><span class="b14 sb">Aparecer na busca</span>'
                    f'<span class="cap mut">Desligado, o salão abre só por quem tem o link.</span></span>{switch(True)}</div>'
                    + note('Salão no ar: cada mudança vale para as clientes assim que você salva.', 'info', style='margin-top:12px;'))
    saved = card(toast('Dados salvos.') + '<p class="cap mut" style="margin:10px 0 0;">Na lista de primeiros passos, os itens aparecem prontos conforme o banco.</p>')
    loading = card(f'{sk("40%", 12)}<div style="height:10px;"></div>{sk("100%", 52, 14)}<div style="height:12px;"></div>{sk("40%", 12)}<div style="height:10px;"></div>{sk("100%", 52, 14)}')
    error = card(note('<strong>Não deu para salvar.</strong> O que você digitou continua aqui. Tente de novo.', 'err') + f'<div class="row" style="margin-top:12px;">{btn("Tentar de novo", "pri", sm=True)}</div>')
    body = (f'<div class="col" style="gap:12px;">{labeled("Salvando (trava)", saving)}{labeled("Documento inválido", bad_doc)}{labeled("Salvo", saved)}</div>'
            + f'<div class="col" style="gap:12px;">{labeled("Endereço na web já usado", slug)}{labeled("Palavra reservada", reserved)}{labeled("Erro ao salvar", error)}</div>'
            + f'<div class="col" style="gap:12px;">{labeled("Atendimento em domicílio", home)}{labeled("Salão no ar: aparecer na busca", approved)}{labeled("Carregando", loading)}</div>'
            + f'<div class="col" style="gap:12px;">{labeled("Gerência: só lê nome, endereço e WhatsApp", ro)}{labeled("Profissional", pro)}</div>')
    doc('V2-NGW-34-Estados.dc.html', 'NGW-34 Dados do salão · estados', sheet(body, cols='repeat(4,minmax(0,1fr))', style='gap:16px 20px;'), 1280, 800, CSS)

    content = (f'<div class="col" style="padding:12px 16px 0;gap:12px;"><h1 class="pf t22">Dados do salão</h1>'
               f'{field("Nome do salão", "Studio Bela Flor")}{field("CPF ou CNPJ", "12.345.678/0001-90", hint="Sem CNPJ, use o seu CPF. Só você vê.")}'
               f'{field("WhatsApp de atendimento", "(43) 99901-2233")}{field("Rua e número", "Rua das Acácias, 120", state="focus")}'
               f'<div class="mapoff">{ico("pin", 22, "#6B3B52")}<span class="b14 sb">A Horélia confere o ponto no mapa para você</span></div></div>')
    doc('V2-NGW-34-Dados-celular.dc.html', 'NGW-34 Dados do salão · celular', phone10(content, 'salon', bottom=f'<div class="pbar">{btn("Salvar", "pri", style="width:100%;")}</div>'), 390, 844, CSS)
