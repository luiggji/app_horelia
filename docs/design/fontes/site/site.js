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
        .finally(() => { busy.delete(i); inflight -= 1; requestAnimationFrame(() => pump(...aim)); });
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
      if (bmp.size > KEEP) {
        [...bmp.keys()].filter((i) => i !== 0 && i !== LASTF)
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

  /* ---------- a gestão em camadas: o painel do Horélia Negócios chega inteiro, deita em 3D e se abre em cinco camadas
     (resumo do mês com a meta, agenda, clientes, equipe e regras). Os nomes à esquerda se ligam às camadas por feixes de
     luz. Uma camada por vez desliza para fora da pilha, vem para a frente, faz o seu gesto e depois volta. O mouse num
     nome ou numa camada segura aquela; o mouse no palco desloca as camadas pela profundidade. Para fora da tela ---------- */
  function initGestao() {
    const sec = $('#gestao');
    if (!sec) return;
    const stage = $('.gs-stage', sec); const deck = $('.gs-deck', sec); const world = $('.gs-world', sec);
    const svg = $('.gs-wires', sec); const floor = $('.gs-floor', sec);
    const names = $$('.gs-names li', sec);
    const L = [];
    $$('.gs-l', sec).forEach((el) => { L[+el.dataset.l] = { el, inn: $('.gs-in', el), a: $('.gs-a', el) }; });
    const N = L.length;
    const wide = matchMedia('(min-width: 901px)');
    const RX = 55; const RZ = -36; const GAP = 64; const HOLD = 2.4;
    const SLOT = (l) => ({ x: 0, y: (2 - (N - 1 - l)) * GAP, rx: RX, rz: RZ, sc: 1 });
    const OUT = (l) => { const s = SLOT(l); return { ...s, x: 120, y: s.y - 52 }; };
    const NEAR = () => (wide.matches ? { x: 34, y: -6, rx: 24, rz: -12, sc: 0.95 } : { x: 0, y: 10, rx: 24, rz: -12, sc: 1.18 });
    const FRONT = () => (wide.matches ? { x: 40, y: -40, rx: 8, rz: -3, sc: 1.08 } : { x: 0, y: -16, rx: 6, rz: -2, sc: 1.32 });
    const zOf = (l) => N - l;
    let cur = -1; let front = -1; let tl = null; let wait = null; let flow = null;
    let held = false; let live = false; let ready = false;

    const setL = (l, s, o) => { G.set(L[l].el, { x: s.x, y: s.y, rotationX: s.rx, scale: s.sc, ...(o || {}) }); G.set(L[l].inn, { rotation: s.rz }); };
    const toL = (t, l, s, dur, ease, at, o) => t
      .to(L[l].el, { x: s.x, y: s.y, rotationX: s.rx, scale: s.sc, duration: dur, ease, ...(o || {}) }, at)
      .to(L[l].inn, { rotation: s.rz, duration: dur, ease }, at);

    // o palco cabe na largura: no celular o mundo encolhe inteiro
    const fit = () => {
      const k = Math.min(wide.matches ? 1.16 : 1, deck.clientWidth / 640);
      world.style.setProperty('--k', k.toFixed(3));
      deck.style.height = `${Math.round(600 * k)}px`;
    };
    fit();

    // os fios: do ponto de cada nome até a borda da sua camada, com um cometa que corre por cima
    const NS = 'http://www.w3.org/2000/svg';
    const mk = (cls, norm) => { const p = document.createElementNS(NS, 'path'); p.setAttribute('class', cls); if (norm) p.setAttribute('pathLength', '1'); svg.appendChild(p); return p; };
    const W = L.map(() => ({ b: mk('gs-wb'), t: mk('gs-wt', 1), h: mk('gs-wh', 1) }));
    const dots = names.map((n) => { const i = document.createElement('i'); i.className = 'gs-dot'; i.setAttribute('aria-hidden', 'true'); n.appendChild(i); return i; });
    const TAIL = 0.26; const HEAD = 0.05;
    const cometAt = (w, p) => { w.t.style.strokeDashoffset = TAIL - p; w.h.style.strokeDashoffset = HEAD - p; };
    W.forEach((w) => { w.t.style.strokeDasharray = `${TAIL} 3`; w.h.style.strokeDasharray = `${HEAD} 3`; cometAt(w, -1); });
    const comet = (l, dur) => {
      const o = { p: -0.02 };
      return G.to(o, { p: 1 + TAIL + 0.05, duration: dur, ease: 'power1.inOut', onUpdate: () => cometAt(W[l], o.p), onComplete: () => cometAt(W[l], -1) });
    };
    const wire = () => {
      if (!wide.matches) return;
      const r = stage.getBoundingClientRect();
      W.forEach((w, l) => {
        const d = dots[l].getBoundingClientRect(); const a = L[l].a.getBoundingClientRect();
        const x0 = d.left + d.width / 2 - r.left; const y0 = d.top + d.height / 2 - r.top;
        const x1 = a.left - r.left; const y1 = a.top - r.top;
        const mx = x0 + (x1 - x0) * 0.5;
        const path = `M${x0.toFixed(1)} ${y0.toFixed(1)}C${mx.toFixed(1)} ${y0.toFixed(1)} ${mx.toFixed(1)} ${y1.toFixed(1)} ${x1.toFixed(1)} ${y1.toFixed(1)}`;
        w.b.setAttribute('d', path); w.t.setAttribute('d', path); w.h.setAttribute('d', path);
      });
    };
    // os fios só são refeitos enquanto alguma coisa se mexe
    let dirtyTo = 0;
    const touch = (s) => { dirtyTo = Math.max(dirtyTo, performance.now() + s * 1000 + 120); };
    G.ticker.add(() => { if ((live || !anim) && performance.now() < dirtyTo) wire(); });
    addEventListener('resize', () => { fit(); touch(0.3); if (front >= 0 && !G.isTweening(L[front].el)) setL(front, FRONT()); });

    // os gestos de cada camada: start (o começo, sem animação), play (a animação) e end (o fim, sem animação)
    const fmt = (v) => `${v.toFixed(1).replace('.', ',')}%`;
    const S0 = (() => {
      const card = $('.gs-sum', sec);
      const mo = $$('[data-mo]', card); const nums = $$('[data-n]', card); const pct = $('[data-p]', card);
      const g = $('[data-g]', card); const gt = $('[data-gt]', card); const bar = $('.gs-bar i', card); const delta = $('.gs-delta', card);
      const val = (b, m) => +b.dataset.n.split(',')[m];
      const rA = mulberry(7); const rB = mulberry(19); const H = [[], []];
      for (let i = 0; i < 22; i += 1) { H[0].push(0.28 + rA() * 0.6); H[1].push(0.36 + rB() * 0.64); }
      const days = $('.gs-days', card);
      const bars = H[1].map(() => { const i = document.createElement('i'); days.appendChild(i); return i; });
      const show = (m) => {
        G.set(mo[m], { yPercent: 0, opacity: 1 }); G.set(mo[1 - m], { yPercent: m ? -100 : 100, opacity: 0 });
        nums.forEach((b) => { b.textContent = val(b, m); });
        pct.textContent = fmt(+pct.dataset.p.split(',')[m]);
        g.textContent = val(nums[0], m); gt.textContent = m ? '200' : '180';
        bars.forEach((b, i) => { b.style.setProperty('--v', H[m][i]); G.set(b, { scaleY: 1 }); });
        G.set(bar, { scaleX: m ? 186 / 200 : 164 / 180 });
        G.set(delta, { opacity: m ? 1 : 0, y: 0 });
      };
      const play = () => {
        const D = bars.length * 0.1 + 0.4;
        const o = { k: 0 }; const z = { k: 1 };
        return G.timeline()
          .to(mo[0], { yPercent: -100, opacity: 0, duration: 0.5, ease: 'power3.inOut' }, 0.3)
          .to(mo[1], { yPercent: 0, opacity: 1, duration: 0.5, ease: 'power3.inOut' }, 0.3)
          .to(bars, { scaleY: 0, duration: 0.3, ease: 'power2.in', stagger: { each: 0.012, from: 'end' } }, 0.35)
          .to(bar, { scaleX: 0, duration: 0.4, ease: 'power2.inOut' }, 0.35)
          .to(z, {
            k: 0, duration: 0.4, ease: 'power2.in',
            onUpdate: () => { nums.forEach((n) => { n.textContent = Math.round(z.k * val(n, 0)); }); g.textContent = nums[0].textContent; pct.textContent = fmt(z.k * 3.8); },
          }, 0.35)
          .add(() => { bars.forEach((b, i) => b.style.setProperty('--v', H[1][i])); gt.textContent = '200'; }, 0.74)
          .to(bars, { scaleY: 1, duration: 0.45, ease: 'back.out(2)', stagger: 0.1 }, 0.8)
          .to(o, {
            k: 1, duration: D, ease: 'power1.inOut',
            onUpdate: () => { nums.forEach((b) => { b.textContent = Math.round(o.k * val(b, 1)); }); g.textContent = nums[0].textContent; pct.textContent = fmt(o.k * 2.3); },
          }, 0.8)
          .to(bar, { scaleX: 186 / 200, duration: D, ease: 'power1.inOut' }, 0.8)
          .fromTo(delta, { opacity: 0, y: 8 }, { opacity: 1, y: 0, duration: 0.5, ease: 'power3.out' }, 0.8 + D);
      };
      return { start: () => show(0), play, end: () => show(1) };
    })();
    const S1 = (() => {
      const b = $('[data-k="new"]', sec);
      return {
        start: () => { b.classList.remove('is-calm', 'is-ok'); G.set(b, { opacity: 0, y: -16, scale: 0.86 }); },
        play: () => G.timeline()
          .to(b, { opacity: 1, y: 0, scale: 1, duration: 0.7, ease: 'back.out(1.8)' }, 0.2)
          .add(() => b.classList.add('is-calm'), 1.9)
          .add(() => b.classList.add('is-ok'), 2.6)
          .to({}, { duration: 0.6 }, 2.6),
        end: () => { b.classList.add('is-calm', 'is-ok'); G.set(b, { opacity: 1, y: 0, scale: 1 }); },
      };
    })();
    const S2 = (() => {
      const card = $('.gs-cli', sec);
      const ty = $('[data-type]', card); const caret = $('.gs-caret', card);
      const rows = $$('.gs-cli-list p', card); const maria = $('[data-k="maria"]', card);
      const parts = $$('.gs-ficha > *', card);
      return {
        start: () => { ty.textContent = ''; caret.classList.add('is-on'); maria.classList.remove('is-sel'); G.set(rows, { opacity: 0, y: 6 }); G.set(parts, { opacity: 0, y: 8 }); },
        play: () => {
          const t = G.timeline();
          'mar'.split('').forEach((c, i) => t.add(() => { ty.textContent = 'mar'.slice(0, i + 1); }, 0.3 + i * 0.2));
          return t.to(rows, { opacity: 1, y: 0, duration: 0.4, ease: 'power3.out', stagger: 0.08 }, 1)
            .add(() => { maria.classList.add('is-sel'); caret.classList.remove('is-on'); }, 1.6)
            .to(parts, { opacity: 1, y: 0, duration: 0.5, ease: 'power3.out', stagger: 0.12 }, 1.85);
        },
        end: () => { ty.textContent = 'mar'; caret.classList.remove('is-on'); maria.classList.add('is-sel'); G.set(rows, { opacity: 1, y: 0 }); G.set(parts, { opacity: 1, y: 0 }); },
      };
    })();
    const S3 = (() => {
      const li = $('.gs-team [data-k="carla"]', sec); const sw = $('.gs-sw', li); const c = $('[data-c]', sec);
      return {
        start: () => { li.classList.remove('is-act'); sw.classList.remove('is-on'); c.textContent = '2'; G.set(li, { clearProps: 'backgroundColor' }); G.set(c, { yPercent: 0, opacity: 1 }); },
        play: () => G.timeline()
          .to(li, { backgroundColor: 'rgba(182, 59, 100, .24)', duration: 0.4 }, 0.5)
          .add(() => { sw.classList.add('is-on'); li.classList.add('is-act'); }, 0.75)
          .to(c, { yPercent: -70, opacity: 0, duration: 0.2, ease: 'power2.in' }, 1.05)
          .add(() => { c.textContent = '3'; }, 1.25)
          .fromTo(c, { yPercent: 70, opacity: 0 }, { yPercent: 0, opacity: 1, duration: 0.4, ease: 'back.out(2)' }, 1.25)
          .to(li, { backgroundColor: 'rgba(255, 244, 247, .04)', duration: 0.8 }, 2.3),
        end: () => { li.classList.add('is-act'); sw.classList.add('is-on'); c.textContent = '3'; G.set(li, { clearProps: 'backgroundColor' }); G.set(c, { yPercent: 0, opacity: 1 }); },
      };
    })();
    const S4 = (() => {
      const card = $('.gs-rules', sec); const seg = $('.gs-seg', card); const opts = $$('.gs-seg i:not(.gs-seg-hl)', card);
      const says = $$('[data-say]', card); const nw = $('[data-new]', card);
      const pick = (k) => { seg.style.setProperty('--s', k); opts.forEach((o, i) => o.classList.toggle('is-sel', i === k)); };
      return {
        start: () => { pick(0); G.set(says[0], { opacity: 1 }); G.set(says[1], { opacity: 0 }); G.set(nw, { opacity: 0, scale: 0.5 }); },
        play: () => G.timeline()
          .add(() => pick(1), 0.6)
          .to(says[0], { opacity: 0, duration: 0.3 }, 0.85)
          .to(says[1], { opacity: 1, duration: 0.45 }, 1)
          .to(nw, { opacity: 1, scale: 1, duration: 0.5, ease: 'back.out(2.2)' }, 2)
          .to({}, { duration: 0.6 }, 2.4),
        end: () => { pick(1); G.set(says[0], { opacity: 0 }); G.set(says[1], { opacity: 1 }); G.set(nw, { opacity: 1, scale: 1 }); },
      };
    })();
    const SC = [S0, S1, S2, S3, S4];

    const mark = (l) => {
      names.forEach((n, k) => n.classList.toggle('is-on', k === l));
      W.forEach((w, k) => w.b.classList.toggle('is-on', k === l));
      L.forEach((o, k) => o.el.classList.toggle('is-dim', k !== l));
    };
    const startFlow = (l) => {
      if (flow) flow.kill();
      const o = { p: -0.02 };
      flow = G.to(o, { p: 1 + TAIL + 0.05, duration: 1.6, ease: 'none', repeat: -1, repeatDelay: 1.2, onUpdate: () => cometAt(W[l], o.p) });
      if (!live) flow.pause();
    };
    const next = () => { if (held || !live || !ready) return; play((cur + 1) % N); };

    // uma camada vem para a frente: a anterior some e volta para a pilha, a luz corre pelo fio, a escolhida
    // desliza para fora da pilha, reaparece de frente e faz o seu gesto
    function play(l) {
      if (tl) tl.kill();
      if (wait) { wait.kill(); wait = null; }
      if (flow) { flow.kill(); flow = null; }
      W.forEach((w) => cometAt(w, -1));
      L.forEach((o) => { G.killTweensOf(o.el); G.killTweensOf(o.inn); });
      const prev = front; cur = l; front = l;
      mark(l);
      tl = G.timeline({ paused: !live, onComplete: () => { if (!held) wait = G.delayedCall(HOLD, next); } });
      L.forEach((o, k) => {
        if (k === l) return;
        if (k === prev) {
          tl.to(o.el, { opacity: 0, duration: 0.28, ease: 'power2.in' }, 0)
            .add(() => { o.el.style.zIndex = zOf(k); setL(k, OUT(k), { opacity: 0 }); }, 0.3);
          toL(tl, k, SLOT(k), 0.75, 'power3.out', 0.32, { opacity: 1 });
        } else {
          tl.add(() => { o.el.style.zIndex = zOf(k); }, 0);
          toL(tl, k, SLOT(k), 0.6, 'power3.out', 0, { opacity: 1 });
        }
      });
      tl.add(comet(l, 0.9), 0.12);
      let at = 0.25;
      if (prev !== l) {
        toL(tl, l, OUT(l), 0.45, 'power2.in', 0.36, { opacity: 0 });
        tl.add(() => { L[l].el.style.zIndex = 20; SC[l].start(); setL(l, NEAR(), { opacity: 0 }); }, 0.82);
        toL(tl, l, FRONT(), 0.8, 'power3.out', 0.84, { opacity: 1 });
        at = 1.45;
      } else {
        tl.add(() => SC[l].start(), 0);
      }
      tl.add(SC[l].play(), at);
      tl.add(() => startFlow(l), at + 0.4);
      touch(tl.duration());
    }

    if (!anim) {
      ready = true;
      L.forEach((o, l) => { o.el.style.zIndex = zOf(l); SC[l].end(); setL(l, SLOT(l)); });
      const show = (l) => {
        if (front >= 0) { setL(front, SLOT(front), { opacity: 1 }); L[front].el.style.zIndex = zOf(front); }
        setL(l, FRONT(), { opacity: 1 }); L[l].el.style.zIndex = 20;
        front = l; cur = l; mark(l); touch(0.2);
      };
      show(0);
      names.forEach((n, k) => {
        n.addEventListener('click', () => show(k));
        n.addEventListener('keydown', (e) => { if (e.key === 'Enter' || e.key === ' ') { e.preventDefault(); show(k); } });
      });
      L.forEach((o, k) => o.el.addEventListener('click', () => { if (k !== front) show(k); }));
      return;
    }

    // os nomes: o mouse segura a camada; toque, Enter e espaço levam para ela
    names.forEach((n, k) => {
      n.addEventListener('pointerenter', (e) => { if (e.pointerType !== 'mouse' || !ready) return; held = true; if (wait) { wait.kill(); wait = null; } if (cur !== k) play(k); });
      n.addEventListener('pointerleave', (e) => { if (e.pointerType !== 'mouse' || !ready) return; held = false; if (tl && tl.progress() === 1) wait = G.delayedCall(HOLD, next); });
      n.addEventListener('click', (e) => { if (!ready || e.pointerType === 'mouse') return; play(k); });
      n.addEventListener('keydown', (e) => { if ((e.key === 'Enter' || e.key === ' ') && ready) { e.preventDefault(); play(k); } });
    });
    // as camadas da pilha: o mouse puxa um pouco para fora, o clique traz para a frente
    L.forEach((o, k) => {
      o.el.addEventListener('pointerenter', (e) => {
        if (e.pointerType !== 'mouse' || !ready || k === front || G.isTweening(o.el)) return;
        names[k].classList.add('is-peek'); G.to(o.el, { x: 28, duration: 0.45, ease: 'power3.out' }); touch(0.5);
      });
      o.el.addEventListener('pointerleave', (e) => {
        if (e.pointerType !== 'mouse') return;
        names[k].classList.remove('is-peek');
        if (ready && k !== front && !G.isTweening(o.el)) { G.to(o.el, { x: 0, duration: 0.5, ease: 'power3.out' }); touch(0.6); }
      });
      o.el.addEventListener('click', () => { if (ready && k !== front) { names[k].classList.remove('is-peek'); play(k); } });
    });

    // o mouse no palco desloca as camadas conforme a profundidade
    L.forEach((o, l) => o.el.style.setProperty('--dp', (0.5 + (N - 1 - l) * 0.35).toFixed(2)));
    if (canHover) {
      const P = { x: 0, y: 0 };
      const put = () => { world.style.setProperty('--px', P.x.toFixed(3)); world.style.setProperty('--py', P.y.toFixed(3)); touch(0.05); };
      const qx = G.quickTo(P, 'x', { duration: 1, ease: 'power3.out', onUpdate: put });
      const qy = G.quickTo(P, 'y', { duration: 1, ease: 'power3.out', onUpdate: put });
      stage.addEventListener('pointermove', (e) => {
        if (!wide.matches) return;
        const r = deck.getBoundingClientRect();
        qx(clamp((e.clientX - (r.left + r.width / 2)) / (r.width / 2), -1, 1));
        qy(clamp((e.clientY - (r.top + r.height / 2)) / (r.height / 2), -1, 1));
      });
      stage.addEventListener('pointerleave', () => { qx(0); qy(0); });
    }

    // antes de chegar: as cinco camadas juntas e de frente, como uma tela só
    const FLAT = { x: 0, y: 0, rx: 0, rz: 0, sc: 0.92 };
    L.forEach((o, l) => { o.el.style.zIndex = zOf(l); SC[l].end(); setL(l, FLAT, { opacity: 0 }); });
    G.set(floor, { opacity: 0 }); G.set(names, { opacity: 0, x: -18 }); G.set(svg, { opacity: 0 });
    whenSeen(deck, () => {
      const t = G.timeline({ onComplete: () => { ready = true; play(0); } });
      t.to(L.map((o) => o.el), { opacity: 1, scale: 1, duration: 0.8, ease: 'power2.out' }, 0);
      L.forEach((o, l) => toL(t, l, { ...SLOT(l), y: 0 }, 1.1, 'power3.inOut', 0.75));
      L.forEach((o, l) => toL(t, l, SLOT(l), 0.95, 'back.out(1.6)', 1.8 + l * 0.08));
      t.to(floor, { opacity: 1, duration: 1.2 }, 1.3)
        .to(names, { opacity: 1, x: 0, duration: 0.7, ease: 'power3.out', stagger: 0.08 }, 2)
        .to(svg, { opacity: 1, duration: 0.6 }, 2.4);
      L.forEach((o, l) => t.add(comet(l, 1), 2.5 + l * 0.12));
      touch(t.duration());
    }, '0px 0px -18% 0px');

    // só anda com a seção na tela
    new IntersectionObserver(([e]) => {
      live = e.isIntersecting;
      if (live) touch(1);
      if (!ready) return;
      if (live) {
        if (tl) tl.resume();
        if (flow) flow.resume();
        if (wait) wait.resume(); else if (tl && tl.progress() === 1 && !held) next();
      } else {
        if (tl) tl.pause();
        if (flow) flow.pause();
        if (wait) wait.pause();
      }
    }, { rootMargin: '40px 0px' }).observe(sec);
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
  [initScroll, initQr, initHero, initFilm, initTitles, initReveals, initHub, initGestao, initWorlds, initMarquees, initDuo, initFine, initPlans, initFinal, initFaq, initFoot, initSheets, initSky].forEach(safe);
  if (ST) {
    if (document.fonts && document.fonts.ready) document.fonts.ready.then(() => ST.refresh());
    addEventListener('load', () => ST.refresh());
  }
})();
