/* Velthir Ink - NUI main logic
 * Windows: kiosk (the customer picks from the catalog and places an order), artist tablet (face-to-face session),
 * management screen (orders), work panel (round-by-round minigame), customer HUD.
 */
(function () {
  'use strict';

  const RES = typeof GetParentResourceName === 'function' ? GetParentResourceName() : 'velthir_tatto';
  const $ = (s) => document.querySelector(s);
  const $$ = (s) => Array.from(document.querySelectorAll(s));
  const esc = (s) => String(s == null ? '' : s).replace(/[&<>"']/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));
  const money = (n) => '$' + Math.round(n || 0).toLocaleString('tr-TR');
  const clamp = (v, a, b) => Math.max(a, Math.min(b, v));
  const ZONES = ['torso', 'head', 'leftarm', 'rightarm', 'leftleg', 'rightleg'];

  // collection names (from the in-game pack names)
  const COLL = {
    multiplayer_overlays: 'Klasik', mpbeach_overlays: 'Plaj', mpbusiness_overlays: 'İş dünyası', mphipster_overlays: 'Hipster',
    mpbiker_overlays: 'Motorcu', mpairraces_overlays: 'Hava yarışı', mpchristmas2_overlays: 'Yılbaşı', mpchristmas2017_overlays: 'Yılbaşı 2017',
    mpchristmas2018_overlays: 'Yılbaşı 2018', mpchristmas3_overlays: 'Yılbaşı 3', mpgunrunning_overlays: 'Silah kaçakçılığı',
    mpimportexport_overlays: 'İthalat / ihracat', mplowrider_overlays: 'Lowrider', mplowrider2_overlays: 'Lowrider 2', mpluxe_overlays: 'Lüks',
    mpluxe2_overlays: 'Lüks 2', mpsmuggler_overlays: 'Kaçakçı', mpstunt_overlays: 'Akrobasi', mpsum2_overlays: 'Yaz', mp2023_02_overlays: 'Yeni seri',
    mpheist3_overlays: 'Soygun', mpheist4_overlays: 'Ada', mpsecurity_overlays: 'Güvenlik', mpvinewood_overlays: 'Vinewood', mptuner_overlays: 'Tuner',
  };
  const collName = (c) => COLL[String(c || '').toLowerCase()] || String(c || '').replace(/^mp|_overlays$/gi, '');

  async function post(name, data) {
    try {
      const r = await fetch(`https://${RES}/${name}`, { method: 'POST', headers: { 'Content-Type': 'application/json; charset=UTF-8' }, body: JSON.stringify(data || {}) });
      return await r.json();
    } catch (e) {
      return { ok: false };
    }
  }

  function toast(msg, kind) {
    if (!msg) return;
    const t = document.createElement('div');
    t.className = 'toast ' + (kind || '');
    t.textContent = msg;
    $('#toasts').appendChild(t);
    setTimeout(() => t.remove(), 3800);
  }

  function debounce(fn, ms) {
    let t;
    return (...a) => { clearTimeout(t); t = setTimeout(() => fn(...a), ms); };
  }

  window.VTUI = { post, toast, esc, money, clamp, collName, debounce };

  /* =========================================================
   * STATE
   * ========================================================= */
  const st = {
    mode: null,            // 'kiosk' | 'artist'
    info: null,
    cfg: null,
    catalog: [],
    byId: {},
    owned: { catalog: [], ink: {} },
    order: null,           // kiosk: pending order
    zone: 'torso',
    tab: 'catalog',
    sessionState: 'editing',
    cart: newCart(),
    quote: null,
    limit: 90,
    pendingInk: {},
    inkSent: {},
    board: null,
    thumbs: new Set(),
  };

  function newCart() {
    return { add: new Map(), inkOpt: {}, inkOff: {}, rmCat: new Set(), rmInk: new Set(), rmLay: new Set(), adjust: 0 };
  }

  const maxLayers = () => (st.cfg && st.cfg.maxOpacity) || 5;
  const layersOf = (p) => clamp(Math.ceil(p / (100 / maxLayers()) - 1e-9), 1, maxLayers());
  const percentOf = (layers) => Math.round((clamp(layers || 1, 1, maxLayers()) * 100) / maxLayers());
  const DEFAULT_PERCENT = 60;

  function cartPayload() {
    const c = st.cart;
    const ink = {};
    if (st.mode === 'artist') {
      for (const z of ZONES) {
        if (st.inkSent[z] && !c.inkOff[z]) ink[z] = { h: !!(c.inkOpt[z] && c.inkOpt[z].h) };
      }
    }
    return {
      add: Array.from(c.add.values()).map((a) => ({ id: a.id, p: a.p, h: !!a.h })),
      ink,
      remove: { catalog: Array.from(c.rmCat), ink: Array.from(c.rmInk), layers: Array.from(c.rmLay) },
      adjust: c.adjust,
    };
  }

  /* ---------- price estimate (the exact price comes from the server) ---------- */
  function estPrice(item, p, h) {
    const pr = st.cfg.prices;
    let base = item.g === 'fade' ? pr.Fade : (pr.Catalog[item.z] || 0);
    base = base * (1 + (layersOf(p) - 1) * pr.OpacityStep);
    if (h) base *= pr.HennaMultiplier;
    return Math.round(base);
  }

  function estTotal() {
    let sum = 0;
    for (const a of st.cart.add.values()) {
      const it = st.byId[a.id];
      if (it) sum += estPrice(it, a.p, a.h);
    }
    sum += st.cart.rmCat.size * st.cfg.prices.RemoveCatalog + (st.cart.rmInk.size + st.cart.rmLay.size) * st.cfg.prices.RemoveCustom;
    for (const z of ZONES) {
      if (st.mode === 'artist' && st.inkSent[z] && !st.cart.inkOff[z]) {
        const h = st.cart.inkOpt[z] && st.cart.inkOpt[z].h;
        const n = (st.addonLayers && st.addonLayers[z] && st.addonLayers[z].length) || 1;
        sum += Math.round(st.cfg.prices.Custom[z] * (h ? st.cfg.prices.HennaMultiplier : 1)) * n;
      }
    }
    return Math.round(sum * (1 + (st.mode === 'artist' ? st.cart.adjust : 0) / 100));
  }

  const cartCount = () => st.cart.add.size + st.cart.rmCat.size + st.cart.rmInk.size + st.cart.rmLay.size +
    ZONES.filter((z) => st.mode === 'artist' && st.inkSent[z] && !st.cart.inkOff[z]).length;

  /* =========================================================
   * MAIN WINDOW: OPEN / CLOSE
   * ========================================================= */
  const editor = new window.InkEditor({
    canvas: $('#ed-canvas'),
    layersEl: $('#ed-layers'),
    propsEl: $('#ed-props'),
    sizeEl: $('#ed-size'),
    onToast: toast,
    onChange: (zone) => { markZones(); queueInk(zone); },
  });

  async function loadThumbs() {
    try {
      const r = await fetch('thumbs.json?' + Date.now());
      const list = await r.json();
      if (Array.isArray(list)) st.thumbs = new Set(list.map(Number));
    } catch (e) { /* no image: cards are shown as text */ }
    if (st.mode && st.cfg) { renderCatalog(); renderCart(); if (st.tab === 'owned') renderOwned(); }
  }
  const safeThumb = (u) => (typeof u === 'string' && /^data:image\/(png|webp|jpeg);base64,[A-Za-z0-9+/=]+$/.test(u) ? u : '');
  const thumb = (id) => (st.thumbs.has(id) ? `<img src="thumbs/${id}.webp" alt="">` : '');

  function setCatalog(catalog) {
    st.catalog = catalog || [];
    st.byId = {};
    for (const it of st.catalog) st.byId[it.id] = it;
  }

  function showWindow(on) {
    $('#win').classList.toggle('hidden', !on);
    if (on) startClock();
    $('#stage').classList.toggle('hidden', !on && $('#workwin').classList.contains('hidden'));
  }

  function resetCart() {
    st.cart = newCart();
    st.quote = null;
    st.pendingInk = {};
    st.inkSent = {};
    st.rmKey = {};
    st.rmUp = {};
    st.addonLayers = {};
    editor.zones = {};
  }

  function openTablet(msg) {
    applyTheme(msg.cfg);
    loadThumbs();
    const info = msg.info;
    const fresh = !st.info || st.info.id !== info.id || st.mode !== 'artist';
    st.mode = 'artist';
    st.cfg = msg.cfg;
    st.info = info;
    if (!st.catalog.length || fresh) setCatalog(msg.catalog);
    if (fresh) {
      resetCart();
      st.sessionState = info.state || 'editing';
      st.owned = { catalog: [], ink: {} };
      st.limit = 90;
      editor.setZone('torso');
    }
    const custom = !!info.canCustom;
    $('#w-title').textContent = `Müşteri: ${info.customerName || ''} [${info.customer}]`;
    $('#w-sub').textContent = 'Yüz yüze seans';
    $('#w-min').classList.remove('hidden');
    $('#w-end').textContent = 'Seansı bitir';
    $('#tab-studio-btn').classList.toggle('hidden', !custom);
    $('#tab-addon-btn').classList.toggle('hidden', !custom || !st.cfg.customInk || !st.cfg.designsOn);
    if (!custom && st.tab === 'addon') st.tab = 'catalog';
    $('#tab-owned-btn').classList.remove('hidden');
    $('#cart-adjust-wrap').classList.remove('hidden');
    $('#owned-note').textContent = 'Silinecek dövmeleri işaretle. Seçimlere lazer silme olarak eklenir.';
    const r = $('#cart-adjust');
    r.min = (info.maxAdjust || [-50, 100])[0];
    r.max = (info.maxAdjust || [-50, 100])[1];
    showWindow(true);
    renderCollections();
    renderZones();
    renderCatalog();
    renderState();
    if (st.tab === 'studio' && !custom) switchTab('catalog'); else switchTab(st.tab);
    renderCart();
    refreshQuote();
  }

  function minimize() {
    showWindow(false);
  }

  function closeAll() {
    showWindow(false);
    $('#board').classList.add('hidden');
    $('#workwin').classList.add('hidden');
    $('#hud').classList.add('hidden');
    closeModal();
    st.info = null;
    st.mode = null;
    st.order = null;
    resetCart();
    stopGame();
    work = null;
    pendingRound = null;
    for (const z of Object.keys(inkTimers)) { clearTimeout(inkTimers[z]); delete inkTimers[z]; }
    if (window.VTBuzz) window.VTBuzz.set(0);
    $('#ink-view').classList.add('hidden');
    stopClock();
    $('#stage').classList.add('hidden');
  }

  function switchTab(tab) {
    st.tab = tab;
    $$('#tabs [data-tab]').forEach((b) => b.classList.toggle('active', b.dataset.tab === tab && b.id !== 'tabs-sum'));
    ['catalog', 'studio', 'owned', 'addon'].forEach((t) => $('#tab-' + t).classList.toggle('hidden', t !== tab));
    $('#cart').classList.toggle('hidden', tab === 'studio');
    if (tab === 'addon') loadAddons();
    if (tab === 'studio') {
      editor.setZone(st.zone);
      renderEdZones();
      loadDesigns();
    }
    if (tab === 'owned') renderOwned();
    post('cam', { op: 'focus', zone: tab === 'catalog' || tab === 'studio' ? st.zone : 'full' });
  }

  $$('#tabs [data-tab]').forEach((b) => b.addEventListener('click', () => switchTab(b.dataset.tab)));
  $('#w-min').addEventListener('click', () => { minimize(); post('minimize'); });
  $('#w-end').addEventListener('click', () => {
    if (st.mode === 'kiosk') { post('kioskClose'); return; }
    confirmModal('Seansı bitir', 'Seans sonlandırılsın mı? Onaylanmamış değişiklikler kaybolur.', 'Bitir', () => post('endSession'));
  });

  /* ---------- camera drag ---------- */
  (function () {
    const stage = $('#stage');
    let down = null;
    let acc = { dx: 0, dy: 0 };
    const flush = () => {
      if (acc.dx || acc.dy) post('cam', { op: 'rotate', dx: acc.dx, dy: acc.dy });
      acc = { dx: 0, dy: 0 };
    };
    let flushTimer = null;
    stage.addEventListener('mousedown', (e) => {
      down = { x: e.clientX, y: e.clientY };
      if (!flushTimer) flushTimer = setInterval(flush, 40);
    });
    window.addEventListener('mouseup', () => {
      down = null;
      if (flushTimer) { clearInterval(flushTimer); flushTimer = null; flush(); }
    });
    window.addEventListener('mousemove', (e) => {
      if (!down) return;
      acc.dx += e.clientX - down.x;
      acc.dy += e.clientY - down.y;
      down = { x: e.clientX, y: e.clientY };
    });
    stage.addEventListener('wheel', (e) => post('cam', { op: 'zoom', d: e.deltaY > 0 ? 1 : -1 }));
  })();

  /* =========================================================
   * CATALOG
   * ========================================================= */
  const inGender = (it) => (st.info && st.info.gender === 'f' ? it.f : it.m);
  const pad4 = (n) => String(n).padStart(4, '0');

  function renderZones() {
    const counts = {};
    for (const a of st.cart.add.values()) {
      const it = st.byId[a.id];
      if (it) counts[it.z] = (counts[it.z] || 0) + 1;
    }
    $('#cat-zones').innerHTML = ZONES.map((z) => `
      <button data-z="${z}" class="${z === st.zone ? 'active' : ''}">
        <span>${esc(st.cfg.zones[z])}</span><small>${counts[z] || ''}</small>
      </button>`).join('');
    $$('#cat-zones button').forEach((b) => b.addEventListener('click', () => pickZone(b.dataset.z)));
  }

  function pickZone(z) {
    st.zone = z;
    st.limit = 90;
    renderCollections();
    renderZones();
    renderCatalog();
    post('cam', { op: 'focus', zone: st.zone });
  }

  function baseFilter(it) {
    const fade = $('#cat-fade').checked;
    return it.z === st.zone && inGender(it) && (fade ? it.g === 'fade' : it.g !== 'fade');
  }

  function renderCollections() {
    const sel = $('#cat-coll');
    const keep = sel.value || 'all';
    const seen = new Map();
    for (const it of st.catalog) if (baseFilter(it)) seen.set(it.c, collName(it.c));
    const opts = Array.from(seen.entries()).sort((a, b) => a[1].localeCompare(b[1], 'tr'));
    sel.innerHTML = '<option value="all">Tüm koleksiyonlar</option>' + opts.map(([k, v]) => `<option value="${esc(k)}">${esc(v)}</option>`).join('');
    sel.value = seen.has(keep) ? keep : 'all';
    if (sel._sync) sel._sync();
  }

  function renderCatalog() {
    const q = $('#cat-search').value.trim().toLocaleLowerCase('tr');
    const coll = $('#cat-coll').value || 'all';
    const onlyCart = $('#cat-incart').checked;
    const owned = new Set(st.owned.catalog.map((e) => e.id));
    const list = st.catalog.filter((it) =>
      baseFilter(it) && (coll === 'all' || it.c === coll) &&
      (!q || it.name.toLocaleLowerCase('tr').includes(q) || collName(it.c).toLocaleLowerCase('tr').includes(q) || pad4(it.id).includes(q)) &&
      (!onlyCart || st.cart.add.has(it.id)));
    list.sort((a, b) => collName(a.c).localeCompare(collName(b.c), 'tr') || a.id - b.id);
    $('#cat-head').innerHTML = `<span>${esc(st.cfg.zones[st.zone])}</span><span>${list.length} dövme</span>`;
    const grid = $('#cat-grid');
    if (!list.length) { grid.innerHTML = '<div class="empty">Bu filtrede dövme yok.</div>'; return; }
    const shown = list.slice(0, st.limit);
    grid.innerHTML = shown.map((it) => {
      const sel = st.cart.add.get(it.id);
      const img = thumb(it.id);
      return `<button class="tat ${sel ? 'on' : ''}" data-id="${it.id}">
        <span class="pic ${img ? '' : 'none'}">${img || 'No. ' + pad4(it.id)}<i class="tick"></i></span>
        <span class="nm">${esc(it.name)}</span>
        <span class="meta"><span>${esc(collName(it.c))}${owned.has(it.id) ? ' · <span class="own">üstünde</span>' : ''}</span><span>${money(estPrice(it, sel ? sel.p : DEFAULT_PERCENT, sel && sel.h))}</span></span>
      </button>`;
    }).join('') + (list.length > shown.length ? `<button class="btn quiet more" id="cat-more">Daha fazla göster (${list.length - shown.length})</button>` : '');
    $$('#cat-grid .tat').forEach((c) => c.addEventListener('click', () => toggleCatalog(+c.dataset.id)));
    const more = $('#cat-more');
    if (more) more.addEventListener('click', () => { st.limit += 90; renderCatalog(); });
  }

  $('#cat-search').addEventListener('input', debounce(() => { st.limit = 90; renderCatalog(); }, 150));
  $('#cat-coll').addEventListener('change', () => { st.limit = 90; renderCatalog(); });
  $('#cat-fade').addEventListener('change', () => { st.limit = 90; renderCollections(); renderCatalog(); });
  $('#cat-incart').addEventListener('change', () => { st.limit = 90; renderCatalog(); });

  function toggleCatalog(id) {
    if (st.order && st.mode === 'kiosk') { toast('Bekleyen siparişin var. Önce onu iptal et.', 'error'); return; }
    if (st.cart.add.has(id)) st.cart.add.delete(id);
    else st.cart.add.set(id, { id, p: DEFAULT_PERCENT, h: false });
    renderZones();
    renderCatalog();
    cartChanged();
  }

  const sendCatalogPreview = debounce(() => {
    const list = Array.from(st.cart.add.values()).map((a) => ({ id: a.id, o: layersOf(a.p), p: a.p }));
    post('previewCatalog', { list, hide: Array.from(st.cart.rmCat) });
  }, 220);

  /* =========================================================
   * CUSTOM DESIGN
   * ========================================================= */
  function renderEdZones() {
    $('#ed-zones').innerHTML = ZONES.map((z) => `<button data-z="${z}" class="${z === st.zone ? 'active' : ''} ${editor.hasContent(z) ? 'has' : ''}">${esc(st.cfg.zones[z])}</button>`).join('');
    $$('#ed-zones button').forEach((b) => b.addEventListener('click', () => {
      st.zone = b.dataset.z;
      editor.setZone(st.zone);
      renderEdZones();
      $('#ed-zone-name').textContent = st.cfg.zones[st.zone];
      post('cam', { op: 'focus', zone: st.zone });
      updateSize(st.zone);
    }));
    $('#ed-zone-name').textContent = st.cfg.zones[st.zone];
  }
  function markZones() { if (st.tab === 'studio') renderEdZones(); }

  function updateSize(zone) {
    const d = editor.exportZone(zone);
    editor.setSize(d ? d.length : 0);
    return d;
  }

  const inkTimers = {};
  function queueInk(zone) {
    clearTimeout(inkTimers[zone]);
    inkTimers[zone] = setTimeout(() => {
      const data = updateSize(zone);
      if (!$('#ed-live').checked) { st.inkDirty = st.inkDirty || {}; st.inkDirty[zone] = true; return; }
      sendInk(zone, data);
    }, 650);
  }

  function sendInk(zone, data) {
    if (data && data.length > st.cfg.maxAtlasBytes) {
      toast('Tasarım çok büyük (' + Math.round(data.length / 1024) + ' KB). Görselleri küçült veya sadeleştir.', 'error');
      return;
    }
    st.pendingInk[zone] = data ? data.length : 0;
    if (st.rmUp) delete st.rmUp[zone];
    if (st.addonLayers) delete st.addonLayers[zone];
    if (!data) delete st.inkSent[zone];
    post('previewInk', { zone, data: data || false });
    renderCartButtons();
  }

  function flushInk() {
    if (!st.inkDirty) return;
    for (const z of Object.keys(st.inkDirty)) sendInk(z, editor.exportZone(z));
    st.inkDirty = {};
  }
  $('#ed-live').addEventListener('change', () => { if ($('#ed-live').checked) flushInk(); });

  $$('#ed-tools [data-tool]').forEach((b) => b.addEventListener('click', () => {
    $$('#ed-tools [data-tool]').forEach((x) => x.classList.toggle('active', x === b));
    editor.setTool(b.dataset.tool);
  }));

  $$('#ed-tools [data-act]').forEach((b) => b.addEventListener('click', async () => {
    const act = b.dataset.act;
    if (act === 'text') { selectMoveTool(); await editor.addText(); }
    if (act === 'shape') { selectMoveTool(); editor.addShape('ring'); }
    if (act === 'image') $('#ed-file').click();
    if (act === 'grid') { selectMoveTool(); await editor.addImage(editor.gridImage(), 'Izgara', { full: true, opacity: 0.85 }); }
    if (act === 'current') {
      const r = await post('loadInk', { zone: st.zone });
      if (r.ok && r.data) { selectMoveTool(); await editor.addImage(r.data, 'Mevcut dövme', { full: true }).catch(() => toast('Görsel okunamadı.', 'error')); }
      else toast('Bu bölgede müşterinin özel dövmesi yok.', 'error');
    }
  }));
  function selectMoveTool() {
    $$('#ed-tools [data-tool]').forEach((x) => x.classList.toggle('active', x.dataset.tool === 'move'));
    editor.setTool('move');
  }

  async function importImageBlob(blob, name) {
    if (!blob || !/^image\//.test(blob.type)) return;
    if (blob.size > 12 * 1024 * 1024) return toast('Dosya çok büyük.', 'error');
    const url = await new Promise((res, rej) => { const fr = new FileReader(); fr.onload = () => res(fr.result); fr.onerror = () => rej(fr.error); fr.readAsDataURL(blob); });
    const img = await new Promise((res, rej) => { const i = new Image(); i.onload = () => res(i); i.onerror = rej; i.src = url; });
    const max = 1024;
    const k = Math.min(1, max / Math.max(img.naturalWidth, img.naturalHeight));
    const c = document.createElement('canvas');
    c.width = Math.max(1, Math.round(img.naturalWidth * k));
    c.height = Math.max(1, Math.round(img.naturalHeight * k));
    c.getContext('2d').drawImage(img, 0, 0, c.width, c.height);
    selectMoveTool();
    await editor.addImage(c.toDataURL('image/png'), (name || 'Görsel').slice(0, 28));
  }
  $('#ed-file').addEventListener('change', async (e) => {
    const f = e.target.files[0];
    e.target.value = '';
    try { await importImageBlob(f, f && f.name); } catch (err) { toast('Görsel okunamadı.', 'error'); }
  });
  document.addEventListener('paste', async (e) => {
    if (st.tab !== 'studio' || $('#win').classList.contains('hidden')) return;
    const item = Array.from(e.clipboardData.items || []).find((i) => i.type.startsWith('image/'));
    if (item) { e.preventDefault(); try { await importImageBlob(item.getAsFile(), 'Yapıştırılan'); } catch (err) { toast('Görsel okunamadı.', 'error'); } }
  });

  $('#ed-undo').addEventListener('click', () => editor.undo());
  $('#ed-redo').addEventListener('click', () => editor.redo());
  $('#ed-skin').addEventListener('change', (e) => { editor.showSkin = e.target.checked; editor.render(); });
  $('#ed-guides').addEventListener('change', (e) => { editor.showGuides = e.target.checked; editor.render(); });
  $('#ly-up').addEventListener('click', () => editor.move(1));
  $('#ly-down').addEventListener('click', () => editor.move(-1));
  $('#ly-dup').addEventListener('click', () => editor.duplicate());
  $('#ly-flip').addEventListener('click', () => editor.flip());
  $('#ly-del').addEventListener('click', () => editor.remove());
  $('#ed-clear').addEventListener('click', () => confirmModal('Bölgeyi temizle', 'Bu bölgedeki tüm katmanlar silinsin mi?', 'Temizle', () => editor.clearZone()));

  /* ---------- portfolio ---------- */
  async function loadDesigns() {
    if (!st.cfg.designs) { $('#ds-list').innerHTML = '<div class="muted">Kapalı</div>'; return; }
    const r = await post('designs', { op: 'list' });
    const list = r.ok && Array.isArray(r.data) ? r.data : [];
    $('#ds-list').innerHTML = list.length ? list.map((d) => `
      <div class="design" data-id="${esc(d.id)}" style="background-image:url('${safeThumb(d.thumb)}')">
        <span>${esc(d.name)}</span><b data-del="${esc(d.id)}">✕</b>
      </div>`).join('') : '<div class="muted" style="grid-column:1/-1;font-size:13px">Kayıtlı tasarım yok.</div>';
    $$('#ds-list .design').forEach((el) => el.addEventListener('click', async (e) => {
      if (e.target.dataset.del) {
        e.stopPropagation();
        confirmModal('Tasarımı sil', 'Portfolyodan silinsin mi?', 'Sil', async () => { await post('designs', { op: 'delete', id: e.target.dataset.del }); loadDesigns(); });
        return;
      }
      const g = await post('designs', { op: 'get', id: el.dataset.id });
      if (g.ok && g.data) {
        try { selectMoveTool(); await editor.importProject(g.data, true); } catch (err) { toast('Tasarım açılamadı.', 'error'); }
      }
    }));
  }
  $('#ds-save').addEventListener('click', async () => {
    if (!editor.layers().length) return toast('Kaydedilecek katman yok.', 'error');
    const btn = $('#ds-save');
    btn.disabled = true;
    const r = await post('designs', { op: 'save', name: $('#ds-name').value.trim(), data: editor.exportProject(), thumb: editor.thumbnail() });
    btn.disabled = false;
    if (r.ok) { $('#ds-name').value = ''; loadDesigns(); } else toast(r.err || 'Kaydedilemedi.', 'error');
  });

  /* =========================================================
   * MY ADD-ON DESIGNS (artist)
   * ========================================================= */
  async function loadAddons() {
    const r = await post('addon', { op: 'list' });
    st.addons = r.ok && Array.isArray(r.data) ? r.data : [];
    renderAddons();
  }

  function faceLabel(zone, face) {
    const z = st.cfg.customInk && st.cfg.customInk.zones && st.cfg.customInk.zones[zone];
    const f = z && (z.faces || []).find((x) => x.id === face);
    return f ? f.label : '';
  }

  function renderAddons() {
    if (st.board && bdTab === 'designs') renderBoard();
    renderAddonsInto($('#ad-zones'), $('#ad-list'), st.mode === 'artist', 'tablet');
  }

  function renderAddonsInto(zEl, lEl, can, from) {
    if (!st.cfg || !zEl || !lEl) return;
    zEl.innerHTML = ZONES.map((z) => `<button type="button" class="ad-zone" data-z="${z}">${esc(st.cfg.zones[z] || z)}</button>`).join('');
    zEl.querySelectorAll('.ad-zone').forEach((b) => b.addEventListener('click', () => openAddonEditor(b.dataset.z, from)));
    const list = st.addons || [];
    lEl.innerHTML = list.length ? list.map((a) => {
      const th = safeThumb(a.thumb);
      const fl = faceLabel(a.zone, a.face);
      return `<div class="ad-card" data-id="${esc(a.id)}">
        <span class="ad-pic" style="${th ? `background-image:url('${th}')` : ''}"></span>
        <span class="ad-info"><b>${esc(a.name)}</b><small>${esc(st.cfg.zones[a.zone] || a.zone)}${fl ? ' · ' + esc(fl) : ''}</small></span>
        <span class="ad-act">
          ${can ? '<button type="button" class="btn primary sm" data-use>Müşteriye uygula</button>' : ''}
          <button type="button" class="btn quiet danger sm" data-del>Sil</button>
        </span></div>`;
    }).join('') : '<div class="ad-empty">Henüz kayıtlı add-on tasarımın yok. Yukarıdan bir bölge seçip resim bağlantısıyla tasarım hazırla.</div>';
    lEl.querySelectorAll('.ad-card').forEach((el) => {
      const id = el.dataset.id;
      const use = el.querySelector('[data-use]');
      if (use) use.addEventListener('click', () => applyAddon(id));
      el.querySelector('[data-del]').addEventListener('click', () => {
        confirmModal('Tasarımı sil', 'Add-on tasarımın silinsin mi?', 'Sil', async () => { await post('addon', { op: 'delete', id }); loadAddons(); });
      });
    });
  }

  // Editor (same as the kiosk's "My own image"): the tablet window is hidden, the kiosk panel opens with the editing view only
  function leaveAddon() {
    $('#kiosk').classList.add('hidden');
    $('#kiosk').classList.remove('addon');
    if (st.addonFrom === 'board' && st.board) $('#board').classList.remove('hidden');
    else if (st.info) showWindow(true);
  }

  function openAddonEditor(zone, from) {
    const ci = st.cfg.customInk;
    if (!ci) return toast('Özel görsel kapalı.', 'error');
    st.addonFrom = from || 'tablet';
    if (st.addonFrom === 'board') $('#board').classList.add('hidden'); else showWindow(false);
    $('#kiosk').classList.remove('hidden');
    $('#kiosk').classList.add('addon');
    VTOwn.open({
      addon: true,
      zone,
      zoneName: st.cfg.zones[zone] || zone,
      layout: (ci.zones || {})[zone],
      maxBytes: ci.maxBytes,
      entry: null, base: null, nBefore: 0, urlsBefore: [], layersBefore: [], removable: false, price: '',
      onApply: async (res) => {
        leaveAddon();
        const layer = res.layers[res.layers.length - 1];
        const r = await post('addon', { op: 'save', zone, face: layer.f, name: layer.name, data: layer.data, thumb: res.thumb });
        if (r.ok) toast('Add-on tasarım kaydedildi.', 'success'); else toast(r.err || 'Kaydedilemedi.', 'error');
        loadAddons();
      },
      onCancel: () => leaveAddon(),
      onRemove: () => leaveAddon(),
    });
  }

  // Adds a saved add-on design to the customer's zone as a separate tattoo (the composite is prepared here)
  async function applyAddon(id) {
    if (st.mode !== 'artist') return;
    const g = await post('addon', { op: 'get', id });
    if (!g.ok || !g.data) return toast('Tasarım açılamadı.', 'error');
    const a = g.data;
    const z = a.zone;
    if (st.cart.rmInk.has(z)) return toast('Bu bölgedeki tüm özel dövmeler silinecek; önce silme seçimini kaldır.', 'error');
    st.addonLayers = st.addonLayers || {};
    const mine = st.addonLayers[z] || [];
    if (mine.length >= 3) return toast('Bir bölgeye bir teklifte en fazla 3 add-on eklenir.', 'error');
    const r = await post('loadLayers', { zone: z });
    const existing = (r.ok && Array.isArray(r.data) ? r.data : []).filter((l) => !st.cart.rmLay.has(l.id));
    const next = mine.concat([{ name: a.name, data: a.data, f: a.face || null }]);
    const comp = await composeLayerList(existing.concat(next));
    if (comp.length > st.cfg.maxAtlasBytes) return toast('Bölgedeki dövmeler çok detaylı; bir tane daha eklenemiyor.', 'error');
    st.addonLayers[z] = next;
    st.pendingInk[z] = comp.length;
    if (st.rmUp) delete st.rmUp[z];
    post('previewInk', { zone: z, data: comp, layers: next });
    toast(`"${a.name}" müşterinin üstüne eklendi.`, 'success');
  }

  /* =========================================================
   * EXISTING TATTOOS (laser removal selection)
   * ========================================================= */
  function renderOwned() {
    const items = [];
    const rmPrice = st.cfg.prices.RemoveCatalog;
    for (const e of st.owned.catalog) {
      const it = st.byId[e.id];
      const pct = e.p || percentOf(e.o);
      const on = st.cart.rmCat.has(e.id);
      items.push(`<div class="rm-item ${on ? 'on' : ''}" data-c="${e.id}">
        ${st.thumbs.has(e.id) ? `<span class="rpic">${thumb(e.id)}</span>` : ''}
        <span class="nm">${esc(it ? it.name : '#' + e.id)}</span>
        ${e.exp ? '<span class="henna">henna</span>' : ''}
        <span class="tag">${esc(it ? st.cfg.zones[it.z] : '')} · %${pct}</span>
        <span class="st">${on ? 'Silinecek' : 'Silme ' + money(rmPrice)}</span>
      </div>`);
    }
    for (const z of Object.keys(st.owned.ink || {})) {
      const e = st.owned.ink[z];
      const list = e.layers && e.layers.length ? e.layers : [{ id: 'z:' + z, name: 'Özel tasarım' }];
      for (const l of list) {
        const on = st.cart.rmLay.has(l.id) || st.cart.rmInk.has(z);
        items.push(`<div class="rm-item ${on ? 'on' : ''}" data-l="${esc(l.id)}" data-z="${z}">
          <span class="nm">${esc(l.name)}</span>
          ${e.exp ? '<span class="henna">henna</span>' : ''}
          <span class="tag">${esc(st.cfg.zones[z])} · özel</span>
          <span class="st">${on ? 'Silinecek' : 'Silme ' + money(st.cfg.prices.RemoveCustom)}</span>
        </div>`);
      }
    }
    $('#rm-list').innerHTML = items.length ? items.join('') : '<div class="empty">Üzerinde kayıtlı dövme yok.</div>';
    $$('#rm-list .rm-item').forEach((el) => el.addEventListener('click', () => {
      if (st.order && st.mode === 'kiosk') { toast('Bekleyen siparişin var. Önce onu iptal et.', 'error'); return; }
      if (el.dataset.c) {
        const id = +el.dataset.c;
        st.cart.rmCat.has(id) ? st.cart.rmCat.delete(id) : st.cart.rmCat.add(id);
      } else if (el.dataset.l) {
        const id = el.dataset.l, z = el.dataset.z;
        if (st.cart.rmInk.has(z)) return;
        if (st.inkSent[z] && !st.cart.inkOff[z]) return toast('Bu bölge için hazırladığın bir tasarım var; tek tek silme için önce onu sepetten çıkar.', 'error');
        st.cart.rmLay.has(id) ? st.cart.rmLay.delete(id) : st.cart.rmLay.add(id);
      } else {
        const z = el.dataset.i;
        st.cart.rmInk.has(z) ? st.cart.rmInk.delete(z) : st.cart.rmInk.add(z);
      }
      renderOwned();
      cartChanged();
    }));
  }

  /* =========================================================
   * CART
   * ========================================================= */
  function cartChanged() {
    sendCatalogPreview();
    renderCart();
    refreshQuote();
  }

  function zoneOfLayer(id) {
    for (const z of Object.keys((st.owned && st.owned.ink) || {})) {
      if ((st.owned.ink[z].layers || []).some((l) => l.id === id)) return z;
    }
    return null;
  }

  function loadImg(src) {
    return new Promise((res, rej) => {
      const im = new Image();
      im.onload = () => res(im);
      im.onerror = () => rej(new Error('decode'));
      im.src = src;
    });
  }

  async function composeLayerList(list) {
    if (list.length === 1) return list[0].data;
    const c = document.createElement('canvas');
    c.width = c.height = 512;
    const g = c.getContext('2d');
    for (const l of list) {
      try { g.drawImage(await loadImg(l.data), 0, 0, 512, 512); } catch (e) { /* broken layer is skipped */ }
    }
    return c.toDataURL('image/png');
  }

  async function waitInkAck(z) {
    for (let i = 0; i < 40 && st.pendingInk[z] !== undefined; i++) await new Promise((r) => setTimeout(r, 200));
  }

  // The composite of the remaining layers is uploaded to the server as a preview (the server cannot merge); it also shows the customer
  // their removed state. When the removal mark is cleared, the composite of all layers is restored.
  async function syncRemovals() {
    if (st.mode !== 'artist') return;
    st.rmKey = st.rmKey || {};
    st.rmUp = st.rmUp || {};
    const zones = new Set();
    for (const id of st.cart.rmLay) { const z = zoneOfLayer(id); if (z) zones.add(z); }
    const restore = Object.keys(st.rmKey).filter((z) => !zones.has(z));
    for (const z of restore) {
      delete st.rmKey[z];
      if (st.inkSent[z]) continue;
      const r = await post('loadLayers', { zone: z });
      if (r.ok && Array.isArray(r.data) && r.data.length) {
        const data = await composeLayerList(r.data);
        st.rmUp[z] = true; st.pendingInk[z] = data.length;
        await post('previewInk', { zone: z, data });
        await waitInkAck(z);
      }
    }
    for (const z of zones) {
      if (st.cart.rmInk.has(z) || (st.inkSent[z] && !st.rmUp[z] && !st.cart.inkOff[z])) { delete st.rmKey[z]; continue; }
      const r = await post('loadLayers', { zone: z });
      const left = (r.ok && Array.isArray(r.data) ? r.data : []).filter((l) => !st.cart.rmLay.has(l.id));
      if (!left.length) { delete st.rmKey[z]; continue; }
      const key = left.map((l) => l.id).join(',');
      if (st.rmKey[z] === key) continue;
      const data = await composeLayerList(left);
      st.rmUp[z] = true; st.pendingInk[z] = data.length;
      await post('previewInk', { zone: z, data });
      await waitInkAck(z);
      st.rmKey[z] = key;
    }
  }

  const refreshQuote = debounce(async () => {
    if (!st.info || (st.order && st.mode === 'kiosk')) return;
    await syncRemovals();
    const payload = cartPayload();
    const empty = !payload.add.length && !Object.keys(payload.ink).length && !payload.remove.catalog.length && !payload.remove.ink.length && !payload.remove.layers.length;
    if (empty) { st.quote = null; renderTotals(); return; }
    const r = await post(st.mode === 'kiosk' ? 'kioskQuote' : 'quote', { cart: payload });
    st.quote = r.ok ? r.data : null;
    if (!r.ok && r.err) $('#cart-msg').textContent = r.err;
    renderTotals();
  }, 250);

  function renderTotals() {
    const lines = st.order && st.mode === 'kiosk' ? st.order.lines : null;
    const total = lines ? st.order.total : (st.quote ? st.quote.total : estTotal());
    $('#cart-total').textContent = money(total);
    $('#tabs-sum').innerHTML = cartCount() ? `Seçimlerin: <b>${cartCount()}</b> · ${money(total)}` : '';
    renderCartButtons();
  }

  function orderStatusText(o) {
    if (o.status === 'pending') return ['Onay bekleniyor', 'Siparişin stüdyodaki sanatçılara iletildi. Sanatçı onaylayınca haber vereceğiz.'];
    if (o.status === 'accepted') return ['Onaylandı', `${o.artistName || 'Sanatçı'} siparişini aldı. Stüdyoda kal; hazır olunca seni koltuğa alacak.`];
    return ['Dövme sürüyor', 'Koltuğa geçildi, iş devam ediyor.'];
  }

  function renderOrderCard() {
    const card = $('#order-card');
    if (st.mode !== 'kiosk' || !st.order) { card.classList.add('hidden'); return; }
    const [t, s] = orderStatusText(st.order);
    card.classList.remove('hidden');
    card.innerHTML = `<div class="oc-t">${esc(t)}</div><div class="oc-s">${esc(s)}</div>` +
      (st.order.status !== 'working' ? '<button class="btn sm" id="oc-cancel">Siparişi iptal et</button>' : '');
    const c = $('#oc-cancel');
    if (c) c.addEventListener('click', async () => {
      const r = await post('kioskCancel');
      if (r.ok) { st.order = null; toast('Siparişin iptal edildi.', 'success'); renderCart(); renderCatalog(); } else if (r.err) toast(r.err, 'error');
    });
  }

  const lineZone = (l) => st.cfg.zones[l.z] || l.z || '';
  function lineName(l) {
    const nm = st.byId[l.id] ? st.byId[l.id].name : (l.n || '');
    if (l.k === 'add') return nm;
    if (l.k === 'ink') return l.name ? 'Özel tasarım: ' + l.name : 'Özel tasarım';
    if (l.k === 'rmc') return 'Lazer silme: ' + nm;
    if (l.k === 'rml') return 'Lazer silme: ' + (l.name || 'özel tasarım');
    return 'Lazer silme: özel tasarım';
  }

  function opLabel(p) { return `%${p} · ${layersOf(p)} kat`; }

  function renderCart() {
    renderOrderCard();
    const el = $('#cart-lines');
    const ro = st.mode === 'kiosk' && st.order;
    const rows = [];
    if (ro) {
      st.order.lines.forEach((l) => {
        rows.push(`<div class="cl ${l.k.startsWith('rm') ? 'rm' : ''}"><div class="cl-top">
          <div class="cl-name">${esc(lineName(l))}<small>${esc(lineZone(l))}${l.k === 'add' ? ' · ' + opLabel(l.p || percentOf(l.o)) : ''}${l.h ? ' · henna' : ''}</small></div>
          <div class="cl-price">${money(l.price)}</div></div></div>`);
      });
    } else {
      for (const a of st.cart.add.values()) {
        const it = st.byId[a.id];
        if (!it) continue;
        rows.push(`<div class="cl" data-add="${a.id}">
          <div class="cl-top">
            ${st.thumbs.has(it.id) ? `<span class="cl-pic">${thumb(it.id)}</span>` : ''}
            <div class="cl-name">${esc(it.name)}<small>${esc(st.cfg.zones[it.z])} · ${esc(collName(it.c))}</small></div>
            <div class="cl-price">${money(estPrice(it, a.p, a.h))}</div>
            <button class="cl-x" data-x="add:${a.id}" title="Kaldır">✕</button>
          </div>
          <div class="cl-op"><input type="range" min="5" max="100" step="5" value="${a.p}" data-p="${a.id}"><output>${opLabel(a.p)}</output></div>
          ${st.cfg.henna ? `<div class="cl-opt"><label class="chk sm"><input type="checkbox" data-h="${a.id}" ${a.h ? 'checked' : ''}><span>Henna (${st.cfg.hennaDays} gün sonra silinir)</span></label></div>` : ''}
        </div>`);
      }
      for (const z of ZONES) {
        if (st.mode === 'artist' && st.inkSent[z] && !st.cart.inkOff[z]) {
          const h = st.cart.inkOpt[z] && st.cart.inkOpt[z].h;
          const al = (st.addonLayers && st.addonLayers[z]) || [];
          rows.push(`<div class="cl"><div class="cl-top">
            <div class="cl-name">${al.length ? 'Add-on: ' + esc(al.map((x) => x.name).join(', ')) : 'Özel tasarım'}<small>${esc(st.cfg.zones[z])}</small></div>
            <div class="cl-price">${money(Math.round(st.cfg.prices.Custom[z] * (h ? st.cfg.prices.HennaMultiplier : 1)) * (al.length || 1))}</div>
            <button class="cl-x" data-x="ink:${z}" title="Kaldır">✕</button></div>
            ${st.cfg.henna ? `<div class="cl-opt"><label class="chk sm"><input type="checkbox" data-hi="${z}" ${h ? 'checked' : ''}><span>Henna (${st.cfg.hennaDays} gün)</span></label></div>` : ''}
          </div>`);
        }
      }
      for (const id of st.cart.rmCat) {
        const it = st.byId[id];
        rows.push(`<div class="cl rm"><div class="cl-top"><div class="cl-name">Lazer silme: ${esc(it ? it.name : '#' + id)}<small>${esc(it ? st.cfg.zones[it.z] : '')}</small></div>
          <div class="cl-price">${money(st.cfg.prices.RemoveCatalog)}</div><button class="cl-x" data-x="rmc:${id}" title="Kaldır">✕</button></div></div>`);
      }
      for (const id of st.cart.rmLay) {
        const z = zoneOfLayer(id);
        const l = z && (st.owned.ink[z].layers || []).find((x) => x.id === id);
        rows.push(`<div class="cl rm"><div class="cl-top"><div class="cl-name">Lazer silme: ${esc(l ? l.name : 'özel tasarım')}<small>${esc(z ? st.cfg.zones[z] : '')}</small></div>
          <div class="cl-price">${money(st.cfg.prices.RemoveCustom)}</div><button class="cl-x" data-x="rml:${esc(id)}" title="Kaldır">✕</button></div></div>`);
      }
      for (const z of st.cart.rmInk) {
        rows.push(`<div class="cl rm"><div class="cl-top"><div class="cl-name">Lazer silme: özel tasarım<small>${esc(st.cfg.zones[z])}</small></div>
          <div class="cl-price">${money(st.cfg.prices.RemoveCustom)}</div><button class="cl-x" data-x="rmi:${z}" title="Kaldır">✕</button></div></div>`);
      }
    }
    const n = ro ? st.order.lines.length : rows.length;
    $('#cart-count').textContent = n ? n + ' kalem' : '';
    el.innerHTML = rows.length ? rows.join('') : '<div class="empty" style="padding:24px 8px">Henüz bir şey seçmedin. Soldan bölgeyi seç, katalogdan dövmeye dokun; üstünde canlı görünür.</div>';

    $$('#cart-lines [data-p]').forEach((r) => {
      r.addEventListener('input', () => {
        const a = st.cart.add.get(+r.dataset.p);
        if (!a) return;
        a.p = +r.value;
        const row = r.closest('.cl');
        row.querySelector('output').textContent = opLabel(a.p);
        const it = st.byId[a.id];
        row.querySelector('.cl-price').textContent = money(estPrice(it, a.p, a.h));
        sendCatalogPreview();
        renderTotals();
        refreshQuote();
      });
      r.addEventListener('change', () => renderCatalog());
    });
    $$('#cart-lines [data-h]').forEach((c) => c.addEventListener('change', () => {
      const a = st.cart.add.get(+c.dataset.h);
      if (a) { a.h = c.checked; renderCart(); refreshQuote(); renderCatalog(); }
    }));
    $$('#cart-lines [data-hi]').forEach((c) => c.addEventListener('change', () => {
      st.cart.inkOpt[c.dataset.hi] = { h: c.checked };
      renderCart(); refreshQuote();
    }));
    $$('#cart-lines [data-x]').forEach((b) => b.addEventListener('click', () => {
      const [k, key] = b.dataset.x.split(':');
      if (k === 'add') st.cart.add.delete(+key);
      if (k === 'ink') { st.cart.inkOff[key] = true; if (st.addonLayers) delete st.addonLayers[key]; }
      if (k === 'rmc') st.cart.rmCat.delete(+key);
      if (k === 'rmi') st.cart.rmInk.delete(key);
      if (k === 'rml') st.cart.rmLay.delete(b.dataset.x.slice(4));
      renderZones(); renderCatalog();
      if (st.tab === 'owned') renderOwned();
      cartChanged();
    }));
    UI.enhance($('#cart'));
    renderTotals();
  }

  function uploadsPending() { return Object.keys(st.pendingInk).length > 0; }

  function renderCartButtons() {
    const s = st.sessionState;
    const has = cartCount() > 0;
    const msg = $('#cart-msg');
    msg.textContent = '';
    const order = $('#btn-order'), propose = $('#btn-propose'), start = $('#btn-start');
    [order, propose, start].forEach((b) => b.classList.add('hidden'));
    if (st.mode === 'kiosk') {
      order.classList.remove('hidden');
      order.disabled = !has || !!st.order;
      order.textContent = 'Sipariş ver';
      msg.textContent = st.order ? '' : 'Ödeme dövme tamamlanınca alınır.';
    } else if (st.mode === 'artist') {
      const showPropose = s !== 'approved' && s !== 'working' && s !== 'seating';
      propose.classList.toggle('hidden', !showPropose);
      start.classList.toggle('hidden', s !== 'approved');
      propose.disabled = !has || uploadsPending();
      propose.textContent = s === 'offered' ? 'Teklifi yenile' : 'Teklif gönder';
      if (uploadsPending()) msg.textContent = 'Tasarım sunucuya yükleniyor…';
      else if (s === 'offered') msg.textContent = 'Müşteri onayı bekleniyor.';
      else if (s === 'approved') msg.textContent = 'Müşteri onayladı. Ödeme dövme tamamlanınca alınır.';
    }
  }

  $('#cart-adjust').addEventListener('input', (e) => {
    st.cart.adjust = +e.target.value;
    $('#cart-adjust-val').textContent = (st.cart.adjust > 0 ? '+' : '') + st.cart.adjust + '%';
    renderTotals();
    refreshQuote();
  });

  $('#btn-propose').addEventListener('click', () => {
    if (uploadsPending()) return;
    if (st.inkDirty && Object.keys(st.inkDirty).length) { flushInk(); return; }
    post('propose', { cart: cartPayload() });
  });
  $('#btn-start').addEventListener('click', () => post('start'));
  $('#btn-order').addEventListener('click', async () => {
    const b = $('#btn-order');
    b.disabled = true;
    const r = await post('kioskPlace', { cart: cartPayload() });
    if (r.ok) {
      st.order = r.order;
      st.cart = newCart();
      st.quote = null;
      post('previewCatalog', { list: [], hide: [] });
      toast('Siparişin iletildi.', 'success');
      renderZones(); renderCatalog(); renderCart();
    } else {
      b.disabled = false;
      if (r.err) toast(r.err, 'error');
    }
  });

  function renderState() {
    const names = { editing: 'Düzenleniyor', offered: 'Teklif bekliyor', approved: 'Onaylandı', seating: 'Koltuğa geçiliyor', working: 'İşleniyor' };
    const p = $('#w-state');
    p.textContent = st.mode === 'kiosk' ? '' : (names[st.sessionState] || st.sessionState);
    p.classList.toggle('on', st.sessionState === 'approved' || st.sessionState === 'working');
    renderCartButtons();
  }

  /* =========================================================
   * STUDIO PANEL (artist): orders, team, history, business
   * ========================================================= */
  const STATUS = { pending: 'Bekliyor', accepted: 'Üstlenildi', working: 'İşleniyor' };
  const TEAM_ST = { idle: 'Boşta', order: 'Sipariş aldı', session: 'Seansta', working: 'Dövme yapıyor' };
  let bdTab = 'orders';

  function whenText(ts) {
    const d = new Date(ts * 1000);
    const two = (n) => String(n).padStart(2, '0');
    return `${two(d.getDate())}.${two(d.getMonth() + 1)} ${two(d.getHours())}:${two(d.getMinutes())}`;
  }

  function applyTheme(cfg) {
    if (window.VT_applyLocale) window.VT_applyLocale(cfg && cfg.locale);
    const t = cfg && cfg.theme;
    if (t && t !== 'ox') document.documentElement.setAttribute('data-theme', t);
    else document.documentElement.removeAttribute('data-theme');
  }
  window.VT_applyTheme = applyTheme;
  // language / theme right away: HUD and invite messages do not carry the config
  post('nuiReady').then((r) => { if (r && r.cfg) applyTheme(r.cfg); });

  // tablet status bar clock
  function tickClock() {
    const d = new Date();
    const t = String(d.getHours()).padStart(2, '0') + ':' + String(d.getMinutes()).padStart(2, '0');
    document.querySelectorAll('.tb-time').forEach((el) => { el.textContent = t; });
  }
  // runs only while a panel (tablet / kiosk / management) is open; stops itself when all are hidden
  let clockTimer = null;
  function startClock() {
    tickClock();
    if (clockTimer) return;
    clockTimer = setInterval(() => {
      if (['win', 'kiosk', 'board'].every((id) => { const e = document.getElementById(id); return !e || e.classList.contains('hidden'); })) return stopClock();
      tickClock();
    }, 15000);
  }
  function stopClock() { clearInterval(clockTimer); clockTimer = null; }

  // Mini body by zone: copies the kiosk's body drawing. info: { zone: 'on' | 'done' }, active: the zone being worked now
  function miniBody(info, active) {
    const src = document.getElementById('body-svg');
    if (!src) return '';
    const groups = Array.from(src.querySelectorAll('g.zone')).map((g) => {
      const z = g.dataset.z;
      return `<g class="mz ${(info[z] || '').split(' ').filter((x, i, a) => a.indexOf(x) === i).join(' ')} ${active === z ? 'act' : ''}" data-z="${z}">${g.innerHTML}</g>`;
    }).join('');
    return `<svg class="mini-body" viewBox="0 0 220 420" aria-hidden="true">${groups}</svg>`;
  }

  function orderRow(o, me) {
    const b = st.board;
    const mine = o.artist === me;
    const g = b.grade || {};
    const hasRm = o.lines.some((l) => l.k === 'rmc' || l.k === 'rmi' || l.k === 'rml');
    const lines = o.lines.map((l) => {
      const nm = st.byId[l.id] ? st.byId[l.id].name : (l.n || '');
      const label = l.k === 'add' ? `${nm} · %${l.p || percentOf(l.o)}` : l.k === 'ink' ? (l.name ? 'Özel görsel: ' + l.name : 'Özel görsel') : l.k === 'rmc' ? 'Lazer silme: ' + nm : l.k === 'rml' ? 'Lazer silme: ' + (l.name || 'özel tasarım') : 'Lazer silme: özel tasarım';
      const view = l.k === 'ink' ? `<button type="button" class="od-ink" data-ink="${o.id}:${l.z}">Görseli gör</button>` : '';
      return `<div><span>${esc(label)} <span class="muted">· ${esc(st.cfg.zones[l.z] || '')}</span>${view}</span><span>${money(l.price)}</span></div>`;
    }).join('');
    const here = b.here && b.here.id === o.studio;
    let act = '';
    if (o.status === 'pending') {
      const hasInk = o.lines.some((l) => l.k === 'ink');
      const blocked = (hasRm && g.removal === false) || (hasInk && g.custom === false);
      act = `<button class="btn quiet danger sm" data-bd="boardDecline:${o.id}">Reddet</button>` +
        (blocked ? `<span class="od-why">${hasInk && g.custom === false ? 'Özel görsel içeriyor' : 'Silme içeriyor'}, rütben yetmiyor</span>` :
          here ? `<button class="btn primary sm" data-bd="boardAccept:${o.id}">Siparişi al</button>` : `<span class="od-why">Bu stüdyoda değilsin</span>`);
    } else if (o.status === 'accepted' && mine) {
      act = `<button class="btn quiet sm" data-bd="boardRelease:${o.id}">Bırak</button><button class="btn quiet danger sm" data-bd="boardDecline:${o.id}">İptal</button><button class="btn primary sm" data-bd="boardStart:${o.id}">Dövmeye başla</button>`;
    }
    const stText = o.status === 'pending' ? `Sırada ${o.queue || ''}` : `${STATUS[o.status]}${o.artistName ? ' · ' + esc(o.artistName) : ''}`;
    const mins = Math.max(0, Math.round((Date.now() / 1000 - o.at) / 60));
    const age = mins < 60 ? `${mins} dk` : `${Math.floor(mins / 60)} sa`;
    const zoneInfo = {};
    o.lines.forEach((l) => { if (l.z) zoneInfo[l.z] = (zoneInfo[l.z] ? zoneInfo[l.z] + ' ' : '') + (l.k === 'ink' ? 'on ink' : 'on'); });
    return `<div class="od ${mine ? 'mine' : ''}"><div class="od-fig" title="İşlenecek bölgeler">${miniBody(zoneInfo)}</div><div class="od-main">
      <div class="od-top"><span class="od-no">#${o.id}</span>
        <span class="od-who">${esc(o.customerName)}<small>${esc(String(o.studioLabel || '').replace('Velthir Ink - ', ''))} · ${age}</small></span>
        <span class="od-total">${money(o.total)}</span><span class="od-st ${o.status}">${stText}</span></div>
      <div class="od-lines">${lines}</div>
      ${act ? `<div class="od-act">${act}</div>` : ''}
    </div></div>`;
  }

  function renderBoardHead() {
    const b = st.board;
    const g = b.grade || {};
    $('#bd-sub').textContent = `${g.label || 'Sanatçı'} · komisyon %${g.commission != null ? g.commission : '-'}${b.here ? ' · ' + String(b.here.label || '').replace('Velthir Ink - ', '') : ' · stüdyo dışında'}`;
    const stats = [`<div><span>Bugünkü işlerin</span><b>${b.today ? b.today.n : 0}</b></div>`,
      `<div><span>Bugünkü ciron</span><b>${money(b.today ? b.today.total : 0)}</b></div>`,
      `<div><span>Kazancın (tahmini)</span><b>${money(b.today ? b.today.total * (g.commission || 0) / 100 : 0)}</b></div>`];
    $('#bd-stats').innerHTML = stats.join('');
    const pending = (b.orders || []).filter((o) => o.status === 'pending').length;
    $('#bd-badge').textContent = pending || '';
    $('#bd-boss-tab').classList.toggle('hidden', !b.boss);
    $('#bd-designs-tab').classList.toggle('hidden', !(st.cfg && st.cfg.customInk && (b.grade || {}).custom !== false));
    $$('#bd-tabs [data-bt]').forEach((x) => x.classList.toggle('active', x.dataset.bt === bdTab));
  }

  function bodyOrders(b) {
    const orders = b.orders || [];
    const pending = orders.filter((o) => o.status === 'pending');
    const mine = orders.filter((o) => o.status !== 'pending' && o.artist === b.me);
    const others = orders.filter((o) => o.status !== 'pending' && o.artist !== b.me);
    let html = `<div class="bd-h">Yeni siparişler <span>${pending.length}</span></div>`;
    html += pending.length ? pending.map((o) => orderRow(o, b.me)).join('') : '<div class="empty">Bekleyen sipariş yok. Müşteriler stüdyodaki katalogdan sipariş verir.</div>';
    html += `<div class="bd-h">Üstlendiklerin <span>${mine.length}</span></div>`;
    html += mine.length ? mine.map((o) => orderRow(o, b.me)).join('') : '<div class="empty">Üstlendiğin sipariş yok.</div>';
    if (others.length) html += `<div class="bd-h">Diğer sanatçılar <span>${others.length}</span></div>` + others.map((o) => orderRow(o, b.me)).join('');
    return html;
  }

  function bodyTeam(b) {
    const team = b.team || [];
    if (!team.length) return '<div class="empty">Çevrimiçi sanatçı yok.</div>';
    return `<div class="bd-h">Çevrimiçi ekip <span>${team.length}</span></div>` + team.map((t) => `
      <div class="tm ${t.id === b.me ? 'me' : ''}">
        <span class="tm-name">${esc(t.name)}<small>${esc(t.gradeLabel)} · %${t.commission}</small></span>
        <span class="tm-where">${t.studio ? esc(String(t.studio).replace('Velthir Ink - ', '')) : 'Stüdyo dışında'}</span>
        <span class="tm-st ${t.status}">${TEAM_ST[t.status] || ''}</span>
      </div>`).join('');
  }

  // job history: own jobs; the studio manager can switch to all jobs of the studio. A row opens its details.
  let histScope = 'mine';
  const histOpen = new Set();
  const histImg = {};          // atlas id -> data url | false
  function parseDetail(x) {
    if (x._d !== undefined) return x._d;
    try { x._d = x.detail ? JSON.parse(x.detail) : null; } catch (e) { x._d = null; }
    return x._d;
  }
  function histLine(x, l) {
    const zone = esc((st.cfg.zones && st.cfg.zones[l.z]) || l.z || '');
    const price = `<span class="hl-p">${money(l.price || 0)}</span>`;
    if (l.k === 'add' || l.k === 'rmc') {
      const it = st.byId[l.id];
      const pic = thumbSet && thumbSet.has(+l.id) ? `<img src="thumbs/${l.id}.webp" alt="">` : `<i>No. ${l.id}</i>`;
      const tag = l.k === 'rmc' ? '<em class="hl-rm">Lazerle silindi</em>' : `${l.p ? `<em>%${l.p}</em>` : ''}${l.h ? '<em>Henna</em>' : ''}`;
      return `<div class="hl"><span class="hl-pic">${pic}</span><span class="hl-t"><b>${esc(it ? it.name : 'No. ' + l.id)}</b><small>${zone}</small>${tag}</span>${price}</div>`;
    }
    if (l.k === 'ink') {
      const imgs = (l.ink || []).map((i) => {
        const v = histImg[i.id];
        const inner = v ? `<img src="${v}" alt="">` : v === false ? '<i>Silinmiş</i>' : '<i>…</i>';
        return `<span class="hl-pic ink" data-hlog="${x.id}" data-hid="${esc(i.id)}" title="${esc(i.name || '')}">${inner}</span>`;
      }).join('');
      return `<div class="hl">${imgs || '<span class="hl-pic"><i>—</i></span>'}<span class="hl-t"><b>${l.name ? esc(l.name) : 'Özel tasarım'}</b><small>${zone}</small>${l.h ? '<em>Henna</em>' : ''}</span>${price}</div>`;
    }
    const what = l.k === 'rml' ? (l.name ? esc(l.name) : 'Özel tasarım') : 'Özel tasarım';
    return `<div class="hl"><span class="hl-pic"><i>—</i></span><span class="hl-t"><b>${what}</b><small>${zone}</small><em class="hl-rm">Lazerle silindi</em></span>${price}</div>`;
  }
  function bodyHistory(b) {
    const studioRows = b.studioHistory;
    if (histScope === 'studio' && !studioRows) histScope = 'mine';
    const h = (histScope === 'studio' ? studioRows : b.history) || [];
    let html = '';
    if (studioRows) {
      html += `<div class="seg hist-seg"><button data-hs="mine" class="${histScope === 'mine' ? 'active' : ''}">Benim işlerim</button><button data-hs="studio" class="${histScope === 'studio' ? 'active' : ''}">Stüdyonun işleri</button></div>`;
    }
    html += `<div class="bd-h">${histScope === 'studio' ? 'Stüdyonun son işleri' : 'Son işlerin'} <span>${h.length}</span></div>`;
    html += h.length ? h.map((x) => {
      const d = parseDetail(x);
      const first = String(x.items || '').split('\n')[0];
      const more = String(x.items || '').split('\n').length - 1;
      const who = d ? `<b>${esc(d.c || '?')}</b>${histScope === 'studio' ? `<small class="hist-by">${d.a ? esc(d.a) : 'Self servis'}</small>` : ''}` : '';
      const n = d && d.l ? d.l.length : 0;
      const sum = d ? `${n} kalem` : `${esc(first)}${more > 0 ? ` +${more} kalem` : ''}`;
      const open = d && histOpen.has(x.id);
      let row = `<div class="hist ${d ? 'has-d' : ''} ${open ? 'open' : ''}" data-hist="${x.id}"><span class="when">${whenText(x.created_at)}</span><span class="what">${who}<span class="muted">${sum}</span></span><span class="amt">${money(x.total)}</span></div>`;
      if (open) {
        row += `<div class="hist-d">
          <div class="hd-meta"><span><small>Müşteri</small>${esc(d.c || '?')}</span><span><small>Sanatçı</small>${d.a ? esc(d.a) : 'Self servis'}</span>${d.s ? `<span><small>Stüdyo</small>${esc(String(d.s).replace('Velthir Ink - ', ''))}</span>` : ''}${d.cm ? `<span><small>Komisyon</small>${money(d.cm)}</span>` : ''}</div>
          ${(d.l || []).map((l) => histLine(x, l)).join('')}
        </div>`;
      }
      return row;
    }).join('') : '<div class="empty">Henüz iş yok.</div>';
    return html;
  }
  function bindHistory() {
    if (thumbSet === null) {
      thumbSet = new Set();
      fetch('thumbs.json?' + Date.now()).then((x) => x.json()).then((l) => { if (Array.isArray(l)) thumbSet = new Set(l.map(Number)); renderBoard(); }).catch(() => {});
    }
    $$('#bd-body [data-hs]').forEach((btn) => btn.addEventListener('click', () => { histScope = btn.dataset.hs; renderBoard(); }));
    $$('#bd-body .hist.has-d').forEach((row) => row.addEventListener('click', () => {
      const id = +row.dataset.hist;
      if (histOpen.has(id)) histOpen.delete(id); else histOpen.add(id);
      renderBoard();
    }));
    $$('#bd-body .hl-pic.ink').forEach((el) => {
      const id = el.dataset.hid;
      if (histImg[id] === undefined) {
        histImg[id] = null;
        post('historyInk', { log: +el.dataset.hlog, id }).then((r) => {
          histImg[id] = r.ok && r.data ? r.data : false;
          if (bdTab === 'history') renderBoard();
        });
      }
      if (histImg[id]) el.addEventListener('click', () => {
        $('#iv-img').src = histImg[id];
        $('#iv-cap').textContent = el.title || '';
        $('#ink-view').classList.remove('hidden');
      });
    });
  }

  function bodyBoss(b) {
    const bo = b.boss;
    if (!bo) return '';
    const sd = bo.studio;
    let html = '';
    if (sd) { sd.today = sd.today || { n: 0, total: 0 }; sd.week = sd.week || { n: 0, total: 0 }; }
    if (!sd) return '<div class="empty">İşletme ayarları için bir stüdyonun içinde olmalısın.</div>';
    html += `<div class="bd-h">${esc(sd.label)}</div>`;
    html += `<div class="kpi">
      <div><span>Bugün</span><b>${sd.today.n} iş · ${money(sd.today.total)}</b></div>
      <div><span>Son 7 gün</span><b>${sd.week.n} iş · ${money(sd.week.total)}</b></div>
      <div><span>Tüm stüdyolar bugün</span><b>${money(bo.all ? bo.all.total : 0)}</b></div>
    </div>`;
    const ex = 1000;
    html += `<div class="bd-h">Fiyat marjı</div>
      <div class="boss-card">
        <p class="muted">${bo.owned ? 'Katalog, özel tasarım ve silme fiyatlarına bu stüdyoda uygulanır. Kalan pay stüdyo kasasına, komisyon sanatçıya gider.' : 'Katalog, özel tasarım ve silme fiyatlarına bu stüdyoda uygulanır. Kalan pay şirket kasasına, komisyon sanatçıya gider.'}</p>
        <div class="mg-row"><input type="range" id="mg" min="${bo.minMargin}" max="${bo.maxMargin}" step="1" value="${bo.margin}"><output id="mg-out">%${bo.margin}</output></div>
        <div class="mg-ex" id="mg-ex"></div>
        <div class="row" style="justify-content:flex-end"><button class="btn primary sm" id="mg-save">Kaydet</button></div>
      </div>`;
    if (bo.cashEnabled) {
      html += `<div class="bd-h">${bo.owned ? 'Stüdyo kasası' : 'Şirket kasası'}</div>
        <div class="boss-card">
          <div class="cash-bal"><span class="muted">Bakiye</span><b id="cash-bal">${bo.cash == null ? 'bilinmiyor' : money(bo.cash)}</b></div>
          <div class="cash-row"><input type="text" id="cash-amt" inputmode="numeric" placeholder="Tutar">
            <button class="btn sm" id="cash-dep">Yatır</button><button class="btn sm" id="cash-wd">Çek</button></div>
        </div>`;
    }
    if (bo.owned) html += bodyOwned(bo.owned);
    return html;
  }

  // owned studios (Config.Business.Access = 'job_owner' / 'owner'): staff + sell
  function bodyOwned(o) {
    const staff = o.staff || [];
    let html = `<div class="bd-h">Ekip yönetimi <span>${staff.length} / ${o.maxStaff}</span></div><div class="boss-card">`;
    html += staff.length ? staff.map((s) => `
      <div class="st-row" data-key="${esc(s.key)}">
        <span class="st-name">${esc(s.name)}<small>${s.online ? 'Çevrimiçi' : 'Çevrimdışı'}</small></span>
        <span class="st-com"><input type="number" min="0" max="${o.maxCommission}" step="1" value="${s.commission}">%</span>
        <button class="btn sm" data-act="save">Kaydet</button>
        <button class="btn quiet danger sm" data-act="fire">Kov</button>
      </div>`).join('') : '<p class="muted">Henüz çalışan yok.</p>';
    html += `<div class="cash-row st-hire"><input type="text" id="st-id" inputmode="numeric" placeholder="Oyuncu ID">
        <button class="btn sm" id="st-hire">İşe al</button></div>
      <p class="muted">İşe alacağın oyuncu yanında durmalı.</p></div>`;
    html += `<div class="bd-h">Stüdyoyu sat</div>
      <div class="boss-card">
        <div class="cash-bal"><span class="muted">Geri ödeme</span><b>${money(o.sellFor)}</b></div>
        <p class="muted">Satınca stüdyo boşa çıkar, ekip dağılır. Kasadaki para da bankana yatar.</p>
        <div class="row" style="justify-content:flex-end"><button class="btn danger sm" id="st-sell">Stüdyoyu sat</button></div>
      </div>`;
    return html;
  }

  function bindOwned() {
    if (!$('#st-hire')) return;
    const done = (r, msg) => {
      if (r.ok) { if (msg) toast(msg, 'success'); refreshBoard(); } else if (r.err) toast(r.err, 'error');
    };
    $('#st-hire').addEventListener('click', async () => {
      const id = parseInt(String($('#st-id').value).replace(/\D/g, ''), 10) || 0;
      if (id <= 0) return toast('Oyuncu ID gir.', 'error');
      const r = await post('bossHire', { target: id });
      done(r, r.data);
    });
    $$('#bd-body .st-row').forEach((row) => {
      const key = row.dataset.key;
      row.querySelector('[data-act=save]').addEventListener('click', async () => {
        const r = await post('bossCommission', { key, value: +row.querySelector('input').value });
        if (r.ok) toast('Komisyon kaydedildi.', 'success'); else if (r.err) toast(r.err, 'error');
      });
      row.querySelector('[data-act=fire]').addEventListener('click', async () => {
        const r = await post('bossFire', { key });
        done(r, r.data);
      });
    });
    let arm = 0;
    $('#st-sell').addEventListener('click', async (e) => {
      if (Date.now() - arm > 4000) { arm = Date.now(); e.currentTarget.textContent = 'Onaylamak için tekrar bas'; return; }
      arm = 0;
      const r = await post('bossSell');
      if (r.ok) { bdTab = 'orders'; refreshBoard(); } else if (r.err) toast(r.err, 'error');
    });
  }

  function bindBoss() {
    const mg = $('#mg');
    if (!mg) return;
    const ex = () => {
      const m = +mg.value;
      const base = 1000;
      const np = Math.round(base * (1 + m / 100));
      $('#mg-out').textContent = `%${m}`;
      $('#mg-ex').innerHTML = `<span>Örnek: ${money(base)} → <b>${money(np)}</b></span><span>${m >= 0 ? 'Fark' : 'İndirim'}: ${money(Math.abs(np - base))}</span>`;
    };
    mg.addEventListener('input', ex);
    ex();
    UI.enhance($('#bd-body'));
    $('#mg-save').addEventListener('click', async () => {
      const r = await post('bossMargin', { value: +mg.value });
      if (r.ok) { st.board.boss.margin = r.data; } else if (r.err) toast(r.err, 'error');
    });
    const cash = async (op) => {
      const amt = parseInt(String($('#cash-amt').value).replace(/\D/g, ''), 10) || 0;
      if (amt <= 0) return toast('Tutar gir.', 'error');
      const r = await post('bossCash', { op, amount: amt });
      if (r.ok) { $('#cash-bal').textContent = r.data == null ? 'bilinmiyor' : money(r.data); $('#cash-amt').value = ''; toast(op === 'withdraw' ? 'Kasadan çekildi.' : 'Kasaya yatırıldı.', 'success'); }
      else if (r.err) toast(r.err, 'error');
    };
    if ($('#cash-dep')) {
      $('#cash-dep').addEventListener('click', () => cash('deposit'));
      $('#cash-wd').addEventListener('click', () => cash('withdraw'));
    }
    bindOwned();
  }

  // Management screen (/tattoo): the artist's own designs. Ones added here show up for customers at the kiosk as the artist-designs
  // option; they can also be applied directly in a face-to-face session.
  function bodyDesigns() {
    return `<div class="bd-h">Tasarımlarım <span>${(st.addons || []).length}</span></div>
      <p class="owned-note">Resim bağlantısından bölgeye uyumlu bir dövme tasarımı hazırla. Kaydettiğin tasarımlar müşterilere kioskta <b>Dövmeci tasarımları</b> olarak görünür; müşteri seçer, sipariş verir, sen uygularsın.</p>
      <div class="ad-new"><span class="ad-new-t">Yeni tasarım · bölge seç</span><div class="ad-zones" id="bd-ad-zones"></div></div>
      <div class="ad-list" id="bd-ad-list"></div>`;
  }

  function bindDesigns() {
    if (st.addons === undefined || st.addons === null) { loadAddons(); }
    renderAddonsInto($('#bd-ad-zones'), $('#bd-ad-list'), false, 'board');
  }

  function renderBoard() {
    const b = st.board;
    if (!b) return;
    if (bdTab === 'boss' && !b.boss) bdTab = 'orders';
    renderBoardHead();
    const body = $('#bd-body');
    const top = body.scrollTop;
    body.innerHTML = bdTab === 'team' ? bodyTeam(b) : bdTab === 'history' ? bodyHistory(b) : bdTab === 'boss' ? bodyBoss(b) : bdTab === 'designs' ? bodyDesigns() : bodyOrders(b);
    body.scrollTop = top;
    if (bdTab === 'boss') bindBoss();
    if (bdTab === 'designs') bindDesigns();
    if (bdTab === 'history') bindHistory();
    $$('#bd-body [data-ink]').forEach((btn) => btn.addEventListener('click', async () => {
      const [id, zone] = btn.dataset.ink.split(':');
      btn.disabled = true;
      const r = await post('boardInk', { id: +id, zone });
      btn.disabled = false;
      if (!r.ok || !r.data) return toast(r.err || 'Görsel açılamadı.', 'error');
      $('#iv-img').src = r.data;
      $('#iv-cap').textContent = `Sipariş #${id} · ${st.cfg.zones[zone] || zone}. Uygun değilse siparişi reddedebilirsin.`;
      $('#ink-view').classList.remove('hidden');
    }));
    $$('#bd-body [data-bd]').forEach((btn) => btn.addEventListener('click', async () => {
      const [name, id] = btn.dataset.bd.split(':');
      btn.disabled = true;
      const r = await post(name, { id: +id });
      if (!r.ok && r.err) toast(r.err, 'error');
      if (name !== 'boardStart') refreshBoard();
    }));
  }

  async function refreshBoard() {
    const f = await post('boardRefresh');
    if (f.ok && f.data) { st.board = f.data; renderBoard(); }
  }

  $$('#bd-tabs [data-bt]').forEach((x) => x.addEventListener('click', () => {
    bdTab = x.dataset.bt;
    if (bdTab === 'team' || bdTab === 'boss') refreshBoard();
    renderBoard();
  }));

  function openBoard(msg) {
    st.cfg = msg.cfg;
    applyTheme(msg.cfg);
    setCatalog(msg.catalog);
    st.board = msg.data;
    $('#board').classList.remove('hidden');
    $('#stage').classList.add('hidden');
    startClock();
    renderBoard();
  }
  function closeBoard() {
    $('#board').classList.add('hidden');
    st.board = null;
  }
  $('#bd-close').addEventListener('click', () => { closeBoard(); post('boardClose'); });
  $('#bd-new').addEventListener('click', async () => {
    const r = await post('boardNew');
    if (!r.ok || !r.list) return;
    showPicker(r.list);
  });

  /* =========================================================
   * WORK PANEL (round-by-round minigame)
   * ========================================================= */
  let work = null;       // { total, lines, plan, done, round }
  let game = null;       // running minigame
  let nextTimer = null;
  let pendingRound = null;   // round that arrived before 'work' (out-of-order delivery)
  let thumbSet = null;       // ids that have catalog preview images

  function showWorkWin(prep) {
    $('#workwin').classList.remove('hidden');
    $('#prep').classList.toggle('hidden', !prep);
    $('#work').classList.toggle('hidden', prep);
    $('#stage').classList.remove('hidden');
  }

  function renderSteps() {
    if (!work) return;
    $('#work-steps').innerHTML = work.lines.map((l, i) => {
      const info = work.plan[i] || { first: 1, rounds: 0 };
      const d = clamp(work.done - (info.first - 1), 0, info.rounds);
      const cls = d >= info.rounds ? 'done' : (work.round && work.round.line === i + 1 ? 'cur' : '');
      return `<div class="step ${cls}"><span>${esc(lineName(l))} · ${esc(lineZone(l))}</span><span>${d >= info.rounds ? 'tamam' : d + ' / ' + info.rounds}</span></div>`;
    }).join('');
    // body by zone: zones to be worked, finished ones green, the current one highlighted
    const zoneInfo = {};
    const zoneLeft = {};
    work.lines.forEach((l, i) => {
      if (!l.z) return;
      const info = work.plan[i] || { first: 1, rounds: 0 };
      const d = clamp(work.done - (info.first - 1), 0, info.rounds);
      zoneInfo[l.z] = zoneInfo[l.z] || 'done';
      if (d < info.rounds) { zoneInfo[l.z] = 'on'; zoneLeft[l.z] = (zoneLeft[l.z] || 0) + (info.rounds - d); }
    });
    const act = work.round ? work.round.zone : null;
    const left = Object.keys(zoneLeft).length;
    $('#work-body').innerHTML = `${miniBody(zoneInfo, act)}<div class="wb-txt"><b>${esc(act && st.cfg ? st.cfg.zones[act] || '' : 'Hazırlanıyor')}</b>` +
      `<small>${work.round ? `tur ${work.round.n}/${work.round.of}` : ''}${left ? ` · ${left} bölge kaldı` : ''}</small></div>`;
    $('#work-count').textContent = `${work.done} / ${work.total} tur`;
    $('#work-bar').style.width = (work.total ? (work.done / work.total) * 100 : 0) + '%';
  }

  function startWorkUI(msg) {
    stopGame();
    work = { total: msg.total, lines: msg.lines || [], plan: msg.plan || [], done: 0, round: null };
    showWorkWin(false);
    $('#work-line').textContent = '—';
    $('#work-sub').textContent = 'Koltuktasın, ilk tur birazdan.';
    $('#game-msg').textContent = 'Hazırlanıyor…';
    renderSteps();
    if (thumbSet === null) {
      thumbSet = new Set();
      fetch('thumbs.json?' + Date.now()).then((x) => x.json()).then((l) => { if (Array.isArray(l)) thumbSet = new Set(l.map(Number)); }).catch(() => {});
    }
    if (pendingRound) { const r = pendingRound; pendingRound = null; onRound(r); }
  }

  function onRound(r) {
    if (!work) { pendingRound = r; return; }
    work.round = r;
    const l = work.lines[r.line - 1];
    $('#work-line').textContent = `${l ? lineName(l) : ''} · tur ${r.n}/${r.of}`;
    $('#work-sub').textContent = `${st.cfg ? st.cfg.zones[r.zone] || '' : ''} bölgesi`;
    renderSteps();
    clearTimeout(nextTimer);
    $('#game-msg').className = 'game-msg';
    $('#game-msg').textContent = 'Hazırlan…';
    stopGame();
    nextTimer = setTimeout(() => runRound(r), 900);
  }

  function stopGame() {
    clearTimeout(nextTimer);
    if (game && game.stop) game.stop();
    game = null;
    $('#dial').classList.add('hidden');
    $('#steady').classList.add('hidden');
    $('#trace').classList.add('hidden');
    $('#game-stats').classList.add('hidden');
  }

  function roundDone(success) {
    stopGame();
    const m = $('#game-msg');
    m.className = 'game-msg ' + (success ? 'ok' : 'err');
    m.textContent = success ? 'Tur tamamlandı' : 'Elin titredi, tekrar dene';
    post('step', { success });
  }

  function runRound(r) {
    if (!work || work.round !== r) return;
    $('#game-msg').className = 'game-msg';
    if (r.minigame === false) {
      $('#game-msg').textContent = 'Dövme işleniyor…';
      nextTimer = setTimeout(() => roundDone(true), 3300);
      return;
    }
    const hard = 1 + (r.of - 1) * 0.08;
    const l = work.lines[r.line - 1];
    window.VTBuzzMute = !!(l && /^rm/.test(l.k));       // removal round: laser, no sound
    if (st.cfg && st.cfg.trace !== false && l && (l.k === 'add' || l.k === 'ink') && window.VTTrace) {
      game = traceGame(r, hard, l);
      return;
    }
    const kind = r.index % 2 === 1 ? 'dial' : 'steady';
    game = kind === 'dial' ? dialGame(r, hard) : steadyGame(r, hard);
  }

  /* ---- ---- drawing: trace the selected tattoo's outline with the needle ---- ---- */
  function traceGame(r, hard, l) {
    const g = { alive: true, inner: null, stop() { this.alive = false; if (this.inner) this.inner.stop(); } };
    $('#trace').classList.remove('hidden');
    $('#game-stats').classList.remove('hidden');
    $('#game-msg').textContent = 'Basılı tutup işaretli noktadan başla, çizgiyi izle';
    $('#trace-bar').style.width = '0%';
    const image = l.k === 'ink' ? r.img : (thumbSet && thumbSet.has(+l.id) ? `thumbs/${l.id}.webp` : null);
    let seed = l.k === 'add' ? +l.id : 7;
    if (l.k === 'ink') for (const ch of String(r.zone || '')) seed = (seed * 31 + ch.charCodeAt(0)) >>> 0;
    VTTrace.start({
      canvas: $('#trace-canvas'),
      image,
      seed,
      part: [(r.n - 1) / r.of, r.n / r.of],
      tol: Math.max(11, 18 - (hard - 1) * 16),
      maxMiss: r.misses || 3,
      timeLimit: 55,
      onProgress: (p, m, mm) => {
        $('#trace-bar').style.width = Math.round(p * 100) + '%';
        $('#game-hits').textContent = `Çizgi %${Math.round(p * 100)}`;
        $('#game-miss').textContent = `Hata ${m}/${mm}`;
      },
      onDone: (ok) => { if (g.alive) { g.alive = false; roundDone(ok); } },
    }).then((inner) => {
      if (!g.alive) { inner.stop(); return; }
      g.inner = inner;
    }).catch(() => { if (g.alive) { g.alive = false; roundDone(true); } });
    return g;
  }

  /* ---- ---- needle rhythm ---- ---- */
  function arcPath(a0, a1) {
    const rr = 80, cx = 100, cy = 100;
    const p = (a) => [cx + rr * Math.sin((a * Math.PI) / 180), cy - rr * Math.cos((a * Math.PI) / 180)];
    const [x0, y0] = p(a0), [x1, y1] = p(a1);
    return `M ${x0} ${y0} A ${rr} ${rr} 0 ${a1 - a0 > 180 ? 1 : 0} 1 ${x1} ${y1}`;
  }

  function dialGame(r, hard) {
    const g = { hits: 0, need: r.hits || 3, misses: 0, maxMiss: r.misses || 3, angle: 0, speed: 190 * hard, width: Math.max(30, 50 - (hard - 1) * 40), raf: 0, last: 0, target: [0, 0], alive: true };
    const dial = $('#dial');
    dial.classList.remove('hidden');
    $('#game-stats').classList.remove('hidden');
    $('#game-msg').textContent = 'İbre renkli yaydayken SPACE ya da tıkla';
    const newTarget = () => {
      const a0 = Math.random() * (360 - g.width);
      g.target = [a0, a0 + g.width];
      $('#dial-arc').setAttribute('d', arcPath(a0, a0 + g.width));
    };
    const stats = () => {
      $('#game-hits').textContent = `İsabet ${g.hits}/${g.need}`;
      $('#game-miss').textContent = `Hata ${g.misses}/${g.maxMiss}`;
    };
    g.press = () => {
      if (!g.alive) return;
      const ok = g.angle >= g.target[0] && g.angle <= g.target[1];
      dial.classList.remove('hit', 'miss');
      void dial.getBBox();
      dial.classList.add(ok ? 'hit' : 'miss');
      if (window.VTBuzz) window.VTBuzz.contact(ok);
      if (ok) {
        g.hits++; g.speed += 22;
        if (g.hits >= g.need) { g.alive = false; roundDone(true); return; }
        newTarget();
      } else {
        g.misses++;
        if (g.misses > g.maxMiss) { g.alive = false; roundDone(false); return; }
      }
      stats();
    };
    g.stop = () => { g.alive = false; cancelAnimationFrame(g.raf); };
    const loop = (t) => {
      if (!g.alive) return;
      const dt = Math.min(0.1, (t - (g.last || t)) / 1000);
      g.last = t;
      g.angle = (g.angle + g.speed * dt) % 360;
      $('#dial-needle').setAttribute('x2', 100 + 76 * Math.sin((g.angle * Math.PI) / 180));
      $('#dial-needle').setAttribute('y2', 100 - 76 * Math.cos((g.angle * Math.PI) / 180));
      g.raf = requestAnimationFrame(loop);
    };
    newTarget();
    stats();
    g.raf = requestAnimationFrame(loop);
    return g;
  }

  /* ---- ---- steady hand: follow the target ring with the cursor ---- ---- */
  function steadyGame(r, hard) {
    const lane = $('#steady-lane');
    const target = $('#steady-target');
    const cursor = $('#steady-cursor');
    const bar = $('#steady-bar');
    $('#steady').classList.remove('hidden');
    $('#game-msg').textContent = 'İmleci halkanın içinde tut';
    const g = { need: 3.2 + (r.of - 1) * 0.35, inside: 0, outside: 0, maxOut: 2.4 + (r.misses || 3) * 0.3, mx: -99, my: -99, t0: 0, last: 0, raf: 0, alive: true, ph: Math.random() * 6.28 };
    const rect = () => lane.getBoundingClientRect();
    const move = (e) => { const b = rect(); g.mx = e.clientX - b.left; g.my = e.clientY - b.top; };
    lane.addEventListener('mousemove', move);
    const leave = () => { g.mx = g.my = -99; };
    lane.addEventListener('mouseleave', leave);
    g.stop = () => {
      g.alive = false;
      cancelAnimationFrame(g.raf);
      lane.removeEventListener('mousemove', move);
      lane.removeEventListener('mouseleave', leave);
      cursor.style.left = '-20px';
    };
    const speed = 0.9 * hard;
    const loop = (t) => {
      if (!g.alive) return;
      if (!g.t0) { g.t0 = t; g.last = t; }
      const dt = Math.min(0.1, (t - g.last) / 1000);
      g.last = t;
      const el = (t - g.t0) / 1000;
      const b = rect();
      const rad = 31;
      const cx = b.width / 2 + Math.sin(el * speed * 1.3 + g.ph) * (b.width / 2 - rad - 6);
      const cy = b.height / 2 + Math.sin(el * speed * 1.9 + g.ph * 2) * (b.height / 2 - rad - 6);
      target.style.left = cx + 'px';
      target.style.top = cy + 'px';
      cursor.style.left = g.mx + 'px';
      cursor.style.top = g.my + 'px';
      const inside = Math.hypot(g.mx - cx, g.my - cy) <= rad;
      target.classList.toggle('out', !inside);
      if (inside) g.inside += dt; else g.outside += dt;
      bar.style.width = clamp((g.inside / g.need) * 100, 0, 100) + '%';
      if (g.inside >= g.need) { g.alive = false; roundDone(true); return; }
      if (g.outside >= g.maxOut) { g.alive = false; roundDone(false); return; }
      g.raf = requestAnimationFrame(loop);
    };
    bar.style.width = '0%';
    g.raf = requestAnimationFrame(loop);
    return g;
  }

  $('#dial').addEventListener('mousedown', () => { if (game && game.press) game.press(); });
  $('#work-stop').addEventListener('click', () => {
    confirmModal('İşi bırak', 'İş yarıda kalır, ödeme alınmaz ve sipariş sıraya döner. Emin misin?', 'Bırak', () => post('endSession'));
  });

  /* =========================================================
   * MODALS
   * ========================================================= */
  let modalTimer = null;
  let modalKind = null;
  function openModal(html, kind) {
    clearInterval(modalTimer);
    modalKind = kind || null;
    $('#modal-card').innerHTML = html;
    $('#modal').classList.remove('hidden');
  }
  function closeModal() {
    clearInterval(modalTimer);
    modalKind = null;
    $('#modal').classList.add('hidden');
    $('#modal-card').innerHTML = '';
  }
  function countdown(secs, onEnd) {
    const bar = $('#modal-card .timer div');
    const t0 = Date.now();
    clearInterval(modalTimer);
    modalTimer = setInterval(() => {
      const left = 1 - (Date.now() - t0) / (secs * 1000);
      if (bar) bar.style.width = Math.max(0, left * 100) + '%';
      if (left <= 0) { clearInterval(modalTimer); onEnd(); }
    }, 100);
  }
  function confirmModal(title, text, okText, onOk) {
    openModal(`<h2>${esc(title)}</h2><p>${esc(text)}</p>
      <div class="modal-actions"><button class="btn quiet" data-a="no">Vazgeç</button><button class="btn primary" data-a="ok">${esc(okText)}</button></div>`, 'confirm');
    $('#modal-card [data-a=no]').onclick = closeModal;
    $('#modal-card [data-a=ok]').onclick = () => { closeModal(); onOk(); };
  }

  function showInvite(msg) {
    openModal(`<h2>Dövme seansı</h2>
      <p><b>${esc(msg.name)}</b> seninle yüz yüze bir dövme seansı başlatmak istiyor. Kabul edersen önizleme için soyunursun; ödeme ancak teklifi onaylayıp dövme bittiğinde alınır.</p>
      <div class="timer"><div></div></div>
      <div class="modal-actions"><button class="btn quiet" data-a="no">Reddet</button><button class="btn primary" data-a="ok">Kabul et</button></div>`, 'invite');
    const reply = (accept) => { closeModal(); post('inviteReply', { accept }); };
    $('#modal-card [data-a=no]').onclick = () => reply(false);
    $('#modal-card [data-a=ok]').onclick = () => reply(true);
    countdown(msg.timeout || 30, () => reply(false));
  }

  function showOffer(msg) {
    const o = msg.offer;
    const byId = {};
    (msg.catalog || []).forEach((it) => { byId[it.id] = it; });
    const zn = msg.zones || {};
    const rows = o.lines.map((l) => {
      let nm;
      if (l.k === 'add') nm = (byId[l.id] ? byId[l.id].name : l.n) + ` · %${l.p || ''}`;
      else if (l.k === 'ink') nm = l.name ? 'Özel tasarım: ' + l.name : 'Özel tasarım';
      else if (l.k === 'rmc') nm = 'Lazer silme: ' + (byId[l.id] ? byId[l.id].name : l.n || '');
      else if (l.k === 'rml') nm = 'Lazer silme: ' + (l.name || 'özel tasarım');
      else nm = 'Lazer silme: özel tasarım';
      return `<div class="offer-line"><span>${esc(nm)} <span class="muted">· ${esc(zn[l.z] || '')}${l.h ? ' · henna' : ''}</span></span><span class="pr">${money(l.price)}</span></div>`;
    }).join('');
    const adj = o.adjust ? `<div class="offer-line"><span class="muted">Sanatçı ${o.adjust > 0 ? 'zammı' : 'indirimi'}</span><span class="pr">${o.adjust > 0 ? '+' : ''}${o.adjust}%</span></div>` : '';
    openModal(`<h2>Teklif</h2>
      <p>Önizleme şu an üzerinde. Onaylarsan sanatçı seni koltuğa alır; ödeme dövme tamamlanınca alınır.</p>
      <div class="offer-lines">${rows}${adj}</div>
      <div class="offer-total"><span class="muted">Toplam</span><b>${money(o.total)}</b></div>
      <div class="timer"><div></div></div>
      <div class="modal-actions"><button class="btn quiet" data-a="no">Reddet</button><button class="btn primary" data-a="ok">Onayla</button></div>`, 'offer');
    const reply = (accept) => { closeModal(); post('offerReply', { accept }); };
    $('#modal-card [data-a=no]').onclick = () => reply(false);
    $('#modal-card [data-a=ok]').onclick = () => reply(true);
    countdown(o.timeout || 120, () => reply(false));
  }

  function showPicker(list) {
    openModal(`<h2>Müşteri seç</h2>
      <p>Yakındaki kişilere yüz yüze seans isteği gönder. Özel tasarım ve silme bu yoldan yapılır.</p>
      <div class="pick-list">${list.map((p) => `<button data-id="${p.id}"><span>${p.name ? `${esc(p.name)} <small class="muted">#${p.id}</small>` : `Kişi #${p.id}`}</span><span class="muted">${p.dist} m</span></button>`).join('')}</div>
      <div class="modal-actions"><button class="btn quiet" data-a="no">Kapat</button></div>`, 'picker');
    $$('#modal-card .pick-list button').forEach((b) => b.onclick = () => { closeModal(); closeBoard(); post('invite', { id: +b.dataset.id }); });
    $('#modal-card [data-a=no]').onclick = () => { closeModal(); post('closePicker'); };
  }

  /* =========================================================
   * KEYBOARD
   * ========================================================= */
  document.addEventListener('keydown', (e) => {
    const typing = /INPUT|TEXTAREA|SELECT/.test(document.activeElement && document.activeElement.tagName) && document.activeElement.type !== 'range' && document.activeElement.type !== 'checkbox';
    if (e.key === 'Escape') {
      if (modalKind === 'confirm') return closeModal();
      if (modalKind === 'picker') { closeModal(); post('closePicker'); return; }
      if (modalKind) return;
      if (!$('#board').classList.contains('hidden')) { closeBoard(); post('boardClose'); return; }
      if (!$('#win').classList.contains('hidden')) {
        if (st.mode === 'kiosk') post('kioskClose'); else { minimize(); post('minimize'); }
      }
      return;
    }
    if (e.code === 'Space' && game && game.press) { e.preventDefault(); game.press(); return; }
    if (typing || st.tab !== 'studio' || $('#win').classList.contains('hidden')) return;
    if (e.ctrlKey && e.key.toLowerCase() === 'z') { e.preventDefault(); editor.undo(); }
    else if (e.ctrlKey && e.key.toLowerCase() === 'y') { e.preventDefault(); editor.redo(); }
    else if (e.key === 'Delete') editor.remove();
    else if (e.key === 'ArrowLeft') editor.nudge(e.shiftKey ? -10 : -1, 0);
    else if (e.key === 'ArrowRight') editor.nudge(e.shiftKey ? 10 : 1, 0);
    else if (e.key === 'ArrowUp') { e.preventDefault(); editor.nudge(0, e.shiftKey ? -10 : -1); }
    else if (e.key === 'ArrowDown') { e.preventDefault(); editor.nudge(0, e.shiftKey ? 10 : 1); }
    else if (e.key.toLowerCase() === 'v') $('#ed-tools [data-tool=move]').click();
    else if (e.key.toLowerCase() === 'b') $('#ed-tools [data-tool=brush]').click();
    else if (e.key.toLowerCase() === 'e') $('#ed-tools [data-tool=eraser]').click();
  });

  /* =========================================================
   * LUA MESSAGES
   * ========================================================= */
  const hudWork = { done: 0, total: 0 };
  let lastHud = null, hudZone = '';
  function setHud(m) {
    lastHud = m;
    const hud = $('#hud');
    hud.classList.toggle('hidden', !m.show);
    if (!m.show) return;
    const titles = { prep: 'Dövme siparişin hazırlanıyor', edit: 'Dövme seansı', seated: 'Koltuktasın', work: 'Dövme işleniyor' };
    $('#hud-title').textContent = titles[m.state] || 'Dövme seansı';
    $('#hud-artist').textContent = m.artist ? 'Sanatçı: ' + m.artist : '';
    const w = $('#hud-progress-wrap');
    if (m.state === 'work' && m.total) {
      w.classList.remove('hidden');
      $('#hud-progress').style.width = ((m.done || 0) / m.total) * 100 + '%';
      $('#hud-artist').textContent = (m.artist ? 'Sanatçı: ' + m.artist + ' · ' : '') + `${m.done || 0} / ${m.total}` + (hudZone ? ' · ' + hudZone : '');
    } else {
      w.classList.add('hidden');
    }
  }

  window.addEventListener('message', (ev) => {
    const m = ev.data || {};
    switch (m.action) {
      case 'board': openBoard(m); break;
      case 'boardClose': closeBoard(); break;
      case 'orders':
        if (st.board) {
          st.board.orders = m.orders || [];
          renderBoardHead();
          if (bdTab === 'orders') renderBoard();
        }
        break;
      case 'open': openTablet(m); break;
      case 'kiosk': startClock(); break;
      case 'minimize': minimize(); break;
      case 'close': closeAll(); break;
      case 'customer':
        st.owned = m.data || { catalog: [], ink: {} };
        st.owned.catalog = st.owned.catalog || [];
        st.owned.ink = st.owned.ink || {};
        if (st.mode && st.cfg) {
          if (st.tab === 'owned') renderOwned();
          if (st.tab === 'catalog') renderCatalog();
        }
        break;
      case 'sessionState':
        st.sessionState = m.state;
        renderState();
        if (m.state === 'seating' || m.state === 'working') minimize();
        break;
      case 'inkAck':
        if (m.size < 0) {
          delete st.pendingInk[m.zone];
          toast('Önizleme sunucu tarafından reddedildi, tekrar dene.', 'error');
          st.inkDirty = st.inkDirty || {};
          st.inkDirty[m.zone] = true;
        } else if (st.rmUp && st.rmUp[m.zone] && st.pendingInk[m.zone] === m.size) {
          // composite of the remaining layers for single removal: no design line is added
          delete st.pendingInk[m.zone];
          renderCart();
        } else if (st.pendingInk[m.zone] === m.size) {
          delete st.pendingInk[m.zone];
          if (m.size > 0) st.inkSent[m.zone] = true; else delete st.inkSent[m.zone];
          if (st.rmUp) delete st.rmUp[m.zone];
          delete st.cart.inkOff[m.zone];
          renderCart();
          refreshQuote();
        }
        renderCartButtons();
        break;
      case 'committed':
        resetCart();
        editor.setZone(st.zone);
        stopGame();
        if (st.mode) { renderZones(); renderCatalog(); renderCart(); }
        if (work) $('#game-msg').textContent = 'Dövme tamamlandı';
        break;
      case 'prep':
        st.cfg = m.cfg;
        applyTheme(m.cfg);
        setCatalog(m.catalog);
        st.mode = 'artist';
        st.info = m.info;
        showWorkWin(true);
        $('#prep-title').textContent = 'Sipariş hazırlanıyor';
        $('#prep-sub').textContent = `${m.info.customerName || 'Müşteri'} için koltuk hazırlanıyor.`;
        break;
      case 'prepSeat':
        showWorkWin(true);
        $('#prep-title').textContent = 'Koltuğa geçiliyor';
        $('#prep-sub').textContent = 'Müşteri koltuğa uzanınca iş başlayacak.';
        break;
      case 'work':
        if (!st.cfg) st.cfg = { zones: {} };
        startWorkUI(m);
        break;
      case 'round': onRound(m.round); break;
      case 'progress':
        if (work) { work.done = m.done; work.total = m.total; renderSteps(); }
        break;
      case 'invite': showInvite(m); break;
      case 'inviteClose': if (modalKind === 'invite') closeModal(); break;
      case 'offer': showOffer(m); break;
      case 'offerClose': if (modalKind === 'offer') closeModal(); break;
      case 'hud': setHud(m); break;
      case 'hudZone': hudZone = m.zone || ''; if (lastHud && lastHud.show) setHud(lastHud); break;
      case 'hudMirror': $('#hud-mirror').textContent = m.on ? '(açık)' : ''; break;
      case 'toast': toast(m.msg, m.kind); break;
      case 'buzz': if (window.VTBuzz) window.VTBuzz.set(m.vol); break;
    }
  });
})();


// custom image window in the order
(function () {
  const v = document.getElementById('ink-view');
  if (!v) return;
  const close = () => { v.classList.add('hidden'); document.getElementById('iv-img').removeAttribute('src'); };
  document.getElementById('iv-close').addEventListener('click', close);
  v.addEventListener('mousedown', (e) => { if (e.target === v) close(); });
  document.addEventListener('keydown', (e) => {
    if (e.key === 'Escape' && !v.classList.contains('hidden')) { e.stopImmediatePropagation(); e.preventDefault(); close(); }
  }, true);
})();
