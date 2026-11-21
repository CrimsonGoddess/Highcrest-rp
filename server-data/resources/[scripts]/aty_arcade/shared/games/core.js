// Cabinet games (spec 13 Phase 3): the deterministic cores the cabinet screen plays (DUI page, bundled by Vite). The server replays
// a run with their Lua ports in server/games/*.lua (a JS file on the server would give the resource a JS runtime that wakes every
// frame): a change here is made there too, and `node tools/games/compare.js` must still report 0 diffs. Plain script, no module
// syntax: every file registers itself on globalThis.ArcadeGames (a side-effect import in the browser, `require` in the tool).
//
// A game is { key, tickMs, create(seed), input(state, code), tick(state), over(state), score(state) }:
//   - integer state only, no Math.random / Date / floats that depend on the engine, so the same seed + the same inputs give the same
//     game everywhere;
//   - `input(state, code)` takes a button press (1 up, 2 right, 3 down, 4 left, 5 action) or its release (11..15) and is applied
//     BEFORE the tick it was recorded at; `tick(state)` advances one fixed step of tickMs;
//   - `pilot(state)` (optional) = the codes an autopilot would send now (the attract demo, the DevMode bot); it must not change the
//     state.
// A run is replayed from its seed and its input log, a flat array [t0, c0, t1, c1, ...] with non-decreasing ticks.
;(function (root) {
  const Games = root.ArcadeGames || (root.ArcadeGames = {})
  Games.list = Games.list || {}

  /** mulberry32: a 32-bit integer generator, identical in every JS engine */
  Games.rng = function (seed) {
    let a = seed >>> 0
    return function next() {
      a = (a + 0x6d2b79f5) >>> 0
      let t = a
      t = Math.imul(t ^ (t >>> 15), t | 1)
      t ^= t + Math.imul(t ^ (t >>> 7), t | 61)
      return (t ^ (t >>> 14)) >>> 0
    }
  }

  Games.register = function (game) {
    Games.list[game.key] = game
  }

  /**
   * Replays a run: the state after `endTick` ticks (or at the tick the game ended, whichever comes first).
   * @returns {{ ok: boolean, err?: string, ticks: number, over: boolean, score: number, inputs: number }}
   */
  Games.replay = function (key, seed, inputs, endTick, maxTicks) {
    const game = Games.list[key]
    if (!game) return { ok: false, err: 'unknown_game', ticks: 0, over: false, score: 0, inputs: 0 }

    const log = Array.isArray(inputs) ? inputs : []
    if (log.length % 2 !== 0) return { ok: false, err: 'odd_log', ticks: 0, over: false, score: 0, inputs: 0 }

    const limit = Math.max(0, Math.min(endTick | 0, maxTicks | 0))
    const state = game.create(seed >>> 0)
    let i = 0
    let last = 0
    let t = 0
    for (; t < limit && !game.over(state); t++) {
      while (i < log.length && log[i] === t) {
        game.input(state, log[i + 1] | 0)
        i += 2
      }
      if (i < log.length && log[i] < t) return { ok: false, err: 'unordered_log', ticks: t, over: false, score: 0, inputs: i / 2 }
      game.tick(state)
      last = t + 1
    }
    return { ok: true, ticks: last, over: game.over(state), score: game.score(state), inputs: i / 2 }
  }
})(typeof globalThis !== 'undefined' ? globalThis : this)
