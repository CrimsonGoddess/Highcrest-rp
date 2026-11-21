/* Tattoo machine sound: no file, a coil machine buzz is synthesized with WebAudio.
   html/sounds/needle.ogg plays instead if present.
   Lua sends the volume (by distance) with the 'buzz' message; it goes silent at 0.
   The machine runs and stops by itself at short intervals (like a real artist pressing the pedal);
   on an accurate needle hit (minigame) the skin contact is heard as a brief pitch drop. */
(() => {
  const BASE_HZ = 146;
  // if html/sounds/needle.ogg (or .mp3) exists, that recording loops instead of the synthesis
  const FILES = ['sounds/needle.ogg', 'sounds/needle.mp3'];
  let fileBuf = null;
  let fileTried = false;
  let fileSrc = null;
  let ctx = null;
  let n = null;
  let level = 0;
  let gateTimer = 0;
  let idleTimer = 0;

  function noiseBuffer(c) {
    const len = c.sampleRate * 2;
    const b = c.createBuffer(1, len, c.sampleRate);
    const d = b.getChannelData(0);
    for (let i = 0; i < len; i++) d[i] = Math.random() * 2 - 1;
    return b;
  }

  function build() {
    const AC = window.AudioContext || window.webkitAudioContext;
    if (!AC) return false;
    ctx = new AC();
    const out = ctx.createGain(); out.gain.value = 0; out.connect(ctx.destination);
    const gate = ctx.createGain(); gate.gain.value = 0; gate.connect(out);
    const hp = ctx.createBiquadFilter(); hp.type = 'highpass'; hp.frequency.value = 120; hp.connect(gate);
    const lp = ctx.createBiquadFilter(); lp.type = 'lowpass'; lp.frequency.value = 5200; lp.Q.value = 0.7; lp.connect(hp);

    // armature: sawtooth + second harmonic square wave
    const saw = ctx.createOscillator(); saw.type = 'sawtooth'; saw.frequency.value = BASE_HZ;
    const sq = ctx.createOscillator(); sq.type = 'square'; sq.frequency.value = BASE_HZ * 2;
    const sqG = ctx.createGain(); sqG.gain.value = 0.2;
    const body = ctx.createGain(); body.gain.value = 0.32;
    saw.connect(body); sq.connect(sqG).connect(body); body.connect(lp);

    // contact screw clatter: band-pass noise gated at the armature speed
    const nz = ctx.createBufferSource(); nz.buffer = noiseBuffer(ctx); nz.loop = true;
    const bp = ctx.createBiquadFilter(); bp.type = 'bandpass'; bp.frequency.value = 3100; bp.Q.value = 0.9;
    const nzG = ctx.createGain(); nzG.gain.value = 0.16;
    const am = ctx.createOscillator(); am.type = 'square'; am.frequency.value = BASE_HZ;
    const amG = ctx.createGain(); amG.gain.value = 0.14;
    am.connect(amG).connect(nzG.gain);
    nz.connect(bp).connect(nzG).connect(lp);

    // slight engine wobble
    const lfo = ctx.createOscillator(); lfo.frequency.value = 5.3;
    const lfoG = ctx.createGain(); lfoG.gain.value = 1.6;
    lfo.connect(lfoG); lfoG.connect(saw.frequency); lfoG.connect(sq.frequency); lfoG.connect(am.frequency);

    [saw, sq, nz, am, lfo].forEach((o) => o.start());
    n = { out, gate, saw, sq, am, bp };
    return true;
  }

  function setPitch(hz, t) {
    const now = ctx.currentTime;
    [[n.saw, 1], [n.sq, 2], [n.am, 1]].forEach(([o, k]) => {
      o.frequency.cancelScheduledValues(now);
      o.frequency.setTargetAtTime(hz * k, now, t);
    });
  }

  // machine run / stop cycle
  function cycle(on) {
    clearTimeout(gateTimer);
    if (!ctx || level <= 0) return;
    const now = ctx.currentTime;
    n.gate.gain.cancelScheduledValues(now);
    if (on) {
      // spin-up: from low pitch to working speed
      [[n.saw, 1], [n.sq, 2], [n.am, 1]].forEach(([o, k]) => { o.frequency.setValueAtTime(BASE_HZ * 0.6 * k, now); });
      setPitch(BASE_HZ, 0.06);
      n.gate.gain.setTargetAtTime(1, now, 0.03);
      gateTimer = setTimeout(() => cycle(false), 1800 + Math.random() * 3600);
    } else {
      setPitch(BASE_HZ * 0.55, 0.12);
      n.gate.gain.setTargetAtTime(0, now, 0.07);
      gateTimer = setTimeout(() => cycle(true), 350 + Math.random() * 900);
    }
  }

  async function loadFile() {
    fileTried = true;
    for (const f of FILES) {
      try {
        const r = await fetch(f);
        if (!r.ok) continue;
        const ab = await r.arrayBuffer();
        fileBuf = await ctx.decodeAudioData(ab);
        return true;
      } catch (e) { /* try the next one */ }
    }
    return false;
  }

  function startFile() {
    if (fileSrc || !fileBuf) return;
    clearTimeout(gateTimer);
    n.gate.gain.cancelScheduledValues(ctx.currentTime);
    n.gate.gain.setValueAtTime(0, ctx.currentTime);   // silence the synthesis
    fileSrc = ctx.createBufferSource();
    fileSrc.buffer = fileBuf;
    fileSrc.loop = true;
    fileSrc.connect(n.out);
    fileSrc.start(0, Math.random() * fileBuf.duration);
  }

  function stopFile() {
    if (!fileSrc) return;
    try { fileSrc.stop(); } catch (e) { /* already stopped */ }
    fileSrc.disconnect();
    fileSrc = null;
  }

  function set(vol) {
    vol = Math.max(0, Math.min(1, +vol || 0));
    const was = level;
    level = vol;
    if (vol > 0 && !ctx && !build()) return;
    if (!ctx) return;
    clearTimeout(idleTimer);
    const now = ctx.currentTime;
    n.out.gain.cancelScheduledValues(now);
    n.out.gain.setTargetAtTime(vol * 0.5, now, 0.12);
    if (vol > 0) {
      if (ctx.state === 'suspended') ctx.resume();
      if (!fileTried) {
        loadFile().then((ok) => { if (ok && level > 0) startFile(); else if (level > 0 && was <= 0) cycle(true); });
      } else if (fileBuf) {
        startFile();
      } else if (was <= 0) {
        cycle(true);
      }
    } else {
      stopFile();
      clearTimeout(gateTimer);
      n.gate.gain.setTargetAtTime(0, now, 0.08);
      // if silent for a while, do not waste the processor
      idleTimer = setTimeout(() => { if (level <= 0 && ctx.state === 'running') ctx.suspend(); }, 2500);
    }
  }

  // needle touched the skin: brief pitch drop and a dirtier clatter
  function contact(ok) {
    if (window.VTBuzzMute) return;     // no sound in removal (laser) rounds
    if (!ctx || level <= 0) return;
    if (fileSrc) {
      const r = fileSrc.playbackRate;
      r.cancelScheduledValues(ctx.currentTime);
      r.setTargetAtTime(ok ? 0.93 : 0.86, ctx.currentTime, 0.02);
      r.setTargetAtTime(1, ctx.currentTime + 0.22, 0.08);
      return;
    }
    cycle(true);
    const now = ctx.currentTime;
    const dip = ok ? 0.9 : 0.8;
    setPitch(BASE_HZ * dip, 0.02);
    n.bp.frequency.setTargetAtTime(ok ? 2400 : 1900, now, 0.02);
    setTimeout(() => {
      if (!ctx) return;
      setPitch(BASE_HZ, 0.08);
      n.bp.frequency.setTargetAtTime(3100, ctx.currentTime, 0.08);
    }, 220);
  }

  window.VTBuzz = { set, contact, mode: () => (fileSrc ? 'file' : 'synth') };
})();
