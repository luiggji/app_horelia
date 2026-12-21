/* Horélia · site, protótipo de design v9.
   GSAP + ScrollTrigger + Lenis; nada aqui vai para produção como está. */
(() => {
  'use strict';

  const $ = (s, r = document) => r.querySelector(s);
  const $$ = (s, r = document) => [...r.querySelectorAll(s)];
  const root = document.documentElement;
  const still = root.classList.contains('still');
  const G = window.gsap;
  const ST = window.ScrollTrigger;
  const anim = !still && !!G && !!ST;
  const mqMobile = matchMedia('(max-width: 900px)');
  const canHover = matchMedia('(hover: hover) and (pointer: fine)').matches;
  const NS = 'http://www.w3.org/2000/svg';

  // As lojas ainda não têm link: quando tiverem, o botão leva direto para baixar.
  const STORE_URLS = { ios: '', android: '' };
  const DOWNLOAD_URL = 'https://horelia.com.br/baixar';
  const KIT = '../../kit/fotos/';

  if (G && ST) G.registerPlugin(ST);

  /* ---------- utilidades ---------- */
  const setPct = (r) => r.style.setProperty('--pct', `${((r.value - r.min) / (r.max - r.min)) * 100}%`);
  const sleep = (ms) => new Promise((r) => { setTimeout(r, ms); });
  const lerp = (a, b, t) => a + (b - a) * t;
  const clamp = (v, a, b) => Math.min(b, Math.max(a, v));
  const money = (v) => `R$ ${v.toLocaleString('pt-BR', { minimumFractionDigits: 2, maximumFractionDigits: 2 })}`;
  // dispara uma vez quando o elemento aparece na tela, mesmo se a página pular ou recarregar no meio
  const whenSeen = (targets, cb, margin = '0px 0px -12% 0px') => {
    const els = (typeof targets === 'string' ? $$(targets) : [].concat(targets)).filter(Boolean);
    if (!('IntersectionObserver' in window)) { els.forEach((el) => cb(el)); return; }
    const io = new IntersectionObserver((entries) => entries.forEach((e) => { if (e.isIntersecting) { io.unobserve(e.target); cb(e.target); } }), { rootMargin: margin });
    els.forEach((el) => io.observe(el));
  };
  const mulberry = (a) => () => { a |= 0; a = (a + 0x6D2B79F5) | 0; let t = Math.imul(a ^ (a >>> 15), 1 | a); t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t; return ((t ^ (t >>> 14)) >>> 0) / 4294967296; };

  // Divide um texto em palavras, mantendo <em> e outros elementos.
  function split(el, mode) {
    const walk = (node) => {
      [...node.childNodes].forEach((n) => {
        if (n.nodeType === 3) {
          const frag = document.createDocumentFragment();
          n.textContent.split(/([ \t\n\r]+)/).forEach((part) => {
            if (!part) return;
            if (/^[ \t\n\r]+$/.test(part)) { frag.appendChild(document.createTextNode(' ')); return; }
            if (mode === 'mask') {
              const w = document.createElement('span'); w.className = 'w';
              const wi = document.createElement('span'); wi.className = 'wi'; wi.textContent = part;
              w.appendChild(wi); frag.appendChild(w);
            } else {
              const wd = document.createElement('span'); wd.className = 'wd'; wd.textContent = part;
              frag.appendChild(wd);
            }
          });
          n.replaceWith(frag);
        } else if (n.nodeType === 1) walk(n);
      });
    };
    walk(el);
    return $$(mode === 'mask' ? '.wi' : '.wd', el);
  }

  /* ---------- rolagem suave ---------- */
  let lenis = null;
  // atalhos que caem dentro de cenas fixas: o destino é calculado na hora
  const anchors = {};
  function initScroll() {
    if (anim && window.Lenis) {
      lenis = new window.Lenis({ lerp: 0.1, smoothWheel: true });
      lenis.on('scroll', ST.update);
      G.ticker.add((t) => lenis.raf(t * 1000));
      G.ticker.lagSmoothing(0);
    } else {
      root.style.scrollBehavior = 'smooth';
    }
    if (ST) ST.config({ ignoreMobileResize: true });
    document.addEventListener('click', (e) => {
      const a = e.target.closest('a[href^="#"]');
      if (!a || a.matches('[data-store],[data-lead]')) return;
      const id = a.getAttribute('href');
      if (id.length < 2) return;
      const target = anchors[id] ? null : $(id);
      if (!anchors[id] && !target) return;
      e.preventDefault();
      const y = anchors[id] ? anchors[id]() : null;
      if (lenis) lenis.scrollTo(y != null ? y : target, { duration: 1.8 });
      else if (y != null) scrollTo({ top: y, behavior: 'smooth' });
      else target.scrollIntoView();
    });
  }

  /* ---------- o céu: a cor da página muda aos poucos, sem quebra entre as seções ---------- */
  const hexRgb = (h) => [1, 3, 5].map((i) => parseInt(h.slice(i, i + 2), 16));
  const smooth = (t) => t * t * (3 - 2 * t);
  function initSky() {
    const sky = $('.sky');
    if (!sky) return;
    const meta = $('meta[name="theme-color"]');
    const BASE = hexRgb('#12060D');
    const secs = $$('[data-sky]').map((el) => ({ el, c: hexRgb(el.dataset.sky), top: 0 }));
    let lastY = -1; let lastCss = '';
    const place = () => { const y = scrollY; secs.forEach((s) => { s.top = s.el.getBoundingClientRect().top + y; }); lastY = -1; };
    place();
    if (ST) ST.addEventListener('refresh', place);
    const upd = () => {
      const y = scrollY;
      if (y === lastY) return;
      lastY = y;
      const vh = innerHeight;
      let col = BASE.slice();
      secs.forEach(({ top: at, c }) => {
        const t = smooth(clamp((vh - (at - y)) / (vh * 0.7), 0, 1));
        if (t > 0) col = col.map((v, i) => lerp(v, c[i], t));
      });
      const rgb = col.map((v) => Math.round(v));
      const css = `rgb(${rgb[0]},${rgb[1]},${rgb[2]})`;
      if (css === lastCss) return;
      lastCss = css;
      sky.style.backgroundColor = css;
      if (meta) meta.setAttribute('content', `#${rgb.map((v) => v.toString(16).padStart(2, '0')).join('')}`);
    };
    upd();
    if (G) G.ticker.add(upd); else addEventListener('scroll', upd, { passive: true });
    addEventListener('resize', () => { place(); upd(); });
  }

  /* ---------- laço que dorme fora da tela ---------- */
  const sleepers = new Map();
  function loopInView(el, tween) {
    if (!tween || !el || !('IntersectionObserver' in window)) return tween;
    const host = (el.closest && el.closest('section, footer')) || el;
    let rec = sleepers.get(host);
    if (!rec) {
      rec = { list: [], on: true };
      sleepers.set(host, rec);
      new IntersectionObserver(([e]) => {
        rec.on = e.isIntersecting;
        rec.list = rec.list.filter((t) => t.progress() < 1 || t.repeat() < 0);
        rec.list.forEach((t) => (rec.on ? t.resume() : t.pause()));
      }, { rootMargin: '160px 0px' }).observe(host);
    }
    if (rec.list.length > 80) rec.list = rec.list.filter((t) => t.progress() < 1 || t.repeat() < 0);
    rec.list.push(tween);
    if (!rec.on) tween.pause();
    return tween;
  }

  /* ---------- títulos grandes: as palavras acendem conforme a rolagem ---------- */
  function initTitles() {
    $$('[data-reveal]').forEach((el) => {
      const ws = split(el, 'word');
      if (!anim) return;
      G.fromTo(ws, { opacity: 0.12, y: 18 }, {
        opacity: 1, y: 0, ease: 'none', stagger: 0.08,
        scrollTrigger: { trigger: el, start: 'top 88%', end: 'bottom 52%', scrub: 0.6, refreshPriority: -1 },
      });
    });
  }

  /* ---------- tipos de negócio: a faixa corre sozinha e acelera com a rolagem ---------- */
  /* ---------- faixas que passam sozinhas: os nichos e as telas do app ----------
     o conteúdo é duplicado e a faixa anda metade do próprio tamanho, sem emenda;
     tudo para quando sai da tela ou quando o mouse está em cima */
  function initMarquees() {
    const track = $('[data-marquee]');
    if (track) {
      const list = $('.ni-list', track);
      const run = document.createElement('div');
      run.className = 'ni-run';
      list.parentNode.insertBefore(run, list);
      run.appendChild(list);
      const copy = list.cloneNode(true);
      copy.setAttribute('aria-hidden', 'true');
      run.appendChild(copy);
    }
    $$('.fw-run').forEach((run, i) => {
      Array.from(run.children).forEach((im) => { const c = im.cloneNode(true); c.alt = ''; run.appendChild(c); });
      run.style.animationDuration = `${run.parentNode.dataset.speed || 70}s`;
      if (i % 2) run.classList.add('is-down');
    });
    const live = (el) => new IntersectionObserver(([e]) => el.classList.toggle('is-live', e.isIntersecting), { rootMargin: '80px 0px' }).observe(el);
    if (track) live(track.closest('section'));
    // a faixa dos nichos anda sozinha e responde à rolagem: rolar acelera, rolar para cima inverte o sentido,
    // e as palavras inclinam um pouco com a velocidade. Com o mouse em cima, ela para devagar.
    if (track && anim) {
      const run = $('.ni-run', track);
      const sec = track.closest('section');
      run.classList.add('is-js');
      let x = 0; let half = 0; let lastY = scrollY; let v = 0; let k = 1; let dir = 1; let sk = 0; let hover = false;
      const measure = () => { half = run.scrollWidth / 2; };
      measure();
      addEventListener('resize', measure);
      if (document.fonts && document.fonts.ready) document.fonts.ready.then(measure);
      if (canHover) {
        track.addEventListener('pointerenter', () => { hover = true; });
        track.addEventListener('pointerleave', () => { hover = false; });
      }
      G.ticker.add((time, dt) => {
        const y = scrollY; const dy = y - lastY; lastY = y;
        if (!half || !sec.classList.contains('is-live') || document.hidden) return;
        const f = Math.min(dt, 50) / 16.7;
        const vel = clamp(dy / Math.max(f, 0.2), -70, 70);
        v = lerp(v, vel, 0.12);
        if (Math.abs(vel) > 0.6) dir = vel > 0 ? 1 : -1;
        k = lerp(k, hover ? 0 : 1, 0.06);
        x -= ((half / (64 * 60)) * dir * k + v * 0.32) * f;
        x = ((x % half) - half) % half;
        sk = lerp(sk, clamp(-v * 0.16, -7, 7), 0.14);
        run.style.transform = `translate3d(${x.toFixed(2)}px, 0, 0) skewX(${sk.toFixed(2)}deg)`;
      });
    }
    const wall = $('.fin-wall');
    if (wall) live(wall);
  }

  /* ---------- a seção final: as telas do app entram inclinadas ---------- */
  function initFinal() {
    const wall = $('.fin-wall');
    if (!wall || !anim) return;
    const tilt = $('.fw-tilt', wall);
    G.set(wall, { opacity: 0, y: 80 });
    whenSeen(wall, () => G.to(wall, { opacity: 1, y: 0, duration: 1.8, ease: 'expo.out', clearProps: 'transform' }), '0px 0px -15% 0px');
    if (canHover) {
      const qx = G.quickTo(tilt, 'rotationY', { duration: 1.4, ease: 'power3' });
      const qy = G.quickTo(tilt, 'rotationX', { duration: 1.4, ease: 'power3' });
      G.set(tilt, { xPercent: -50, yPercent: -50, rotationX: 18, rotationY: -16, rotationZ: 8, transformPerspective: 1800 });
      wall.addEventListener('pointermove', (e) => {
        const r = wall.getBoundingClientRect();
        qx(-16 + ((e.clientX - r.left) / r.width - 0.5) * 8);
        qy(18 - ((e.clientY - r.top) / r.height - 0.5) * 6);
      });
      wall.addEventListener('pointerleave', () => { qx(-16); qy(18); });
    }
  }

  /* ---------- textos que entram ao aparecer ---------- */
  function initReveals() {
    $$('[data-lines]').forEach((el) => {
      const ws = split(el, 'mask');
      if (!anim) return;
      G.set(ws, { yPercent: 118 });
      whenSeen(el, () => G.to(ws, { yPercent: 0, duration: 1.2, ease: 'expo.out', stagger: 0.045 }), '0px 0px -12% 0px');
    });
    if (!anim) return;
    const BATCH = '.big-lead, .wl-row, .wl-solo, .suite-act, .suite-free, .duo-head .big-lead, .bl-panel, .bq-top, .all-title, .all-list li, .plans-note, .faq-side .lead, .faq-wa, .faq-group';
    const els = $$(BATCH).filter((el, i, a) => a.indexOf(el) === i);
    G.set(els, { opacity: 0, y: 26 });
    let queue = [];
    whenSeen(els, (el) => {
      queue.push(el);
      if (queue.length > 1) return;
      queueMicrotask(() => { const batch = queue; queue = []; G.to(batch, { opacity: 1, y: 0, duration: 1.1, ease: 'expo.out', stagger: 0.07, clearProps: 'transform' }); });
    }, '0px 0px -9% 0px');
  }


  /* ---------- início: o voo pelos ambientes. No computador, a rolagem conduz a câmera,
     com inércia, como um drone que atravessa a casa; no celular, o voo toca sozinho em laço ---------- */
  function initHero() {
    const hero = $('.hero');
    if (!hero) return;
    anchors['#inicio'] = () => 0;
    const media = $('.hero-media', hero);
    const reel = $('.hm-reel', hero);
    const copy = $('.hero-copy', hero);
    const video = $('.hm-video', hero);
    const btn = $('.hm-pause', hero);
    const side = $('.hm-side', hero);
    const lines = $$('.lni', hero);
    // quem pede menos movimento fica com a foto parada do salão
    if (!anim || !video) return;
    G.fromTo(lines, { yPercent: 110 }, { yPercent: 0, duration: 1.5, ease: 'expo.out', stagger: 0.09, delay: 0.2 });
    G.fromTo($$('.hero-lead, .hero-cta', hero), { opacity: 0, y: 24 }, { opacity: 1, y: 0, duration: 1.3, ease: 'expo.out', stagger: 0.1, delay: 0.65, clearProps: 'transform' });
    G.fromTo(media, { opacity: 0 }, { opacity: 1, duration: 2.2, ease: 'power2.out' });
    if (canHover) {
      const qx = G.quickTo(reel, 'x', { duration: 1.8, ease: 'power3' });
      const qy = G.quickTo(reel, 'y', { duration: 1.8, ease: 'power3' });
      hero.addEventListener('pointermove', (e) => { qx((e.clientX / innerWidth - 0.5) * -14); qy((e.clientY / innerHeight - 0.5) * -9); });
      hero.addEventListener('pointerleave', () => { qx(0); qy(0); });
    }
    const afterLoad = (fn) => {
      if (document.readyState === 'complete') setTimeout(fn, 200);
      else addEventListener('load', () => setTimeout(fn, 200), { once: true });
    };
    const small = matchMedia('(max-width: 900px)').matches;
    if (small || !window.fetch || !window.URL || !URL.createObjectURL) { heroLoop(hero, video, btn, copy, afterLoad); return; }

    hero.classList.add('is-scrub');
    // o voo inteiro: sai do salão, passa pelo esmalte, pelos pincéis e pelas velas e volta ao salão.
    // Cada ambiente pede mais rolagem (a câmera respira ali); cada passagem, menos (o mergulho é rápido)
    const FPS = 12; const N = 480;
    const DUR = (N - 1) / FPS;
    const SEG = [0, 1, 2, 3, 4, 5, 6, 7].map((k) => ({ a: k * 5, b: Math.min(DUR, k * 5 + 5), w: k % 2 ? 0.78 : 1.3 }));
    const TOT = SEG.reduce((s, g) => s + g.w, 0);
    // o voo ocupa 86% da rolagem; o resto é a pausa no salão, com o título de volta: o filme termina inteiro
    // antes de a página seguir, e a imagem escurece até virar o fundo da seção de baixo
    const FLY = 0.86;
    const timeAt = (p) => {
      let left = clamp(p / FLY, 0, 1) * TOT;
      for (let k = 0; k < SEG.length; k += 1) {
        const g = SEG[k];
        if (left <= g.w) return g.a + (left / g.w) * (g.b - g.a);
        left -= g.w;
      }
      return DUR;
    };
    const win = (v, a, b) => clamp((v - a) / (b - a), 0, 1);
    let prog = 0; let live = true; let lastT = ''; let back = false;
    ST.create({
      trigger: hero, start: 'top top', end: () => `+=${Math.round(innerHeight * 4.1)}`,
      pin: true, pinSpacing: true, scrub: true, anticipatePin: 1, invalidateOnRefresh: true,
      onUpdate: (self) => { prog = self.progress; },
    });
    new IntersectionObserver(([e]) => { live = e.isIntersecting; }).observe(hero);

    // o título sai quando o voo começa e volta, linha por linha, quando o voo chega de novo ao salão
    // (ou quando a imagem se funde na cena do salão, no começo e no fim da rolagem)
    const paint = (t, m0, m1) => {
      const k = `${t.toFixed(3)}|${m0.toFixed(3)}|${m1.toFixed(3)}`;
      if (k === lastT) return;
      lastT = k;
      const out = win(t, 0.12, 2.2); const ret = Math.max(win(t, 37.4, 39.4), m1);
      const vis = Math.max(clamp(1 - out + ret, 0, 1), m0);
      copy.style.opacity = vis.toFixed(3);
      copy.style.transform = `translate3d(0, ${((1 - vis) * (t > 20 ? 26 : -40)).toFixed(1)}px, 0)`;
      copy.style.visibility = vis < 0.01 ? 'hidden' : 'visible';
      side.style.opacity = (0.3 + vis * 0.7).toFixed(3);
      if (ret > 0.02 && !back) { back = true; G.fromTo(lines, { yPercent: 110 }, { yPercent: 0, duration: 1.4, ease: 'expo.out', stagger: 0.1, overwrite: true }); }
      if (ret === 0 && back) { back = false; G.set(lines, { yPercent: 0, overwrite: true }); }
    };

    // O filme é uma sequência de fotos (12 por segundo) desenhadas numa tela. Qualquer instante aparece na
    // hora, sem esperar o vídeo procurar o quadro, e entre duas fotos a de trás se funde na da frente.
    // Só ficam abertas na memória as fotos em volta da câmera, mais à frente no sentido do voo, e as duas
    // cenas do salão (a primeira e a última), que estão sempre prontas.
    const cv = document.createElement('canvas');
    cv.className = 'hm-video hm-cv'; cv.width = 1280; cv.height = 720; cv.setAttribute('aria-hidden', 'true');
    video.replaceWith(cv);
    const g = cv.getContext('2d', { alpha: false });
    const blobs = new Array(N); const bmp = new Map(); const busy = new Set(); const bad = new Set();
    const LASTF = N - 1;
    let inflight = 0; let shown = ''; let ready = false; let aim = [0, 1, 0];
    // cada foto aberta já pede a próxima: a fila não depende do ritmo da página
    const decode = (i) => {
      busy.add(i); inflight += 1;
      // uma foto que não abre fica de fora (nunca é tentada de novo); a próxima é pedida no quadro seguinte
      createImageBitmap(blobs[i])
        .then((bm) => { if (bmp.has(i)) bm.close(); else bmp.set(i, bm); }, () => { bad.add(i); })
        .finally(() => { busy.delete(i); inflight -= 1; requestAnimationFrame(() => { if (live) pump(...aim); }); });
    };
    const KEEP = 34;
    const pump = (f, dir, speed) => {
      aim = [f, dir, speed];
      // voando depressa, abre uma foto a cada duas: na pressa a diferença não se vê
      const step = clamp(Math.ceil((speed * FPS) / 45), 1, 4);
      const c = Math.round(f);
      const order = [0, LASTF, c, c + dir];
      for (let k = 1; k <= 18; k += 1) order.push(c + dir * k * step);
      for (let k = 1; k <= 4; k += 1) order.push(c - dir * k);
      for (let n = 0; n < order.length && inflight < 6; n += 1) {
        const i = order[n];
        if (i >= 0 && i < N && blobs[i] && !bmp.has(i) && !busy.has(i) && !bad.has(i)) decode(i);
      }
      // uma foto que acabou de ser pedida nunca é fechada: sem isso, a fila abria e fechava as mesmas fotos sem parar
      if (bmp.size > KEEP) {
        const asked = new Set(order);
        [...bmp.keys()].filter((i) => !asked.has(i))
          .sort((x, y) => Math.abs(y - f) - Math.abs(x - f)).slice(0, bmp.size - KEEP)
          .forEach((i) => { bmp.get(i).close(); bmp.delete(i); });
      }
    };
    const near = (f) => {
      const c = Math.round(f);
      for (let k = 0; k <= 24; k += 1) { if (bmp.has(c - k)) return c - k; if (bmp.has(c + k)) return c + k; }
      return -1;
    };
    const layer = (i, al) => { g.globalAlpha = al; g.drawImage(bmp.get(i), 0, 0); };
    const draw = (t, m0, m1) => {
      const f = clamp(t * FPS, 0, LASTF);
      const i = Math.floor(f); const fr = f - i;
      let a = i; let b = -1; let al = 0;
      if (bmp.has(i) && fr > 0.04 && bmp.has(i + 1)) { b = i + 1; al = fr; }
      else if (!bmp.has(i)) a = near(f);
      const e0 = bmp.has(0) && m0 > 0.004 ? m0 : 0;
      const e1 = bmp.has(LASTF) && m1 > 0.004 ? m1 : 0;
      if (a < 0 && e0 < 1 && e1 < 1) return;
      const key = `${a}|${b}|${al.toFixed(2)}|${e0.toFixed(2)}|${e1.toFixed(2)}`;
      if (key === shown) return;
      shown = key;
      if (a >= 0) layer(a, 1);
      if (b >= 0) layer(b, al);
      if (e0) layer(0, e0);
      if (e1) layer(LASTF, e1);
      g.globalAlpha = 1;
      if (!ready) { ready = true; hero.classList.add('is-playing'); }
    };

    // A câmera anda colada na rolagem (que já tem inércia própria): cada ponto da página é um instante do
    // filme, e o voo passa por todos os ambientes no ritmo de quem rola, sem atalho. Só não passa de 16 s de
    // filme por segundo, para um salto (um link do menu, a barra de rolagem) não virar um clarão. Se mesmo
    // assim a página chegar ao fim do topo com a câmera muito atrás, a imagem se dissolve na cena final do
    // salão; ao voltar ao topo com a câmera longe do começo, na primeira.
    const MAXV = 16;
    let ph = -1; let vel = 0; let jump = null;
    const cut = (to) => {
      jump = { to, a: 0 };
      G.to(jump, { a: 1, duration: 0.75, ease: 'power2.inOut', onComplete: () => { ph = to ? DUR : 0; vel = 0; jump = null; } });
    };
    const fly = (dt) => {
      const want = timeAt(prog);
      if (ph < 0) { ph = want; return; }
      const d = want - ph;
      const cap = (MAXV * dt) / 1000;
      const step = clamp(d * (1 - Math.exp(-dt / 90)), -cap, cap);
      vel = (step * 1000) / Math.max(1, dt);
      ph = Math.abs(d) < 0.003 ? want : clamp(ph + step, 0, DUR);
    };
    // quem volta ao topo depois de ter saído dele encontra a câmera já no ponto certo
    new IntersectionObserver(([e]) => { if (e.isIntersecting && ph >= 0) { ph = timeAt(prog); vel = 0; } }).observe(hero);

    // voar depressa aproxima a câmera um pouco; na pausa final a imagem escurece até o fundo
    // scale é atalho de scaleX e scaleY; o quickTo só aceita uma propriedade de cada vez
    const pushX = G.quickTo(reel, 'scaleX', { duration: 1.4, ease: 'power3' });
    const pushY = G.quickTo(reel, 'scaleY', { duration: 1.4, ease: 'power3' });
    const push = (v) => { pushX(v); pushY(v); };
    let endV = ''; let lastPush = '';
    let last = performance.now();
    G.ticker.add(() => {
      const now = performance.now();
      const dt = Math.min(100, now - last); last = now;
      if (!live || document.hidden) return;
      if (!jump) fly(dt);
      if (!jump && ready) {
        if (prog >= 0.97 && DUR - ph > 5) cut(LASTF);
        else if (prog <= 0.004 && ph > 5) cut(0);
      }
      const m0 = jump && !jump.to ? jump.a : 0;
      const m1 = jump && jump.to ? jump.a : 0;
      pump(ph * FPS, vel < 0 ? -1 : 1, Math.abs(vel));
      draw(ph, m0, m1);
      paint(ph, m0, m1);
      // a aproximação só muda quando a velocidade muda: chamar o quickTo a cada quadro reescreveria o estilo à toa
      const pv = (1 + Math.min(0.02, Math.max(0, Math.abs(vel) - 2) * 0.0022)).toFixed(4);
      if (pv !== lastPush) { lastPush = pv; push(+pv); }
      const e = win(prog, FLY + 0.03, 1).toFixed(3);
      if (e !== endV) { endV = e; hero.style.setProperty('--end', e); }
    });

    // As fotos chegam depois da página, em 9 pacotes: primeiro os 4 segundos do começo, depois o voo inteiro
    // com uma foto a cada 8, e cada pacote seguinte preenche os vãos. Até a primeira chegar, a capa fica no lugar
    afterLoad(async () => {
      try {
        // a versão no endereço impede que o índice de um pacote antigo, guardado pelo navegador, corte as fotos errado
        const VV = 'q5';
        const idx = await (await fetch(`assets/topo/voo/voo.json?v=${VV}`)).json();
        for (let k = 0; k < idx.p.length; k += 1) {
          const r = await fetch(`assets/topo/voo/p${k}.bin?v=${VV}`);
          if (!r.ok) break;
          const all = await r.blob();
          let o = 0;
          idx.p[k].f.forEach((i, j) => { const n = idx.p[k].s[j]; blobs[i] = all.slice(o, o + n, 'image/jpeg'); o += n; });
        }
      } catch (err) { /* a capa continua no lugar */ }
    });
  }

  /* ---------- para cada negócio: quatro painéis de foto; o aberto mostra o que muda para aquele negócio.
     No computador eles se abrem sozinhos, um de cada vez, com uma linha que conta o tempo; passar o mouse
     escolhe e segura. No celular viram cartões lado a lado, para deslizar. ---------- */
  function initWorlds() {
    const row = $('[data-worlds]');
    if (!row) return;
    const items = $$('.wl', row);
    const bars = items.map((it) => $('.wl-bar', it));
    let cur = 0; let tw = null; let hover = false; let seen = false;
    const wide = () => !mqMobile.matches;
    const show = (i) => {
      if (i === cur) return;
      cur = i;
      items.forEach((it, k) => it.classList.toggle('is-on', k === i));
      G.set(bars, { scaleX: 0 });
    };
    const run = () => {
      if (tw) tw.kill();
      tw = null;
      if (!anim || !wide() || !seen) return;
      tw = G.fromTo(bars[cur], { scaleX: 0 }, { scaleX: 1, duration: 6.5, ease: 'none', onComplete: () => { show((cur + 1) % items.length); run(); } });
      if (hover) tw.pause();
    };
    items.forEach((it, i) => {
      it.tabIndex = 0;
      let t = 0;
      // um instante de intenção: passar o mouse por cima a caminho de outro lugar não troca o painel
      it.addEventListener('pointerenter', () => { if (!canHover || !wide()) return; clearTimeout(t); t = setTimeout(() => { show(i); run(); }, 110); });
      it.addEventListener('pointerleave', () => clearTimeout(t));
      it.addEventListener('focus', () => { show(i); run(); });
      it.addEventListener('click', () => { show(i); run(); });
    });
    row.addEventListener('pointerenter', () => { hover = true; if (tw) tw.pause(); });
    row.addEventListener('pointerleave', () => { hover = false; if (tw) tw.resume(); });
    new IntersectionObserver(([e]) => { seen = e.isIntersecting; if (seen) { if (!tw) run(); else if (!hover) tw.resume(); } else if (tw) tw.pause(); }, { threshold: 0.4 }).observe(row);
  }

  // no celular: o voo toca sozinho, em laço, só quando aparece; o botão pausa
  function heroLoop(hero, video, btn, copy, afterLoad) {
    const small = matchMedia('(max-width: 900px)').matches;
    const av1 = video.canPlayType('video/mp4; codecs="av01.0.05M.08"') === 'probably';
    const src = `assets/topo/topo${small ? '-movel' : ''}${av1 ? '-av1' : ''}.mp4`;
    video.loop = true;
    let inView = true; let paused = false; let loaded = false;
    const sync = () => {
      if (!loaded) return;
      if (inView && !paused && !document.hidden) video.play().catch(() => {});
      else video.pause();
    };
    video.addEventListener('playing', () => hero.classList.add('is-playing'), { once: true });
    afterLoad(() => { loaded = true; video.src = src; video.load(); sync(); });
    new IntersectionObserver(([e]) => { inView = e.isIntersecting; sync(); }).observe(hero);
    document.addEventListener('visibilitychange', sync);
    if (btn) {
      btn.hidden = false;
      btn.addEventListener('click', () => {
        paused = !paused;
        btn.classList.toggle('is-paused', paused);
        btn.setAttribute('aria-pressed', String(paused));
        btn.setAttribute('aria-label', paused ? 'Continuar o vídeo' : 'Pausar o vídeo');
        sync();
      });
    }
    G.to(copy, { y: -50, opacity: 0.2, ease: 'none', scrollTrigger: { trigger: hero, start: '35% top', end: 'bottom top', scrub: true } });
  }

  /* ---------- perguntas: as respostas abrem deslizando ---------- */
  function initFaq() {
    if (!anim) return;
    $$('.faq details').forEach((d) => {
      const s = $('summary', d); const a = $('.faq-a', d);
      s.addEventListener('click', (e) => {
        e.preventDefault();
        if (d.open) {
          G.to(a, { height: 0, opacity: 0, duration: 0.45, ease: 'power2.inOut', onComplete: () => { d.open = false; G.set(a, { clearProps: 'height,opacity' }); } });
        } else {
          d.open = true;
          G.fromTo(a, { height: 0, opacity: 0 }, { height: 'auto', opacity: 1, duration: 0.7, ease: 'expo.out', clearProps: 'height' });
        }
      });
    });
  }

  /* ---------- sem letra miúda: rolando, a letra miúda de sempre é riscada e o que vale de verdade aparece ---------- */
  function initFine() {
    const rows = $$('.fine .fn');
    if (!rows.length || !anim) return;
    rows.forEach((row) => {
      const small = $('.fn-small', row); const big = $('.fn-big', row);
      const tl = G.timeline({ scrollTrigger: { trigger: row, start: 'top 88%', end: 'top 52%', scrub: 0.6 } });
      tl.fromTo(row, { '--strike': 0 }, { '--strike': 1, duration: 0.45, ease: 'none' }, 0)
        .fromTo(small, { opacity: 1, filter: 'blur(0px)' }, { opacity: 0.45, filter: 'blur(0.3px)', duration: 0.35, ease: 'none' }, 0.45)
        .fromTo(big, { clipPath: 'inset(0 100% 0 0)', opacity: 0.4 }, { clipPath: 'inset(0 0% 0 0)', opacity: 1, duration: 0.6, ease: 'power1.out' }, 0.35);
    });
  }

  /* =========================================================
     INÍCIO: a cidade à noite. A câmera abre no alto, desce até o mapa,
     acha você, acende os salões por perto, traça o caminho e entra no salão.
     ========================================================= */
  const SALONS = [
    { n: 'Studio Bela Flor', s: 'Cabelo · Unhas', x: 430, y: 240, next: '16:30', near: 1 },
    { n: 'Espaço Dália', s: 'Estética · Massagem', x: 790, y: 82, next: '18:00', near: 1 },
    { n: 'Ateliê Íris', s: 'Cílios · Sobrancelhas', x: 610, y: 580, next: 'amanhã 9:00', near: 1 },
    { n: 'Studio Magnólia', s: 'Unhas · Podologia', x: 255, y: 580, next: '17:15', near: 1 },
    { n: 'Casa Lírio', s: 'Cabelo · Tranças', x: 970, y: 410, next: '18:30', near: 1 },
    { n: 'Espaço Violeta', s: 'Depilação · Estética', x: 1145, y: 580, next: 'amanhã 10:30', near: 1 },
    { n: 'Ateliê Camélia', s: 'Maquiagem · Penteados', x: 1145, y: 240, next: 'sábado 8:00', near: 1 },
    { n: 'Studio Hortênsia', s: 'Cílios · Unhas', x: 790, y: 745, next: '19:00', near: 1 },
  ];
  const YOU = { x: 700, y: 410 };
  const ROUTE = [[700, 410], [700, 320], [520, 320], [520, 240], [468, 240]];
  const XS = [-510, -340, -170, 0, 170, 340, 520, 700, 880, 1060, 1230, 1400, 1570, 1740, 1910];
  const YS = [-650, -480, -320, -160, 0, 160, 320, 500, 660, 830];

  function buildCity() {
    const rnd = mulberry(20261209);
    const half = (v) => (v === 700 || v === 500 ? 22 : 13);
    const blocks = []; const items = []; const park = [];
    const salonRects = SALONS.map((s) => ({ x0: s.x - 44, y0: s.y - 38, x1: s.x + 44, y1: s.y + 38 }));
    const hitsSalon = (r) => salonRects.some((q) => r.x0 < q.x1 && r.x1 > q.x0 && r.y0 < q.y1 && r.y1 > q.y0);
    // diante do salão escolhido fica uma calçada livre, e os prédios na linha da câmera da chegada ficam baixos
    const walk = { x0: 466, y0: 214, x1: 534, y1: 266 };
    const inWalk = (r) => r.x0 < walk.x1 && r.x1 > walk.x0 && r.y0 < walk.y1 && r.y1 > walk.y0;
    const lowView = (r) => r.x1 > 474 && r.x0 < 900 && r.y1 > 196 && r.y0 < 284;
    const tree = (x, y, big) => { items.push({ t: 'tree', x, y, r: (big ? 11 : 8) + rnd() * 5, h: 7 + rnd() * 6, c: rnd() < 0.6 ? 0 : 1 }); };
    for (let i = 0; i < XS.length - 1; i += 1) {
      for (let j = 0; j < YS.length - 1; j += 1) {
        const b = { x0: XS[i] + half(XS[i]), x1: XS[i + 1] - half(XS[i + 1]), y0: YS[j] + half(YS[j]), y1: YS[j + 1] - half(YS[j + 1]) };
        if (XS[i] === 520 && YS[j] === 320) { b.park = true; blocks.push(b); park.push(b); continue; }
        blocks.push(b);
        const inX0 = b.x0 + 8; const inX1 = b.x1 - 8; const inY0 = b.y0 + 8; const inY1 = b.y1 - 8;
        const nx = inX1 - inX0 > 150 ? 3 : 2; const ny = 2;
        const lw = (inX1 - inX0 - (nx - 1) * 6) / nx; const lh = (inY1 - inY0 - (ny - 1) * 6) / ny;
        const nearAv = Math.abs(XS[i] - 700) < 10 || Math.abs(XS[i + 1] - 700) < 10 || Math.abs(YS[j] - 500) < 10 || Math.abs(YS[j + 1] - 500) < 10;
        const far = XS[i] < 0 || XS[i + 1] > 1400 || YS[j] < 0;
        for (let a = 0; a < nx; a += 1) {
          for (let c = 0; c < ny; c += 1) {
            const lx0 = inX0 + a * (lw + 6); const ly0 = inY0 + c * (lh + 6);
            const sb = 2 + rnd() * 6;
            const r = { x0: lx0 + sb, y0: ly0 + sb, x1: lx0 + lw - sb, y1: ly0 + lh - sb };
            if (hitsSalon(r) || inWalk(r)) continue;
            if (rnd() < 0.12) { tree(lx0 + lw / 2, ly0 + lh / 2, true); continue; }
            let h = 12 + rnd() * (far ? 20 : 28);
            if (nearAv) h += 10 + rnd() * 18;
            if (rnd() < 0.09) h = 62 + rnd() * 52;
            if (lowView(r)) h = Math.min(h, 18);
            items.push({ t: 'b', ...r, h, lit: 0.35 + rnd() * 0.6, wo: rnd() * 9, wc: rnd() < 0.72 ? 0 : (rnd() < 0.75 ? 1 : 2), ld: rnd() });
          }
        }
      }
    }
    // a avenida diante do Studio Bela Flor fica aberta: por ela a câmera desce até a altura da rua
    for (let k = items.length - 1; k >= 0; k -= 1) {
      const it = items[k];
      const box = it.t === 'tree' ? { x0: it.x - it.r, x1: it.x + it.r, y0: it.y - it.r, y1: it.y + it.r } : it;
      if (box.x1 > 474 && box.x0 < 1010 && box.y1 > 200 && box.y0 < 280) items.splice(k, 1);
    }
    SALONS.forEach((s, k) => { items.push({ t: 'b', x0: s.x - 36, y0: s.y - 30, x1: s.x + 36, y1: s.y + 30, h: 40 + (k % 3) * 8, salon: k, lit: 1, wo: 0, wc: 1, ld: 0 }); });
    park.forEach((b) => { for (let k = 0; k < 24; k += 1) tree(b.x0 + 12 + rnd() * (b.x1 - b.x0 - 24), b.y0 + 12 + rnd() * (b.y1 - b.y0 - 24), k % 3 === 0); });
    items.forEach((it) => {
      const mx = it.t === 'b' ? (it.x0 + it.x1) / 2 : it.x; const my = it.t === 'b' ? (it.y0 + it.y1) / 2 : it.y;
      it.cx = mx; it.cy = my;
      it.delay = Math.min(1, Math.hypot(mx - 700, my - 430) / 1300) * 0.6 + rnd() * 0.1;
    });
    // carros: luzes que andam pelas ruas, nos dois sentidos
    const cars = [];
    for (let k = 0; k < 54; k += 1) {
      const v = rnd() < 0.5;
      const line = v ? XS[1 + Math.floor(rnd() * (XS.length - 2))] : YS[1 + Math.floor(rnd() * (YS.length - 2))];
      const dir = rnd() < 0.5 ? 1 : -1;
      const av = line === 700 || line === 500;
      cars.push({ v, line, dir, u: rnd(), sp: (av ? 0.05 : 0.03) + rnd() * 0.03, off: dir * (av ? 9 : 5) });
    }
    return { blocks, items, park, cars };
  }


  function initFilm() {
    const sec = $('.film');
    if (!sec) return;
    const pin = $('.film-pin', sec);
    const worldEl = $('.film-world', sec);
    const cv = $('.film-cv', sec);
    const fx = $('.film-fx', sec);
    const ctx = cv.getContext('2d', { alpha: false });
    const fxc = fx.getContext('2d');
    const pinsEl = $('.film-pins', sec);
    const routeEl = $('.film-route', sec);
    const routeD = $('[data-route-d]', sec);
    const door = $('.film-door', sec) || document.createElement('div');
    const doorImg = $('.fd-img', sec) || document.createElement('img');
    const world = buildCity();
    const symSrc = $('.sym-src svg');
    if (symSrc) $$('.fn-app', sec).forEach((el) => el.appendChild(symSrc.cloneNode(true)));
    const buildings = world.items.filter((it) => it.t === 'b');
    const salonB = SALONS.map((_, i) => buildings.find((b) => b.salon === i));

    const WALL = { top: [60, 29, 47], lit: [55, 26, 43], dark: [31, 14, 25] };
    const SAL = { top: [82, 30, 56], lit: [90, 32, 61], dark: [56, 20, 38] };
    const WIN = ['255,214,178', '255,190,206', '236,214,255'];
    const SIDES = [[0, -1], [1, 0], [0, 1], [-1, 0]];
    const L = { x: -0.55, y: -0.83 };
    const rgb = (a) => `rgb(${a[0]},${a[1]},${a[2]})`;
    const mixC = (d, l, t) => rgb([0, 1, 2].map((i) => Math.round(lerp(d[i], l[i], t))));
    const FOG = [34, 13, 26];
    const FOGS = [0, 0.24, 0.46, 0.66];
    const fogC = (c, f) => [0, 1, 2].map((i) => Math.round(lerp(c[i], FOG[i], f)));
    buildings.forEach((b) => {
      const w = b.salon != null ? SAL : WALL;
      b.sideF = FOGS.map((f) => SIDES.map(([nx, ny]) => rgb(fogC([0, 1, 2].map((i) => lerp(w.dark[i], w.lit[i], clamp(0.5 + 0.5 * (nx * -L.x + ny * -L.y), 0, 1))), f))));
      b.topF = FOGS.map((f) => rgb(fogC(w.top, f)));
      b.sideCol = b.sideF[0];
      b.topCol = b.topF[0];
      b.winCol = b.salon != null ? 'rgba(255,206,222,' : `rgba(${WIN[b.wc]},`;
    });

    // câmera: um quadro-chave para cada momento da história, com tempo para cada aviso chegar
    // 1. perto de você (0 a .14): do alto, a câmera desce até você
    // 2. livres hoje (.14 a .40): a câmera gira devagar em volta de você e os salões com horário hoje acendem, um a um
    // 3. você escolhe (.40 a .58): a câmera vai ao salão com o horário mais cedo; o toque marca e a confirmação chega
    // 4. no caminho (.58 a 1): o lembrete chega, o caminho se traça, a câmera segue por ele e para diante da vitrine do salão
    const FA = 0.705; const FB = 0.9;
    const KF = [
      { p: 0.00, x: 760, y: 380, yaw: -0.62, pitch: 0.42, zoom: 0.9, ox: 0.02, oy: 0.6 },
      { p: 0.06, x: 740, y: 400, yaw: -0.46, pitch: 0.6, zoom: 0.95, ox: 0.02, oy: 0.58 },
      { p: 0.14, x: 700, y: 415, yaw: -0.22, pitch: 1.12, zoom: 1.05, ox: 0.02, oy: 0.52 },
      { p: 0.40, x: 676, y: 396, yaw: 0.26, pitch: 1.08, zoom: 1.14, ox: 0.02, oy: 0.52 },
      { p: 0.46, x: 478, y: 262, yaw: -0.3, pitch: 1.0, zoom: 1.85, ox: 0.02, oy: 0.56 },
      { p: 0.50, x: 473, y: 259, yaw: -0.33, pitch: 0.99, zoom: 1.92, ox: 0.02, oy: 0.56 },
      { p: 0.58, x: 468, y: 256, yaw: -0.38, pitch: 0.97, zoom: 2.04, ox: 0.02, oy: 0.56 },
      { p: 0.64, x: 590, y: 322, yaw: -0.18, pitch: 1.05, zoom: 1.42, ox: 0.02, oy: 0.54 },
      { p: 0.69, x: 594, y: 324, yaw: -0.14, pitch: 1.05, zoom: 1.45, ox: 0.02, oy: 0.54 },
    ];
    // o voo: amostras ao longo do caminho, cada uma olhando um pouco à frente, para as curvas virem com antecedência
    const RL = ROUTE.slice(1).reduce((acc, q, k) => acc + Math.hypot(q[0] - ROUTE[k][0], q[1] - ROUTE[k][1]), 0);
    const rAt = (d) => {
      let left = clamp(d, 0, RL);
      for (let k = 1; k < ROUTE.length; k += 1) {
        const a = ROUTE[k - 1]; const b = ROUTE[k]; const l = Math.hypot(b[0] - a[0], b[1] - a[1]);
        if (left <= l) return [lerp(a[0], b[0], left / l), lerp(a[1], b[1], left / l)];
        left -= l;
      }
      return [ROUTE[ROUTE.length - 1][0], ROUTE[ROUTE.length - 1][1]];
    };
    const FK = [];
    for (let k = 0; k <= 20; k += 1) {
      const u = k / 20; const d = u * RL;
      const t = rAt(d + 34); const a = rAt(Math.min(d, RL - 60)); const b = rAt(Math.min(d + 110, RL));
      const hx = b[0] - a[0]; const hy = b[1] - a[1];
      FK.push({ u, x: t[0], y: t[1], yaw: Math.atan2(-hx, -hy), pitch: lerp(0.8, 0.6, Math.min(1, u * 2.2)), zoom: lerp(2.2, 3.0, Math.min(1, u * 2.2)), ox: 0.02, oy: 0.6, d: lerp(1300, 900, Math.min(1, u * 1.6)) });
    }
    KF.push({ ...FK[0], p: FA }, { ...FK[FK.length - 1], p: FB });
    // a chegada: a câmera vira para a vitrine do salão e para ali
    // a câmera desce até a altura da rua e se aproxima da vitrine; com a câmera perto (d menor), a perspectiva
    // fica forte e o estúdio ganha profundidade
    KF.push({ p: 0.95, x: 482, y: 240, yaw: 1.5, pitch: 0.28, zoom: 5.6, ox: 0.08, oy: 0.64, d: 640 });
    KF.push({ p: 1.0, x: 474, y: 240, yaw: 1.57, pitch: 0.1, zoom: 9.4, ox: 0.17, oy: 0.68, d: 380 });
    // no celular o quadro é estreito: a câmera fica um pouco mais longe para caber o salão, o caminho e você
    // no celular, a vista do caminho mira entre você e o salão, para os dois caberem no quadro estreito
    const MOB = { 0.64: { x: 560, y: 328, z: 0.6 }, 0.69: { x: 562, y: 330, z: 0.6 } };
    const mob = (k) => {
      const o = MOB[k.p];
      return { ...k, ...(o ? { x: o.x, y: o.y } : {}), ox: 0, oy: k.p === 1 ? 0.4 : k.p === 0.95 ? 0.46 : Math.min(0.52, k.oy - 0.06), zoom: k.zoom * (o ? o.z : k.p != null && k.p < 0.42 ? 1.05 : k.p === 1 ? 0.66 : k.p === 0.95 ? 0.62 : 0.78) };
    };
    const KFM = KF.map(mob); const FKM = FK.map((k) => ({ ...mob(k), p: null }));
    // curvas monótonas (sem passar do ponto) por canal; a câmera para só no começo, no fim e nas pontas do voo
    const CHS = ['x', 'y', 'yaw', 'pitch', 'zoom', 'ox', 'oy', 'd'];
    const spline = (ks, key, rest) => {
      const xs = ks.map((k) => k[key]);
      const out = { xs };
      CHS.forEach((c) => {
        const ys = ks.map((k) => (k[c] == null ? (c === 'd' ? 1300 : 0) : k[c]));
        const n = xs.length; const dl = []; const m = new Array(n).fill(0);
        for (let i = 0; i < n - 1; i += 1) dl.push((ys[i + 1] - ys[i]) / (xs[i + 1] - xs[i]));
        for (let i = 1; i < n - 1; i += 1) m[i] = dl[i - 1] * dl[i] <= 0 ? 0 : (dl[i - 1] + dl[i]) / 2;
        for (let i = 0; i < n - 1; i += 1) {
          if (dl[i] === 0) { m[i] = 0; m[i + 1] = 0; continue; }
          const a = m[i] / dl[i]; const b = m[i + 1] / dl[i]; const q = a * a + b * b;
          if (q > 9) { const t = 3 / Math.sqrt(q); m[i] = t * a * dl[i]; m[i + 1] = t * b * dl[i]; }
        }
        m[0] = 0; m[n - 1] = 0;
        rest.forEach((r) => { const i = xs.indexOf(r); if (i >= 0) m[i] = 0; });
        out[c] = { ys, m };
      });
      return out;
    };
    const SPK = spline(KF, 'p', [FA, FB]); const SPM = spline(KFM, 'p', [FA, FB]);
    const SFK = spline(FK, 'u', []); const SFM = spline(FKM, 'u', []);
    const CAM = {};
    const evalSp = (sp, x) => {
      const xs = sp.xs; let i = 0;
      while (i < xs.length - 2 && x > xs[i + 1]) i += 1;
      const h = xs[i + 1] - xs[i]; const t = clamp((x - xs[i]) / h, 0, 1); const t2 = t * t; const t3 = t2 * t;
      CHS.forEach((c) => {
        const { ys, m } = sp[c];
        CAM[c] = (2 * t3 - 3 * t2 + 1) * ys[i] + (t3 - 2 * t2 + t) * h * m[i] + (-2 * t3 + 3 * t2) * ys[i + 1] + (t3 - t2) * h * m[i + 1];
      });
    };
    const ease = (t) => (t < 0.5 ? 4 * t * t * t : 1 - (-2 * t + 2) ** 3 / 2);
    const win = (p, a, b) => clamp((p - a) / (b - a), 0, 1);

    // projeção sem criar objetos: o resultado fica em PX, PY e PK
    const C = { x: 0, y: 0, c: 1, s: 0, CP: 1, SP: 0, D: 1300, Z: 1, cx0: 0, cy0: 0, camX: 0, camY: 0, hy: 0, pitch: 0 };
    let PX = 0; let PY = 0; let PK = 1;
    const P = (x, y, z) => {
      const dx = x - C.x; const dy = y - C.y;
      const rx = dx * C.c - dy * C.s; const ry = dx * C.s + dy * C.c;
      PK = C.D / Math.max(-ry * C.CP - z * C.SP + C.D, C.D * 0.12);
      PX = C.cx0 + C.Z * rx * PK; PY = C.cy0 + C.Z * (ry * C.SP - z * C.CP) * PK;
    };
    const mv = (g, x, y, z) => { P(x, y, z); g.moveTo(PX, PY); };
    const ln = (g, x, y, z) => { P(x, y, z); g.lineTo(PX, PY); };
    const quad = (g, x0, y0, x1, y1, z) => { mv(g, x0, y0, z); ln(g, x1, y0, z); ln(g, x1, y1, z); ln(g, x0, y1, z); g.closePath(); };

    let W = 0; let H = 0; let dpr = 1;
    const setCam = (p) => {
      if (p > FA && p < FB) evalSp(mqMobile.matches ? SFM : SFK, ease(clamp((p - FA) / (FB - FA), 0, 1)));
      else evalSp(mqMobile.matches ? SPM : SPK, p);
      const yaw = CAM.yaw; const pitch = CAM.pitch;
      C.D = CAM.d;
      C.x = CAM.x; C.y = CAM.y; C.c = Math.cos(yaw); C.s = Math.sin(yaw); C.CP = Math.cos(pitch); C.SP = Math.sin(pitch); C.pitch = pitch;
      C.Z = (mqMobile.matches ? Math.max(W / 600, H / 1180) : Math.max(W / 1320, H / 900)) * CAM.zoom;
      C.cx0 = W * (0.5 + CAM.ox); C.cy0 = H * CAM.oy;
      C.camX = C.x + C.D * C.CP * C.s; C.camY = C.y + C.D * C.CP * C.c;
      C.hy = C.CP > 0.02 ? C.cy0 - (C.Z * C.D * C.SP) / C.CP : -1e5;
    };

    const S = { p: 0, grow: anim ? 0 : 1, lights: anim ? 0 : 1, px: 0, py: 0, t: 0, drift: 0, sc: 1 };
    salonB.forEach((b) => { b.ig = 0.3; });
    let staticKey = ''; let fid = 0;

    const pins = SALONS.map((s) => {
      const li = document.createElement('li');
      li.className = 'fp';
      li.innerHTML = `<span class="fp-tag"><b>${s.n}</b><span>Livre ${/^\d/.test(s.next) ? 'hoje, ' : ''}${s.next}</span></span><i class="fp-dot"></i>`;
      pinsEl.appendChild(li);
      return li;
    });
    const you = document.createElement('li');
    you.className = 'fp-you';
    you.innerHTML = '<i></i><b>Você</b><span>8 salões por perto</span>';
    pinsEl.appendChild(you);

    // qualidade que se ajusta sozinha: se os quadros ficam lentos enquanto a câmera anda, a cidade passa a ser
    // desenhada a cada dois quadros (nível 1) e depois também com menos pixels (nível 2). Não volta atrás
    const QL = [1, 1, 0.8];
    let tier = 0;
    const resize = () => {
      const r = pin.getBoundingClientRect();
      W = r.width; H = r.height;
      // no computador a cidade sai 1:1 com o CSS (as etiquetas são HTML e seguem nítidas); no celular, um pouco acima
      dpr = Math.min(mqMobile.matches ? 1.25 : 1, devicePixelRatio || 1) * QL[tier];
      if (W * H * dpr * dpr > 2.2e6) dpr = Math.sqrt(2.2e6 / (W * H));
      [cv, fx].forEach((c) => { c.width = Math.round(W * dpr); c.height = Math.round(H * dpr); });
      staticKey = '';
    };

    const routeLen = ROUTE.slice(1).reduce((acc, q, k) => acc + Math.hypot(q[0] - ROUTE[k][0], q[1] - ROUTE[k][1]), 0);
    const routeAt = (d) => {
      let left = d;
      for (let k = 1; k < ROUTE.length; k += 1) {
        const a = ROUTE[k - 1]; const b = ROUTE[k];
        const l = Math.hypot(b[0] - a[0], b[1] - a[1]);
        if (left <= l) return [lerp(a[0], b[0], left / l), lerp(a[1], b[1], left / l), k];
        left -= l;
      }
      return [ROUTE[ROUTE.length - 1][0], ROUTE[ROUTE.length - 1][1], ROUTE.length];
    };
    // o que a camada de luzes precisa saber de cada salão, medido no último desenho da cidade
    const SL = SALONS.map(() => ({ bx: 0, by: 0, tx: 0, ty: 0, w: 0, gx: 0, gy: 0, hr: 0, roof: new Float32Array(8), vis: false }));
    const vis = [];

    // a vitrine do salão escolhido: luz quente, caixilhos, a porta e o letreiro com o nome
    const SERIF = (getComputedStyle(document.documentElement).getPropertyValue('--serif') || 'serif').trim();
    const front = (g, it, h, a) => {
      if (C.camX <= it.x1) return;
      const X = it.x1 + 0.4; const ya = it.y0 + 6; const yb = it.y1 - 6;
      const z0 = 2; const z1 = h * 0.6;
      const pt = (x, y, z) => { P(x, y, z); return [PX, PY]; };
      const poly = (pts) => { g.beginPath(); g.moveTo(pts[0][0], pts[0][1]); for (let k = 1; k < pts.length; k += 1) g.lineTo(pts[k][0], pts[k][1]); g.closePath(); };
      const sc = (z) => Math.max(0.6, C.Z * PK * z);
      const xb = it.x1 - Math.min(46, (it.x1 - it.x0) * 0.64); const Y0 = it.y0 + 3; const Y1 = it.y1 - 3; const ZT = Math.min(h - 3, z1 + 7);
      const open = win(S.p, 0.958, 0.995);
      g.save();
      g.globalAlpha = a;
      const glass = [pt(X, ya, z0), pt(X, yb, z0), pt(X, yb, z1), pt(X, ya, z1)];
      poly(glass); g.clip();
      g.fillStyle = '#4A1C30'; g.fill();
      // o fundo, as paredes, o piso e o teto
      let gp = pt(xb, Y0, 0); const gq = pt(xb, Y0, ZT);
      let gr = g.createLinearGradient(0, gp[1], 0, gq[1]);
      gr.addColorStop(0, '#E2A2B4'); gr.addColorStop(0.55, '#F2C3C8'); gr.addColorStop(1, '#F7D6D2');
      poly([pt(xb, Y0, 0), pt(xb, Y1, 0), pt(xb, Y1, ZT), pt(xb, Y0, ZT)]); g.fillStyle = gr; g.fill();
      poly([pt(X, Y0, 0), pt(xb, Y0, 0), pt(xb, Y0, ZT), pt(X, Y0, ZT)]); g.fillStyle = '#D78EA5'; g.fill();
      poly([pt(X, Y1, 0), pt(xb, Y1, 0), pt(xb, Y1, ZT), pt(X, Y1, ZT)]); g.fillStyle = '#CC8199'; g.fill();
      gp = pt(X, (Y0 + Y1) / 2, 0.3); const gb = pt(xb, (Y0 + Y1) / 2, 0.3);
      gr = g.createLinearGradient(gp[0], gp[1], gb[0], gb[1]);
      gr.addColorStop(0, '#C48A8E'); gr.addColorStop(1, '#8E5466');
      poly([pt(X, Y0, 0.3), pt(X, Y1, 0.3), pt(xb, Y1, 0.3), pt(xb, Y0, 0.3)]); g.fillStyle = gr; g.fill();
      g.beginPath();
      for (let k = 1; k < 6; k += 1) { const xx = lerp(xb, X, k / 6); mv(g, xx, Y0, 0.35); ln(g, xx, Y1, 0.35); }
      g.strokeStyle = 'rgba(255, 220, 226, .16)'; g.lineWidth = sc(0.25); g.stroke();
      poly([pt(X, Y0, ZT), pt(X, Y1, ZT), pt(xb, Y1, ZT), pt(xb, Y0, ZT)]); g.fillStyle = '#3E1729'; g.fill();
      // três espelhos em arco no fundo, com a moldura cor de bronze
      const MY = [0.2, 0.5, 0.8].map((u) => lerp(Y0 + 4, Y1 - 4, u));
      const mw = (Y1 - Y0) * 0.1; const mz0 = 5; const mz1 = z1 - 1.2;
      MY.forEach((yc) => {
        const pts = [pt(xb + 0.3, yc - mw, mz0), pt(xb + 0.3, yc + mw, mz0)];
        for (let k = 0; k <= 12; k += 1) { const t = (k / 12) * Math.PI; pts.push(pt(xb + 0.3, yc + mw * Math.cos(t), mz1 - mw + mw * Math.sin(t))); }
        poly(pts);
        const m0 = pt(xb, yc, mz0); const m1 = pt(xb, yc, mz1);
        const mg = g.createLinearGradient(m0[0] - 20, m1[1], m0[0] + 20, m0[1]);
        mg.addColorStop(0, '#FFF2F5'); mg.addColorStop(0.5, '#E9C6D4'); mg.addColorStop(1, '#C996B0');
        g.fillStyle = mg; g.fill();
        g.strokeStyle = '#B98A6E'; g.lineWidth = sc(0.9); g.stroke();
      });
      // as cadeiras, de costas para quem chega, viradas para os espelhos
      const xc = lerp(xb, X, 0.4);
      MY.forEach((yc) => {
        g.beginPath(); mv(g, xc, yc, 0.4); ln(g, xc, yc, 7); g.strokeStyle = '#2A0E1C'; g.lineWidth = sc(1.2); g.stroke();
        const c0 = pt(xc, yc, 0.4); const cr = sc(4.2);
        g.beginPath(); g.ellipse(c0[0], c0[1], cr, cr * 0.32, 0, 0, Math.PI * 2); g.fillStyle = '#2A0E1C'; g.fill();
        poly([pt(xc - 3.5, yc - 5, 8), pt(xc - 3.5, yc + 5, 8), pt(xc + 4, yc + 5, 8), pt(xc + 4, yc - 5, 8)]); g.fillStyle = '#6B2A47'; g.fill();
        poly([pt(xc + 4, yc - 5, 7), pt(xc + 4, yc + 5, 7), pt(xc + 4, yc + 5, 19), pt(xc + 4, yc - 5, 19)]); g.fillStyle = '#4C1C33'; g.fill();
        g.strokeStyle = 'rgba(255, 196, 214, .5)'; g.lineWidth = sc(0.35); g.stroke();
      });
      // o balcão perto da entrada e uma planta do outro lado
      poly([pt(X - 3, Y0, 0.4), pt(X - 3, Y0 + 15, 0.4), pt(X - 3, Y0 + 15, 10), pt(X - 3, Y0, 10)]); g.fillStyle = '#5A2240'; g.fill();
      poly([pt(X - 3, Y0, 10), pt(X - 3, Y0 + 15, 10), pt(X - 12, Y0 + 15, 10), pt(X - 12, Y0, 10)]); g.fillStyle = '#F0D2D6'; g.fill();
      const pl0 = pt(X - 5, Y1 - 5, 4); const pr0 = sc(3.4);
      poly([pt(X - 3, Y1 - 8, 0.4), pt(X - 3, Y1 - 2, 0.4), pt(X - 3, Y1 - 2, 4), pt(X - 3, Y1 - 8, 4)]); g.fillStyle = '#D8B8A8'; g.fill();
      [[0, -1.4, 1], [-0.9, -0.6, 0.8], [0.9, -0.5, 0.8], [0, -2.3, 0.7]].forEach(([dx, dy, k]) => {
        g.beginPath(); g.arc(pl0[0] + dx * pr0, pl0[1] + dy * pr0, pr0 * k, 0, Math.PI * 2); g.fillStyle = '#2F5A44'; g.fill();
      });
      // a luz: pendentes sobre as cadeiras, as lâmpadas dos espelhos e o brilho quente no fundo
      g.globalCompositeOperation = 'lighter';
      MY.forEach((yc) => {
        g.beginPath(); mv(g, xc - 1, yc, ZT); ln(g, xc - 1, yc, z1 - 3.4); g.strokeStyle = 'rgba(255, 220, 200, .5)'; g.lineWidth = sc(0.25); g.stroke();
        const L0 = pt(xc - 1, yc, z1 - 4); const lr = sc(15);
        const lg = g.createRadialGradient(L0[0], L0[1], 0, L0[0], L0[1], lr);
        lg.addColorStop(0, 'rgba(255, 236, 214, .95)'); lg.addColorStop(0.08, 'rgba(255, 214, 190, .6)'); lg.addColorStop(1, 'rgba(255, 170, 160, 0)');
        g.fillStyle = lg; g.fillRect(L0[0] - lr, L0[1] - lr, lr * 2, lr * 2);
        for (let k = 0; k <= 4; k += 1) {
          const t = (k / 4) * Math.PI; const B = pt(xb + 0.5, yc + (mw + 1.2) * Math.cos(t), mz1 - mw + (mw + 1.2) * Math.sin(t)); const br = sc(2.2);
          const bg2 = g.createRadialGradient(B[0], B[1], 0, B[0], B[1], br);
          bg2.addColorStop(0, 'rgba(255, 244, 230, .95)'); bg2.addColorStop(1, 'rgba(255, 214, 190, 0)');
          g.fillStyle = bg2; g.fillRect(B[0] - br, B[1] - br, br * 2, br * 2);
        }
      });
      g.restore();
      g.save();
      g.globalAlpha = a;
      // o reflexo no vidro
      const R0 = pt(X, ya, z1); const R1 = pt(X, yb, z0);
      gr = g.createLinearGradient(R0[0], R0[1], R1[0], R1[1]);
      gr.addColorStop(0.18, 'rgba(255, 240, 246, 0)'); gr.addColorStop(0.3, 'rgba(255, 240, 246, .14)'); gr.addColorStop(0.36, 'rgba(255, 240, 246, 0)');
      gr.addColorStop(0.62, 'rgba(255, 240, 246, 0)'); gr.addColorStop(0.68, 'rgba(255, 240, 246, .08)'); gr.addColorStop(0.74, 'rgba(255, 240, 246, 0)');
      poly(glass); g.fillStyle = gr; g.fill();
      // caixilhos e a porta de correr, que abre quando você chega
      const dy0 = lerp(ya, yb, 0.42); const dy1 = lerp(ya, yb, 0.58); const sl = (dy1 - dy0) * 0.92 * (1 - (1 - open) ** 3);
      g.beginPath();
      [0.25, 0.75].forEach((u) => { const yy = lerp(ya, yb, u); mv(g, X, yy, z0); ln(g, X, yy, z1); });
      g.strokeStyle = 'rgba(40, 12, 26, .9)'; g.lineWidth = sc(1.1); g.stroke();
      poly([pt(X + 0.3, dy0 - sl, z0), pt(X + 0.3, dy1 - sl, z0), pt(X + 0.3, dy1 - sl, z1), pt(X + 0.3, dy0 - sl, z1)]);
      g.fillStyle = 'rgba(255, 238, 232, .14)'; g.fill();
      g.strokeStyle = 'rgba(40, 12, 26, .95)'; g.lineWidth = sc(1.3); g.stroke();
      const hd = pt(X + 0.4, dy1 - sl - 1.6, z1 * 0.45); g.fillStyle = '#C9A27E'; g.fillRect(hd[0] - sc(0.4), hd[1] - sc(2.4), sc(0.8), sc(4.8));
      // o toldo, com um filete de luz na borda
      poly([pt(X, ya - 4, z1 + 3), pt(X, yb + 4, z1 + 3), pt(X + 7, yb + 4, z1 + 1.4), pt(X + 7, ya - 4, z1 + 1.4)]);
      g.fillStyle = '#240A18'; g.fill();
      g.beginPath(); mv(g, X + 7, ya - 4, z1 + 1.4); ln(g, X + 7, yb + 4, z1 + 1.4);
      g.strokeStyle = 'rgba(255, 190, 214, .85)'; g.lineWidth = sc(0.5); g.stroke();
      // o letreiro
      const s0 = h * 0.7; const s1 = h * 0.93;
      const E = pt(X, ya - 3, s0); const F = pt(X, yb + 3, s0); const Gg = pt(X, yb + 3, s1); const Hh = pt(X, ya - 3, s1);
      poly([E, F, Gg, Hh]); g.fillStyle = 'rgba(30, 8, 21, .97)'; g.fill();
      g.strokeStyle = 'rgba(255, 190, 214, .7)'; g.lineWidth = sc(0.35); g.stroke();
      const mid = pt(X, (ya + yb) / 2, (s0 + s1) / 2); const top = pt(X, (ya + yb) / 2, s1); const bot = pt(X, (ya + yb) / 2, s0);
      const bw = Math.hypot(F[0] - E[0], F[1] - E[1]); const bh = Math.hypot(top[0] - bot[0], top[1] - bot[1]);
      let fs = bh * 0.56;
      g.font = `italic 400 ${fs.toFixed(1)}px ${SERIF}`;
      const tw = g.measureText('Studio Bela Flor').width;
      if (tw > bw * 0.84) { fs *= (bw * 0.84) / tw; g.font = `italic 400 ${fs.toFixed(1)}px ${SERIF}`; }
      if (fs > 4) {
        g.textAlign = 'center'; g.textBaseline = 'middle';
        g.shadowColor = 'rgba(255, 160, 196, .95)'; g.shadowBlur = fs * 0.7;
        g.fillStyle = '#FFE8F0'; g.fillText('Studio Bela Flor', mid[0], mid[1]);
        g.shadowBlur = 0;
      }
      g.restore();
    };

    /* ---------- a cidade parada: só redesenha quando a câmera anda ---------- */
    const renderStatic = () => {
      const p = S.p;
      setCam(p);
      const g = ctx;
      g.setTransform(dpr, 0, 0, dpr, 0, 0);
      g.globalCompositeOperation = 'source-over';
      const hy = clamp(C.hy, -H * 2, H);
      const radar = 0;
      const route = win(p, 0.64, 0.69);
      const wave = 0;
      const fade = 0;
      const rf = 1 - 0.8 * win(p, 0.93, 0.99); const hf = 1 - win(p, 0.9, 0.96);
      const S0 = SALONS[0]; const WR = 0;
      const arr = win(p, 0.86, 0.97);
      let gr = g.createLinearGradient(0, hy - H * 0.8, 0, hy);
      gr.addColorStop(0, '#0B0409'); gr.addColorStop(0.62, '#240C1B'); gr.addColorStop(1, '#5C1F3C');
      g.fillStyle = gr; g.fillRect(0, 0, W, Math.max(0, hy));
      g.fillStyle = '#1D0C16'; g.fillRect(0, Math.max(0, hy), W, H);
      g.beginPath(); world.blocks.forEach((b) => { if (!b.park) quad(g, b.x0, b.y0, b.x1, b.y1, 0); });
      g.fillStyle = '#130810'; g.fill();
      g.beginPath(); world.park.forEach((b) => quad(g, b.x0, b.y0, b.x1, b.y1, 0));
      g.fillStyle = '#16100F'; g.fill();
      g.beginPath();
      mv(g, -700, 868, 0);
      for (let x = -630; x <= 2100; x += 70) ln(g, x, 868 + Math.sin(x / 130) * 12, 0);
      for (let x = 2100; x >= -700; x -= 70) ln(g, x, 1010 + Math.sin(x / 160) * 10, 0);
      g.closePath(); g.fillStyle = '#0D0918'; g.fill();

      // ruas acesas e postes
      const lt = S.lights;
      g.globalCompositeOperation = 'lighter';
      g.beginPath(); mv(g, 700, -660, 0); ln(g, 700, 840, 0); mv(g, -520, 500, 0); ln(g, 1920, 500, 0);
      g.strokeStyle = `rgba(255, 170, 140, ${0.08 * lt})`; g.lineWidth = Math.max(4, C.Z * 20); g.stroke();
      g.beginPath();
      XS.forEach((x) => { if (x !== 700) { mv(g, x, -650, 0); ln(g, x, 830, 0); } });
      YS.forEach((y) => { if (y !== 500) { mv(g, -510, y, 0); ln(g, 1910, y, 0); } });
      g.strokeStyle = `rgba(255, 170, 150, ${0.05 * lt})`; g.lineWidth = Math.max(2, C.Z * 9); g.stroke();
      // os postes num desenho só: um caminho com todos os quadradinhos
      g.fillStyle = `rgba(255, 210, 170, ${0.55 * lt})`;
      g.beginPath();
      const lamp = (x, y) => { P(x, y, 2); if (PY <= hy || PX < -4 || PX > W + 4 || PY > H + 4) return; const r = clamp(C.Z * PK * 1.3, 0.7, 2.4); g.rect(PX - r, PY - r, r * 2, r * 2); };
      for (let y = -640; y < 830; y += 46) { lamp(683, y); lamp(717, y + 23); }
      for (let x = -500; x < 1900; x += 46) { lamp(x, 483); lamp(x + 23, 517); }
      g.fill();
      g.beginPath();
      for (let x = -680; x < 2080; x += 110) { const yy = 930 + Math.sin(x / 70) * 30; mv(g, x, yy, 0); ln(g, x + 34, yy, 0); }
      g.strokeStyle = `rgba(250, 200, 220, ${0.12 * lt})`; g.lineWidth = Math.max(0.6, C.Z * 1.6); g.stroke();

      // de você saem linhas finas até cada salão, um de cada vez, do mais perto ao mais longe
      const lf = 1 - win(p, 0.42, 0.47);
      if (radar > 0 && lf > 0) {
        g.setLineDash([Math.max(2, C.Z * 5), Math.max(3, C.Z * 7)]);
        g.lineCap = 'round';
        RANK.forEach((i) => {
          const c = conn(i, radar);
          if (c <= 0) return;
          const sal = SALONS[i];
          const ex = YOU.x + (sal.x - YOU.x) * c; const ey = YOU.y + (sal.y - YOU.y) * c;
          g.beginPath(); mv(g, YOU.x, YOU.y, 0.5); ln(g, ex, ey, 0.5);
          g.strokeStyle = `rgba(255, 200, 222, ${0.62 * lf})`; g.lineWidth = Math.max(1, C.Z * 1.7); g.stroke();
        });
        g.setLineDash([]);
      }
      if (wave > 0 && wave < 1) {
        g.beginPath();
        for (let k = 0; k <= 96; k += 1) { const a = (k / 96) * Math.PI * 2; (k ? ln : mv)(g, S0.x + Math.cos(a) * WR, S0.y + Math.sin(a) * WR, 0.5); }
        g.closePath();
        const a = (1 - wave) * (1 - fade);
        g.strokeStyle = `rgba(229, 140, 175, ${0.16 * a})`; g.lineWidth = Math.max(10, C.Z * 28); g.stroke();
        g.strokeStyle = `rgba(255, 218, 232, ${0.72 * a})`; g.lineWidth = Math.max(1.2, C.Z * 2.2); g.stroke();
      }
      g.globalCompositeOperation = 'source-over';

      // prédios, do fundo para a frente
      vis.length = 0;
      fid += 1;
      const items = world.items;
      for (let n = 0; n < items.length; n += 1) {
        const it = items[n];
        const gg0 = clamp((S.grow * 1.6 - it.delay) / 0.9, 0, 1);
        const gg = 1 - (1 - gg0) ** 3;
        if (gg <= 0) continue;
        P(it.cx, it.cy, 0);
        if (PX < -220 || PX > W + 220 || PY < hy - 40 || PY > H + 260) continue;
        it.k = PK; it.g = gg; it.hh = it.h * gg; it.fid = fid;
        it.depth = (it.cx - C.x) * C.s + (it.cy - C.y) * C.c;
        vis.push(it);
      }
      vis.sort((a, b) => a.depth - b.depth);
      for (let n = 0; n < vis.length; n += 1) {
        const it = vis[n];
        if (it.t === 'tree') {
          const rr = it.r * it.g * C.Z * it.k * 0.8;
          if (rr < 0.8) continue;
          P(it.x, it.y, it.hh + it.r * 0.6);
          g.beginPath(); g.arc(PX, PY, rr, 0, Math.PI * 2);
          g.fillStyle = it.c ? '#221020' : '#291425'; g.fill();
          continue;
        }
        const fg = clamp((-it.depth - 120) / 900, 0, 0.66);
        const lv = Math.min(3, Math.round(fg / 0.22));
        const h = it.hh;
        const x0 = it.x0; const y0 = it.y0; const x1 = it.x1; const y1 = it.y1;
        // faces que olham para a câmera. Num prédio que aparece com menos de 3 px de altura, as faces viram um
        // fio que não se vê: fica só o telhado, e o desenho economiza dois preenchimentos
        let f0 = -1; let f1 = -1;
        const ph = h * C.Z * it.k * C.CP;
        const flat = ph < 3 && it.salon == null;
        for (let k = 0; k < 4 && !flat; k += 1) {
          const nx = SIDES[k][0]; const ny = SIDES[k][1];
          const ax2 = k === 0 ? x0 : k === 1 ? x1 : k === 2 ? x1 : x0;
          const ay2 = k === 0 ? y0 : k === 1 ? y0 : k === 2 ? y1 : y1;
          const bx2 = k === 0 ? x1 : k === 1 ? x1 : k === 2 ? x0 : x0;
          const by2 = k === 0 ? y0 : k === 1 ? y1 : k === 2 ? y1 : y0;
          if (nx * (C.camX - (ax2 + bx2) / 2) + ny * (C.camY - (ay2 + by2) / 2) <= 0) continue;
          g.beginPath(); mv(g, ax2, ay2, 0); ln(g, bx2, by2, 0); ln(g, bx2, by2, h); ln(g, ax2, ay2, h); g.closePath();
          g.fillStyle = it.sideF[lv][k]; g.fill();
          if (f0 < 0) f0 = k; else f1 = k;
        }
        // janelas acesas, andar por andar (só quando o prédio aparece grande o bastante)
        const on = clamp((S.lights * 1.4 - it.ld * 0.5) / 0.5, 0, 1) * (1 - fg * 0.85);
        const boost = wave > 0 ? clamp((WR - Math.hypot(it.cx - S0.x, it.cy - S0.y)) / 320, 0, 1) * (1 - wave * 0.5) : 0;
        if (on > 0 && ph > 8 && f0 >= 0) {
          g.beginPath();
          let fl = 0; let any = false;
          for (let z = 7; z < h - 5; z += 12) {
            fl += 1;
            if (it.salon == null && ((fl * 7 + Math.floor(it.wo)) % 10) / 10 > it.lit + boost * 0.35) continue;
            any = true;
            for (let q = 0; q < 2; q += 1) {
              const k = q ? f1 : f0;
              if (k < 0) continue;
              const ax2 = k === 0 ? x0 : k === 1 ? x1 : k === 2 ? x1 : x0;
              const ay2 = k === 0 ? y0 : k === 1 ? y0 : k === 2 ? y1 : y1;
              const bx2 = k === 0 ? x1 : k === 1 ? x1 : k === 2 ? x0 : x0;
              const by2 = k === 0 ? y0 : k === 1 ? y1 : k === 2 ? y1 : y0;
              mv(g, lerp(ax2, bx2, 0.12), lerp(ay2, by2, 0.12), z); ln(g, lerp(ax2, bx2, 0.88), lerp(ay2, by2, 0.88), z);
            }
          }
          if (any) {
            // janelas pequenas demais para o tracejado aparecer viram uma linha contínua, mais fraca: tracejar custa caro
            const dash = Math.max(2, C.Z * it.k * 5.2);
            const dashed = dash >= 4.4 || it.salon != null;
            if (dashed) { g.setLineDash([dash, dash * 0.7]); g.lineDashOffset = it.wo * dash; }
            g.strokeStyle = `${it.winCol}${Math.min(0.95, (it.salon != null ? 0.8 : 0.5) * on * (1 + boost * 0.7) * (dashed ? 1 : 0.62)).toFixed(3)})`;
            g.lineWidth = Math.max(0.7, C.Z * it.k * 2); g.stroke();
            if (dashed) g.setLineDash([]);
          }
        }
        if (it.salon === 0 && arr > 0) front(g, it, h, arr);
        g.beginPath(); quad(g, x0, y0, x1, y1, h);
        g.fillStyle = it.topF[lv]; g.fill();
        if (it.salon != null) {
          const ig = (it.ig || 0) * S.lights * (1 - fade);
          if (ig > 0.02) {
            g.fillStyle = `rgba(214, 80, 130, ${(0.46 * ig).toFixed(3)})`; g.fill();
            g.strokeStyle = `rgba(255, 214, 228, ${(0.6 * ig).toFixed(3)})`; g.lineWidth = 1.2; g.stroke();
          }
          const sl = SL[it.salon];
          P(x0, y0, h); sl.roof[0] = PX; sl.roof[1] = PY; P(x1, y0, h); sl.roof[2] = PX; sl.roof[3] = PY;
          P(x1, y1, h); sl.roof[4] = PX; sl.roof[5] = PY; P(x0, y1, h); sl.roof[6] = PX; sl.roof[7] = PY;
        }
      }

      // o caminho até o salão, traçado conforme a rolagem
      let headX = 0; let headY = 0;
      if (route > 0) {
        g.globalCompositeOperation = 'lighter';
        let left = route * routeLen;
        g.beginPath(); mv(g, ROUTE[0][0], ROUTE[0][1], 1);
        for (let k = 1; k < ROUTE.length && left > 0; k += 1) {
          const a = ROUTE[k - 1]; const b = ROUTE[k];
          const l = Math.hypot(b[0] - a[0], b[1] - a[1]);
          const f = Math.min(1, left / l);
          for (let q = 1; q <= 6; q += 1) { const ff = (q / 6) * f; ln(g, lerp(a[0], b[0], ff), lerp(a[1], b[1], ff), 1); }
          left -= l;
        }
        headX = PX; headY = PY;
        const rfade = rf;
        g.lineJoin = 'round'; g.lineCap = 'round';
        g.strokeStyle = `rgba(229, 120, 160, ${0.22 * rfade})`; g.lineWidth = clamp(C.Z * 14, 8, 30); g.stroke();
        g.strokeStyle = `rgba(255, 200, 220, ${0.95 * rfade})`; g.lineWidth = clamp(C.Z * 3.2, 2, 7); g.stroke();
        g.fillStyle = `rgba(255, 170, 200, ${0.25 * rfade * hf})`;
        g.beginPath(); g.arc(headX, headY, clamp(C.Z * 14, 10, 34), 0, Math.PI * 2); g.fill();
        g.fillStyle = `rgba(255, 240, 246, ${rfade * hf})`;
        g.beginPath(); g.arc(headX, headY, clamp(C.Z * 4, 3, 9), 0, Math.PI * 2); g.fill();
        g.globalCompositeOperation = 'source-over';
      }

      // névoa rosada no horizonte e escuro no fim
      if (hy > -H) {
        gr = g.createLinearGradient(0, hy - 2, 0, hy + H * 0.34);
        const fogA = 1 - 0.7 * win(p, 0.9, 1);
        gr.addColorStop(0, `rgba(92, 31, 60, ${fogA})`); gr.addColorStop(0.25, `rgba(60, 20, 42, ${0.7 * fogA})`); gr.addColorStop(1, 'rgba(29, 12, 22, 0)');
        g.fillStyle = gr; g.fillRect(0, hy - 2, W, H * 0.34 + 2);
      }
      if (fade > 0) { g.fillStyle = `rgba(18, 6, 13, ${fade * 0.96})`; g.fillRect(0, 0, W, H); }

      // posições que a camada de luzes e os textos usam
      SALONS.forEach((sal, i) => {
        const b = salonB[i]; const sl = SL[i];
        sl.vis = !!(b && b.fid === fid);
        if (!sl.vis) return;
        P(sal.x, sal.y, b.hh); sl.bx = PX; sl.by = PY; const k = PK;
        P(sal.x, sal.y, b.hh + 190); sl.tx = PX; sl.ty = PY;
        sl.w = Math.max(3, C.Z * k * 20);
        P(sal.x, sal.y, 0); sl.gx = PX; sl.gy = PY; sl.hr = Math.max(10, C.Z * PK * 90);
      });
      placeDom(p, route, radar, headX, headY);
    };

    /* ---------- pinos, você, a etiqueta do caminho e os avisos ---------- */
    const RANK = SALONS.map((sal, i) => [i, Math.hypot(sal.x - YOU.x, sal.y - YOU.y)]).sort((a, b) => a[1] - b[1]).map((q) => q[0]);
    const conn = () => 0;
    // só acendem os salões com horário hoje, do mais perto ao mais longe
    const TODAY = SALONS.map((s) => /^\d/.test(s.next));
    const RANKT = RANK.filter((i) => TODAY[i]);
    const litAt = (i, p) => { const r = RANKT.indexOf(i); return r >= 0 && p >= 0.17 + r * 0.045; };
    const wasLit = SALONS.map(() => false);
    let litN = -1; const youN = $('span', you);
    const tLine = $('.fp-tag span', pins[0]);
    const nts = $$('.film-nt', sec);
    let tState = '';
    const T_TEXT = { free: 'Livre hoje, 16:30', pick: 'Hoje, com a Ana Paula', booked: 'Marcado: hoje, 16:30', here: 'Você chegou. Ana Paula te espera' };
    const slotsEl = document.createElement('em');
    slotsEl.className = 'fp-slots'; slotsEl.setAttribute('aria-hidden', 'true');
    slotsEl.innerHTML = '<i>16:30</i><i>17:15</i><i>18:00</i>';
    $('.fp-tag', pins[0]).appendChild(slotsEl);
    const placeDom = (p) => {
      const route = win(p, 0.64, 0.69);
      // o aviso que está na tela: a etiqueta do salão não passa por baixo dele (lido antes de mexer em qualquer posição)
      const ntOn = nts.find((n) => n.classList.contains('is-on'));
      const ntR = ntOn ? { x0: ntOn.parentNode.offsetLeft, y0: ntOn.parentNode.offsetTop, x1: ntOn.parentNode.offsetLeft + ntOn.parentNode.offsetWidth, y1: ntOn.parentNode.offsetTop + ntOn.offsetHeight + 8 } : null;
      P(YOU.x, YOU.y, 0);
      you.style.transform = `translate3d(${PX.toFixed(1)}px, ${PY.toFixed(1)}px, 0)`;
      const youOn = p > 0.1 && p < 0.7;
      you.classList.toggle('is-on', youOn);
      you.classList.toggle('is-flip', !mqMobile.matches && PX > W - 200);
      you.classList.toggle('is-count', p > 0.16 && p < 0.42);
      // o nome de você e a contagem ocupam lugar: nenhum nome de salão aparece por cima
      const placed = !youOn ? [] : mqMobile.matches ? [{ x0: PX - 92, x1: PX + 92, y0: PY - 14, y1: PY + 52 }] : [{ x0: PX - 12, x1: PX + 178, y0: PY - 26, y1: PY + 26 }];
      let nLit = 0;
      const drop = win(p, 0.05, 0.14);
      const book = p >= 0.42;
      SALONS.forEach((sal, i) => {
        const b = salonB[i]; const li = pins[i];
        P(sal.x, sal.y, (b ? b.hh || 0 : 0) + 6);
        const x = PX; const y = PY;
        li.style.transform = `translate3d(${x.toFixed(1)}px, ${y.toFixed(1)}px, 0)`;
        const isT = i === 0;
        const lit = litAt(i, p);
        if (lit) nLit += 1;
        // cada salão que acende dá um pulo de leve, para o olho acompanhar a passada
        if (lit && !wasLit[i] && anim) { li.classList.remove('is-new'); void li.offsetWidth; li.classList.add('is-new'); }
        wasLit[i] = lit;
        const onMap = drop > (i / SALONS.length) * 0.8 && (!book || isT);
        li.classList.toggle('is-on', onMap);
        li.classList.toggle('is-lit', lit && !book);
        li.classList.toggle('is-off', p > 0.2 && !TODAY[i] && !book);
        li.classList.toggle('is-target', isT && book);
        let target = 0.3;
        if (p > 0.15) target = lit ? 1 : 0.18;
        if (book) target = isT ? 1 : 0.08;
        if (b) b.igT = target;
        const inside = x > 16 && x < W - 16 && y > 70 && y < (mqMobile.matches ? H * 0.62 : H - 30);
        const tag = { x0: x - 84, x1: x + 84, y0: y - 60, y1: y - 12 };
        const clash = placed.some((q) => tag.x0 < q.x1 && tag.x1 > q.x0 && tag.y0 < q.y1 && tag.y1 > q.y0);
        const named = (lit && !book) || (isT && book);
        const underNt = ntR && tag.x0 < ntR.x1 && tag.x1 > ntR.x0 && tag.y0 < ntR.y1 && tag.y1 > ntR.y0;
        li.classList.toggle('is-compact', ((clash || !inside || !named) && !(isT && book)) || underNt);
        if (onMap && named && !clash) placed.push(tag);
      });
      if (nLit !== litN) { litN = nLit; youN.textContent = nLit === 1 ? '1 salão com horário hoje' : `${nLit} salões com horário hoje`; }
      // a etiqueta do salão conta a marcação: livre, marcando, marcado e, no fim, a chegada
      const st = p < 0.462 ? 'free' : p < 0.49 ? 'pick' : p < 0.955 ? 'booked' : 'here';
      pins[0].classList.toggle('is-tap', p >= 0.478 && p < 0.49);
      if (st !== tState) {
        tState = st; tLine.textContent = T_TEXT[st];
        ['pick', 'booked', 'here'].forEach((k) => pins[0].classList.toggle(`is-${k}`, k === st || (k === 'booked' && st === 'here')));
      }
      // a distância aparece com o caminho e some quando a câmera já está andando
      if (p > 0.645 && p < 0.7) {
        P(612, 320, 1);
        routeEl.style.transform = `translate3d(${PX.toFixed(1)}px, ${PY.toFixed(1)}px, 0)`;
        routeEl.classList.add('is-on');
        routeD.textContent = `${Math.round((route * 800) / 10) * 10} m`;
      } else routeEl.classList.remove('is-on');
      // os avisos da Horélia: a confirmação logo depois de marcar e o lembrete na hora de sair
      if (nts[0]) nts[0].classList.toggle('is-on', p >= 0.497 && p < 0.585);
      if (nts[1]) nts[1].classList.toggle('is-on', p >= 0.6 && p < 0.69);
      door.style.visibility = 'hidden';
      sec.classList.toggle('is-deep', p > 0.08);
      sec.classList.toggle('is-cine', p > 0.69 && p < 0.999);
    };

    /* ---------- a camada de luzes: o que se mexe a cada quadro ---------- */
    const carPos = [];
    const renderFx = (dt) => {
      const g = fxc;
      g.setTransform(dpr, 0, 0, dpr, 0, 0);
      g.clearRect(0, 0, W, H);
      g.globalCompositeOperation = 'lighter';
      const p = S.p; const fade = 0;
      const pulse = 0.85 + Math.sin(S.t * 0.0022) * 0.15;
      // telhado aceso e a coluna de luz de cada salão
      SALONS.forEach((sal, i) => {
        const b = salonB[i]; const sl = SL[i];
        if (!b || !sl.vis) return;
        b.ig += ((b.igT == null ? 0.3 : b.igT) - b.ig) * Math.min(1, dt * 0.004);
        const ig = b.ig * S.lights * (1 - fade) * (i === 0 ? 1 - win(p, 0.9, 0.97) : 1);
        if (ig < 0.02) return;
        const hgt = 0.55 + ig * 0.45;
        const tx = lerp(sl.bx, sl.tx, hgt); const ty = lerp(sl.by, sl.ty, hgt);
        const gr = g.createLinearGradient(sl.bx, sl.by, tx, ty);
        gr.addColorStop(0, `rgba(255, 170, 200, ${0.5 * ig * pulse})`); gr.addColorStop(1, 'rgba(255, 170, 200, 0)');
        g.fillStyle = gr;
        const w = sl.w * (0.8 + ig * 0.4);
        g.beginPath(); g.moveTo(sl.bx - w, sl.by); g.lineTo(sl.bx + w, sl.by); g.lineTo(tx + w * 0.3, ty); g.lineTo(tx - w * 0.3, ty); g.closePath(); g.fill();
        const hr = sl.hr * (0.8 + ig * 0.4);
        const rg = g.createRadialGradient(sl.gx, sl.gy, 0, sl.gx, sl.gy, hr);
        rg.addColorStop(0, `rgba(229, 120, 160, ${0.3 * ig})`); rg.addColorStop(1, 'rgba(229, 120, 160, 0)');
        g.fillStyle = rg; g.fillRect(sl.gx - hr, sl.gy - hr, hr * 2, hr * 2);
      });
      // carros: só com a câmera alta, quando os prédios não escondem as ruas
      const carA = clamp((C.pitch - 0.86) / 0.2, 0, 1) * S.lights * (1 - fade);
      if (carA > 0.02) {
        // faróis e lanternas em quatro desenhos (núcleo e halo de cada cor), não dois por carro
        const cars = world.cars; const n = mqMobile.matches ? 24 : cars.length;
        const pos = carPos; pos.length = 0;
        for (let k = 0; k < n; k += 1) {
          const car = cars[k];
          car.u = (car.u + car.sp * car.dir * dt * 0.001 + 1) % 1;
          if (car.v) P(car.line + car.off, lerp(-650, 830, car.u), 1.5); else P(lerp(-510, 1910, car.u), car.line + car.off, 1.5);
          if (PX < -10 || PX > W + 10 || PY < -10 || PY > H + 10) continue;
          pos.push(PX, PY, Math.max(0.8, C.Z * PK * 1.6), car.dir);
        }
        [[1, 1, `rgba(255, 220, 190, ${0.13 * carA})`, 3], [-1, 1, `rgba(255, 90, 120, ${0.11 * carA})`, 3], [1, 0, `rgba(255, 236, 214, ${0.85 * carA})`, 1], [-1, 0, `rgba(255, 92, 120, ${0.8 * carA})`, 1]].forEach(([dir, , col, m]) => {
          g.beginPath();
          for (let k = 0; k < pos.length; k += 4) { if ((pos[k + 3] > 0 ? 1 : -1) !== dir) continue; const r = pos[k + 2] * m; g.rect(pos[k] - r, pos[k + 1] - r, r * 2, r * 2); }
          g.fillStyle = col; g.fill();
        });
      }
      // a luz da vitrine cai na calçada
      const arr = win(p, 0.86, 0.97);
      if (arr > 0 && SL[0].vis) {
        P(salonB[0].x1 + 16, SALONS[0].y, 0);
        const rr = clamp(C.Z * PK * 46, 30, 300);
        const rg = g.createRadialGradient(PX, PY, 0, PX, PY, rr);
        rg.addColorStop(0, `rgba(255, 206, 196, ${0.3 * arr})`); rg.addColorStop(1, 'rgba(255, 170, 200, 0)');
        g.fillStyle = rg; g.fillRect(PX - rr, PY - rr, rr * 2, rr * 2);
      }
      // depois de traçado, um pulso de luz percorre o caminho; no voo, é você que anda por ele até a porta
      const route = win(p, 0.64, 0.69);
      if (route >= 1 && p < FA) {
        const ph = (S.t * 0.00035) % 1;
        const a0 = routeAt(Math.max(0, ph - 0.18) * routeLen); const a1 = routeAt(ph * routeLen);
        P(a0[0], a0[1], 1); const ax = PX; const ay = PY;
        P(a1[0], a1[1], 1); const bx = PX; const by = PY;
        const gr = g.createLinearGradient(ax, ay, bx, by);
        gr.addColorStop(0, 'rgba(255,255,255,0)'); gr.addColorStop(1, 'rgba(255,255,255,.9)');
        g.beginPath(); g.moveTo(ax, ay);
        for (let k = a0[2]; k < a1[2]; k += 1) ln(g, ROUTE[k][0], ROUTE[k][1], 1);
        g.lineTo(bx, by);
        g.lineCap = 'round'; g.strokeStyle = gr; g.lineWidth = Math.max(2.5, C.Z * 3.6); g.stroke();
      }
      if (p >= FA) {
        const u = ease(clamp((p - FA) / (FB - FA), 0, 1));
        const d = u * routeLen;
        const tail = routeAt(Math.max(0, d - 70)); const head = routeAt(d);
        P(tail[0], tail[1], 1.5); const ax = PX; const ay = PY;
        P(head[0], head[1], 1.5); const bx = PX; const by = PY;
        const gr = g.createLinearGradient(ax, ay, bx, by);
        gr.addColorStop(0, 'rgba(255,200,222,0)'); gr.addColorStop(1, 'rgba(255,236,244,.95)');
        g.beginPath(); g.moveTo(ax, ay);
        for (let k = tail[2]; k < head[2]; k += 1) ln(g, ROUTE[k][0], ROUTE[k][1], 1.5);
        g.lineTo(bx, by);
        g.lineCap = 'round'; g.lineJoin = 'round'; g.strokeStyle = gr; g.lineWidth = clamp(C.Z * 4.4, 3, 9); g.stroke();
        const r = Math.max(5, Math.min(18, C.Z * PK * 7));
        g.globalAlpha = 1 - win(p, 0.935, 0.975);
        const rg = g.createRadialGradient(bx, by, 0, bx, by, r * 4);
        rg.addColorStop(0, 'rgba(255,214,230,.75)'); rg.addColorStop(1, 'rgba(255,170,200,0)');
        g.fillStyle = rg; g.fillRect(bx - r * 4, by - r * 4, r * 8, r * 8);
        g.fillStyle = '#FFF6F9'; g.beginPath(); g.arc(bx, by, r, 0, Math.PI * 2); g.fill();
        g.globalAlpha = 1;
      }
      g.globalCompositeOperation = 'source-over';
    };

    let odd = false; const gaps = [];
    const draw = (dt) => {
      const key = `${S.p.toFixed(5)}|${S.grow.toFixed(3)}|${S.lights.toFixed(3)}|${W}x${H}|${salonB.map((b) => (b ? Math.round(b.ig * 25) : 0)).join('')}`;
      if (key !== staticKey) {
        // no nível 2 a cidade anda a 30 quadros por segundo; as luzes e os carros seguem a 60
        odd = !odd;
        if (tier < 1 || odd || !anim) { staticKey = key; renderStatic(); }
        // a mediana de 36 intervalos entre quadros com a câmera andando decide se a qualidade desce
        if (anim && tl && tl.isActive()) {
          gaps.push(dt);
          if (gaps.length >= 36) {
            const m = gaps.slice().sort((a, b) => a - b)[18]; gaps.length = 0;
            if (m > 23 && tier < 2) { tier += 1; if (tier === 2) resize(); }
          }
        }
      }
      renderFx(dt);
    };

    resize();
    addEventListener('resize', () => { resize(); if (!anim) draw(16); });
    // sem movimento, o mapa fica parado; cada capítulo mostra o seu momento, sem animar
    if (anim) door.style.visibility = 'hidden'; else door.style.display = 'none';
    // a tela final: o salão aceso ao fundo e o convite para baixar o app
    const endEl = $('.film-end', sec);
    const setEnd = (on) => {
      if (!endEl) return;
      sec.classList.toggle('is-end', on);
      endEl.inert = !on; endEl.setAttribute('aria-hidden', on ? 'false' : 'true');
    };
    setEnd(false);
    $$('[data-again]', sec).forEach((b) => b.addEventListener('click', () => { setEnd(false); if (anim) play(); else sec.querySelector('.film-ch button').click(); }));
    if (!anim) {
      salonB.forEach((b) => { b.ig = 0.5; b.igT = 0.5; });
      sec.classList.add('is-open');
      const chs = $$('.film-ch button', sec); const AT = [0.14, 0.38, 0.55, 1];
      const show = (i) => {
        S.p = AT[i];
        setEnd(i === 3);
        chs.forEach((b, k) => { b.style.setProperty('--f', k <= i ? 1 : 0); b.classList.toggle('is-on', k === i); b.setAttribute('aria-current', k === i ? 'step' : 'false'); });
        draw(16); draw(16);
        salonB.forEach((b) => { b.ig = b.igT; });
        draw(16);
      };
      chs.forEach((b, i) => b.addEventListener('click', () => show(i)));
      show(1);
      return;
    }
    // a cidade sobe e acende quando a seção chega na tela
    whenSeen(sec, () => {
      G.to(S, { grow: 1, duration: 2.4, ease: 'power2.out' });
      G.to(S, { lights: 1, duration: 3, ease: 'power1.inOut', delay: 0.3 });
    }, '0px 0px -30% 0px');

    // só desenha com o mapa na tela (ou quase): o observador avisa logo ao abrir a página, mesmo longe dele
    let inView = false;
    new IntersectionObserver(([e]) => { inView = e.isIntersecting; sec.classList.toggle('is-live', e.isIntersecting); }, { rootMargin: '120px 0px' }).observe(sec);
    // A história do mapa toca sozinha quando o quadro aparece, como um vídeo curto, sem prender a rolagem:
    // o quadro se abre, a cidade sobe e os salões descem um a um; você aparece; de você saem linhas até cada
    // salão por perto, do mais perto ao mais longe; e o caminho se traça até o salão com horário livre mais
    // cedo. No fim, um botão discreto deixa ver de novo. Se o quadro sai inteiro da tela, a próxima vez
    // começa do início.
    let tl = null;
    const replay = $('.film-replay', sec);
    const chs = $$('.film-ch button', sec);
    const CH = [0, 0.14, 0.4, 0.58, 1];
    const play = (from = 0) => {
      setEnd(false);
      sec.classList.remove('is-done');
      if (tl) tl.kill();
      S.p = 0;
      tl = G.timeline({ delay: from ? 0 : 0.6, onComplete: () => { sec.classList.add('is-done'); setEnd(true); } })
        .addLabel('c0')
        .to(S, { p: 0.14, duration: 3.4, ease: 'power2.inOut' })
        .addLabel('c1')
        .to(S, { p: 0.4, duration: 5.2, ease: 'none' })
        .addLabel('c2')
        .to(S, { p: 0.46, duration: 2, ease: 'power2.inOut' })
        .to(S, { p: 0.497, duration: 3.0, ease: 'none' })
        .to(S, { p: 0.585, duration: 3.2, ease: 'none' })
        .addLabel('c3')
        .to(S, { p: 0.64, duration: 2.2, ease: 'power2.inOut' })
        .to(S, { p: 0.69, duration: 2.4, ease: 'none' })
        .to(S, { p: FA, duration: 1.3, ease: 'power2.inOut' })
        .to(S, { p: FB, duration: 5.6, ease: 'none' })
        .to(S, { p: 1, duration: 3.8, ease: 'power2.inOut' });
      if (from) tl.seek(`c${from}`);
    };
    chs.forEach((b, i) => b.addEventListener('click', () => { sec.classList.add('is-open'); play(i); }));
    let chKey = '';
    const paintCh = () => {
      if (!chs.length) return;
      const k = CH.slice(0, 4).map((a, i) => win(S.p, a, CH[i + 1]).toFixed(3)).join('|');
      if (k === chKey) return;
      chKey = k;
      k.split('|').forEach((v, i) => {
        chs[i].style.setProperty('--f', v);
        chs[i].classList.toggle('is-on', S.p >= CH[i] && (S.p < CH[i + 1] || (i === 3 && S.p >= 1)));
        chs[i].setAttribute('aria-current', chs[i].classList.contains('is-on') ? 'step' : 'false');
      });
    };
    if (replay) replay.addEventListener('click', () => play());
    new IntersectionObserver(([e]) => {
      if (e.isIntersecting && e.intersectionRatio >= 0.2) sec.classList.add('is-open');
      if (e.isIntersecting && e.intersectionRatio >= 0.5) {
        if (!tl) play();
      } else if (!e.isIntersecting && tl && !tl.isActive()) {
        tl = null; S.p = 0; sec.classList.remove('is-done', 'is-open'); setEnd(false);
      }
    }, { threshold: [0, 0.2, 0.5] }).observe(pin);

    // o mouse e o tempo mexem a cidade inteira de leve, sem redesenhar
    let camCss = '';
    if (canHover) {
      const px = G.quickTo(S, 'px', { duration: 1.6, ease: 'power3' });
      const py = G.quickTo(S, 'py', { duration: 1.6, ease: 'power3' });
      pin.addEventListener('pointermove', (e) => { px((e.clientX / innerWidth - 0.5) * -22); py((e.clientY / innerHeight - 0.5) * -14); });
      pin.addEventListener('pointerleave', () => { px(0); py(0); });
    }
    pins.forEach((li) => {
      li.addEventListener('pointerenter', () => li.classList.add('is-hover'));
      li.addEventListener('pointerleave', () => li.classList.remove('is-hover'));
    });

    let last = performance.now();
    G.ticker.add(() => {
      const now = performance.now();
      const dt = Math.min(64, now - last); last = now;
      if (!inView || document.hidden) return;
      S.t += dt;
      const sc = 1.045 + Math.sin(S.t * 0.00012) * 0.012 * (1 - win(S.p, 0, 0.12));
      S.sc = sc;
      paintCh();
      const css = `translate3d(${S.px.toFixed(1)}px, ${S.py.toFixed(1)}px, 0) scale(${sc.toFixed(4)})`;
      if (css !== camCss) { camCss = css; worldEl.style.transform = css; }
      draw(dt);
    });
  }


  /* ---------- o fluxo: as partes do salão ligadas à central do Horélia Negócios, num globo parado como o da referência.
     Feixes de luz com cauda em degradê correm sem parar pelos fios: um pedido sai do nome, entra na central,
     atravessa a tela de pixels e segue pelo cabo e até a vaga do seu salão. Sozinha, a central passa por todas
     as partes; passar o mouse ou tocar escolhe uma. ---------- */
  function initHub() {
    const box = $('[data-cx]');
    if (!box) return;
    const sec = box.closest('section');
    const card = $('.cx-card', box);
    const screen = $('.cx-screen', card);
    const cv = $('.cx-px', card);
    const g = cv.getContext('2d');
    const svg = $('.cx-wires', sec);
    const names = $$('.cx-n', box);
    const tEl = $('.cx-t', card); const dEl = $('.cx-d', card); const bar = $('.cx-bar i', card);
    const dock = $('.cx-dock', box);
    const bgc = $('.cx-dots', sec); const bg = bgc.getContext('2d');
    const mqS = matchMedia('(max-width: 760px)');
    const NS = 'http://www.w3.org/2000/svg';
    const ITEMS = names.map((b) => ({ t: $('span', b).textContent, d: b.dataset.d, s: b.dataset.s, side: b.closest('.cx-r') ? 1 : 0 }));

    /* ----- os desenhos de cada parte, feitos num quadro pequeno e lidos em pixels ----- */
    const rr = (o, x, y, w, h, r) => { o.beginPath(); o.roundRect(x, y, w, h, r); o.fill(); };
    const cut = (o, fn) => { o.globalCompositeOperation = 'destination-out'; fn(); o.globalCompositeOperation = 'source-over'; };
    const bust = (o, x, s) => {
      o.beginPath(); o.arc(x, -15 * s, 14 * s, 0, Math.PI * 2); o.fill();
      o.beginPath(); o.ellipse(x, 34 * s, 30 * s, 30 * s, 0, Math.PI, 0); o.fill();
    };
    const SH = {
      cal: (o) => {
        rr(o, -31, -24, 62, 56, 9);
        cut(o, () => { for (let i = 0; i < 3; i += 1) for (let j = 0; j < 3; j += 1) o.fillRect(-23 + i * 17, -6 + j * 12, 12, 8); });
        rr(o, -19, -34, 7, 16, 3); rr(o, 12, -34, 7, 16, 3);
      },
      wait: (o) => {
        o.beginPath(); o.moveTo(-24, -35); o.lineTo(24, -35); o.lineTo(24, -28); o.lineTo(5, -1); o.lineTo(24, 27); o.lineTo(24, 34); o.lineTo(-24, 34); o.lineTo(-24, 27); o.lineTo(-5, -1); o.lineTo(-24, -28); o.closePath(); o.fill();
        cut(o, () => { o.beginPath(); o.moveTo(-15, -27); o.lineTo(15, -27); o.lineTo(0, -8); o.closePath(); o.fill(); });
      },
      desk: (o) => {
        rr(o, -30, -4, 60, 38, 4);
        o.beginPath(); o.moveTo(-36, -8); o.lineTo(-28, -30); o.lineTo(28, -30); o.lineTo(36, -8); o.closePath(); o.fill();
        cut(o, () => { o.fillRect(-9, 10, 18, 24); o.fillRect(-24, 6, 10, 10); o.fillRect(14, 6, 10, 10); for (let k = -1; k <= 1; k += 1) o.fillRect(-1 + k * 18, -28, 2, 18); });
      },
      pin: (o) => {
        o.beginPath(); o.arc(0, -10, 26, Math.PI * 0.85, Math.PI * 2.15); o.lineTo(0, 36); o.closePath(); o.fill();
        cut(o, () => { o.beginPath(); o.arc(0, -10, 10, 0, Math.PI * 2); o.fill(); });
      },
      bell: (o) => {
        o.beginPath(); o.moveTo(-25, 16); o.quadraticCurveTo(-24, -30, 0, -30); o.quadraticCurveTo(24, -30, 25, 16); o.lineTo(32, 23); o.lineTo(-32, 23); o.closePath(); o.fill();
        o.beginPath(); o.arc(0, 30, 7, 0, Math.PI * 2); o.fill();
        o.beginPath(); o.arc(0, -33, 4.5, 0, Math.PI * 2); o.fill();
      },
      person: (o) => bust(o, 0, 1.05),
      team: (o) => {
        bust(o, 15, 0.82);
        cut(o, () => { o.beginPath(); o.arc(-15, -12, 16, 0, Math.PI * 2); o.fill(); o.beginPath(); o.ellipse(-15, 31, 29, 29, 0, Math.PI, 0); o.fill(); });
        bust(o, -15, 0.82);
      },
      receipt: (o) => {
        o.beginPath(); o.moveTo(-24, -34); o.lineTo(24, -34); o.lineTo(24, 30);
        for (let k = 0; k < 6; k += 1) { o.lineTo(24 - k * 8 - 4, 36); o.lineTo(24 - k * 8 - 8, 30); }
        o.closePath(); o.fill();
        cut(o, () => { o.fillRect(-15, -24, 30, 4); o.fillRect(-15, -13, 20, 4); o.fillRect(-15, -2, 26, 4); o.fillRect(-15, 13, 30, 5); });
      },
    };

    /* ----- a tela de pixels ----- */
    const COLS = 20; const ROWS = 21; const N = COLS * ROWS;
    const off = document.createElement('canvas'); off.width = COLS * 8; off.height = ROWS * 8;
    const o = off.getContext('2d', { willReadFrequently: true });
    const rnd = mulberry(7311);
    const jit = new Float32Array(N); const gap = new Uint8Array(N); const fade = new Float32Array(N);
    const FIELD = new Float32Array(N * 3);
    const C1 = [182, 59, 100]; const C2 = [236, 150, 184]; const C3 = [201, 161, 217];
    for (let r = 0; r < ROWS; r += 1) {
      for (let c = 0; c < COLS; c += 1) {
        const i = r * COLS + c;
        jit[i] = 0.78 + rnd() * 0.22; gap[i] = rnd() < 0.035 ? 1 : 0;
        fade[i] = clamp((ROWS - 1 - r) / (ROWS * 0.4), 0, 1);
        const t = clamp((c / (COLS - 1)) * 0.62 + (1 - r / (ROWS - 1)) * 0.38, 0, 1);
        const a = t < 0.5 ? C1 : C2; const b = t < 0.5 ? C2 : C3; const u = t < 0.5 ? t / 0.5 : (t - 0.5) / 0.5;
        const k = jit[i] * (0.22 + 0.78 * fade[i]) * (gap[i] ? 0.2 : 0.95);
        for (let q = 0; q < 3; q += 1) FIELD[i * 3 + q] = lerp(a[q], b[q], u) * k;
      }
    }
    const mask = (key) => {
      o.setTransform(1, 0, 0, 1, 0, 0); o.clearRect(0, 0, off.width, off.height);
      const u = off.width / 98;
      o.setTransform(u, 0, 0, u, off.width / 2, off.height * 0.37);
      o.fillStyle = '#fff';
      SH[key](o);
      const data = o.getImageData(0, 0, off.width, off.height).data;
      const m = new Uint8Array(N);
      for (let r = 0; r < ROWS; r += 1) {
        for (let c = 0; c < COLS; c += 1) {
          let sum = 0;
          for (let y = 0; y < 8; y += 1) for (let x = 0; x < 8; x += 1) sum += data[((r * 8 + y) * off.width + c * 8 + x) * 4 + 3];
          m[r * COLS + c] = sum / (64 * 255) > 0.42 ? 1 : 0;
        }
      }
      const ty = new Uint8Array(N);
      for (let i = 0; i < N; i += 1) {
        if (!m[i]) continue;
        const c = i % COLS; const r = (i / COLS) | 0;
        const edge = (c > 0 && !m[i - 1]) || (c < COLS - 1 && !m[i + 1]) || (r > 0 && !m[i - COLS]) || (r < ROWS - 1 && !m[i + COLS]);
        ty[i] = edge ? 2 : 1;
      }
      return ty;
    };
    const colOf = (i, ty, out, at) => {
      if (ty === 0) { out[at] = FIELD[i * 3]; out[at + 1] = FIELD[i * 3 + 1]; out[at + 2] = FIELD[i * 3 + 2]; return; }
      if (ty === 1) { out[at] = 24; out[at + 1] = 9; out[at + 2] = 17; return; }
      const k = (0.72 + jit[i] * 0.28) * (0.35 + 0.65 * fade[i]);
      out[at] = 255 * k; out[at + 1] = 226 * k; out[at + 2] = 236 * k;
    };
    const cur = new Float32Array(N * 3); const from = new Float32Array(N * 3); const to = new Float32Array(N * 3);
    const st = new Float32Array(N).fill(-1); const tw = new Float32Array(N);
    const spot = { x: -10, y: -10, a: 0 };
    let types = null; let waveT = -1e6; let waveDir = 0;
    const FLIP = 320;
    const setShape = (key, dir, instant) => {
      const nt = mask(key); const now = performance.now();
      for (let i = 0; i < N; i += 1) {
        colOf(i, nt[i], to, i * 3);
        if (instant || !types) { cur[i * 3] = to[i * 3]; cur[i * 3 + 1] = to[i * 3 + 1]; cur[i * 3 + 2] = to[i * 3 + 2]; st[i] = -1; continue; }
        if (nt[i] === types[i] && st[i] < 0) continue;
        from[i * 3] = cur[i * 3]; from[i * 3 + 1] = cur[i * 3 + 1]; from[i * 3 + 2] = cur[i * 3 + 2];
        const c = i % COLS; const r = (i / COLS) | 0;
        const x = dir ? COLS - 1 - c : c;
        st[i] = now + 120 + x * 26 + r * 5 + rnd() * 110;
      }
      types = nt; waveT = now + 60; waveDir = dir;
    };

    let W = 0; let H = 0; let dpr = 1;
    const sizeScreen = () => {
      const r = cv.getBoundingClientRect();
      dpr = Math.min(2, devicePixelRatio || 1);
      W = r.width; H = r.height;
      cv.width = Math.round(W * dpr); cv.height = Math.round(H * dpr);
    };
    const drawScreen = (now) => {
      g.setTransform(dpr, 0, 0, dpr, 0, 0);
      g.fillStyle = '#12060D'; g.fillRect(0, 0, W, H);
      const cw = W / COLS; const ch = H / ROWS; const p = Math.max(1, cw * 0.13);
      const wx = (now - waveT) / 760;
      const band = ((now / 5200) % 1) * 1.8 - 0.4;
      if (anim && Math.random() < 0.32) { const i = (Math.random() * N) | 0; if (types && types[i] === 0 && !gap[i]) tw[i] = 1; }
      for (let i = 0; i < N; i += 1) {
        const c = i % COLS; const r = (i / COLS) | 0;
        let R = cur[i * 3]; let Gc = cur[i * 3 + 1]; let B = cur[i * 3 + 2];
        if (st[i] >= 0) {
          const t = (now - st[i]) / FLIP;
          if (t >= 1) { R = to[i * 3]; Gc = to[i * 3 + 1]; B = to[i * 3 + 2]; st[i] = -1; }
          else if (t <= 0) { R = from[i * 3]; Gc = from[i * 3 + 1]; B = from[i * 3 + 2]; }
          else {
            const e = t * t * (3 - 2 * t); const f = Math.sin(Math.PI * t);
            R = lerp(from[i * 3], to[i * 3], e) + 150 * f; Gc = lerp(from[i * 3 + 1], to[i * 3 + 1], e) + 110 * f; B = lerp(from[i * 3 + 2], to[i * 3 + 2], e) + 130 * f;
          }
          cur[i * 3] = R; cur[i * 3 + 1] = Gc; cur[i * 3 + 2] = B;
        }
        let k = 1;
        if (wx > -0.2 && wx < 1.3) { const xn = waveDir ? 1 - c / (COLS - 1) : c / (COLS - 1); const d = (xn - wx) * 5; k += Math.exp(-d * d) * 0.55 * fade[i]; }
        if (types && types[i] === 0) { const d = ((c / COLS) * 0.6 + (r / ROWS) * 0.4 - band) * 9; k += Math.exp(-d * d) * 0.22; }
        let w = 0;
        if (tw[i] > 0.01) { w = tw[i] * 120; tw[i] *= 0.93; }
        if (spot.a > 0.01) { const sx2 = c - spot.x; const sy2 = r - spot.y; const q = Math.exp(-(sx2 * sx2 + sy2 * sy2) / 7) * spot.a; k += q * 0.45; w += q * 70; }
        g.fillStyle = `rgb(${Math.min(255, R * k + w) | 0},${Math.min(255, Gc * k + w * 0.86) | 0},${Math.min(255, B * k + w * 0.92) | 0})`;
        g.fillRect(c * cw + p / 2, r * ch + p / 2, cw - p, ch - p);
      }
    };

    /* ----- fios, cabos e feixes (SVG por cima da seção) ----- */
    const defs = $('defs', svg);
    const mk = (tag, attrs, parent = svg) => { const el = document.createElementNS(NS, tag); Object.entries(attrs).forEach(([k, v]) => el.setAttribute(k, v)); parent.appendChild(el); return el; };
    const grad = (id, x1, y1, x2, y2, stops) => {
      let el = document.getElementById(id);
      if (!el) { el = mk('linearGradient', { id, gradientUnits: 'userSpaceOnUse' }, defs); stops.forEach(([off2, col, op]) => mk('stop', { offset: off2, 'stop-color': col, 'stop-opacity': op }, el)); }
      el.setAttribute('x1', x1); el.setAttribute('y1', y1); el.setAttribute('x2', x2); el.setAttribute('y2', y2);
    };
    const halos = names.map(() => mk('path', { class: 'cx-wh' }));
    const wires = names.map(() => mk('path', { class: 'cx-w' }));
    const cableG = [mk('path', { class: 'cx-cable-glow', stroke: 'url(#cx-gl)' }), mk('path', { class: 'cx-cable-glow', stroke: 'url(#cx-gr)' })];
    const cable = [mk('path', { class: 'cx-cable', stroke: 'url(#cx-gl)' }), mk('path', { class: 'cx-cable', stroke: 'url(#cx-gr)' })];
    const down = mk('path', { class: 'cx-down' });

    // um feixe é um pedaço de luz com a cauda em degradê que corre por um caminho, como nos "animated beams":
    // a ponta é clara e a cauda some no fio. Cada caminho tem dois feixes para um poder seguir o outro.
    let bid = 0;
    const tracks = [];
    const track = (src, slots = 2) => {
      const t = { src, L: 0, slots: [] };
      for (let k = 0; k < slots; k += 1) {
        bid += 1; const id = `cx-b${bid}`;
        const gr = mk('linearGradient', { id, gradientUnits: 'userSpaceOnUse' }, defs);
        [['0', '#B63B64', '0'], ['.5', '#E578A0', '.5'], ['.88', '#FFD3E2', '1'], ['1', '#FFFFFF', '1']].forEach(([o2, c, op]) => mk('stop', { offset: o2, 'stop-color': c, 'stop-opacity': op }, gr));
        const gl = mk('path', { class: 'cx-beam cx-beam-g', stroke: `url(#${id})` });
        const el = mk('path', { class: 'cx-beam', stroke: `url(#${id})` });
        t.slots.push({ gr, el, gl, run: null });
      }
      tracks.push(t);
      return t;
    };
    const wireT = wires.map((w) => track(w));
    const cableT = cable.map((c) => track(c));
    const downT = track(down);
    const measure = () => tracks.forEach((t) => {
      const d = t.src.getAttribute('d') || '';
      try { t.L = d ? t.src.getTotalLength() : 0; } catch (e) { t.L = 0; }
      t.slots.forEach((s) => { s.el.setAttribute('d', d); s.gl.setAttribute('d', d); });
    });
    const beam = (t, { dur = 1.2, seg = 110, power = 1, delay = 0, onEnd = null } = {}) => {
      if (!anim || !t.L) { if (onEnd) G.delayedCall(delay + 0.3, onEnd); return; }
      const s = t.slots.find((q) => !q.run) || t.slots.reduce((a, b) => (a.run.t0 < b.run.t0 ? a : b));
      s.run = { t0: performance.now() + delay * 1000, dur, seg: Math.min(seg, t.L * 0.7), power, onEnd };
    };
    const easeB = (x) => 0.5 - 0.5 * Math.cos(Math.PI * x);
    const drawBeams = (now) => {
      for (let q = 0; q < tracks.length; q += 1) {
        const t = tracks[q];
        for (let k = 0; k < t.slots.length; k += 1) {
          const s = t.slots[k]; const r = s.run;
          if (!r) continue;
          const x = (now - r.t0) / (r.dur * 1000);
          if (x < 0) continue;
          if (x >= 1) { s.run = null; s.el.style.opacity = 0; s.gl.style.opacity = 0; if (r.onEnd) r.onEnd(); continue; }
          const head = easeB(x) * (t.L + r.seg);
          const a = Math.max(0, head - r.seg); const b = Math.min(t.L, head);
          if (b - a < 0.5) { s.el.style.opacity = 0; s.gl.style.opacity = 0; continue; }
          const P1 = t.src.getPointAtLength(a); const P2 = t.src.getPointAtLength(b);
          s.gr.setAttribute('x1', P1.x.toFixed(1)); s.gr.setAttribute('y1', P1.y.toFixed(1));
          s.gr.setAttribute('x2', (P2.x + 0.01).toFixed(2)); s.gr.setAttribute('y2', P2.y.toFixed(1));
          const dash = `${(b - a).toFixed(1)} ${(t.L * 2 + 10).toFixed(1)}`; const off = (-a).toFixed(1);
          s.el.style.strokeDasharray = dash; s.el.style.strokeDashoffset = off;
          s.gl.style.strokeDasharray = dash; s.gl.style.strokeDashoffset = off;
          s.el.style.opacity = r.power; s.gl.style.opacity = (r.power * 0.5).toFixed(2);
        }
      }
    };

    let SR = null; let CR = null;
    const layout = () => {
      calcGeo();
      const sr = sec.getBoundingClientRect(); SR = sr;
      const cr = card.getBoundingClientRect(); CR = cr;
      const sx = (x) => x - sr.left; const sy = (y) => y - sr.top;
      const small = mqS.matches;
      const midY = sy(cr.top + cr.height * 0.5);
      const left = names.filter((_, i) => !ITEMS[i].side); const right = names.filter((_, i) => ITEMS[i].side);
      names.forEach((b, i) => {
        const pr = $('.cx-port', b).getBoundingClientRect();
        const px = sx(pr.left + pr.width / 2); const py = sy(pr.top + pr.height / 2);
        let ex; let ey; let k; let n;
        if (small) { k = i; n = names.length; ex = sx(cr.left) + 1; ey = midY + (k - (n - 1) / 2) * 11; }
        else {
          const list = ITEMS[i].side ? right : left; k = list.indexOf(b); n = list.length;
          ex = ITEMS[i].side ? sx(cr.right) - 1 : sx(cr.left) + 1; ey = midY + (k - (n - 1) / 2) * 17;
        }
        const dx = (ex - px) * 0.56;
        // as entradas correm do nome para a central; as saídas, da central para o nome
        const d = ITEMS[i].side && !small
          ? `M${ex.toFixed(1)} ${ey.toFixed(1)} C${(ex - dx).toFixed(1)} ${ey.toFixed(1)} ${(px + dx).toFixed(1)} ${py.toFixed(1)} ${px.toFixed(1)} ${py.toFixed(1)}`
          : `M${px.toFixed(1)} ${py.toFixed(1)} C${(px + dx).toFixed(1)} ${py.toFixed(1)} ${(ex - dx).toFixed(1)} ${ey.toFixed(1)} ${ex.toFixed(1)} ${ey.toFixed(1)}`;
        wires[i].setAttribute('d', d); halos[i].setAttribute('d', d);
      });
      const SW = sr.width;
      if (!small) {
        const lx = sx(cr.left) - 17; const rx = sx(cr.right) + 17;
        // como na referência: o cabo sai reto do meio da central, passa entre as linhas de nomes
        // e faz uma curva longa até sair da seção (o da esquerda desce, o da direita sobe)
        const nl = Math.min(...left.map((b) => sx(b.getBoundingClientRect().left))) - 40;
        const nr = Math.max(...right.map((b) => sx(b.getBoundingClientRect().right))) + 40;
        const xL = -16; const yL = Math.min(sr.height - 24, rimY(0, false) + 10);
        const xR = SW + 16; const yR = Math.max(14, rimY(SW, true) - 10);
        const lD = `M${xL} ${yL.toFixed(1)} C${(xL + (nl - xL) * 0.18).toFixed(1)} ${(yL - (yL - midY) * 0.66).toFixed(1)} ${(nl - (nl - xL) * 0.46).toFixed(1)} ${midY.toFixed(1)} ${nl.toFixed(1)} ${midY.toFixed(1)} L${lx.toFixed(1)} ${midY.toFixed(1)}`;
        const rD = `M${rx.toFixed(1)} ${midY.toFixed(1)} L${nr.toFixed(1)} ${midY.toFixed(1)} C${(nr + (xR - nr) * 0.46).toFixed(1)} ${midY.toFixed(1)} ${(xR - (xR - nr) * 0.18).toFixed(1)} ${(yR + (midY - yR) * 0.66).toFixed(1)} ${xR} ${yR.toFixed(1)}`;
        grad('cx-gl', xL, 0, lx, 0, [['0', '#B63B64', '.4'], ['.5', '#D0578A', '.62'], ['1', '#F2A9C2', '.95']]);
        grad('cx-gr', rx, 0, xR, 0, [['0', '#F2A9C2', '.95'], ['.5', '#D0578A', '.62'], ['1', '#B63B64', '.4']]);
        [cable[0], cableG[0]].forEach((el) => el.setAttribute('d', lD));
        [cable[1], cableG[1]].forEach((el) => el.setAttribute('d', rD));
        cable.concat(cableG).forEach((el) => { el.style.display = ''; });
      } else cable.concat(cableG).forEach((el) => { el.style.display = 'none'; el.setAttribute('d', ''); });
      const dr = dock.getBoundingClientRect();
      const bx = sx(cr.left + cr.width / 2); const by = sy(cr.bottom) + 18;
      const tx = sx(dr.left + dr.width / 2); const ty = sy(dr.top);
      const dd = Math.abs(tx - bx) < 2 ? `M${bx.toFixed(1)} ${by.toFixed(1)} L${tx.toFixed(1)} ${ty.toFixed(1)}`
        : `M${bx.toFixed(1)} ${by.toFixed(1)} C${bx.toFixed(1)} ${((by + ty) / 2).toFixed(1)} ${tx.toFixed(1)} ${((by + ty) / 2).toFixed(1)} ${tx.toFixed(1)} ${ty.toFixed(1)}`;
      down.setAttribute('d', dd);
      measure();
      sizeScreen(); if (types) drawScreen(performance.now()); sizeBg();
      bgDirty = true; if (!anim || !live) drawBg();
    };

    /* ----- o fundo: um globo parado, como na referência. A cúpula em cima, com fileiras de pontos que somem
       para dentro; a bacia embaixo e, por fora dela, o chão de pontos. Só se mexe um pouco com o mouse ----- */
    let BW = 0; let BH = 0; let bdpr = 1; let bgDirty = true; let mx = 0; let my = 0;
    const head = $('.cx-head', sec);
    const geo = { cx: 0, cy: 0, rx: 1, ry: 1 };
    const calcGeo = () => {
      const sr = sec.getBoundingClientRect(); const small = mqS.matches;
      const hr = head.getBoundingClientRect(); const dr = dock.getBoundingClientRect();
      const T = Math.max(16, hr.top - sr.top - (small ? 34 : 56));
      const B = Math.min(sr.height - (small ? 70 : 110), dr.bottom - sr.top + (small ? 44 : 64));
      geo.cx = sr.width / 2; geo.ry = (B - T) / 2; geo.cy = T + geo.ry; geo.rx = sr.width * (small ? 1.08 : 0.8);
    };
    // a altura da órbita num ponto x: em cima (cúpula) ou embaixo (bacia)
    const rimY = (x, top) => { const u = (x - geo.cx) / geo.rx; const s = Math.sqrt(Math.max(0, 1 - u * u)); return top ? geo.cy - geo.ry * s : geo.cy + geo.ry * s; };
    // três camadas: a órbita (na tela de fundo) e, por cima, os pontos da cúpula e do chão em telas próprias.
    // Desenhadas só quando o tamanho muda; o mouse só as desloca com CSS, sem redesenhar nada
    const arcC = document.createElement('canvas'); const arcG = arcC.getContext('2d');
    const domeC = document.createElement('canvas'); const floorC = document.createElement('canvas');
    [domeC, floorC].forEach((c) => { c.className = 'cx-dots cx-dl'; c.setAttribute('aria-hidden', 'true'); bgc.parentNode.appendChild(c); });
    const sizeBg = () => {
      const r = sec.getBoundingClientRect();
      bdpr = Math.min(1.25, devicePixelRatio || 1);
      BW = r.width; BH = r.height;
      bgc.width = Math.round(BW * bdpr); bgc.height = Math.round(BH * bdpr);
      const small = mqS.matches;
      const { cx, cy, rx, ry } = geo;
      const r2 = mulberry(99);
      // os pontos ficam prontos em dois quadros (cúpula e chão), que o mouse só desloca um pouco
      const PAD = 24;
      [domeC, floorC].forEach((c) => { c.width = Math.round((BW + PAD * 2) * bdpr); c.height = Math.round((BH + PAD * 2) * bdpr); });
      const dots = (c, rowsFn) => {
        const b = c.getContext('2d'); b.setTransform(bdpr, 0, 0, bdpr, PAD * bdpr, PAD * bdpr); b.clearRect(-PAD, -PAD, BW + PAD * 2, BH + PAD * 2);
        rowsFn(b);
      };
      const row = (b, erx, ery, top, sp, size, alpha, floor) => {
        const vis = Math.min(1, (BW / 2 + 40) / erx);
        const L = Math.asin(vis) + 0.02;
        const step = sp / erx; const n = Math.max(6, Math.floor((2 * L) / step));
        for (let i = 0; i < n; i += 1) {
          const l = -L + i * step;
          const x = cx + erx * Math.sin(l);
          if (x < -PAD || x > BW + PAD) continue;
          const y = top ? cy - ery * Math.cos(l) : cy + ery * Math.cos(l);
          if (y > BH + PAD) continue;
          const edge = clamp(Math.min(x / (BW * 0.12), (BW - x) / (BW * 0.12)), 0, 1);
          let a = alpha * (0.62 + r2() * 0.38) * edge * (0.55 + 0.45 * Math.cos(l * 1.5));
          if (floor) a *= clamp((BH - y) / 70, 0, 1);
          if (a < 0.02) continue;
          b.globalAlpha = Math.min(0.95, a);
          b.fillStyle = floor && r2() < 0.42 ? '#D8B4EA' : '#F6C1D6';
          b.fillRect(x - size / 2, y - size / 2, size, size);
        }
        b.globalAlpha = 1;
      };
      dots(domeC, (b) => {
        const nTop = small ? 6 : 9;
        for (let k = 0; k < nTop; k += 1) {
          const d = 12 + k * 13 + k * k * 1.7;
          row(b, rx - d * 0.35, ry - d, true, (small ? 16 : 15) + k * 1.6, 1.4, 0.5 * (1 - k / nTop) ** 1.4, false);
        }
      });
      dots(floorC, (b) => {
        const nF = small ? 9 : 14;
        for (let k = 0; k < nF; k += 1) {
          const d = 14 + k * 12 + k * k * 1.9;
          row(b, rx + d * 1.1, ry + d, false, (small ? 13 : 12) + k * 2.4, 1.6 + k * 0.2, 0.42 + 0.45 * (k / nF), true);
        }
      });
      // a órbita e o brilho: nada preenche o globo. Só uma névoa curta logo abaixo da borda de cima e outra
      // logo acima da borda de baixo, como na referência; o meio fica com o fundo da página
      arcC.width = bgc.width; arcC.height = bgc.height;
      const b = arcG; b.setTransform(bdpr, 0, 0, bdpr, 0, 0); b.clearRect(0, 0, BW, BH);
      const top = cy - ry; const bot = cy + ry;
      const haze = (y, w, h, c0, c1) => {
        b.save(); b.translate(cx, y); b.scale(1, h / w);
        const g = b.createRadialGradient(0, 0, 0, 0, 0, w);
        g.addColorStop(0, c0); g.addColorStop(0.45, c1); g.addColorStop(1, 'rgba(0,0,0,0)');
        b.fillStyle = g; b.fillRect(-w, -w, w * 2, w * 2); b.restore();
      };
      b.save();
      b.beginPath(); b.ellipse(cx, cy, rx, ry, 0, 0, Math.PI * 2); b.clip();
      haze(top, Math.min(BW * 0.62, 900), small ? 150 : 250, 'rgba(229,120,160,.15)', 'rgba(150,62,104,.06)');
      haze(bot, Math.min(BW * 0.55, 820), small ? 70 : 110, 'rgba(216,180,234,.09)', 'rgba(150,110,190,.03)');
      b.restore();
      // por fora da bacia, o chão recebe um pouco da luz da borda
      b.save();
      b.beginPath(); b.rect(0, 0, BW, BH); b.ellipse(cx, cy, rx, ry, 0, 0, Math.PI * 2); b.clip('evenodd');
      haze(bot, Math.min(BW * 0.5, 760), small ? 60 : 90, 'rgba(229,120,160,.07)', 'rgba(150,62,104,.02)');
      b.restore();
      const rim = (a0, a1, al) => {
        const gr = b.createLinearGradient(cx - rx * 0.62, 0, cx + rx * 0.62, 0);
        gr.addColorStop(0, `rgba(182,59,100,0)`); gr.addColorStop(0.22, `rgba(229,120,160,${0.5 * al})`); gr.addColorStop(0.5, `rgba(255,236,243,${al})`); gr.addColorStop(0.78, `rgba(201,161,217,${0.5 * al})`); gr.addColorStop(1, `rgba(150,110,190,0)`);
        b.strokeStyle = gr;
        b.beginPath(); b.ellipse(cx, cy, rx, ry, 0, a0, a1);
        b.lineWidth = 12; b.globalAlpha = 0.1; b.filter = 'blur(9px)'; b.stroke();
        b.lineWidth = 3; b.globalAlpha = 0.28; b.filter = 'blur(2px)'; b.stroke();
        b.filter = 'none'; b.globalAlpha = 0.95; b.lineWidth = 1; b.stroke();
        b.globalAlpha = 1;
      };
      rim(Math.PI, Math.PI * 2, 0.9);
      rim(0, Math.PI, 0.72);
      arcDirty = true; bgDirty = true;
    };
    let arcDirty = true;
    const drawBg = () => {
      if (arcDirty) {
        arcDirty = false;
        const b = bg; b.setTransform(bdpr, 0, 0, bdpr, 0, 0); b.clearRect(0, 0, BW, BH);
        b.drawImage(arcC, 0, 0, BW, BH);
      }
      domeC.style.transform = `translate3d(${(mx * 8).toFixed(2)}px, ${(my * 4).toFixed(2)}px, 0)`;
      floorC.style.transform = `translate3d(${(-mx * 14).toFixed(2)}px, ${(-my * 6).toFixed(2)}px, 0)`;
      bgDirty = false;
    };

    /* ----- a etiqueta da tela, o cartão que inclina de leve e os pixels que acendem sob o cursor ----- */
    const chip = $('.cx-chip', card); const chipT = $('b', chip); const chipN = { n: 0 };
    ITEMS.forEach((it, k) => { it.c = names[k].dataset.c || ''; });
    const sheen = $('.cx-sheen', card);
    const plugs = { l: $('.cx-pl', card), r: $('.cx-pr', card), b: $('.cx-pb', card) };
    const flash = (el) => { if (!el) return; el.classList.remove('is-in'); void el.offsetWidth; el.classList.add('is-in'); };
    let onCard = false;
    if (canHover && anim) {
      G.set(card, { transformPerspective: 1000 });
      const rx2 = G.quickTo(card, 'rotationX', { duration: 0.7, ease: 'power3.out' });
      const ry2 = G.quickTo(card, 'rotationY', { duration: 0.7, ease: 'power3.out' });
      card.addEventListener('pointerenter', () => { onCard = true; G.to(spot, { a: 1, duration: 0.4 }); });
      card.addEventListener('pointermove', (e) => {
        const r = card.getBoundingClientRect(); const u = (e.clientX - r.left) / r.width; const v = (e.clientY - r.top) / r.height;
        rx2((0.5 - v) * 5); ry2((u - 0.5) * 6);
        sheen.style.setProperty('--sx', `${(u * 100).toFixed(1)}%`); sheen.style.setProperty('--sy', `${(v * 100).toFixed(1)}%`);
        const sr2 = cv.getBoundingClientRect();
        spot.x = ((e.clientX - sr2.left) / sr2.width) * COLS - 0.5; spot.y = ((e.clientY - sr2.top) / sr2.height) * ROWS - 0.5;
      });
      card.addEventListener('pointerleave', () => { onCard = false; rx2(0); ry2(0); G.to(spot, { a: 0, duration: 0.6 }); });
    }

    /* ----- o fluxo: um feixe chega à central, atravessa a tela e segue adiante ----- */
    let curI = -1; let live = false; let auto = anim; let hold = false; let barTw = null; let lastFlow = 0;
    const AUTO = 4.2;
    const startBar = () => {
      if (barTw) barTw.kill();
      if (!anim) return;
      barTw = G.fromTo(bar, { scaleX: 0 }, { scaleX: 1, duration: AUTO, ease: 'none', paused: !auto || hold || !live, onComplete: () => { if (auto && !hold && live) select((curI + 1) % ITEMS.length); } });
    };
    // a luz atravessa a tela de pixels, do lado de onde veio para o outro
    const cross = (dir) => { waveT = performance.now(); waveDir = dir; };
    const flow = (i, change) => {
      lastFlow = performance.now();
      const it = ITEMS[i]; const small = mqS.matches; const out = it.side && !small;
      const pw = change ? 1 : 0.7;
      const arrive = (dir) => {
        if (curI !== i) return;
        flash(dir ? plugs.r : plugs.l);
        if (change) { card.classList.remove('is-hit'); void card.offsetWidth; card.classList.add('is-hit'); setShape(it.s, dir); } else cross(dir);
      };
      if (out) {
        // a saída: o pedido chega pelo cabo da esquerda, atravessa a central e sai pelo fio até o nome
        beam(cableT[0], { dur: 1.15, seg: 190, power: pw, onEnd: () => {
          arrive(0);
          beam(wireT[i], { dur: 0.95, seg: 100, power: pw, delay: 0.32 });
          beam(cableT[1], { dur: 1.5, seg: 160, power: pw * 0.55, delay: 0.38 });
          flash(plugs.b); beam(downT, { dur: 0.8, seg: 46, power: pw, delay: 0.3 });
        } });
      } else {
        // a entrada: o pedido corre pelo fio do nome até a central e segue pelo cabo da direita e até o seu salão
        beam(wireT[i], { dur: 0.95, seg: 100, power: pw, onEnd: () => {
          arrive(small ? 0 : it.side);
          if (!small) beam(cableT[1], { dur: 1.4, seg: 190, power: pw, delay: 0.3 });
          G.delayedCall(0.3, () => flash(plugs.b));
          beam(downT, { dur: 0.8, seg: 46, power: pw, delay: 0.3 });
        } });
      }
    };
    const select = (i, instant) => {
      if (i === curI) return;
      const it = ITEMS[i]; curI = i;
      names.forEach((b, k) => { b.classList.toggle('is-on', k === i); b.setAttribute('aria-pressed', k === i ? 'true' : 'false'); });
      wires.forEach((w, k) => w.classList.toggle('is-on', k === i));
      halos.forEach((w, k) => w.classList.toggle('is-on', k === i));
      if (!anim || instant) {
        tEl.textContent = it.t; dEl.textContent = it.d;
        setShape(it.s, it.side, true);
        chipT.textContent = it.c; chip.classList.add('is-on');
        startBar();
        return;
      }
      // o fio da parte escolhida se desenha
      const wl = wireT[i].L;
      if (wl) G.fromTo(wires[i], { strokeDasharray: `${wl} ${wl}`, strokeDashoffset: wl }, { strokeDashoffset: 0, duration: 0.55, ease: 'power2.out', overwrite: true, onComplete: () => { wires[i].style.strokeDasharray = ''; } });
      // a etiqueta some e volta escrita depois que a tela se refaz
      G.killTweensOf(chipN);
      chip.classList.remove('is-on');
      G.delayedCall(1.45, () => {
        if (curI !== i) return;
        chipT.textContent = ''; chip.classList.add('is-on'); chipN.n = 0;
        G.to(chipN, { n: it.c.length, duration: Math.min(0.9, it.c.length * 0.028), ease: 'none', delay: 0.1, onUpdate: () => { chipT.textContent = it.c.slice(0, chipN.n | 0); } });
      });
      flow(i, true);
      G.to([tEl, dEl], { opacity: 0, y: -6, duration: 0.2, ease: 'power2.in', overwrite: true, onComplete: () => {
        tEl.textContent = it.t; dEl.textContent = it.d;
        G.fromTo([tEl, dEl], { opacity: 0, y: 8 }, { opacity: 1, y: 0, duration: 0.55, ease: 'expo.out', stagger: 0.05 });
      } });
      startBar();
    };

    names.forEach((b, i) => {
      b.addEventListener('click', () => { auto = false; select(i); if (barTw) barTw.pause(); });
      b.addEventListener('focus', () => select(i));
      if (canHover) b.addEventListener('pointerenter', () => select(i));
    });
    if (canHover) {
      box.addEventListener('pointerenter', () => { hold = true; if (barTw) barTw.pause(); });
      box.addEventListener('pointerleave', () => { hold = false; if (barTw && auto && live) barTw.resume(); });
      sec.addEventListener('pointermove', (e) => {
        if (!anim) return;
        G.to(pm, { x: e.clientX / innerWidth - 0.5, y: e.clientY / innerHeight - 0.5, duration: 1.2, ease: 'power3.out', overwrite: true });
      });
    }
    const pm = { x: 0, y: 0 };

    // medidas: ao abrir, ao mudar de tamanho e quando as fontes chegam
    new ResizeObserver(() => layout()).observe(box);
    addEventListener('resize', layout);
    if (document.fonts && document.fonts.ready) document.fonts.ready.then(layout);
    layout();
    select(0, true);
    drawScreen(performance.now()); drawBg();

    new IntersectionObserver(([e]) => {
      live = e.isIntersecting;
      sec.classList.toggle('is-live', e.isIntersecting);
      if (barTw) { if (live && auto && !hold) barTw.resume(); else barTw.pause(); }
      if (live) bgDirty = true;
    }, { rootMargin: '0px 0px -15% 0px' }).observe(box);
    if (!anim) return;
    // os outros fios também levam luz de vez em quando, bem fraca: a central nunca para de receber
    const nextAmb = names.map((_, k) => performance.now() + 1500 + k * 900 + Math.random() * 3000);
    let sf = 0;
    G.ticker.add(() => {
      if (!live || document.hidden) return;
      const now = performance.now();
      // a tela de pixels só precisa de 60 quadros quando vira, recebe a onda ou o cursor; parada, 30 bastam
      sf += 1;
      if (sf % 2 === 0 || now - waveT < 2200 || spot.a > 0.01) drawScreen(now);
      drawBeams(now);
      if (Math.abs(pm.x - mx) > 0.0005 || Math.abs(pm.y - my) > 0.0005) { mx = pm.x; my = pm.y; bgDirty = true; }
      if (bgDirty) drawBg();
      // parado num nome, o fluxo se repete; os outros fios recebem uma luz fraca de tempos em tempos
      if ((hold || !auto) && curI >= 0 && now - lastFlow > 3600) flow(curI, false);
      for (let k = 0; k < names.length; k += 1) {
        if (now < nextAmb[k]) continue;
        nextAmb[k] = now + 5200 + Math.random() * 5200;
        if (k !== curI) beam(wireT[k], { dur: 1.5, seg: 80, power: 0.32 });
      }
    });
  }

  /* ---------- o mês em 3D (#gestao): o mês do salão deitado sobre o chão de pontinhos, um quadrado por dia; cada dia
     aberto sobe numa coluna com os agendamentos. Quatro jeitos de ver o mesmo mês: agendamentos (com os dias da semana ao
     lado), por profissional (a coluna se divide nas cores das três), faltas (o horário que ficou vazio vira uma caixa
     tracejada na cor de quem ia atender) e a meta (o mês se soma dia a dia num mostrador, e o dia que bate a meta ganha
     um anel no chão). As colunas têm peso: sobem em mola perto do mouse, o dia escolhido se abre nas cores de quem atendeu
     e o clique prende o dia e manda uma onda pelo mês. Passar o mouse numa aba abre a vista (com uma pequena espera, para
     quem só atravessa a lista não trocar nada) e passar na aba aberta repete a animação dela. Na meta, o mouse num dia ou
     no mostrador volta a soma até ali; no outro mês, ele aparece em contorno por cima deste. Arrastar gira o mês, com
     embalo; as setas passam pelos dias. Tudo é desenhado num canvas, só quando alguma coisa muda ---------- */
  function initMes() {
    const sec = $('#gestao');
    if (!sec) return;
    // willReadFrequently deixa o desenho no processador: para estas formas simples, custa um quarto do tempo
    const view = $('.gm-view', sec); const cv = $('.gm-cv', sec); const ctx = cv.getContext('2d', { willReadFrequently: true });
    const tag = $('.gm-tag', sec); const tagD = $('.gm-tag-d', tag); const tagN = $('.gm-tag-n', tag); const tagX = $('.gm-tag-x', tag);
    const tagBar = $$('.gm-tag-bar i', tag); const liveEl = $('[data-live]', sec);
    const lensB = $$('.gm-lens button', sec); const monB = $$('.gm-month button', sec);
    const panels = $$('.gm-pn', sec); const proB = $$('.gm-pros button', sec); const fpB = $$('.gm-fpro button', sec);
    const wkB = $$('.gm-week button', sec);
    const R = Math.PI / 180;
    const narrow = matchMedia('(max-width: 600px)'); const TH = () => (narrow.matches ? -15 : -24) * R; const TT0 = 55 * R; const U = 0.15; const K = 100;
    const WD = ['Dom', 'Seg', 'Ter', 'Qua', 'Qui', 'Sex', 'Sáb'];
    const WDL = ['Domingo', 'Segunda', 'Terça', 'Quarta', 'Quinta', 'Sexta', 'Sábado'];
    const PRO = ['Ana Paula', 'Bianca', 'Carla']; const FIRST = ['Ana', 'Bianca', 'Carla'];
    // as cores: a coluna de todos é framboesa; Ana Paula framboesa clara, Bianca lilás e Carla rosa bebê
    const C0 = [199, 74, 118]; const CP = [[226, 92, 138], [184, 142, 222], [250, 200, 216]];
    const CSS = CP.map((c) => `rgb(${c.join(',')})`);
    [proB, fpB].forEach((bs) => bs.forEach((b, i) => b.style.setProperty('--c', CSS[i])));
    tagBar.forEach((b, i) => { b.style.background = CSS[i]; });

    // os dois meses do exemplo (novembro e dezembro de um ano em que 1º de novembro cai num domingo); fp diz de quem era
    // a cliente de cada falta
    const MONTHS = [
      { name: 'novembro', first: 0, days: 30, folga: [20], meta: 180, f: [4, 11, 12, 19, 25, 26], fp: [0, 1, 0, 2, 1, 0],
        s: [[3, 2, 2, 1], [4, 3, 2, 2], [5, 3, 3, 2], [6, 4, 3, 3], [7, 5, 4, 3], [10, 3, 2, 1], [11, 3, 2, 1], [12, 4, 3, 2], [13, 4, 3, 3], [14, 5, 5, 2], [17, 3, 2, 1], [18, 3, 3, 2], [19, 3, 2, 2], [21, 5, 4, 3], [24, 3, 2, 1], [25, 3, 2, 2], [26, 3, 3, 2], [27, 5, 4, 3], [28, 6, 4, 3]] },
      { name: 'dezembro', first: 2, days: 31, folga: [24, 25, 31], meta: 180, f: [3, 9, 16, 30], fp: [1, 0, 2, 0],
        s: [[1, 3, 2, 1], [2, 3, 3, 2], [3, 4, 3, 2], [4, 4, 3, 3], [5, 4, 6, 2], [8, 3, 2, 2], [9, 3, 2, 2], [10, 4, 3, 2], [11, 4, 4, 3], [12, 6, 4, 3], [15, 3, 2, 2], [16, 3, 3, 2], [17, 4, 3, 2], [18, 5, 4, 3], [19, 6, 5, 3], [22, 4, 3, 3], [23, 5, 4, 3], [26, 4, 3, 2], [29, 3, 2, 1], [30, 3, 2, 2]] },
    ];
    const sets = MONTHS.map((M) => {
      const sp = {}; M.s.forEach(([d, a, b, c]) => { sp[d] = [a, b, c]; });
      const cells = []; let cum = 0; let j = 0;
      for (let d = 1; d <= M.days; d += 1) {
        const i = M.first + d - 1; const col = i % 7; const row = Math.floor(i / 7);
        const folga = M.folga.includes(d); const open = col >= 2 && !folga;
        const pr = sp[d] || [0, 0, 0]; const n = pr[0] + pr[1] + pr[2]; const fi = M.f.indexOf(d);
        if (open) cum += n;
        cells.push({ d, col, row, folga, open, pr, n, cum, j: open ? j : -1, oi: (d - 1) / (M.days - 1), f: fi >= 0 ? 1 : 0, fp: fi >= 0 ? M.fp[fi] : -1, a: 0, h: 0, kh: 0, ks: 0, y: 0, vy: 0, ex: 0, vx: 0, kt: 0, oc: 0, ot: 0, nr: 0, up: 0, wait: 0, hull: null });
        if (open) j += 1;
      }
      const open = cells.filter((c) => c.open);
      const wk = [2, 3, 4, 5, 6].map((w) => open.filter((c) => c.col === w).reduce((s, c) => s + c.n, 0));
      return { M, cells, open, wk, a: 0, total: cum, cross: open.find((c) => c.cum >= M.meta) || null };
    });
    const WKMAX = Math.max(...sets.map((s) => Math.max(...s.wk)));
    let mon = 1; let lens = 0;

    // o estado que as animações mexem; o desenho lê daqui
    const st = { drag: 0, px: 0, py: 0, kSplit: 0, kFalta: 0, kMeta: 0, kDim: 0, floor: 0, lab: 0, w: [1, 1, 1], spot: 0, sweep: 0, ring: 0, ringOn: 0, kNear: 0, kPast: 0, pf: [1, 1, 1], pulse: -1, pLift: 0, pLit: 0, pGap: 0 };
    let hov = null; let hovSrc = ''; let foc = null; let pin = null; let cur = { u: -99, v: -99 };
    let dpr = 1; let W = 0; let H = 0; let S = 70; let OX = 0; let OY = 0;
    let th = 0; let tt = TT0; let cth = 1; let sth = 0; let ctt = 1; let stt = 0;
    const setAng = () => {
      th = TH() + st.drag + st.px * 4 * R; tt = TT0 + st.py * 3 * R;
      cth = Math.cos(th); sth = Math.sin(th); ctt = Math.cos(tt); stt = Math.sin(tt);
    };
    // de um ponto do mês (coluna u, semana v, altura h em quadrados) para a tela
    const P = (u, v, h) => {
      const x = u - 3.5; const y = v - 2.5;
      return [OX + (x * cth - y * sth) * S, OY + (x * sth + y * cth) * S * ctt - h * S * stt];
    };
    const depth = (u, v) => (u - 3.5) * sth + (v - 2.5) * cth;
    // desenhar deitado: o plano do chão na altura h vira a transformação do canvas (1 quadrado = K unidades)
    const flat = (h) => {
      const o = P(3.5, 2.5, h); const k = (S / K) * dpr;
      ctx.setTransform(cth * k, sth * ctt * k, -sth * k, cth * ctt * k, o[0] * dpr, o[1] * dpr);
    };
    const L = (u) => (u - 3.5) * K; const Lv = (v) => (v - 2.5) * K;
    const rgba = (c, a) => `rgba(${c[0] | 0},${c[1] | 0},${c[2] | 0},${Math.max(0, a).toFixed(3)})`;
    const mix = (a, b, t) => [a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t, a[2] + (b[2] - a[2]) * t];
    const WHITE = [255, 240, 245]; const INK = [38, 8, 24]; const BG = [30, 11, 22]; const BLUSH = [255, 228, 236];
    // a troca de um jeito de ver corre o mês do dia 1 ao último, como uma onda
    const wave = (k, c) => clamp(k * 1.6 - c.oi * 0.6, 0, 1);
    // as ondas de um toque: saem do dia e levantam as colunas por onde passam
    const waves = [];
    const waveAt = (u, v) => waves.reduce((sum, w) => sum + w.a * Math.exp(-((Math.hypot(u - w.u, v - w.v) - w.t * 6.2) ** 2) / 0.24) * Math.exp(-w.t * 2), 0);
    const addWave = (c, a) => { if (anim) { waves.push({ u: c.col + 0.56, v: c.row + 0.44, t: 0, a }); need(); } };
    // a corrida: um pulso que passa do dia 1 ao último
    const bump = (c) => (st.pulse < -0.5 ? 0 : Math.exp(-(((c.oi - st.pulse) / 0.08) ** 2)));
    const backOut = (x) => 1 + 2.7 * (x - 1) ** 3 + 1.7 * (x - 1) ** 2;
    const wl = [0, 0, 0, 0, 0, 0, 0];

    // o tamanho: o mês inteiro, com as colunas mais altas, cabe na caixa
    const fit = () => {
      const r = view.getBoundingClientRect();
      W = Math.max(280, r.width); H = Math.max(240, r.height);
      dpr = Math.min(devicePixelRatio || 1, 2);
      cv.width = Math.round(W * dpr); cv.height = Math.round(H * dpr);
      const c = Math.cos(TH()); const s = Math.sin(TH()); const ct = Math.cos(TT0); const sn = Math.sin(TT0);
      let x0 = 1e9; let x1 = -1e9; let y0 = 1e9; let y1 = -1e9;
      [[-0.25, -0.3], [7.25, -0.3], [7.25, 6.45], [-0.25, 6.45]].forEach(([u, v]) => {
        const x = u - 3.5; const y = v - 2.5; const X = x * c - y * s; const Y = (x * s + y * c) * ct;
        x0 = Math.min(x0, X); x1 = Math.max(x1, X); y0 = Math.min(y0, Y - 14 * U * sn - 0.24); y1 = Math.max(y1, Y);
      });
      S = Math.min(W / (x1 - x0 + 0.2), H / (y1 - y0 + 0.3));
      OX = W / 2 - ((x0 + x1) / 2) * S; OY = H / 2 - ((y0 + y1) / 2) * S;
    };

    // o chão de pontinhos, com uma luz que segue o mouse
    const DOTS = [];
    for (let v = -2.5; v <= 7.5; v += 0.5) for (let u = -2.5; u <= 9.5; u += 0.5) DOTS.push([u, v, 0.3 * Math.max(0, 1 - Math.hypot(u - 3.5, (v - 2.5) * 1.25) / 7.2) ** 1.3]);
    const BK = Array.from({ length: 41 }, () => []);
    const drawFloor = () => {
      const a0 = st.floor; if (a0 <= 0) return;
      const z = Math.max(1.2, S * 0.022) * dpr;
      BK.forEach((b) => { b.length = 0; });
      DOTS.forEach(([u, v, base]) => {
        let a = base;
        if (st.spot > 0) { const e = Math.hypot(u - cur.u, v - cur.v); if (e < 1.8) a += 0.55 * st.spot * (1 - e / 1.8) ** 2; }
        if (waves.length) a += 0.55 * waveAt(u, v);
        const i = Math.min(BK.length - 1, Math.round(a * 40)); if (i < 1) return;
        const x = u - 3.5; const y = v - 2.5;
        BK[i].push((OX + (x * cth - y * sth) * S) * dpr - z / 2, (OY + (x * sth + y * cth) * S * ctt) * dpr - z / 2);
      });
      ctx.fillStyle = 'rgb(250,216,226)';
      BK.forEach((b, i) => {
        if (!b.length) return;
        ctx.globalAlpha = Math.min(1, (i / 40) * a0); ctx.beginPath();
        for (let k = 0; k < b.length; k += 2) ctx.rect(b[k], b[k + 1], z, z);
        ctx.fill();
      });
      ctx.globalAlpha = 1;
    };

    // os quadrados dos dias, os números deitados, os dias da semana e o nome do mês
    const font = (w, px, fam) => `${w} ${px}px ${fam === 's' ? "'Playfair Display', Georgia, serif" : "Montserrat, system-ui, sans-serif"}`;
    const drawBoard = (set) => {
      if (set.a <= 0) return;
      flat(0);
      set.cells.forEach((c) => {
        const a = c.a * set.a; if (a <= 0) return;
        const hv = c.kh;
        ctx.beginPath(); ctx.roundRect(L(c.col + 0.06), Lv(c.row + 0.06), 0.88 * K, 0.88 * K, 10);
        if (c.open) {
          ctx.fillStyle = rgba([255, 244, 247], (0.04 + 0.05 * hv) * a); ctx.fill();
          // a meta: o chão do dia já somado fica rosado
          if (st.kMeta > 0.001 && set === sets[mon]) { const q = clamp(st.sweep - c.j, 0, 1); if (q > 0) { ctx.fillStyle = rgba([229, 154, 180], 0.11 * q * st.kMeta * a); ctx.fill(); } }
        }
        ctx.setLineDash(c.folga ? [5, 5] : []);
        ctx.lineWidth = 1.4 + hv;
        ctx.strokeStyle = hv > 0 ? rgba(mix([250, 216, 226], [229, 154, 180], hv), (c.open ? 0.13 : 0.07) * a + hv * 0.6 * a) : rgba([250, 216, 226], (c.folga ? 0.3 : c.open ? 0.13 : 0.07) * a);
        ctx.stroke();
        ctx.setLineDash([]);
        // a sombra de quem está no ar
        if (c.up > 0.004 && c.open && c.h > 0.01) {
          const u0 = c.col + 0.29; const v0 = c.row + 0.17; const g = 0.02 + 0.12 * Math.min(0.4, c.up);
          ctx.beginPath(); ctx.roundRect(L(u0 - g), Lv(v0 - g), (0.54 + 2 * g) * K, (0.54 + 2 * g) * K, 9);
          ctx.fillStyle = rgba([8, 1, 5], 0.5 * Math.min(1, c.up / 0.16) * a); ctx.fill();
        }
        // a linha que leva o dia até o nome dele na semana
        if (hv > 0.02 && c === hov) {
          const y0 = c.row + 0.98; const y1 = y0 + (5.14 - y0) * Math.min(1, hv);
          if (y1 > y0 + 0.02) { ctx.beginPath(); ctx.moveTo(L(c.col + 0.5), Lv(y0)); ctx.lineTo(L(c.col + 0.5), Lv(y1)); ctx.lineWidth = 2; ctx.strokeStyle = rgba([255, 196, 214], 0.55 * hv * a); ctx.stroke(); }
        }
        ctx.fillStyle = rgba([248, 237, 239], (c.open ? 0.62 + 0.3 * Math.min(1, hv) : c.folga ? 0.5 : 0.24) * a);
        ctx.font = font(600, 17);
        ctx.fillText(String(c.d), L(c.col + 0.13), Lv(c.row + 0.86));
        if (c.folga) {
          ctx.font = font('italic 400', 19, 's'); ctx.textAlign = 'center';
          ctx.fillStyle = rgba([247, 201, 216], 0.62 * a);
          ctx.fillText('Folga', L(c.col + 0.55), Lv(c.row + 0.5));
          ctx.textAlign = 'start';
        }
      });
      const la = st.lab * set.a;
      if (la > 0) {
        ctx.font = font(600, 14);
        if ('letterSpacing' in ctx) ctx.letterSpacing = '2px';
        ctx.textAlign = 'center';
        WD.forEach((w, i) => {
          const on = wl[i];
          ctx.fillStyle = rgba(mix([248, 237, 239], [255, 196, 214], on), ((i < 2 ? 0.24 : 0.55) + 0.4 * on) * la);
          ctx.fillText(w.toUpperCase(), L(i + 0.5), Lv(5.36));
        });
        if ('letterSpacing' in ctx) ctx.letterSpacing = '0px';
        ctx.textAlign = 'start';
        ctx.font = font('italic 400', 74, 's');
        ctx.fillStyle = rgba([248, 237, 239], 0.1 * la);
        const nm = set.M.name;
        ctx.fillText(nm[0].toUpperCase() + nm.slice(1), L(0.02), Lv(6.32));
      }
    };

    // o anel no chão do dia em que o mês bateu a meta, com uma onda quando ele chega
    const drawRing = (set) => {
      const c = set.cross; const a = st.kMeta * set.a;
      if (!c || a <= 0.01 || (st.ringOn <= 0.01 && (st.ring <= 0 || st.ring >= 1))) return;
      flat(0);
      const cx = L(c.col + 0.56); const cy = Lv(c.row + 0.44);
      if (st.ringOn > 0.01) {
        ctx.beginPath(); ctx.arc(cx, cy, 0.43 * K, 0, Math.PI * 2);
        ctx.fillStyle = rgba(BLUSH, 0.08 * a * st.ringOn); ctx.fill();
        ctx.lineWidth = 3.2; ctx.strokeStyle = rgba(BLUSH, 0.9 * a * st.ringOn); ctx.stroke();
      }
      if (st.ring > 0 && st.ring < 1) {
        [0, 0.18].forEach((dl) => {
          const r = clamp((st.ring - dl) / (1 - dl), 0, 1); if (r <= 0) return;
          ctx.beginPath(); ctx.arc(cx, cy, (0.43 + 1.4 * r) * K, 0, Math.PI * 2);
          ctx.lineWidth = 2.4; ctx.strokeStyle = rgba(BLUSH, 0.75 * a * (1 - r) ** 1.4); ctx.stroke();
        });
      }
      ctx.setTransform(1, 0, 0, 1, 0, 0);
    };

    // uma coluna (ou um pedaço dela, entre as alturas h0 e h1): faces de lado viradas para quem olha e o topo
    const FACES = [[0, 1, 0, -1], [1, 2, 1, 0], [2, 3, 0, 1], [3, 0, -1, 0]];
    const foot = (c) => { const u0 = c.col + 0.29; const v0 = c.row + 0.17; return [[u0, v0], [u0 + 0.54, v0], [u0 + 0.54, v0 + 0.54], [u0, v0 + 0.54]]; };
    const poly = (pts) => { ctx.beginPath(); pts.forEach((p, i) => (i ? ctx.lineTo(p[0] * dpr, p[1] * dpr) : ctx.moveTo(p[0] * dpr, p[1] * dpr))); ctx.closePath(); };
    const prism = (c, h0, h1, col, a, o) => {
      if (h1 - h0 < 0.001 || a <= 0.002) return;
      const F = foot(c); const lo = F.map((p) => P(p[0], p[1], h0)); const hi = F.map((p) => P(p[0], p[1], h1));
      const lt = o.lit || 0; const fd = o.fade || 0; const top = mix(mix(col, WHITE, Math.min(0.9, (o.tw === undefined ? 0.3 : o.tw) + lt)), BG, fd);
      FACES.forEach(([i, j, nu, nv]) => {
        const ny = nu * sth + nv * cth; if (ny <= 0.02) return;
        const nx = nu * cth - nv * sth;
        const sh = 0.94 - 0.36 * ((nx + 1) / 2);
        poly([lo[i], lo[j], hi[j], hi[i]]);
        ctx.fillStyle = rgba(mix(mix(mix(INK, col, sh), WHITE, lt * 0.35), BG, fd), a); ctx.fill();
      });
      poly(hi); ctx.fillStyle = rgba(top, a); ctx.fill();
      ctx.lineWidth = dpr; ctx.strokeStyle = rgba(WHITE, (1 - fd * 0.8) * Math.min(1, (0.42 + lt) * Math.min(1, a * (o.edge || 1) * (a < 0.5 ? 2.2 : 1)))); ctx.stroke();
    };
    // a falta: a caixa do horário que ficou vazio, tracejada na cor de quem ia atender
    const hollow = (c, h0, h1, a, hc, hk = 0) => {
      if (a <= 0.01) return;
      const F = foot(c); const lo = F.map((p) => P(p[0], p[1], h0)); const hi = F.map((p) => P(p[0], p[1], h1));
      const vis = FACES.filter(([, , nu, nv]) => nu * sth + nv * cth > 0.02);
      vis.forEach(([i, j]) => { poly([lo[i], lo[j], hi[j], hi[i]]); ctx.fillStyle = rgba(hc, (0.2 + 0.16 * hk) * a); ctx.fill(); });
      poly(hi); ctx.fillStyle = rgba(hc, (0.32 + 0.2 * hk) * a); ctx.fill();
      ctx.setLineDash([4 * dpr, 3 * dpr]); ctx.lineWidth = (1.3 + 0.5 * hk) * dpr; ctx.strokeStyle = rgba(mix(hc, WHITE, 0.3), 0.95 * a);
      ctx.stroke();
      const corners = new Set();
      ctx.beginPath();
      vis.forEach(([i, j]) => {
        ctx.moveTo(lo[i][0] * dpr, lo[i][1] * dpr); ctx.lineTo(lo[j][0] * dpr, lo[j][1] * dpr);
        [i, j].forEach((k) => { if (!corners.has(k)) { corners.add(k); ctx.moveTo(lo[k][0] * dpr, lo[k][1] * dpr); ctx.lineTo(hi[k][0] * dpr, hi[k][1] * dpr); } });
      });
      ctx.stroke(); ctx.setLineDash([]);
    };
    // o contorno da coluna inteira, quando só uma profissional fica de pé
    const ghost = (c, h0, h1, a) => {
      if (a <= 0.01 || h1 <= h0) return;
      const F = foot(c); const lo = F.map((p) => P(p[0], p[1], h0)); const hi = F.map((p) => P(p[0], p[1], h1));
      ctx.lineWidth = dpr; ctx.strokeStyle = rgba([250, 216, 226], 0.3 * a);
      poly(hi); ctx.stroke();
      const ks = new Set();
      FACES.forEach(([i, j, nu, nv]) => { if (nu * sth + nv * cth > 0.02) { ks.add(i); ks.add(j); } });
      ctx.beginPath();
      ks.forEach((k) => { ctx.moveTo(lo[k][0] * dpr, lo[k][1] * dpr); ctx.lineTo(hi[k][0] * dpr, hi[k][1] * dpr); });
      ctx.stroke();
    };

    // quanto a coluna está acima do chão: a mola, a onda do toque, a corrida dos dias e o pulinho de quem é somado
    const liftOf = (set, c) => {
      if (!c.open || set !== sets[mon] || c.h <= 0.01) return 0;
      let up = Math.max(0, c.y) + st.pLift * bump(c);
      if (waves.length) up += 0.26 * waveAt(c.col + 0.56, c.row + 0.44);
      if (st.kMeta > 0.001) up += 0.13 * st.kMeta * Math.sin(Math.PI * clamp(st.sweep - c.j, 0, 1));
      return up * Math.min(1, c.h);
    };
    // o vão entre as profissionais: abre no dia com o mouse e enquanto a troca de vista passa
    const gapOf = (c) => 0.085 * Math.max(0, c.ex) + 0.11 * Math.sin(Math.PI * wave(st.kSplit, c)) + st.pGap * bump(c);
    const stack = (c) => {
      const g = gapOf(c); let h = c.up;
      return c.pr.map((p, i) => { const hh = (p / c.n) * c.h * U * st.w[i]; const o = { h0: h, h1: h + hh, i }; h += hh + g * st.w[i]; return o; });
    };
    // a caixa da falta se solta da coluna
    const boxOff = (c) => (c.f ? 0.15 * backOut(wave(st.kFalta, c)) + 0.17 * Math.max(0, c.ex) + st.pGap * bump(c) : 0);
    const topOf = (c) => (!c.open || c.h <= 0.01 ? 0 : c.h * U + c.up + (st.kFalta > 0.5 ? boxOff(c) : Math.max(st.kSplit, c.ks) > 0.01 ? 2 * gapOf(c) : 0));

    // os pedaços de cada coluna, de baixo para cima, conforme o jeito de ver
    const pieces = (set, c) => {
      const out = []; const n = c.h; if (n <= 0.001) return out;
      const kh = Math.min(1, c.kh); const up = c.up;
      // a luz: com um dia escolhido, quem está perto continua claro; com uma fileira, só ela
      const fade = Math.max(0.6 * st.kDim * (1 - kh), 0.44 * st.kNear * (1 - Math.max(kh, c.nr)), 0.4 * st.kPast);
      const b = set === sets[mon] ? bump(c) : 0;
      let a = set.a * c.a * (1 - 0.7 * c.oc); let lit = 0.16 * kh + st.pLit * b + (waves.length ? 0.3 * Math.min(1, waveAt(c.col + 0.56, c.row + 0.44)) : 0); let edge = 1;
      if (st.kMeta > 0.001) {
        // a meta: o dia ainda não somado fica de vidro; quando a soma passa por ele, ele acende
        const km = st.kMeta; const q = c.open ? clamp(st.sweep - c.j, 0, 1) : 0;
        a *= 1 - 0.74 * km * (1 - q);
        lit += km * (Math.sin(Math.PI * q) * 0.5 + (c === set.cross ? 0.3 * st.ringOn : 0));
        edge += 0.7 * km * (1 - q);
      }
      const kS = wave(st.kSplit, c); const ks = Math.max(kS, c.ks * (1 - st.kFalta));
      if (ks > 0.001) {
        const gw = (1 - Math.min(st.w[0], st.w[1], st.w[2])) * kS;
        if (gw > 0.01) out.push({ ghost: gw, h0: up, h1: n * U + up });
        stack(c).forEach(({ h0, h1, i }) => {
          const fp = Math.max(fade, 0.66 * kS * (1 - st.pf[i]));
          out.push({ h0, h1, col: mix(C0, CP[i], ks), a, lit, edge: 1 - 0.3 * ks, fade: fp, tw: 0.3 - 0.18 * ks });
        });
        return out;
      }
      const kF = wave(st.kFalta, c);
      if (kF > 0.001) {
        const keep = (n - c.f * Math.min(1, n)) * U; const off = up + boxOff(c); const hk = Math.min(1, Math.max(kh, c.ex));
        out.push({ h0: up, h1: keep + up, col: C0, a: a * (1 - (c.f ? 0.74 : 0.86) * kF * (1 - 0.6 * kh)), lit, edge: edge + 0.6 * kF, fade });
        if (c.f) out.push({ h0: keep + off, h1: n * U + off, col: C0, a: a * clamp(1 - 1.15 * fade, 0, 1), lit, hollow: kF, solid: 1 - kF, fade, hc: CP[c.fp], hk });
        return out;
      }
      out.push({ h0: up, h1: n * U + up, col: C0, a, lit, edge, fade });
      return out;
    };
    const drawPiece = (c, p) => {
      if (p.ghost !== undefined) { ghost(c, p.h0, p.h1, p.ghost * c.a); return; }
      if (p.h1 - p.h0 < 0.001) return;
      if (p.hollow !== undefined) {
        if (p.solid > 0.01) prism(c, p.h0, p.h1, p.col, p.a * p.solid, { lit: p.lit, fade: p.fade });
        hollow(c, p.h0, p.h1, p.a * p.hollow, p.hc, p.hk);
        return;
      }
      prism(c, p.h0, p.h1, p.col, p.a, p);
    };
    // o outro mês por cima deste, em contorno: até onde ele foi no mesmo dia da semana
    const drawPast = () => {
      if (st.kPast <= 0.01) return;
      const at = {}; sets[mon].open.forEach((c) => { at[c.row * 7 + c.col] = c; });
      sets[1 - mon].open.slice().sort((x, y) => depth(x.col, x.row) - depth(y.col, y.row)).forEach((c) => {
        const k = wave(st.kPast, c); if (k <= 0.01) return;
        const top = c.n * U * k; const q = at[c.row * 7 + c.col]; const base = q ? q.h * U + q.up : 0;
        const F = foot(c); const hi = F.map((f) => P(f[0], f[1], top));
        poly(hi); ctx.fillStyle = rgba(BLUSH, 0.14 * k); ctx.fill();
        ctx.lineWidth = 1.4 * dpr; ctx.strokeStyle = rgba(BLUSH, 0.92 * k); ctx.stroke();
        if (top - base < 0.03) return;
        const lo = F.map((f) => P(f[0], f[1], base)); const ks = new Set();
        FACES.forEach(([i, j, nu, nv]) => { if (nu * sth + nv * cth > 0.02) { ks.add(i); ks.add(j); } });
        ctx.beginPath(); ks.forEach((i) => { ctx.moveTo(lo[i][0] * dpr, lo[i][1] * dpr); ctx.lineTo(hi[i][0] * dpr, hi[i][1] * dpr); });
        ctx.lineWidth = dpr; ctx.strokeStyle = rgba(BLUSH, 0.6 * k); ctx.stroke();
      });
    };

    // o desenho inteiro
    const hullOf = (pts) => {
      const p = pts.slice().sort((a, b) => a[0] - b[0] || a[1] - b[1]);
      const cr = (o, a, b) => (a[0] - o[0]) * (b[1] - o[1]) - (a[1] - o[1]) * (b[0] - o[0]);
      const lw = []; p.forEach((q) => { while (lw.length >= 2 && cr(lw[lw.length - 2], lw[lw.length - 1], q) <= 0) lw.pop(); lw.push(q); });
      const up = []; p.slice().reverse().forEach((q) => { while (up.length >= 2 && cr(up[up.length - 2], up[up.length - 1], q) <= 0) up.pop(); up.push(q); });
      return lw.slice(0, -1).concat(up.slice(0, -1));
    };
    const draw = () => {
      setAng();
      ctx.setTransform(1, 0, 0, 1, 0, 0); ctx.clearRect(0, 0, cv.width, cv.height);
      drawFloor();
      sets.forEach((s) => s.cells.forEach((c) => { c.up = liftOf(s, c); }));
      sets.forEach((s) => drawBoard(s));
      drawRing(sets[mon]);
      ctx.setTransform(1, 0, 0, 1, 0, 0);
      const all = [];
      sets.forEach((s) => { if (s.a > 0) s.cells.forEach((c) => { c.hull = null; if (c.a > 0) all.push([s, c]); }); });
      all.sort((a, b) => depth(a[1].col + 0.56, a[1].row + 0.44) - depth(b[1].col + 0.56, b[1].row + 0.44));
      all.forEach(([s, c]) => pieces(s, c).forEach((p) => drawPiece(c, p)));
      drawPast();
      // as áreas de toque de cada dia, na ordem de quem está mais na frente
      const set = sets[mon];
      all.forEach(([s, c]) => {
        if (s !== set) return;
        const F = c.open && c.h > 0.01 ? foot(c) : [[c.col + 0.06, c.row + 0.06], [c.col + 0.94, c.row + 0.06], [c.col + 0.94, c.row + 0.94], [c.col + 0.06, c.row + 0.94]];
        const hull = (top) => hullOf(F.map((p) => P(p[0], p[1], 0)).concat(top > 0 ? F.map((p) => P(p[0], p[1], top)) : []));
        c.hull = hull(c.open ? c.h * U : 0); c.hullUp = c === hov ? hull(topOf(c)) : null;
      });
    };

    // desenha só quando alguma coisa mudou, e só com a seção na tela; o traço do jeito de ver ativo mostra o passeio
    let dirty = true; let onScreen = false;
    const need = () => { dirty = true; };
    let cyc = null; let cycDur = 0; let held = false; let ready = false; let pShown = -1;
    // o peso das colunas: perto do dia escolhido elas sobem em mola e voltam sozinhas; parou, para de desenhar
    const fc = { u: 3.5, v: 2.5, a: 0 }; let over = false;
    const physics = (dt) => {
      const ez = anim ? 1 - Math.exp(-dt * 13) : 1; let mv = false;
      const tu = hov ? hov.col + 0.56 : cur.u; const tv = hov ? hov.row + 0.44 : cur.v; const ta = hov ? 1 : over && !drag ? 0.35 : 0;
      if (ta) {
        const jump = fc.a < 0.03 ? 1 : ez; fc.u += (tu - fc.u) * jump; fc.v += (tv - fc.v) * jump;
        if (Math.abs(tu - fc.u) + Math.abs(tv - fc.v) > 0.004) mv = true;
      }
      if (Math.abs(ta - fc.a) > 0.003) { fc.a += (ta - fc.a) * ez; mv = true; } else fc.a = ta;
      const wf = foc && foc.t === 'wk' ? foc.col : hov ? hov.col : -1;
      for (let i = 0; i < 7; i += 1) { const t = i === wf ? 1 : 0; if (Math.abs(t - wl[i]) > 0.004) { wl[i] += (t - wl[i]) * ez; mv = true; } else wl[i] = t; }
      for (let i = waves.length - 1; i >= 0; i -= 1) { waves[i].t += dt; if (waves[i].t > 1.7) waves.splice(i, 1); mv = true; }
      const steps = Math.ceil(dt / 0.008); const q = dt / steps;
      sets[mon].open.forEach((c) => {
        const d2 = (c.col + 0.56 - fc.u) ** 2 + (c.row + 0.44 - fc.v) ** 2;
        c.nr = fc.a * Math.exp(-d2 / 4.4);
        if (Math.abs(c.ot - c.oc) > 0.004) { c.oc += (c.ot - c.oc) * ez; mv = true; } else c.oc = c.ot;
        let ty = 0.2 * fc.a * Math.exp(-d2 / 1.05); const mine = foc && foc.t !== 'cell' && isIn(c);
        if (mine) { if (c.wait > 0) { c.wait -= dt; mv = true; } else ty = 0.17; }
        const tx = c === hov ? (lens === 2 ? c.f : 1) : mine && foc.t === 'fp' && c.wait <= 0 ? 1 : 0;
        if (!anim) { c.y = 0; c.ex = tx; return; }
        for (let i = 0; i < steps; i += 1) {
          c.vy += ((ty - c.y) * 230 - c.vy * 16) * q; c.y += c.vy * q;
          c.vx += ((tx - c.ex) * 190 - c.vx * 17) * q; c.ex += c.vx * q;
        }
        if (Math.abs(ty - c.y) + Math.abs(c.vy) * 0.05 > 0.0012 || Math.abs(tx - c.ex) + Math.abs(c.vx) * 0.05 > 0.004) mv = true;
        else { c.y = ty; c.vy = 0; c.ex = tx; c.vx = 0; }
      });
      return mv;
    };
    G.ticker.add((time, ms) => {
      if (!onScreen) return;
      if (physics(clamp((ms || 16) / 1000, 0.001, 0.05))) dirty = true;
      if (dirty) { dirty = false; draw(); if (hov) placeTag(); }
      const p = cyc && !held && ready && cycDur ? clamp(cyc.time() / cycDur, 0, 1) : 1;
      if (Math.abs(p - pShown) > 0.004) { pShown = p; sec.style.setProperty('--gm-p', p.toFixed(3)); }
    });
    fit();
    if ('ResizeObserver' in window) new ResizeObserver(() => { fit(); need(); }).observe(view); else addEventListener('resize', () => { fit(); need(); });
    if (document.fonts && document.fonts.ready) document.fonts.ready.then(need);

    // o balão do dia: segue a coluna com um pouco de atraso e não sai da caixa
    const inside = (pt, poly2) => {
      let ins = false;
      for (let i = 0, j = poly2.length - 1; i < poly2.length; j = i, i += 1) {
        const [xi, yi] = poly2[i]; const [xj, yj] = poly2[j];
        if ((yi > pt[1]) !== (yj > pt[1]) && pt[0] < ((xj - xi) * (pt[1] - yi)) / (yj - yi) + xi) ins = !ins;
      }
      return ins;
    };
    const pick = (x, y) => {
      const set = sets[mon]; let best = null; let bd = -1e9;
      set.cells.forEach((c) => { if (c.hull && inside([x, y], c.hull)) { const d = depth(c.col + 0.5, c.row + 0.5); if (d > bd) { bd = d; best = c; } } });
      // o dia que subiu continua sendo ele, mesmo que o mouse fique só na parte de cima
      if (hov && hov.hullUp && best !== hov && (!best || depth(hov.col, hov.row) > depth(best.col, best.row)) && inside([x, y], hov.hullUp)) return hov;
      return best;
    };
    const pickPro = (c, x, y) => {
      const F = foot(c); const at = (h) => F.map((f) => P(f[0], f[1], h));
      const got = stack(c).reverse().find((o) => o.h1 - o.h0 > 0.001 && inside([x, y], hullOf(at(o.h0).concat(at(o.h1)))));
      return got ? got.i : proNow;
    };
    tagN.innerHTML = '<b></b><span></span>'; const tagNb = $('b', tagN); const tagNs = $('span', tagN);
    const roll = { v: 0 }; const rollW = () => { tagNb.textContent = Math.round(roll.v); };
    let tagSay = '';
    const tagText = (c, jump) => {
      const set = sets[mon]; const day = `${WDL[c.col]}, ${c.d} de ${set.M.name}`;
      tagD.textContent = day; G.killTweensOf(roll);
      tag.classList.toggle('is-off', !c.open);
      if (!c.open) { roll.v = 0; tagNb.textContent = ''; tagNs.textContent = c.folga ? 'Folga' : 'Fechado'; tagX.textContent = ''; tagSay = `${day}. ${tagNs.textContent}`; return; }
      const un = `agendamento${c.n === 1 ? '' : 's'}`; tagNs.textContent = un;
      if (jump || !anim) { roll.v = c.n; rollW(); } else G.to(roll, { v: c.n, duration: 0.4, ease: 'power2.out', onUpdate: rollW });
      c.pr.forEach((p, i) => { tagBar[i].style.flexGrow = String(p); });
      let x = '';
      if (lens === 2) x = c.f ? `1 falta, na agenda da ${PRO[c.fp]}` : 'Nenhuma falta';
      else if (lens === 3) x = c === set.cross ? `${c.cum} no mês: a meta chegou aqui` : `${c.cum} somados no mês até aqui`;
      tagX.innerHTML = x || c.pr.map((p, i) => `<span class="gm-k" data-i="${i}"><i style="background:${CSS[i]}"></i>${FIRST[i]} ${p}</span>`).join('');
      tagSay = `${day}. ${c.n} ${un}. ${x || c.pr.map((p, i) => `${PRO[i]} ${p}`).join(', ')}.`;
    };
    const tp = { x: 0, y: 0 };
    const applyTag = () => { tag.style.translate = `${tp.x.toFixed(1)}px ${tp.y.toFixed(1)}px`; };
    const qtx = anim ? G.quickTo(tp, 'x', { duration: 0.32, ease: 'power3.out', onUpdate: applyTag }) : null;
    const qty = anim ? G.quickTo(tp, 'y', { duration: 0.32, ease: 'power3.out', onUpdate: applyTag }) : null;
    let tagW = 180; let tagH = 80; const wide = matchMedia('(min-width: 901px)');
    const placeTag = (jump) => {
      if (!hov) return;
      const top = topOf(hov);
      const p = P(hov.col + 0.56, hov.row + 0.44, top + (top ? 0.1 : 0.05));
      const x = clamp(p[0], tagW / 2 + 6, W - tagW / 2 - 6); const y = Math.max(p[1], wide.matches ? tagH - 64 : tagH + 8);
      tag.style.setProperty('--cx', `${clamp(p[0] - x, -tagW / 2 + 16, tagW / 2 - 16).toFixed(1)}px`);
      tag.style.setProperty('--rot', `${(anim && !jump ? clamp((x - tp.x) * 0.07, -5, 5) : 0).toFixed(2)}deg`);
      if (jump || !qtx) { tp.x = x; tp.y = y; if (qtx) { qtx(x, x); qty(y, y); } applyTag(); } else { qtx(x); qty(y); }
    };
    const announce = () => { liveEl.textContent = tagSay; };

    let isoNow = -1; const iso = () => isoNow >= 0;
    // o que está aceso: um dia, um dia da semana ou as faltas de uma profissional; o resto esmaece
    const isIn = (c) => !!foc && (foc.t === 'cell' ? foc.c === c : foc.t === 'wk' ? c.open && c.col === foc.col : foc.t === 'fp' ? c.fp === foc.p : false);
    const setFocus = (f) => {
      const was = foc; foc = f;
      if (was === f || (was && f && was.t === f.t && was.c === f.c && was.col === f.col && was.p === f.p)) return;
      const all = f && f.t !== 'cell'; let k = 0;
      sets[mon].cells.forEach((c) => {
        const t = isIn(c) ? 1 : 0; c.wait = all && t ? 0.05 * k : 0; if (all && t) k += 1;
        if (c.kt !== t) { c.kt = t; G.to(c, { kh: t, duration: anim ? (t ? 0.4 : 0.35) : 0, delay: anim ? c.wait : 0, ease: 'power2.out', overwrite: 'auto', onUpdate: need }); }
      });
      const near = f && f.t === 'cell' && f.c.open && !iso() ? [1, 0.3, 1, 0][lens] : 0;
      G.to(st, { kDim: all ? 1 : 0, kNear: near, duration: anim ? 0.4 : 0, overwrite: 'auto', onUpdate: need });
      wkB.forEach((b) => b.classList.toggle('is-on', !!f && f.t === 'wk' && +b.dataset.wk === f.col));
      fpB.forEach((b) => b.classList.toggle('is-on', !!f && f.t === 'fp' && +b.dataset.fp === f.p));
      sec.classList.toggle('gm-foc', !!f && f.t !== 'cell');
      need();
    };
    // a cor de uma profissional no mês inteiro, quando o mouse passa no pedaço dela
    let proNow = -1;
    const proHov = (i) => {
      if (i === proNow) return; proNow = i;
      G.to(st.pf, { 0: i < 0 || i === 0 ? 1 : 0, 1: i < 0 || i === 1 ? 1 : 0, 2: i < 0 || i === 2 ? 1 : 0, duration: anim ? 0.35 : 0, overwrite: 'auto', onUpdate: need });
      proB.forEach((b, k) => b.classList.toggle('is-peer', k === i));
      tagBar.forEach((b, k) => b.classList.toggle('is-dim', i >= 0 && k !== i));
      tag.dataset.pro = i < 0 ? '' : i;
    };
    // quem está na frente do dia escolhido vira vidro, para ele aparecer inteiro
    const seeThrough = (h) => {
      const on = h && h.open && lens !== 2; const at = [];
      if (on) foot(h).concat([[h.col + 0.56, h.row + 0.44]]).forEach((f) => [0.2, 0.5, 0.85].forEach((k) => at.push(P(f[0], f[1], h.n * U * k))));
      sets[mon].open.forEach((c) => { c.ot = on && c !== h && c.hull && depth(c.col, c.row) > depth(h.col, h.row) && at.filter((q) => inside(q, c.hull)).length > 2 ? 1 : 0; });
      need();
    };
    let segs = [];
    const setHov = (c, src) => {
      if (c === hov) { if (c) hovSrc = src || hovSrc; return; }
      if (hov) G.to(hov, { ks: 0, duration: anim ? 0.35 : 0, overwrite: 'auto', onUpdate: need });
      const first = !hov; hov = c; hovSrc = c ? src || '' : '';
      if (c) {
        tagText(c, first);
        if (c.open && (lens === 0 || lens === 3)) G.to(c, { ks: 1, duration: anim ? 0.5 : 0, ease: 'power2.out', overwrite: 'auto', onUpdate: need });
        tagW = tag.offsetWidth || tagW; tagH = tag.offsetHeight || tagH;
        tag.classList.add('is-on'); placeTag(first);
        if (src === 'key') announce();
      } else { tag.classList.remove('is-on'); proHov(-1); }
      // o que é do mesmo dia ao lado também acende: o dia da semana, a parte do mostrador, a profissional da falta
      wkB.forEach((b) => b.classList.toggle('is-peer', !!c && c.open && +b.dataset.wk === c.col));
      segs.forEach((s) => s.el.classList.toggle('is-peer', !!c && s.c === c));
      fpB.forEach((b) => b.classList.toggle('is-peer', !!c && c.f === 1 && +b.dataset.fp === c.fp));
      setFocus(c ? { t: 'cell', c } : null); seeThrough(c);
      if (lens === 3) scrubTo(c);
    };

    // o mostrador da meta: uma volta é o que o mês somou (ou a meta, se não chegou), uma parte por dia aberto
    const NS = 'http://www.w3.org/2000/svg';
    const dial = $('.gm-dial', sec); const segG = $('.gm-segs', sec); const restEl = $('.gm-rest', sec); const notch = $('.gm-notch', sec);
    const headEl = $('.gm-hd', sec); const sumEl = $('[data-sum]', sec); const goalEl = $('[data-goal]', sec);
    const RC = 100; const RR = 80;
    const ptA = (a, r = RR) => [RC + Math.cos(a) * r, RC + Math.sin(a) * r];
    const arc = (a0, a1, r = RR) => {
      const p0 = ptA(a0, r); const p1 = ptA(a1, r);
      return `M${p0[0].toFixed(2)} ${p0[1].toFixed(2)}A${r} ${r} 0 ${a1 - a0 > Math.PI ? 1 : 0} 1 ${p1[0].toFixed(2)} ${p1[1].toFixed(2)}`;
    };
    let dialSet = null; let dialT = 1; let fired = false; let scrub = null; let aims = true;
    const angOf = (v) => (-90 + (360 * v) / dialT) * R;
    const buildDial = (set) => {
      dialSet = set; dialT = Math.max(set.total, set.M.meta); segG.textContent = '';
      const gap = 1.1 * R;
      segs = set.open.map((c) => {
        const el = document.createElementNS(NS, 'path');
        el.setAttribute('d', arc(angOf(c.cum - c.n) + gap / 2, angOf(c.cum) - gap / 2));
        el.setAttribute('pathLength', '1');
        el.setAttribute('class', `gm-seg${c === set.cross ? ' is-x' : ''}`);
        segG.appendChild(el);
        return { el, c };
      });
      restEl.setAttribute('d', set.total < set.M.meta ? arc(angOf(set.total) + 0.6 * R, angOf(set.M.meta) - 0.6 * R) : '');
      const an = angOf(set.M.meta); const n0 = ptA(an, RR - 9); const n1 = ptA(an, RR + 15);
      notch.setAttribute('x1', n0[0].toFixed(2)); notch.setAttribute('y1', n0[1].toFixed(2));
      notch.setAttribute('x2', n1[0].toFixed(2)); notch.setAttribute('y2', n1[1].toFixed(2));
      $('[data-meta]', sec).textContent = set.M.meta;
      goalSay();
    };
    // a frase da meta: como o mês fechou, ou quanto faltava no dia escolhido
    const goalSay = () => {
      const set = dialSet; const c = scrub; const cum = c ? c.cum : set.total; const miss = set.M.meta - cum; const ok = miss <= 0;
      $('span', goalEl).textContent = ok ? `Meta batida no dia ${set.cross.d}` : c ? `No dia ${c.d}, faltavam ${miss}` : `Faltaram ${miss} para a meta`;
      goalEl.classList.toggle('is-ok', ok);
    };
    const updateDial = () => {
      const set = dialSet; let sum = 0;
      segs.forEach((s, j) => { const q = clamp(st.sweep - j, 0, 1); sum += s.c.n * q; s.el.style.strokeDashoffset = (1 - q).toFixed(4); });
      sumEl.textContent = Math.round(sum);
      const hp = ptA(angOf(Math.min(sum, dialT)));
      headEl.setAttribute('cx', hp[0].toFixed(2)); headEl.setAttribute('cy', hp[1].toFixed(2));
      const done = st.sweep >= set.open.length - 0.001 && !scrub;
      dial.classList.toggle('is-done', done); goalEl.classList.toggle('is-on', done || !!scrub);
      dial.classList.toggle('is-ok', !!set.cross && st.sweep >= set.cross.j + 0.6);
      if (!fired && aims && set.cross && st.sweep >= set.cross.j + 0.6) {
        fired = true;
        if (anim) {
          G.fromTo(st, { ring: 0 }, { ring: 1, duration: 1.5, ease: 'power2.out', onUpdate: need });
          G.to(st, { ringOn: 1, duration: 0.5, onUpdate: need });
          addWave(set.cross, 1);
        } else { st.ringOn = 1; need(); }
      }
    };
    let sweepTw = null;
    const startSweep = (delay) => {
      const set = sets[mon]; if (dialSet !== set) buildDial(set);
      if (sweepTw) sweepTw.kill();
      if (scrub) { scrub = null; goalSay(); }
      fired = false; aims = true; G.killTweensOf(st, 'ring,ringOn'); st.ring = 0; st.ringOn = 0;
      if (!anim) { st.sweep = set.open.length; updateDial(); return; }
      st.sweep = 0; updateDial();
      sweepTw = G.to(st, { sweep: set.open.length, duration: 2.8, delay, ease: 'power1.inOut', onUpdate: () => { updateDial(); need(); } });
    };

    // com um dia escolhido, a soma volta até ele; sem nenhum, o mês se completa de novo
    const scrubTo = (c) => {
      const set = sets[mon]; if (!c && !scrub) return;
      scrub = c; goalSay();
      const to = c ? set.open.filter((o) => o.d <= c.d).length : set.open.length;
      if (sweepTw) sweepTw.kill();
      const hit = !!set.cross && to > set.cross.j; aims = hit; if (!hit) fired = false;
      if (!hit) G.to(st, { ringOn: 0, duration: anim ? 0.25 : 0, overwrite: 'auto', onUpdate: need });
      sweepTw = G.to(st, { sweep: to, duration: anim ? (c ? 0.5 : 1.1) : 0, ease: 'power3.out', onUpdate: () => { updateDial(); need(); } });
      updateDial();
    };
    // o mostrador também escolhe o dia: o mouse (ou o dedo) corre o mês em volta dele
    const dialAt = (e) => {
      const r = dial.getBoundingClientRect(); const x = (e.clientX - r.left - r.width / 2) / (r.width / 2); const y = (e.clientY - r.top - r.height / 2) / (r.width / 2);
      const d = Math.hypot(x, y); if (d < 0.5 || d > 1.12) return null;
      const v = (((Math.atan2(y, x) / (2 * Math.PI) + 1.25) % 1) * dialT);
      return dialSet.open.find((c) => c.cum >= v) || dialSet.open[dialSet.open.length - 1];
    };
    const dialMove = (e) => {
      if (lens !== 3 || (!ready && anim)) return;
      const c = dialAt(e); if (c) setHov(c, 'seg'); else if (hovSrc === 'seg') setHov(null);
    };
    dial.addEventListener('pointermove', (e) => { if (e.pointerType === 'mouse' || e.buttons) dialMove(e); });
    dial.addEventListener('pointerdown', (e) => { if (e.pointerType !== 'mouse') { hold(); dialMove(e); } });
    ['pointerleave', 'pointerup', 'pointercancel'].forEach((t) => dial.addEventListener(t, (e) => {
      const touch = e.pointerType !== 'mouse';
      // no toque, o dia escolhido fica na tela depois que o dedo sai
      if (hovSrc === 'seg' && (touch ? t === 'pointercancel' : t === 'pointerleave')) setHov(null);
      if (touch) release(9);
    }));

    // a leitura ao lado: os números do mês e do jeito de ver
    const fmtP = (v) => `${v.toFixed(1).replace('.', ',')}%`;
    const conc = [152, 171];
    const showRead = (quick) => {
      const set = sets[mon];
      panels.forEach((p, i) => p.classList.toggle('is-on', i === lens));
      $$('[data-mon]', sec).forEach((s) => { s.textContent = set.M.name; });
      $$('[data-n]', sec).forEach((b) => {
        const to = +b.dataset.n.split(',')[mon]; const from = +b.textContent || 0;
        if (quick || !anim || from === to) { b.textContent = to; return; }
        const o = { v: from }; G.to(o, { v: to, duration: 0.9, ease: 'power2.out', onUpdate: () => { b.textContent = Math.round(o.v); } });
      });
      const fz = set.M.f.length;
      $('[data-pct]', sec).textContent = fmtP((fz / (conc[mon] + fz)) * 100);
      $$('[data-delta]', sec).forEach((d) => d.classList.toggle('is-on', mon === 1));
      const top = Math.max(...set.wk);
      wkB.forEach((b, i) => {
        const v = set.wk[i]; $('b', b).textContent = v;
        b.style.setProperty('--v', (v / WKMAX).toFixed(3)); b.classList.toggle('is-top', v === top);
        b.setAttribute('aria-label', `${WDL[+b.dataset.wk]}: ${v} agendamentos`);
      });
      proB.forEach((b, i) => b.style.setProperty('--s', (set.open.reduce((s, c) => s + c.pr[i], 0) / set.total).toFixed(3)));
      if (dialSet !== set) { buildDial(set); if (lens !== 3) { st.sweep = set.open.length; updateDial(); } }
      lensB.forEach((b, i) => b.setAttribute('aria-pressed', String(i === lens)));
      monB.forEach((b, i) => b.setAttribute('aria-pressed', String(i === mon)));
      sec.style.setProperty('--gm-m', mon);
      if (hov) tagText(hov);
    };

    // trocar o jeito de ver: o anterior sai e o novo corre o mês do dia 1 ao último
    const KEY = [null, 'kSplit', 'kFalta', 'kMeta'];
    let lensTl = null;
    // a corrida do dia 1 ao último: as colunas (ou só as caixas, ou os vãos) dão um pulinho em sequência
    const playRun = (o) => {
      if (!anim) return;
      G.killTweensOf(st, 'pulse'); st.pLift = o.lift || 0; st.pLit = o.lit || 0; st.pGap = o.gap || 0;
      G.fromTo(st, { pulse: -0.2 }, { pulse: 1.2, duration: o.dur || 1.15, delay: o.delay || 0, ease: 'sine.inOut', overwrite: 'auto', onUpdate: need, onComplete: () => { st.pulse = -1; need(); } });
    };
    // o desenho pequeno de cada aba, que conta o que ela mostra
    const gls = lensB.map((b) => $('.gm-g', b)); const glT = [];
    const playGlyph = (k) => {
      if (!anim) return; const g = gls[k]; const el = $$('.gm-gx', g);
      if (glT[k]) glT[k].kill();
      const t = G.timeline(); glT[k] = t;
      if (k === 0) t.fromTo(el, { scaleY: 0.12, transformOrigin: '50% 100%' }, { scaleY: 1, duration: 0.6, ease: 'back.out(2.4)', stagger: 0.08 });
      else if (k === 1) t.fromTo(el, { x: (i) => (1 - i) * 8 }, { x: 0, duration: 0.65, ease: 'back.out(2)', stagger: 0.04 });
      else if (k === 2) t.fromTo(el, { y: 6, opacity: 0.2 }, { y: 0, opacity: 1, duration: 0.65, ease: 'back.out(3.2)' });
      else t.fromTo(el, { strokeDashoffset: 1 }, { strokeDashoffset: 0.06, duration: 0.95, ease: 'power2.inOut' });
    };
    const goLens = (k) => {
      if (k === lens && lensTl) return;
      const prev = KEY[lens]; lens = k;
      if (k === 3) pin = null;
      proHov(-1); showRead(); playGlyph(k);
      if (lensTl) lensTl.kill();
      if (sweepTw && k !== 3) { sweepTw.kill(); sweepTw = null; }
      scrub = null;
      if (k !== 1) isoPro(-1);
      if (hov && hov === pin) { const c = hov; setHov(null); setHov(c, 'pin'); } else if (hov && hovSrc !== 'key') setHov(null); else if (foc && foc.t !== 'cell') setFocus(null);
      const d = anim ? 1 : 0;
      lensTl = G.timeline({ onUpdate: need });
      KEY.forEach((key) => { if (key && key !== KEY[k] && st[key] > 0) lensTl.to(st, { [key]: 0, duration: (key === prev ? 0.5 : 0.25) * d, ease: 'power2.inOut' }, 0); });
      if (k !== 3) lensTl.to(st, { ringOn: 0, duration: 0.3 * d }, 0);
      if (KEY[k]) lensTl.to(st, { [KEY[k]]: 1, duration: (k === 3 ? 0.45 : 1.05) * d, ease: 'power2.out' }, prev ? 0.24 * d : 0);
      if (k === 0) playRun({ lift: 0.24, lit: 0.22, delay: prev ? 0.3 : 0 });
      if (k === 3) startSweep(prev ? 0.45 : 0.25);
      need();
    };
    // passar o mouse na aba que já está aberta repete a animação dela
    const again = (k) => {
      playGlyph(k);
      if (k === 0) playRun({ lift: 0.24, lit: 0.22 });
      else if (k === 1) playRun({ lift: 0.05, lit: 0.08, gap: 0.12 });
      else if (k === 2) playRun({ gap: 0.34, lit: 0.12, dur: 1.3 });
      else if (!(sweepTw && sweepTw.isActive())) startSweep(0);
    };
    // uma profissional por vez: as outras descem e fica o contorno da coluna
    const isoPro = (i) => {
      isoNow = i;
      proB.forEach((b, k) => b.classList.toggle('is-on', k === i));
      sec.classList.toggle('gm-iso', i >= 0);
      G.to(st.w, { 0: i < 0 || i === 0 ? 1 : 0, 1: i < 0 || i === 1 ? 1 : 0, 2: i < 0 || i === 2 ? 1 : 0, duration: anim ? 0.6 : 0, ease: 'power3.inOut', overwrite: 'auto', onUpdate: need });
      if (hov) tagText(hov);
    };
    // trocar o mês, como virar a página: as colunas descem, os quadrados trocam e o novo mês sobe dia a dia
    let monTl = null;
    const goMonth = (m) => {
      if (m === mon && !monTl) return;
      const from = sets[mon]; const to = sets[m];
      pin = null; setHov(null); setFocus(null); scrub = null;
      G.to(st, { kPast: 0, duration: anim ? 0.2 : 0, overwrite: 'auto', onUpdate: need });
      from.cells.forEach((c) => { G.killTweensOf(c, 'kh,ks'); c.kh = 0; c.kt = 0; c.ks = 0; c.oc = 0; c.ot = 0; c.y = 0; c.vy = 0; c.ex = 0; c.vx = 0; });
      mon = m;
      if (monTl) monTl.kill();
      showRead();
      if (lens === 3) startSweep(anim ? 1.1 : 0);
      if (!anim) {
        from.a = 0; from.cells.forEach((c) => { c.a = 0; c.h = 0; });
        to.a = 1; to.cells.forEach((c) => { c.a = 1; c.h = c.open ? c.n : 0; });
        need(); return;
      }
      monTl = G.timeline({ onUpdate: need, onComplete: () => { monTl = null; } });
      monTl.to(from.cells, { h: 0, duration: 0.32, ease: 'power2.in', stagger: { each: 0.008, from: 'end' } }, 0)
        .to(from, { a: 0, duration: 0.35, ease: 'power1.in' }, 0.3)
        .set(to.cells, { a: 0, h: 0 }, 0.3)
        .set(to, { a: 1 }, 0.3)
        .to(to.cells, { a: 1, duration: 0.35, ease: 'power2.out', stagger: 0.012 }, 0.34)
        .to(to.open, { h: (i, c) => c.n, duration: 0.6, ease: 'back.out(1.5)', stagger: 0.035 }, 0.6);
    };

    // o mouse no mês: o balão do dia, a luz no chão e um pouco de profundidade; arrastar gira o mês, com embalo
    const LO = -18 * R; const HI = 12 * R;
    const qx = canHover && anim ? G.quickTo(st, 'px', { duration: 1, ease: 'power3.out', onUpdate: need }) : null;
    const qy = canHover && anim ? G.quickTo(st, 'py', { duration: 1, ease: 'power3.out', onUpdate: need }) : null;
    let drag = null;
    const floorAt = (x, y) => {
      // a volta do plano do chão: da tela para (u, v)
      const a = cth * S; const b = sth * S * ctt; const c = -sth * S; const d = cth * S * ctt;
      const det = a * d - b * c; const dx = x - OX; const dy = y - OY;
      return { u: (d * dx - c * dy) / det + 3.5, v: (-b * dx + a * dy) / det + 2.5 };
    };
    const rubber = (x) => (x < LO ? LO + (x - LO) * 0.3 : x > HI ? HI + (x - HI) * 0.3 : x);
    view.addEventListener('pointerdown', (e) => {
      if (e.button !== 0) return;
      G.killTweensOf(st, 'drag');
      drag = { x: e.clientX, d0: st.drag, moved: false, id: e.pointerId, type: e.pointerType, lx: e.clientX, lt: performance.now(), v: 0 };
    });
    addEventListener('pointermove', (e) => {
      if (!drag || e.pointerId !== drag.id) return;
      const dx = e.clientX - drag.x;
      if (!drag.moved && Math.abs(dx) > 6) { drag.moved = true; view.classList.add('is-drag'); try { view.setPointerCapture(e.pointerId); } catch (er) { /* sem captura */ } setHov(null); hold(); }
      if (!drag.moved) return;
      over = false;
      st.drag = rubber(drag.d0 + dx * 0.3 * R);
      const now = performance.now(); const dt = Math.max(8, now - drag.lt);
      drag.v = drag.v * 0.6 + ((e.clientX - drag.lx) / dt) * 0.4; drag.lx = e.clientX; drag.lt = now;
      need();
    });
    const endDrag = (e) => {
      if (!drag || e.pointerId !== drag.id) return;
      const was = drag; drag = null; view.classList.remove('is-drag');
      if (was.moved) {
        const v = performance.now() - was.lt > 90 ? 0 : was.v;
        G.to(st, { drag: clamp(st.drag + (anim ? v * 70 * R : 0), LO, HI), duration: anim ? 1.2 : 0, ease: 'power3.out', onUpdate: need });
      }
      if (was.type !== 'mouse') { hold(); release(9); }
      if (was.moved || e.type === 'pointercancel') return;
      // o toque no dia: a coluna afunda, uma onda sai dela e o dia fica preso até outro toque
      const r = view.getBoundingClientRect(); const x = e.clientX - r.left; const y = e.clientY - r.top; const c = pick(x, y);
      touched = true;
      if (!c || c === pin) { pin = null; if (was.type !== 'mouse' || !c) setHov(null); return; }
      pin = c; setHov(c, was.type === 'mouse' ? 'mouse' : 'tap');
      if (lens === 1 && c.open) proHov(pickPro(c, x, y));
      if (c.open) { c.vy -= 3.4; addWave(c, 1); }
    };
    addEventListener('pointerup', endDrag); addEventListener('pointercancel', endDrag);
    view.addEventListener('dblclick', () => { if (anim) G.to(st, { drag: 0, duration: 1, ease: 'power3.inOut', onUpdate: need }); });
    view.addEventListener('pointermove', (e) => {
      if (e.pointerType !== 'mouse' || (drag && drag.moved)) return;
      const r = view.getBoundingClientRect(); const x = e.clientX - r.left; const y = e.clientY - r.top;
      if (qx) { qx(clamp((x / r.width) * 2 - 1, -1, 1)); qy(clamp((y / r.height) * 2 - 1, -1, 1)); }
      cur = floorAt(x, y); if (st.spot < 1 && anim) G.to(st, { spot: 1, duration: 0.4, overwrite: 'auto', onUpdate: need }); need();
      over = true; const c = pick(x, y);
      if (c) setHov(c, 'mouse'); else if (hovSrc === 'mouse') setHov(pin, 'pin');
      if (lens === 1) proHov(c && c.open && !iso() ? pickPro(c, x, y) : -1);
      view.classList.toggle('is-over', !!c);
    });
    view.addEventListener('pointerleave', (e) => {
      if (e.pointerType !== 'mouse') return;
      over = false; proHov(-1); if (hovSrc === 'mouse') setHov(pin, 'pin');
      view.classList.remove('is-over');
      if (qx) { qx(0); qy(0); }
      if (anim) G.to(st, { spot: 0, duration: 0.6, overwrite: 'auto', onUpdate: need });
    });
    // pelo teclado: as setas andam pelos dias (as de cima e de baixo, uma semana), Home e End vão ao primeiro e ao último
    view.addEventListener('keydown', (e) => {
      const set = sets[mon]; const step = { ArrowLeft: -1, ArrowRight: 1, ArrowUp: -7, ArrowDown: 7 }[e.key];
      if (e.key === 'Escape') { if (hov) { pin = null; setHov(null); e.preventDefault(); } return; }
      if (step === undefined && e.key !== 'Home' && e.key !== 'End') return;
      e.preventDefault(); hold(); touched = true; pin = null;
      let d = hov ? hov.d : set.open[0].d - (step || 0);
      if (e.key === 'Home') d = 1; else if (e.key === 'End') d = set.M.days; else d = clamp(d + step, 1, set.M.days);
      setHov(set.cells[d - 1], 'key');
    });
    view.addEventListener('blur', () => { if (hovSrc === 'key') setHov(null); });

    // o passeio sozinho: cada jeito de ver por vez, com um toque no que ele tem de melhor, e a troca de mês
    let stopped = false; let idle = null; let autoFoc = false; let autoIso = false; let touched = false;
    const autoPro = (i) => { autoIso = i >= 0; isoPro(i); };
    const autoFocus = (f) => { autoFoc = !!f; setFocus(f); };
    const STEPS = [
      (t) => { t.add(() => goLens(1), 0).add(() => autoPro(0), 1.8).add(() => autoPro(1), 2.8).add(() => autoPro(2), 3.8).add(() => autoPro(-1), 4.8); return 6.6; },
      (t) => { t.add(() => goLens(2), 0).add(() => autoFocus({ t: 'fp', p: 0 }), 2.2).add(() => autoFocus(null), 3.8); return 5.4; },
      (t) => { t.add(() => goLens(3), 0); return 6.6; },
      (t) => { t.add(() => goLens(0), 0).add(() => autoFocus({ t: 'wk', col: 6 }), 1).add(() => autoFocus(null), 2.5).add(() => goMonth(0), 3).add(() => goMonth(1), 6); return 8.4; },
    ];
    const stepOf = (k) => (k + 3) % 4;
    const run = (i) => {
      if (cyc) cyc.kill();
      touched = false; if (pin) { pin = null; setHov(null); }
      cyc = G.timeline({ paused: !onScreen || held });
      cycDur = STEPS[i](cyc);
      cyc.add(() => run((i + 1) % 4), cycDur);
    };
    function hold() {
      held = true; if (cyc) cyc.pause(); if (idle) { idle.kill(); idle = null; }
      if (autoFoc) { autoFoc = false; setFocus(null); }
      if (autoIso) { autoIso = false; isoPro(-1); }
    }
    const release = (wait) => {
      held = false; if (stopped || !ready) return;
      if (idle) idle.kill();
      idle = G.delayedCall(wait, () => { idle = null; if (!held && onScreen) run((stepOf(lens) + 1) % 4); });
    };
    const stage = $('.gm-stage', sec);
    stage.addEventListener('pointerenter', (e) => { if (e.pointerType === 'mouse') hold(); });
    stage.addEventListener('pointerleave', (e) => { if (e.pointerType === 'mouse') release(touched ? 12 : 2.4); });
    stage.addEventListener('focusin', hold);
    stage.addEventListener('focusout', (e) => { if (!stage.contains(e.relatedTarget)) release(3); });

    // os botões: jeito de ver, mês, dia da semana, profissional e as faltas de cada uma
    const tapHold = () => { if (!canHover) { hold(); release(9); } };
    // a aba abre com o mouse parado nela (ou depois de um tempo ali); quem só atravessa a lista não troca nada
    lensB.forEach((b, k) => {
      let wait = 0; let last = 0; let px = 0; let py = 0; let t0 = 0;
      const enter = () => { wait = 0; last = performance.now(); touched = true; if (k === lens) again(k); else goLens(k); };
      const arm = (e) => { px = e.clientX; py = e.clientY; clearTimeout(wait); const w = setTimeout(() => requestAnimationFrame(() => { if (wait === w && b.matches(':hover')) enter(); }), 140); wait = w; };
      const off = () => { clearTimeout(wait); wait = 0; b.classList.remove('is-hot'); };
      b.addEventListener('pointerenter', (e) => {
        if (e.pointerType !== 'mouse' || (!ready && anim)) return;
        b.classList.add('is-hot'); if (k !== lens) playGlyph(k);
        t0 = performance.now(); arm(e);
      });
      b.addEventListener('pointermove', (e) => {
        if (!wait || e.pointerType !== 'mouse') return;
        if (performance.now() - t0 < 420 && Math.hypot(e.clientX - px, e.clientY - py) > 2) arm(e);
      });
      b.addEventListener('pointerleave', off); b.addEventListener('blur', off);
      b.addEventListener('click', () => {
        if (!ready && anim) return;
        clearTimeout(wait);
        if (performance.now() - last > 900) enter();
        tapHold();
      });
    });
    monB.forEach((b, m) => {
      b.addEventListener('click', () => { if (!ready && anim) return; touched = true; goMonth(m); tapHold(); });
      const past = (on) => { if (on && (m === mon || monTl || (!ready && anim))) return; G.to(st, { kPast: on ? 1 : 0, duration: anim ? (on ? 0.8 : 0.3) : 0, ease: 'power2.out', overwrite: 'auto', onUpdate: need }); };
      b.addEventListener('pointerenter', (e) => { if (e.pointerType === 'mouse') past(true); });
      b.addEventListener('pointerleave', () => past(false));
      b.addEventListener('focus', () => { if (b.matches(':focus-visible')) past(true); });
      b.addEventListener('blur', () => past(false));
    });
    const hoverish = (b, on, off) => {
      b.addEventListener('pointerenter', (e) => { if (e.pointerType === 'mouse') on(); });
      b.addEventListener('pointerleave', (e) => { if (e.pointerType === 'mouse') off(); });
      b.addEventListener('focus', () => { if (b.matches(':focus-visible')) on(); });
      b.addEventListener('blur', off);
    };
    wkB.forEach((b) => {
      const f = () => ({ t: 'wk', col: +b.dataset.wk });
      hoverish(b, () => setFocus(f()), () => { if (foc && foc.t === 'wk') setFocus(null); });
      b.addEventListener('click', () => { setFocus(foc && foc.t === 'wk' && foc.col === +b.dataset.wk ? null : f()); tapHold(); });
    });
    fpB.forEach((b) => {
      const f = () => ({ t: 'fp', p: +b.dataset.fp });
      hoverish(b, () => setFocus(f()), () => { if (foc && foc.t === 'fp') setFocus(null); });
      b.addEventListener('click', () => { setFocus(foc && foc.t === 'fp' && foc.p === +b.dataset.fp ? null : f()); tapHold(); });
    });
    proB.forEach((b, i) => {
      hoverish(b, () => { if (lens === 1) isoPro(i); }, () => { if (lens === 1 && isoNow === i) isoPro(-1); });
      b.addEventListener('click', () => { if (lens === 1) isoPro(isoNow === i ? -1 : i); tapHold(); });
    });

    // sem movimento: o mês de dezembro já de pé, e os botões trocam na hora
    if (!anim) {
      ready = true; st.floor = 1; st.lab = 1;
      sets[1].a = 1; sets[1].cells.forEach((c) => { c.a = 1; c.h = c.open ? c.n : 0; });
      showRead(true);
      onScreen = true; need();
      return;
    }

    // a chegada: o chão acende, os quadrados de novembro deitam um a um, as colunas sobem dia a dia; depois a página
    // vira para dezembro e o passeio começa
    mon = 0; showRead(true);
    $$('[data-n]', sec).forEach((b) => { b.textContent = '0'; });
    whenSeen(view, () => {
      const nov = sets[0];
      const t = G.timeline({ onUpdate: need, onComplete: () => { ready = true; if (!held) run(0); } });
      t.to(st, { floor: 1, duration: 1.1, ease: 'power1.out' }, 0)
        .set(nov, { a: 1 }, 0.15)
        .fromTo(nov.cells, { a: 0 }, { a: 1, duration: 0.4, ease: 'power2.out', stagger: 0.022 }, 0.2)
        .to(st, { lab: 1, duration: 0.8 }, 0.7)
        .to(nov.open, { h: (i, c) => c.n, duration: 0.6, ease: 'back.out(1.5)', stagger: 0.05 }, 1)
        .add(() => showRead(), 1)
        .add(() => goMonth(1), 3.4)
        .to({}, { duration: 2.2 }, 3.4);
    }, '0px 0px -15% 0px');

    // só anda e só desenha com a seção na tela
    new IntersectionObserver(([e]) => {
      onScreen = e.isIntersecting;
      if (onScreen) { need(); if (cyc && !held) cyc.resume(); } else if (cyc) cyc.pause();
    }, { rootMargin: '60px 0px' }).observe(sec);
  }

  /* =========================================================
     HORÉLIA NEGÓCIOS: o mesmo dia de dois jeitos. À esquerda, o WhatsApp e o caderno;
     à direita, a agenda do dia completa, como o salão vê no Horélia Negócios.
     ========================================================= */
  const DUO_CHAT = [
    ['in', 'Oi! Tem horário amanhã de manhã?', '07:12'],
    ['in', 'Qual o valor da escova?', '07:40'],
    ['out', 'Bom dia! Tenho 10h ou 15h', '09:58'],
    ['in', 'Ah, 10h não consigo', '10:31'],
    ['in', 'Pode ser 15h então?', '10:32'],
    ['in', 'Oi, vou precisar desmarcar hoje', '11:05'],
    ['in', 'Tem vaga pra pé e mão sábado?', '12:20'],
    ['in', 'Oiii, ainda tem o horário das 15h?', '13:47'],
    ['out', 'Desculpa a demora! O das 15h já foi', '14:15'],
    ['in', 'Esqueci, era hoje?', '17:02'],
  ];
  const DUO_PROS = {
    ana: { n: 'Ana Paula', c: '#B63B64', img: 'pro-ana-paula.jpg' },
    bia: { n: 'Bianca', c: '#2F6B4F', img: 'pro-bianca.jpg' },
    carol: { n: 'Carol', c: '#8E4A6A', img: 'pro-carol.jpg' },
    ju: { n: 'Juliana', c: '#8A5A0B', img: 'pro-juliana.jpg' },
  };
  // hora, fim, cliente, serviço, duração, profissional, como chegou
  const DUO_DAY = [
    ['09:00', '09:45', 'Fernanda Lima', 'Escova modelada', '45 min', 'ana', 'ok', 'Confirmou pelo lembrete'],
    ['10:00', '11:00', 'Renata Alves', 'Pé e mão', '1h', 'bia', 'ok', 'Confirmou pelo lembrete'],
    ['14:00', '15:15', 'Aline Duarte', 'Alongamento de unhas', '1h15', 'bia', 'app', 'Marcou pelo app às 06:15'],
    ['now', '14:20'],
    ['15:00', '15:45', 'Maria Souza', 'Escova modelada', '45 min', 'ana', 'app', 'Marcou pelo app às 23:40'],
    ['15:30', '16:15', 'Marina Costa', 'Esmaltação em gel', '45 min', 'carol', 'wait', 'Veio da lista de espera'],
    ['16:30', '17:30', 'Tatiane Silva', 'Hidratação profunda', '1h', 'ju', 'ok', 'Confirmou pelo lembrete'],
  ];
  const DUO_IC = { ok: 'check', app: 'phone', wait: 'hourglass' };

  function initDuo() {
    const duo = $('[data-duo]');
    if (!duo) return;
    const stage = $('.duo-stage', duo);
    const knob = $('.duo-knob', duo);
    const feed = $('.chat-feed', duo);
    const calm = $('.calm', duo);
    feed.innerHTML = DUO_CHAT.map(([w, t, h]) => `<p class="cb cb-${w}">${t}<small>${h}</small></p>`).join('');
    const rows = DUO_DAY.map((r) => {
      if (r[0] === 'now') return `<li class="cl-now" aria-hidden="true"><span>${r[1]}</span><i></i></li>`;
      const [t0, t1, who, svc, dur, pk, how, hows] = r;
      const pr = DUO_PROS[pk];
      return `<li class="cr" style="--pc:${pr.c}"><time><b>${t0}</b><small>${t1}</small></time><span class="cr-who"><b>${who}</b><span>${svc} · ${dur}</span></span><em class="cr-how is-${how}"><svg aria-hidden="true"><use href="#i-${DUO_IC[how]}"/></svg>${hows}</em><span class="cr-pro"><img src="../../kit/fotos/${pr.img}" alt="" width="64" height="64" loading="lazy" decoding="async"><small>${pr.n}</small></span></li>`;
    }).join('');
    calm.innerHTML = `<div class="cl"><header class="cl-top"><span class="cl-logo" aria-hidden="true">BF</span><span class="cl-salon"><b>Studio Bela Flor</b><small>Sexta, 13 de novembro</small></span><span class="cl-sum"><span><b>6</b> horários</span><span class="is-good"><b>0</b> conflitos</span><span class="is-good"><b>0</b> mensagens para responder</span></span></header><ol class="cl-list">${rows}</ol></div>`;

    const mob = mqMobile.matches;
    const home = mob ? 8 : 38;
    let v = 50;
    const set = (x) => {
      v = clamp(x, 4, 96);
      stage.style.setProperty('--cut', `${v.toFixed(2)}%`);
      knob.setAttribute('aria-valuenow', String(Math.round(v)));
    };
    // no celular as duas metades não cabem lado a lado: começa no caderno e termina na agenda inteira
    set(mob ? 92 : home);
    let drag = false;
    const at = (e) => { const r = stage.getBoundingClientRect(); return ((e.clientX - r.left) / r.width) * 100; };
    const sw = { v: mob ? 92 : home };
    stage.addEventListener('pointerdown', (e) => { drag = true; stage.setPointerCapture(e.pointerId); stage.classList.add('is-drag'); set(at(e)); if (G) G.killTweensOf(sw); });
    stage.addEventListener('pointermove', (e) => { if (drag) set(at(e)); });
    const up = () => { drag = false; stage.classList.remove('is-drag'); };
    stage.addEventListener('pointerup', up); stage.addEventListener('pointercancel', up);
    knob.addEventListener('keydown', (e) => {
      if (e.key === 'ArrowLeft' || e.key === 'ArrowDown') { e.preventDefault(); set(v - 5); }
      if (e.key === 'ArrowRight' || e.key === 'ArrowUp') { e.preventDefault(); set(v + 5); }
      if (e.key === 'Home') { e.preventDefault(); set(4); }
      if (e.key === 'End') { e.preventDefault(); set(96); }
    });
    if (!anim) { if (mob) set(8); return; }
    whenSeen(stage, () => {
      const tl = G.timeline({ onUpdate: () => set(sw.v) });
      if (mob) tl.to(sw, { v: 8, duration: 2.2, ease: 'power2.inOut', delay: 0.6 });
      else {
        tl.to(sw, { v: 70, duration: 1.1, ease: 'power2.inOut' })
          .to(sw, { v: 24, duration: 1.4, ease: 'power2.inOut' })
          .to(sw, { v: home, duration: 1, ease: 'power2.inOut' });
      }
      G.fromTo($$('.cb', feed), { opacity: 0, y: 14 }, { opacity: 1, y: 0, duration: 0.5, stagger: 0.12, ease: 'expo.out' });
      G.fromTo($$('.cr, .cl-now', calm), { opacity: 0, x: 26 }, { opacity: 1, x: 0, duration: 0.9, stagger: 0.07, ease: 'expo.out', delay: 0.3, clearProps: 'transform' });
    }, '0px 0px -25% 0px');
  }

  /* =========================================================
     PLANOS: um jardim desenhado com fios de luz. Botão, Flor, Buquê e Jardim: ele cresce
     e ganha cor conforme o tamanho da equipe.
     No computador, os quatro lado a lado, cada um com o seu canteiro; no celular, um jardim só que muda com o plano.
     ========================================================= */
  const PLANS = [
    { n: 'Botão', price: 49, team: 1 },
    { n: 'Flor', price: 79, team: 3 },
    { n: 'Buquê', price: 99, team: 5 },
    { n: 'Jardim', price: 149, team: 8 },
  ];
  const planOf = (t) => (t <= 1 ? 0 : t <= 3 ? 1 : t <= 5 ? 2 : 3);
  // cada flor: posição (-1 a 1), tamanho, abertura (0 botão, 1 aberta), brilho e caule
  const BLOOMS = [
    [{ x: 0, y: 0.12, s: 0.62, o: 0.08, a: 1, st: 1 }],
    [{ x: 0, y: 0, s: 0.9, o: 1, a: 1, st: 0 }],
    [{ x: 0, y: -0.12, s: 0.62, o: 1, a: 1, st: 1 }, { x: -0.5, y: 0.08, s: 0.42, o: 0.85, a: 1, st: 1 }, { x: 0.5, y: 0.1, s: 0.4, o: 0.6, a: 1, st: 1 }],
    [{ x: 0, y: -0.3, s: 0.46, o: 1, a: 1, st: 1 }, { x: -0.56, y: -0.08, s: 0.34, o: 0.9, a: 1, st: 1 }, { x: 0.58, y: -0.12, s: 0.36, o: 1, a: 1, st: 1 },
      { x: -0.26, y: 0.28, s: 0.3, o: 0.75, a: 1, st: 1 }, { x: 0.3, y: 0.3, s: 0.28, o: 0.5, a: 1, st: 1 }, { x: -0.8, y: 0.38, s: 0.2, o: 0.2, a: 1, st: 1 },
      { x: 0.82, y: 0.36, s: 0.22, o: 0.3, a: 1, st: 1 }, { x: 0.02, y: 0.5, s: 0.18, o: 0.1, a: 1, st: 1 }],
  ];
  // a cor de cada flor do jardim: base, meio e ponta das pétalas
  const GARDEN_PAL = [
    ['232,92,140', '248,176,202', '255,236,243'],
    ['186,130,220', '222,190,240', '246,236,255'],
    ['242,140,104', '250,196,168', '255,240,230'],
    ['232,182,82', '246,218,146', '255,246,222'],
    ['240,120,170', '250,196,220', '255,238,246'],
    ['160,104,200', '206,166,230', '242,230,252'],
    ['236,104,112', '248,176,176', '255,236,236'],
    ['250,170,196', '253,214,228', '255,244,248'],
  ];

  function makeGarden(cv, opt = {}) {
    const ctx = cv.getContext('2d');
    const max = opt.max || 8;
    const fl = Array.from({ length: max }, (_, i) => ({ x: 0, y: 0, s: 0, o: 0, a: 0, st: 0, ph: i * 1.7, n: i === 0 ? 9 : 6 + (i % 3), pal: GARDEN_PAL[i % GARDEN_PAL.length] }));
    const motes = Array.from({ length: opt.motes == null ? 46 : opt.motes }, (_, i) => ({ x: Math.random(), y: Math.random(), v: 0.02 + Math.random() * 0.05, r: 0.5 + Math.random() * 1.4, t: Math.random() * 6, c: GARDEN_PAL[i % GARDEN_PAL.length][1] }));
    let W = 0; let H = 0; let dpr = 1; let T = Math.random() * 4000;
    const g = {
      fl,
      resize() {
        const r = cv.getBoundingClientRect();
        W = r.width; H = r.height;
        dpr = Math.min(opt.dpr || 2, devicePixelRatio || 1);
        cv.width = Math.max(1, Math.round(W * dpr)); cv.height = Math.max(1, Math.round(H * dpr));
      },
      to(set, instant, dim = 1) {
        fl.forEach((f, k) => {
          const t0 = set[k] || { x: f.x, y: f.y, s: 0, o: f.o, a: 0, st: 0 };
          const t = { ...t0, a: t0.a * dim, o: t0.o * (dim < 1 ? 0.7 : 1) };
          if (!anim || instant) Object.assign(f, t);
          else G.to(f, { ...t, duration: 1.6, ease: 'expo.inOut', delay: k * 0.04, overwrite: true });
        });
      },
    };
    const petal = (ctx, cx, cy, ang, len, wid, k, alpha, pal) => {
      // uma pétala: fios curvos do centro até a ponta, mais abertos no meio
      const ca = Math.cos(ang); const sa = Math.sin(ang);
      const tx = cx + ca * len; const ty = cy + sa * len;
      const gr = ctx.createLinearGradient(cx, cy, tx, ty);
      gr.addColorStop(0, `rgba(${pal[0]}, ${0.9 * alpha})`);
      gr.addColorStop(0.6, `rgba(${pal[1]}, ${0.62 * alpha})`);
      gr.addColorStop(1, `rgba(${pal[2]}, ${0.26 * alpha})`);
      ctx.strokeStyle = gr;
      ctx.beginPath();
      for (let j = 0; j <= k; j += 1) {
        const f = (j / k) * 2 - 1;
        const mx = cx + ca * len * 0.55 - sa * wid * f; const my = cy + sa * len * 0.55 + ca * wid * f;
        ctx.moveTo(cx, cy); ctx.quadraticCurveTo(mx, my, tx, ty);
      }
      ctx.stroke();
    };
    // uma flor inteira: duas camadas de pétalas e o miolo. rot é o giro de agora (0 no sprite, que gira inteiro)
    const flower = (ctx, f, cx, cy, R, br, rot, k, base) => {
      ctx.lineWidth = k === 9 ? 0.7 : 0.8;
      const len = f.s * R * 0.9 * br;
      const r0 = base ? f.ph * 0.3 : rot;
      for (let layer = 0; layer < 2; layer += 1) {
        const n = layer ? Math.max(5, f.n - 3) : f.n;
        const L = len * (layer ? 0.58 : 1);
        for (let i = 0; i < n; i += 1) {
          const open = -Math.PI / 2 + ((i - (n - 1) / 2) / n) * Math.PI * 2 + r0 * f.o + (layer ? Math.PI / n : 0);
          const closed = -Math.PI / 2 + ((i / (n - 1)) - 0.5) * 0.7 * (layer ? 0.6 : 1);
          const ang = lerp(closed, open, f.o);
          petal(ctx, cx, cy, ang, L * lerp(0.9, 1, f.o), L * lerp(0.16, 0.34, f.o), k, f.a * (layer ? 0.9 : 0.75), f.pal);
        }
      }
      // o miolo dourado
      const mr = Math.max(1.6, f.s * R * 0.045);
      const mg = ctx.createRadialGradient(cx, cy, 0, cx, cy, mr * 2.2);
      mg.addColorStop(0, `rgba(255, 236, 190, ${0.95 * f.a})`); mg.addColorStop(0.45, `rgba(246, 196, 110, ${0.7 * f.a})`); mg.addColorStop(1, 'rgba(246, 196, 110, 0)');
      ctx.fillStyle = mg; ctx.beginPath(); ctx.arc(cx, cy, mr * 2.2, 0, Math.PI * 2); ctx.fill();
    };
    g.draw = (dt) => {
      T += dt;
      ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
      ctx.clearRect(0, 0, W, H);
      const R = Math.min(W, H) * 0.5 * (opt.scale || 1);
      const ox = W / 2; const oy = H / 2 + (opt.dy || 0) * H;
      const hi = !mqMobile.matches && W > 260;
      ctx.globalCompositeOperation = 'lighter';
      fl.forEach((f) => {
        if (f.a < 0.01 || f.s < 0.01) return;
        const cx = ox + f.x * R; const cy = oy + f.y * R;
        const rr = f.s * R * 1.15;
        const gr = ctx.createRadialGradient(cx, cy, 0, cx, cy, rr);
        gr.addColorStop(0, `rgba(${f.pal[0]}, ${0.3 * f.a})`); gr.addColorStop(1, `rgba(${f.pal[0]}, 0)`);
        ctx.fillStyle = gr; ctx.fillRect(cx - rr, cy - rr, rr * 2, rr * 2);
      });
      // caules e folhas em verde-sálvia, descendo até o pé
      ctx.lineWidth = 0.8;
      fl.forEach((f) => {
        if (f.a < 0.01 || f.st < 0.01) return;
        const cx = ox + f.x * R; const cy = oy + f.y * R;
        const bx = ox + f.x * R * 0.25; const by = oy + R * 0.92;
        ctx.strokeStyle = `rgba(150, 205, 172, ${0.42 * f.a * f.st})`;
        ctx.beginPath(); ctx.moveTo(cx, cy + f.s * R * 0.12);
        ctx.quadraticCurveTo(cx + (bx - cx) * 0.2 + Math.sin(T * 0.0006 + f.ph) * 6, cy + (by - cy) * 0.6, bx, by); ctx.stroke();
        const ly = cy + (by - cy) * 0.5; const lx = cx + (bx - cx) * 0.45;
        const sd = f.x > 0 ? 1 : -1;
        for (let j = 0; j < 4; j += 1) {
          ctx.beginPath(); ctx.moveTo(lx, ly);
          ctx.quadraticCurveTo(lx + sd * (18 + j * 3) * f.s * 2, ly - 22 * f.s * 2 + j * 4, lx + sd * 42 * f.s * 2, ly - 6 * f.s * 2);
          ctx.stroke();
        }
      });
      // pétalas: duas camadas que giram devagar em sentidos opostos. Uma flor parada vira uma figura pronta
      // (sprite), refeita só quando muda de forma: a cada quadro ela só gira e respira, num drawImage
      const k = hi ? 9 : 5;
      fl.forEach((f) => {
        if (f.a < 0.01 || f.s < 0.01) return;
        const cx = ox + f.x * R; const cy = oy + f.y * R;
        const br = 1 + Math.sin(T * 0.0009 + f.ph) * 0.025;
        const rot = T * 0.00005 * (f.ph % 2 > 1 ? 1 : -1) + f.ph * 0.3;
        const key = `${f.o.toFixed(3)}|${f.s.toFixed(3)}|${f.a.toFixed(3)}|${R.toFixed(1)}|${dpr}|${k}`;
        if (key !== f.key) { f.key = key; f.still = 0; } else f.still += 1;
        if (f.still < 3) { flower(ctx, f, cx, cy, R, br, rot, k); return; }
        if (f.spKey !== key) {
          const half = Math.ceil(f.s * R * 0.9 + 6);
          const sp = f.sp || (f.sp = document.createElement('canvas'));
          sp.width = sp.height = Math.ceil(half * 2 * dpr);
          const c2 = sp.getContext('2d');
          c2.setTransform(dpr, 0, 0, dpr, 0, 0); c2.clearRect(0, 0, half * 2, half * 2);
          c2.globalCompositeOperation = 'lighter';
          flower(c2, f, half, half, R, 1, 0, k, true);
          f.half = half; f.spKey = key;
        }
        ctx.save();
        // o sprite já traz o giro fixo de cada flor; aqui entra só o giro do tempo, como na flor desenhada
        ctx.translate(cx, cy); ctx.rotate((rot - f.ph * 0.3) * f.o * f.o); ctx.scale(br, br);
        ctx.drawImage(f.sp, -f.half, -f.half, f.half * 2, f.half * 2);
        ctx.restore();
      });
      // pólen colorido que sobe devagar
      motes.forEach((m) => {
        m.y -= m.v * dt * 0.00006; if (m.y < -0.05) { m.y = 1.05; m.x = Math.random(); }
        const a = 0.28 + Math.sin(T * 0.002 + m.t) * 0.26;
        ctx.fillStyle = `rgba(${m.c}, ${Math.max(0, a)})`;
        ctx.beginPath(); ctx.arc(m.x * W, m.y * H, m.r, 0, Math.PI * 2); ctx.fill();
      });
      ctx.globalCompositeOperation = 'source-over';
    };
    return g;
  }

  // a faixa de equipe: número e plural
  const bindTeam = (box, onPick) => {
    const range = $('input[type=range]', box);
    const teamEl = $('[data-team]', box);
    const teamW = $('[data-team-w]', box);
    const perEl = $('[data-per]', box);
    // quanto o plano sai por profissional: a conta que a dona faz de cabeça, feita na hora
    const per = { v: 0 };
    const perText = (t, v) => {
      const pl = PLANS[planOf(t)];
      if (t === 1) return `Atendendo sozinha, o plano ${pl.n} sai por ${money(pl.price)} ao mês.`;
      if (t >= 10) return `Com 10 ou mais profissionais, o plano ${pl.n} sai por ${money(v)} ou menos por profissional ao mês.`;
      return `Com ${t} profissionais, o plano ${pl.n} sai por ${money(v)} por profissional ao mês.`;
    };
    const setTeam = (t) => {
      teamEl.textContent = t >= 10 ? '10+' : String(t);
      teamW.textContent = t === 1 ? 'profissional' : 'profissionais';
      range.style.setProperty('--pct', `${((t - 1) / 9) * 100}%`);
      if (!perEl) return;
      const goal = Math.round((PLANS[planOf(t)].price / t) * 100) / 100;
      if (!anim || !per.v) { per.v = goal; perEl.textContent = perText(t, goal); return; }
      G.to(per, { v: goal, duration: 0.6, ease: 'power3.out', overwrite: true, onUpdate: () => { perEl.textContent = perText(t, Math.round(per.v * 100) / 100); } });
    };
    range.addEventListener('input', () => { const t = +range.value; setTeam(t); onPick(planOf(t)); });
    setTeam(+range.value);
    return { range, setTeam, pick: (k) => { range.value = String(Math.min(10, PLANS[k].team)); setTeam(+range.value); } };
  };
  const gardens = [];
  let gardenTick = false;
  const tickGardens = () => {
    if (gardenTick || !anim) return;
    gardenTick = true;
    let last = performance.now();
    G.ticker.add(() => {
      const now = performance.now(); const dt = Math.min(64, now - last); last = now;
      if (document.hidden) return;
      gardens.forEach((gd) => { if (gd.live) gd.g.draw(dt); });
    });
  };
  const watch = (el, gd, sec) => {
    new IntersectionObserver(([e]) => { gd.live = e.isIntersecting; if (sec) sec.classList.toggle('is-live', e.isIntersecting); }, { rootMargin: '120px 0px' }).observe(el);
  };

  function initPlans() {
    initPlansA();
    initPlansB();
  }

  // proposta A: um jardim só, que cresce conforme o plano
  function initPlansA() {
    const box = $('[data-plans]');
    if (!box) return;
    const g = makeGarden($('.bl-cv', box));
    const gd = { g, live: false };
    gardens.push(gd);
    const word = $('[data-word]', box);
    const priceEl = $('[data-price]', box);
    const rows = $$('.pl', box);
    let plan = -1;
    const showPlan = (i, instant) => {
      if (i === plan) return;
      plan = i;
      g.to(BLOOMS[i], instant);
      rows.forEach((r, k) => {
        const on = k === i;
        r.classList.toggle('is-on', on);
        $('.pl-head', r).setAttribute('aria-expanded', String(on));
      });
      if (anim && !instant) {
        G.fromTo(word, { opacity: 0, yPercent: 30, filter: 'blur(8px)' }, { opacity: 1, yPercent: 0, filter: 'blur(0px)', duration: 1.1, ease: 'expo.out', clearProps: 'filter' });
        word.textContent = PLANS[i].n;
        const o = { v: +priceEl.textContent };
        G.to(o, { v: PLANS[i].price, duration: 1.1, ease: 'power3.out', onUpdate: () => { priceEl.textContent = String(Math.round(o.v)); } });
      } else { word.textContent = PLANS[i].n; priceEl.textContent = String(PLANS[i].price); }
    };
    const team = bindTeam($('.bl-panel', box), (k) => showPlan(k));
    rows.forEach((r, k) => $('.pl-head', r).addEventListener('click', () => { team.pick(k); showPlan(k); }));
    g.resize();
    showPlan(planOf(+team.range.value), true);
    addEventListener('resize', () => g.resize());
    if (!anim) { g.draw(16); return; }
    watch(box, gd, box.closest('section'));
    tickGardens();
    // ao chegar, a flor nasce do botão
    whenSeen(box, () => {
      const target = plan; plan = -1;
      showPlan(0, true);
      g.fl[0].s = 0; g.fl[0].a = 0;
      G.to(g.fl[0], { s: BLOOMS[0][0].s, a: 1, duration: 1.2, ease: 'expo.out', onComplete: () => G.delayedCall(0.3, () => showPlan(target)) });
    }, '0px 0px -20% 0px');
  }

  // proposta B: os quatro planos lado a lado, cada um com o seu canteiro
  function initPlansB() {
    const box = $('[data-plans-b]');
    if (!box) return;
    const cards = $$('.bq-card', box);
    const list = $('.bq-list', box);
    const gs = cards.map((c, i) => {
      const g = makeGarden($('.bq-cv', c), { max: BLOOMS[i].length, motes: 12, scale: 0.92, dy: 0.04, dpr: 1.75 });
      const gd = { g, live: false };
      gardens.push(gd);
      watch(c, gd, null);
      return g;
    });
    let plan = -1;
    const showPlan = (i, instant) => {
      if (i === plan) return;
      plan = i;
      cards.forEach((c, k) => {
        const on = k === i;
        c.classList.toggle('is-on', on);
        $('.bq-cta', c).classList.toggle('btn-primary', on);
        gs[k].to(BLOOMS[k], instant, on ? 1 : 0.5);
      });
      // no celular, o cartão escolhido vem para o centro da faixa
      if (mqMobile.matches) {
        const c = cards[i];
        list.scrollTo({ left: c.offsetLeft - (list.clientWidth - c.clientWidth) / 2, behavior: anim && !instant ? 'smooth' : 'auto' });
      }
    };
    const team = bindTeam($('.bq-top', box), (k) => showPlan(k));
    if (anim) new IntersectionObserver(([e]) => box.closest('section').classList.toggle('is-live', e.isIntersecting), { rootMargin: '120px 0px' }).observe(box);
    cards.forEach((c, k) => c.addEventListener('pointerenter', () => { if (canHover) gs[k].to(BLOOMS[k], false, 1); }));
    cards.forEach((c, k) => c.addEventListener('pointerleave', () => { if (canHover && k !== plan) gs[k].to(BLOOMS[k], false, 0.5); }));
    cards.forEach((c, k) => c.addEventListener('click', (e) => { if (!e.target.closest('a')) { team.pick(k); showPlan(k); } }));
    const fit = () => gs.forEach((g) => g.resize());
    fit();
    showPlan(planOf(+team.range.value), true);
    addEventListener('resize', fit);
    if (!anim) { gs.forEach((g) => g.draw(16)); return; }
    tickGardens();
    whenSeen(box, () => {
      fit();
      gs.forEach((g, k) => { g.fl.forEach((f) => { f.s = 0; }); g.to(BLOOMS[k], false, k === plan ? 1 : 0.5); });
    }, '0px 0px -20% 0px');
  }

  function initQr() {
    const box = $('[data-qr]');
    if (!box || typeof window.qrcode !== 'function') return;
    const qr = window.qrcode(0, 'M');
    qr.addData(DOWNLOAD_URL);
    qr.make();
    box.innerHTML = qr.createSvgTag({ cellSize: 4, margin: 0, scalable: true, title: 'QR code para baixar a Horélia' }).replace(/fill="black"/g, 'fill="#561A35"').replace(/fill="white"/g, 'fill="#FFFDFB"');
  }

  /* ---------- rodapé: a luz na marca ---------- */
  function initFoot() {
    const mark = $('[data-footmark]');
    const lit = $('.wm-foot-lit', mark);
    const rip = document.createElement('span');
    rip.className = 'wm wm-foot foot-ripple';
    mark.appendChild(rip);
    const st = { x: 0, y: 0, r: 0 };
    const paint = () => { lit.style.setProperty('--mx', `${st.x}px`); lit.style.setProperty('--my', `${st.y}px`); lit.style.setProperty('--r', `${Math.max(0, st.r)}px`); };
    const local = (e) => { const b = mark.getBoundingClientRect(); return [e.clientX - b.left, e.clientY - b.top]; };
    if (canHover && G) {
      // a luz segue o mouse com um leve atraso e abre um pouco mais quando ele anda rápido;
      // as letras se inclinam de leve para o lado do mouse, como uma placa em relevo
      const qx = G.quickTo(st, 'x', { duration: 0.6, ease: 'power3', onUpdate: paint });
      const qy = G.quickTo(st, 'y', { duration: 0.6, ease: 'power3', onUpdate: paint });
      const qr = G.quickTo(st, 'r', { duration: 0.9, ease: 'power3', onUpdate: paint });
      G.set(mark, { transformPerspective: 1600 });
      const ry = G.quickTo(mark, 'rotationY', { duration: 1.2, ease: 'power3' });
      const rx = G.quickTo(mark, 'rotationX', { duration: 1.2, ease: 'power3' });
      let last = null;
      mark.addEventListener('pointerenter', (e) => { const [x, y] = local(e); st.x = x; st.y = y; last = [x, y]; qr(240); });
      mark.addEventListener('pointermove', (e) => {
        const [x, y] = local(e);
        const speed = last ? Math.hypot(x - last[0], y - last[1]) : 0;
        last = [x, y];
        qx(x); qy(y); qr(240 + Math.min(80, speed * 2.2));
        if (!still) { ry((x / mark.clientWidth - 0.5) * 5); rx(-(y / mark.clientHeight - 0.5) * 4); }
      });
      mark.addEventListener('pointerleave', () => { last = null; qr(0); ry(0); rx(0); });
    } else if (anim) {
      whenSeen(mark, () => {
        st.y = mark.clientHeight * 0.55; st.r = 160;
        loopInView(mark, G.fromTo(st, { x: 0 }, { x: () => mark.clientWidth, duration: 6, ease: 'sine.inOut', yoyo: true, repeat: -1, onUpdate: paint }));
      }, '0px');
    }
    // um toque solta uma onda de luz pelas letras
    mark.addEventListener('click', (e) => {
      if (!G) return;
      const [x, y] = local(e);
      rip.style.setProperty('--rx', `${x}px`); rip.style.setProperty('--ry', `${y}px`);
      const o = { r: 0 };
      G.fromTo(o, { r: 0 }, { r: mark.clientWidth * 0.95, duration: 1.8, ease: 'expo.out', onUpdate: () => rip.style.setProperty('--rr', `${o.r}px`) });
      G.fromTo(rip, { opacity: 1 }, { opacity: 0, duration: 1.8, ease: 'power2.in' });
    });
    if (anim) {
      const words = [$('.wm-foot', mark), lit];
      G.set(words, { yPercent: 40, opacity: 0 });
      whenSeen(mark, () => G.to(words, { yPercent: 0, opacity: 1, duration: 1.8, ease: 'expo.out' }), '0px 0px -6% 0px');
    }
  }

  /* ---------- folhas: lojas e teste grátis ---------- */
  function initSheets() {
    let open = null;
    const show = (sheet, opener) => {
      sheet.hidden = false;
      open = { sheet, opener };
      if (lenis) lenis.stop();
      root.style.overflow = 'hidden';
      if (G) {
        G.fromTo($('.sheet-back', sheet), { opacity: 0 }, { opacity: 1, duration: 0.4 });
        G.fromTo($('.sheet-card', sheet), { y: 48, opacity: 0 }, { y: 0, opacity: 1, duration: 0.7, ease: 'expo.out', clearProps: 'transform' });
      }
      setTimeout(() => { const f = sheet.querySelector('input:not([hidden]), .btn'); if (f) f.focus(); }, 60);
    };
    const close = () => {
      if (!open) return;
      const { sheet, opener } = open;
      open = null;
      const done = () => { sheet.hidden = true; if (lenis) lenis.start(); root.style.overflow = ''; if (opener) opener.focus(); };
      if (G) G.to($('.sheet-card', sheet), { y: 30, opacity: 0, duration: 0.3, ease: 'power2.in', onComplete: done });
      else done();
    };
    document.addEventListener('click', (e) => {
      const store = e.target.closest('[data-store]');
      if (store) {
        const url = STORE_URLS[store.dataset.store];
        if (url) { store.href = url; return; }
        e.preventDefault();
        $('[data-store-name]').textContent = store.dataset.store === 'ios' ? 'App Store' : 'Google Play';
        show($('#sheet-store'), store);
        return;
      }
      const lead = e.target.closest('[data-lead]');
      if (lead) {
        e.preventDefault();
        const sheet = $('#sheet-lead');
        $('.lead-form', sheet).hidden = false;
        $('.lead-done', sheet).hidden = true;
        show(sheet, lead);
        return;
      }
      if (e.target.closest('[data-close]')) close();
    });
    document.addEventListener('keydown', (e) => {
      if (!open) return;
      if (e.key === 'Escape') { close(); return; }
      if (e.key !== 'Tab') return;
      const f = $$('a[href], button, input', open.sheet).filter((x) => !x.closest('[hidden]'));
      if (!f.length) return;
      if (e.shiftKey && document.activeElement === f[0]) { e.preventDefault(); f[f.length - 1].focus(); }
      else if (!e.shiftKey && document.activeElement === f[f.length - 1]) { e.preventDefault(); f[0].focus(); }
    });
    const form = $('.lead-form');
    form.addEventListener('submit', (e) => {
      e.preventDefault();
      const ok = $$('input', form).every((i) => i.value.trim().length > 1);
      $('.form-err', form).hidden = ok;
      if (!ok) { const first = $$('input', form).find((i) => i.value.trim().length < 2); if (first) first.focus(); return; }
      form.hidden = true;
      const done = $('.lead-done');
      done.hidden = false;
      if (G) G.fromTo(done, { opacity: 0, y: 12 }, { opacity: 1, y: 0, duration: 0.6, ease: 'expo.out' });
      $('.btn', done).focus();
    });
  }

  /* ---------- início ---------- */
  const safe = (fn) => { try { fn(); } catch (err) { console.error(fn.name, err); } };
  [initScroll, initQr, initHero, initFilm, initTitles, initReveals, initHub, initMes, initWorlds, initMarquees, initDuo, initFine, initPlans, initFinal, initFaq, initFoot, initSheets, initSky].forEach(safe);
  if (ST) {
    if (document.fonts && document.fonts.ready) document.fonts.ready.then(() => ST.refresh());
    addEventListener('load', () => ST.refresh());
  }
})();
