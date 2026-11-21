// Cavern Drift (cabinet game, Phase 3): our own one-button cave flyer. A little glider holds its place on the screen while an
// endless tunnel scrolls past from right to left; holding the button fires its lift engine, letting go lets it sink. The tunnel
// wanders up and down, narrows slowly the farther it goes, and now and then a pair of rock teeth (one hanging, one standing) or a
// floating boulder sits in the way, always with a passage left open. Crystals float in the gap. One touch of rock ends the run.
// Deterministic core (see core.js): integer fixed point, 16 sub-units per pixel. The tunnel is a ring buffer of 8 px columns
// (ceiling, floor, an optional boulder, an optional crystal), generated from the seed one column at a time as it scrolls in, so
// the per-tick work never depends on how far the run went: one new column at most, a collision check over the 2-3 columns the
// glider overlaps.
//   input   1 / 5 = climb while held (either one); 11 / 15 = their releases; everything else is ignored. The glider floats for
//           the first 2 s (the tunnel already scrolling) until the first press, so a player who starts late is not punished
//   speed   2 px per tick at the start, a little faster every 32 columns up to 3.5 px; the gap narrows from 224 to 104 px
//   score   1 per column flown + 25 per crystal
;(function (root) {
  const Games = root.ArcadeGames

  const SUB = 16 // sub-units per pixel
  const COL = 8 // pixels per tunnel column
  const COLS = COL * SUB // a column in sub-units: 128, so `pos >> 7` = columns scrolled
  const VIEW_COLS = 64 // 512 px of tunnel on the screen
  const RING = 72 // the columns kept: the one just left of the screen, the 65 on it, the one or two generated ahead (+ room to spare)
  const AHEAD = (VIEW_COLS + 2) * COLS // columns are generated up to this far right of the screen's left edge
  const FIELD_H = 352 // pixels, the cave's full height (the walls never reach the field edges)
  const EDGE = 14 // the walls keep at least this much rock to the field edges
  const GX = 112 // the glider's fixed x on the screen, pixels (a whole number of columns)
  const GW = 7 // its hitbox half width / half height, pixels (the drawn glider is a bit bigger: a graze that looks clean is clean)
  const GH = 3
  const LIFT = 5 // sub/tick^2 up while the button is held (50 Hz)
  const FALL = 4 // sub/tick^2 down while it is not
  const VMAX = 52 // terminal speed both ways, sub/tick (3.25 px/tick)
  const SPEED0 = 32 // scroll speed, sub/tick: 2 px/tick = 100 px/s at the start, one more every 32 columns
  const MAX_SPEED = 56 // reached at column 768
  const GAP0 = 224 // the gap between the walls at the start, pixels; it loses 3 px every 32 columns
  const MIN_GAP = 104 // reached at column 1280; 17 x the hitbox height
  const CV_ACC = 6 // the centre line's slope changes at most this much per column (sub-units), so it bends smoothly
  const PAIR = 1 // obstacle kinds: a hanging and a standing tooth facing each other
  const ROCK = 2 // a boulder floating in the gap
  const PAIR_LEN = 7 // columns; the tips are closest at the middle one
  const OPEN = 60 // the opening between the tips at their closest, pixels
  const PULL = 12 // the tips recede this much per column away from the middle
  const ROCK_LEN = 7
  const ROCK_H = 18 // the boulder's half height at its middle column; d columns off it: ROCK_H - d (d + 1)
  const PASS = 52 // the passage beside a boulder is at least this tall
  const START_CALM = 72 // no obstacle in the first columns (the first one reaches the glider ~4.5 s in)
  const OB_CHANCE = 40 // of 256: the chance per column that an obstacle starts once the calm after the last one is over
  const GEM_FROM = 24 // no free crystal in the first columns
  const GEM_CHANCE = 14 // of 256: a free-floating crystal in a column without an obstacle
  const GEM_R = 6 // a crystal's pickup radius, pixels
  const GEM_SCORE = 25
  const HOVER = 100 // ticks the glider floats at the start before gravity takes it (a press ends this at once)
  const DEATH = 50 // ticks between the crash and the end of the run (the wreck bursts apart)

  /** the next column of the tunnel, at ring index head % RING */
  function gen(s) {
    const c = s.head
    const i = c % RING
    s.head = c + 1
    const gap = Math.max(MIN_GAP, GAP0 - ((c * 3) >> 5))
    const half = gap >> 1
    const lo = (EDGE + half) * SUB // the centre line stays where both walls keep EDGE to the field edges
    const hi = (FIELD_H - EDGE - half) * SUB

    // the centre line eases toward a target height from the seed; a new target (and slope) once it is reached
    if ((s.dir > 0 && s.cy >= s.ty) || (s.dir < 0 && s.cy <= s.ty)) {
      s.ty = lo + (s.next() % (hi - lo + 1))
      s.dir = s.ty >= s.cy ? 1 : -1
      s.slope = (1 + (s.next() % (2 + Math.min(2, c >> 8)))) * SUB // 1..2 px per column at first, 1..4 later
    }
    const want = s.dir * s.slope
    if (s.cv < want) s.cv = Math.min(want, s.cv + CV_ACC)
    else if (s.cv > want) s.cv = Math.max(want, s.cv - CV_ACC)
    s.cy += s.cv
    if (s.cy < lo) {
      s.cy = lo
      s.cv = 0
    } else if (s.cy > hi) {
      s.cy = hi
      s.cv = 0
    }

    // the walls, a little rough (0..3 px each), from one draw per column
    const r = s.next()
    const mid = s.cy >> 4
    let top = mid - half + (r & 3)
    let bot = mid + half - ((r >>> 2) & 3)
    let rt = 0
    let rb = 0
    let gem = 0
    if (s.obLeft === 0) {
      if (s.calm > 0) s.calm--
      else if (((r >>> 8) & 255) < OB_CHANCE) start(s, c, half)
      if (s.obLeft === 0 && c >= GEM_FROM && ((r >>> 16) & 255) < GEM_CHANCE) {
        const span = half - 18
        gem = mid + ((r >>> 24) % (2 * span + 1)) - span
      }
    }
    if (s.obLeft > 0) {
      // the obstacle being laid, relative to this column's centre so it bends with the cave
      const d = Math.abs(s.obLen - s.obLeft - (s.obLen >> 1)) // columns from its middle
      const oc = mid + s.obOff
      if (s.obKind === PAIR) {
        top = Math.max(top, oc - (OPEN >> 1) - d * PULL)
        bot = Math.min(bot, oc + (OPEN >> 1) + d * PULL)
      } else {
        const rh = ROCK_H - d * (d + 1)
        rt = oc - rh
        rb = oc + rh
      }
      if (d === 0 && s.obGem) gem = mid + s.obGemOff
      if (--s.obLeft === 0) s.calm = s.obCalm
    }
    s.ceil[i] = top
    s.floor[i] = bot
    s.rt[i] = rt
    s.rb[i] = rb
    s.gem[i] = gem
  }

  /** an obstacle starts at column c: its kind, where its opening is, whether a crystal waits in it, the calm after it */
  function start(s, c, half) {
    const v = s.next()
    s.obKind = v & 1 ? ROCK : PAIR
    s.obLen = s.obKind === ROCK ? ROCK_LEN : PAIR_LEN
    s.obLeft = s.obLen
    s.obGem = (v >>> 1) & 1 // half of them hold a crystal in their opening
    if (s.obKind === PAIR) {
      // the opening somewhere in the gap, 10 px of tooth left on the shorter side at least
      const span = half - (OPEN >> 1) - 10
      s.obOff = ((v >>> 8) % (2 * span + 1)) - span
      s.obGemOff = s.obOff
    } else {
      // the boulder hugs one side and leaves a passage of at least PASS on the other
      const pass = PASS + ((v >>> 8) % ((half >> 1) + 1))
      const off = half - pass - ROCK_H
      const below = (v >>> 2) & 1
      s.obOff = below ? off : -off
      s.obGemOff = below ? half - (pass >> 1) : (pass >> 1) - half
    }
    s.obCalm = Math.max(8, 18 - (c >> 7)) + ((v >>> 16) % 8) // columns before the next one may start
  }

  /** walls, teeth, boulders and crystals in the columns the glider's hitbox overlaps */
  function touch(s) {
    const gx = s.pos + GX * SUB
    const y0 = s.y - GH * SUB
    const y1 = s.y + GH * SUB
    const reach = (GH + GEM_R) * SUB
    for (let c = (gx - GW * SUB) >> 7, last = (gx + GW * SUB) >> 7; c <= last; c++) {
      const i = c % RING
      if (y0 < s.ceil[i] * SUB || y1 > s.floor[i] * SUB || (s.rb[i] > s.rt[i] && y1 > s.rt[i] * SUB && y0 < s.rb[i] * SUB)) {
        s.dead = DEATH
        return
      }
      const g = s.gem[i]
      if (g) {
        const d = g * SUB - s.y
        if (d < reach && d > -reach) {
          s.gem[i] = 0
          s.crystals++
          s.score += GEM_SCORE
          s.gemTick = s.ticks
        }
      }
    }
  }

  /** the autopilot's whim for a stretch of 4 columns: a hash of the seed and the stretch, never the game's rng */
  function whim(s, n) {
    let h = (s.seed ^ Math.imul(n + 1, 0x9e3779b1)) >>> 0
    h = Math.imul(h ^ (h >>> 16), 0x45d9f3b)
    h = Math.imul(h ^ (h >>> 16), 0x45d9f3b)
    return (h ^ (h >>> 16)) >>> 0
  }

  /**
   * should the autopilot climb now: it aims at the middle of the band that stays open (with room to spare) over the next few
   * columns, passing a boulder on the side it is already on unless that passage is tight, judges where its own drift takes it and
   * holds when it would end up below the aim. Imperfect on purpose: the aim is a few pixels off (more so the farther it gets) and
   * now and then it dozes for a stretch of 4 columns, keeping whatever it was doing (more often the farther it gets), which sooner
   * or later meets a wall.
   */
  function wantClimb(s) {
    const gc = (s.pos + GX * SUB) >> 7
    const look = 7 + (s.speed >> 4) // 9..10 columns, farther at a higher speed
    let lo = 0
    let hi = FIELD_H
    let side = 0 // a boulder ahead: 1 = pass above it, 2 = below (decided at its first column, kept for the rest)
    for (let c = gc; c <= gc + look; c++) {
      const i = c % RING
      let a = s.ceil[i]
      let b = s.floor[i]
      if (s.rb[i] > s.rt[i]) {
        if (side === 0) {
          side = s.y * 2 < (s.rt[i] + s.rb[i]) * SUB ? 1 : 2
          if (side === 1 && s.rt[i] - a < 2 * (GH + 6)) side = 2
          else if (side === 2 && b - s.rb[i] < 2 * (GH + 6)) side = 1
        }
        if (side === 1) b = Math.min(b, s.rt[i])
        else a = Math.max(a, s.rb[i])
      }
      const nlo = Math.max(lo, a)
      const nhi = Math.min(hi, b)
      if (c > gc && nhi - nlo < 2 * (GH + 15)) break // no straight line with room to spare from here on: aim at what is open so far
      lo = nlo
      hi = nhi
    }
    const h = whim(s, gc >> 2)
    if ((h >>> 12) % 1000 < Math.min(150, gc >> 6)) return s.up !== 0 || s.act !== 0 // dozing
    const e = Math.min(12, 2 + (gc >> 7))
    const target = (((lo + hi) >> 1) + (h % (2 * e + 1)) - e) * SUB
    const k = (h >>> 22) & 1 ? 7 : 4 // how many ticks of its own drift it allows for
    return s.y + s.vy * k > target
  }

  Games.register({
    key: 'cavern',
    tickMs: 20,
    SUB,
    COL,
    COLS,
    VIEW_COLS,
    RING,
    FIELD_H,
    GX,
    GW,
    GH,
    LIFT,
    FALL,
    VMAX,
    SPEED0,
    MAX_SPEED,
    GEM_R,
    HOVER,
    DEATH,

    create(seed) {
      const s = {
        seed: seed >>> 0,
        next: Games.rng(seed),
        ceil: new Int32Array(RING), // per column (ring index = column % RING), pixels from the field top: the ceiling's lower edge,
        floor: new Int32Array(RING), // the floor's upper edge,
        rt: new Int32Array(RING), // a boulder's top and bottom (rb > rt: there is one),
        rb: new Int32Array(RING),
        gem: new Int32Array(RING), // a crystal's centre height (0: none)
        head: 0, // columns generated
        cy: (FIELD_H >> 1) * SUB, // the centre line (sub-units), its slope per column, its target, the direction to it
        cv: 0,
        ty: (FIELD_H >> 1) * SUB,
        dir: 1,
        slope: SUB,
        calm: START_CALM, // columns before an obstacle may start
        obKind: 0, // the obstacle being laid: kind, length, columns left, offset of its opening / boulder from the centre line,
        obLen: 0, // a crystal in it (and where), the calm after it
        obLeft: 0,
        obOff: 0,
        obGem: 0,
        obGemOff: 0,
        obCalm: 0,
        pos: 0, // the tunnel scrolled, sub-units
        speed: SPEED0,
        y: (FIELD_H >> 1) * SUB, // the glider's centre height and vertical speed, sub-units (down is positive)
        vy: 0,
        up: 0, // 1 / 5 held
        act: 0,
        hover: HOVER,
        dist: 0, // columns flown
        crystals: 0,
        gemTick: -100, // the tick the last crystal was taken (drawing only)
        dead: 0,
        score: 0,
        over: false,
        ticks: 0,
      }
      while (s.head * COLS < AHEAD) gen(s)
      return s
    },

    input(s, code) {
      if (code === 1 || code === 5) {
        if (code === 1) s.up = 1
        else s.act = 1
        s.hover = 0 // the first climb ends the hover
      } else if (code === 11) s.up = 0
      else if (code === 15) s.act = 0
    },

    tick(s) {
      if (s.over) return
      s.ticks++
      if (s.dead) {
        if (--s.dead === 0) s.over = true
        return
      }
      if (s.hover > 0) s.hover--
      else {
        if (s.up || s.act) s.vy = Math.max(-VMAX, s.vy - LIFT)
        else s.vy = Math.min(VMAX, s.vy + FALL)
        s.y += s.vy
      }
      s.speed = Math.min(MAX_SPEED, SPEED0 + (s.dist >> 5))
      s.pos += s.speed
      while (s.head * COLS < s.pos + AHEAD) gen(s) // one column at most: the speed stays below a column per tick
      const d = s.pos >> 7
      if (d > s.dist) {
        s.score += d - s.dist
        s.dist = d
      }
      touch(s)
    },

    over(s) {
      return s.over
    },

    score(s) {
      return s.score
    },

    /** autopilot: hold to climb when below its aim, let go when above (the attract demo, the DevMode bot) */
    pilot(s) {
      const out = []
      const climb = !s.over && !s.dead && wantClimb(s)
      if (climb) {
        if (!s.up && !s.act) out.push(1)
      } else {
        if (s.up) out.push(11)
        if (s.act) out.push(15)
      }
      return out
    },
  })
})(typeof globalThis !== 'undefined' ? globalThis : this)
