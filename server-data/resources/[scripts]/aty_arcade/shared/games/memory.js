// Memory Lights (cabinet game, Phase 3): our own repeat-the-sequence game. Four pads around a hub (up, right, down, left); every
// round the screen plays the sequence, one step longer each round and a little faster, then the player repeats it. A wrong pad or
// a long wait costs a life (three) and the same sequence is shown again. Deterministic core (see core.js): the sequence comes from
// the seed, every phase is counted in ticks (50 Hz), integer state only.
//   input   1..4 = press the up / right / down / left pad (counts only while it is the player's turn); 11..14 = release (ends the
//           press glow); 5 / 15 unused
//   score   10 per correct press + 50 x round for every completed round
;(function (root) {
  const Games = root.ArcadeGames

  // phases
  const SHOW = 1 // the sequence plays; presses are ignored
  const INPUT = 2 // the player repeats it
  const PAUSE = 3 // the round is done, the next one is coming
  const FAIL = 4 // a wrong pad or too slow: a life is gone

  // why a pad is lit
  const LIT_SHOW = 1
  const LIT_PRESS = 2
  const LIT_WRONG = 3

  // why a life was lost
  const FAIL_WRONG = 1
  const FAIL_SLOW = 2

  const LIVES = 3
  const LEAD = 35 // ticks of darkness before a sequence plays
  const PAUSE_TICKS = 40 // after a completed round
  const FAIL_TICKS = 60 // the WRONG! screen
  const TIMEOUT = 200 // 4 s without a press on the player's turn
  const MIN_GLOW = 8 // a tap glows at least this long
  const PILOT_PACE = 12 // the autopilot presses every 12 ticks...
  const PILOT_HOLD = 6 // ...and lets go after 6

  /** ticks a pad stays lit while the sequence plays: 0.6 s in round 1, 0.24 s from round 10 */
  const onTicks = (round) => Math.max(12, 30 - 2 * (round - 1))
  /** ticks between two steps: 0.28 s in round 1, 0.12 s from round 9 */
  const offTicks = (round) => Math.max(6, 14 - (round - 1))

  function enterShow(s) {
    s.phase = SHOW
    s.step = 0
    s.on = 0
    s.timer = LEAD
    s.pos = 0
    s.lit = 0
    s.why = 0
    s.glow = 0
    s.fail = 0
    s.want = 0
  }

  function loseLife(s, why, pad) {
    s.lives--
    s.phase = FAIL
    s.timer = FAIL_TICKS
    s.fail = why
    s.want = s.seq[s.pos]
    s.lit = pad
    s.why = pad ? LIT_WRONG : 0
    s.glow = 0
  }

  Games.register({
    key: 'memory',
    tickMs: 20,
    LIVES,
    TIMEOUT,
    SHOW,
    INPUT,
    PAUSE,
    FAIL,
    LIT_SHOW,
    LIT_PRESS,
    LIT_WRONG,
    FAIL_WRONG,
    FAIL_SLOW,
    onTicks,
    offTicks,

    create(seed) {
      const s = {
        seed: seed >>> 0,
        next: Games.rng(seed),
        seq: [], // pads 1..4
        round: 1,
        lives: LIVES,
        phase: SHOW,
        timer: 0, // ticks left in the current show step / pause / fail screen
        step: 0, // show: the step playing (or about to)
        on: 0, // show: 1 while that step is lit
        pos: 0, // input: correct presses so far in this attempt
        idle: 0, // input: ticks since the turn began or the last correct press
        lit: 0, // the pad lit now (0 none)
        why: 0, // LIT_*
        glow: 0, // a press glows at least this many more ticks
        held: 0, // bitmask of the pads held (1 << pad)
        pressT: 0, // s.ticks at the last press (the autopilot's clock)
        fail: 0, // FAIL_* while the phase is FAIL
        want: 0, // the pad that was expected when the life was lost
        presses: 0, // correct presses in total
        score: 0,
        over: false,
        ticks: 0,
      }
      s.seq.push((s.next() % 4) + 1)
      enterShow(s)
      return s
    },

    input(s, code) {
      if (s.over) return
      if (code >= 11 && code <= 14) {
        const pad = code - 10
        s.held &= ~(1 << pad)
        if (s.why === LIT_PRESS && s.lit === pad && s.glow === 0) {
          s.lit = 0
          s.why = 0
        }
        return
      }
      if (code < 1 || code > 4) return
      s.held |= 1 << code
      s.pressT = s.ticks
      if (s.phase !== INPUT) return // watching, between rounds, after a mistake: no effect, no penalty

      if (code !== s.seq[s.pos]) {
        loseLife(s, FAIL_WRONG, code)
        return
      }
      s.lit = code
      s.why = LIT_PRESS
      s.glow = MIN_GLOW
      s.pos++
      s.presses++
      s.idle = 0
      s.score += 10
      if (s.pos >= s.seq.length) {
        s.score += 50 * s.round
        s.phase = PAUSE
        s.timer = PAUSE_TICKS
      }
    },

    tick(s) {
      if (s.over) return
      s.ticks++

      // a press glows while held, at least MIN_GLOW ticks
      if (s.why === LIT_PRESS) {
        if (s.glow > 0) s.glow--
        else if (!(s.held & (1 << s.lit))) {
          s.lit = 0
          s.why = 0
        }
      }

      if (s.phase === SHOW) {
        if (--s.timer > 0) return
        if (s.on) {
          s.on = 0
          s.lit = 0
          s.why = 0
          s.step++
          s.timer = offTicks(s.round)
        } else if (s.step < s.seq.length) {
          s.on = 1
          s.lit = s.seq[s.step]
          s.why = LIT_SHOW
          s.timer = onTicks(s.round)
        } else {
          s.phase = INPUT
          s.pos = 0
          s.idle = 0
        }
      } else if (s.phase === INPUT) {
        if (++s.idle >= TIMEOUT) loseLife(s, FAIL_SLOW, 0)
      } else if (s.phase === PAUSE) {
        if (--s.timer > 0) return
        s.round++
        s.seq.push((s.next() % 4) + 1)
        enterShow(s)
      } else if (s.phase === FAIL) {
        if (--s.timer > 0) return
        if (s.lives <= 0) s.over = true
        else enterShow(s)
      }
    },

    over(s) {
      return s.over
    },

    score(s) {
      return s.score
    },

    /** autopilot: repeats the sequence a press every PILOT_PACE ticks; from round 6 it slips more and more (a hash of the state) */
    pilot(s) {
      const out = []
      if (s.held && s.ticks - s.pressT >= PILOT_HOLD) {
        for (let p = 1; p <= 4; p++) if (s.held & (1 << p)) out.push(10 + p)
        return out
      }
      if (s.over || s.held || s.phase !== INPUT || s.idle < PILOT_PACE) return out
      const want = s.seq[s.pos]
      let pad = want
      if (s.round >= 6) {
        let h = Math.imul(s.seed ^ Math.imul(s.round, 0x9e3779b1) ^ Math.imul(s.pos + 1, 0x85ebca6b) ^ Math.imul(s.ticks + 1, 0xc2b2ae35), 0x27d4eb2d)
        h = (h ^ (h >>> 15)) >>> 0
        if (h % 100 < Math.min(40, 4 * (s.round - 5))) pad = (want % 4) + 1
      }
      out.push(pad)
      return out
    },
  })
})(typeof globalThis !== 'undefined' ? globalThis : this)
