/* Velthir Ink - custom tattoo editor
 * A 512x512 canvas for each zone. Layer types: image, text, shape, paint.
 * Export: PNG data URL per zone (loaded into a runtime texture in game).
 */
(function () {
  'use strict';

  const SIZE = 512;
  const FONTS = ['Inter', 'Pirata One', 'UnifrakturMaguntia', 'Great Vibes', 'Dancing Script', 'Permanent Marker',
    'Bebas Neue', 'Cinzel', 'Sacramento', 'Rye', 'Special Elite', 'Caveat', 'Metal Mania', 'Oswald'];
  const BLENDS = [['source-over', 'Normal'], ['multiply', 'Çarp'], ['screen', 'Ekran'], ['overlay', 'Kaplama'],
    ['darken', 'Koyulaştır'], ['lighten', 'Açıklaştır'], ['soft-light', 'Yumuşak ışık']];
  const SHAPES = [['ring', 'Halka'], ['circle', 'Daire'], ['star', 'Yıldız'], ['heart', 'Kalp'], ['diamond', 'Elmas'],
    ['triangle', 'Üçgen'], ['cross', 'Haç'], ['crescent', 'Hilal'], ['line', 'Çizgi']];
  const SKIN = '#c08f6e';
  const HISTORY = 25;

  let uid = 1;
  const nid = () => 'l' + Date.now().toString(36) + (uid++);
  const clamp = (v, a, b) => Math.max(a, Math.min(b, v));
  const esc = (s) => String(s).replace(/[&<>"']/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));

  function loadImage(src) {
    return new Promise((res, rej) => {
      const img = new Image();
      img.onload = () => res(img);
      img.onerror = rej;
      img.src = src;
    });
  }

  function shapePath(kind, w, h) {
    const p = new Path2D();
    const hw = w / 2, hh = h / 2;
    switch (kind) {
      case 'ring':
      case 'circle':
        p.ellipse(0, 0, hw, hh, 0, 0, Math.PI * 2);
        break;
      case 'star': {
        for (let i = 0; i < 10; i++) {
          const r = i % 2 === 0 ? 1 : 0.42;
          const a = -Math.PI / 2 + (i * Math.PI) / 5;
          const x = Math.cos(a) * hw * r, y = Math.sin(a) * hh * r;
          i === 0 ? p.moveTo(x, y) : p.lineTo(x, y);
        }
        p.closePath();
        break;
      }
      case 'heart':
        p.moveTo(0, hh * 0.95);
        p.bezierCurveTo(-hw * 1.25, -hh * 0.1, -hw * 0.55, -hh * 1.15, 0, -hh * 0.45);
        p.bezierCurveTo(hw * 0.55, -hh * 1.15, hw * 1.25, -hh * 0.1, 0, hh * 0.95);
        p.closePath();
        break;
      case 'diamond':
        p.moveTo(0, -hh); p.lineTo(hw, 0); p.lineTo(0, hh); p.lineTo(-hw, 0); p.closePath();
        break;
      case 'triangle':
        p.moveTo(0, -hh); p.lineTo(hw, hh); p.lineTo(-hw, hh); p.closePath();
        break;
      case 'cross': {
        const t = Math.min(hw, hh) * 0.3;
        p.moveTo(-t, -hh); p.lineTo(t, -hh); p.lineTo(t, -hh * 0.35); p.lineTo(hw * 0.7, -hh * 0.35);
        p.lineTo(hw * 0.7, -hh * 0.35 + 2 * t); p.lineTo(t, -hh * 0.35 + 2 * t); p.lineTo(t, hh);
        p.lineTo(-t, hh); p.lineTo(-t, -hh * 0.35 + 2 * t); p.lineTo(-hw * 0.7, -hh * 0.35 + 2 * t);
        p.lineTo(-hw * 0.7, -hh * 0.35); p.lineTo(-t, -hh * 0.35); p.closePath();
        break;
      }
      case 'crescent':
        p.arc(0, 0, Math.min(hw, hh), Math.PI * 0.25, Math.PI * 1.75, false);
        p.arc(Math.min(hw, hh) * 0.45, 0, Math.min(hw, hh) * 0.78, Math.PI * 1.62, Math.PI * 0.38, true);
        p.closePath();
        break;
      case 'line':
        p.moveTo(-hw, 0); p.lineTo(hw, 0);
        break;
    }
    return p;
  }

  class InkEditor {
    constructor(opts) {
      this.canvas = opts.canvas;
      this.ctx = this.canvas.getContext('2d');
      this.layersEl = opts.layersEl;
      this.propsEl = opts.propsEl;
      this.sizeEl = opts.sizeEl;
      this.onChange = opts.onChange || (() => {});
      this.onToast = opts.onToast || (() => {});
      this.maxBytes = opts.maxBytes || 700 * 1024;
      this.zones = {};
      this.zone = 'torso';
      this.sel = null;
      this.tool = 'move';
      this.brush = { size: 10, color: '#141414', hardness: 0.85, opacity: 1 };
      this.showSkin = true;
      this.showGuides = true;
      this.drag = null;
      this._bind();
      this.render();
    }

    /* ---------------- state ---------------- */
    z(zone) {
      zone = zone || this.zone;
      if (!this.zones[zone]) this.zones[zone] = { layers: [], undo: [], redo: [] };
      return this.zones[zone];
    }
    layers() { return this.z().layers; }
    selected() { return this.layers().find((l) => l.id === this.sel) || null; }
    hasContent(zone) {
      const z = this.zones[zone];
      return !!(z && z.layers.some((l) => l.visible));
    }

    setZone(zone) {
      this.zone = zone;
      this.sel = null;
      this.render();
      this.renderLayers();
      this.renderProps();
    }

    setTool(t) {
      this.tool = t;
      this.canvas.classList.toggle('brush', t !== 'move');
      this.renderProps();
    }

    /* ---------------- history ---------------- */
    snapshot() {
      return this.layers().map((l) => this.serializeLayer(l));
    }
    pushHistory() {
      const z = this.z();
      z.undo.push(this.snapshot());
      if (z.undo.length > HISTORY) z.undo.shift();
      z.redo = [];
    }
    async restore(list) {
      const z = this.z();
      z.layers = await Promise.all(list.map((d) => this.hydrate(d)));
      if (!z.layers.find((l) => l.id === this.sel)) this.sel = null;
      this.changed(false);
    }
    // the history entry is dropped only if the restore succeeds (if hydrate fails the history is not corrupted)
    async undo() {
      const z = this.z();
      if (!z.undo.length) return;
      const cur = this.snapshot();
      try { await this.restore(z.undo[z.undo.length - 1]); } catch (e) { return; }
      z.undo.pop();
      z.redo.push(cur);
    }
    async redo() {
      const z = this.z();
      if (!z.redo.length) return;
      const cur = this.snapshot();
      try { await this.restore(z.redo[z.redo.length - 1]); } catch (e) { return; }
      z.redo.pop();
      z.undo.push(cur);
    }

    /* ---------------- serialization ---------------- */
    serializeLayer(l) {
      const o = {};
      for (const k in l) if (k[0] !== '_') o[k] = l[k];
      if (l.type === 'paint') o.src = l._canvas.toDataURL('image/png');
      return o;
    }
    async hydrate(d) {
      const l = Object.assign({}, d);
      l.id = l.id || nid();
      if (l.type === 'image') {
        l._img = await loadImage(l.src);
        l.w = l.w || l._img.naturalWidth;
        l.h = l.h || l._img.naturalHeight;
      } else if (l.type === 'paint') {
        l._canvas = document.createElement('canvas');
        l._canvas.width = l._canvas.height = SIZE;
        if (l.src) {
          const img = await loadImage(l.src);
          l._canvas.getContext('2d').drawImage(img, 0, 0, SIZE, SIZE);
        }
        delete l.src;
      } else if (l.type === 'text') {
        try { await document.fonts.load(`40px "${l.font}"`); } catch (e) { /* ignore */ }
      }
      return l;
    }
    exportProject() {
      return JSON.stringify({ v: 1, layers: this.snapshot() });
    }
    async importProject(json, append) {
      const p = typeof json === 'string' ? JSON.parse(json) : json;
      if (!p || !Array.isArray(p.layers)) throw new Error('bad');
      this.pushHistory();
      const items = await Promise.all(p.layers.map((d) => this.hydrate(Object.assign({}, d, { id: nid() }))));
      const z = this.z();
      z.layers = append ? z.layers.concat(items) : items;
      this.sel = items.length ? items[items.length - 1].id : null;
      this.changed();
    }

    /* ---------------- adding layers ---------------- */
    base(type, name) {
      return { id: nid(), type, name, visible: true, x: SIZE / 2, y: SIZE / 2, scale: 1, rot: 0, flipX: false, opacity: 1, blend: 'source-over', wrap: false };
    }
    add(layer) {
      this.pushHistory();
      this.layers().push(layer);
      this.sel = layer.id;
      this.changed();
    }
    async addImage(src, name, opts) {
      const l = this.base('image', name || 'Görsel');
      l.src = src;
      l._img = await loadImage(src);
      l.w = l._img.naturalWidth;
      l.h = l._img.naturalHeight;
      const fit = opts && opts.full ? SIZE / Math.max(l.w, l.h) : Math.min(1, 300 / Math.max(l.w, l.h));
      l.scale = fit;
      if (opts && opts.opacity) l.opacity = opts.opacity;
      this.add(l);
    }
    async addText() {
      const l = Object.assign(this.base('text', 'Metin'), {
        text: 'Velthir', font: 'Pirata One', size: 64, color: '#141414', weight: 400,
        outline: 0, outlineColor: '#000000', spacing: 0, curve: 0, lineHeight: 1.1,
      });
      try { await document.fonts.load(`64px "${l.font}"`); } catch (e) { /* ignore */ }
      this.add(l);
    }
    addShape(kind) {
      const l = Object.assign(this.base('shape', 'Şekil'), {
        kind: kind || 'ring', w: 160, h: 160, fill: '#141414', filled: false, strokeColor: '#141414', strokeWidth: 8,
      });
      this.add(l);
    }
    newPaint() {
      const l = this.base('paint', 'Çizim ' + (this.layers().filter((x) => x.type === 'paint').length + 1));
      l._canvas = document.createElement('canvas');
      l._canvas.width = l._canvas.height = SIZE;
      this.layers().push(l);
      this.sel = l.id;
      return l;
    }
    gridImage() {
      const c = document.createElement('canvas');
      c.width = c.height = SIZE;
      const g = c.getContext('2d');
      g.strokeStyle = 'rgba(20,20,20,.9)';
      g.lineWidth = 2;
      g.font = 'bold 18px Inter';
      g.fillStyle = '#b3261e';
      g.textAlign = 'center';
      g.textBaseline = 'middle';
      const step = SIZE / 8;
      for (let i = 0; i <= 8; i++) {
        g.beginPath(); g.moveTo(i * step, 0); g.lineTo(i * step, SIZE); g.stroke();
        g.beginPath(); g.moveTo(0, i * step); g.lineTo(SIZE, i * step); g.stroke();
      }
      for (let r = 0; r < 8; r++) for (let col = 0; col < 8; col++) {
        g.fillText(String.fromCharCode(65 + col) + (r + 1), col * step + step / 2, r * step + step / 2);
      }
      return c.toDataURL('image/png');
    }

    /* ---------------- layer operations ---------------- */
    remove() {
      const l = this.selected();
      if (!l) return;
      this.pushHistory();
      const z = this.z();
      z.layers = z.layers.filter((x) => x !== l);
      this.sel = null;
      this.changed();
    }
    move(dir) {
      const arr = this.layers();
      const i = arr.findIndex((l) => l.id === this.sel);
      const j = i + dir;
      if (i < 0 || j < 0 || j >= arr.length) return;
      this.pushHistory();
      [arr[i], arr[j]] = [arr[j], arr[i]];
      this.changed();
    }
    async duplicate() {
      const l = this.selected();
      if (!l) return;
      const d = this.serializeLayer(l);
      d.id = nid();
      d.name = l.name + ' kopya';
      if (d.type !== 'paint') { d.x += 18; d.y += 18; }
      const copy = await this.hydrate(d);
      this.add(copy);
    }
    flip() {
      const l = this.selected();
      if (!l) return;
      this.pushHistory();
      if (l.type === 'paint') {
        const c = document.createElement('canvas');
        c.width = c.height = SIZE;
        const g = c.getContext('2d');
        g.translate(SIZE, 0); g.scale(-1, 1); g.drawImage(l._canvas, 0, 0);
        const lc = l._canvas.getContext('2d');
        lc.clearRect(0, 0, SIZE, SIZE); lc.drawImage(c, 0, 0);
      } else {
        l.flipX = !l.flipX;
      }
      this.changed();
    }
    clearZone() {
      if (!this.layers().length) return;
      this.pushHistory();
      this.z().layers = [];
      this.sel = null;
      this.changed();
    }
    set(prop, value, commit) {
      const l = this.selected();
      if (!l) return;
      if (commit) this.pushHistory();
      l[prop] = value;
      if (prop === 'font') {
        document.fonts.load(`40px "${value}"`).then(() => this.changed(), () => this.changed());
      }
      this.changed(true, prop !== 'name');
    }

    /* ---------------- drawing ---------------- */
    textMetrics(ctx, l) {
      ctx.font = `${l.weight || 400} ${l.size}px "${l.font}"`;
      if ('letterSpacing' in ctx) ctx.letterSpacing = (l.spacing || 0) + 'px';
      const lines = String(l.text || '').split('\n');
      const w = Math.max(1, ...lines.map((s) => ctx.measureText(s).width));
      const h = lines.length * l.size * (l.lineHeight || 1.1);
      return { lines, w, h };
    }
    bounds(l) {
      if (l.type === 'image') return { hw: l.w / 2, hh: l.h / 2 };
      if (l.type === 'shape') return { hw: l.w / 2 + (l.strokeWidth || 0), hh: l.h / 2 + (l.strokeWidth || 0) };
      if (l.type === 'text') {
        const m = this.textMetrics(this.ctx, l);
        if (l.curve) { const r = Math.max(m.w, l.size) * 0.6; return { hw: r + l.size, hh: r + l.size }; }
        return { hw: m.w / 2 + (l.outline || 0), hh: m.h / 2 + (l.outline || 0) };
      }
      return { hw: SIZE / 2, hh: SIZE / 2 };
    }
    drawText(ctx, l) {
      const m = this.textMetrics(ctx, l);
      ctx.textAlign = 'center';
      ctx.textBaseline = 'middle';
      ctx.lineJoin = 'round';
      ctx.fillStyle = l.color;
      ctx.strokeStyle = l.outlineColor;
      ctx.lineWidth = (l.outline || 0) * 2;
      const paint = (s, x, y) => {
        if (l.outline > 0) ctx.strokeText(s, x, y);
        ctx.fillText(s, x, y);
      };
      if (!l.curve) {
        const lh = l.size * (l.lineHeight || 1.1);
        const y0 = -((m.lines.length - 1) * lh) / 2;
        m.lines.forEach((s, i) => paint(s, 0, y0 + i * lh));
        return;
      }
      // curved text (single line)
      const text = m.lines.join(' ');
      if ('letterSpacing' in ctx) ctx.letterSpacing = '0px';
      const spacing = l.spacing || 0;
      const widths = [...text].map((ch) => ctx.measureText(ch).width + spacing);
      const total = widths.reduce((a, b) => a + b, 0);
      const span = (l.curve / 100) * Math.PI;
      const r = total / Math.abs(span);
      const dir = Math.sign(span);
      let a = -span / 2;
      ctx.save();
      ctx.translate(0, dir * r);
      [...text].forEach((ch, i) => {
        const half = widths[i] / 2 / r;
        a += half * dir;
        ctx.save();
        ctx.rotate(a);
        ctx.translate(0, -dir * r);
        paint(ch, 0, 0);
        ctx.restore();
        a += half * dir;
      });
      ctx.restore();
    }
    drawLayer(ctx, l) {
      ctx.save();
      ctx.globalAlpha = clamp(l.opacity, 0, 1);
      ctx.globalCompositeOperation = l.blend || 'source-over';
      if (l.type === 'paint') {
        ctx.drawImage(l._canvas, 0, 0);
        ctx.restore();
        return;
      }
      const offsets = l.wrap ? [-SIZE, 0, SIZE] : [0];
      for (const ox of offsets) {
        ctx.save();
        ctx.translate(l.x + ox, l.y);
        ctx.rotate((l.rot * Math.PI) / 180);
        ctx.scale(l.scale * (l.flipX ? -1 : 1), l.scale);
        if (l.type === 'image') {
          ctx.drawImage(l._img, -l.w / 2, -l.h / 2, l.w, l.h);
        } else if (l.type === 'text') {
          this.drawText(ctx, l);
        } else if (l.type === 'shape') {
          const p = shapePath(l.kind, l.w, l.h);
          if (l.filled && l.kind !== 'ring' && l.kind !== 'line') { ctx.fillStyle = l.fill; ctx.fill(p); }
          if (l.strokeWidth > 0 || l.kind === 'line') {
            ctx.lineWidth = Math.max(1, l.strokeWidth);
            ctx.strokeStyle = l.strokeColor;
            ctx.lineJoin = 'round';
            ctx.lineCap = 'round';
            ctx.stroke(p);
          }
        }
        ctx.restore();
      }
      ctx.restore();
    }
    renderInto(ctx, layers) {
      for (const l of layers) if (l.visible) this.drawLayer(ctx, l);
    }
    render() {
      const ctx = this.ctx;
      ctx.clearRect(0, 0, SIZE, SIZE);
      if (this.showSkin) { ctx.fillStyle = SKIN; ctx.fillRect(0, 0, SIZE, SIZE); }
      // draw layers on a separate canvas so blend modes apply to each other, not to the skin color
      const off = this._off || (this._off = document.createElement('canvas'));
      off.width = off.height = SIZE;
      const oc = off.getContext('2d');
      oc.clearRect(0, 0, SIZE, SIZE);
      this.renderInto(oc, this.layers());
      ctx.drawImage(off, 0, 0);
      if (this.showGuides) {
        ctx.save();
        ctx.strokeStyle = 'rgba(255,255,255,.18)';
        ctx.setLineDash([4, 6]);
        ctx.beginPath();
        ctx.moveTo(SIZE / 2, 0); ctx.lineTo(SIZE / 2, SIZE);
        ctx.moveTo(0, SIZE / 2); ctx.lineTo(SIZE, SIZE / 2);
        ctx.stroke();
        ctx.restore();
      }
      const s = this.selected();
      if (s && s.type !== 'paint' && this.tool === 'move') {
        const b = this.bounds(s);
        ctx.save();
        ctx.translate(s.x, s.y);
        ctx.rotate((s.rot * Math.PI) / 180);
        ctx.strokeStyle = '#d2392f';
        ctx.lineWidth = 1.5;
        ctx.setLineDash([6, 4]);
        ctx.strokeRect(-b.hw * s.scale, -b.hh * s.scale, b.hw * 2 * s.scale, b.hh * 2 * s.scale);
        ctx.restore();
      }
    }

    exportZone(zone) {
      const z = this.zones[zone];
      if (!z || !z.layers.some((l) => l.visible)) return null;
      const c = document.createElement('canvas');
      c.width = c.height = SIZE;
      this.renderInto(c.getContext('2d'), z.layers);
      return c.toDataURL('image/png');
    }
    thumbnail() {
      const c = document.createElement('canvas');
      c.width = c.height = 128;
      const g = c.getContext('2d');
      const full = document.createElement('canvas');
      full.width = full.height = SIZE;
      this.renderInto(full.getContext('2d'), this.layers());
      g.drawImage(full, 0, 0, 128, 128);
      return c.toDataURL('image/png');
    }

    /* ---------------- changes ---------------- */
    changed(redrawLists = true, notify = true) {
      this.render();
      if (redrawLists) { this.renderLayers(); this.renderProps(); }
      if (notify) this.onChange(this.zone);
    }
    setSize(bytes) {
      if (!this.sizeEl) return;
      this.sizeEl.textContent = Math.round(bytes / 1024) + ' KB';
      this.sizeEl.classList.toggle('warn', bytes > this.maxBytes);
    }

    /* ---------------- mouse ---------------- */
    pt(e) {
      const r = this.canvas.getBoundingClientRect();
      return { x: ((e.clientX - r.left) / r.width) * SIZE, y: ((e.clientY - r.top) / r.height) * SIZE };
    }
    hit(p) {
      const arr = this.layers();
      for (let i = arr.length - 1; i >= 0; i--) {
        const l = arr[i];
        if (!l.visible || l.type === 'paint') continue;
        const b = this.bounds(l);
        const a = (-l.rot * Math.PI) / 180;
        const dx = p.x - l.x, dy = p.y - l.y;
        const lx = (dx * Math.cos(a) - dy * Math.sin(a)) / l.scale;
        const ly = (dx * Math.sin(a) + dy * Math.cos(a)) / l.scale;
        if (Math.abs(lx) <= b.hw && Math.abs(ly) <= b.hh) return l;
      }
      return null;
    }
    _bind() {
      const cv = this.canvas;
      cv.addEventListener('pointerdown', (e) => {
        cv.setPointerCapture(e.pointerId);
        const p = this.pt(e);
        if (this.tool === 'move') {
          const l = this.hit(p);
          this.sel = l ? l.id : (this.selected() && this.selected().type === 'paint' ? this.sel : null);
          if (l) {
            this.pushHistory();
            this.drag = { mode: 'move', l, ox: p.x - l.x, oy: p.y - l.y, moved: false };
          }
          this.changed(true, false);
          return;
        }
        // brush / eraser
        let l = this.selected();
        this.pushHistory();
        if (!l || l.type !== 'paint') l = this.newPaint();
        const g = l._canvas.getContext('2d');
        this.drag = { mode: 'paint', l, g, last: p };
        this.stroke(g, p, p);
        this.changed(true, false);
      });
      cv.addEventListener('pointermove', (e) => {
        if (!this.drag) return;
        const p = this.pt(e);
        if (this.drag.mode === 'move') {
          this.drag.l.x = Math.round(p.x - this.drag.ox);
          this.drag.l.y = Math.round(p.y - this.drag.oy);
          this.drag.moved = true;
          this.render();
        } else {
          this.stroke(this.drag.g, this.drag.last, p);
          this.drag.last = p;
          this.render();
        }
      });
      const end = () => {
        if (!this.drag) return;
        const d = this.drag;
        this.drag = null;
        if (d.mode === 'move' && !d.moved) { this.z().undo.pop(); return; }
        this.changed(true, true);
      };
      cv.addEventListener('pointerup', end);
      cv.addEventListener('pointercancel', end);
      cv.addEventListener('wheel', (e) => {
        const l = this.selected();
        if (!l || l.type === 'paint' || this.tool !== 'move') return;
        e.preventDefault();
        if (!this._wheelT) this.pushHistory();
        clearTimeout(this._wheelT);
        this._wheelT = setTimeout(() => { this._wheelT = null; this.changed(true, true); }, 250);
        if (e.shiftKey) l.rot = Math.round((l.rot + (e.deltaY > 0 ? 3 : -3) + 540) % 360 - 180);
        else l.scale = clamp(l.scale * (e.deltaY > 0 ? 0.95 : 1.05), 0.03, 8);
        this.render();
        this.renderProps();
      }, { passive: false });
    }
    stroke(g, a, b) {
      const br = this.brush;
      g.save();
      g.globalCompositeOperation = this.tool === 'eraser' ? 'destination-out' : 'source-over';
      g.globalAlpha = br.opacity;
      g.lineCap = 'round';
      g.lineJoin = 'round';
      g.lineWidth = br.size;
      g.strokeStyle = br.color;
      if (br.hardness < 1 && this.tool !== 'eraser') { g.shadowColor = br.color; g.shadowBlur = br.size * (1 - br.hardness); }
      g.beginPath();
      g.moveTo(a.x, a.y);
      g.lineTo(b.x + 0.01, b.y);
      g.stroke();
      g.restore();
    }
    nudge(dx, dy) {
      const l = this.selected();
      if (!l || l.type === 'paint') return;
      this.pushHistory();
      l.x += dx; l.y += dy;
      this.changed(true, true);
    }

    /* ---------------- DOM: layer list ---------------- */
    renderLayers() {
      const el = this.layersEl;
      if (!el) return;
      const arr = this.layers();
      if (!arr.length) { el.innerHTML = '<div class="muted" style="font-size:12px">Katman yok</div>'; return; }
      const names = { image: 'görsel', text: 'metin', shape: 'şekil', paint: 'çizim' };
      el.innerHTML = arr.slice().reverse().map((l) => `
        <div class="layer ${l.id === this.sel ? 'sel' : ''}" data-id="${l.id}">
          <span class="eye ${l.visible ? '' : 'off'}" data-eye="${l.id}">${l.visible ? '◉' : '○'}</span>
          <span class="lname">${esc(l.name)}</span>
          <span class="ltype">${names[l.type]}</span>
        </div>`).join('');
      el.querySelectorAll('.layer').forEach((row) => row.addEventListener('click', (e) => {
        const id = row.dataset.id;
        if (e.target.dataset.eye) {
          const l = this.layers().find((x) => x.id === id);
          this.pushHistory();
          l.visible = !l.visible;
          this.changed();
          return;
        }
        this.sel = id;
        this.changed(true, false);
      }));
    }

    /* ---------------- DOM: properties ---------------- */
    renderProps() {
      const el = this.propsEl;
      if (!el) return;
      const l = this.selected();
      const out = [];
      const range = (key, label, min, max, step, val, fmt) =>
        `<label class="prop">${label}<input type="range" data-k="${key}" min="${min}" max="${max}" step="${step}" value="${val}"><output>${fmt ? fmt(val) : val}</output></label>`;
      const color = (key, label, val) =>
        `<label class="prop">${label}<input type="color" data-k="${key}" value="${val}"><span></span></label>`;
      const select = (key, label, opts, val) =>
        `<label class="prop">${label}<select data-k="${key}">${opts.map(([v, t]) => `<option value="${v}" ${v === val ? 'selected' : ''}>${t}</option>`).join('')}</select></label>`;
      const check = (key, label, val) =>
        `<label class="chk sm"><input type="checkbox" data-k="${key}" ${val ? 'checked' : ''}> ${label}</label>`;

      if (this.tool !== 'move') {
        out.push(`<div class="panel-h">${this.tool === 'eraser' ? 'Silgi' : 'Fırça'}</div>`);
        out.push(range('b.size', 'Boyut', 1, 80, 1, this.brush.size));
        if (this.tool === 'brush') {
          out.push(range('b.hardness', 'Sertlik', 0, 1, 0.05, this.brush.hardness, (v) => Math.round(v * 100) + '%'));
          out.push(range('b.opacity', 'Yoğunluk', 0.05, 1, 0.05, this.brush.opacity, (v) => Math.round(v * 100) + '%'));
          out.push(color('b.color', 'Renk', this.brush.color));
        }
      } else if (!l) {
        out.push('<div class="panel-h">Özellikler</div><div class="muted" style="font-size:12px">Bir katman seç ya da ekle. Tekerlek: boyut, Shift+tekerlek: döndür, oklar: kaydır.</div>');
      } else {
        out.push(`<div class="panel-h">Özellikler</div>`);
        out.push(`<label class="prop">Ad<input type="text" data-k="name" value="${esc(l.name)}" maxlength="32"></label>`);
        if (l.type === 'text') {
          out.push(`<label class="prop">Metin<textarea data-k="text" maxlength="120">${esc(l.text)}</textarea></label>`);
          out.push(select('font', 'Font', FONTS.map((f) => [f, f]), l.font));
          out.push(range('size', 'Punto', 10, 220, 1, l.size));
          out.push(color('color', 'Renk', l.color));
          out.push(range('spacing', 'Aralık', -10, 40, 1, l.spacing));
          out.push(range('curve', 'Kavis', -100, 100, 1, l.curve));
          out.push(range('outline', 'Kontur', 0, 12, 0.5, l.outline));
          out.push(color('outlineColor', 'Kontur rk.', l.outlineColor));
        }
        if (l.type === 'shape') {
          out.push(select('kind', 'Şekil', SHAPES, l.kind));
          out.push(range('w', 'Genişlik', 8, 512, 1, l.w));
          out.push(range('h', 'Yükseklik', 8, 512, 1, l.h));
          out.push(range('strokeWidth', 'Çizgi', 0, 40, 1, l.strokeWidth));
          out.push(color('strokeColor', 'Çizgi rk.', l.strokeColor));
          out.push(check('filled', 'Dolgulu', l.filled));
          out.push(color('fill', 'Dolgu rk.', l.fill));
        }
        if (l.type !== 'paint') {
          out.push(range('scale', 'Ölçek', 0.03, 4, 0.01, l.scale, (v) => Math.round(v * 100) + '%'));
          out.push(range('rot', 'Açı', -180, 180, 1, l.rot, (v) => v + '°'));
          out.push(range('x', 'X', -256, 768, 1, l.x));
          out.push(range('y', 'Y', -256, 768, 1, l.y));
        }
        out.push(range('opacity', 'Opaklık', 0, 1, 0.01, l.opacity, (v) => Math.round(v * 100) + '%'));
        out.push(select('blend', 'Karışım', BLENDS, l.blend));
        if (l.type !== 'paint') out.push(check('wrap', 'Kenardan sar (yatay)', l.wrap));
      }
      el.innerHTML = out.join('');
      if (window.UI) window.UI.enhance(el);

      el.querySelectorAll('[data-k]').forEach((inp) => {
        const key = inp.dataset.k;
        const read = () => {
          if (inp.type === 'checkbox') return inp.checked;
          if (inp.type === 'range') return parseFloat(inp.value);
          return inp.value;
        };
        const isBrush = key.startsWith('b.');
        inp.addEventListener('input', () => {
          const v = read();
          const o = inp.parentElement.querySelector('output');
          if (o) {
            const k = isBrush ? key.slice(2) : key;
            o.textContent = ['scale', 'opacity', 'hardness'].includes(k) ? Math.round(v * 100) + '%' : (k === 'rot' ? v + '°' : v);
          }
          if (isBrush) { this.brush[key.slice(2)] = v; return; }
          const sl = this.selected();
          if (!sl) return;
          if (!this._editing) { this.pushHistory(); this._editing = true; }
          sl[key] = v;
          if (key === 'font') document.fonts.load(`40px "${v}"`).then(() => this.render(), () => {});
          this.render();
          if (key === 'name') this.renderLayers();
          clearTimeout(this._propT);
          this._propT = setTimeout(() => { this._editing = false; this.onChange(this.zone); }, 300);
        });
        if (inp.type === 'checkbox' || inp.tagName === 'SELECT') {
          inp.addEventListener('change', () => { this._editing = false; this.onChange(this.zone); });
        }
      });
    }
  }

  window.InkEditor = InkEditor;
  window.InkEditor.SHAPES = SHAPES;
})();
