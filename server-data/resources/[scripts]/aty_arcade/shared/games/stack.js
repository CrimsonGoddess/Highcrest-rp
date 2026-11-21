// Sky Stack (cabinet game, Phase 3): our own block-stacking timing game. A slab slides left and right above the tower, bouncing at
// the field edges; drop it and whatever hangs over the slab below is cut off and falls away, so the next slab is only as wide as
// what is left, and it slides faster the higher the tower gets. A drop within a hair of the slab below is PERFECT: nothing is cut,
// the combo grows, and from the third perfect in a row the slab widens a little again. Nothing left to stand on = the run ends.
// Deterministic core (see core.js): integer fixed point (16 sub-units per pixel of a 256 px wide field); the side every slab
// enters from alternates, the first side and each start offset come from the seed.
//   input   1 / 5 = drop (a press during the short settle after a drop is ignored, so a held or mashed key drops once);
//           everything else is ignored
//   score   10 per slab placed + 10 x the combo (10 at most) for a perfect drop
;(function (root) {
  const Games = root.ArcadeGames

  const SUB = 16 // sub-units per pixel
  const FIELD = 256 * SUB // the slabs bounce between 0 and FIELD
  const START_W = 112 * SUB // the first slab's width, also the most a perfect streak grows it back to
  const SLAB_H = 12 // pixels (drawing only)
  const MIN_W = SUB // less than a pixel left to stand on = the run ends
  const TOL = 3 * SUB // a drop at most this far off the slab below is perfect
  const GROW = 4 * SUB // a perfect from the GROW_AFTER-th in a row on widens the slab by this much
  const GROW_AFTER = 3
  const START_SPEED = 20 // sub-units per tick (50 Hz): 62.5 px/s, one more every 4 floors
  const MAX_SPEED = 80 // reached at floor 240; half of it stays below TOL, so a perfect drop always exists
  const SETTLE = 10 // ticks after a drop: the new slab waits, presses are ignored
  const FLASH = 40 // ticks the PERFECT flash lasts (drawing only)
  const CHIP_G = 3 // a cut-off piece falls with this gravity, sub/tick^2
  const CHIP_LIFE = 50
  const DEATH = 45 // ticks between the miss and the end of the run (the slab falls)
  const MAX_COMBO = 10

  const speedFor = (height) => Math.min(MAX_SPEED, START_SPEED + (height >> 2))

  /** the next slab: as wide as the top of the tower, entering from the other side than the last one */
  function spawn(s) {
    const top = s.tower[s.tower.length - 1]
    const range = FIELD - top.w
    const jitter = s.next() % ((range >> 2) + 1)
    s.w = top.w
    s.dir = (s.height + s.side) & 1 ? -1 : 1
    s.x = s.dir > 0 ? jitter : range - jitter
    s.speed = speedFor(s.height)
    s.settle = SETTLE
  }

  function drop(s) {
    const top = s.tower[s.tower.length - 1]
    const lv = s.tower.length
    const dx = s.x - top.x
    const tol = Math.min(TOL, s.w >> 2) // a slab narrower than 4 x TOL needs a quarter of its width
    s.dropTick = s.ticks
    if (dx <= tol && dx >= -tol) {
      // perfect: lands exactly on the slab below, a streak widens it again
      s.combo++
      s.perfects++
      let x = top.x
      let w = s.w
      let grew = 0
      if (s.combo >= GROW_AFTER && w < START_W) {
        grew = Math.min(GROW, START_W - w)
        w += grew
        x = Math.max(0, Math.min(FIELD - w, x - (grew >> 1)))
      }
      s.bonus = 10 * Math.min(s.combo, MAX_COMBO)
      s.grew = grew
      s.flash = FLASH
      s.score += 10 + s.bonus
      s.tower.push({ x, w, p: 1 })
    } else {
      s.combo = 0
      s.flash = 0
      const l = Math.max(s.x, top.x)
      const r = Math.min(s.x + s.w, top.x + top.w)
      if (r - l < MIN_W) {
        // missed: the whole slab falls, the run ends when it is gone
        s.chips.push({ x: s.x, w: s.w, lv, fy: 0, vy: 0, side: dx > 0 ? 1 : -1, life: DEATH })
        s.dead = DEATH
        return
      }
      // the part hanging over the slab below falls away
      if (s.x < l) s.chips.push({ x: s.x, w: l - s.x, lv, fy: 0, vy: 0, side: -1, life: CHIP_LIFE })
      if (s.x + s.w > r) s.chips.push({ x: r, w: s.x + s.w - r, lv, fy: 0, vy: 0, side: 1, life: CHIP_LIFE })
      s.score += 10
      s.tower.push({ x: l, w: r - l, p: 0 })
    }
    s.height++
    spawn(s)
  }

  /** the autopilot's aim for the current floor: mostly dead on, sometimes a few pixels off (more often the higher it gets) */
  function aim(s) {
    let h = (s.seed ^ Math.imul(s.height + 1, 0x9e3779b1)) >>> 0
    h = Math.imul(h ^ (h >>> 16), 0x45d9f3b)
    h = Math.imul(h ^ (h >>> 16), 0x45d9f3b)
    h = (h ^ (h >>> 16)) >>> 0
    if (h % 100 < Math.max(20, 70 - s.height)) return 0
    const px = 4 + ((h >>> 8) % (3 + (s.height >> 2)))
    return (h & 0x10000 ? px : -px) * SUB
  }

  Games.register({
    key: 'stack',
    tickMs: 20,
    SUB,
    FIELD,
    START_W,
    SLAB_H,
    TOL,
    GROW_AFTER,
    SETTLE,
    FLASH,
    CHIP_LIFE,
    DEATH,

    create(seed) {
      const next = Games.rng(seed)
      const s = {
        seed: seed >>> 0,
        next,
        tower: [{ x: (FIELD - START_W) >> 1, w: START_W, p: 0 }], // [0] = the base, every placed slab after it
        height: 0, // slabs placed
        x: 0, // the sliding slab: left edge, width, direction, sub-units per tick
        w: START_W,
        dir: 1,
        speed: START_SPEED,
        side: next() & 1,
        settle: 0,
        queued: 0, // a drop pressed before this tick
        dropTick: 0,
        chips: [], // the falling cut-off pieces { x, w, lv, fy, vy, side, life }
        combo: 0,
        perfects: 0,
        bonus: 0,
        grew: 0,
        flash: 0,
        dead: 0,
        score: 0,
        over: false,
        ticks: 0,
      }
      spawn(s)
      return s
    },

    input(s, code) {
      if ((code === 1 || code === 5) && !s.dead && !s.over && s.settle === 0) s.queued = 1
    },

    tick(s) {
      if (s.over) return
      s.ticks++
      for (let i = s.chips.length - 1; i >= 0; i--) {
        const c = s.chips[i]
        c.vy += CHIP_G
        c.fy += c.vy
        if (--c.life <= 0) s.chips.splice(i, 1)
      }
      if (s.flash > 0) s.flash--
      if (s.dead) {
        if (--s.dead === 0) s.over = true
        return
      }
      if (s.queued) {
        s.queued = 0
        drop(s)
        return
      }
      if (s.settle > 0) {
        s.settle--
        return
      }
      const max = FIELD - s.w
      s.x += s.dir * s.speed
      if (s.x < 0) {
        s.x = -s.x
        s.dir = 1
      } else if (s.x > max) {
        s.x = 2 * max - s.x
        s.dir = -1
      }
    },

    over(s) {
      return s.over
    },

    score(s) {
      return s.score
    },

    /** autopilot: drop when the slab is closest to its aim over the slab below (the attract demo, the DevMode bot) */
    pilot(s) {
      if (s.over || s.dead || s.settle > 0 || s.queued) return []
      const top = s.tower[s.tower.length - 1]
      const target = Math.max(0, Math.min(FIELD - s.w, top.x + aim(s)))
      const d = (s.x - target) * 2
      return d <= s.speed && d >= -s.speed ? [1] : []
    },
  })
})(typeof globalThis !== 'undefined' ? globalThis : this)
