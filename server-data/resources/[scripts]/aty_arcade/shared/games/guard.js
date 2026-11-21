// Core Guard (cabinet game, Phase 3): our own four-way defence game. A glowing core sits in the middle of the arena; attackers
// crawl in along four lanes (up, right, down, left) and break one of its three shields when they touch it. Every press of a
// direction fires one bolt down that lane; the action button sets off a PULSE that wipes out everything close to the core (one
// charge to start, another every 25 kills, two at most). Three kinds of attackers: runners (one hit), brutes (three hits, slow,
// pushed back a little by every hit that does not finish them) and dashers (one hit; they stop at mid-lane, flare up, then dash
// in). Every 12 s the level rises: they come faster and more often. Deterministic core (see core.js): integer fixed point, 16
// sub-units per pixel, every distance measured from the core's centre along a lane; the rng is drawn only when an attacker spawns.
// The attackers of a lane never pass each other (a follower queues GAP behind the one ahead), so a lane stays sorted nearest
// first and a bolt only ever has to be checked against the nearest attacker of its lane.
// A bolt that flies off the arena without hitting anything resets the combo and heats the core (it cools by itself); too many
// misses in a row overheat it, which costs a shield like a breach. That keeps blind spraying of all four lanes from outlasting
// aimed play. A pulse also swallows every bolt in flight, so the ones aimed at what it destroyed do not count as misses.
//   input   1..4 = fire up / right / down / left (one bolt per press, a short cooldown per lane, presses during it are dropped),
//           5 = pulse; 11..15 ignored
//   score   10 x the combo per kill (30 x for a brute), the combo counted up to 10; a miss or a breach resets the combo
;(function (root) {
  const Games = root.ArcadeGames

  const SUB = 16 // sub-units per pixel
  const LANE = 160 * SUB // attackers enter this far from the core's centre
  const CORE_R = 18 * SUB // the core's shell: an attacker whose front reaches it breaks a shield; bolts start here
  const OUT = LANE + 10 * SUB // a bolt beyond this has missed everything
  const GAP = 22 * SUB // the least centre-to-centre spacing of two attackers in a lane (followers queue behind)
  const SPAWN_GAP = 34 * SUB // a lane takes a new attacker only once its last one is this far in
  const MAX_A = 8 // attackers per lane
  const MAX_B = 4 // bolts per lane
  const RUNNER = 1
  const BRUTE = 2
  const DASHER = 3
  const RAD = [0, 6 * SUB, 9 * SUB, 7 * SUB] // index = kind: the body's radius, its front is d - RAD
  const HP = [0, 1, 3, 1]
  const SPEED = [0, 12, 7, 13] // sub-units per tick (50 Hz) at level 1; x (7 + level) / 8 above it
  const DASH_V = 56 // a dasher's dash, scaled with the level the same way
  const MID = 84 * SUB // where a dasher stops to flare up
  const BOLT_V = 6 * SUB // 300 px/s
  const COOLDOWN = 7 // ticks between two bolts down the same lane
  const KNOCK = 6 * SUB // a hit that does not kill pushes the attacker back this far (never into the one behind)
  const PULSE_R = 64 * SUB // the pulse destroys every attacker whose front is this close
  const PULSE_FX = 24 // ticks the pulse ring spreads (drawing only)
  const MAX_CHARGES = 2
  const CHARGE_KILLS = 25 // kills for a new pulse charge
  const SHIELDS = 3
  const HEAT_MISS = 100 // heat a missed bolt adds; the core sheds 1 per tick (a miss is gone after 2 s)
  const HEAT_MAX = 600 // ...and at this much (six quick misses) it overheats: a shield is lost, the heat starts over
  const FLASH = 30 // ticks the core flashes after a lost shield (drawing only)
  const SHAKE = 18 // ticks the arena shakes after a lost shield (drawing only)
  const HIT_FLASH = 6 // ticks an attacker flashes after a hit it survived (drawing only)
  const DEATH = 60 // ticks between the last shield and the end of the run
  const LEVEL_TICKS = 600 // 12 s per level
  const MAX_LEVEL = 14
  const LEVEL_FLASH = 90 // ticks the LEVEL banner shows (drawing only)
  const SPAWN0 = 56 // ticks between two spawns at level 1 (plus up to half of it at random), SPAWN_LV fewer per level
  const SPAWN_LV = 4
  const SPAWN_MIN = 16
  const FIRST_SPAWN = 50
  const MAX_COMBO = 10
  const BURST_LIFE = 30 // a kill's burst (drawing only)
  const MAX_BURSTS = 12
  const BREACH = 4 // a burst's kind for a breach (1..3 = the attacker killed)
  const URGENT = 30 * SUB // the autopilot treats a flaring or dashing dasher as this much closer

  /** ticks a dasher flares at mid-lane before it dashes: 1 s at level 1, 0.52 s from level 13 */
  const waitTicks = (level) => Math.max(26, 52 - 2 * level)

  /** removes attacker j of lane l; the ones behind it move up a slot */
  function removeAt(s, l, j) {
    const n = --s.an[l]
    for (let i = l * MAX_A + j, end = l * MAX_A + n; i < end; i++) {
      s.ad[i] = s.ad[i + 1]
      s.ak[i] = s.ak[i + 1]
      s.ah[i] = s.ah[i + 1]
      s.ap[i] = s.ap[i + 1]
      s.at[i] = s.at[i + 1]
      s.af[i] = s.af[i + 1]
    }
  }

  /** removes bolt j of lane l */
  function removeBolt(s, l, j) {
    const n = --s.bn[l]
    for (let i = l * MAX_B + j, end = l * MAX_B + n; i < end; i++) s.bd[i] = s.bd[i + 1]
  }

  /** a kill or a breach for the screens: where, what, how many points (the oldest goes when the list is full) */
  function burst(s, lane, d, kind, pts) {
    if (s.bursts.length >= MAX_BURSTS) s.bursts.shift()
    s.bursts.push({ lane, d, kind, pts, life: BURST_LIFE })
  }

  /** the nearest attacker of lane l is destroyed */
  function kill(s, l) {
    const i = l * MAX_A
    const k = s.ak[i]
    s.combo++
    s.kills++
    const pts = (k === BRUTE ? 30 : 10) * Math.min(s.combo, MAX_COMBO)
    s.score += pts
    if (s.charges < MAX_CHARGES && ++s.chargeKills >= CHARGE_KILLS) {
      s.charges++
      s.chargeKills = 0
    }
    burst(s, l, s.ad[i], k, pts)
    removeAt(s, l, 0)
  }

  /** a bolt reached the nearest attacker of lane l */
  function strike(s, l) {
    const i = l * MAX_A
    if (--s.ah[i] <= 0) {
      kill(s, l)
      return
    }
    s.af[i] = HIT_FLASH
    const lim = s.an[l] > 1 ? s.ad[i + 1] - GAP : LANE
    const d = Math.min(s.ad[i] + KNOCK, lim)
    if (d > s.ad[i]) s.ad[i] = d
  }

  /** a breach or an overheat: a shield is gone, the combo too */
  function loseShield(s) {
    if (s.shields > 0) s.shields--
    s.combo = 0
    s.flash = FLASH
    s.shake = SHAKE
  }

  /** the nearest attacker of lane l touched the core */
  function breach(s, l) {
    const i = l * MAX_A
    burst(s, l, s.ad[i], BREACH, 0)
    removeAt(s, l, 0)
    s.breaches++
    loseShield(s)
  }

  /** a new attacker at the far end of a lane: the lane, the kind and the next wait come from the rng (three draws, always) */
  function spawn(s) {
    const lv = s.level
    const iv = Math.max(SPAWN_MIN, SPAWN0 - SPAWN_LV * (lv - 1))
    const lane = s.next() % 4
    const r = s.next() % 100
    s.spawnT = iv + (s.next() % ((iv >> 1) + 1))
    const bruteP = lv >= 3 ? Math.min(24, 4 + 2 * lv) : 0
    const dashP = lv >= 2 ? Math.min(28, 6 + 3 * lv) : 0
    let k = RUNNER
    if (r < bruteP) k = BRUTE
    else if (r < bruteP + dashP) k = DASHER
    // the drawn lane, or the next one round that has room (none: this spawn is skipped)
    for (let t = 0; t < 4; t++) {
      const l = (lane + t) & 3
      const n = s.an[l]
      if (n >= MAX_A || (n > 0 && s.ad[l * MAX_A + n - 1] > LANE - SPAWN_GAP)) continue
      const i = l * MAX_A + n
      s.ad[i] = LANE
      s.ak[i] = k
      s.ah[i] = HP[k]
      s.ap[i] = 0
      s.at[i] = 0
      s.af[i] = 0
      s.an[l] = n + 1
      return
    }
  }

  /** the autopilot's dice: a hash of the seed, a counter and a salt (never the rng, never the state) */
  function hash(s, n, salt) {
    let h = Math.imul(s.seed ^ Math.imul(n + 1, 0x9e3779b1) ^ salt, 0x85ebca6b)
    h = Math.imul(h ^ (h >>> 13), 0xc2b2ae35)
    return (h ^ (h >>> 16)) >>> 0
  }

  Games.register({
    key: 'guard',
    tickMs: 20,
    SUB,
    LANE,
    CORE_R,
    MAX_A,
    MAX_B,
    RUNNER,
    BRUTE,
    DASHER,
    BREACH,
    RAD,
    HP,
    MID,
    BOLT_V,
    COOLDOWN,
    PULSE_R,
    PULSE_FX,
    MAX_CHARGES,
    CHARGE_KILLS,
    SHIELDS,
    HEAT_MAX,
    FLASH,
    SHAKE,
    HIT_FLASH,
    DEATH,
    LEVEL_TICKS,
    MAX_LEVEL,
    LEVEL_FLASH,
    MAX_COMBO,
    BURST_LIFE,
    waitTicks,

    create(seed) {
      return {
        seed: seed >>> 0,
        next: Games.rng(seed),
        // attackers, a struct of arrays: lane l uses slots l * MAX_A .. l * MAX_A + an[l] - 1, the nearest to the core first
        an: [0, 0, 0, 0],
        ad: new Array(4 * MAX_A).fill(0), // distance of the centre from the core's centre
        ak: new Array(4 * MAX_A).fill(0), // kind
        ah: new Array(4 * MAX_A).fill(0), // hits left
        ap: new Array(4 * MAX_A).fill(0), // a dasher's phase: 0 walking in, 1 flaring at mid-lane, 2 dashing
        at: new Array(4 * MAX_A).fill(0), // a flaring dasher's ticks left
        af: new Array(4 * MAX_A).fill(0), // hit flash (drawing only)
        // bolts: lane l uses slots l * MAX_B .. l * MAX_B + bn[l] - 1, the oldest (farthest out) first
        bn: [0, 0, 0, 0],
        bd: new Array(4 * MAX_B).fill(0), // distance of the bolt's tip from the core's centre
        cd: [0, 0, 0, 0], // ticks before the lane can fire again
        fire: 0, // lanes pressed before this tick, a bitmask (1 << lane)
        pulse: 0, // the action pressed before this tick
        charges: 1,
        chargeKills: 0, // kills towards the next charge
        shields: SHIELDS,
        heat: 0, // misses heat the core, HEAT_MAX overheats it
        hot: 0, // ticks the OVERHEAT warning shows (drawing only)
        combo: 0,
        kills: 0,
        breaches: 0,
        misses: 0,
        overheats: 0,
        shots: 0,
        shotT: 0, // s.ticks at the last bolt (the autopilot's clock)
        aim: 0, // the lane of the last bolt (drawing only)
        pulses: 0,
        level: 1,
        lvFlash: 0,
        spawnT: FIRST_SPAWN,
        flash: 0,
        shake: 0,
        pulseFx: 0,
        bursts: [], // { lane, d, kind (1..3 a kill, BREACH), pts, life } for the screens
        dead: 0,
        score: 0,
        over: false,
        ticks: 0,
      }
    },

    input(s, code) {
      if (s.over || s.dead) return
      if (code >= 1 && code <= 4) s.fire |= 1 << (code - 1)
      else if (code === 5) s.pulse = 1
    },

    tick(s) {
      if (s.over) return
      s.ticks++
      for (let i = s.bursts.length - 1; i >= 0; i--) {
        if (--s.bursts[i].life <= 0) s.bursts.splice(i, 1)
      }
      if (s.flash > 0) s.flash--
      if (s.shake > 0) s.shake--
      if (s.pulseFx > 0) s.pulseFx--
      if (s.lvFlash > 0) s.lvFlash--
      if (s.hot > 0) s.hot--
      if (s.dead) {
        if (--s.dead === 0) s.over = true
        return
      }
      if (s.ticks % LEVEL_TICKS === 0 && s.level < MAX_LEVEL) {
        s.level++
        s.lvFlash = LEVEL_FLASH
      }
      if (s.heat > 0) s.heat--

      // the presses: one bolt per pressed lane that is ready, then the pulse
      for (let l = 0; l < 4; l++) {
        if (s.cd[l] > 0) s.cd[l]--
        if ((s.fire & (1 << l)) === 0 || s.cd[l] > 0 || s.bn[l] >= MAX_B) continue
        s.bd[l * MAX_B + s.bn[l]] = CORE_R
        s.bn[l]++
        s.cd[l] = COOLDOWN
        s.shots++
        s.shotT = s.ticks
        s.aim = l
      }
      s.fire = 0
      if (s.pulse) {
        s.pulse = 0
        if (s.charges > 0) {
          s.charges--
          s.pulses++
          s.pulseFx = PULSE_FX
          for (let l = 0; l < 4; l++) {
            const a = l * MAX_A
            while (s.an[l] > 0 && s.ad[a] - RAD[s.ak[a]] <= PULSE_R) kill(s, l)
            s.bn[l] = 0
          }
        }
      }

      // the attackers come in, each queueing behind the one ahead; the nearest one may reach the core
      const mul = 7 + s.level
      for (let l = 0; l < 4; l++) {
        const a = l * MAX_A
        for (let j = 0, n = s.an[l]; j < n; j++) {
          const i = a + j
          const k = s.ak[i]
          let v = (SPEED[k] * mul) >> 3
          if (k === DASHER) {
            if (s.ap[i] === 1) {
              v = 0
              if (--s.at[i] <= 0) s.ap[i] = 2
            } else if (s.ap[i] === 2) v = (DASH_V * mul) >> 3
          }
          let d = s.ad[i] - v
          if (j > 0 && d < s.ad[i - 1] + GAP) d = s.ad[i - 1] + GAP
          if (k === DASHER && s.ap[i] === 0 && d <= MID) {
            d = MID // never behind the one ahead: d was already at least that one + GAP
            s.ap[i] = 1
            s.at[i] = waitTicks(s.level)
          }
          s.ad[i] = d
          if (s.af[i] > 0) s.af[i]--
        }
        if (s.an[l] > 0 && s.ad[a] - RAD[s.ak[a]] <= CORE_R) breach(s, l)
      }
      if (s.shields === 0) {
        s.dead = DEATH
        return
      }

      // the bolts fly out; the farthest one of a lane meets that lane's nearest attacker first
      for (let l = 0; l < 4; l++) {
        const a = l * MAX_A
        let j = 0
        while (j < s.bn[l]) {
          const i = l * MAX_B + j
          const d = s.bd[i] + BOLT_V
          s.bd[i] = d
          if (s.an[l] > 0 && d >= s.ad[a] - RAD[s.ak[a]]) {
            removeBolt(s, l, j)
            strike(s, l)
          } else if (d > OUT) {
            removeBolt(s, l, j)
            s.combo = 0
            s.misses++
            s.heat += HEAT_MISS
            if (s.heat >= HEAT_MAX) {
              s.heat = 0
              s.overheats++
              s.hot = FLASH
              loseShield(s)
            }
          } else {
            j++
          }
        }
      }
      if (s.shields === 0) {
        s.dead = DEATH
        return
      }

      if (--s.spawnT <= 0) spawn(s)
    },

    over(s) {
      return s.over
    },

    score(s) {
      return s.score
    },

    /**
     * autopilot: pulse when three or more are inside the pulse radius; otherwise, at its own pace, shoot the lane whose next
     * attacker not yet covered by the bolts in flight is closest to the core (a flaring dasher counts as closer). It hesitates
     * and fires down a wrong lane now and then, more often the higher the level and the sloppier this run's pilot (a hash of the
     * seed), so a run ends on its own.
     */
    pilot(s) {
      if (s.over || s.dead) return []
      if (s.charges > 0 && !s.pulse) {
        let near = 0
        for (let l = 0; l < 4; l++) {
          const a = l * MAX_A
          for (let j = 0; j < s.an[l] && s.ad[a + j] - RAD[s.ak[a + j]] <= PULSE_R; j++) near++
        }
        if (near >= 3) return [5]
      }
      const sloppy = hash(s, 0, 0x5c1) % 8 // this run's pilot: 0 sharp .. 7 sloppy
      const h = hash(s, s.shots, 0x51ed)
      let pace = 8 + (h % 7)
      if ((h >>> 8) % 100 < 4 + 2 * s.level + 2 * sloppy) pace += 14 + ((h >>> 16) % 32)
      if (s.ticks - s.shotT < pace) return []

      let best = -1
      let bestD = 0
      for (let l = 0; l < 4; l++) {
        if (s.cd[l] > 0 || s.bn[l] >= MAX_B) continue
        const a = l * MAX_A
        let left = s.bn[l] // the bolts on their way take the first attackers' hits
        for (let j = 0; j < s.an[l]; j++) {
          const i = a + j
          if (left >= s.ah[i]) {
            left -= s.ah[i]
            continue
          }
          let d = s.ad[i] - RAD[s.ak[i]]
          if (s.ak[i] === DASHER && s.ap[i] !== 0) d -= URGENT
          if (best < 0 || d < bestD) {
            best = l
            bestD = d
          }
          break
        }
      }
      if (best < 0) return []
      if ((h >>> 20) % 100 < 3 + s.level + sloppy) {
        const wrong = (best + 1 + ((h >>> 4) % 3)) & 3
        if (s.cd[wrong] === 0 && s.bn[wrong] < MAX_B) return [wrong + 1]
      }
      return [best + 1]
    },
  })
})(typeof globalThis !== 'undefined' ? globalThis : this)
