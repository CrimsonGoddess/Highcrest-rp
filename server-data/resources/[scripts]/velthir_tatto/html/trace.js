/* Velthir Ink - drawing minigame: the artist traces the selected tattoo's outline with the needle.
 * Line: the outer outline extracted from the image (custom tattoo PNG / catalog preview image); without an image, a closed curve
 * specific to the tattoo (generated from the id). Split into as many pieces as there are rounds: each round draws one part of the tattoo.
 * Usage: VTTrace.start({ canvas, bar, onProgress, onDone(success), path | image, seed, part:[a,b], tol, maxMiss })
 */
(function () {
  'use strict';

  const W = 340, H = 290;
  const PAD = 0.12;

  function rng(seed) {
    let s = (seed >>> 0) || 1;
    return () => { s = (Math.imul(s, 1664525) + 1013904223) >>> 0; return s / 4294967296; };
  }

  // A closed, smooth, "tattoo-like" curve specific to the tattoo (when there is no image)
  function proceduralPath(seed) {
    const r = rng(seed * 2654435761);
    const n = 8 + Math.floor(r() * 5);
    const rot = r() * Math.PI * 2;
    const ctrl = [];
    for (let i = 0; i < n; i++) {
      const a = rot + (i / n) * Math.PI * 2;
      const rad = (i % 2 ? 0.46 : 1) * (0.78 + r() * 0.22);
      ctrl.push([Math.cos(a) * rad, Math.sin(a) * rad]);
    }
    const pts = [];
    const get = (i) => ctrl[(i + n) % n];
    for (let i = 0; i < n; i++) {
      const p0 = get(i - 1), p1 = get(i), p2 = get(i + 1), p3 = get(i + 2);
      for (let t = 0; t < 1; t += 1 / 10) {
        const t2 = t * t, t3 = t2 * t;
        pts.push([
          0.5 * ((2 * p1[0]) + (-p0[0] + p2[0]) * t + (2 * p0[0] - 5 * p1[0] + 4 * p2[0] - p3[0]) * t2 + (-p0[0] + 3 * p1[0] - 3 * p2[0] + p3[0]) * t3),
          0.5 * ((2 * p1[1]) + (-p0[1] + p2[1]) * t + (2 * p0[1] - 5 * p1[1] + 4 * p2[1] - p3[1]) * t2 + (-p0[1] + 3 * p1[1] - 3 * p2[1] + p3[1]) * t3),
        ]);
      }
    }
    return fit(pts);
  }

  // fits the points to the canvas proportionally (0..1)
  function fit(pts) {
    let x0 = 1e9, y0 = 1e9, x1 = -1e9, y1 = -1e9;
    for (const p of pts) { x0 = Math.min(x0, p[0]); y0 = Math.min(y0, p[1]); x1 = Math.max(x1, p[0]); y1 = Math.max(y1, p[1]); }
    const w = Math.max(1e-6, x1 - x0), h = Math.max(1e-6, y1 - y0);
    const aspect = W / H;
    // box: (1-2PAD) of the canvas, aspect preserved
    let bw = 1 - 2 * PAD, bh = 1 - 2 * PAD;
    const sc = Math.min((bw * W) / w, (bh * H) / h);
    const ox = (W - w * sc) / 2, oy = (H - h * sc) / 2;
    return pts.map((p) => [ox + (p[0] - x0) * sc, oy + (p[1] - y0) * sc]);
  }

  // Outer outline of the image: mask -> largest piece -> edge pixels -> ordering by nearest neighbor
  function imagePath(img) {
    const N = 96;
    const c = document.createElement('canvas');
    c.width = c.height = N;
    const g = c.getContext('2d', { willReadFrequently: true });
    const s = Math.min((N - 4) / img.naturalWidth, (N - 4) / img.naturalHeight);
    const dw = img.naturalWidth * s, dh = img.naturalHeight * s;
    g.clearRect(0, 0, N, N);
    g.drawImage(img, (N - dw) / 2, (N - dh) / 2, dw, dh);
    const px = g.getImageData(0, 0, N, N).data;
    let alphaVar = 0;
    for (let i = 3; i < px.length; i += 4) if (px[i] < 200) alphaVar++;
    const mask = new Uint8Array(N * N);
    if (alphaVar > N * N * 0.1) {
      for (let i = 0; i < N * N; i++) mask[i] = px[i * 4 + 3] > 70 ? 1 : 0;
    } else {
      // opaque image (catalog preview): pixels that differ from the edge color are the tattoo
      let r = 0, gg = 0, b = 0, n = 0;
      for (let i = 0; i < N; i++) for (const j of [i, (N - 1) * N + i, i * N, i * N + N - 1]) { r += px[j * 4]; gg += px[j * 4 + 1]; b += px[j * 4 + 2]; n++; }
      r /= n; gg /= n; b /= n;
      for (let i = 0; i < N * N; i++) {
        const d = Math.abs(px[i * 4] - r) + Math.abs(px[i * 4 + 1] - gg) + Math.abs(px[i * 4 + 2] - b);
        mask[i] = d > 120 ? 1 : 0;
      }
    }
    // largest connected piece
    const seen = new Uint8Array(N * N);
    let best = null;
    for (let i = 0; i < N * N; i++) {
      if (!mask[i] || seen[i]) continue;
      const comp = [];
      const stack = [i];
      seen[i] = 1;
      while (stack.length) {
        const p = stack.pop();
        comp.push(p);
        const x = p % N, y = (p / N) | 0;
        for (const [dx, dy] of [[1, 0], [-1, 0], [0, 1], [0, -1]]) {
          const nx = x + dx, ny = y + dy;
          if (nx < 0 || ny < 0 || nx >= N || ny >= N) continue;
          const q = ny * N + nx;
          if (mask[q] && !seen[q]) { seen[q] = 1; stack.push(q); }
        }
      }
      if (!best || comp.length > best.length) best = comp;
    }
    if (!best || best.length < 40) return null;
    const inComp = new Uint8Array(N * N);
    best.forEach((p) => { inComp[p] = 1; });
    const edge = [];
    for (const p of best) {
      const x = p % N, y = (p / N) | 0;
      if (x === 0 || y === 0 || x === N - 1 || y === N - 1 || !inComp[p - 1] || !inComp[p + 1] || !inComp[p - N] || !inComp[p + N]) edge.push([x, y]);
    }
    if (edge.length < 12) return null;
    // ordering: start from the top-left edge pixel and go to the nearest neighbor
    edge.sort((a, b) => a[1] - b[1] || a[0] - b[0]);
    const used = new Uint8Array(edge.length);
    const ord = [];
    let cur = 0;
    used[0] = 1; ord.push(edge[0]);
    for (let k = 1; k < edge.length; k++) {
      let bi = -1, bd = 1e9;
      for (let j = 0; j < edge.length; j++) {
        if (used[j]) continue;
        const dx = edge[j][0] - edge[cur][0], dy = edge[j][1] - edge[cur][1];
        const d = dx * dx + dy * dy;
        if (d < bd) { bd = d; bi = j; }
      }
      if (bi < 0 || bd > 36) break;          // broken: do not jump farther than 6 pixels
      used[bi] = 1; ord.push(edge[bi]); cur = bi;
    }
    if (ord.length < 14) return null;
    // thin out and smooth
    const step = Math.max(1, Math.floor(ord.length / 90));
    const pts = [];
    for (let i = 0; i < ord.length; i += step) pts.push(ord[i]);
    const sm = pts.map((p, i) => {
      const a = pts[(i - 1 + pts.length) % pts.length], b = pts[(i + 1) % pts.length];
      return [(a[0] + p[0] * 2 + b[0]) / 4, (a[1] + p[1] * 2 + b[1]) / 4];
    });
    sm.push(sm[0]);                           // close
    return fit(sm);
  }

  function loadImg(src, ms) {
    return new Promise((res) => {
      if (!src) return res(null);
      const im = new Image();
      let done = false;
      const fin = (v) => { if (!done) { done = true; res(v); } };
      im.onload = () => fin(im);
      im.onerror = () => fin(null);
      setTimeout(() => fin(null), ms || 1500);
      im.src = src;
    });
  }

  // path: { full: points (canvas px), part: this round's piece }
  async function buildPath(opts) {
    const im = await loadImg(opts.image);
    let pts = null;
    try { if (im) pts = imagePath(im); } catch (e) { pts = null; }
    if (!pts) pts = proceduralPath(opts.seed || 1);
    // the same section always gives the same result: fixed
    return pts;
  }

  function partOf(pts, a, b) {
    const i0 = Math.floor(a * (pts.length - 1)), i1 = Math.max(i0 + 3, Math.ceil(b * (pts.length - 1)));
    return pts.slice(i0, Math.min(pts.length, i1 + 1));
  }

  async function start(opts) {
    const cv = opts.canvas;
    cv.width = W; cv.height = H;
    const ctx = cv.getContext('2d');
    const full = await buildPath(opts);
    const part = partOf(full, (opts.part && opts.part[0]) || 0, (opts.part && opts.part[1]) || 1);
    const tol = opts.tol || 17;
    const g = { alive: true, idx: 0, m: null, down: false, off: 0, misses: 0, maxMiss: opts.maxMiss || 3, t0: 0, last: 0, raf: 0, flash: 0, trail: [] };

    const rect = () => cv.getBoundingClientRect();
    const pos = (e) => { const r = rect(); return [((e.clientX - r.left) / r.width) * W, ((e.clientY - r.top) / r.height) * H]; };
    const onMove = (e) => { g.m = pos(e); if (g.down && g.alive) advance(0.016); };
    const onDown = (e) => { g.down = true; g.m = pos(e); g.off = 0; e.preventDefault(); };
    const onUp = () => { g.down = false; };
    cv.addEventListener('mousemove', onMove);
    cv.addEventListener('mousedown', onDown);
    window.addEventListener('mouseup', onUp);
    const onLeave = () => { g.m = null; };
    cv.addEventListener('mouseleave', onLeave);

    g.stop = () => {
      g.alive = false;
      cancelAnimationFrame(g.raf);
      cv.removeEventListener('mousemove', onMove);
      cv.removeEventListener('mousedown', onDown);
      window.removeEventListener('mouseup', onUp);
      cv.removeEventListener('mouseleave', onLeave);
    };

    const finish = (ok) => { if (!g.alive) return; g.alive = false; g.stop(); if (opts.onDone) opts.onDone(ok); };
    const report = () => { if (opts.onProgress) opts.onProgress(g.idx / (part.length - 1), g.misses, g.maxMiss); };

    function draw(t) {
      ctx.clearRect(0, 0, W, H);
      ctx.fillStyle = '#c8977a';
      ctx.fillRect(0, 0, W, H);
      // outline of the whole tattoo (faint): this round's part bright
      ctx.lineJoin = ctx.lineCap = 'round';
      ctx.lineWidth = 3;
      ctx.strokeStyle = 'rgba(40,20,10,.22)';
      ctx.setLineDash([5, 6]);
      ctx.beginPath();
      full.forEach((p, i) => (i ? ctx.lineTo(p[0], p[1]) : ctx.moveTo(p[0], p[1])));
      ctx.stroke();
      ctx.setLineDash([]);
      ctx.strokeStyle = 'rgba(255,255,255,.85)';
      ctx.lineWidth = 5;
      ctx.beginPath();
      part.forEach((p, i) => (i ? ctx.lineTo(p[0], p[1]) : ctx.moveTo(p[0], p[1])));
      ctx.stroke();
      // drawn part: dark ink
      if (g.idx > 0) {
        ctx.strokeStyle = '#17110e';
        ctx.lineWidth = 6;
        ctx.beginPath();
        for (let i = 0; i <= g.idx; i++) (i ? ctx.lineTo(part[i][0], part[i][1]) : ctx.moveTo(part[i][0], part[i][1]));
        ctx.stroke();
      }
      // start / next point
      const nx = part[Math.min(g.idx + 1, part.length - 1)];
      const pulse = 5 + Math.sin(t / 160) * 1.6;
      ctx.fillStyle = g.idx === 0 ? '#ffe27a' : '#fff';
      ctx.beginPath(); ctx.arc(nx[0], nx[1], pulse, 0, 7); ctx.fill();
      ctx.strokeStyle = '#17110e'; ctx.lineWidth = 2; ctx.stroke();
      // needle cursor
      if (g.m) {
        ctx.fillStyle = g.down ? '#d2392f' : 'rgba(23,17,14,.7)';
        ctx.beginPath(); ctx.arc(g.m[0], g.m[1], g.down ? 5 : 4, 0, 7); ctx.fill();
        ctx.strokeStyle = '#fff'; ctx.lineWidth = 1.5; ctx.stroke();
        ctx.strokeStyle = 'rgba(23,17,14,.8)'; ctx.lineWidth = 2;
        ctx.beginPath(); ctx.moveTo(g.m[0], g.m[1]); ctx.lineTo(g.m[0] + 10, g.m[1] - 12); ctx.stroke();
      }
      if (g.flash > 0) {
        ctx.fillStyle = `rgba(210,57,47,${Math.min(0.35, g.flash)})`;
        ctx.fillRect(0, 0, W, H);
      }
    }

    function advance(dt) {
      if (!g.alive || !g.m) return;
      // look for the point closest to the points ahead on the path (a few points may be skipped on fast movement)
      let bi = -1, bd = 1e9;
      for (let i = g.idx; i < Math.min(part.length, g.idx + 14); i++) {
        const d = Math.hypot(part[i][0] - g.m[0], part[i][1] - g.m[1]);
        if (d < bd) { bd = d; bi = i; }
      }
      if (bd <= tol) {
        if (bi > g.idx) {
          if (window.VTBuzz && (bi % 6 === 0)) window.VTBuzz.contact(true);
          g.idx = bi;
          report();
        }
        g.off = Math.max(0, g.off - dt);
      } else {
        g.off += dt;
        if (g.off > 0.45) {
          g.off = 0;
          g.misses++;
          g.flash = 0.35;
          g.idx = Math.max(0, Math.floor(g.idx * 0.6));
          if (window.VTBuzz) window.VTBuzz.contact(false);
          report();
          if (g.misses > g.maxMiss) { finish(false); return; }
        }
      }
      if (g.idx >= part.length - 1) finish(true);
    }

    function loop(t) {
      if (!g.alive) return;
      if (!g.t0) { g.t0 = t; g.last = t; }
      const dt = Math.min(0.1, (t - g.last) / 1000);
      g.last = t;
      g.flash = Math.max(0, g.flash - dt * 1.4);
      if (g.down && g.m) advance(dt);
      if (!g.alive) return;
      if ((t - g.t0) / 1000 > (opts.timeLimit || 50)) { finish(false); return; }
      draw(t);
      g.raf = requestAnimationFrame(loop);
    }
    g.part = part;
    report();
    g.raf = requestAnimationFrame(loop);
    return g;
  }

  window.VTTrace = { start, proceduralPath, imagePath };
})();
