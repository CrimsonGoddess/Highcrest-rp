/* Velthir Ink - catalog preview capture (used only while /tattoophoto runs).
 * Reads the game frame through a WebGL "game" texture (the game's CEF
 * binds the game frame instead of a texture when it sees the texParameterf sequence). Lua applies the decoration for each tattoo and
 * moves the camera to the zone's angles; here the frame is diffed against the bare frame to find the area the tattoo covers,
 * the angle with the most change is chosen, a square is cropped from the frame and returned as a small WebP.
 */
(function () {
  'use strict';

  const RES = typeof GetParentResourceName === 'function' ? GetParentResourceName() : 'velthir_tatto';
  const OUT = 256;            // output edge (px)
  const DIFF = 42;            // if the sum of channel differences exceeds this, the pixel counts as "changed"
  const MIN_PIXELS = 90;      // fewer changed pixels than this in the sampled grid = tattoo not visible
  const STEP = 2;             // diff grid step

  const VS = `
attribute vec2 pos;
varying vec2 uv;
void main() {
	uv = vec2(pos.x * 0.5 + 0.5, 0.5 - pos.y * 0.5);
	gl_Position = vec4(pos, 0.0, 1.0);
}`;
  const FS = `
precision mediump float;
varying vec2 uv;
uniform sampler2D game;
void main() {
	gl_FragColor = vec4(texture2D(game, uv).rgb, 1.0);
}`;

  let flipY = false;
  let gl = null, gameTex = null, fbo = null, outTex = null, outSize = [0, 0], broken = false;

  function shader(type, src) {
    const s = gl.createShader(type);
    gl.shaderSource(s, src);
    gl.compileShader(s);
    if (!gl.getShaderParameter(s, gl.COMPILE_STATUS)) throw new Error('capture shader');
    return s;
  }

  function init() {
    const c = document.createElement('canvas');
    c.width = 1; c.height = 1;
    gl = c.getContext('webgl', { alpha: false, antialias: false, depth: false, stencil: false });
    if (!gl) throw new Error('noWebGL');
    const p = gl.createProgram();
    gl.attachShader(p, shader(gl.VERTEX_SHADER, VS));
    gl.attachShader(p, shader(gl.FRAGMENT_SHADER, FS));
    gl.linkProgram(p);
    if (!gl.getProgramParameter(p, gl.LINK_STATUS)) throw new Error('capture program');
    gl.useProgram(p);
    const buf = gl.createBuffer();
    gl.bindBuffer(gl.ARRAY_BUFFER, buf);
    gl.bufferData(gl.ARRAY_BUFFER, new Float32Array([-1, -1, 1, -1, -1, 1, 1, 1]), gl.STATIC_DRAW);
    const loc = gl.getAttribLocation(p, 'pos');
    gl.enableVertexAttribArray(loc);
    gl.vertexAttribPointer(loc, 2, gl.FLOAT, false, 0, 0);
    gameTex = gl.createTexture();
    gl.activeTexture(gl.TEXTURE0);
    gl.bindTexture(gl.TEXTURE_2D, gameTex);
    gl.pixelStorei(gl.UNPACK_FLIP_Y_WEBGL, false);
    gl.pixelStorei(gl.UNPACK_PREMULTIPLY_ALPHA_WEBGL, false);
    gl.pixelStorei(gl.UNPACK_ALIGNMENT, 1);
    gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_WRAP_S, gl.CLAMP_TO_EDGE);
    gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_WRAP_T, gl.CLAMP_TO_EDGE);
    gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_MAG_FILTER, gl.NEAREST);
    gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_MIN_FILTER, gl.NEAREST);
    gl.texImage2D(gl.TEXTURE_2D, 0, gl.RGB, 1, 1, 0, gl.RGB, gl.UNSIGNED_BYTE, new Uint8Array(3));
    // when CEF sees these three calls back to back it swaps the texture for the game frame
    gl.texParameterf(gl.TEXTURE_2D, gl.TEXTURE_WRAP_T, gl.CLAMP_TO_EDGE);
    gl.texParameterf(gl.TEXTURE_2D, gl.TEXTURE_WRAP_T, gl.MIRRORED_REPEAT);
    gl.texParameterf(gl.TEXTURE_2D, gl.TEXTURE_WRAP_T, gl.REPEAT);
    gl.uniform1i(gl.getUniformLocation(p, 'game'), 0);
    fbo = gl.createFramebuffer();
    outTex = gl.createTexture();
  }

  function sizeOut(w, h) {
    if (outSize[0] === w && outSize[1] === h) return;
    gl.bindTexture(gl.TEXTURE_2D, outTex);
    gl.texImage2D(gl.TEXTURE_2D, 0, gl.RGBA, w, h, 0, gl.RGBA, gl.UNSIGNED_BYTE, null);
    gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_MIN_FILTER, gl.NEAREST);
    gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_MAG_FILTER, gl.NEAREST);
    gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_WRAP_S, gl.CLAMP_TO_EDGE);
    gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_WRAP_T, gl.CLAMP_TO_EDGE);
    gl.bindFramebuffer(gl.FRAMEBUFFER, fbo);
    gl.framebufferTexture2D(gl.FRAMEBUFFER, gl.COLOR_ATTACHMENT0, gl.TEXTURE_2D, outTex, 0);
    gl.bindTexture(gl.TEXTURE_2D, gameTex);
    outSize = [w, h];
  }

  const frame = () => new Promise((r) => requestAnimationFrame(() => r()));

  async function grab() {
    if (broken) throw new Error('noCapture');
    if (!gl) {
      try { init(); } catch (e) { broken = true; throw e; }
    }
    await frame(); await frame();
    const w = Math.max(1, Math.round(window.innerWidth));
    const h = Math.max(1, Math.round(window.innerHeight));
    sizeOut(w, h);
    gl.bindFramebuffer(gl.FRAMEBUFFER, fbo);
    gl.viewport(0, 0, w, h);
    gl.bindTexture(gl.TEXTURE_2D, gameTex);
    gl.drawArrays(gl.TRIANGLE_STRIP, 0, 4);
    const px = new Uint8ClampedArray(w * h * 4);
    gl.readPixels(0, 0, w, h, gl.RGBA, gl.UNSIGNED_BYTE, px);
    if (flipY) {
      const row = w * 4, tmp = new Uint8ClampedArray(row);
      for (let y = 0; y < h >> 1; y++) {
        const a = y * row, b = (h - 1 - y) * row;
        tmp.set(px.subarray(a, a + row));
        px.copyWithin(a, b, b + row);
        px.set(tmp, b);
      }
    }
    return { W: w, H: h, px };
  }

  /* ---------------- diff and crop (pure functions, testable) ---------------- */
  // Background (green screen / sky) or too dark (read error) pixel: does not count as a tattoo
  const isBg = (p, i) => {
    const r = p[i], g = p[i + 1], bl = p[i + 2];
    return (g > 140 && g > r + 35 && g > bl + 35) || (bl > 110 && bl > r + 25 && bl > g - 10) || (r + g + bl < 24);
  };

  // Pixels that wobble between two tattoo-free frames (expression, breathing, light flicker): grid cell mask, expanded by 2 cells
  function noiseMask(f1, f2) {
    const W = f1.W, H = f1.H;
    const gw = Math.ceil(W / STEP), gh = Math.ceil(H / STEP);
    const m = new Uint8Array(gw * gh);
    for (let gy = 0; gy < gh; gy++) {
      const y = gy * STEP;
      for (let gx = 0; gx < gw; gx++) {
        const i = (y * W + gx * STEP) * 4;
        const d = Math.abs(f1.px[i] - f2.px[i]) + Math.abs(f1.px[i + 1] - f2.px[i + 1]) + Math.abs(f1.px[i + 2] - f2.px[i + 2]);
        if (d > 22) m[gy * gw + gx] = 1;
      }
    }
    const out = new Uint8Array(gw * gh);
    for (let gy = 0; gy < gh; gy++) {
      for (let gx = 0; gx < gw; gx++) {
        if (!m[gy * gw + gx]) continue;
        for (let dy = -2; dy <= 2; dy++) {
          const yy = gy + dy;
          if (yy < 0 || yy >= gh) continue;
          for (let dx = -2; dx <= 2; dx++) {
            const xx = gx + dx;
            if (xx >= 0 && xx < gw) out[yy * gw + xx] = 1;
          }
        }
      }
    }
    return out;
  }

  // Finds the changed area between the bare frame and the tattooed frame: { score, box, reg, gw, gh }.
  // Changed pixels are grouped into nearby pieces; the largest piece is the tattoo (scattered noise is dropped).
  function analyze(shot, bare) {
    if (!shot || !bare || shot.W !== bare.W || shot.H !== bare.H) return { score: 0, box: null };
    const W = shot.W, H = shot.H, a = shot.px, b = bare.px;
    const gw = Math.ceil(W / STEP), gh = Math.ceil(H / STEP);
    const mask = new Uint8Array(gw * gh);
    for (let gy = 0; gy < gh; gy++) {
      const y = gy * STEP;
      for (let gx = 0; gx < gw; gx++) {
        const i = (y * W + gx * STEP) * 4;
        if (isBg(a, i) || isBg(b, i)) continue;
        if (bare.noise && bare.noise[gy * gw + gx]) continue;
        const d = Math.abs(a[i] - b[i]) + Math.abs(a[i + 1] - b[i + 1]) + Math.abs(a[i + 2] - b[i + 2]);
        if (d > DIFF) mask[gy * gw + gx] = 1;
      }
    }
    // drop isolated noise pixels: at least 5 neighbors must have changed
    const keep = new Uint8Array(gw * gh);
    let total = 0;
    for (let gy = 1; gy < gh - 1; gy++) {
      for (let gx = 1; gx < gw - 1; gx++) {
        if (!mask[gy * gw + gx]) continue;
        let n = 0;
        for (let dy = -1; dy <= 1; dy++) for (let dx = -1; dx <= 1; dx++) n += mask[(gy + dy) * gw + gx + dx];
        if (n >= 5) { keep[gy * gw + gx] = 1; total++; }
      }
    }
    if (total < MIN_PIXELS) return { score: total, box: null };
    // pieces: merge the remaining cells by expanding 3 cells (6 px), pick the piece with the most cells
    const R = 8;       // thin / scattered drawings (flames, text) should count as one piece
    const dil = new Uint8Array(gw * gh);
    for (let gy = 0; gy < gh; gy++) {
      for (let gx = 0; gx < gw; gx++) {
        if (!keep[gy * gw + gx]) continue;
        for (let dy = -R; dy <= R; dy++) {
          const yy = gy + dy;
          if (yy < 0 || yy >= gh) continue;
          for (let dx = -R; dx <= R; dx++) {
            const xx = gx + dx;
            if (xx >= 0 && xx < gw) dil[yy * gw + xx] = 1;
          }
        }
      }
    }
    const label = new Int32Array(gw * gh);
    let bestLabel = 0, bestCount = 0, nl = 0;
    const stack = [];
    for (let i0 = 0; i0 < gw * gh; i0++) {
      if (!dil[i0] || label[i0]) continue;
      nl++;
      let count = 0;
      stack.length = 0;
      stack.push(i0);
      label[i0] = nl;
      while (stack.length) {
        const p = stack.pop();
        if (keep[p]) count++;
        const x = p % gw, y = (p / gw) | 0;
        if (x > 0 && dil[p - 1] && !label[p - 1]) { label[p - 1] = nl; stack.push(p - 1); }
        if (x < gw - 1 && dil[p + 1] && !label[p + 1]) { label[p + 1] = nl; stack.push(p + 1); }
        if (y > 0 && dil[p - gw] && !label[p - gw]) { label[p - gw] = nl; stack.push(p - gw); }
        if (y < gh - 1 && dil[p + gw] && !label[p + gw]) { label[p + gw] = nl; stack.push(p + gw); }
      }
      if (count > bestCount) { bestCount = count; bestLabel = nl; }
    }
    if (bestCount < MIN_PIXELS && total < MIN_PIXELS) return { score: bestCount, box: null };
    // if the largest piece is insufficient (very scattered tattoo) all changed areas are taken together
    const useAll = bestCount < MIN_PIXELS;
    const reg = new Uint8Array(gw * gh);
    const cols = new Int32Array(gw), rows = new Int32Array(gh);
    for (let i = 0; i < gw * gh; i++) {
      if (useAll ? !dil[i] : label[i] !== bestLabel) continue;
      reg[i] = 1;
      if (keep[i]) { cols[i % gw]++; rows[(i / gw) | 0]++; }
    }
    if (useAll) bestCount = total;
    // cut 1.5% from the tails (edge flicker)
    const trim = (hist, n) => {
      const cut = n * 0.015;
      let lo = 0, hi = hist.length - 1, s2 = 0;
      while (lo < hi && s2 + hist[lo] <= cut) { s2 += hist[lo]; lo++; }
      s2 = 0;
      while (hi > lo && s2 + hist[hi] <= cut) { s2 += hist[hi]; hi--; }
      return [lo, hi];
    };
    const [x0, x1] = trim(cols, bestCount);
    const [y0, y1] = trim(rows, bestCount);
    return { score: bestCount, box: [x0 * STEP, y0 * STEP, (x1 + 1) * STEP, (y1 + 1) * STEP], reg, gw, gh };
  }

  // SEPARATES the tattoo from the character: only changed pixels remain (skin, body and background transparent), cropped to a square box.
  // Opacity comes from the size of the difference; color is the pixel in the tattooed frame.
  function cutout(shot, bare, r) {
    const [x0, y0, x1, y1] = r.box;
    const bw = x1 - x0, bh = y1 - y0;
    let side = Math.max(bw, bh) * 1.12 + 8;
    side = Math.max(side, 64);
    side = Math.min(side, Math.min(shot.W, shot.H));
    let sx = Math.round((x0 + x1) / 2 - side / 2), sy = Math.round((y0 + y1) / 2 - side / 2);
    side = Math.round(side);
    sx = Math.max(0, Math.min(shot.W - side, sx));
    sy = Math.max(0, Math.min(shot.H - side, sy));
    const img = new ImageData(side, side);
    const o = img.data, a = shot.px, b = bare.px;
    const alphas = [];
    for (let y = 0; y < side; y++) {
      for (let x = 0; x < side; x++) {
        const X = sx + x, Y = sy + y;
        const gi = ((Y / STEP) | 0) * r.gw + ((X / STEP) | 0);
        if (!r.reg[gi]) continue;
        if (bare.noise && bare.noise[gi]) continue;
        const i = (Y * shot.W + X) * 4;
        if (isBg(a, i) || isBg(b, i)) continue;
        // tattoo = ink on top of the skin: shot = bare * (1 - alpha) + ink * alpha.
        // Alpha is computed from the channel ratios for darkening (black / colored ink) and lightening (white ink).
        let dark = 0, light = 0;
        for (let c = 0; c < 3; c++) {
          const bc = b[i + c], sc = a[i + c];
          dark = Math.max(dark, (bc - sc) / Math.max(bc, 1));
          light = Math.max(light, (sc - bc) / Math.max(255 - bc, 1));
        }
        const al = Math.max(dark, light);
        if (al < 0.14) continue;
        const j = (y * side + x) * 4;
        for (let c = 0; c < 3; c++) {
          const ink = (a[i + c] - (1 - Math.min(1, al)) * b[i + c]) / Math.min(1, al);
          o[j + c] = Math.max(0, Math.min(255, Math.round(ink)));
        }
        o[j + 3] = Math.round(Math.min(1, al) * 255);
        alphas.push(o[j + 3]);
      }
    }
    // the game shows the tattoo semi-transparent on the skin; in the image the ink should be fully opaque: opacity is scaled up relative to the 95th-percentile slice
    if (alphas.length) {
      alphas.sort((p, q) => p - q);
      const ref = Math.max(110, alphas[Math.floor(alphas.length * 0.95)]);
      for (let k = 3; k < o.length; k += 4) {
        if (!o[k]) continue;
        o[k] = Math.min(255, Math.round(Math.pow(o[k] / ref, 0.85) * 255));
      }
    }
    const full = document.createElement('canvas');
    full.width = full.height = side;
    full.getContext('2d').putImageData(img, 0, 0);
    const out = document.createElement('canvas');
    out.width = out.height = OUT;
    const g = out.getContext('2d');
    g.imageSmoothingQuality = 'high';
    g.drawImage(full, 0, 0, side, side, 0, 0, OUT, OUT);
    let url = out.toDataURL('image/webp', 0.88);
    if (!/^data:image\/webp/.test(url)) url = out.toDataURL('image/png');
    return url;
  }

  window.__velthirCapture = { analyze, cutout, grab };

  /* ---------------- talking to Lua ---------------- */
  const bare = {};
  let best = null;
  // when capture ends the frame buffers and WebGL context are released. Not right after pcapFinish: Lua uses the same bare frames
  // for the next tattoos in the same zone; if no new pcap message arrives for a while the session is considered over.
  let idleTimer = null;
  function release() {
    idleTimer = null;
    for (const k of Object.keys(bare)) delete bare[k];
    best = null;
    if (gl) {
      const ext = gl.getExtension('WEBGL_lose_context');
      if (ext) ext.loseContext();
      gl = null; gameTex = null; fbo = null; outTex = null; outSize = [0, 0];
    }
  }

  function reply(o) {
    fetch(`https://${RES}/pcapRes`, { method: 'POST', headers: { 'Content-Type': 'application/json; charset=UTF-8' }, body: JSON.stringify(o) }).catch(() => {});
  }

  window.addEventListener('message', async (ev) => {
    const m = ev.data || {};
    if (!m.action || m.action.indexOf('pcap') !== 0) return;
    clearTimeout(idleTimer); idleTimer = null;
    try {
      if (m.action === 'pcapReset') {
        for (const k of Object.keys(bare)) delete bare[k];
        best = null;
        flipY = !!m.flip;
        return reply({ ok: true });
      }
      if (m.action === 'pcapBare') {
        const f1 = await grab();
        await new Promise((r) => setTimeout(r, 320));
        const f2 = await grab();
        f1.noise = noiseMask(f1, f2);
        bare[m.view] = f1;
        return reply({ ok: true, w: f1.W, h: f1.H });
      }
      if (m.action === 'pcapShot') {
        const f = await grab();
        const r = analyze(f, bare[m.view]);
        if (!best || r.score > best.score) best = { score: r.score, r, frame: f, bare: bare[m.view], view: m.view };
        return reply({ ok: true, score: r.score });
      }
      if (m.action === 'pcapFinish') {
        const b = best;
        best = null;
        idleTimer = setTimeout(release, 30000);
        if (!b || !b.r || !b.r.box) return reply({ ok: true, empty: true, score: b ? b.score : 0 });
        // sideOnly: only which angle (front / back) it is visible from is requested, no image is produced
        if (m.sideOnly) return reply({ ok: true, view: b.view, score: b.score, side: true });
        return reply({ ok: true, data: cutout(b.frame, b.bare, b.r), score: b.score, view: b.view });
      }
    } catch (e) {
      reply({ ok: false, err: String((e && e.message) || e) });
    }
  });
})();
