// Leap Lands (cabinet game, Phase 3): our own side-scrolling platformer. A little antenna robot runs right through lands built from
// the seed, jumps the gaps, steps and spikes, stomps the patrolling jellies and grabs the gems. Three lives, a checkpoint at the
// start of every land chunk; the lands get harder the farther it goes. Deterministic core (see core.js): integer physics in
// sub-pixels (16 per pixel, 16 px per tile), the lands generated chunk by chunk from the seed in order (so generating one ahead,
// as the autopilot does, never changes them).
//   input   1 / 5 = jump (held: higher, released early: a short hop), 2 = right, 4 = left; 11..15 = their releases
//   score   10 per tile reached for the first time + 100 per gem + 200 per stomp
;(function (root) {
  const Games = root.ArcadeGames

  const SUB = 16 // sub-pixels per pixel
  const TILE = 16 * SUB
  const H = 12 // rows; row 0 is above the screen
  const CW = 16 // tiles per land chunk
  const PW = 12 * SUB // the robot's box
  const PH = 14 * SUB
  const G = 6 // gravity, sub/tick^2 (50 Hz)
  const JUMP_V = 100
  const CUT_V = 36 // a released jump keeps at most this much rise
  const MAX_FALL = 128
  const RUN = 32
  const ACC = 3
  const AIR_ACC = 2
  const FRICTION = 4
  const COYOTE = 5 // ticks a jump still works after running off an edge
  const BUFFER = 6 // ticks a jump pressed before landing is kept
  const RESPAWN = 45
  const INVULN = 75
  const STOMP_V = 70
  const WW = 14 * SUB // a jelly's box
  const WH = 11 * SUB
  const WALK = 8
  const EMPTY = 0
  const GROUND = 1
  const BLOCK = 2
  const SPIKE = 3

  const solid = (t) => t === GROUND || t === BLOCK

  function gen(s) {
    const ci = s.chunks.length
    const rnd = Games.rng((s.seed ^ Math.imul(ci + 1, 0x9e3779b1)) >>> 0)
    const tiles = new Uint8Array(CW * H)
    const gems = []
    const jellies = []
    const d = Math.min(10, ci)
    const x0 = ci * CW
    let h = s.genH
    const fill = (col, top) => {
      for (let y = top; y < H; y++) tiles[y * CW + col] = GROUND
    }

    const cp = { x: x0, h } // every chunk starts on two safe tiles: the checkpoint
    fill(0, h)
    fill(1, h)
    let x = 2
    while (x < CW) {
      const r = rnd() % 100
      if (ci === 0) {
        fill(x, h)
        if (x === 9 || x === 12) gems.push({ x: x0 + x, y: h - 2, got: 0 })
        x++
      } else if (r < 16 + d && x <= CW - 6) {
        // a pit: a safe tile to jump from, a gem above its middle, two safe tiles to land on
        fill(x, h)
        x++
        const len = 2 + (rnd() % (d >= 5 ? 2 : 1))
        gems.push({ x: x0 + x + (len >> 1), y: h - 3, got: 0 })
        x += len
        fill(x, h)
        fill(x + 1, h)
        x += 2
      } else if (r < 36 + d) {
        // a step up or down (two rows at most)
        const dh = (rnd() % 2 ? 1 : -1) * (d > 3 && rnd() % 3 === 0 ? 2 : 1)
        h = Math.max(6, Math.min(10, h + dh))
        const len = 2 + (rnd() % 3)
        for (let k = 0; k < len && x < CW; k++, x++) fill(x, h)
      } else if (r < 48 + d && d >= 2 && x <= CW - 6) {
        // spikes on the ground, two safe tiles before and after them
        fill(x, h)
        fill(x + 1, h)
        x += 2
        const n = 1 + (d > 6 ? rnd() % 2 : 0)
        for (let k = 0; k < n; k++, x++) {
          fill(x, h)
          tiles[(h - 1) * CW + x] = SPIKE
        }
        fill(x, h)
        fill(x + 1, h)
        x += 2
      } else if (r < 64 + d && x <= CW - 5) {
        // a jelly patrolling a flat run
        const len = 4 + (rnd() % 3)
        const start = x
        for (let k = 0; k < len && x < CW; k++, x++) fill(x, h)
        jellies.push({ x: (x0 + start + 1) * TILE, y: h * TILE - WH, min: (x0 + start) * TILE, max: (x0 + x) * TILE - WW, dir: -1, alive: 1 })
      } else if (r < 80) {
        // floating blocks with gems on them
        const len = 3 + (rnd() % 3)
        const py = h - 3
        for (let k = 0; k < len && x < CW; k++, x++) {
          fill(x, h)
          if (k > 0 && k < len - 1 && py >= 3) {
            tiles[py * CW + x] = BLOCK
            gems.push({ x: x0 + x, y: py - 1, got: 0 })
          }
        }
      } else {
        const len = 2 + (rnd() % 3)
        for (let k = 0; k < len && x < CW; k++, x++) {
          fill(x, h)
          if (k === 1) gems.push({ x: x0 + x, y: h - 2, got: 0 })
        }
      }
    }
    s.genH = h
    s.chunks.push({ tiles, gems, jellies, cp })
  }

  function chunk(s, ci) {
    while (s.chunks.length <= ci) gen(s)
    return s.chunks[ci]
  }

  function tileAt(s, tx, ty) {
    if (tx < 0) return GROUND // the wall behind the start
    if (ty < 0 || ty >= H) return EMPTY
    const ci = Math.floor(tx / CW)
    return chunk(s, ci).tiles[ty * CW + (tx - ci * CW)]
  }

  function die(s, pit) {
    if (s.dying || (s.invuln && !pit)) return // a pit takes a life even while blinking
    s.lives--
    s.dying = RESPAWN
    s.vx = 0
    s.vy = -80
  }

  function respawn(s) {
    if (s.lives <= 0) {
      s.over = true
      return
    }
    const cp = s.cp
    s.x = cp.x * TILE + 4 * SUB
    s.y = cp.h * TILE - PH
    s.vx = 0
    s.vy = 0
    s.invuln = INVULN
    s.onGround = true
  }

  function moveX(s) {
    s.x += s.vx
    const ty0 = Math.floor(s.y / TILE)
    const ty1 = Math.floor((s.y + PH - 1) / TILE)
    if (s.vx > 0) {
      const tx = Math.floor((s.x + PW - 1) / TILE)
      for (let ty = ty0; ty <= ty1; ty++) {
        if (solid(tileAt(s, tx, ty))) {
          s.x = tx * TILE - PW
          s.vx = 0
          break
        }
      }
    } else if (s.vx < 0) {
      const tx = Math.floor(s.x / TILE)
      for (let ty = ty0; ty <= ty1; ty++) {
        if (solid(tileAt(s, tx, ty))) {
          s.x = (tx + 1) * TILE
          s.vx = 0
          break
        }
      }
    }
  }

  function moveY(s) {
    s.y += s.vy
    s.onGround = false
    const tx0 = Math.floor(s.x / TILE)
    const tx1 = Math.floor((s.x + PW - 1) / TILE)
    if (s.vy > 0) {
      const ty = Math.floor((s.y + PH - 1) / TILE)
      for (let tx = tx0; tx <= tx1; tx++) {
        if (solid(tileAt(s, tx, ty))) {
          s.y = ty * TILE - PH
          s.vy = 0
          s.onGround = true
          break
        }
      }
    } else if (s.vy < 0) {
      const ty = Math.floor(s.y / TILE)
      for (let tx = tx0; tx <= tx1; tx++) {
        if (solid(tileAt(s, tx, ty))) {
          s.y = (ty + 1) * TILE
          s.vy = 0
          break
        }
      }
    }
  }

  const overlap = (ax, ay, aw, ah, bx, by, bw, bh) => ax < bx + bw && bx < ax + aw && ay < by + bh && by < ay + ah

  function touch(s) {
    // spikes (a smaller box: only a real touch counts)
    const ix = 3 * SUB
    const tx0 = Math.floor((s.x + ix) / TILE)
    const tx1 = Math.floor((s.x + PW - 1 - ix) / TILE)
    const ty0 = Math.floor((s.y + 4 * SUB) / TILE)
    const ty1 = Math.floor((s.y + PH - 1) / TILE)
    for (let ty = ty0; ty <= ty1; ty++) {
      for (let tx = tx0; tx <= tx1; tx++) {
        if (tileAt(s, tx, ty) === SPIKE) return die(s)
      }
    }

    const ci = Math.floor(s.x / (CW * TILE))
    for (let c = Math.max(0, ci - 1); c <= ci + 1; c++) {
      const ch = chunk(s, c)
      for (const g of ch.gems) {
        if (!g.got && overlap(s.x, s.y, PW, PH, g.x * TILE + 3 * SUB, g.y * TILE + 3 * SUB, 10 * SUB, 10 * SUB)) {
          g.got = 1
          s.gems++
          s.score += 100
        }
      }
      for (const j of ch.jellies) {
        if (!j.alive || !overlap(s.x, s.y, PW, PH, j.x, j.y, WW, WH)) continue
        if (s.vy > 0 && s.y + PH - s.vy <= j.y + 4 * SUB) {
          j.alive = 0
          s.vy = -STOMP_V
          s.stomps++
          s.score += 200
        } else {
          die(s)
        }
      }
    }
  }

  Games.register({
    key: 'leap',
    tickMs: 20,
    SUB,
    TILE,
    H,
    CW,
    PW,
    PH,
    WW,
    WH,
    EMPTY,
    GROUND,
    BLOCK,
    SPIKE,
    tileAt,
    chunk,

    create(seed) {
      const s = {
        seed: seed >>> 0,
        chunks: [],
        genH: 9,
        x: 3 * TILE,
        y: 0,
        vx: 0,
        vy: 0,
        face: 1,
        onGround: true,
        coyote: 0,
        buffer: 0,
        airTicks: 0,
        held: [0, 0, 0, 0, 0, 0],
        lives: 3,
        dying: 0,
        invuln: 0,
        cp: null,
        far: 3,
        gems: 0,
        stomps: 0,
        score: 0,
        over: false,
        ticks: 0,
      }
      const c0 = chunk(s, 0)
      s.cp = c0.cp
      s.y = c0.cp.h * TILE - PH
      return s
    },

    input(s, code) {
      if (code >= 1 && code <= 5) {
        s.held[code] = 1
        if ((code === 1 || code === 5) && !s.dying) s.buffer = BUFFER
      } else if (code >= 11 && code <= 15) {
        s.held[code - 10] = 0
        // the jump let go early: a short hop
        if ((code === 11 || code === 15) && !s.held[1] && !s.held[5] && s.vy < -CUT_V) s.vy = -CUT_V
      }
    },

    tick(s) {
      if (s.over) return
      s.ticks++

      if (s.dying) {
        s.vy = Math.min(s.vy + G, MAX_FALL)
        s.y += s.vy
        if (--s.dying === 0) respawn(s)
        return
      }
      if (s.invuln) s.invuln--

      const dir = (s.held[2] ? 1 : 0) - (s.held[4] ? 1 : 0)
      const acc = s.onGround ? ACC : AIR_ACC
      if (dir !== 0) {
        s.vx = Math.max(-RUN, Math.min(RUN, s.vx + dir * acc))
        s.face = dir
      } else if (s.onGround) {
        s.vx = s.vx > 0 ? Math.max(0, s.vx - FRICTION) : Math.min(0, s.vx + FRICTION)
      }

      s.coyote = s.onGround ? COYOTE : Math.max(0, s.coyote - 1)
      if (s.buffer > 0) {
        if (s.coyote > 0) {
          s.vy = -JUMP_V
          s.buffer = 0
          s.coyote = 0
          s.onGround = false
        } else {
          s.buffer--
        }
      }
      s.vy = Math.min(s.vy + G, MAX_FALL)

      moveX(s)
      moveY(s)
      s.airTicks = s.onGround ? 0 : s.airTicks + 1

      for (let c = Math.max(0, Math.floor(s.x / (CW * TILE)) - 1), last = c + 3; c <= last; c++) {
        for (const j of chunk(s, c).jellies) {
          if (!j.alive) continue
          j.x += j.dir * WALK
          if (j.x <= j.min) {
            j.x = j.min
            j.dir = 1
          } else if (j.x >= j.max) {
            j.x = j.max
            j.dir = -1
          }
        }
      }

      if (s.y > H * TILE) die(s, true)
      else touch(s)

      // progress: distance score, the checkpoint of the chunk reached
      const tile = Math.floor((s.x + (PW >> 1)) / TILE)
      if (tile > s.far) {
        s.score += (tile - s.far) * 10
        s.far = tile
      }
      const ci = Math.floor(tile / CW)
      if (tile - ci * CW >= 1 && chunk(s, ci).cp.x > s.cp.x) s.cp = chunk(s, ci).cp
    },

    over(s) {
      return s.over
    },

    score(s) {
      return s.score
    },

    /** autopilot: run right, jump at pits, steps, spikes and jellies ahead; let the jump go at the top */
    pilot(s) {
      const out = []
      if (s.over || s.dying) {
        if (s.held[2]) out.push(12)
        if (s.held[1]) out.push(11)
        return out
      }
      if (!s.held[2]) out.push(2)
      if (s.held[1]) {
        if (s.vy >= -8 || s.airTicks > 18) out.push(11)
        return out
      }
      if (!s.onGround) return out

      const front = Math.floor((s.x + PW) / TILE)
      const feet = Math.floor((s.y + PH) / TILE)
      let jump = false
      for (let k = 0; k <= 1; k++) {
        const tx = front + k
        if (!solid(tileAt(s, tx, feet)) && !solid(tileAt(s, tx, feet + 1))) jump = true
        if (solid(tileAt(s, tx, feet - 1)) || tileAt(s, tx, feet - 1) === SPIKE) jump = true
      }
      const ci = Math.floor(s.x / (CW * TILE))
      for (let c = ci; c <= ci + 1; c++) {
        for (const j of chunk(s, c).jellies) {
          const dx = j.x - (s.x + PW)
          if (j.alive && dx > 0 && dx < 2 * TILE + 8 * SUB && Math.abs(j.y + WH - (s.y + PH)) < TILE) jump = true
        }
      }
      if (jump) out.push(1)
      return out
    },
  })
})(typeof globalThis !== 'undefined' ? globalThis : this)
