from common import *
from s08_16 import seg

NOTES = {
    '14': 'Identidade: logo, capa, uma cor, frase (até 80) e iniciais, mais descrição, Instagram, comodidades e formas de pagamento. A prévia mostra o topo do perfil e o cartão do agendamento como a cliente vê: a cor só em detalhes (anel do logo, filete do cartão, frase na aba Sobre), nunca em faixa, botão ou área grande. Cor sem leitura: a tela sugere o tom mais escuro que passa, sempre com o código escrito. Aparece para a cliente assim que salva; a Horélia modera depois (escolha 5).',
    '15': 'Fotos: galeria (até 12), foto de cada serviço (1), foto e portfólio de cada profissional (até 30, com título, rótulo e serviço que ela faz). Toda foto pede a descrição para leitor de tela e a declaração "Tenho autorização de quem aparece nesta foto"; sem ela, não publica. Arquivo de até 15 MB, em JPEG, PNG, WebP ou HEIC. Foto tirada do ar pela Horélia fica marcada com o motivo; a cliente não vê.',
    '17': 'Para decidir (escolha P1-B, recomendada): os horários futuros que ficaram com marca depois de uma mudança (profissional desativada, fora da jornada, serviço indisponível, não faz mais este serviço), com "Manter" e "Cancelar com aviso". Manter tira da lista e a marca continua na agenda. O número aparece no topo, ao lado de Avaliações. Com a P1-A, esta tela não existe e a dona procura as marcas na agenda, dia a dia.',
}

TABS_ID = lambda on: seg(['Identidade', 'Fotos'], on).replace('role="radiogroup"', 'role="tablist" aria-label="Identidade e fotos"').replace('role="radio"', 'role="tab"').replace('aria-checked', 'aria-selected')

SWATCHES = ['#5E7A64', '#8B5E83', '#A8566F', '#7A6A3A', '#3F6E80', '#9A5B3C', '#6D5BA5', '#4E4A4F']


def swatch_row(on='#5E7A64', custom=None, gap=12):
    sw = ''.join(f'<span class="sw-c{" on" if c == on else ""}" role="radio" aria-checked="{"true" if c == on else "false"}" aria-label="Cor {c}" style="background:{c};"></span>' for c in SWATCHES)
    if custom:
        sw += f'<span class="sw-c on" role="radio" aria-checked="true" aria-label="Cor {custom}" style="background:{custom};"></span>'
    return f'<div class="row" style="gap:{gap}px;flex-wrap:wrap;" role="radiogroup" aria-label="Cor do salão">{sw}</div>'


def profile_preview(color=ACC, name='Studio Bela Flor', tagline='Beleza que floresce no seu tempo', logo_ini='BF', cover=True, w=None, h=176):
    cv = (f'<img src="{src("cover")}" alt="">' if cover else f'<div style="width:100%;height:100%;background:linear-gradient(180deg,#FAD8E2,#F8F5F2);"></div>')
    txt_color = '#FFFFFF' if cover else '#6B3B52'
    tl_color = 'rgba(255,255,255,.92)' if cover else '#7A5A67'
    shade = '<div class="shade"></div>' if cover else ''
    return (f'<div style="border-radius:20px;overflow:hidden;background:#F8F5F2;border:1px solid #EBDDDC;">'
            f'<div class="cover" style="height:{h}px;">{cv}{shade}<div style="position:absolute;left:16px;right:16px;bottom:14px;display:flex;align-items:center;gap:12px;">'
            f'<span class="logo" style="width:52px;height:52px;background:#FFFFFF;border:3px solid {color};color:{color};font-size:18px;">{logo_ini}</span>'
            f'<div class="col"><span class="pf" style="color:{txt_color};font-size:22px;line-height:28px;">{name}</span>'
            f'<span class="cap" style="color:{tl_color};">{tagline}</span></div></div></div>'
            f'<div class="row" style="gap:10px;padding:12px 16px;"><span class="tag ok">Aberto · fecha às 19:00</span><span class="cap mut">4,9 · 128 avaliações</span></div></div>')


def appt_card_preview(color=ACC):
    return (f'<div class="card" style="overflow:hidden;border:1px solid #EBDDDC;box-shadow:none;"><div class="fil" style="background:{color};border-radius:0;"></div>'
            f'<div class="row" style="gap:12px;padding:14px 16px;"><span class="logo" style="width:36px;height:36px;border-color:{color};color:{color};font-size:13px;">BF</span>'
            f'<div class="col grow"><span class="pf t18">Studio Bela Flor</span><span class="cap mut">Sex, 12/12 · 10:30 · Escova modelada com Ana Paula</span></div></div></div>')


def identity_head(on='Identidade', ro=False):
    right = (ro_badge() if ro else '') + TABS_ID(on)
    return page_head('Identidade e fotos', right)


def identity_left(color_note=False, ro=False):
    lk = ' locked' if ro else ''
    return (f'<section class="sec{lk}"><h2 class="hl">Marca do salão</h2>'
            f'<div class="grid2" style="margin-top:16px;align-items:start;"><div class="fl"><span class="lb">Logo</span><div class="row" style="gap:12px;">'
            f'<span class="logo" style="width:64px;height:64px;background:#FFFFFF;border:3px solid {ACC};color:{ACC};font-size:22px;">BF</span>'
            f'<div class="col"><a class="lk" href="V2-NGW-15-Enviar.dc.html" style="padding-left:0;">{ico("upload", 18)}Enviar logo</a><span class="cap mut">Sem logo, a cliente vê as iniciais.</span></div></div></div>'
            f'<div class="fl"><span class="lb">Capa</span><div class="row" style="gap:12px;"><img src="{src("cover")}" alt="Capa atual: fachada do salão" style="width:112px;height:64px;border-radius:12px;object-fit:cover;display:block;">'
            f'<div class="col"><a class="lk" href="V2-NGW-15-Enviar.dc.html" style="padding-left:0;">{ico("upload", 18)}Trocar capa</a><span class="cap mut">Horizontal, até 15 MB.</span></div></div></div></div>'
            f'<div class="fl" style="margin-top:20px;"><span class="lb">Cor do salão</span>{swatch_row()}'
            f'<div class="row" style="gap:12px;margin-top:4px;"><div class="inp" style="width:180px;"><span class="sw-c" style="width:20px;height:20px;background:{ACC};"></span><span class="grow">#5E7A64</span></div>'
            f'<span class="cap mut">Aparece só em detalhes. Botões e seleção continuam da Horélia.</span></div></div>'
            f'<div class="grid2" style="margin-top:20px;grid-template-columns:1fr 160px;">{field("Frase do salão", "Beleza que floresce no seu tempo", counter="32/80", state="focus")}'
            f'{field("Iniciais", "BF", counter="2/3")}</div></section>')


def identity_right():
    return (f'<section class="sec" style="padding:20px;"><h2 class="hl" style="font-size:16px;line-height:22px;">Como a cliente vê</h2>'
            f'<p class="cap mut" style="margin:4px 0 12px;">Topo do perfil</p>{profile_preview()}'
            f'<p class="cap mut" style="margin:16px 0 8px;">Cartão do agendamento</p>{appt_card_preview()}</section>')


def bar():
    return (f'<div class="actbar"><span class="cap mut grow">{ico("edit", 16, style="display:inline-block;vertical-align:-3px;margin-right:6px;")}Mudanças não salvas · aparecem para a cliente assim que você salvar</span>'
            f'{btn("Descartar mudanças", "txt", sm=True)}{btn("Salvar", "pri", sm=True)}</div>')


def cols(left, right, w=400):
    return (f'<div class="ph-b"><div class="row" style="gap:24px;align-items:flex-start;"><div class="col grow">{left}</div>'
            f'<div class="col" style="width:{w}px;flex:none;">{right}</div></div></div>')


# ----------------------------------------------------------------------- NGW-14
def ngw14():
    doc('V2-NGW-14-Identidade.dc.html', 'NGW-14 Identidade · marca do salão e prévia',
        desk(identity_head() + cols(identity_left(), identity_right()) + bar(), side='identity'), 1280, 800)

    def chipset(items):
        return '<div class="row" style="gap:8px;flex-wrap:wrap;">' + ''.join(
            f'<span class="chip{" on" if o else ""}" role="checkbox" aria-checked="{"true" if o else "false"}">{ico("check", 16) if o else ""}{t}</span>' for t, o in items) + '</div>'
    left = (f'<section class="sec"><h2 class="hl">Perfil público</h2>'
            f'<div class="fl" style="margin-top:16px;"><span class="lb">Descrição</span><div class="area" style="min-height:96px;">Salão de bairro com atendimento sem pressa. Cabelo, unhas, sobrancelhas e cílios, com produtos veganos.</div>'
            f'<div class="hint"><span>Aparece na aba Sobre.</span><span>106/300</span></div></div>'
            f'<div style="margin-top:12px;">{field("Instagram", "<span class=mut>@</span>studiobelaflor", hint="Só o nome do perfil, sem o link.")}</div>'
            f'<div class="fl" style="margin-top:16px;"><span class="lb">Comodidades</span>{chipset([("Wi-Fi", True), ("Café", True), ("Estacionamento", False), ("Acessível", True), ("Espaço para crianças", False), ("Sala reservada", True)])}</div>'
            f'<div class="fl" style="margin-top:16px;"><span class="lb">Pagamento no salão</span>{chipset([("Pix", True), ("Cartão", True), ("Dinheiro", True)])}'
            f'<div class="hint"><span>A cliente paga no salão. A Horélia não cobra nada dela.</span></div></div></section>')
    right = (f'<section class="sec" style="padding:20px;"><h2 class="hl" style="font-size:16px;line-height:22px;">Como a cliente vê</h2><p class="cap mut" style="margin:4px 0 12px;">Aba Sobre</p>'
             f'<div class="card" style="padding:16px;border:1px solid #EBDDDC;box-shadow:none;"><p class="pf t18" style="color:{ACC};">"Beleza que floresce no seu tempo"</p>'
             f'<p class="b14" style="margin:8px 0 0;">Salão de bairro com atendimento sem pressa. Cabelo, unhas, sobrancelhas e cílios, com produtos veganos.</p>'
             f'<div class="sepl" style="margin:12px 0;"></div><span class="b14 sb">Comodidades</span>'
             f'<ul style="list-style:none;margin:6px 0 0;padding:0;display:grid;grid-template-columns:1fr 1fr;gap:6px;" class="b14">'
             f'<li class="row" style="gap:6px;">{ico("wifi", 16, "#6B3B52")}Wi-Fi</li><li class="row" style="gap:6px;">{ico("check", 16, "#6B3B52")}Café</li>'
             f'<li class="row" style="gap:6px;">{ico("check", 16, "#6B3B52")}Acessível</li><li class="row" style="gap:6px;">{ico("check", 16, "#6B3B52")}Sala reservada</li></ul>'
             f'<div class="sepl" style="margin:12px 0;"></div><span class="b14 sb">Pagamento no salão</span><p class="b14" style="margin:4px 0 0;">Pix, cartão e dinheiro</p>'
             f'<a class="lk" href="#" style="padding:0;margin-top:4px;">{ico("instagram", 18)}@studiobelaflor</a></div></section>')
    doc('V2-NGW-14-Perfil-publico.dc.html', 'NGW-14 Identidade · rolando: perfil público',
        desk(identity_head() + cols(left, right) + bar(), side='identity'), 1280, 800)

    # color without contrast + uploading + no logo
    bad = '#F2B8C6'
    good = '#A8566F'

    def mini(color, label, kind):
        return (f'<div class="col" style="gap:8px;flex:1;"><div class="row" style="gap:8px;"><span class="b14 sb">{color}</span>{tag(label, kind)}</div>'
                f'<div class="card" style="padding:12px;border:1px solid #EBDDDC;box-shadow:none;"><div class="row" style="gap:10px;">'
                f'<span class="logo" style="width:40px;height:40px;background:#FFFFFF;border:3px solid {color};color:{color};font-size:14px;">BF</span>'
                f'<span class="pf t18" style="color:{color};">Beleza que floresce</span></div><div class="fil" style="background:{color};margin-top:12px;"></div></div></div>')
    colorcard = (f'<div class="card" style="padding:20px;"><div class="fl"><span class="lb">Cor do salão</span>{swatch_row(on=None, custom=bad)}'
                 f'<div class="inp bad" style="width:180px;margin-top:4px;"><span class="sw-c" style="width:20px;height:20px;background:{bad};"></span><span class="grow">{bad}</span></div></div>'
                 f'{note(f"<strong>Esta cor não dá leitura.</strong> Sugerimos {good}, um tom mais escuro.", "warn", style="margin-top:12px;")}'
                 f'<div class="row" style="gap:16px;margin-top:12px;align-items:stretch;">{mini(bad, "Sem leitura", "err")}{mini(good, "Passa", "ok")}</div>'
                 f'<div class="row" style="gap:12px;margin-top:16px;">{btn(f"Usar {good}", "pri", sm=True)}{btn("Escolher outra cor", "txt", sm=True)}</div></div>')
    uploading = (f'<div class="card" style="padding:20px;"><div class="fl"><span class="lb">Capa</span><div class="row" style="gap:12px;">'
                 f'<div class="ptile" style="width:112px;height:64px;"><img src="{src("esp1")}" alt="" style="opacity:.6;"></div>'
                 f'<div class="col grow" style="gap:6px;"><span class="b14">Enviando... 62%</span><div class="prog" role="progressbar" aria-valuenow="62" aria-valuemin="0" aria-valuemax="100"><i style="width:62%;"></i></div></div>'
                 f'{btn("Cancelar", "txt", sm=True)}</div></div>'
                 f'<div class="sepl" style="margin:16px 0;"></div><div class="fl"><span class="lb">Logo</span>'
                 f'{note("<strong>Não deu para enviar o logo.</strong> Confira a internet. O resto do que você preencheu continua aqui.", "err", icon="wifi-off")}'
                 f'<div style="margin-top:8px;">{btn("Tentar de novo", "out", "retry", sm=True)}</div></div></div>')
    nologo = (f'<div class="card" style="padding:16px;">{profile_preview(cover=False, h=116)}<p class="cap mut" style="margin:8px 0 0;">Sem capa, um fundo rosado suave; sem logo, as iniciais.</p></div>')
    ro = (f'<div class="card" style="padding:20px;"><div class="row" style="gap:8px;">{ro_badge()}<span class="cap mut">Só a dona muda a identidade.</span></div>'
          f'<div style="margin-top:12px;">{appt_card_preview()}</div></div>')
    body = (f'<section class="col" style="grid-column:span 2;"><h2 class="sheetlbl">Cor sem leitura: o tom sugerido, com o código escrito</h2>{colorcard}</section>'
            + labeled('Enviando foto e falha', uploading) + labeled('Sem logo e sem capa', nologo) + labeled('Só consulta', ro)
            + labeled('Carregando', f'<div class="card" style="padding:20px;display:flex;flex-direction:column;gap:12px;">{sk("100%", 120, 16)}{sk("60%", 14)}{sk("100%", 52, 14)}</div>'))
    doc('V2-NGW-14-Estados.dc.html', 'NGW-14 Identidade · cor sem leitura, envio e estados',
        sheet(body, style='grid-template-rows:auto auto;'), 1280, 800)

    content = (f'<div class="col" style="padding:12px 20px 0;gap:14px;"><h1 class="pf t22">Identidade</h1>{profile_preview()}'
               f'<div class="fl"><span class="lb">Cor do salão</span>{swatch_row(gap=7)}<div class="inp" style="width:180px;"><span class="sw-c" style="width:20px;height:20px;background:{ACC};"></span><span class="grow">#5E7A64</span></div></div>'
               f'{field("Frase do salão", "Beleza que floresce no seu tempo", counter="32/80")}</div>')
    bottom = f'<div class="pbar">{btn("Salvar", "pri", style="width:100%;")}</div>'
    doc('V2-NGW-14-Identidade-celular.dc.html', 'NGW-14 Identidade · celular',
        phone(content, top=phone_inner_top('', 'Voltar para Salão'), bottom=bottom), 390, 844)


# ----------------------------------------------------------------------- NGW-15
GALLERY = [('esp1', 'Bancada de manicure com luz natural'), ('esp2', 'Salão com espelhos iluminados'), ('esp3', 'Lavatório e espelhos em arco'),
           ('cover', 'Salão visto da entrada'), ('mani', 'Manicure em gel finalizada'), ('esc', 'Escova modelada em cabelo castanho'),
           ('along', 'Unhas em gel nude'), ('prog', 'Cabelo liso depois da progressiva')]


def tile(key, cap, w=220, h=150, down=False):
    d = ' down' if down else ''
    extra = ''
    if down:
        extra = f'<span class="tag err" style="position:absolute;left:8px;top:8px;">{ico("ban", 14)}Tirada do ar</span>'
    return (f'<figure class="ptile{d}" style="width:{w}px;height:{h}px;margin:0;"><img src="{src(key)}" alt="{cap}">{extra}'
            f'<figcaption class="cap2">{cap}</figcaption>'
            f'<a class="icb" href="#" aria-label="Ações da foto: {cap}" style="position:absolute;right:0;top:0;color:#FFFFFF;"><span style="width:32px;height:32px;border-radius:50%;background:rgba(69,36,58,.56);display:flex;align-items:center;justify-content:center;">{ico("dots", 20)}</span></a></figure>')


def photos_tabs(on='Galeria'):
    items = [('Galeria', '8/12'), ('Serviços', '6/9 com foto'), ('Portfólio', '27 fotos')]
    return '<div class="row" style="gap:8px;margin-bottom:16px;">' + ''.join(
        f'<span class="chip{" on" if t == on else ""}" role="tab" aria-selected="{"true" if t == on else "false"}">{t}<span style="font-weight:500;opacity:.9;">· {n}</span></span>' for t, n in items) + '</div>'


def gallery_grid(w=220, h=150, with_down=True, add=True, n=8, cols_n=4):
    tiles = [tile(k, c, w, h, down=(with_down and i == 3)) for i, (k, c) in enumerate(GALLERY[:n])]
    if add:
        tiles.append(f'<a class="addt" href="V2-NGW-15-Enviar.dc.html" style="width:{w}px;height:{h}px;">{ico("plus", 28)}Adicionar foto<span class="cap mut" style="font-weight:500;">4 vagas</span></a>')
    return f'<div style="display:grid;grid-template-columns:repeat({cols_n},{w}px);gap:16px;">{"".join(tiles)}</div>'


def ngw15():
    down_note = note('<strong>Tirada do ar pela Horélia:</strong> aparece o rosto de uma cliente que não autorizou a foto. A cliente do app não vê esta foto.', 'err', icon='ban', style='margin-bottom:16px;')
    body = (f'<div class="ph-b">{photos_tabs()}{down_note}{gallery_grid()}'
            f'<p class="cap mut" style="margin:12px 0 0;">Arraste para mudar a ordem, ou use "Mover" no menu de cada foto. A primeira abre a galeria do perfil.</p></div>')
    doc('V2-NGW-15-Fotos.dc.html', 'NGW-15 Fotos · galeria, com uma foto tirada do ar',
        desk(identity_head('Fotos') + body, side='identity'), 1280, 800)

    # upload pane
    pane = (f'<aside class="pane" aria-labelledby="up"><div class="pane-h"><h2 class="hl grow" id="up" style="font-size:16px;">Nova foto da galeria</h2>'
            f'<a class="icb" href="#" aria-label="Fechar">{ico("close", 24)}</a></div><div class="pane-b">'
            f'<img src="{src("estetica")}" alt="Prévia da foto escolhida" style="width:100%;height:190px;object-fit:cover;border-radius:16px;display:block;">'
            f'<div class="row" style="gap:4px;margin-top:4px;"><span class="cap mut grow">sala-estetica.jpg · 3,2 MB</span><a class="lk" href="#">Trocar arquivo</a></div>'
            f'<div style="margin-top:8px;">{field("Descrição para leitor de tela", "Sala de estética com luz suave", hint="Diga o que aparece na foto.")}</div>'
            f'<div class="row" role="checkbox" aria-checked="false" style="gap:12px;margin-top:16px;align-items:flex-start;min-height:48px;">{checkbox(False)}'
            f'<span class="b14"><span class="sb">Tenho autorização de quem aparece nesta foto</span><br><span class="mut">Vale também para fotos sem pessoas, como a do espaço.</span></span></div></div>'
            f'<div class="pane-f"><span class="cap mut" style="text-align:center;">Marque a autorização para publicar.</span><span class="btn pri" aria-disabled="true" style="background:#EBDDDC;color:#7A5A67;box-shadow:none;">Publicar foto</span></div></aside>')
    body = f'<div class="ph-b" style="padding-right:432px;">{photos_tabs()}{gallery_grid(w=180, h=124, with_down=False, cols_n=3, n=8)}</div>'
    doc('V2-NGW-15-Enviar.dc.html', 'NGW-15 Fotos · nova foto, sem a autorização marcada',
        desk(identity_head('Fotos') + body, side='identity', overlay=pane), 1280, 800)

    # portfolio
    staff = '<div class="row" style="gap:8px;margin-bottom:16px;">' + ''.join(
        f'<span class="chip{" on" if n == "Ana Paula" else ""}" role="radio" aria-checked="{"true" if n == "Ana Paula" else "false"}">'
        f'<img class="ph" src="{src(k)}" alt="" style="width:24px;height:24px;margin-left:-8px;">{n}<span style="font-weight:500;">· {c}/30</span></span>'
        for k, n, c in [('ana', 'Ana Paula', 14), ('bianca', 'Bianca', 8), ('carla', 'Carla', 5)]) + '</div>'
    ptiles = ''.join(tile(k, c, 180, 124) for k, c in [('pa1', 'Coloração · Morena iluminada'), ('pa2', 'Corte · Cachos definidos'), ('pa3', 'Escova · Ondas para festa'),
                                                       ('pa4', 'Coloração · Ruivo cobre'), ('pa5', 'Corte · Long bob'), ('pa6', 'Coloração · Mechas suaves')])
    pane = (f'<aside class="pane" aria-labelledby="pf"><div class="pane-h"><h2 class="hl grow" id="pf" style="font-size:16px;">Foto do portfólio</h2>'
            f'<a class="icb" href="#" aria-label="Fechar">{ico("close", 24)}</a></div><div class="pane-b">'
            f'<img src="{src("pa1")}" alt="Prévia: morena iluminada" style="width:100%;height:150px;object-fit:cover;border-radius:16px;display:block;">'
            f'<div style="margin-top:12px;">{field("Título", "Morena iluminada", counter="16/40")}</div>'
            f'<div class="grid2" style="gap:12px;margin-top:12px;">{select("Serviço", "Coloração")}{field("Rótulo (opcional)", "Antes e depois", counter="14/16")}</div>'
            f'<p class="cap mut" style="margin:6px 0 0;">Só aparecem os serviços que Ana Paula faz.</p>'
            f'<div style="margin-top:12px;">{field("Descrição para leitor de tela", "Cabelo castanho com mechas douradas")}</div>'
            f'<div class="row" style="gap:10px;margin-top:12px;">{ico("shield", 18, "#2F6B4F")}<span class="cap mut">Autorização declarada em 02/12/2026</span></div></div>'
            f'<div class="pane-f">{btn("Salvar", "pri")}{btn("Apagar foto", "txt", "trash", style="color:#A3262E;height:44px;")}</div></aside>')
    body = f'<div class="ph-b" style="padding-right:432px;">{photos_tabs("Portfólio")}{staff}<div style="display:grid;grid-template-columns:repeat(3,180px);gap:16px;">{ptiles}</div></div>'
    doc('V2-NGW-15-Portfolio.dc.html', 'NGW-15 Fotos · portfólio de uma profissional',
        desk(identity_head('Fotos') + body, side='identity', overlay=pane), 1280, 800)

    # states
    loading = f'<div class="card" style="padding:20px;"><div style="display:grid;grid-template-columns:1fr 1fr;gap:12px;">{"".join(sk("100%", 96, 16) for _ in range(4))}</div></div>'
    empty = f'<div class="card" style="padding:24px 20px;">{state("Sua galeria ainda está vazia", "Mostre o espaço do salão. A cliente vê as fotos na aba Sobre.", "image", btn("Adicionar foto", "pri", "plus", sm=True))}</div>'
    sending = (f'<div class="card" style="padding:20px;"><div class="row" style="gap:12px;"><div class="ptile" style="width:88px;height:66px;"><img src="{src("esp3")}" alt="" style="opacity:.6;"></div>'
               f'<div class="col grow" style="gap:6px;"><span class="b14">Enviando... 62%</span><div class="prog" role="progressbar" aria-valuenow="62" aria-valuemin="0" aria-valuemax="100"><i style="width:62%;"></i></div></div>{btn("Cancelar", "txt", sm=True)}</div>'
               f'<div class="row" style="gap:12px;margin-top:16px;"><div class="ptile" style="width:88px;height:66px;"><img src="{src("esp1")}" alt="" style="opacity:.6;"></div>'
               f'<div class="col grow" style="gap:4px;"><span class="err-t">{ico("warn", 14)}Não deu para enviar. A foto continua escolhida.</span>{btn("Tentar de novo", "out", "retry", sm=True, style="align-self:flex-start;")}</div></div></div>')
    refusals = (f'<div class="card" style="padding:20px;display:flex;flex-direction:column;gap:10px;">'
                f'{note("<strong>Este arquivo não é uma foto aceita.</strong> Use JPEG, PNG, WebP ou HEIC.", "err")}'
                f'{note("<strong>A foto tem 22 MB.</strong> O limite é 15 MB.", "err")}'
                f'{note("<strong>A galeria já tem 12 fotos.</strong> Apague uma para adicionar outra.", "warn")}</div>')
    service = (f'<div class="card" style="padding:4px 20px;">' + ''.join(
        f'<div class="row" style="gap:12px;min-height:64px;border-top:{"0" if i == 0 else "1px solid #EBDDDC"};">'
        f'{"<img class=th src=" + src(k) + " alt=>" if k else "<span class=\"th ni\">" + ico("image", 22) + "</span>"}'
        f'<span class="col grow"><span class="b14 sb">{n}</span><span class="cap mut">{"1 de 1" if k else "Sem foto: a cliente vê a imagem da categoria"}</span></span>'
        f'{btn("Trocar" if k else "Adicionar", "txt", sm=True)}</div>' for i, (k, n) in enumerate([("esc", "Escova modelada"), (None, "Hidratação profunda"), ("mani", "Manicure em gel")])) + '</div>')
    offline = f'<div class="card" style="padding:24px 20px;">{state("Você está sem conexão", "As fotos aparecem assim que a internet voltar.", "wifi-off", btn("Tentar de novo", "pri", sm=True))}</div>'
    doc('V2-NGW-15-Estados.dc.html', 'NGW-15 Fotos · estados, envio e recusas',
        sheet(labeled('Carregando', loading) + labeled('Vazio', empty) + labeled('Enviando e falha', sending)
              + labeled('Recusas (formato, tamanho, limite)', refusals) + labeled('Fotos dos serviços', service) + labeled('Sem internet', offline)), 1280, 800)

    content = (f'<div class="col" style="padding:12px 20px 0;"><h1 class="pf t22">Galeria</h1><span class="cap mut">8 de 12 fotos</span>'
               f'<div style="margin-top:12px;">{gallery_grid(w=167, h=120, with_down=True, add=True, n=5, cols_n=2)}</div></div>')
    bottom = f'<div class="pbar">{btn("Adicionar foto", "pri", "plus", style="width:100%;")}</div>'
    doc('V2-NGW-15-Fotos-celular.dc.html', 'NGW-15 Fotos · galeria no celular',
        phone(content, top=phone_inner_top('', 'Voltar para Identidade e fotos'), bottom=bottom), 390, 844)


# ----------------------------------------------------------------------- NGW-17
DECIDE = [
    ('Seg, 08/12', [('10:00', 'Fernanda Lima', 'Extensão de cílios', 'Juliana', 'Profissional desativada'),
                    ('15:30', 'Renata Alves', 'Lash lifting', 'Juliana', 'Profissional desativada')]),
    ('Ter, 09/12', [('09:00', 'Paula Ramos', 'Escova modelada', 'Ana Paula', 'Serviço indisponível'),
                    ('11:00', 'Aline Duarte', 'Coloração', 'Ana Paula', 'Não faz mais este serviço')]),
    ('Sáb, 13/12', [('15:00', 'Maria Souza', 'Coloração', 'Ana Paula', 'Fora da jornada'),
                    ('16:30', 'Sônia Mendes', 'Lash lifting', 'Carla', 'Fora da jornada'),
                    ('17:00', 'Gabriela Reis', 'Extensão de cílios', 'Juliana', 'Profissional desativada')]),
]


def decide_row(t, client, svc, pro, reason, busy=False, phone_v=False):
    acts = (spin_btn('Cancelando...', 'dng', style='height:44px;font-size:14px;') if busy else btn('Manter', 'out', sm=True) + btn('Cancelar com aviso', 'dngo', sm=True))
    lock = ' locked' if busy else ''
    if phone_v:
        return (f'<div class="col" style="padding:12px 16px;border-top:1px solid #EBDDDC;gap:6px;"><div class="row" style="gap:8px;"><span class="b14 sb">{t}</span><span class="b14 sb grow">{client}</span></div>'
                f'<span class="meta" style="margin-top:0;">{svc} · com {pro}</span><div>{tag(reason, "warn")}</div>'
                f'<div class="row" style="gap:8px;margin-top:4px;">{btn("Manter", "out", sm=True, style="flex:1;")}{btn("Cancelar com aviso", "dngo", sm=True, style="flex:1.6;")}</div></div>')
    return (f'<div class="li" role="listitem" style="min-height:72px;"><div class="col{lock}" style="width:64px;flex:none;"><span class="b14 sb">{t}</span></div>'
            f'<div class="col grow{lock}"><a class="b14 sb" href="V2-NGW-04-Detalhe.dc.html" style="color:#45243A;">{client}</a><span class="meta" style="margin-top:0;">{svc} · com {pro}</span></div>'
            f'<div style="width:220px;flex:none;" class="{lock}">{tag(reason, "warn")}</div><div class="row" style="gap:8px;">{acts}</div></div>')


def decide_page(busy=True):
    filt = seg(['Todos 7', 'Profissional desativada 3', 'Fora da jornada 2', 'Serviço indisponível 1', 'Não faz mais 1'], 'Todos 7')
    head = (f'<div class="ph-h" style="height:auto;padding:16px 24px 12px;align-items:flex-start;"><div class="col grow"><h1 class="pf t22">Para decidir</h1>'
            f'<span class="b14 mut">Horários marcados que ficaram com uma marca depois de uma mudança no salão. Eles continuam valendo até você decidir.</span></div></div>'
            f'<div style="padding:0 24px 12px;">{filt}</div>')
    groups = []
    for day, rows in DECIDE:
        r = ''.join(decide_row(*x, busy=(busy and x[1] == 'Paula Ramos')) for x in rows)
        groups.append(f'<div class="cat" style="height:36px;margin-top:12px;"><h2 class="lbl">{day}</h2></div><div class="grp" role="list">{r}</div>')
    return head + f'<div class="ph-b">{"".join(groups)}</div>'


def desk_full(content, nav='decide', overlay='', role='dona'):
    return f'<main class="scr desk">{topbar(nav, role)}<div class="main" style="left:0;">{content}</div>{overlay}</main>'


def ngw17():
    tst = (f'<div style="position:absolute;left:50%;bottom:24px;transform:translateX(-50%);width:560px;z-index:4;">'
           f'{toast("Horário mantido. Ele sai desta lista, e a marca continua na agenda.")}</div>')
    doc('V2-NGW-17-Para-decidir.dc.html', 'NGW-17 Para decidir · dona, tela larga',
        desk_full(decide_page(), overlay=tst), 1280, 800)

    loading = f'<div class="grp">{sk_rows(3, thumb=False, pad="16px 20px")}</div>'
    empty = f'<div class="card" style="padding:20px;">{state("Nada para decidir", "Quando uma mudança deixar horários marcados com uma marca, eles aparecem aqui.", "check-c")}</div>'
    err = f'<div class="card" style="padding:24px 20px;">{state("Algo deu errado do nosso lado", "Não foi nada que você fez. Tente de novo em instantes.", "warn", btn("Tentar de novo", "pri", sm=True))}</div>'
    offline = f'<div class="card" style="padding:24px 20px;">{state("Você está sem conexão", "A lista aparece assim que a internet voltar.", "wifi-off", btn("Tentar de novo", "pri", sm=True))}</div>'
    cancel = (f'<div class="dlgc"><div class="dh"><h2 class="pf t22">Cancelar horário</h2><a class="icb" href="#" aria-label="Fechar">{ico("close", 24)}</a></div><div class="db">'
              f'<div class="blk" style="padding:10px 14px;background:#F8F5F2;"><span class="b14 sb">Paula Ramos</span><br><span class="cap mut">Ter, 09/12 · 09:00 · Escova modelada com Ana Paula</span></div>'
              f'<div class="fl" style="margin-top:12px;"><span class="lb">Motivo</span><div class="area focus" style="min-height:64px;">O serviço foi pausado.<span class="caret"></span></div>'
              f'<div class="hint"><span>Obrigatório. Fica só no histórico do salão.</span><span>22/300</span></div></div>'
              f'{note("A cliente recebe um aviso neutro de que o salão cancelou, sem o motivo. O horário volta a ficar livre.", "info", style="margin-top:12px;")}</div>'
              f'<div class="df">{btn("Cancelar horário", "dng")}{btn("Manter horário", "txt")}</div></div>')
    stale = (f'<div class="card" style="padding:20px;">{note("<strong>Este horário já foi resolvido.</strong> Outra pessoa do salão cancelou ou manteve. A lista foi atualizada.", "info")}</div>')
    doc('V2-NGW-17-Estados.dc.html', 'NGW-17 Para decidir · estados e cancelar com aviso',
        sheet(labeled('Carregando', loading) + labeled('Vazio', empty)
              + labeled('Cancelar com aviso (mesma folha da NGW-04)', cancel + '<h2 class="sheetlbl" style="margin-top:20px;">Já resolvido por outra pessoa</h2>' + stale, 'grid-row:span 2;')
              + labeled('Sem internet', offline) + labeled('Erro', err)), 1280, 800)

    rows = ''.join(decide_row(*x, phone_v=True) for x in DECIDE[0][1] + DECIDE[1][1][:1])
    content = (f'<div class="col" style="padding:0 20px;"><h1 class="pf t22" style="margin-top:16px;">Para decidir</h1>'
               f'<p class="b14 mut" style="margin:4px 0 0;">Continuam valendo até você decidir.</p>'
               f'<div class="cat" style="height:36px;margin-top:8px;"><h2 class="lbl">Seg, 08/12</h2></div>'
               f'<div class="grp" style="padding:0;">{rows}</div></div>')
    doc('V2-NGW-17-Para-decidir-celular.dc.html', 'NGW-17 Para decidir · celular',
        phone(content, tabs='decide'), 390, 844)


if __name__ == '__main__':
    ngw14()
    ngw15()
    ngw17()
