// Neon Highway (cabinet game, Phase 3): our own top-down lane racer. A five-lane night road scrolls toward the player's car near
// the bottom of the screen; slide from lane to lane past the slower traffic (cars, vans, long trucks), grab the coins and hold up
// to boost. The road gets faster every 1000 m; from level 4 on some cars change lanes, slowly, after blinking for a moment. Three
// lives: a crash costs one, clears the traffic of the car's lane around it and leaves the car blinking (untouchable) for 1.5 s.
// Deterministic core (see core.js): integer fixed point, 16 sub-units per core pixel of a 300 px road. The traffic comes in rows
// generated from the seed, in order, as the road scrolls. All traffic drives at one speed, so the pattern of the rows never changes
// once it is made; that is what makes the "always a way through" rule hold. Every row keeps a corridor lane free, which stays or
// moves one lane per row to a lane that is free there, and a row that moves it keeps both lanes free; the rows are spaced so that
// the window both lanes share fits a lane change at cruise speed (rowGap), so the corridor is always drivable. A lane changer
// keeps its target lane booked from the moment it is made, so it never closes the corridor either.
//   input   4 / 2 = one lane left / right (a press during a slide is queued, one at most: the last one counts);
//           1 / 5 held = boost (faster, double distance points; the traffic comes at you faster too), 11 / 15 = boost released;
//           3 and the other releases are ignored. Lane presses after the last crash are ignored.
//   score   1 per 4 m driven (2 while boosting) + 50 per coin + 25 per close pass (a car in the next lane passed while boosting)
;(function (root) {
  const Games = root.ArcadeGames

  const SUB = 16 // sub-units per core pixel
  const LANES = 5
  const LANE = 40 * SUB // a lane's width; an x is a centre, lane * LANE + HALF for a car in its lane
  const HALF = LANE >> 1
  const ROAD_H = 300 * SUB // the road in view: the traffic comes in at y = 0 (under the horizon), leaves past ROAD_H
  const PY = 236 * SUB // the player's car: its front edge (fixed on the screen), length, width, rear edge
  const PL = 36 * SUB
  const PW = 22 * SUB
  const PB = PY + PL
  const LEN = [34 * SUB, 46 * SUB, 76 * SUB] // the traffic by kind: car, van, truck
  const WID = [22 * SUB, 24 * SUB, 26 * SUB]
  const SLACK = 2 * SUB // the hit boxes are this much smaller on every side: a graze is not a crash
  const SLIDE = 8 // ticks of a lane change
  const SLIDE_STEP = 80 // LANE / SLIDE: a slide always ends exactly on a lane centre
  // speeds in sub-units per tick (50 Hz); the traffic is always slower than the player, so it only ever comes down the screen
  const V0 = 88 // the player's cruise on level 1 (5.5 px per tick), V_LVL more per level
  const V_LVL = 8
  const BOOST = 48 // added while boost is held
  const ACC = 2 // speeding up, per tick
  const BRAKE = 4 // slowing down (boost let go, the wreck rolling out)
  const TV0 = 40 // the traffic on level 1, TV_LVL more per level
  const TV_LVL = 3
  const MIN_REL = 16 // a crash halves the speed, but the traffic keeps coming at least this fast
  const MAX_LEVEL = 12
  const LEVEL_DIST = 64000 // 1000 m per level (64 sub-units = 1 m)
  const PTS_SHIFT = 8 // 1 point per 256 sub-units = 4 m driven (counted twice while boosting)
  // the traffic rows
  const FIRST_ROW = 48 * SUB // a quiet start
  const GAP_MIN = 8 * SUB // a car follows the one ahead in its lane at least this far behind
  const ROW_MARGIN = 16 * SUB // slack in the row spacing over what a lane change needs
  const EASY = 4 * SUB // extra row spacing per level below 6
  const CH_LEVEL = 4 // lane changers from this level on
  const CH_DELAY = 50 // a changer drives 0..CH_DELAY-1 ticks after coming into view, blinks BLINK ticks (~1 s), then moves over
  const BLINK = 50
  const CH_STEP = 16 // sideways, sub-units per tick: 40 ticks for a lane
  const MAX_CARS = 12
  const MAX_COINS = 6
  const COIN = 14 * SUB // a coin's box
  const COIN_LIFT = 24 * SUB // a coin floats this far above its row's line
  const COIN_P = 45 // % of the rows with a coin
  const COIN_PTS = 50
  const NEAR_X = LANE + (LANE >> 2) // a car passed (not hit) with its centre this close sideways is a close pass...
  const NEAR_V = BOOST >> 1 // ...going at least this much over the level's cruise (boosting)
  const NEAR_PTS = 25
  const MAX_POPS = 6 // the "CLOSE!" / "+50" pops (drawing only)
  const POP_LIFE = 40
  const LIVES = 3
  const INVULN = 75 // ticks of blinking after a crash (1.5 s)
  const CLEAR = 160 * SUB // a crash clears the traffic in the car's lane from this far ahead of it down
  const HIT_FLASH = 30 // drawing only: the crash flash, the level banner
  const LVL_FLASH = 90
  const DEATH = 60 // ticks from the last crash to the end of the run (the wreck rolls out)
  const BOOST_KEYS = (1 << 1) | (1 << 5) // `held` bits of up and action
  // the autopilot
  const FAR = 1 << 20 // no car ahead in a lane
  const HORIZON = 200 * SUB // free road beyond this is all the same to it
  const STEP_COST = 16 * SUB // a lane farther away is worth this much less
  const COIN_BONUS = 48 * SUB
  const BOOST_ON = 180 * SUB // boost with this much free road ahead, let go under BOOST_OFF
  const BOOST_OFF = 110 * SUB
  const SLIP0 = 30 // per mille of the 16-tick spells it does not steer: SLIP0 + SLIP_LVL x the level
  const SLIP_LVL = 12

  const baseFor = (level) => V0 + V_LVL * (level - 1)
  const trafficFor = (level) => TV0 + TV_LVL * (level - 1)

  /** the distance between two rows: PL + a slide at cruise speed + slack (see the header), roomier on the first levels */
  function rowGap(level) {
    return PL + SLIDE * (baseFor(level) - trafficFor(level)) + ROW_MARGIN + Math.max(0, 6 - level) * EASY
  }

  function pop(s, x, y, k) {
    if (s.pops.length >= MAX_POPS) s.pops.splice(0, 1)
    s.pops.push({ x, y, k, life: POP_LIFE })
  }

  /**
   * The next traffic row, its line R sub-units down the road (its cars stand with their rear on it). `laneEnd[l]` is where lane l
   * is free again in pattern coordinates (scroll - y, fixed for a point of the pattern): the top of its last car + GAP_MIN.
   */
  function spawnRow(s, R) {
    const at = s.nextRow // the line in pattern coordinates
    const L = s.level
    // the corridor stays or moves one lane, onto a lane free here; both lanes of a move stay free in this row
    const g = s.safe
    let ng = g + (s.next() % 3) - 1
    if (ng < 0 || ng >= LANES || s.laneEnd[ng] > at) ng = g
    s.safe = ng
    let used = (1 << g) | (1 << ng)
    // 0..3 cars, more and longer on later levels
    const p0 = Math.max(4, 20 - 2 * L)
    const p2 = Math.min(45, 18 + 3 * L)
    const p3 = L >= 3 ? Math.min(30, 4 + 3 * (L - 3)) : 0
    const r = s.next() % 100
    const n = r < p0 ? 0 : r < 100 - p2 - p3 ? 1 : r < 100 - p3 ? 2 : 3
    for (let k = 0; k < n && s.cars.length < MAX_CARS; k++) {
      // a random lane, else the next one that is neither kept nor taken nor still blocked by a car ahead
      let lane = s.next() % LANES
      let j = 0
      while (j < LANES && (((used >> lane) & 1) !== 0 || s.laneEnd[lane] > at)) {
        lane = (lane + 1) % LANES
        j++
      }
      if (j === LANES) break
      const t = s.next() % 100
      const kind = t < 60 - 2 * L ? 0 : t < 85 - L ? 1 : 2
      const len = LEN[kind]
      s.made++
      const c = { id: s.made, kind, lane, x: lane * LANE + HALF, y: R - len, len, w: WID[kind], to: -1, ph: 0, cnt: 0 }
      used |= 1 << lane
      s.laneEnd[lane] = at + len + GAP_MIN
      // a lane changer books its target lane now, for its whole length
      if (L >= CH_LEVEL && s.next() % 100 < Math.min(35, 10 + 4 * (L - CH_LEVEL))) {
        const to = lane + ((s.next() & 1) !== 0 ? 1 : -1)
        if (to >= 0 && to < LANES && ((used >> to) & 1) === 0 && s.laneEnd[to] <= at) {
          c.to = to
          c.ph = 1
          c.cnt = s.next() % CH_DELAY
          used |= 1 << to
          s.laneEnd[to] = at + len + GAP_MIN
        }
      }
      s.cars.push(c)
    }
    // a coin in a lane free here, every other time in the corridor (a lure along the way through)
    if (s.coins.length < MAX_COINS && s.next() % 100 < COIN_P) {
      let lane = ng
      if ((s.next() & 1) === 0) lane = s.next() % LANES
      let j = 0
      while (j < LANES && s.laneEnd[lane] > at) {
        lane = (lane + 1) % LANES
        j++
      }
      if (j < LANES) s.coins.push({ lane, x: lane * LANE + HALF, y: R - COIN - COIN_LIFT })
    }
  }

  /** the autopilot's dice: a hash of the seed and a counter, never the game's rng */
  function hash(seed, n) {
    let h = (seed ^ Math.imul(n + 1, 0x9e3779b1)) >>> 0
    h = Math.imul(h ^ (h >>> 16), 0x45d9f3b)
    h = Math.imul(h ^ (h >>> 16), 0x45d9f3b)
    return (h ^ (h >>> 16)) >>> 0
  }

  Games.register({
    key: 'highway',
    tickMs: 20,
    SUB,
    LANES,
    LANE,
    ROAD_H,
    PY,
    PL,
    PW,
    LEN,
    WID,
    COIN,
    BLINK,
    INVULN,
    DEATH,
    POP_LIFE,
    HIT_FLASH,
    LVL_FLASH,
    LIVES,
    LEVEL_DIST,
    MAX_LEVEL,
    BOOST,
    baseFor,

    create(seed) {
      return {
        seed: seed >>> 0,
        next: Games.rng(seed),
        lane: 2, // the lane the car is in or sliding to
        px: 2 * LANE + HALF, // its centre
        queue: 0, // a lane change pressed during the slide: -1 / 1
        held: 0, // bits 1..5: the buttons held
        v: V0, // speed, sub-units per tick
        boost: 0, // drawing: boost held this tick
        level: 1,
        nextLevel: LEVEL_DIST,
        dist: 0, // sub-units driven
        acc: 0, // distance not yet counted as points
        scroll: 0, // how far the traffic pattern has come down (sum of the speed over the traffic's)
        nextRow: FIRST_ROW, // pattern coordinate of the next row's line
        safe: 2, // the corridor lane of the last row
        laneEnd: [0, 0, 0, 0, 0],
        made: 0, // traffic made so far (a car's id: its colour on the screen)
        cars: [], // { id, kind, lane, x, y (top edge), len, w, to (target lane or -1), ph (0, 1 wait, 2 blink, 3 move), cnt }
        coins: [], // { lane, x, y (top edge) }
        pops: [], // { x, y, k (1 coin, 2 close pass), life }
        lives: LIVES,
        invuln: 0,
        hit: 0,
        flash: 0,
        dead: 0,
        got: 0, // coins taken
        near: 0, // close passes
        crashes: 0,
        score: 0,
        over: false,
        ticks: 0,
      }
    },

    input(s, code) {
      if (code >= 1 && code <= 5) {
        s.held |= 1 << code
        if ((code === 2 || code === 4) && !s.dead && !s.over) {
          const d = code === 2 ? 1 : -1
          if (s.px === s.lane * LANE + HALF) {
            const nl = s.lane + d
            if (nl >= 0 && nl < LANES) s.lane = nl
          } else {
            s.queue = d
          }
        }
      } else if (code >= 11 && code <= 15) {
        s.held &= ~(1 << (code - 10))
      }
    },

    tick(s) {
      if (s.over) return
      s.ticks++
      for (let i = s.pops.length - 1; i >= 0; i--) {
        if (--s.pops[i].life <= 0) s.pops.splice(i, 1)
      }
      if (s.flash > 0) s.flash--
      if (s.hit > 0) s.hit--
      const tv = trafficFor(s.level)
      if (s.dead) {
        // the wreck rolls out; the traffic drives on (and away up the road once it is the faster one)
        s.v = Math.max(0, s.v - BRAKE)
        s.dist += s.v
        const rel = s.v - tv
        for (const c of s.cars) c.y += rel
        for (const k of s.coins) k.y += rel
        if (--s.dead === 0) s.over = true
        return
      }
      if (s.invuln > 0) s.invuln--

      // speed: toward the level's cruise, plus the boost while it is held
      const base = baseFor(s.level)
      const boost = (s.held & BOOST_KEYS) !== 0
      const want = boost ? base + BOOST : base
      if (s.v < want) s.v = Math.min(want, s.v + ACC)
      else if (s.v > want) s.v = Math.max(want, s.v - BRAKE)
      s.boost = boost ? 1 : 0
      const rel = s.v - tv // > 0: alive, the speed never drops below tv + MIN_REL
      s.dist += s.v
      s.scroll += rel
      s.acc += boost ? 2 * s.v : s.v
      s.score += s.acc >> PTS_SHIFT
      s.acc &= (1 << PTS_SHIFT) - 1

      // the lane change: slide to the lane's centre, then take the queued one
      const tx = s.lane * LANE + HALF
      if (s.px < tx) s.px += SLIDE_STEP
      else if (s.px > tx) s.px -= SLIDE_STEP
      if (s.px === tx && s.queue !== 0) {
        const nl = s.lane + s.queue
        s.queue = 0
        if (nl >= 0 && nl < LANES) s.lane = nl
      }

      // the traffic comes down; lane changers wait, blink, move over; a hit or a close pass
      let crash = false
      for (let i = s.cars.length - 1; i >= 0; i--) {
        const c = s.cars[i]
        const y0 = c.y
        c.y += rel
        if (c.y > ROAD_H) {
          s.cars.splice(i, 1)
          continue
        }
        if (c.ph === 1) {
          if (--c.cnt <= 0) {
            c.ph = 2
            c.cnt = BLINK
          }
        } else if (c.ph === 2) {
          if (--c.cnt <= 0) c.ph = 3
        } else if (c.ph === 3) {
          c.x += c.to > c.lane ? CH_STEP : -CH_STEP
          if (c.x === c.to * LANE + HALF) {
            c.lane = c.to
            c.to = -1
            c.ph = 0
          }
        }
        const dx = c.x > s.px ? c.x - s.px : s.px - c.x
        const reach = ((PW + c.w) >> 1) - SLACK
        if (dx < reach && c.y + SLACK < PB && c.y + c.len - SLACK > PY) {
          if (s.invuln === 0) crash = true
        } else if (y0 <= PB && c.y > PB && dx >= reach && dx < NEAR_X && s.v >= base + NEAR_V && s.invuln === 0) {
          s.near++
          s.score += NEAR_PTS
          pop(s, (c.x + s.px) >> 1, PY, 2)
        }
      }

      for (let i = s.coins.length - 1; i >= 0; i--) {
        const k = s.coins[i]
        k.y += rel
        const dx = k.x > s.px ? k.x - s.px : s.px - k.x
        if (dx < (PW + COIN) >> 1 && k.y < PB && k.y + COIN > PY) {
          s.got++
          s.score += COIN_PTS
          pop(s, k.x, k.y, 1)
          s.coins.splice(i, 1)
        } else if (k.y > ROAD_H) {
          s.coins.splice(i, 1)
        }
      }

      if (crash) {
        s.lives--
        s.crashes++
        s.hit = HIT_FLASH
        s.queue = 0
        // the traffic of the car's lane around it is cleared: the run goes on from an open road
        for (let i = s.cars.length - 1; i >= 0; i--) {
          const c = s.cars[i]
          const dx = c.x > s.px ? c.x - s.px : s.px - c.x
          if (dx < LANE && c.y + c.len > PY - CLEAR) s.cars.splice(i, 1)
        }
        if (s.lives <= 0) {
          s.dead = DEATH
          return
        }
        s.invuln = INVULN
        s.v = Math.max(tv + MIN_REL, s.v >> 1)
      }

      if (s.scroll >= s.nextRow) {
        spawnRow(s, s.scroll - s.nextRow)
        s.nextRow += rowGap(s.level)
      }
      if (s.dist >= s.nextLevel && s.level < MAX_LEVEL) {
        s.level++
        s.nextLevel += LEVEL_DIST
        s.flash = LVL_FLASH
      }
    },

    over(s) {
      return s.over
    },

    score(s) {
      return s.score
    },

    /** autopilot: drive toward the lane with the most free road ahead (coins count extra), boost on an open road; now and then
     *  it does not steer for a spell, more often on later levels, so a run ends by itself */
    pilot(s) {
      const out = []
      if (s.over || s.dead) {
        if (s.held & 2) out.push(11)
        if (s.held & 32) out.push(15)
        return out
      }
      const rel = s.v - trafficFor(s.level)
      // the free road ahead in every lane, from the car's front to the nearest rear ahead (negative: a car alongside); a
      // blinking or moving changer counts in both of its lanes
      const free = [FAR, FAR, FAR, FAR, FAR]
      for (const c of s.cars) {
        if (c.y >= PB) continue
        const gap = PY - (c.y + c.len)
        if (gap < free[c.lane]) free[c.lane] = gap
        if (c.ph >= 2 && gap < free[c.to]) free[c.to] = gap
      }
      const bonus = [0, 0, 0, 0, 0]
      for (const k of s.coins) {
        const gap = PY - (k.y + COIN)
        if (gap > 0 && gap < free[k.lane]) bonus[k.lane] += COIN_BONUS
      }
      const cur = s.lane
      if (hash(s.seed, s.ticks >> 4) % 1000 < SLIP0 + SLIP_LVL * s.level) return out
      if (s.px === cur * LANE + HALF && s.queue === 0) {
        const need = rel * (SLIDE + 6) // a lane with less free road than this is not driven into (nor across)
        let best = cur
        let bestV = Math.min(free[cur], HORIZON) + bonus[cur]
        for (let l = cur - 1; l >= 0 && free[l] >= need; l--) {
          const v = Math.min(free[l], HORIZON) + bonus[l] - (cur - l) * STEP_COST
          if (v > bestV) {
            best = l
            bestV = v
          }
        }
        for (let l = cur + 1; l < LANES && free[l] >= need; l++) {
          const v = Math.min(free[l], HORIZON) + bonus[l] - (l - cur) * STEP_COST
          if (v > bestV) {
            best = l
            bestV = v
          }
        }
        if (best !== cur) out.push(best < cur ? 4 : 2)
      }
      const ahead = free[cur]
      if (s.held & 2) {
        if (ahead < BOOST_OFF) out.push(11)
      } else if (ahead > BOOST_ON) {
        out.push(1)
      }
      return out
    },
  })
})(typeof globalThis !== 'undefined' ? globalThis : this)
