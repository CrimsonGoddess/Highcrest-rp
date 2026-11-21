// Target Rush (cabinet game, the light gun cabinet): our own shooting gallery. Cans pop up on three shelves, birds flap across
// the sky in zigzags, now and then a gold star streaks by; bombs pop up too and must NOT be hit. Aim with the gun (the mouse moves a
// crosshair), shoot, hit streaks raise a multiplier, a miss or a bomb resets it. Six shots a magazine; empty = it reloads (SPACE
// reloads early). One minute on the clock.
// Deterministic core (see core.js): integer fixed point (16 sub-units per pixel of a 512 x 384 field); every spawn, position and
// speed comes from the seed. A shot is ONE input code: SHOT + gx + gy * GW, the crosshair's cell on a 64 x 48 grid of 8 px cells
// (the shot hits the cell's middle); the crosshair's moves are not inputs (they change nothing in the game).
//   input   SHOT.. = a shot at that cell; 5 = reload; everything else is ignored
//   score   can 10, bird 25, gold 100, x the multiplier (1 + one per 3 hits in a row, 4 at most); a bomb takes 50 (never below 0)
;(function (root) {
  const Games = root.ArcadeGames

  const SUB = 16
  const FW = 512 // field, pixels
  const FH = 384
  const CELL = 8 // the shot grid
  const GW = FW / CELL // 64
  const GH = FH / CELL // 48
  const SHOT = 100 // code of a shot at cell 0
  const ROUND = 1200 // ticks (60 s at 50 ms)
  const MAG = 6
  const RELOAD = 16 // ticks
  const COOLDOWN = 3 // ticks between two shots
  const MAX_ALIVE = 6
  const POP = 8 // ticks a hit target shows its burst
  const SHELVES = [334, 268, 202] // the shelves' tops, pixels from the top (cans and bombs stand on them)
  const KIND = { CAN: 1, BIRD: 2, GOLD: 3, BOMB: 4 }
  const R = [0, 18, 15, 11, 17] // hit radius, pixels, by kind
  const PTS = [0, 10, 25, 100, -50]

  function alive(s) {
    let n = 0
    for (const t of s.targets) if (t.hitAt < 0) n++
    return n
  }

  function spawn(s) {
    const roll = s.next() % 100
    let kind = roll < 42 ? KIND.CAN : roll < 74 ? KIND.BIRD : roll < 86 ? KIND.BOMB : KIND.GOLD
    if (kind === KIND.GOLD) {
      for (const o of s.targets) if (o.kind === KIND.GOLD && o.hitAt < 0) kind = KIND.BIRD
    }
    const t = { id: s.nextId++, kind, x: 0, y: 0, vx: 0, vy: 0, zig: 0, age: 0, life: 0, hitAt: -1, r: R[kind] }
    if (kind === KIND.CAN || kind === KIND.BOMB) {
      const shelf = s.next() % 3
      t.x = (40 + (s.next() % (FW - 80))) * SUB
      t.y = (SHELVES[shelf] - R[kind]) * SUB
      t.life = kind === KIND.CAN ? 52 : 64
    } else {
      const fromLeft = (s.next() & 1) === 0
      const speed = kind === KIND.GOLD ? 100 + (s.next() % 41) : 40 + (s.next() % 33)
      t.x = fromLeft ? -24 * SUB : (FW + 24) * SUB
      t.y = (56 + (s.next() % 130)) * SUB
      t.vx = fromLeft ? speed : -speed
      if (kind === KIND.BIRD) {
        t.vy = (s.next() & 1) === 0 ? 12 : -12
        t.zig = 10 + (s.next() % 10)
      }
      t.life = (((FW + 48) * SUB + speed - 1) / speed) | 0
    }
    s.targets.push(t)
  }

  Games.register({
    key: 'blaster',
    tickMs: 50,
    SUB,
    FW,
    FH,
    CELL,
    GW,
    GH,
    SHOT,
    ROUND,
    MAG,
    RELOAD,
    POP,
    SHELVES,
    KIND,
    PTS,

    create(seed) {
      const next = Games.rng(seed)
      return {
        seed: seed >>> 0,
        next,
        targets: [], // { id, kind, x, y, vx, vy, zig, age, life, hitAt, r }
        nextId: 1,
        spawnIn: 12,
        ammo: MAG,
        reload: 0,
        cool: 0,
        combo: 0,
        score: 0,
        shots: 0,
        hits: 0,
        misses: 0,
        bombs: 0,
        lastX: -1, // the last shot (drawing): sub-units, the tick, what it did (points, 0 = a miss)
        lastY: -1,
        lastAt: -100,
        lastGain: 0,
        over: false,
        ticks: 0,
      }
    },

    input(s, code) {
      if (s.over) return
      if (code === 5) {
        if (s.reload === 0 && s.ammo < MAG) s.reload = RELOAD
        return
      }
      if (code < SHOT || code >= SHOT + GW * GH) return
      if (s.cool > 0 || s.reload > 0) return
      if (s.ammo === 0) {
        s.reload = RELOAD
        return
      }
      s.ammo--
      s.cool = COOLDOWN
      s.shots++
      const g = code - SHOT
      const px = ((g % GW) * CELL + CELL / 2) * SUB
      const py = (((g / GW) | 0) * CELL + CELL / 2) * SUB
      s.lastX = px
      s.lastY = py
      s.lastAt = s.ticks
      s.lastGain = 0
      // the target on top (the latest spawned) under the shot
      let hit = null
      for (let i = s.targets.length - 1; i >= 0; i--) {
        const t = s.targets[i]
        if (t.hitAt >= 0) continue
        const dx = t.x - px
        const dy = t.y - py
        const rr = t.r * SUB
        if (dx * dx + dy * dy <= rr * rr) {
          hit = t
          break
        }
      }
      if (s.ammo === 0) s.reload = RELOAD
      if (!hit) {
        s.combo = 0
        s.misses++
        return
      }
      hit.hitAt = s.ticks
      if (hit.kind === KIND.BOMB) {
        s.score = Math.max(0, s.score - 50)
        s.combo = 0
        s.bombs++
        s.lastGain = -50
        return
      }
      const mult = 1 + Math.min(3, (s.combo / 3) | 0)
      const gain = PTS[hit.kind] * mult
      s.score += gain
      s.combo++
      s.hits++
      s.lastGain = gain
    },

    tick(s) {
      if (s.over) return
      s.ticks++
      if (s.cool > 0) s.cool--
      if (s.reload > 0) {
        s.reload--
        if (s.reload === 0) s.ammo = MAG
      }
      for (let i = s.targets.length - 1; i >= 0; i--) {
        const t = s.targets[i]
        t.age++
        if (t.hitAt >= 0) {
          if (s.ticks - t.hitAt >= POP) s.targets.splice(i, 1)
          continue
        }
        t.x += t.vx
        t.y += t.vy
        if (t.zig > 0 && t.age % t.zig === 0) t.vy = -t.vy
        if (t.age >= t.life) s.targets.splice(i, 1)
      }
      s.spawnIn--
      if (s.spawnIn <= 0) {
        if (alive(s) < MAX_ALIVE) spawn(s)
        s.spawnIn = Math.max(10, 28 - ((s.ticks / 100) | 0) * 2)
      }
      if (s.ticks >= ROUND) s.over = true
    },

    over(s) {
      return s.over
    },

    score(s) {
      return s.score
    },

    /** autopilot: the most valuable live target on screen that is not a bomb, now and then (the attract demo, the DevMode bot) */
    pilot(s) {
      if (s.over || s.reload > 0 || s.cool > 0) return []
      if (s.ammo === 0) return [5]
      let best = null
      for (const t of s.targets) {
        if (t.hitAt >= 0 || t.kind === KIND.BOMB) continue
        if (t.x < 0 || t.x >= FW * SUB || t.y < 0 || t.y >= FH * SUB) continue
        if (!best || PTS[t.kind] > PTS[best.kind]) best = t
      }
      if (!best || (s.ticks + best.id) % 4 !== 0) return []
      const gx = (best.x / (SUB * CELL)) | 0
      const gy = (best.y / (SUB * CELL)) | 0
      return [SHOT + gx + gy * GW]
    },
  })
})(typeof globalThis !== 'undefined' ? globalThis : this)
