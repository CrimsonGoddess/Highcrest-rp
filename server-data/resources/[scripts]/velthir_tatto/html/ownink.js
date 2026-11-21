/* Velthir Ink - own image (kiosk)
 * The customer gives an image link (the server downloads it) and places the image in the zone's editing area:
 * size, angle, position, mirroring, darkness, ink / color mode. The result is a 512x512 PNG; previewed live on the character.
 * Zone map (Config.CustomInk.Zones, measured in game): the canvas wraps the body; the side buttons (front / back / outer ...) put the image
 * on that side, the guides show where it lands. Kiosk and UI: VTOwn.open({ zone, zoneName, layout, maxBytes, entry, price, ... }).
 */
(function () {
  'use strict';

  const { post, toast, clamp } = window.VTUI;
  const $ = (s) => document.querySelector(s);
  const esc = (t) => String(t).replace(/[&<>"]/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]));
  const SIZE = 512;
  const SKIN = '#c08f6e';
  const INK = [18, 18, 18];
  const DEFAULT_FRAME = [0.08, 0.08, 0.84, 0.84];

  const DEFAULTS = () => ({ scale: 100, rot: 0, x: 50, y: 50, sx: 100, sy: 100, flip: false, op: 100, mode: 'ink', thr: 150, white: true, grid: false, skin: true });

  const st = {
    open: false, zone: null, zoneName: '', layout: null, face: 0, aspect: 1, maxBytes: 700 * 1024,
    src: null, img: null, p: DEFAULTS(), entry: null, cb: null, drag: null, busy: false,
    base: null, baseData: null, url: '', nBefore: 0, urlsBefore: [], layersBefore: [], addon: false,
  };
  const waits = new Map();   // kioskFetch token -> { res, rej, timer }
  const acks = new Map();    // zone -> { res, rej, timer }
  let tokenSeq = 1;

  const cv = () => $('#own-canvas');

  // editing area of the selected side: [x, y, width, height] (canvas fraction)
  function frameOf() {
    const L = st.layout;
    if (!L || !L.faces || !L.faces.length) return DEFAULT_FRAME;
    const f = L.faces[st.face] || L.faces[0];
    const y0 = f.y0 != null ? +f.y0 : +L.y0, y1 = f.y1 != null ? +f.y1 : +L.y1;
    return [f.cx - f.w / 2, y0, f.w, y1 - y0];
  }

  /* ------------------------------------------------------------ drawing */
  function placeImage(ctx) {
    const img = st.img;
    if (!img) return;
    const [fx, fy, fw, fh] = frameOf();
    const a = st.aspect;
    const imgA = img.naturalWidth / img.naturalHeight;
    // physical unit: height = 1, width = aspect. Canvas x = u * 512 / aspect, y = v * 512
    const frameWu = fw * a, frameHu = fh;
    const H0 = Math.min(frameHu, frameWu / imgA);
    // size (proportional) x width / height stretch (like Photoshop's free transform, along its own axes)
    const H = H0 * (st.p.scale / 100) * ((st.p.sy || 100) / 100), W = H0 * (st.p.scale / 100) * imgA * ((st.p.sx || 100) / 100);
    const cx = SIZE * (fx + fw * (st.p.x / 100)), cy = SIZE * (fy + fh * (st.p.y / 100));
    // on zones that wrap around (head, arm, leg) the image is drawn on both sides of the seam: the part overflowing one edge continues at the other end
    const offs = st.layout && st.layout.wrap ? [-SIZE, 0, SIZE] : [0];
    for (const ox of offs) {
      ctx.save();
      ctx.translate(cx + ox, cy);
      ctx.scale(SIZE / a, SIZE);
      ctx.rotate((st.p.rot * Math.PI) / 180);
      if (st.p.flip) ctx.scale(-1, 1);
      ctx.drawImage(img, -W / 2, -H / 2, W, H);
      ctx.restore();
    }
  }

  // Processes the placed image by mode (transparency / ink)
  function processed(levels) {
    const off = document.createElement('canvas');
    off.width = off.height = SIZE;
    const g = off.getContext('2d', { willReadFrequently: true });
    placeImage(g);
    const d = g.getImageData(0, 0, SIZE, SIZE);
    const px = d.data;
    const thr = st.p.thr;
    for (let i = 0; i < px.length; i += 4) {
      const a0 = px[i + 3];
      if (!a0) continue;
      if (st.p.mode === 'ink') {
        const lum = 0.299 * px[i] + 0.587 * px[i + 1] + 0.114 * px[i + 2];
        const k = clamp((thr - lum) / 48 + 0.5, 0, 1);
        px[i] = INK[0]; px[i + 1] = INK[1]; px[i + 2] = INK[2];
        px[i + 3] = Math.round(a0 * k);
      } else {
        if (st.p.white) {
          const w = Math.min(px[i], px[i + 1], px[i + 2]);
          const lim = 255 - (255 - thr) * 0.5 - 8;           // if the threshold is low, more white is erased
          if (w >= lim) px[i + 3] = Math.round(a0 * clamp((255 - w) / Math.max(8, 255 - lim), 0, 1));
        }
        if (levels) {
          const step = 256 / levels;
          px[i] = Math.min(255, Math.floor(px[i] / step) * step + step / 2);
          px[i + 1] = Math.min(255, Math.floor(px[i + 1] / step) * step + step / 2);
          px[i + 2] = Math.min(255, Math.floor(px[i + 2] / step) * step + step / 2);
        }
      }
    }
    g.putImageData(d, 0, 0);
    return off;
  }

  function drawGrid(ctx) {
    ctx.save();
    ctx.lineWidth = 2;
    ctx.font = 'bold 22px sans-serif';
    ctx.textAlign = 'center';
    ctx.textBaseline = 'middle';
    const n = 8, s = SIZE / n;
    for (let i = 0; i < n; i++) {
      for (let j = 0; j < n; j++) {
        ctx.strokeStyle = (i + j) % 2 ? 'rgba(255,255,255,.95)' : 'rgba(20,20,20,.95)';
        ctx.strokeRect(i * s + 1, j * s + 1, s - 2, s - 2);
        ctx.fillStyle = (i + j) % 2 ? 'rgba(255,255,255,.95)' : 'rgba(20,20,20,.95)';
        ctx.fillText(String.fromCharCode(65 + i) + (j + 1), i * s + s / 2, j * s + s / 2);
      }
    }
    ctx.restore();
  }

  // Zone map: invisible areas are darkened; NO TEXT on the canvas (labels are in the rulers, outside the area).
  // Only the selected side is shown with a frame, the others with faint dividers; a single thick edge for the "all around" option.
  function drawGuides(ctx) {
    const L = st.layout;
    const faces = (L && L.faces) || [];
    ctx.save();
    if (L) {
      ctx.fillStyle = 'rgba(10,6,4,.5)';
      ctx.fillRect(0, 0, SIZE, L.y0 * SIZE);
      ctx.fillRect(0, L.y1 * SIZE, SIZE, SIZE - L.y1 * SIZE);
      ctx.lineWidth = 1;
      ctx.setLineDash([2, 6]);
      ctx.strokeStyle = 'rgba(255,255,255,.3)';
      for (const m of L.marks || []) {
        const y = m[0] * SIZE;
        ctx.beginPath(); ctx.moveTo(0, y); ctx.lineTo(SIZE, y); ctx.stroke();
      }
    }
    ctx.setLineDash([]);
    const act = faces[st.face];
    const all = !!(act && act.w >= 0.99);
    const wrapXs = L && L.wrap ? [-SIZE, 0, SIZE] : [0];
    faces.forEach((f, i) => {
      if (f.w >= 0.99) return;
      const y0 = f.y0 != null ? +f.y0 : +L.y0, y1 = f.y1 != null ? +f.y1 : +L.y1;
      const left = (f.cx - f.w / 2) * SIZE, wpx = f.w * SIZE;
      if (!all && i === st.face) {
        ctx.lineWidth = 3;
        ctx.setLineDash([10, 6]);
        ctx.strokeStyle = 'rgba(255,255,255,.95)';
        for (const ox of wrapXs) ctx.strokeRect(left + ox, y0 * SIZE, wpx, (y1 - y0) * SIZE);
        ctx.setLineDash([]);
      } else {
        ctx.lineWidth = 1;
        ctx.setLineDash([4, 7]);
        ctx.strokeStyle = 'rgba(255,255,255,.22)';
        for (const ox of wrapXs) { ctx.beginPath(); ctx.moveTo(left + ox, y0 * SIZE); ctx.lineTo(left + ox, y1 * SIZE); ctx.stroke(); }
        ctx.setLineDash([]);
      }
    });
    if (all && L) {
      ctx.lineWidth = 4;
      ctx.strokeStyle = 'rgba(255,255,255,.9)';
      ctx.strokeRect(2, L.y0 * SIZE, SIZE - 4, (L.y1 - L.y0) * SIZE);
    }
    if (!faces.length) {
      const [fx, fy, fw, fh] = frameOf();
      ctx.lineWidth = 2; ctx.strokeStyle = 'rgba(255,255,255,.55)';
      ctx.setLineDash([8, 6]);
      ctx.strokeRect(fx * SIZE, fy * SIZE, fw * SIZE, fh * SIZE);
    }
    ctx.restore();
  }

  // Rulers (HTML): side names on top, anchor points on the left; positioned by area size
  function buildRulers() {
    const top = $('#own-ruler-top'), left = $('#own-ruler-left');
    if (!top || !left) return;
    const L = st.layout;
    const faces = (L && L.faces) || [];
    const act = faces[st.face];
    const all = !!(act && act.w >= 0.99);
    let h = '';
    faces.forEach((f, i) => {
      if (f.w >= 0.99) return;
      const on = all || i === st.face;
      h += `<span class="rl ${on ? 'on' : ''}" style="left:${(f.cx * 100).toFixed(2)}%">${esc(f.label)}</span>`;
      if (L.wrap && f.cx < 0.08) h += `<span class="rl ${on ? 'on' : ''}" style="left:${((f.cx + 1) * 100).toFixed(2)}%">${esc(f.label)}</span>`;
    });
    top.innerHTML = h;
    left.innerHTML = ((L && L.marks) || []).map((m) => `<span class="rm" style="top:${(m[0] * 100).toFixed(2)}%">${esc(m[1])}</span>`).join('');
  }

  // The editing area is shown in physical proportion (circles look round); the panel widens while editing
  function layoutStage() {
    const stg = $('.own-stage');
    if (!stg || !st.open) return;
    const a = st.aspect;
    const bodyW = (stg.closest('.own-body') || stg.parentElement).clientWidth || 360;
    const twoCol = window.innerWidth > 1100 && bodyW > 470;
    const availW = twoCol ? Math.min(bodyW - 290 - 14 - 52, 440) : Math.max(160, bodyW - 24 - 58);
    const maxH = Math.max(240, Math.min(window.innerHeight * (twoCol ? 0.56 : 0.5), 600));
    const w = Math.min(availW, maxH * a, 600);
    stg.style.width = Math.round(w) + 'px';
    stg.style.height = Math.round(w / a) + 'px';
    stg.style.maxWidth = 'none';
    const top = $('#own-ruler-top'), left = $('#own-ruler-left');
    if (top) top.style.width = Math.round(w) + 'px';
    if (left) left.style.height = Math.round(w / a) + 'px';
    buildRulers();
  }
  window.addEventListener('resize', layoutStage);

  function render() {
    const c = cv();
    if (!c) return;
    const ctx = c.getContext('2d');
    ctx.clearRect(0, 0, SIZE, SIZE);
    if (st.p.skin) { ctx.fillStyle = SKIN; ctx.fillRect(0, 0, SIZE, SIZE); }
    if (st.base) ctx.drawImage(st.base, 0, 0, SIZE, SIZE);   // existing tattoos in this zone (the new one is added on top)
    if (st.img) {
      ctx.save();
      ctx.globalAlpha = st.p.op / 100;
      ctx.drawImage(processed(), 0, 0);
      ctx.restore();
    }
    drawGuides(ctx);
    if (st.p.grid) drawGrid(ctx);
    drawHandles(ctx);
  }

  /* ------------------------------------------------------------ transform handles */
  // image placement info (same calculation as placeImage): center (canvas px), physical size (height = 1 unit)
  function geom() {
    if (!st.img) return null;
    const [fx, fy, fw, fh] = frameOf();
    const a = st.aspect;
    const imgA = st.img.naturalWidth / st.img.naturalHeight;
    const frameWu = fw * a, frameHu = fh;
    const H0 = Math.min(frameHu, frameWu / imgA);
    const s = st.p.scale / 100;
    return {
      a, imgA, H0, s, fw, fh,
      Hu: H0 * s * ((st.p.sy || 100) / 100),
      Wu: H0 * s * imgA * ((st.p.sx || 100) / 100),
      cx: SIZE * (fx + fw * (st.p.x / 100)),
      cy: SIZE * (fy + fh * (st.p.y / 100)),
    };
  }

  // local (physical, from center) -> canvas px: same order as placeImage (mirror -> rotate -> canvas scale)
  function toCanvas(g, lx, ly) {
    const th = (st.p.rot * Math.PI) / 180;
    const x = st.p.flip ? -lx : lx;
    const rx = x * Math.cos(th) - ly * Math.sin(th);
    const ry = x * Math.sin(th) + ly * Math.cos(th);
    return { x: g.cx + (rx * SIZE) / g.a, y: g.cy + ry * SIZE };
  }

  // canvas px -> local physical (mirroring ignored, absolute value used for size)
  function fromCanvas(g, px, py) {
    const rx = ((px - g.cx) * g.a) / SIZE, ry = (py - g.cy) / SIZE;
    const th = (st.p.rot * Math.PI) / 180;
    return { x: rx * Math.cos(th) + ry * Math.sin(th), y: -rx * Math.sin(th) + ry * Math.cos(th), rx, ry };
  }

  const ROT_OFF = 0.075;   // rotation handle above the top of the box (physical units)
  function handleList(g) {
    const hw = g.Wu / 2, hh = g.Hu / 2;
    return [
      { id: 'nw', lx: -hw, ly: -hh }, { id: 'n', lx: 0, ly: -hh }, { id: 'ne', lx: hw, ly: -hh },
      { id: 'e', lx: hw, ly: 0 }, { id: 'se', lx: hw, ly: hh }, { id: 's', lx: 0, ly: hh },
      { id: 'sw', lx: -hw, ly: hh }, { id: 'w', lx: -hw, ly: 0 }, { id: 'rot', lx: 0, ly: -hh - ROT_OFF },
    ].map((h) => Object.assign(h, toCanvas(g, h.lx, h.ly)));
  }

  function drawHandles(ctx) {
    const g = geom();
    if (!g || st.p.grid) return;
    const hs = handleList(g);
    const by = Object.fromEntries(hs.map((h) => [h.id, h]));
    ctx.save();
    ctx.lineWidth = 2;
    ctx.strokeStyle = 'rgba(255,255,255,.95)';
    ctx.shadowColor = 'rgba(0,0,0,.6)'; ctx.shadowBlur = 3;
    ctx.beginPath();
    ['nw', 'ne', 'se', 'sw'].forEach((id, i) => (i ? ctx.lineTo(by[id].x, by[id].y) : ctx.moveTo(by[id].x, by[id].y)));
    ctx.closePath();
    ctx.stroke();
    ctx.beginPath(); ctx.moveTo(by.n.x, by.n.y); ctx.lineTo(by.rot.x, by.rot.y); ctx.stroke();
    ctx.shadowBlur = 0;
    const kx = 1 / st.aspect;      // the canvas is stretched horizontally by the aspect; handles should stay square / round on screen
    for (const h of hs) {
      ctx.beginPath();
      if (h.id === 'rot') ctx.ellipse(h.x, h.y, 9 * kx, 9, 0, 0, Math.PI * 2);
      else ctx.rect(h.x - 7 * kx, h.y - 7, 14 * kx, 14);
      ctx.fillStyle = h.id === 'rot' ? '#ffd24a' : '#fff';
      ctx.fill();
      ctx.lineWidth = 2; ctx.strokeStyle = '#222'; ctx.stroke();
    }
    ctx.restore();
  }

  function hitHandle(px, py) {
    const g = geom();
    if (!g || st.p.grid) return null;
    let best = null, bd = 20;
    for (const h of handleList(g)) {
      const d = Math.hypot((h.x - px) * st.aspect, h.y - py);
      if (d < bd) { best = h.id; bd = d; }
    }
    return best;
  }

  function posterize(canvas, levels) {
    const g = canvas.getContext('2d', { willReadFrequently: true });
    const d = g.getImageData(0, 0, SIZE, SIZE);
    const px = d.data, step = 256 / levels;
    for (let i = 0; i < px.length; i += 4) {
      if (!px[i + 3]) continue;
      px[i] = Math.min(255, Math.floor(px[i] / step) * step + step / 2);
      px[i + 1] = Math.min(255, Math.floor(px[i + 1] / step) * step + step / 2);
      px[i + 2] = Math.min(255, Math.floor(px[i + 2] / step) * step + step / 2);
    }
    g.putImageData(d, 0, 0);
  }

  // Composite canvas: existing tattoo(s) + new image
  function compose(levels, noBase) {
    const out = document.createElement('canvas');
    out.width = out.height = SIZE;
    const g = out.getContext('2d');
    if (st.base && !noBase) g.drawImage(st.base, 0, 0, SIZE, SIZE);
    g.globalAlpha = st.p.op / 100;
    g.drawImage(processed(st.p.mode === 'ink' ? 0 : levels), 0, 0);
    return out;
  }

  // Export: 512x512 PNG. If it exceeds the size limit the color count is reduced.
  function exportFinal() {
    const tries = st.p.mode === 'ink' && !st.base ? [0] : [0, 64, 32, 16, 8];
    for (const lv of tries) {
      const out = compose(lv);
      if (lv && (st.base || st.p.mode === 'ink')) posterize(out, lv);   // the base layer is simplified too
      const url = out.toDataURL('image/png');
      if (url.length <= st.maxBytes) {
        const t = document.createElement('canvas');
        t.width = t.height = 128;
        const tg = t.getContext('2d');
        tg.fillStyle = SKIN; tg.fillRect(0, 0, 128, 128);
        tg.drawImage(out, 0, 0, 128, 128);
        // separate tattoo: only this image (no base layer); also stored separately so it can be removed individually from the zone
        const lo = compose(lv, true);
        if (lv && st.p.mode === 'ink') posterize(lo, lv);
        return { data: url, thumb: t.toDataURL('image/png'), layer: lo.toDataURL('image/png') };
      }
    }
    return null;
  }

  // Live preview on the character (base layer + new image; with the grid if the grid is on)
  let previewTimer = null;
  function schedulePreview() {
    clearTimeout(previewTimer);
    previewTimer = setTimeout(() => {
      if (!st.open || !st.img || st.addon) return;
      const out = compose(0);
      const g = out.getContext('2d');
      g.globalAlpha = 1;
      if (st.p.grid) { g.fillStyle = 'rgba(192,143,110,.55)'; g.globalCompositeOperation = 'destination-over'; g.fillRect(0, 0, SIZE, SIZE); g.globalCompositeOperation = 'source-over'; drawGrid(g); }
      const url = out.toDataURL('image/png');
      post('kioskInkPreview', { zone: st.zone, data: url.length <= st.maxBytes * 2 ? url : null });
    }, 380);
  }

  function changed() {
    render();
    schedulePreview();
    syncOutputs();
  }

  /* ------------------------------------------------------------ interface */
  function syncOutputs() {
    const p = st.p;
    $('#own-scale-o').textContent = '%' + Math.round(p.scale);
    $('#own-sx-o').textContent = '%' + Math.round(p.sx || 100);
    $('#own-sy-o').textContent = '%' + Math.round(p.sy || 100);
    $('#own-rot-o').textContent = Math.round(p.rot) + '°';
    $('#own-op-o').textContent = '%' + Math.round(p.op);
    $('#own-thr-o').textContent = String(Math.round(p.thr));
    $('#own-thr-l').textContent = p.mode === 'ink' ? 'Siyah eşiği' : 'Beyaz silme';
    $('#own-white-w').classList.toggle('hidden', p.mode === 'ink');
    $('#own-thr-w').classList.toggle('hidden', p.mode !== 'ink' && !p.white);
    document.querySelectorAll('#own-mode button').forEach((b) => b.classList.toggle('active', b.dataset.m === p.mode));
    $('#own-apply').disabled = !st.img || st.busy;
    $('#own-empty').classList.toggle('hidden', !!st.img);
  }

  function fillControls() {
    const p = st.p;
    $('#own-scale').value = p.scale; $('#own-rot').value = p.rot; $('#own-x').value = p.x; $('#own-y').value = p.y;
    $('#own-sx').value = p.sx || 100; $('#own-sy').value = p.sy || 100;
    $('#own-op').value = p.op; $('#own-thr').value = p.thr;
    $('#own-flip').checked = p.flip; $('#own-white').checked = p.white; $('#own-grid').checked = p.grid; $('#own-skin').checked = p.skin;
    ['#own-scale', '#own-sx', '#own-sy', '#own-rot', '#own-x', '#own-y', '#own-op', '#own-thr'].forEach((id) => window.UI && UI.fill && UI.fill($(id)));
  }

  function bindRange(id, key) {
    $(id).addEventListener('input', (e) => { st.p[key] = +e.target.value; changed(); });
  }
  bindRange('#own-scale', 'scale'); bindRange('#own-sx', 'sx'); bindRange('#own-sy', 'sy'); bindRange('#own-rot', 'rot'); bindRange('#own-x', 'x'); bindRange('#own-y', 'y');
  bindRange('#own-op', 'op'); bindRange('#own-thr', 'thr');
  $('#own-flip').addEventListener('change', (e) => { st.p.flip = e.target.checked; changed(); });
  $('#own-white').addEventListener('change', (e) => { st.p.white = e.target.checked; changed(); });
  $('#own-grid').addEventListener('change', (e) => { st.p.grid = e.target.checked; changed(); });
  $('#own-skin').addEventListener('change', (e) => { st.p.skin = e.target.checked; render(); });
  document.querySelectorAll('#own-mode button').forEach((b) => b.addEventListener('click', () => { st.p.mode = b.dataset.m; changed(); }));
  $('#own-fit').addEventListener('click', () => { Object.assign(st.p, { scale: 100, rot: 0, x: 50, y: 50, sx: 100, sy: 100, flip: false }); fillControls(); changed(); });
  // Fill: spreads the image over the whole selected side (the whole arm / leg if "all around" is selected); stretches the edges
  function coverFrame() {
    if (!st.img) return;
    Object.assign(st.p, { scale: 100, rot: 0, x: 50, y: 50, sx: 100, sy: 100, flip: false });
    const g = geom();
    const [, , fw, fh] = frameOf();
    st.p.sx = clamp(((fw * g.a) / (g.H0 * g.imgA)) * 100, 10, 600);
    st.p.sy = clamp((fh / g.H0) * 100, 10, 600);
    fillControls();
    changed();
  }
  $('#own-cover').addEventListener('click', coverFrame);
  const isAllFace = () => { const f = st.layout && st.layout.faces && st.layout.faces[st.face]; return !!(f && f.w >= 0.99); };

  // drag: handle (size / stretch / rotate) or move; wheel: size
  const stage = () => $('.own-stage');
  function pt(e) {
    const r = cv().getBoundingClientRect();
    return { x: ((e.clientX - r.left) / r.width) * SIZE, y: ((e.clientY - r.top) / r.height) * SIZE };
  }
  const CURSOR = { nw: 'nwse-resize', se: 'nwse-resize', ne: 'nesw-resize', sw: 'nesw-resize', n: 'ns-resize', s: 'ns-resize', e: 'ew-resize', w: 'ew-resize', rot: 'grab' };
  document.addEventListener('mousedown', (e) => {
    if (!st.open || !st.img || e.target !== cv()) return;
    const p = pt(e);
    const h = hitHandle(p.x, p.y);
    const g = geom();
    st.drag = { x: p.x, y: p.y, px: st.p.x, py: st.p.y, h, g, scale: st.p.scale, sx: st.p.sx || 100, sy: st.p.sy || 100 };
    e.preventDefault();
  });
  function syncSliders() {
    ['#own-scale', '#own-sx', '#own-sy', '#own-rot', '#own-x', '#own-y'].forEach((id) => window.UI && UI.fill && UI.fill($(id)));
    $('#own-scale').value = st.p.scale; $('#own-sx').value = st.p.sx; $('#own-sy').value = st.p.sy; $('#own-rot').value = st.p.rot;
    $('#own-x').value = st.p.x; $('#own-y').value = st.p.y;
    ['#own-scale', '#own-sx', '#own-sy', '#own-rot', '#own-x', '#own-y'].forEach((id) => window.UI && UI.fill && UI.fill($(id)));
  }
  let dragRaf = 0;
  window.addEventListener('mousemove', (e) => {
    if (!st.drag) {
      // cursor over a handle
      if (st.open && st.img && e.target === cv()) {
        const p = pt(e);
        const h = hitHandle(p.x, p.y);
        cv().style.cursor = h ? CURSOR[h] : 'move';
      }
      return;
    }
    const p = pt(e);
    const d = st.drag;
    if (!d.h) {
      const [, , fw, fh] = frameOf();
      st.p.x = clamp(d.px + ((p.x - d.x) / (SIZE * fw)) * 100, 0, 100);
      st.p.y = clamp(d.py + ((p.y - d.y) / (SIZE * fh)) * 100, 0, 100);
    } else {
      const g = d.g;
      const l = fromCanvas(g, p.x, p.y);
      if (d.h === 'rot') {
        let rot = (Math.atan2(l.ry, l.rx) * 180) / Math.PI + 90;
        rot = ((rot + 540) % 360) - 180;
        if (e.shiftKey) rot = Math.round(rot / 15) * 15;
        st.p.rot = clamp(Math.round(rot), -180, 180);
      } else if (d.h === 'n' || d.h === 's') {
        st.p.sy = clamp(((2 * Math.abs(l.y)) / (g.H0 * g.s)) * 100, 10, 600);
      } else if (d.h === 'e' || d.h === 'w') {
        st.p.sx = clamp(((2 * Math.abs(l.x)) / (g.H0 * g.s * g.imgA)) * 100, 10, 600);
      } else if (e.shiftKey) {
        // Shift: free transform (two axes separately)
        st.p.sx = clamp(((2 * Math.abs(l.x)) / (g.H0 * g.s * g.imgA)) * 100, 10, 600);
        st.p.sy = clamp(((2 * Math.abs(l.y)) / (g.H0 * g.s)) * 100, 10, 600);
      } else {
        // corner: proportional size
        const f = 0.5 * (Math.abs(l.x) / (g.Wu / 2) + Math.abs(l.y) / (g.Hu / 2));
        st.p.scale = clamp(d.scale * f, 10, 400);
      }
    }
    // one draw per frame (mousemove should not render on every event)
    if (!dragRaf) dragRaf = requestAnimationFrame(() => { dragRaf = 0; if (!st.open) return; syncSliders(); changed(); });
  });
  window.addEventListener('mouseup', () => { st.drag = null; });
  document.addEventListener('wheel', (e) => {
    if (!st.open || !st.img || !e.target.closest || !e.target.closest('.own-stage')) return;
    st.p.scale = clamp(st.p.scale + (e.deltaY > 0 ? -6 : 6), 10, 400);
    $('#own-scale').value = st.p.scale;
    window.UI && UI.fill && UI.fill($('#own-scale'));
    changed();
  }, { passive: true });

  // side buttons (front / back / outer ...)
  function buildFaces() {
    const el = $('#own-faces');
    const faces = (st.layout && st.layout.faces) || [];
    el.classList.toggle('hidden', faces.length < 2);
    el.innerHTML = faces.map((f, i) => `<button type="button" data-f="${i}" class="${i === st.face ? 'active' : ''}">${esc(f.label)}</button>`).join('');
    el.querySelectorAll('button').forEach((b) => b.addEventListener('click', () => {
      st.face = +b.dataset.f;
      st.p.x = 50; st.p.y = 50;
      if (isAllFace()) {
        // All around: the image spreads over the whole circumference of the zone (inner side included); a narrow / tall image also wraps the whole arm
        coverFrame();
      } else {
        st.p.sx = 100; st.p.sy = 100; st.p.scale = 100;
      }
      fillControls();
      buildFaces();
      buildRulers();
      changed();
    }));
  }

  /* ------------------------------------------------------------ upload */
  function loadImage(src) {
    return new Promise((res, rej) => {
      const img = new Image();
      img.onload = () => res(img);
      img.onerror = () => rej(new Error('decode'));
      img.src = src;
    });
  }

  function hasAlpha(img) {
    const c = document.createElement('canvas');
    c.width = c.height = 48;
    const g = c.getContext('2d', { willReadFrequently: true });
    g.drawImage(img, 0, 0, 48, 48);
    const d = g.getImageData(0, 0, 48, 48).data;
    let n = 0;
    for (let i = 3; i < d.length; i += 4) if (d[i] < 200) n++;
    return n > 48 * 48 * 0.04;
  }

  function fetchUrl(url) {
    return new Promise((res, rej) => {
      const token = 't' + tokenSeq++;
      const timer = setTimeout(() => { waits.delete(token); rej(new Error('Zaman aşımı.')); }, 30000);
      waits.set(token, { res, rej, timer });
      post(st.addon ? 'tabletFetch' : 'kioskFetch', { url, token });
    });
  }

  async function setSource(src, keepParams) {
    const img = await loadImage(src);
    st.src = src;
    st.img = img;
    if (!keepParams) {
      st.p = DEFAULTS();
      st.p.mode = hasAlpha(img) ? 'orig' : 'ink';
      st.p.white = !hasAlpha(img);
    }
    fillControls();
    changed();
    if (!keepParams && isAllFace()) coverFrame();
  }

  async function onLoad() {
    const url = $('#own-url').value.trim();
    if (!url) return toast('Bir resim bağlantısı yapıştır.', 'error');
    $('#own-load').disabled = true;
    $('#own-load').textContent = 'İndiriliyor';
    try {
      const data = await fetchUrl(url);
      await setSource(data, false);
      st.url = url;
    } catch (e) {
      if (!(e && e.closed)) toast(e && e.message && e.message !== 'decode' ? e.message : 'Görsel açılamadı.', 'error');
    }
    $('#own-load').disabled = false;
    $('#own-load').textContent = 'Yükle';
  }
  $('#own-load').addEventListener('click', onLoad);
  $('#own-url').addEventListener('keydown', (e) => { if (e.key === 'Enter') { e.preventDefault(); onLoad(); } e.stopPropagation(); });
  $('#own-url').addEventListener('keyup', (e) => e.stopPropagation());
  $('#own-name').addEventListener('keydown', (e) => { if (e.key === 'Enter') e.preventDefault(); e.stopPropagation(); });
  $('#own-name').addEventListener('keyup', (e) => e.stopPropagation());

  // upload to the server: waits until the ack arrives
  function upload(zone, data, urls, layers) {
    return new Promise((res, rej) => {
      const prev = acks.get(zone);
      if (prev) { clearTimeout(prev.timer); prev.rej(new Error('iptal')); }
      const timer = setTimeout(() => { acks.delete(zone); rej(new Error('Yükleme zaman aşımına uğradı.')); }, 40000);
      acks.set(zone, { res, rej, timer });
      post('kioskInkUpload', { zone, data, urls: urls || [], layers: layers || [] });
    });
  }

  window.addEventListener('message', (ev) => {
    const m = ev.data || {};
    if (m.action === 'kioskImg') {
      const w = waits.get(m.token);
      if (!w) return;
      waits.delete(m.token); clearTimeout(w.timer);
      if (m.ok) w.res(m.data); else w.rej(new Error(m.err || 'İndirilemedi.'));
    } else if (m.action === 'kioskInkAck') {
      const a = acks.get(m.zone);
      if (!a) return;
      acks.delete(m.zone); clearTimeout(a.timer);
      if (m.size >= 0) a.res(m.size); else a.rej(new Error('Görsel sunucuda kabul edilmedi.'));
    }
  });

  /* ------------------------------------------------------------ public interface */
  async function apply(more) {
    if (!st.img || st.busy) return;
    const name = $('#own-name').value.replace(/\s+/g, ' ').trim();
    if (!name) {
      $('#own-name').focus();
      return toast('Dövmeye bir ad ver; sonradan tek tek silebilmen için gerekli.', 'error');
    }
    const out = exportFinal();
    if (!out) return toast('Görsel çok detaylı; boyutu küçültüp tekrar dene.', 'error');
    const faceId = st.layout && st.layout.faces && st.layout.faces[st.face] ? st.layout.faces[st.face].id : null;
    const layers = st.layersBefore.concat([{ name, data: out.layer, f: faceId }]);
    st.busy = true;
    $('#own-apply').textContent = 'Gönderiliyor';
    syncOutputs();
    try {
      // artist add-on design: not uploaded to the server, the tablet saves it
      if (!st.addon) await upload(st.zone, out.data, st.urlsBefore.concat(st.url ? [st.url] : []), layers);
    } catch (e) {
      if (e && e.closed) return;
      st.busy = false;
      $('#own-apply').textContent = st.addon ? 'Kaydet' : (st.entry ? 'Güncelle' : 'Sepete ekle');
      syncOutputs();
      return toast(e.message || 'Yüklenemedi.', 'error');
    }
    st.busy = false;
    const cb = st.cb;
    close(true);
    if (cb && cb.onApply) cb.onApply({ zone: st.zone, src: st.src, face: st.face, url: st.url, base: st.baseData, more: more === true, params: Object.assign({}, st.p), data: out.data, thumb: out.thumb, layers, name });
  }

  function cancel() {
    if (!st.open || st.busy) return;
    const cb = st.cb;
    close(false);
    if (cb && cb.onCancel) cb.onCancel();
  }

  function removeEntry() {
    const cb = st.cb;
    close(false);
    if (cb && cb.onRemove) cb.onRemove();
  }

  function close(keepPreview) {
    clearTimeout(previewTimer);
    st.open = false;
    $('#kiosk').classList.remove('owning');
    $('#k-own-view').classList.add('hidden');
    if (!keepPreview && !st.addon) {
      // on cancel: show the zone's saved image from the cart if there is one, otherwise none
      const e = st.entry;
      post('kioskInkPreview', { zone: st.zone, data: e && e.data ? e.data : (st.cb && st.cb.pending ? st.baseData : null) });
    }
  }

  // when the kiosk closes: closes the editor silently and cancels pending download / upload timers (so no toast appears afterwards)
  function forceClose() {
    clearTimeout(previewTimer);
    cancelAnimationFrame(dragRaf); dragRaf = 0;
    const closed = () => Object.assign(new Error('iptal'), { closed: true });
    for (const w of waits.values()) { clearTimeout(w.timer); w.rej(closed()); }
    waits.clear();
    for (const a of acks.values()) { clearTimeout(a.timer); a.rej(closed()); }
    acks.clear();
    st.open = false; st.busy = false; st.drag = null;
    st.img = null; st.src = null; st.base = null; st.cb = null; st.entry = null;
    $('#kiosk').classList.remove('owning');
    $('#k-own-view').classList.add('hidden');
    $('#own-load').disabled = false;
    $('#own-load').textContent = 'Yükle';
  }

  async function open(o) {
    st.open = true;
    st.busy = false;
    $('#kiosk').classList.add('owning');
    st.addon = o.addon === true;
    st.zone = o.zone;
    st.zoneName = o.zoneName || o.zone;
    st.cb = o;
    st.entry = o.entry || null;
    st.maxBytes = o.maxBytes || st.maxBytes;
    st.baseData = o.base || null;
    st.base = null;
    st.nBefore = o.nBefore || 0;
    st.urlsBefore = (o.urlsBefore || []).slice(0, 3);
    st.layersBefore = (o.layersBefore || []).slice(0, 2);
    st.url = '';
    st.layout = o.layout && o.layout.faces && o.layout.faces.length ? o.layout : null;
    st.face = 0;
    st.aspect = clamp(+(st.layout && st.layout.aspect) || 1, 0.2, 5);
    buildFaces();
    st.img = null;
    st.src = null;
    st.p = DEFAULTS();
    $('#k-own-view').classList.remove('hidden');
    requestAnimationFrame(() => { layoutStage(); render(); });
    $('#own-title').textContent = 'Kendi görselin · ' + st.zoneName;
    $('#own-url').value = '';
    $('#own-name').value = o.name || '';
    $('#own-price').textContent = o.price || '';
    $('#own-apply').textContent = st.addon ? 'Kaydet' : (st.entry ? 'Güncelle' : 'Sepete ekle');
    $('#own-remove').classList.toggle('hidden', !o.removable || st.addon);
    $('#own-more').classList.toggle('hidden', st.addon || st.nBefore + 1 >= 3);
    $('#own-baseinfo').classList.toggle('hidden', !st.baseData || st.addon);
    $('#own-baseinfo').textContent = st.nBefore > 0 && !st.entry
      ? `Bu siparişte ${st.nBefore} görsel hazır; yenisi üstüne eklenir.`
      : 'Bu bölgedeki mevcut dövmelerin silinmez; yeni görsel ayrı bir dövme olarak üstüne eklenir.';
    if (st.baseData) {
      loadImage(st.baseData).then((im) => { if (st.open) { st.base = im; changed(); } }).catch(() => {});
    }
    fillControls();
    render();
    syncOutputs();
    if (st.entry && st.entry.src) {
      try {
        await setSource(st.entry.src, true);
        st.p = Object.assign(DEFAULTS(), st.entry.params || {});
        if (st.entry.face != null && st.layout && st.layout.faces[st.entry.face]) st.face = st.entry.face;
        st.url = st.entry.url || '';
        buildFaces(); fillControls(); changed();
      } catch (e) { /* source could not be opened */ }
    }
  }

  // in the artist add-on editor ESC cancels (kiosk is not open, kiosk.js is not listening)
  document.addEventListener('keydown', (e) => {
    if (e.key === 'Escape' && st.open && st.addon) { e.stopImmediatePropagation(); e.preventDefault(); cancel(); }
  }, true);

  $('#own-apply').addEventListener('click', () => apply(false));
  $('#own-more').addEventListener('click', () => apply(true));
  $('#own-cancel').addEventListener('click', cancel);
  $('#own-remove').addEventListener('click', removeEntry);

  window.VTOwn = {
    open, cancel, upload,
    isOpen: () => st.open,
    forceClose,
    // removing from the cart also deletes the upload on the server
    drop: (zone) => { post('kioskInkUpload', { zone, data: false }); post('kioskInkPreview', { zone, data: null }); },
  };
})();
