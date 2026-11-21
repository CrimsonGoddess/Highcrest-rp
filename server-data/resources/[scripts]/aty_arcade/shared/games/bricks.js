// Neon Bricks (cabinet game, Phase 3): our own brick-breaker. Slide the paddle along the bottom, keep the ball in play and break
// every brick of the wall; the top rows of a wall (and more of them on later levels) take two hits. A cleared wall brings the next
// one, built from the seed, and a faster ball. Three balls. Deterministic core (see core.js): integer physics in sub-pixels (64 per
// pixel), the ball moved in 4 axis-separated sub-steps per tick (at most 1.75 px a step, smaller than the ball and a brick, so it
// never tunnels), one brick resolved per axis per sub-step. The paddle angle table never goes flatter than 60 degrees off vertical,
// so the ball always keeps at least half its speed vertically (no endless sideways loops) and never goes straight up (no endless
// vertical loops).
//   input   2 / 4 = paddle right / left (held), 1 / 5 = launch the resting ball; 11..15 = their releases
//   score   10 x the row value per brick broken (8 for the top row, 1 less per row down), 10 per crack of a 2-hit brick,
//           500 x the level for a cleared wall
;(function (root) {
  const Games = root.ArcadeGames

  const SUB = 64 // sub-pixels per pixel
  const STEPS = 4 // ball sub-steps per tick
  const W = 480 // the field, px
  const H = 330
  const COLS = 12
  const ROWS = 8 // the deepest wall; a level uses 5..8 rows from the top
  const BW = 40 // a brick cell, px (12 cells = the field width)
  const BH = 14
  const BT = 40 // the wall's top edge, px (room for the ball to run along the ceiling)
  const BS = 6 // the ball's box, px
  const PW = 64 // the paddle, px
  const PH = 8
  const PY = 304 // the paddle's top edge, px

  const FW = W * SUB
  const FH = H * SUB
  const CWS = BW * SUB
  const CHS = BH * SUB
  const TOPS = BT * SUB
  const BALL = BS * SUB
  const PWS = PW * SUB
  const PYS = PY * SUB

  const P_MAX = 8 * SUB // paddle top speed, sub/tick (400 px/s at 50 Hz)
  const P_ACC = 2 * SUB // its acceleration while held, sub/tick^2
  const P_FRIC = 3 * SUB // its braking when let go (and extra push when reversing)
  const SPD0 = 64 // ball speed, sub per sub-step (4 px/tick = 200 px/s) on level 1
  const SPD_LVL = 6 // + per level
  const SPD_RALLY = 12 // + at most this much within a ball's life (1 per 2 paddle hits)
  const SPD_MAX = 112 // 7 px/tick = 350 px/s
  const AUTO_SERVE = 300 // a ball left resting this long launches by itself (6 s)
  const BANNER = 100 // ticks the "LEVEL n" banner shows
  const LOST = 50 // ticks of the lost-ball flash
  const BONUS = 500 // x the level, for a cleared wall

  const EMPTY = 0
  const NORMAL = 1
  const TOUGH = 2 // two hits left
  const CRACKED = 3 // a 2-hit brick hit once

  // the paddle's 12 zones, left edge to right edge: -60..-10 and 10..60 degrees off vertical, (sin, cos) x 256
  const ZONES = 12
  const SX = [222, 196, 165, 128, 88, 44, 44, 88, 128, 165, 196, 222]
  const CY = [128, 165, 196, 222, 241, 252, 252, 241, 222, 196, 165, 128]
  const SPARE = [4, 7, 3, 8, 5, 6] // the autopilot's zones in turn when no angle reaches a brick

  // the shapes a wall is built from: f(row, d = columns from the middle 0..5, rows, coin 0..99, fill %) -> a brick there
  const SHAPES = [
    (r) => true, // solid
    (r, d) => d <= r, // a pyramid, narrow at the top
    (r, d) => (r + d) % 2 === 0, // checks
    (r, d, rows) => 2 * d + Math.abs(2 * r - (rows - 1)) <= rows + 3, // a diamond
    (r, d) => r % 2 === 0 || d % 2 === 1, // full rows with combs between
    (r, d) => d % 3 !== 2, // pillars with shafts between
    (r, d, rows, coin, fill) => coin < fill, // scattered, mirrored
    (r, d, rows) => (Math.max(2 * d, Math.abs(2 * r - (rows - 1))) >> 1) % 2 === 0, // rings
  ]

  function speed(s) {
    return Math.min(SPD_MAX, SPD0 + (s.level - 1) * SPD_LVL + Math.min(SPD_RALLY, s.rally >> 1))
  }

  /** a new wall for s.level: the shape, its depth and its 2-hit bricks from the seed, mirrored around the middle */
  function build(s) {
    const lv = s.level
    const rnd = Games.rng((s.seed ^ Math.imul(lv, 0x9e3779b1) ^ 0x51ed27) >>> 0)
    const rows = Math.min(ROWS, 4 + ((lv + 1) >> 1)) // 5, 5, 6, 6, 7, 7, 8...
    const shape = SHAPES[lv === 1 ? rnd() % 3 : rnd() % SHAPES.length]
    const fill = 55 + (rnd() % 26)
    const toughRows = lv >= 4 ? 2 : 1
    const tough = Math.min(40, (lv - 1) * 8) // % of the other bricks that take two hits
    const b = s.bricks
    b.fill(EMPTY)
    let n = 0
    for (let r = 0; r < rows; r++) {
      for (let d = 0; d < 6; d++) {
        const coin = rnd() % 100
        const hard = rnd() % 100
        if (!shape(r, d, rows, coin, fill)) continue
        const v = r < toughRows || hard < tough ? TOUGH : NORMAL
        b[r * COLS + 5 - d] = v
        b[r * COLS + 6 + d] = v
        n += 2
      }
    }
    if (n < 24) {
      // too thin a wall: a solid one instead
      for (let i = 0; i < rows * COLS; i++) b[i] = i < COLS ? TOUGH : NORMAL
      n = rows * COLS
    }
    s.rows = rows
    s.left = n
  }

  /** the ball rests on the paddle's middle */
  function rest(s) {
    s.bx = s.px - (BALL >> 1)
    s.by = PYS - BALL
  }

  /** the ball leaves at zone z's angle at the current speed */
  function aim(s, z) {
    const v = speed(s)
    const vx = (v * SX[z]) >> 8
    s.bvx = z < ZONES / 2 ? -vx : vx
    s.bvy = -((v * CY[z]) >> 8)
  }

  function launch(s) {
    s.stuck = 0
    s.rest = 0
    s.serves++
    // the paddle's motion picks the side; standing still, the serves alternate
    aim(s, s.pvx > 0 ? 8 : s.pvx < 0 ? 3 : s.serves & 1 ? 7 : 4)
  }

  function lose(s) {
    s.lives--
    s.lost = LOST
    s.rally = 0
    if (s.lives <= 0) {
      s.over = true
      return
    }
    s.stuck = 1
    s.rest = 0
    rest(s)
  }

  function hitBrick(s, i) {
    s.brickHits++
    if (s.bricks[i] === TOUGH) {
      s.bricks[i] = CRACKED
      s.score += 10
      return
    }
    s.bricks[i] = EMPTY
    s.left--
    s.score += 10 * (ROWS - ((i / COLS) | 0))
    s.pops.push(i, s.ticks)
    if (s.pops.length > 16) s.pops.splice(0, 2)
    if (s.left > 0) return
    // the wall is down: the bonus, the next wall, the ball back on the paddle
    s.score += BONUS * s.level
    s.level++
    build(s)
    s.stuck = 1
    s.rest = 0
    s.rally = 0
    s.banner = BANNER
    rest(s)
  }

  /** after a horizontal move: a brick met by the ball's leading side (one at most; the one level with the ball's centre first) */
  function brickX(s) {
    const y0 = s.by - TOPS
    const r0 = Math.max(0, Math.floor(y0 / CHS))
    const r1 = Math.min(ROWS - 1, Math.floor((y0 + BALL - 1) / CHS))
    if (r0 > r1) return
    const col = s.bvx > 0 ? Math.floor((s.bx + BALL - 1) / CWS) : Math.floor(s.bx / CWS)
    const rc = Math.floor((y0 + (BALL >> 1)) / CHS)
    let hit = -1
    for (let r = r0; r <= r1; r++) if (s.bricks[r * COLS + col] && (hit < 0 || r === rc)) hit = r
    if (hit < 0) return
    s.bx = s.bvx > 0 ? col * CWS - BALL : (col + 1) * CWS
    s.bvx = -s.bvx
    hitBrick(s, hit * COLS + col)
  }

  /** after a vertical move: a brick met by the ball's leading side */
  function brickY(s) {
    const row = s.bvy > 0 ? Math.floor((s.by + BALL - 1 - TOPS) / CHS) : Math.floor((s.by - TOPS) / CHS)
    if (row < 0 || row >= ROWS) return
    const c0 = Math.floor(s.bx / CWS)
    const c1 = Math.floor((s.bx + BALL - 1) / CWS)
    const cc = Math.floor((s.bx + (BALL >> 1)) / CWS)
    let hit = -1
    for (let c = c0; c <= c1; c++) if (s.bricks[row * COLS + c] && (hit < 0 || c === cc)) hit = c
    if (hit < 0) return
    s.by = s.bvy > 0 ? TOPS + row * CHS - BALL : TOPS + (row + 1) * CHS
    s.bvy = -s.bvy
    hitBrick(s, row * COLS + hit)
  }

  /** one ball sub-step: x then y, walls, bricks, the paddle, the floor */
  function step(s) {
    s.bx += s.bvx
    if (s.bx < 0) {
      s.bx = 0
      s.bvx = Math.abs(s.bvx)
    } else if (s.bx > FW - BALL) {
      s.bx = FW - BALL
      s.bvx = -Math.abs(s.bvx)
    } else {
      brickX(s)
      if (s.stuck) return
    }

    s.by += s.bvy
    if (s.by < 0) {
      s.by = 0
      s.bvy = Math.abs(s.bvy)
      return
    }
    brickY(s)
    if (s.stuck || s.bvy <= 0) return

    const bot = s.by + BALL
    if (bot >= PYS && bot - s.bvy <= PYS) {
      const half = (PWS >> 1) + (BALL >> 1) // the ball's centre within this of the paddle's = a catch
      const off = s.bx + (BALL >> 1) - s.px
      if (off >= -half && off <= half) {
        s.by = PYS - BALL
        s.rally++
        s.hits++
        s.padHit = s.ticks
        aim(s, Math.min(ZONES - 1, Math.floor(((off + half) * ZONES) / (2 * half + 1))))
        return
      }
    }
    if (s.by >= FH) lose(s)
  }

  // ── autopilot helpers (read the state, never change it) ──

  /** a ball's left edge x moved freely between the side walls: bounced back into the field */
  function fold(x) {
    const span = FW - BALL
    const m = ((x % (2 * span)) + 2 * span) % (2 * span)
    return m > span ? 2 * span - m : m
  }

  /** where a falling ball's left edge meets the paddle line (bricks ignored) */
  function landing(s) {
    const dy = PYS - BALL - s.by
    const n = dy > 0 ? Math.floor((dy + s.bvy - 1) / s.bvy) : 0
    return fold(s.bx + s.bvx * n)
  }

  /** the row of the first brick a ball sent up from x0 at zone z's angle meets, -1 for none (checked where its top edge enters
   *  and leaves each row) */
  function firstRow(s, x0, z) {
    const sgn = z < ZONES / 2 ? -1 : 1
    for (let r = ROWS - 1; r >= 0; r--) {
      for (let e = 1; e >= 0; e--) {
        const dy = PYS - BALL - (TOPS + (r + e) * CHS)
        const x = fold(x0 + sgn * Math.floor((dy * SX[z]) / CY[z]))
        if (s.bricks[r * COLS + Math.floor(x / CWS)] || s.bricks[r * COLS + Math.floor((x + BALL - 1) / CWS)]) return r
      }
    }
    return -1
  }

  /** the paddle centre that sends a ball landing at x0 towards a brick: gentle angles first, the hit count varies the pick */
  function aimAt(s, x0) {
    const half = (PWS >> 1) + (BALL >> 1)
    const cx = x0 + (BALL >> 1)
    let best = -1
    let bestScore = -1
    let fallback = -1
    for (let z = 1; z < ZONES - 1; z++) {
      const p = cx - (Math.floor(((2 * z + 1) * (2 * half + 1)) / (2 * ZONES)) - half) // the paddle centre that meets it in zone z
      if (p < PWS >> 1 || p > FW - (PWS >> 1)) continue // the wall stops the paddle short of that
      if (fallback < 0 || z === SPARE[s.hits % SPARE.length]) fallback = z
      if (firstRow(s, x0, z) < 0) continue
      const score = (5 - (Math.abs(2 * z - 11) >> 1)) * 2 + ((z * 5 + s.hits) % 4)
      if (score > bestScore) {
        bestScore = score
        best = z
      }
    }
    const z = best >= 0 ? best : fallback
    if (z < 0) return cx
    return cx - (Math.floor(((2 * z + 1) * (2 * half + 1)) / (2 * ZONES)) - half)
  }

  Games.register({
    key: 'bricks',
    tickMs: 20,
    SUB,
    STEPS,
    W,
    H,
    COLS,
    ROWS,
    BW,
    BH,
    BT,
    BS,
    PW,
    PH,
    PY,
    EMPTY,
    NORMAL,
    TOUGH,
    CRACKED,
    BANNER,
    LOST,
    build,

    create(seed) {
      const s = {
        seed: seed >>> 0,
        level: 1,
        rows: 0,
        bricks: new Uint8Array(ROWS * COLS),
        left: 0,
        lives: 3,
        px: FW >> 1, // the paddle's centre
        pvx: 0,
        bx: 0, // the ball's top-left corner
        by: 0,
        bvx: 0, // per sub-step
        bvy: 0,
        stuck: 1, // the ball rests on the paddle
        rest: 0,
        serves: 0,
        rally: 0, // paddle hits since this ball was served
        hits: 0,
        brickHits: 0,
        padHit: -100,
        pops: [], // [cell, tick, ...] of the last bricks broken (for the screen)
        banner: BANNER,
        lost: 0,
        held: [0, 0, 0, 0, 0, 0],
        score: 0,
        over: false,
        ticks: 0,
      }
      build(s)
      rest(s)
      return s
    },

    input(s, code) {
      if (code >= 1 && code <= 5) {
        s.held[code] = 1
        if ((code === 1 || code === 5) && s.stuck && !s.over) launch(s)
      } else if (code >= 11 && code <= 15) {
        s.held[code - 10] = 0
      }
    },

    tick(s) {
      if (s.over) return
      s.ticks++
      if (s.banner) s.banner--
      if (s.lost) s.lost--

      const dir = (s.held[2] ? 1 : 0) - (s.held[4] ? 1 : 0)
      if (dir !== 0) {
        const acc = dir * s.pvx < 0 ? P_ACC + P_FRIC : P_ACC
        s.pvx = Math.max(-P_MAX, Math.min(P_MAX, s.pvx + dir * acc))
      } else {
        s.pvx = s.pvx > 0 ? Math.max(0, s.pvx - P_FRIC) : Math.min(0, s.pvx + P_FRIC)
      }
      s.px += s.pvx
      if (s.px < PWS >> 1) {
        s.px = PWS >> 1
        s.pvx = 0
      } else if (s.px > FW - (PWS >> 1)) {
        s.px = FW - (PWS >> 1)
        s.pvx = 0
      }

      if (s.stuck) {
        rest(s)
        if (++s.rest >= AUTO_SERVE) launch(s)
        return
      }
      for (let k = 0; k < STEPS && !s.stuck && !s.over; k++) step(s)
    },

    over(s) {
      return s.over
    },

    score(s) {
      return s.score
    },

    /** autopilot: follow a rising ball, meet a falling one where it lands, at the paddle zone whose angle reaches a brick */
    pilot(s) {
      const out = []
      let want = 0 // -1 left, 1 right
      let fire = false
      if (!s.over) {
        let target = s.px
        if (s.stuck) {
          fire = s.rest >= 20
        } else if (s.bvy > 0) {
          target = aimAt(s, landing(s))
        } else {
          target = s.bx + (BALL >> 1)
        }
        const diff = target - s.px
        const v = s.pvx
        const stop = Math.floor((v * v) / (2 * P_FRIC)) // how far it slides if let go now
        if (diff > 2 * SUB && !(v > 0 && stop >= diff)) want = 1
        else if (diff < -2 * SUB && !(v < 0 && stop >= -diff)) want = -1
      }
      if (s.held[2] && want !== 1) out.push(12)
      if (s.held[4] && want !== -1) out.push(14)
      if (s.held[5]) out.push(15)
      else if (fire) out.push(5)
      if (want === 1 && !s.held[2]) out.push(2)
      if (want === -1 && !s.held[4]) out.push(4)
      return out
    },
  })
})(typeof globalThis !== 'undefined' ? globalThis : this)
