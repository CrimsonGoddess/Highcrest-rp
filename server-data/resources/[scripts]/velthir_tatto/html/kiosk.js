/* Velthir Ink - kiosk (customer catalog)
 * Flow: 1) pick a zone on the body map, 2) browse the narrow side list (keyboard; the focused tattoo previews instantly on the body),
 * 3) add to cart, 4) place an order if an artist is in the studio (waiting strip), otherwise buy right away.
 * A pending order can be updated until the artist accepts it.
 */
(function () {
  'use strict';

  const U = window.VTUI;
  const { post, toast, esc, money, clamp, collName, debounce } = U;
  const $ = (s) => document.querySelector(s);
  const $$ = (s) => Array.from(document.querySelectorAll(s));
  const ZONES = ['head', 'torso', 'rightarm', 'leftarm', 'rightleg', 'leftleg'];
  const DEFAULT_P = 60;

  const k = {
    open: false,
    cfg: null,
    data: null,
    catalog: [],
    byId: {},
    locked: new Set(),
    owned: { catalog: [], ink: {} },
    ownedIds: new Set(),
    view: 'map',            // map | list | owned
    zone: 'torso',
    fade: false,
    items: [],
    focus: 0,
    detailP: DEFAULT_P,
    detailH: false,
    cart: new Map(),        // id -> { id, p, h }
    rmCat: new Set(),
    rmInk: new Set(),
    rmLay: new Set(),       // ids of custom tattoo layers to delete individually
    layerCache: {},         // zone -> [{ id, name, data }] (from the server, for deletion / base layer)
    rmSync: {},             // zone -> key of the composite of remaining layers already uploaded to the server
    designs: null,          // artist designs (loaded in the kiosk)
    designZone: 'all',
    designSel: null,        // focused design id (previewed on the character)
    designPrev: null,       // zone whose preview is shown (cleared if there is no entry on the receipt)
    designRows: {},         // id -> { data (design PNG), name, zone, face }
    own: new Map(),         // zone -> { zone, src, params, data, thumb, rev, up, remote } (custom image)
    ownBack: 'map',
    pickOwn: false,         // custom image: zone is being picked on the first screen
    order: null,
    orderKey: '',           // cart signature of the order (has it changed?)
    quote: null,
    direct: false,          // self service (no artist in the studio)
    thumbs: new Set(),
    cartOpen: false,
    busy: false,
  };

  const maxLayers = () => (k.cfg && k.cfg.maxOpacity) || 5;
  const layersOf = (p) => clamp(Math.ceil(p / (100 / maxLayers()) - 1e-9), 1, maxLayers());
  const percentOf = (layers) => Math.round((clamp(layers || 1, 1, maxLayers()) * 100) / maxLayers());
  const pad4 = (n) => String(n).padStart(4, '0');
  const zoneName = (z) => (k.cfg && k.cfg.zones[z]) || z;

  /* ---------------- price estimate (final price comes from the server) ---------------- */
  function mult() { return k.direct ? (k.data.selfMult || 1) : 1; }
  function withMargin(p) {
    const m = (k.data && k.data.margin) || 0;
    return Math.round(Math.round(p * (1 + m / 100)) * mult());
  }
  function estPrice(it, p, h) {
    const pr = k.cfg.prices;
    let base = it.g === 'fade' ? pr.Fade : (pr.Catalog[it.z] || 0);
    base = base * (1 + (layersOf(p) - 1) * pr.OpacityStep);
    if (h) base *= pr.HennaMultiplier;
    return withMargin(Math.round(base));
  }
  function estTotal() {
    let t = 0;
    for (const a of k.cart.values()) { const it = k.byId[a.id]; if (it) t += estPrice(it, a.p, a.h); }
    t += k.rmCat.size * withMargin(k.cfg.prices.RemoveCatalog) + (k.rmInk.size + k.rmLay.size) * withMargin(k.cfg.prices.RemoveCustom);
    for (const z of k.own.keys()) t += ownPrice(z);
    return t;
  }
  const ownPrice = (z) => withMargin((k.cfg.prices.Custom && k.cfg.prices.Custom[z]) || 0) * Math.max(1, Math.min(3, (k.own.get(z) && k.own.get(z).n) || 1));
  const cartCount = () => k.cart.size + k.rmCat.size + k.rmInk.size + k.rmLay.size + k.own.size;

  // custom image: the server uses its own upload; only zone + revision are sent here (not in self service)
  function inkPayload() {
    const out = {};
    if (k.direct) return out;
    for (const e of k.own.values()) out[e.zone] = { h: false, r: e.rev || 0, n: e.n || 1 };
    return out;
  }

  function payload() {
    return {
      add: Array.from(k.cart.values()).map((a) => ({ id: a.id, p: a.p, h: !!a.h })),
      ink: inkPayload(),
      remove: { catalog: Array.from(k.rmCat), ink: Array.from(k.rmInk), layers: Array.from(k.rmLay) },
      adjust: 0,
    };
  }
  const sig = () => JSON.stringify(payload());

  const safeThumb = (u) => (typeof u === 'string' && /^data:image\/(png|webp|jpeg);base64,[A-Za-z0-9+/=]+$/.test(u) ? u : '');
  const thumb = (id) => (k.thumbs.has(id) ? `<img src="thumbs/${id}.webp" alt="" decoding="async">` : '');
  async function loadThumbs() {
    try {
      const r = await fetch('thumbs.json?' + Date.now());
      const list = await r.json();
      if (Array.isArray(list)) k.thumbs = new Set(list.map(Number));
    } catch (e) { /* no image */ }
    if (k.open) { renderList(); renderDetail(); }
  }

  /* =========================================================
   * OPEN / CLOSE
   * ========================================================= */
  function open(m) {
    if (window.VT_applyTheme) window.VT_applyTheme(m.cfg);
    k.open = true;
    k.cfg = m.cfg;
    k.data = m.data;
    k.catalog = m.catalog || [];
    k.byId = {};
    for (const it of k.catalog) k.byId[it.id] = it;
    k.locked = new Set((m.data.locked || []).map(Number));
    setOwned(m.data.owned);
    k.cart = new Map();
    k.rmCat = new Set();
    k.rmInk = new Set();
    k.rmLay = new Set();
    k.layerCache = {};
    k.rmSync = {};
    k.own = new Map();
    k.quote = null;
    k.cartOpen = false;
    $('#k-cart').classList.add('hidden');
    k.direct = !!m.data.selfService && !m.data.order;
    setOrder(m.data.order || null, true);
    $('#kiosk').classList.remove('hidden');
    $('#kiosk').classList.toggle('left', k.cfg.side === 'left');
    $('#stage').classList.remove('hidden');
    $('#k-sub').textContent = (m.data.studioLabel || '').replace('Velthir Ink - ', 'Velthir Ink · ');
    renderStudioBuy();
    $('#cd-strip').checked = false;
    renderCollections();
    showView('map');
    renderCart();
    renderStatus();
    loadThumbs();
    UI.enhance($('#kiosk'));
  }

  function close() {
    k.designPrev = null;
    k.designSel = null;
    k.open = false;
    if (window.VTOwn && VTOwn.forceClose) VTOwn.forceClose();
    $('#kiosk').classList.add('hidden');
    $('#stage').classList.add('hidden');
  }

  function setOwned(owned) {
    k.owned = owned || { catalog: [], ink: {} };
    k.owned.catalog = k.owned.catalog || [];
    k.owned.ink = k.owned.ink || {};
    k.ownedIds = new Set(k.owned.catalog.map((e) => e.id));
  }

  // When an order arrives, sync the cart with it (a pending order is editable)
  function setOrder(o, loadCart) {
    k.order = o || null;
    if (k.order) k.direct = false;
    if (k.order && loadCart) {
      k.cart = new Map();
      k.rmCat = new Set();
      k.rmInk = new Set();
      k.rmLay = new Set();
      const oldOwn = k.own;
      k.own = new Map();
      for (const l of k.order.lines) {
        if (l.k === 'add') k.cart.set(l.id, { id: l.id, p: l.p || percentOf(l.o), h: !!l.h });
        else if (l.k === 'rmc') k.rmCat.add(l.id);
        else if (l.k === 'rmi') k.rmInk.add(l.z);
        else if (l.k === 'rml') k.rmLay.add(l.lid);
        else if (l.k === 'ink') {
          const prev = oldOwn.get(l.z);
          k.own.set(l.z, prev && !prev.remote ? prev : { zone: l.z, remote: true, n: l.n || 1, rev: prev ? prev.rev || 0 : 0, up: true, names: l.name || '' });
        }
      }
      k.orderKey = sig();
    }
  }

  const editable = () => !k.order || (k.order.status === 'pending' && k.data.editable);

  /* =========================================================
   * VIEWS
   * ========================================================= */
  function showView(v) {
    if (v !== 'design' && k.designPrev) clearDesignPreview();
    k.view = v;
    k.pickOwn = false;
    $('#k-own-view').classList.add('hidden');
    $('#k-design-view').classList.toggle('hidden', v !== 'design');
    $('#k-map').classList.toggle('hidden', v !== 'map');
    $('#k-list-view').classList.toggle('hidden', v !== 'list');
    $('#k-owned-view').classList.toggle('hidden', v !== 'owned');
    $('#k-back').classList.toggle('hidden', v === 'map');
    if (v === 'map') {
      $('#k-title').textContent = 'Nereye yaptıralım?';
      $('#k-count').textContent = '';
      renderMap();
      post('cam', { op: 'focus', zone: 'full' });
    } else if (v === 'list') {
      $('#k-title').textContent = k.fade ? 'Saç / fade' : zoneName(k.zone);
      renderCollections();
      filter();
      renderList();
      renderDetail();
      post('cam', { op: 'focus', zone: k.zone });
      setTimeout(() => { if (document.activeElement && document.activeElement.id !== 'k-search') $('#k-list').focus(); }, 0);
    } else if (v === 'design') {
      $('#k-title').textContent = 'Dövmeci tasarımları';
      $('#k-count').textContent = '';
      renderDesigns();
      post('cam', { op: 'focus', zone: k.designZone !== 'all' ? k.designZone : 'full' });
    } else {
      $('#k-title').textContent = 'Üstümdekiler';
      $('#k-count').textContent = '';
      renderOwned();
      post('cam', { op: 'focus', zone: 'full' });
    }
    renderKeys();
    sendPreview();
  }

  /* ---------------- body map ---------------- */
  function zoneStats(z) {
    let total = 0, picked = k.own.has(z) ? 1 : 0, owned = 0;
    for (const it of k.catalog) {
      if (it.z !== z || it.g === 'fade' || !inGender(it) || k.locked.has(it.id)) continue;
      total++;
      if (k.cart.has(it.id)) picked++;
      if (k.ownedIds.has(it.id)) owned++;
    }
    return { total, picked, owned };
  }
  const inGender = (it) => (k.data && k.data.gender === 'f' ? it.f : it.m);

  function renderMap() {
    // labels sit beside the body: x / y = percent of the body box, s = side the label opens to (l: left, r: right, c: center)
    const POS = { head: [62, 9, 'r'], torso: [50, 35, 'c'], rightarm: [30, 44, 'l'], leftarm: [70, 44, 'r'], rightleg: [41, 75, 'l'], leftleg: [59, 75, 'r'] };
    const rows = ZONES.map((z, i) => {
      const s = zoneStats(z);
      const [x, y, side] = POS[z];
      const sub = k.pickOwn ? 'görsel için seç' : `${s.total} desen${s.owned ? ` · ${s.owned} üstünde` : ''}`;
      return `<button class="zl ${z === k.zone ? 'cur' : ''}" data-z="${z}" data-s="${side}" style="left:${x}%;top:${y}%">
        <span class="zl-n"><span class="zl-k">${i + 1}</span>${esc(zoneName(z))}</span>
        <span class="zl-m">${sub}</span>${s.picked ? `<span class="zl-pick">${s.picked}</span>` : ''}
      </button>`;
    }).join('');
    $('#k-zones').innerHTML = rows;
    $('#k-map').classList.toggle('pick', k.pickOwn);
    $$('#k-zones .zl').forEach((b) => {
      b.addEventListener('click', () => pickZone(b.dataset.z));
      b.addEventListener('mouseenter', () => hoverZone(b.dataset.z, true));
      b.addEventListener('mouseleave', () => hoverZone(b.dataset.z, false));
    });
    $$('#body-svg .zone').forEach((g) => {
      const z = g.dataset.z;
      const s = zoneStats(z);
      g.classList.toggle('picked', s.picked > 0);
      g.classList.toggle('cur', z === k.zone);
    });
    updateOwnBtn();
    const fades = k.catalog.filter((it) => it.g === 'fade' && inGender(it)).length;
    $('#k-fade-btn').classList.toggle('hidden', !fades);
    const ownedN = k.owned.catalog.length + Object.keys(k.owned.ink).length;
    $('#k-owned-btn').textContent = ownedN ? `Üstümdekiler (${ownedN})` : 'Üstümdekiler';
  }

  function hoverZone(z, on) {
    const g = $(`#body-svg .zone[data-z="${z}"]`);
    if (g) g.classList.toggle('hover', on);
    const b = $(`#k-zones .zl[data-z="${z}"]`);
    if (b) b.classList.toggle('hover', on);
  }

  function pickZone(z, fade) {
    if (k.pickOwn) {
      if (fade) return;
      k.pickOwn = false;
      k.zone = z;
      return openOwn(z);
    }
    k.zone = z;
    k.fade = !!fade;
    k.focus = 0;
    $('#k-search').value = '';
    $('#k-coll').value = 'all';
    showView('list');
  }

  $$('#body-svg .zone').forEach((g) => {
    g.addEventListener('click', () => pickZone(g.dataset.z));
    g.addEventListener('mouseenter', () => hoverZone(g.dataset.z, true));
    g.addEventListener('mouseleave', () => hoverZone(g.dataset.z, false));
  });
  $('#k-fade-btn').addEventListener('click', () => pickZone('head', true));
  $('#k-owned-btn').addEventListener('click', () => showView('owned'));
  $('#k-back').addEventListener('click', () => { if (k.view === 'own') VTOwn.cancel(); else showView('map'); });
  $('#k-close').addEventListener('click', () => post('kioskClose'));

  /* ---------------- list ---------------- */
  function baseFilter(it) {
    return it.z === k.zone && inGender(it) && (k.fade ? it.g === 'fade' : it.g !== 'fade') && !k.locked.has(it.id);
  }

  function renderCollections() {
    const sel = $('#k-coll');
    const keep = sel.value || 'all';
    const seen = new Map();
    for (const it of k.catalog) if (baseFilter(it)) seen.set(it.c, collName(it.c));
    const opts = Array.from(seen.entries()).sort((a, b) => a[1].localeCompare(b[1], 'tr'));
    sel.innerHTML = '<option value="all">Tüm koleksiyonlar</option>' + opts.map(([v, t]) => `<option value="${esc(v)}">${esc(t)}</option>`).join('');
    sel.value = seen.has(keep) ? keep : 'all';
    if (sel._sync) sel._sync();
  }

  function filter() {
    const q = $('#k-search').value.trim().toLocaleLowerCase('tr');
    const coll = $('#k-coll').value || 'all';
    k.items = k.catalog.filter((it) => baseFilter(it) && (coll === 'all' || it.c === coll) &&
      (!q || it.name.toLocaleLowerCase('tr').includes(q) || collName(it.c).toLocaleLowerCase('tr').includes(q) || pad4(it.id).includes(q)));
    k.items.sort((a, b) => collName(a.c).localeCompare(collName(b.c), 'tr') || a.id - b.id);
    k.focus = clamp(k.focus, 0, Math.max(0, k.items.length - 1));
  }

  // List geometry: single-column rows by default; flash-wall grid in the parlor theme
  const ROW_H = 52;
  function geom() {
    const th = document.documentElement.dataset.theme;
    if (th === 'parlor') return { cols: 3, rh: 134 };
    if (th === 'studio') return { cols: 3, rh: 128 };
    return { cols: 1, rh: ROW_H };
  }
  function renderList() {
    if (k.view !== 'list') return;
    const el = $('#k-list');
    const g = geom();
    el.classList.toggle('grid', g.cols > 1);
    $('#k-count').textContent = k.items.length ? `${k.focus + 1} / ${k.items.length}` : '0';
    if (!k.items.length) { k.listHtml = null; el.innerHTML = '<div class="empty">Bu filtrede dövme yok.</div>'; return; }
    // virtual list: only visible rows are drawn
    const top = el.scrollTop;
    const h = el.clientHeight || 400;
    const rows = Math.ceil(k.items.length / g.cols);
    const from = Math.max(0, Math.floor(top / g.rh) - 3) * g.cols;
    const to = Math.min(k.items.length, (Math.ceil((top + h) / g.rh) + 3) * g.cols);
    let html = `<div class="vl" style="height:${rows * g.rh}px">`;
    for (let i = from; i < to; i++) {
      const it = k.items[i];
      const inCart = k.cart.get(it.id);
      const own = k.ownedIds.has(it.id);
      const img = thumb(it.id);
      const cls = `kr ${i === k.focus ? 'focus' : ''} ${inCart ? 'on' : ''} ${own ? 'own' : ''}`;
      if (g.cols > 1) {
        const col = i % g.cols;
        const tilt = (((it.id * 37) % 7) - 3) * 0.45;
        html += `<div class="${cls}" data-i="${i}" style="top:${Math.floor(i / g.cols) * g.rh}px;left:${(col * 100) / g.cols}%;width:${100 / g.cols}%;--r:${tilt}deg">
          <span class="fl-sheet">
            <span class="kr-pic ${img ? '' : 'none'}">${img || '<b>' + pad4(it.id) + '</b>'}</span>
            <span class="fl-no">No. ${pad4(it.id)}</span>
            <span class="fl-p">${inCart ? '<i class="stamp">seçildi</i>' : `<span class="hand">${money(estPrice(it, DEFAULT_P, false))}</span>`}</span>
            ${own ? '<span class="fl-own">üstünde</span>' : ''}
          </span>
        </div>`;
      } else {
        html += `<div class="${cls}" data-i="${i}" style="top:${i * g.rh}px">
          <span class="kr-pic ${img ? '' : 'none'}">${img || 'No.' + it.id}</span>
          <span class="kr-txt"><span class="kr-n">${esc(it.name)}</span><span class="kr-c">${esc(collName(it.c))}${own ? ' · <i class="own">üstünde</i>' : ''}</span></span>
          <span class="kr-p">${inCart ? '<i class="stamp">seçildi</i>' : `<span class="hand">${money(estPrice(it, DEFAULT_P, false))}</span>`}</span>
        </div>`;
      }
    }
    html += '</div>';
    // skip the DOM if visible rows and their states are unchanged: rebuilding images every scroll frame dropped in-game FPS
    if (k.listHtml === html) return;
    k.listHtml = html;
    el.innerHTML = html;
    el.scrollTop = top;
  }
  // click events live on the list container (rows are rebuilt on every render)
  $('#k-list').addEventListener('click', (e) => {
    const r = e.target.closest('.kr');
    if (r) setFocus(+r.dataset.i);
  });
  $('#k-list').addEventListener('dblclick', (e) => {
    const r = e.target.closest('.kr');
    if (r) { setFocus(+r.dataset.i); toggleFocused(); }
  });
  $('#k-list').addEventListener('scroll', () => requestAnimationFrame(renderList));

  function setFocus(i, scroll) {
    if (!k.items.length) return;
    k.focus = clamp(i, 0, k.items.length - 1);
    const it = k.items[k.focus];
    const c = k.cart.get(it.id);
    const ownE = k.owned.catalog.find((e) => e.id === it.id);
    k.detailP = c ? c.p : (ownE ? (ownE.p || percentOf(ownE.o)) : DEFAULT_P);
    k.detailH = c ? !!c.h : false;
    if (scroll) {
      const el = $('#k-list');
      const g = geom();
      const y = Math.floor(k.focus / g.cols) * g.rh;
      if (y < el.scrollTop) el.scrollTop = y;
      else if (y + g.rh > el.scrollTop + el.clientHeight) el.scrollTop = y + g.rh - el.clientHeight;
    }
    renderList();
    renderDetail();
    sendPreview();
  }

  /* ---------------- selected tattoo ---------------- */
  function renderDetail() {
    const el = $('#k-detail');
    if (k.view !== 'list' || !k.items.length) { el.innerHTML = ''; return; }
    const it = k.items[k.focus];
    const inCart = k.cart.has(it.id);
    const own = k.owned.catalog.find((e) => e.id === it.id);
    const can = editable();
    const img = thumb(it.id);
    const rmOn = k.rmCat.has(it.id);
    el.innerHTML = `
      <div class="kd-top">
        <span class="kd-pic ${img ? '' : 'none'}">${img || 'No. ' + pad4(it.id)}</span>
        <div class="kd-info">
          <div class="kd-n">${esc(it.name)}</div>
          <div class="kd-c">${esc(collName(it.c))} · ${esc(zoneName(it.z))}${own ? ` · <span class="own">üstünde %${own.p || percentOf(own.o)}</span>` : ''}</div>
          <div class="kd-p hand" id="kd-price">${money(estPrice(it, k.detailP, k.detailH))}</div>
        </div>
      </div>
      <div class="kd-op">
        <span>Mürekkep</span>
        <input type="range" id="kd-op" min="5" max="100" step="5" value="${k.detailP}">
        <output id="kd-op-out">%${k.detailP} · ${layersOf(k.detailP)} kat</output>
      </div>
      ${k.cfg.henna ? `<label class="chk sm"><input type="checkbox" id="kd-h" ${k.detailH ? 'checked' : ''}><span>Henna — ${k.cfg.hennaDays} gün sonra kendiliğinden silinir</span></label>` : ''}
      <div class="kd-act">
        ${own && !inCart && (!k.direct || k.data.selfRemoval) ? `<button class="btn quiet sm ${rmOn ? 'danger' : ''}" id="kd-rm">${rmOn ? 'Silme işaretli' : 'Lazerle sil'}</button>` : ''}
        <button class="btn ${inCart ? '' : 'primary'}" id="kd-add" ${can ? '' : 'disabled'}>${inCart ? 'Sepetten çıkar' : (own ? 'Yeniden yaptır' : 'Sepete ekle')}</button>
      </div>`;
    const op = $('#kd-op');
    op.addEventListener('input', () => {
      k.detailP = +op.value;
      $('#kd-op-out').textContent = `%${k.detailP} · ${layersOf(k.detailP)} kat`;
      $('#kd-price').textContent = money(estPrice(it, k.detailP, k.detailH));
      const c = k.cart.get(it.id);
      if (c && can) { c.p = k.detailP; cartChanged(false); }
      sendPreview();
    });
    const h = $('#kd-h');
    if (h) h.addEventListener('change', () => {
      k.detailH = h.checked;
      $('#kd-price').textContent = money(estPrice(it, k.detailP, k.detailH));
      const c = k.cart.get(it.id);
      if (c && can) { c.h = k.detailH; cartChanged(false); }
    });
    $('#kd-add').addEventListener('click', toggleFocused);
    const rm = $('#kd-rm');
    if (rm) rm.addEventListener('click', () => { if (!can) return; toggleRm(it.id); renderDetail(); });
    UI.enhance(el);
  }

  function toggleFocused() {
    if (!k.items.length) return;
    if (!editable()) return toast('Sanatçı siparişini aldı, artık değiştirilemez.', 'error');
    const it = k.items[k.focus];
    if (k.cart.has(it.id)) k.cart.delete(it.id);
    else {
      if (cartCount() >= (k.cfg.maxLines || 12)) return toast(`Bir siparişe en fazla ${k.cfg.maxLines} kalem eklenebilir.`, 'error');
      k.cart.set(it.id, { id: it.id, p: k.detailP, h: k.detailH });
      k.rmCat.delete(it.id);
    }
    cartChanged(true);
    renderList();
    renderDetail();
  }

  function toggleRm(id) {
    if (k.rmCat.has(id)) k.rmCat.delete(id); else k.rmCat.add(id);
    cartChanged(true);
  }

  /* ---------------- custom image ---------------- */
  // Existing custom tattoo in the zone (server PNG) or the pending order's image: placed under the new image
  // Saved separate tattoos in the zone (with PNGs); cached while the kiosk stays open
  async function getLayers(zone) {
    if (k.layerCache[zone]) return k.layerCache[zone];
    const r = await post('kioskOwnLayers', { zone, pending: false });
    k.layerCache[zone] = r.ok && Array.isArray(r.data) ? r.data : [];
    return k.layerCache[zone];
  }

  function loadImg(src) {
    return new Promise((res, rej) => {
      const im = new Image();
      im.onload = () => res(im);
      im.onerror = () => rej(new Error('decode'));
      im.src = src;
    });
  }

  // stacks the layer PNGs into one image (512x512)
  async function composeLayers(list) {
    if (list.length === 1) return list[0].data;
    const c = document.createElement('canvas');
    c.width = c.height = 512;
    const g = c.getContext('2d');
    for (const l of list) {
      try { g.drawImage(await loadImg(l.data), 0, 0, 512, 512); } catch (e) { /* corrupt layer skipped */ }
    }
    return c.toDataURL('image/png');
  }

  async function fetchBase(zone, pending) {
    if (pending) {
      const r = await post('kioskOwnInk', { zone, pending: true });
      return r.ok && r.data ? r.data : null;
    }
    if (k.rmInk.has(zone)) return null;                    // no base layer if the whole zone is being deleted
    const list = (await getLayers(zone)).filter((l) => !k.rmLay.has(l.id));   // layers marked for individual deletion are not used as base
    return list.length ? composeLayers(list) : null;
  }

  function zoneOfLayer(id) {
    for (const z of Object.keys(k.owned.ink)) {
      if ((k.owned.ink[z].layers || []).some((l) => l.id === id)) return z;
    }
    return null;
  }

  // When deleting individually, the new composite of the remaining layers is uploaded (the server cannot merge)
  async function syncRemovals() {
    const zones = new Set();
    for (const id of k.rmLay) { const z = zoneOfLayer(id); if (z) zones.add(z); }
    for (const z of Object.keys(k.rmSync)) if (!zones.has(z)) delete k.rmSync[z];
    for (const z of zones) {
      if (k.rmInk.has(z) || k.own.has(z)) { delete k.rmSync[z]; continue; }
      const left = (await getLayers(z)).filter((l) => !k.rmLay.has(l.id));
      if (!left.length) { delete k.rmSync[z]; continue; }
      const key = left.map((l) => l.id).join(',');
      if (k.rmSync[z] === key) continue;
      try {
        await VTOwn.upload(z, await composeLayers(left), [], []);
        k.rmSync[z] = key;
      } catch (err) { if (!err.closed) toast(err.message || 'Silme için görsel hazırlanamadı.', 'error'); }
    }
  }

  // Base layer + previous images for the new image in a zone (custom image and artist design share this path)
  // mode: 'more' = add one more ON TOP of the image already in the cart
  async function ownContext(zone, mode) {
    const entry = k.own.get(zone) || null;
    let base = null, nBefore = 0, urlsBefore = [], edit = null, pending = false, layersBefore = [], name = '';
    if (!entry) base = await fetchBase(zone, false);
    else if (entry.remote) {
      base = await fetchBase(zone, true); nBefore = entry.n || 1; pending = true;
      const lr = await post('kioskOwnLayers', { zone, pending: true });
      layersBefore = lr.ok && Array.isArray(lr.data) ? lr.data.map((l) => ({ name: l.name, data: l.data, f: l.f })) : [];
    }
    else if (mode === 'more') { base = entry.data; nBefore = entry.n || 1; urlsBefore = entry.urls || []; layersBefore = entry.layers || []; }
    else {
      base = entry.base || null; nBefore = Math.max(0, (entry.n || 1) - 1); urlsBefore = (entry.urls || []).slice(0, nBefore);
      layersBefore = (entry.layers || []).slice(0, nBefore);
      const last = (entry.layers || [])[nBefore];
      name = last ? last.name : '';
      edit = entry;
    }
    return { entry, base, nBefore, urlsBefore, edit, pending, layersBefore, name };
  }

  async function openOwn(zone, mode) {
    if (!k.cfg.customInk) return;
    if (k.direct) return toast('Kendi görselin için stüdyoda sanatçı olmalı.', 'error');
    if (!editable()) return toast('Sanatçı siparişini aldı, artık değiştirilemez.', 'error');
    if (!k.own.has(zone) && cartCount() >= (k.cfg.maxLines || 12)) return toast(`Bir siparişe en fazla ${k.cfg.maxLines} kalem eklenebilir.`, 'error');
    const { entry, base, nBefore, urlsBefore, edit, pending, layersBefore, name } = await ownContext(zone, mode);
    k.ownBack = k.view === 'own' ? k.ownBack : k.view;
    k.view = 'own';
    ['#k-map', '#k-list-view', '#k-owned-view', '#k-design-view'].forEach((id) => $(id).classList.add('hidden'));
    $('#k-title').textContent = 'Kendi görselin';
    $('#k-count').textContent = '';
    $('#k-back').classList.remove('hidden');
    post('cam', { op: 'focus', zone });
    renderKeys();
    VTOwn.open({
      zone,
      zoneName: zoneName(zone),
      layout: (k.cfg.customInk.zones || {})[zone],
      maxBytes: k.cfg.customInk.maxBytes,
      entry: edit,
      base,
      nBefore,
      urlsBefore,
      layersBefore,
      name,
      pending,
      removable: !!entry,
      price: money(withMargin((k.cfg.prices.Custom && k.cfg.prices.Custom[zone]) || 0) * (nBefore + 1)),
      onApply: (res) => {
        const prev = k.own.get(zone);
        const urls = urlsBefore.concat(res.url ? [res.url] : []);
        k.own.set(zone, { zone, src: res.src, face: res.face, url: res.url, params: res.params, base: res.base, data: res.data, thumb: res.thumb, n: nBefore + 1, urls, layers: res.layers, rev: (prev ? prev.rev || 0 : 0) + 1, up: true });
        leaveOwn();
        cartChanged(true);
        if (res.more) { setTimeout(() => openOwn(zone, 'more'), 60); return; }
        toast('Görselin fişe eklendi.', 'success');
      },
      onRemove: () => {
        k.own.delete(zone);
        VTOwn.drop(zone);
        leaveOwn();
        cartChanged(true);
      },
      onCancel: () => leaveOwn(),
    });
  }

  /* ---------------- artist designs ---------------- */
  async function loadDesigns(force) {
    if (k.designs && !force) return;
    const r = await post('kioskDesigns');
    k.designs = r.ok && Array.isArray(r.data) ? r.data : [];
  }

  function renderDesigns() {
    const chips = [['all', 'Hepsi']].concat(ZONES.map((z) => [z, zoneName(z)]));
    $('#k-design-chips').innerHTML = chips.map(([z, n]) => `<button type="button" data-z="${z}" class="${k.designZone === z ? 'active' : ''}">${esc(n)}</button>`).join('');
    $$('#k-design-chips button').forEach((b) => b.addEventListener('click', () => { k.designZone = b.dataset.z; renderDesigns(); post('cam', { op: 'focus', zone: k.designZone !== 'all' ? k.designZone : 'full' }); }));
    const el = $('#k-designs');
    if (k.designs === null) {
      el.innerHTML = '<div class="empty">Yükleniyor…</div>';
      loadDesigns().then(() => { if (k.view === 'design') renderDesigns(); });
      return;
    }
    const list = k.designs.filter((d) => k.designZone === 'all' || d.zone === k.designZone);
    el.innerHTML = list.length ? list.map((d) => {
      const th = safeThumb(d.thumb);
      const onCart = designOnCart(d);
      return `<div class="dg ${onCart ? 'on' : ''}" data-id="${esc(d.id)}">
        <span class="dg-pic" style="${th ? `background-image:url('${th}')` : ''}"></span>
        <span class="dg-txt"><span class="dg-n">${esc(d.name)}</span><span class="dg-c">${esc(zoneName(d.zone))}${d.artist ? ' · ' + esc(d.artist) : ''}</span></span>
        <span class="dg-p hand">${onCart ? 'fişte' : money(withMargin((k.cfg.prices.Custom && k.cfg.prices.Custom[d.zone]) || 0))}</span>
      </div>`;
    }).join('') : '<div class="empty">Bu bölgede henüz dövmeci tasarımı yok.</div>';
    $$('#k-designs .dg').forEach((r) => {
      r.classList.toggle('focus', r.dataset.id === k.designSel);
      r.addEventListener('click', () => {
        const d = (k.designs || []).find((x) => x.id === r.dataset.id);
        if (d) selectDesign(d);
      });
      r.addEventListener('dblclick', () => {
        const d = (k.designs || []).find((x) => x.id === r.dataset.id);
        if (d) addDesign(d);
      });
    });
    renderDesignDetail();
  }

  function designOnCart(d) {
    const e = k.own.get(d.zone);
    return !!(e && e.design && (e.layers || []).some((l) => l.name === d.name));
  }

  function renderDesignDetail() {
    const el = $('#k-design-detail');
    const d = (k.designs || []).find((x) => x.id === k.designSel);
    if (!d) { el.innerHTML = ''; return; }
    const th = safeThumb(d.thumb);
    const on = designOnCart(d);
    el.innerHTML = `<div class="kd-top">
        <span class="kd-pic ${th ? '' : 'none'}" ${th ? `style="background-image:url('${th}')"` : ''}>${th ? '' : esc(d.name)}</span>
        <div class="kd-info">
          <div class="kd-n">${esc(d.name)}</div>
          <div class="kd-c">${esc(zoneName(d.zone))}${d.artist ? ' · ' + esc(d.artist) : ''}</div>
          <div class="kd-p hand">${money(withMargin((k.cfg.prices.Custom && k.cfg.prices.Custom[d.zone]) || 0))}</div>
        </div>
      </div>
      <div class="kd-act"><button class="btn ${on ? '' : 'primary'}" id="kd-design-add" ${on || !editable() ? 'disabled' : ''}>${on ? 'Fişte' : 'Fişe ekle'}</button></div>`;
    $('#kd-design-add').addEventListener('click', () => addDesign(d));
  }

  // design PNG (cached)
  async function designRow(d) {
    if (k.designRows[d.id]) return k.designRows[d.id];
    const r = await post('kioskDesign', { id: d.id });
    if (!r.ok || !r.data || !r.data.data) return null;
    k.designRows[d.id] = r.data;
    return r.data;
  }

  // zone base layer (existing + receipt tattoos) + design = composite shown on the character
  async function composeDesign(base, layer) {
    if (!base) return layer;
    const c = document.createElement('canvas');
    c.width = c.height = 512;
    const g = c.getContext('2d');
    g.drawImage(await loadImg(base), 0, 0, 512, 512);
    g.drawImage(await loadImg(layer), 0, 0, 512, 512);
    return c.toDataURL('image/png');
  }

  async function clearDesignPreview() {
    const zone = k.designPrev;
    k.designPrev = null;
    if (!zone) return;
    const e = k.own.get(zone);
    let data = null;
    if (e && e.data) data = e.data;
    else if (e && e.remote) data = await fetchBase(zone, true);
    post('kioskInkPreview', { zone, data });
  }

  // clicking a card previews the design on the character (like other tattoos); "add to receipt" puts it in the cart
  async function selectDesign(d) {
    k.designSel = d.id;
    if (k.designPrev && k.designPrev !== d.zone) clearDesignPreview();
    $$('#k-designs .dg').forEach((r) => r.classList.toggle('focus', r.dataset.id === d.id));
    renderDesignDetail();
    post('cam', { op: 'focus', zone: d.zone });
    if (designOnCart(d)) { const e = k.own.get(d.zone); post('kioskInkPreview', { zone: d.zone, data: e.data }); k.designPrev = d.zone; return; }
    if (k.direct || !k.cfg.customInk) return;
    const row = await designRow(d);
    if (!row || k.designSel !== d.id) return;
    const ctx = await ownContext(d.zone, 'more');
    if (k.designSel !== d.id) return;
    try {
      const comp = await composeDesign(ctx.base, row.data);
      if (k.designSel !== d.id || k.view !== 'design') return;
      post('kioskInkPreview', { zone: d.zone, data: comp.length <= k.cfg.customInk.maxBytes * 2 ? comp : null });
      k.designPrev = d.zone;
    } catch (e) { /* no preview, adding is still attempted */ }
  }

  // Artist's ready-made design: added as a separate tattoo on top of the zone's existing / receipt tattoos
  async function addDesign(d) {
    if (!k.cfg.customInk) return;
    if (k.direct) return toast('Dövmeci tasarımı için stüdyoda sanatçı olmalı.', 'error');
    if (!editable()) return toast('Sanatçı siparişini aldı, artık değiştirilemez.', 'error');
    const zone = d.zone;
    if (!k.own.has(zone) && cartCount() >= (k.cfg.maxLines || 12)) return toast(`Bir siparişe en fazla ${k.cfg.maxLines} kalem eklenebilir.`, 'error');
    const ctx = await ownContext(zone, 'more');
    if (ctx.nBefore >= 3) return toast('Bir bölgeye bir siparişte en fazla 3 görsel eklenir.', 'error');
    const row = await designRow(d);
    if (!row) return toast('Tasarım açılamadı.', 'error');
    let data = row.data;
    try { data = await composeDesign(ctx.base, row.data); } catch (e) { return toast('Tasarım eklenemedi.', 'error'); }
    if (data.length > k.cfg.customInk.maxBytes) return toast('Bölgedeki dövmeler çok detaylı; bir tane daha eklenemiyor.', 'error');
    const layers = ctx.layersBefore.concat([{ name: row.name, data: row.data, f: row.face || null }]);
    try {
      await VTOwn.upload(zone, data, ctx.urlsBefore, layers);
    } catch (err) { return err.closed ? undefined : toast(err.message || 'Tasarım yüklenemedi.', 'error'); }
    const prev = k.own.get(zone);
    k.own.set(zone, { zone, src: null, face: 0, url: '', params: null, base: ctx.base, data, thumb: d.thumb || null, n: ctx.nBefore + 1, urls: ctx.urlsBefore, layers, rev: (prev ? prev.rev || 0 : 0) + 1, up: true, design: true });
    k.designPrev = zone;
    post('kioskInkPreview', { zone, data });
    cartChanged(true);
    renderDesigns();
    toast(`"${row.name}" fişe eklendi.`, 'success');
  }

  function leaveOwn() {
    const to = k.ownBack === 'owned' ? 'owned' : (k.ownBack === 'design' ? 'design' : (k.ownBack === 'list' && !k.fade ? 'list' : 'map'));
    showView(to);
  }

  // re-uploads entries that have no image on the server (after order cancel / reconnect)
  async function syncOwnRun() {
    for (const e of k.own.values()) {
      if (e.remote || e.up || !e.data) continue;
      try { await VTOwn.upload(e.zone, e.data, e.urls, e.layers); e.up = true; } catch (err) { if (!err.closed) toast(err.message || 'Görsel yüklenemedi.', 'error'); break; }
    }
    await syncRemovals();
  }
  // single queue: a second call does not cut off the previous one (VTOwn.upload cancels on the same zone); it waits for it to finish
  let ownSyncP = Promise.resolve();
  function syncOwn() {
    const p = ownSyncP.then(syncOwnRun, syncOwnRun);
    ownSyncP = p.catch(() => {});
    return p;
  }

  // "Custom image" on the first screen: asks for a zone first, then opens the editor
  function updateOwnBtn() {
    const db = $('#k-design-btn');
    const dOn = !!(k.cfg && k.cfg.customInk && k.cfg.designsOn) && !k.direct;
    db.classList.toggle('hidden', !dOn);
    db.disabled = !editable();
    const b = $('#k-own-btn');
    const on = !!(k.cfg && k.cfg.customInk) && !k.direct;
    b.classList.toggle('hidden', !on);
    if (!on) return;
    const n = k.own.size;
    b.classList.toggle('has', n > 0);
    b.classList.toggle('pick', k.pickOwn);
    b.querySelector('span').textContent = k.pickOwn ? 'Şimdi bölgeyi seç' : (n ? `Kendi görselim (${n})` : 'Kendi görselim');
    b.querySelector('small').textContent = k.pickOwn ? 'Vazgeçmek için ESC' : 'Resim bağlantısıyla özel dövme';
    b.disabled = !editable();
  }

  function startOwnPick() {
    if (!editable()) return toast('Sanatçı siparişini aldı, artık değiştirilemez.', 'error');
    if (k.pickOwn) { showView('map'); return; }
    showView('map');
    k.pickOwn = true;
    $('#k-title').textContent = 'Kendi görselin için bölge seç';
    $('#k-count').textContent = '';
    updateOwnBtn();
  }

  $('#k-own-btn').addEventListener('click', startOwnPick);
  $('#k-design-btn').addEventListener('click', () => {
    if (!editable()) return toast('Sanatçı siparişini aldı, artık değiştirilemez.', 'error');
    k.designZone = 'all';
    k.designSel = null;
    showView('design');
  });

  /* ---------------- worn items ---------------- */
  function renderOwned() {
    const canRm = !k.direct || k.data.selfRemoval;
    $('#k-owned-note').textContent = canRm
      ? 'Silmek istediğini işaretle; lazer silme olarak sepete eklenir.'
      : 'Lazer silme sanatçı ile yapılır. Stüdyoda sanatçı olduğunda sipariş verebilirsin.';
    const rows = [];
    for (const e of k.owned.catalog) {
      const it = k.byId[e.id];
      const on = k.rmCat.has(e.id);
      rows.push(`<div class="kr static ${on ? 'rm' : ''}" data-c="${e.id}">
        <span class="kr-pic ${k.thumbs.has(e.id) ? '' : 'none'}">${thumb(e.id) || pad4(e.id)}</span>
        <span class="kr-txt"><span class="kr-n">${esc(it ? it.name : '#' + e.id)}</span><span class="kr-c">${esc(it ? zoneName(it.z) : '')} · %${e.p || percentOf(e.o)}${e.exp ? ' · henna' : ''}</span></span>
        <span class="kr-p">${on ? 'Silinecek' : money(withMargin(k.cfg.prices.RemoveCatalog))}</span>
      </div>`);
    }
    for (const z of Object.keys(k.owned.ink)) {
      const e = k.owned.ink[z];
      if (k.direct) {
        // no artist (self service): all custom tattoos in the zone are deleted together
        const on = k.rmInk.has(z);
        rows.push(`<div class="kr static ${on ? 'rm' : ''}" data-i="${z}">
          <span class="kr-pic none">✎</span>
          <span class="kr-txt"><span class="kr-n">Özel tasarımlar (hepsi)</span><span class="kr-c">${esc(zoneName(z))}${e.exp ? ' · henna' : ''}</span></span>
          <span class="kr-p">${on ? 'Silinecek' : money(withMargin(k.cfg.prices.RemoveCustom))}</span>
        </div>`);
        continue;
      }
      const list = e.layers && e.layers.length ? e.layers : [{ id: 'z:' + z, name: 'Özel dövme' }];
      for (const l of list) {
        const on = k.rmLay.has(l.id) || k.rmInk.has(z);
        rows.push(`<div class="kr static ${on ? 'rm' : ''}" data-l="${esc(l.id)}" data-z="${z}">
          <span class="kr-pic none">✎</span>
          <span class="kr-txt"><span class="kr-n">${esc(l.name)}</span><span class="kr-c">${esc(zoneName(z))} · özel tasarım${e.exp ? ' · henna' : ''}</span></span>
          <span class="kr-p">${on ? 'Silinecek' : money(withMargin(k.cfg.prices.RemoveCustom))}</span>
        </div>`);
      }
    }
    $('#k-owned').innerHTML = rows.length ? rows.join('') : '<div class="empty">Üzerinde kayıtlı dövme yok.</div>';
    $$('#k-owned .kr').forEach((r) => r.addEventListener('click', () => {
      if (!canRm) return;
      if (!editable()) return toast('Sanatçı siparişini aldı, artık değiştirilemez.', 'error');
      if (r.dataset.c) toggleRm(+r.dataset.c);
      else if (r.dataset.l) {
        const id = r.dataset.l, z = r.dataset.z;
        if (k.rmInk.has(z)) return;
        if (k.own.has(z)) return toast('Bu bölge için fişte bir görsel var; silmeden önce onu fişten çıkar.', 'error');
        if (k.rmLay.has(id)) k.rmLay.delete(id); else k.rmLay.add(id);
        cartChanged(true);
      } else { const z = r.dataset.i; if (k.rmInk.has(z)) k.rmInk.delete(z); else k.rmInk.add(z); cartChanged(true); }
      renderOwned();
    }));
  }

  /* =========================================================
   * PREVIEW (cart + focused tattoo)
   * ========================================================= */
  const sendPreview = debounce(() => {
    if (!k.open) return;
    const list = Array.from(k.cart.values()).map((a) => ({ id: a.id, o: layersOf(a.p), p: a.p }));
    if (k.view === 'list' && k.items.length) {
      const it = k.items[k.focus];
      if (!k.cart.has(it.id)) list.push({ id: it.id, o: layersOf(k.detailP), p: k.detailP });
      else list.forEach((x) => { if (x.id === it.id) { x.o = layersOf(k.detailP); x.p = k.detailP; } });
    }
    post('previewCatalog', { list, hide: Array.from(k.rmCat) });
  }, 120);

  /* =========================================================
   * CART
   * ========================================================= */
  function cartChanged(redrawMap) {
    sendPreview();
    renderCart();
    refreshQuote();
    if (redrawMap && k.view === 'map') renderMap();
  }

  const refreshQuote = debounce(async () => {
    if (!k.open) return;
    if (!cartCount()) { k.quote = null; renderFoot(); return; }
    await syncOwn();
    const r = await post('kioskQuote', { cart: payload(), direct: k.direct });
    k.quote = r.ok ? r.data : null;
    $('#k-msg').textContent = !r.ok && r.err ? r.err : '';
    const sum = $('#k-cart-lines .rc-sum b');
    if (sum) sum.textContent = money(k.quote ? k.quote.total : estTotal());
    renderFoot();
  }, 260);

  // name of the custom-image row in the cart: the tattoo names
  function ownLabel(e) {
    const names = e.layers && e.layers.length ? e.layers.map((l) => l.name).filter(Boolean).join(', ') : (e.names || '');
    const who = e.design ? 'Dövmeci tasarımı' : 'Kendi görselin';
    return names ? who + ': ' + names : who + ((e.n || 1) > 1 ? ' ×' + e.n : '');
  }

  function renderCart() {
    const el = $('#k-cart-lines');
    const can = editable();
    const rows = [];
    for (const a of k.cart.values()) {
      const it = k.byId[a.id];
      if (!it) continue;
      rows.push(`<div class="cl">
        <div class="cl-top">
          ${k.thumbs.has(it.id) ? `<span class="cl-pic">${thumb(it.id)}</span>` : ''}
          <div class="cl-name">${esc(it.name)}<small>${esc(zoneName(it.z))} · %${a.p}${a.h ? ' · henna' : ''}</small></div>
          <div class="cl-price">${money(estPrice(it, a.p, a.h))}</div>
          ${can ? `<button class="cl-x" data-x="add:${a.id}" title="Kaldır">✕</button>` : ''}
        </div>
        ${can ? `<div class="cl-op"><input type="range" min="5" max="100" step="5" value="${a.p}" data-p="${a.id}"><output>%${a.p} · ${layersOf(a.p)} kat</output></div>` : ''}
      </div>`);
    }
    for (const e of k.own.values()) {
      rows.push(`<div class="cl">
        <div class="cl-top">
          ${safeThumb(e.thumb) ? `<span class="cl-pic"><img src="${safeThumb(e.thumb)}" alt=""></span>` : ''}
          <div class="cl-name">${esc(ownLabel(e))}<small>${esc(zoneName(e.zone))}${e.remote ? ' · gönderildi' : ''}</small></div>
          <div class="cl-price">${money(ownPrice(e.zone))}</div>
          ${can ? `${e.design ? '' : `<button class="cl-edit" data-own="${e.zone}" title="Düzenle">Düzenle</button>`}<button class="cl-x" data-x="own:${e.zone}" title="Kaldır">✕</button>` : ''}
        </div>
      </div>`);
    }
    for (const id of k.rmCat) {
      const it = k.byId[id];
      rows.push(`<div class="cl rm"><div class="cl-top"><div class="cl-name">Lazer silme: ${esc(it ? it.name : '#' + id)}<small>${esc(it ? zoneName(it.z) : '')}</small></div>
        <div class="cl-price">${money(withMargin(k.cfg.prices.RemoveCatalog))}</div>${can ? `<button class="cl-x" data-x="rmc:${id}">✕</button>` : ''}</div></div>`);
    }
    for (const id of k.rmLay) {
      const z = zoneOfLayer(id);
      const l = z && (k.owned.ink[z].layers || []).find((x) => x.id === id);
      rows.push(`<div class="cl rm"><div class="cl-top"><div class="cl-name">Lazer silme: ${esc(l ? l.name : 'özel dövme')}<small>${esc(z ? zoneName(z) : '')}</small></div>
        <div class="cl-price">${money(withMargin(k.cfg.prices.RemoveCustom))}</div>${can ? `<button class="cl-x" data-x="rml:${esc(id)}">✕</button>` : ''}</div></div>`);
    }
    for (const z of k.rmInk) {
      rows.push(`<div class="cl rm"><div class="cl-top"><div class="cl-name">Lazer silme: özel tasarım<small>${esc(zoneName(z))}</small></div>
        <div class="cl-price">${money(withMargin(k.cfg.prices.RemoveCustom))}</div>${can ? `<button class="cl-x" data-x="rmi:${z}">✕</button>` : ''}</div></div>`);
    }
    const d = new Date();
    const two = (n) => String(n).padStart(2, '0');
    const meta = `<div class="rc-meta"><span>${esc(($('#k-sub').textContent || '').replace('Velthir Ink · ', ''))}</span><span>${two(d.getDate())}.${two(d.getMonth() + 1)}.${d.getFullYear()} ${two(d.getHours())}:${two(d.getMinutes())}</span></div>`;
    el.innerHTML = rows.length ? meta + rows.join('') + `<div class="rc-sum"><span>Toplam</span><b>${money(k.quote ? k.quote.total : estTotal())}</b></div>`
      : '<div class="empty">Fiş boş. Listeden bir dövmeye <kbd>Enter</kbd> ya da çift tıkla.</div>';
    $$('#k-cart-lines [data-p]').forEach((r) => r.addEventListener('input', () => {
      const a = k.cart.get(+r.dataset.p);
      if (!a) return;
      a.p = +r.value;
      r.parentElement.querySelector('output').textContent = `%${a.p} · ${layersOf(a.p)} kat`;
      sendPreview();
      renderFoot();
      refreshQuote();
    }));
    $$('#k-cart-lines [data-own]').forEach((b) => b.addEventListener('click', () => { toggleCart(false); openOwn(b.dataset.own); }));
    $$('#k-cart-lines [data-x]').forEach((b) => b.addEventListener('click', () => {
      const [kind, key] = b.dataset.x.split(':');
      if (kind === 'own') { k.own.delete(key); VTOwn.drop(key); }
      if (kind === 'add') k.cart.delete(+key);
      if (kind === 'rmc') k.rmCat.delete(+key);
      if (kind === 'rmi') k.rmInk.delete(key);
      if (kind === 'rml') k.rmLay.delete(b.dataset.x.slice(4));
      cartChanged(true);
      if (k.view === 'list') { renderList(); renderDetail(); }
      if (k.view === 'owned') renderOwned();
    }));
    UI.enhance(el);
    renderFoot();
  }

  function renderFoot() {
    updateOwnBtn();
    const n = cartCount();
    const total = k.quote ? k.quote.total : estTotal();
    $('#kc-n').textContent = n ? `Sipariş fişi (${n} kalem)` : 'Fiş boş';
    $('#kc-t').textContent = n ? money(total) : '';
    $('#kc-t').classList.add('hand');
    $('#k-cartbar').classList.toggle('has', n > 0);
    $('#k-cartbar').classList.toggle('open', k.cartOpen);
    const act = $('#k-actions');
    let html = '';
    if (k.order) {
      const dirty = sig() !== k.orderKey;
      if (k.order.status === 'pending') {
        html += `<button class="btn quiet danger" id="ka-cancel">Siparişi iptal et</button>`;
        if (k.data.editable) html += `<button class="btn primary" id="ka-update" ${dirty && n ? '' : 'disabled'}>Siparişi güncelle</button>`;
      }
    } else if (k.direct) {
      html += `<button class="btn primary" id="ka-buy" ${n ? '' : 'disabled'}>Hemen satın al</button>`;
    } else {
      html += `<button class="btn primary" id="ka-order" ${n ? '' : 'disabled'}>Sanatçı çağır</button>`;
    }
    act.innerHTML = html;
    const neon = $('#k-neon');
    if (neon) {
      const lit = !k.direct;
      neon.textContent = lit ? 'Açık' : 'Sanatçı yok';
      neon.setAttribute('data-label', lit ? 'Sanatçı müsait' : 'Sanatçı yok · kendin uygula');
      neon.classList.toggle('off', !lit);
    }
    const on = (id, fn) => { const b = $(id); if (b) b.addEventListener('click', fn); };
    on('#ka-order', placeOrder);
    on('#ka-update', updateOrder);
    on('#ka-cancel', cancelOrder);
    on('#ka-buy', buyNow);
    if (!$('#k-msg').textContent || !n) {
      $('#k-msg').textContent = k.order ? '' : k.direct
        ? `Stüdyoda sanatçı yok: kendin uygularsın (fiyat ×${k.data.selfMult}).`
        : 'Ödeme dövme bitince alınır.';
    }
  }

  function toggleCart(on) {
    k.cartOpen = on == null ? !k.cartOpen : on;
    $('#k-cart').classList.toggle('hidden', !k.cartOpen);
    renderFoot();
    renderKeys();
  }
  $('#k-cartbar').addEventListener('click', () => toggleCart());
  $('#k-cart-close').addEventListener('click', () => toggleCart(false));

  async function placeOrder() {
    if (k.busy) return;
    k.busy = true;
    await syncOwn();
    const r = await post('kioskPlace', { cart: payload() });
    k.busy = false;
    if (r.ok) {
      setOrder(r.order, true);
      toast('Siparişin stüdyodaki sanatçılara iletildi.', 'success');
      toggleCart(false);
      renderCart(); renderStatus(); renderDetail(); renderList();
    } else if (r.err) toast(r.err, 'error');
  }

  async function updateOrder() {
    if (k.busy) return;
    k.busy = true;
    await syncOwn();
    const r = await post('kioskUpdate', { cart: payload() });
    k.busy = false;
    if (r.ok) { setOrder(r.order, true); toast('Siparişin güncellendi.', 'success'); renderCart(); renderStatus(); }
    else if (r.err) toast(r.err, 'error');
  }

  async function cancelOrder() {
    const r = await post('kioskCancel');
    if (r.ok) {
      k.order = null;
      k.orderKey = '';
      for (const [z, e] of Array.from(k.own.entries())) { if (e.remote || !e.data) k.own.delete(z); else e.up = false; }
      toast('Siparişin iptal edildi.', 'success');
      renderCart(); renderStatus(); renderDetail(); renderList();
      const st = await post('kioskStatusNow');
      if (st.ok && st.data) applyStatus(st.data, false);
    } else if (r.err) toast(r.err, 'error');
  }

  async function buyNow() {
    if (k.busy) return;
    k.busy = true;
    const r = await post('kioskBuy', { cart: payload() });
    k.busy = false;
    if (r.ok) {
      setOwned(r.data.owned);
      k.cart = new Map(); k.rmCat = new Set(); k.rmInk = new Set(); k.rmLay = new Set();
      k.quote = null;
      toggleCart(false);
      renderCart();
      if (k.view === 'list') { renderList(); renderDetail(); } else if (k.view === 'owned') renderOwned(); else renderMap();
      sendPreview();
    } else if (r.err) toast(r.err, 'error');
  }

  /* ---------------- order strip (waiting for artist) ---------------- */
  function renderStatus() {
    const el = $('#k-status');
    const o = k.order;
    if (!o) {
      el.classList.add('hidden');
      return;
    }
    let t, s, cls = o.status;
    if (o.status === 'pending') {
      t = 'Sanatçı bekleniyor';
      s = o.queue > 1 ? `Sırada ${o.queue}. Beklerken katalogda gezinmeye devam edebilirsin.` : 'Sıradaki sensin. Beklerken siparişini değiştirebilirsin.';
    } else if (o.status === 'accepted') {
      t = `${o.artistName || 'Sanatçı'} siparişini aldı`;
      s = 'Stüdyodan ayrılma; sanatçı yanına gelip seni koltuğa alacak.';
    } else {
      t = 'Dövme sürüyor'; s = '';
    }
    el.className = 'k-status ' + cls;
    const no = o.status === 'pending' ? (o.queue || 1) : '✦';
    el.innerHTML = `<div class="tk-stub"><small>${o.status === 'pending' ? 'sıra' : 'fiş'}</small><b>${no}</b></div>
      <div class="tk-body"><div class="ks-t"><span class="ks-dot"></span>${esc(t)}</div><div class="ks-s">${esc(s)}</div></div>
      <span class="ks-total hand">${money(o.total)}</span>`;
  }

  /* ---------------- camera bar ---------------- */
  $('#cd-zoom').addEventListener('input', (e) => post('cam', { op: 'zoomTo', v: +e.target.value / 100 }));
  $$('#camdock [data-turn]').forEach((b) => b.addEventListener('click', () => post('cam', { op: 'turn', deg: +b.dataset.turn })));
  $$('#camdock [data-zoom]').forEach((b) => b.addEventListener('click', () => post('cam', { op: 'zoom', d: +b.dataset.zoom * 2 })));
  $('#cd-strip').addEventListener('change', (e) => post('kioskStrip', { on: e.target.checked }));

  /* ---------------- owned studios: buy button ---------------- */
  let buyArm = 0;
  function renderStudioBuy() {
    const o = k.data && k.data.ownership;
    const b = $('#k-studio-buy');
    b.classList.toggle('hidden', !(o && o.forSale));
    if (!o || !o.forSale) return;
    buyArm = 0;
    $('#k-studio-buy-t').textContent = 'Bu stüdyoyu satın al';
    $('#k-studio-buy-p').textContent = money(o.price);
  }
  $('#k-studio-buy').addEventListener('click', async () => {
    // two clicks: the first one arms, the second buys
    if (Date.now() - buyArm > 4000) {
      buyArm = Date.now();
      $('#k-studio-buy-t').textContent = 'Onaylamak için tekrar bas';
      return;
    }
    buyArm = 0;
    const r = await post('kioskBuyStudio');
    if (r.ok) {
      k.data.ownership.forSale = false;
      k.data.ownership.mine = true;
      renderStudioBuy();
    } else {
      if (r.err) toast(r.err, 'error');
      renderStudioBuy();
    }
  });

  /* ---------------- key hints ---------------- */
  // detail cards live outside the phone, right next to it (left of it when the phone is on the right)
  function placeSide() {
    const side = $('#k-side');
    const pr = $('#k-panel').getBoundingClientRect();
    const onLeft = $('#kiosk').classList.contains('left');
    // camera bar: centered in the free screen area (where the character is), wide enough for one row of keys
    const freeL = onLeft ? pr.right : 0, freeR = onLeft ? window.innerWidth : pr.left;
    const cd = $('#camdock'), cw = Math.max(420, Math.min(720, freeR - freeL - 40));
    cd.style.width = cw + 'px';
    cd.style.marginLeft = -cw / 2 + 'px';
    cd.style.left = (freeL + freeR) / 2 + 'px';
    const showList = k.view === 'list', showDesign = k.view === 'design';
    $('#k-detail').classList.toggle('hidden', !showList);
    $('#k-design-detail').classList.toggle('hidden', !showDesign);
    side.classList.toggle('hidden', !showList && !showDesign);
    if (!showList && !showDesign) return;
    const p = $('#k-panel').getBoundingClientRect();
    const list = $(showList ? '#k-list' : '#k-designs').getBoundingClientRect();
    const gap = 14;
    side.style.top = Math.max(p.top, list.top || p.top) + 'px';
    if ($('#kiosk').classList.contains('left')) { side.style.left = (p.right + gap) + 'px'; side.style.right = 'auto'; }
    else { side.style.right = (window.innerWidth - p.left + gap) + 'px'; side.style.left = 'auto'; }
  }
  window.addEventListener('resize', () => { if (!$('#kiosk').classList.contains('hidden')) placeSide(); });

  function renderKeys() {
    placeSide();
    const keys = [];
    $('#k-keys').classList.toggle('hidden', k.view === 'own');   // custom image: space is tight, hints are in the panel itself
    if (k.view === 'own') return;
    if (k.view === 'list') {
      const grid = geom().cols > 1;
      keys.push([grid ? '↑↓←→' : '↑ ↓', 'gez'], ['Enter', 'ekle / çıkar'], [grid ? 'Backspace' : '←', 'bölgeler']);
    }
    if (k.view === 'map') keys.push(['1-6', 'bölge']);
    if (k.view === 'owned') keys.push(['←', 'bölgeler']);
    keys.push(['C', 'sepet'], ['Sürükle', 'döndür'], ['Tekerlek', 'yakınlaş'], ['ESC', 'kapat']);
    $('#k-keys').innerHTML = keys.map(([a, b]) => `<span><kbd>${a}</kbd>${b}</span>`).join('');
  }

  /* ---------------- keyboard ---------------- */
  document.addEventListener('keydown', (e) => {
    if (!k.open || e.defaultPrevented) return;
    if (!$('#modal').classList.contains('hidden')) return;
    if (k.view === 'own') {
      if (e.key === 'Escape') { e.stopImmediatePropagation(); e.preventDefault(); VTOwn.cancel(); }
      return;
    }
    const ae = document.activeElement;
    const typing = ae && /INPUT|TEXTAREA/.test(ae.tagName) && ae.type !== 'range' && ae.type !== 'checkbox';
    if (e.key === 'Escape') {
      e.stopImmediatePropagation();
      if (typing) { ae.blur(); return; }
      if (k.cartOpen) return toggleCart(false);
      if (k.pickOwn) return showView('map');
      if (k.view !== 'map') return showView('map');
      post('kioskClose');
      return;
    }
    if (k.view === 'list') {
      const cols = geom().cols;
      if (e.key === 'ArrowDown') { e.preventDefault(); setFocus(k.focus + cols, true); return; }
      if (e.key === 'ArrowUp') { e.preventDefault(); setFocus(k.focus - cols, true); return; }
      if (cols > 1 && !typing && (e.key === 'ArrowRight' || e.key === 'ArrowLeft')) { e.preventDefault(); setFocus(k.focus + (e.key === 'ArrowRight' ? 1 : -1), true); return; }
      if (e.key === 'PageDown') { e.preventDefault(); setFocus(k.focus + cols * 3, true); return; }
      if (e.key === 'PageUp') { e.preventDefault(); setFocus(k.focus - cols * 3, true); return; }
      if (e.key === 'Enter') { e.preventDefault(); toggleFocused(); return; }
    }
    if (typing) return;
    if ((e.key === 'ArrowLeft' || e.key === 'Backspace') && k.view !== 'map') { e.preventDefault(); showView('map'); return; }
    if (k.view === 'map' && /^[1-6]$/.test(e.key)) { pickZone(ZONES[+e.key - 1]); return; }
    if (e.key.toLowerCase() === 'c') toggleCart();
  }, true);

  $('#k-search').addEventListener('input', debounce(() => { k.focus = 0; filter(); $('#k-list').scrollTop = 0; renderList(); renderDetail(); sendPreview(); }, 140));
  $('#k-coll').addEventListener('change', () => { k.focus = 0; filter(); $('#k-list').scrollTop = 0; renderList(); renderDetail(); sendPreview(); });

  // artist state of the studio: self service <-> order
  function applyStatus(status, announce) {
    k.data.margin = status.margin;
    if (k.order) return;
    const was = k.direct;
    k.direct = !!status.selfService;
    if (k.direct && k.own.size) {
      k.own = new Map();
      if (k.view === 'own') VTOwn.cancel();
      toast('Stüdyoda sanatçı kalmadı; kendi görselin sanatçı olmadan kullanılamaz, fişten çıkarıldı.', 'error');
    }
    if (k.direct && !k.data.selfRemoval && (k.rmCat.size || k.rmInk.size || k.rmLay.size)) {
      k.rmCat = new Set(); k.rmInk = new Set(); k.rmLay = new Set();
      toast('Lazer silme sanatçıyla yapılır; silme seçimlerin sepetten çıkarıldı.', 'error');
    }
    if (was !== k.direct || !announce) {
      if (announce) toast(k.direct ? 'Stüdyoda sanatçı kalmadı: kendin satın alabilirsin.' : 'Stüdyoya bir sanatçı geldi: siparişini ona iletebilirsin.', 'success');
      renderCart();
      if (k.view === 'list') { renderList(); renderDetail(); } else if (k.view === 'owned') renderOwned();
      refreshQuote();
      sendPreview();
    }
  }

  /* =========================================================
   * LUA MESSAGES
   * ========================================================= */
  window.addEventListener('message', (ev) => {
    const m = ev.data || {};
    switch (m.action) {
      case 'kiosk': open(m); break;
      case 'kioskClose': close(); break;
      case 'kioskOrder':
        if (!k.open) break;
        if (!m.order) {
          k.order = null; k.orderKey = '';
          k.cart = new Map(); k.rmCat = new Set(); k.rmInk = new Set(); k.rmLay = new Set(); k.own = new Map();
        } else {
          const wasPending = !k.order || k.order.status === 'pending';
          setOrder(m.order, !k.order || (wasPending && m.order.status !== 'pending') || sig() === k.orderKey);
        }
        renderCart(); renderStatus();
        if (k.view === 'list') { renderList(); renderDetail(); }
        sendPreview();
        break;
      case 'camZoom': {
        const z = $('#cd-zoom');
        if (document.activeElement !== z) { z.value = Math.round(m.v * 100); UI.fill && UI.fill(z); }
        break;
      }
      case 'kioskStatus':
        if (!k.open || !m.status) break;
        applyStatus(m.status, true);
        break;
    }
  });
})();
