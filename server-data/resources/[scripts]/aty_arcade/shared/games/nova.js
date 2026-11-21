// Nova Raid (cabinet game, Phase 3): our own vertical shooter. A small fighter holds the bottom of the field and fires up at waves
// of drones that fly in from the top and the sides along fixed entry paths, gather into a loose cluster that drifts side to side
// and every now and then send one diving at the fighter, while the cluster drops slow bullets. A shot-down foe sometimes leaves a
// capsule: twin guns for 10 s. Three ships; a cleared wave brings a bigger, faster one. Deterministic core (see core.js): integer
// fixed point (16 sub-units per pixel of a 480 x 340 px field), every entity lives in a fixed pool of slots (nothing is allocated
// while playing, and the slot order is the same on the screen and on the server), the paths are integer velocity scripts plus two
// small precomputed tables (the swoop, the cluster's bob; no trig), and every random choice (the cluster's shape, the entry paths,
// who dives, who fires, the capsule drops) is one s.next() in a fixed order.
//   input   2 / 4 = move right / left (held), 5 or 1 = fire (held: auto-fire); 11..15 = their releases
//   score   100 per drone, 300 per heavy (3 hits), 200 per dart, 500 x the wave for a cleared wave
;(function (root) {
  const Games = root.ArcadeGames

  const SUB = 16 // sub-units per pixel
  const W = 480 // the field, px
  const H = 340
  const FW = W * SUB
  const FH = H * SUB

  // the fighter
  const SHIP_Y = 316 * SUB // its centre line
  const SHIP_HW = 10 * SUB // half its width: how close it gets to the sides, its capsule pick-up box
  const HIT = 5 * SUB // half its hit box: smaller than the art, only a real touch counts
  const SHIP_ACC = 20 // sub/tick^2 while a direction is held
  const SHIP_FRIC = 24 // its braking when let go (and the extra push when reversing)
  const SHIP_MAX = 88 // sub/tick: 5.5 px a tick, 220 px/s at 40 Hz
  const FIRE_CD = 7 // ticks between volleys while fire is held (5.7 a second)
  const SHOT_V = 160 // sub/tick, 400 px/s
  const SHOT_HW = 24 // half a shot's width (1.5 px)
  const SHOT_H = 10 * SUB // a shot's length: the shortest foe (12 px) plus this is more than SHOT_V + a diver's speed, so no skips
  const TWIN_DX = 7 * SUB // the twin guns, off the centre
  const TWIN = 400 // ticks of twin guns a capsule gives (10 s)
  const LIVES = 3
  const RESPAWN = 40 // ticks the fighter is gone after a hit
  const INVULN = 80 // ticks it blinks and cannot be hit after coming back
  const DEATH = 60 // ticks between the last hit and the end of the run

  // the pools (hard caps: the server steps every live run)
  const MAX_SHOTS = 12
  const MAX_FOES = 16
  const MAX_BULLETS = 12
  const MAX_CAPS = 2
  const MAX_BOOMS = 12

  // foe types (also boom kinds), then the two boom-only kinds
  const DRONE = 0
  const HEAVY = 1 // 3 hits, wider, slower home, never dives
  const DART = 2 // the diver
  const SHIP = 3 // the fighter blown up
  const SPARK = 4 // a heavy hit but still flying
  const HW = [8 * SUB, 12 * SUB, 6 * SUB] // half sizes per type
  const HH = [6 * SUB, 8 * SUB, 7 * SUB]
  const HP = [1, 3, 1]
  const VALUE = [100, 300, 200]
  const HOME_V = [56, 40, 56] // sub/tick per axis back to the cluster: above the most its places move in a tick (28 drift + 9 bob)
  const BOOM_LIFE = [22, 30, 22, 48, 8] // ticks, per boom kind

  // a foe's modes
  const OFF = 0
  const WAIT = 1 // spawned, waiting its turn off screen
  const ENTER = 2 // flying its entry path
  const HOME = 3 // heading for its place in the cluster
  const FORM = 4 // in the cluster
  const DIVE = 5 // diving at the fighter

  // entry paths: a group of 4 flies one of them, the members MEMBER_GAP ticks apart on the same line
  const DROP = 0 // straight down from the top
  const ZIG = 1 // down from the top, swinging side to side
  const SIDE = 2 // in from a side wall, sloping down a little
  const SWOOP = 3 // down from a top corner, curving in and rising (the SWX / SWY table)
  const PATH_T = [34, 42, 44, 48] // ticks on the path before heading home
  const SEG = 6 // ticks per swoop table step
  const SWX = [0, 1, 2, 3, 4, 5, 4, 3] // px/tick, towards the middle
  const SWY = [6, 6, 5, 4, 2, 0, -2, -4]
  const ZIG_SWING = 14 // ticks per zig-zag leg (the first is half as long, so the zig-zag stays centred on its lane)
  const GROUP_GAP = 56
  const MEMBER_GAP = 8

  // the cluster's shapes: 16 places each, (dx, dy) px from its centre. A wave fills them in order, so the first four (the back,
  // where the heavies go) and the first eight make a whole shape too. Any two places are far enough apart for a heavy and a drone.
  const SHAPES = [
    // an arrowhead pointing at the fighter
    [0, -40, -34, -28, 34, -28, 0, -12, -68, -16, 68, -16, -34, 0, 34, 0, -102, -4, 102, -4, 0, 16, -68, 12, 68, 12, -34, 28, 34, 28, 0, 44],
    // a ring around a core of four
    [-18, -10, 18, -10, -18, 14, 18, 14, 0, -46, 0, 46, -110, 0, 110, 0, -95, -23, 95, -23, -95, 23, 95, 23, -55, -40, 55, -40, -55, 40, 55, 40],
    // two clusters side by side
    [-70, -26, 70, -26, -70, 6, 70, 6, -100, -10, 100, -10, -40, -10, 40, -10, -100, 22, 100, 22, -40, 22, 40, 22, -70, 38, 70, 38, -130, 6, 130, 6],
    // a crescent bowed towards the fighter
    [-32, -4, 32, -4, -64, -14, 64, -14, 0, 0, -96, -32, 96, -32, 0, 30, -30, 27, 30, 27, -60, 18, 60, 18, -90, 2, 90, 2, -120, -20, 120, -20],
  ]
  const NSHAPES = SHAPES.length
  const FX = [] // the places in sub-units, flat: [shape * MAX_FOES + slot]
  const FY = []
  const FORM_M = [] // per shape: how far the cluster's centre keeps from the side walls (its widest place + a heavy + a gap)
  for (let f = 0; f < NSHAPES; f++) {
    let m = 0
    for (let i = 0; i < MAX_FOES; i++) {
      FX.push(SHAPES[f][2 * i] * SUB)
      FY.push(SHAPES[f][2 * i + 1] * SUB)
      m = Math.max(m, Math.abs(SHAPES[f][2 * i]))
    }
    FORM_M.push((m + 24) * SUB)
  }
  const FORM_Y = 104 * SUB // the cluster's centre line
  // each place bobs up and down on its own phase: 48 x sin(2 pi i / 32), precomputed
  const BOB = [0, 9, 18, 27, 34, 40, 44, 47, 48, 47, 44, 40, 34, 27, 18, 9, 0, -9, -18, -27, -34, -40, -44, -47, -48, -47, -44, -40, -34, -27, -18, -9]

  // dives and bullets
  const DIVE_HOP = 24 // a diver first rises a little, sub/tick
  const DIVE_ACC = 6 // then falls faster up to the wave's dive speed
  const STEER = 4 // it steers towards the fighter this much a tick...
  const DIVE_VX = 40 // ...up to this sideways speed...
  const STEER_Y = SHIP_Y - 110 * SUB // ...until this low, then it is committed
  const BUL_HW = 2 * SUB // an enemy bullet's half box
  const BUL_HH = 3 * SUB
  const BUL_VX = 28 // the most sideways speed an aimed bullet gets, sub/tick
  const FIRE_LOW = SHIP_Y - 80 * SUB // a foe lower than this holds its fire (no point-blank shots)
  const CAP_HW = 6 * SUB // a capsule's half box
  const CAP_V = 32 // its fall, sub/tick
  const CAP_PCT = 9 // % of kills that leave one
  const BANNER = 80 // ticks between waves (the "WAVE n" banner)
  const WAVE_BONUS = 500 // x the wave
  const LOOK = 34 // the autopilot watches threats that reach its line within this many ticks

  const diveDelay = (s) => Math.max(36, 130 - 12 * s.wave) + (s.next() % 70)
  const fireDelay = (s) => Math.max(10, 50 - 5 * s.wave) + (s.next() % 30)

  /** the next boom slot (a ring: the oldest one is reused) */
  function boom(s, x, y, kind) {
    const b = s.booms[s.boomAt]
    s.boomAt = (s.boomAt + 1) % MAX_BOOMS
    b.x = x
    b.y = y
    b.kind = kind
    b.life = BOOM_LIFE[kind]
  }

  /** a new wave: the shape, its speeds, every foe parked on its entry path with its turn (rng: shape, drift side, then per group
   *  path / side / lane, then the dive and fire timers) */
  function spawnWave(s) {
    const w = s.wave
    const n = Math.min(MAX_FOES, 6 + 2 * w)
    const heavies = Math.min(4, (w + 1) >> 1)
    const darts = Math.min(6, 1 + w)
    s.shape = s.next() % NSHAPES
    s.cxMin = FORM_M[s.shape]
    s.cxMax = FW - FORM_M[s.shape]
    s.cx = FW >> 1
    s.cvx = (s.next() & 1 ? 1 : -1) * Math.min(28, 10 + 3 * w)
    s.bulV = Math.min(72, 34 + 4 * w)
    s.diveV = Math.min(104, 60 + 6 * w)
    let path = DROP
    let side = 1
    let lane = 0
    for (let i = 0; i < MAX_FOES; i++) {
      const e = s.foes[i]
      if (i >= n) {
        e.mode = OFF
        continue
      }
      if ((i & 3) === 0) {
        path = s.next() % 4
        side = s.next() & 1 ? 1 : -1
        lane = s.next() % 11
      }
      e.type = i < heavies ? HEAVY : i < heavies + darts ? DART : DRONE
      e.hp = HP[e.type]
      e.slot = i
      e.path = path
      e.dir = -side // towards the middle (the first swing of a zig-zag)
      e.mode = WAIT
      e.t = (i >> 2) * GROUP_GAP + (i & 3) * MEMBER_GAP
      e.hit = -100
      if (path === DROP || path === ZIG) {
        e.x = (80 + lane * 32) * SUB
        e.y = -12 * SUB
        e.vx = path === ZIG ? e.dir * 3 * SUB : 0
        e.vy = (path === ZIG ? 3 : 4) * SUB
      } else if (path === SIDE) {
        e.x = side < 0 ? -12 * SUB : FW + 12 * SUB
        e.y = (30 + lane * 6) * SUB
        e.vx = e.dir * 5 * SUB
        e.vy = SUB
      } else {
        e.x = side < 0 ? 30 * SUB : FW - 30 * SUB
        e.y = -12 * SUB
        e.vx = e.dir * SWX[0] * SUB
        e.vy = SWY[0] * SUB
      }
    }
    s.alive = n
    s.diveT = diveDelay(s)
    s.fireT = fireDelay(s) + 40 // a moment before the first bullet
  }

  /** a foe destroyed: by a shot (award: the score and a capsule roll) or by ramming the fighter */
  function kill(s, e, award) {
    e.mode = OFF
    s.alive--
    boom(s, e.x, e.y, e.type)
    if (!award) return
    s.kills++
    s.score += VALUE[e.type]
    if (s.next() % 100 < CAP_PCT) {
      for (let i = 0; i < MAX_CAPS; i++) {
        const c = s.caps[i]
        if (!c.on) {
          c.on = 1
          c.x = e.x
          c.y = e.y
          break
        }
      }
    }
  }

  /** the fighter hit: a life gone, the twin guns lost, the bullets cleared; back after RESPAWN, or the end after DEATH */
  function hurt(s) {
    s.lives--
    s.twin = 0
    s.vx = 0
    boom(s, s.x, SHIP_Y, SHIP)
    for (let i = 0; i < MAX_BULLETS; i++) s.bullets[i].on = 0
    if (s.lives > 0) s.respawn = RESPAWN
    else s.dead = DEATH
  }

  /** one shot from x, into the first free slot (none free: no shot) */
  function shot(s, x) {
    for (let i = 0; i < MAX_SHOTS; i++) {
      const p = s.shots[i]
      if (!p.on) {
        p.on = 1
        p.x = x
        p.y = SHIP_Y - 10 * SUB
        return
      }
    }
  }

  /** a dart (or, from wave 2 on, a drone when no dart is in the cluster) leaves the cluster, the rng picks where the search starts */
  function pickDiver(s) {
    const start = s.next() % MAX_FOES
    let fb = -1
    for (let k = 0; k < MAX_FOES; k++) {
      const i = (start + k) % MAX_FOES
      const e = s.foes[i]
      if (e.mode !== FORM) continue
      if (e.type === DART) {
        fb = i
        break
      }
      if (e.type === DRONE && fb < 0 && s.wave >= 2) fb = i
    }
    if (fb < 0) return
    const e = s.foes[fb]
    e.mode = DIVE
    e.vx = 0
    e.vy = -DIVE_HOP
  }

  /** the rng picks where the search starts; the first foe from there that is on screen and high enough drops a slow bullet aimed
   *  at the fighter */
  function enemyFire(s) {
    const start = s.next() % MAX_FOES
    let e = null
    for (let k = 0; k < MAX_FOES; k++) {
      const f = s.foes[(start + k) % MAX_FOES]
      if (f.mode >= ENTER && f.y >= 8 * SUB && f.y <= FIRE_LOW) {
        e = f
        break
      }
    }
    if (!e) return
    for (let i = 0; i < MAX_BULLETS; i++) {
      const b = s.bullets[i]
      if (b.on) continue
      // aimed: dx / dy of the way to the fighter, worked out on |dx| so no negative is ever divided
      const dx = s.x - e.x
      const v = Math.min(BUL_VX, Math.floor((Math.abs(dx) * s.bulV) / (SHIP_Y - e.y)))
      b.on = 1
      b.x = e.x
      b.y = e.y + HH[e.type]
      b.vx = dx < 0 ? -v : v
      b.vy = s.bulV
      return
    }
  }

  /** every foe one tick along its mode */
  function moveFoes(s) {
    const base = s.shape * MAX_FOES
    const bob = s.ticks >> 1
    for (let i = 0; i < MAX_FOES; i++) {
      const e = s.foes[i]
      const m = e.mode
      if (m === FORM || m === HOME) {
        const k = base + e.slot
        const tx = s.cx + FX[k]
        const ty = FORM_Y + FY[k] + BOB[(bob + e.slot * 5) & 31]
        if (m === FORM) {
          e.x = tx
          e.y = ty
          continue
        }
        // home: a fixed step per axis, snapping on once within a step of its place
        const v = HOME_V[e.type]
        const dx = tx - e.x
        const dy = ty - e.y
        let there = true
        if (dx > v) {
          e.x += v
          there = false
        } else if (dx < -v) {
          e.x -= v
          there = false
        } else e.x = tx
        if (dy > v) {
          e.y += v
          there = false
        } else if (dy < -v) {
          e.y -= v
          there = false
        } else e.y = ty
        if (there) e.mode = FORM
      } else if (m === ENTER) {
        e.x += e.vx
        e.y += e.vy
        e.t++
        if (e.path === ZIG) {
          if ((e.t + (ZIG_SWING >> 1)) % ZIG_SWING === 0) e.vx = -e.vx
        } else if (e.path === SWOOP) {
          if (e.t % SEG === 0 && e.t < PATH_T[SWOOP]) {
            const g = (e.t / SEG) | 0
            e.vx = e.dir * SWX[g] * SUB
            e.vy = SWY[g] * SUB
          }
        }
        if (e.t >= PATH_T[e.path]) e.mode = HOME
      } else if (m === DIVE) {
        if (e.vy < s.diveV) e.vy = Math.min(s.diveV, e.vy + DIVE_ACC)
        if (e.y < STEER_Y) {
          if (s.x > e.x) e.vx = Math.min(DIVE_VX, e.vx + STEER)
          else if (s.x < e.x) e.vx = Math.max(-DIVE_VX, e.vx - STEER)
        }
        e.x = Math.max(HW[e.type], Math.min(FW - HW[e.type], e.x + e.vx))
        e.y += e.vy
        if (e.y > FH + 16 * SUB) {
          // out at the bottom: back in over the top, heading home
          e.y = -16 * SUB
          e.vx = 0
          e.vy = 0
          e.mode = HOME
        }
      } else if (m === WAIT) {
        if (e.t > 0) e.t--
        else e.mode = ENTER
      }
    }
  }

  /** shots against foes: one foe per shot, the first in slot order */
  function hitFoes(s) {
    for (let i = 0; i < MAX_SHOTS; i++) {
      const p = s.shots[i]
      if (!p.on) continue
      for (let j = 0; j < MAX_FOES; j++) {
        const e = s.foes[j]
        if (e.mode < ENTER) continue
        const hh = HH[e.type]
        if (p.y >= e.y + hh || p.y + SHOT_H <= e.y - hh) continue
        const hw = HW[e.type] + SHOT_HW
        if (p.x - e.x >= hw || e.x - p.x >= hw) continue
        p.on = 0
        if (--e.hp > 0) {
          e.hit = s.ticks
          boom(s, p.x, p.y, SPARK)
        } else kill(s, e, true)
        break
      }
    }
  }

  /** bullets, then foes, then capsules against the fighter (it is there: not respawning, not dead) */
  function hitShip(s) {
    if (s.invuln === 0) {
      for (let i = 0; i < MAX_BULLETS; i++) {
        const b = s.bullets[i]
        if (!b.on) continue
        if (b.x - s.x < HIT + BUL_HW && s.x - b.x < HIT + BUL_HW && b.y - SHIP_Y < HIT + BUL_HH && SHIP_Y - b.y < HIT + BUL_HH) {
          hurt(s)
          return
        }
      }
      for (let i = 0; i < MAX_FOES; i++) {
        const e = s.foes[i]
        if (e.mode < ENTER) continue
        const hw = HW[e.type] + HIT
        const hh = HH[e.type] + HIT
        if (e.x - s.x < hw && s.x - e.x < hw && e.y - SHIP_Y < hh && SHIP_Y - e.y < hh) {
          kill(s, e, false)
          hurt(s)
          return
        }
      }
    }
    for (let i = 0; i < MAX_CAPS; i++) {
      const c = s.caps[i]
      if (!c.on) continue
      const hw = SHIP_HW + CAP_HW
      if (c.x - s.x < hw && s.x - c.x < hw && c.y - SHIP_Y < hw && SHIP_Y - c.y < hw) {
        c.on = 0
        s.twin = TWIN
        s.caught = s.ticks
      }
    }
  }

  // ── autopilot helpers (read the state, never change it) ──

  /** a hash of the seed and k: the autopilot's own dice (no s.next()) */
  function hash(s, k) {
    let h = (s.seed ^ Math.imul(k + 1, 0x9e3779b1)) >>> 0
    h = Math.imul(h ^ (h >>> 16), 0x45d9f3b)
    h = Math.imul(h ^ (h >>> 16), 0x45d9f3b)
    return (h ^ (h >>> 16)) >>> 0
  }

  /** where a threat falling at (x, y) with (vx, vy) crosses the fighter's line, -1 when it is rising, past it or not soon */
  function cross(x, y, vx, vy) {
    if (vy <= 0 || y >= SHIP_Y) return -1
    const n = Math.floor((SHIP_Y - y) / vy)
    if (n > LOOK) return -1
    return Math.max(0, x + vx * n)
  }

  /** moves a target away from a threat that crosses the line at px, to the side it is already on (or the roomier one at a wall) */
  function dodge(tx, px, gap) {
    let t = tx >= px ? px + gap : px - gap
    if (t > FW - SHIP_HW) t = px - gap
    else if (t < SHIP_HW) t = px + gap
    return t
  }

  Games.register({
    key: 'nova',
    tickMs: 25,
    SUB,
    W,
    H,
    SHIP_Y,
    SHIP_HW,
    SHOT_H,
    SHOT_HW,
    BUL_HW,
    BUL_HH,
    CAP_HW,
    HW,
    HH,
    HP,
    DRONE,
    HEAVY,
    DART,
    SHIP,
    SPARK,
    BOOM_LIFE,
    OFF,
    WAIT,
    ENTER,
    HOME,
    FORM,
    DIVE,
    LIVES,
    TWIN,
    INVULN,
    RESPAWN,
    DEATH,
    BANNER,
    WAVE_BONUS,

    create(seed) {
      const pool = (n, f) => Array.from({ length: n }, f)
      return {
        seed: seed >>> 0,
        next: Games.rng(seed),
        x: FW >> 1, // the fighter's centre (its y is SHIP_Y)
        vx: 0,
        held: [0, 0, 0, 0, 0, 0],
        cool: 0, // ticks until the guns can fire again
        fired: -100, // the tick of the last volley (the screen's muzzle flash)
        twin: 0, // ticks of twin guns left
        caught: -100, // the tick of the last capsule picked up
        lives: LIVES,
        respawn: 0, // the fighter is gone, back when this runs out
        invuln: 0,
        dead: 0, // the last life is gone, the run ends when this runs out
        wave: 1,
        banner: BANNER, // "WAVE n": the wave comes when this runs out
        shape: 0, // the cluster: its shape, centre, drift and the side limits of that drift
        cx: FW >> 1,
        cvx: 0,
        cxMin: 0,
        cxMax: FW,
        bulV: 0, // this wave's bullet and dive speeds
        diveV: 0,
        diveT: 0, // ticks to the next dive / the next bullet
        fireT: 0,
        alive: 0, // foes of this wave not yet destroyed
        kills: 0,
        shots: pool(MAX_SHOTS, () => ({ on: 0, x: 0, y: 0 })),
        foes: pool(MAX_FOES, () => ({ mode: OFF, type: DRONE, hp: 0, slot: 0, path: 0, dir: 1, t: 0, x: 0, y: 0, vx: 0, vy: 0, hit: -100 })),
        bullets: pool(MAX_BULLETS, () => ({ on: 0, x: 0, y: 0, vx: 0, vy: 0 })),
        caps: pool(MAX_CAPS, () => ({ on: 0, x: 0, y: 0 })),
        booms: pool(MAX_BOOMS, () => ({ life: 0, x: 0, y: 0, kind: 0 })),
        boomAt: 0,
        score: 0,
        over: false,
        ticks: 0,
      }
    },

    input(s, code) {
      if (code >= 1 && code <= 5) s.held[code] = 1
      else if (code >= 11 && code <= 15) s.held[code - 10] = 0
    },

    tick(s) {
      if (s.over) return
      s.ticks++
      for (let i = 0; i < MAX_BOOMS; i++) {
        const b = s.booms[i]
        if (b.life > 0) b.life--
      }
      if (s.dead > 0 && --s.dead === 0) {
        s.over = true
        return
      }
      if (s.banner > 0 && --s.banner === 0) spawnWave(s)
      if (s.twin > 0) s.twin--
      if (s.cool > 0) s.cool--

      // the fighter: back after a hit, or steered and firing
      if (s.respawn > 0) {
        if (--s.respawn === 0) {
          s.x = FW >> 1
          s.vx = 0
          s.invuln = INVULN
        }
      } else if (s.dead === 0) {
        if (s.invuln > 0) s.invuln--
        const dir = (s.held[2] ? 1 : 0) - (s.held[4] ? 1 : 0)
        if (dir !== 0) {
          const acc = dir * s.vx < 0 ? SHIP_ACC + SHIP_FRIC : SHIP_ACC
          s.vx = Math.max(-SHIP_MAX, Math.min(SHIP_MAX, s.vx + dir * acc))
        } else {
          s.vx = s.vx > 0 ? Math.max(0, s.vx - SHIP_FRIC) : Math.min(0, s.vx + SHIP_FRIC)
        }
        s.x += s.vx
        if (s.x < SHIP_HW) {
          s.x = SHIP_HW
          s.vx = 0
        } else if (s.x > FW - SHIP_HW) {
          s.x = FW - SHIP_HW
          s.vx = 0
        }
        if ((s.held[5] || s.held[1]) && s.cool === 0) {
          s.cool = FIRE_CD
          s.fired = s.ticks
          if (s.twin > 0) {
            shot(s, s.x - TWIN_DX)
            shot(s, s.x + TWIN_DX)
          } else shot(s, s.x)
        }
      }

      for (let i = 0; i < MAX_SHOTS; i++) {
        const p = s.shots[i]
        if (!p.on) continue
        p.y -= SHOT_V
        if (p.y + SHOT_H < 0) p.on = 0
      }

      // the cluster drifts between its side limits, bouncing
      s.cx += s.cvx
      if (s.cx < s.cxMin) {
        s.cx = 2 * s.cxMin - s.cx
        s.cvx = -s.cvx
      } else if (s.cx > s.cxMax) {
        s.cx = 2 * s.cxMax - s.cx
        s.cvx = -s.cvx
      }
      moveFoes(s)
      if (s.alive > 0) {
        if (--s.diveT <= 0) {
          pickDiver(s)
          s.diveT = diveDelay(s)
        }
        if (--s.fireT <= 0) {
          enemyFire(s)
          s.fireT = fireDelay(s)
        }
      }

      for (let i = 0; i < MAX_BULLETS; i++) {
        const b = s.bullets[i]
        if (!b.on) continue
        b.x += b.vx
        b.y += b.vy
        if (b.y > FH + 8 * SUB || b.x < -8 * SUB || b.x > FW + 8 * SUB) b.on = 0
      }
      for (let i = 0; i < MAX_CAPS; i++) {
        const c = s.caps[i]
        if (!c.on) continue
        c.y += CAP_V
        if (c.y > FH + 8 * SUB) c.on = 0
      }

      hitFoes(s)
      if (s.respawn === 0 && s.dead === 0) hitShip(s)

      // the wave is down: the bonus, then the next one after the banner
      if (s.alive === 0 && s.banner === 0 && s.dead === 0) {
        s.score += WAVE_BONUS * s.wave
        s.wave++
        s.banner = BANNER
      }
    },

    over(s) {
      return s.over
    },

    score(s) {
      return s.score
    },

    /** autopilot: slide under the foe nearest in x (a hashed few px off), out of the way of bullets and divers about to reach its
     *  line, fire while a foe is above; in some stretches (more of them each wave) it does not look out for threats at all */
    pilot(s) {
      const out = []
      let want = 0 // -1 left, 1 right
      let fire = false
      if (!s.over && s.dead === 0 && s.respawn === 0) {
        let tx = s.x
        let best = -1
        for (let i = 0; i < MAX_FOES; i++) {
          const e = s.foes[i]
          if (e.mode < ENTER || e.y < 0) continue
          const d = Math.abs(e.x - s.x)
          if (best < 0 || d < best) {
            best = d
            tx = e.x
          }
          if (d < HW[e.type] + 4 * SUB && e.y < SHIP_Y - 20 * SUB) fire = true
        }
        const h = hash(s, s.ticks >> 6)
        tx += ((h % 13) - 6) * SUB
        if ((h >>> 8) % 100 >= Math.min(70, 14 + 8 * s.wave)) {
          // threats: move the target off every line one crosses, and step aside from one about to land where the fighter is
          const gap = 22 * SUB
          for (let i = 0; i < MAX_BULLETS; i++) {
            const b = s.bullets[i]
            if (!b.on) continue
            const px = cross(b.x, b.y, b.vx, b.vy)
            if (px < 0) continue
            if (Math.abs(px - tx) < gap) tx = dodge(tx, px, gap)
            if (Math.abs(px - s.x) < gap && b.y > SHIP_Y - 60 * SUB) tx = dodge(s.x, px, gap + 8 * SUB)
          }
          for (let i = 0; i < MAX_FOES; i++) {
            const e = s.foes[i]
            if (e.mode !== DIVE) continue
            const px = cross(e.x, e.y, e.vx, e.vy)
            if (px >= 0 && Math.abs(px - tx) < gap + 8 * SUB) tx = dodge(tx, px, gap + 8 * SUB)
          }
        }
        const diff = tx - s.x
        const v = s.vx
        const stop = Math.floor((v * v) / (2 * SHIP_FRIC)) // how far it slides if let go now
        if (diff > 3 * SUB && !(v > 0 && stop >= diff)) want = 1
        else if (diff < -3 * SUB && !(v < 0 && stop >= -diff)) want = -1
      }
      if (s.held[2] && want !== 1) out.push(12)
      if (s.held[4] && want !== -1) out.push(14)
      if (s.held[1]) out.push(11)
      if (s.held[3]) out.push(13)
      if (s.held[5] && !fire) out.push(15)
      if (fire && !s.held[5]) out.push(5)
      if (want === 1 && !s.held[2]) out.push(2)
      if (want === -1 && !s.held[4]) out.push(4)
      return out
    },
  })
})(typeof globalThis !== 'undefined' ? globalThis : this)
