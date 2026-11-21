// Step Rush (dance machine, Phase 4; Config.Cabinet.Profiles.aty_arcade_dance_01): arrows rise up the screen in time with the
// music, step on the matching arrow (the four keys) as one reaches the targets at the top. Deterministic core (see core.js).
//   chart   made from the seed at create: the song (tempo) and 32 bars of notes after a 2-bar count-in, harder every few bars
//           (quarters -> eighths -> syncopation -> sixteenth bursts, two-arrow jumps from the middle on), every 8th bar a
//           breakdown; a note never repeats the lane before it.
//   input   1..4 = a step on up / right / down / left (releases and 5 are ignored). The step takes the earliest waiting note of
//           its lane inside the GOOD window (OFFSET ticks after the note's beat is the ideal); a step just outside it (NEAR) does
//           nothing; no note of its lane near = a stray step: the combo breaks and the gauge drops (mashing empties the gauge).
//   tick    a waiting note past the GOOD window is a miss.
//   gauge   0..1000, starts at 600: hits fill it, misses and strays drain it; empty = the run is failed (over).
//   score   PERFECT 300 / GREAT 200 / GOOD 100 a note, x (1 + combo / 100) up to x2; clearing the song adds 3000 + 3 x the gauge,
//           a full combo (no miss, no stray) another 5000.
// The view-only fields (pressAt, lastJ, lastAt, lastLane) are not in the Lua port (server/games/steprush.lua).
;(function (root) {
  const Games = root.ArcadeGames

  const TICK_MS = 10
  const SONGS = [52, 48, 44] // ticks per beat: 115, 125, 136 BPM (a multiple of 4: a sixteenth is a whole number of ticks)
  const LEAD_BARS = 2
  const NOTE_BARS = 32
  const OUTRO_BARS = 1
  const OFFSET = 2 // ticks: the ideal step is this late after the beat (the screen and the sound reach the player a little late)
  const WIN = [5, 9, 14] // PERFECT / GREAT / GOOD, ticks either side of the ideal
  const BASE = [300, 200, 100]
  const GAIN = [12, 8, 3]
  const MISS_COST = 50
  const STRAY_COST = 20
  const NEAR = 25 // ticks: a step this close to a waiting note of its lane (but outside GOOD) is neither a hit nor a stray
  const GAUGE_MAX = 1000
  const GAUGE_START = 600
  const CLEAR_BONUS = 3000
  const FULL_COMBO_BONUS = 5000
  const JUMP_ODDS = [0, 0, 4, 3, 2] // by level: 1 in N bars opens with a jump (level 4: the bar's middle too)

  // the rhythms of a bar by level: the sixteenth slots (0..15) that carry a note
  const RHYTHMS = [
    [[0, 4, 8, 12], [0, 4, 8], [0, 8, 12]],
    [[0, 4, 6, 8, 12], [0, 2, 4, 8, 12], [0, 4, 8, 10, 12], [0, 4, 8, 12, 14]],
    [[0, 2, 4, 6, 8, 12], [0, 4, 6, 8, 10, 12], [0, 2, 4, 8, 10, 12, 14], [0, 3, 6, 8, 12]],
    [[0, 2, 4, 6, 8, 10, 12, 14], [0, 2, 4, 6, 8, 10, 12], [0, 3, 6, 8, 10, 12, 14], [0, 2, 4, 6, 8, 11, 12, 14]],
    [[0, 2, 4, 6, 8, 10, 12, 13, 14], [0, 1, 2, 4, 6, 8, 10, 12, 14], [0, 2, 4, 6, 8, 9, 10, 12, 14, 15], [0, 2, 3, 4, 6, 8, 10, 11, 12, 14]],
  ]
  const BREAK = [[0, 8], [0, 4, 8]]

  /** the level of note bar b (0-based): quarters, eighths, syncopation, steady eighths, sixteenth bursts */
  function level(b) {
    return b < 4 ? 0 : b < 10 ? 1 : b < 18 ? 2 : b < 26 ? 3 : 4
  }

  /** a lane (code 1..4) other than `prev` (0 = any) */
  function lane(s, prev) {
    if (prev === 0) return 1 + (s.next() % 4)
    return 1 + ((prev - 1 + 1 + (s.next() % 3)) % 4)
  }

  function push(s, t, l, kind) {
    s.nt.push(t)
    s.nl.push(l)
    s.nk.push(kind)
    s.nj.push(0)
  }

  function chart(s) {
    let prev = 0
    for (let b = 0; b < NOTE_BARS; b++) {
      const lvl = level(b)
      const brk = b % 8 === 7
      const set = brk ? BREAK : RHYTHMS[lvl]
      const slots = set[s.next() % set.length]
      const t0 = s.lead + b * s.barT
      for (let k = 0; k < slots.length; k++) {
        const slot = slots[k]
        const t = t0 + slot * s.slotT
        const kind = slot % 4 === 0 ? 0 : slot % 2 === 0 ? 1 : 2 // quarter / eighth / sixteenth (the note's colour)
        const a = lane(s, prev)
        push(s, t, a, kind)
        prev = a
        if (!brk && lvl >= 2 && (slot === 0 || (lvl >= 4 && slot === 8)) && s.next() % JUMP_ODDS[lvl] === 0) {
          const j = lane(s, a)
          push(s, t, j, kind)
          prev = j
        }
      }
    }
  }

  function gauge(s, d) {
    s.gauge = Math.min(GAUGE_MAX, Math.max(0, s.gauge + d))
    if (s.gauge === 0) s.failed = true
  }

  /** note i judged j: 1 PERFECT, 2 GREAT, 3 GOOD, 4 MISS */
  function judge(s, i, j) {
    s.nj[i] = j
    s.counts[j]++
    if (j <= 3) {
      s.combo++
      if (s.combo > s.maxCombo) s.maxCombo = s.combo
      s.score += Math.floor((BASE[j - 1] * (100 + Math.min(s.combo, 100))) / 100)
      gauge(s, GAIN[j - 1])
    } else {
      s.combo = 0
      gauge(s, -MISS_COST)
    }
    s.lastJ = j
    s.lastAt = s.t
    s.lastLane = s.nl[i]
  }

  Games.register({
    key: 'steprush',
    tickMs: TICK_MS,
    OFFSET,
    WIN,
    LEAD_BARS,
    NOTE_BARS,
    level,

    create(seed) {
      const s = {
        next: Games.rng(seed),
        song: 0,
        bpt: 0,
        slotT: 0,
        barT: 0,
        lead: 0,
        end: 0,
        nt: [], // note ticks (the beat), in order
        nl: [], // lanes (codes 1..4)
        nk: [], // 0 quarter, 1 eighth, 2 sixteenth
        nj: [], // 0 waiting, 1 PERFECT, 2 GREAT, 3 GOOD, 4 MISS
        head: 0, // the first note not yet judged or passed
        t: 0,
        combo: 0,
        maxCombo: 0,
        gauge: GAUGE_START,
        score: 0,
        counts: [0, 0, 0, 0, 0],
        strays: 0,
        failed: false,
        cleared: false,
        // view only
        pressAt: [-99, -99, -99, -99, -99],
        lastJ: 0,
        lastAt: -99,
        lastLane: 0,
      }
      s.song = s.next() % SONGS.length
      s.bpt = SONGS[s.song]
      s.slotT = s.bpt / 4
      s.barT = s.bpt * 4
      s.lead = LEAD_BARS * s.barT
      s.end = (LEAD_BARS + NOTE_BARS + OUTRO_BARS) * s.barT
      chart(s)
      return s
    },

    input(s, code) {
      if (s.failed || s.cleared) return
      if (code < 1 || code > 4) return
      s.pressAt[code] = s.t
      const t = s.t - OFFSET
      const n = s.nt.length
      let near = false
      for (let i = s.head; i < n; i++) {
        const d = s.nt[i] - t
        if (d > NEAR) break
        if (s.nj[i] !== 0 || s.nl[i] !== code) continue
        const a = d < 0 ? -d : d
        if (a <= WIN[2]) {
          judge(s, i, a <= WIN[0] ? 1 : a <= WIN[1] ? 2 : 3)
          return
        }
        if (a <= NEAR) near = true
      }
      if (near) return // a little early or late: the note waits (or is missed), no stray
      s.strays++
      s.combo = 0
      gauge(s, -STRAY_COST)
      s.lastJ = 5
      s.lastAt = s.t
      s.lastLane = code
    },

    tick(s) {
      if (s.failed || s.cleared) return
      s.t++
      const late = s.t - OFFSET - WIN[2]
      const n = s.nt.length
      while (s.head < n && !s.failed) {
        const i = s.head
        if (s.nj[i] === 0) {
          if (s.nt[i] >= late) break
          judge(s, i, 4)
        }
        s.head++
      }
      if (!s.failed && s.t >= s.end) {
        s.cleared = true
        s.score += CLEAR_BONUS + 3 * s.gauge
        if (s.counts[4] === 0 && s.strays === 0) s.score += FULL_COMBO_BONUS
      }
    },

    over(s) {
      return s.failed || s.cleared
    },

    score(s) {
      return s.score
    },

    /** autopilot: a step on every note at its ideal tick (the attract demo, the DevMode bot) */
    pilot(s) {
      const out = []
      if (s.failed || s.cleared) return out
      const t = s.t - OFFSET
      for (let i = s.head; i < s.nt.length && s.nt[i] <= t; i++) {
        if (s.nj[i] === 0 && s.nt[i] === t) out.push(s.nl[i])
      }
      return out
    },
  })
})(typeof globalThis !== 'undefined' ? globalThis : this)
