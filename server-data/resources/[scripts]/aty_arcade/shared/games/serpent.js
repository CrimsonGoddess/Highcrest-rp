// Serpent (cabinet game, Phase 3): steer a growing line around a 24 x 18 field, eat the dots, never hit the wall or yourself.
// Deterministic core (see core.js): integer grid, the dots come from the seed, the speed from the dots eaten.
//   input   1..4 = turn up / right / down / left (a reversal is ignored; up to two turns wait for the next moves)
//   tick    every `period` ticks the head moves one cell: 5 cells/s at the start, one tick faster every 5 dots, 10 cells/s at most
//   score   10 per dot + 5 x the speed level it was eaten at
;(function (root) {
  const Games = root.ArcadeGames

  const W = 24
  const H = 18
  const START_PERIOD = 4 // ticks per move at 50 ms a tick: 5 cells/s
  const MIN_PERIOD = 2 // 10 cells/s
  const DOTS_PER_LEVEL = 5
  const DX = [0, 0, 1, 0, -1] // index = direction code 1..4
  const DY = [0, -1, 0, 1, 0]

  function placeDot(s) {
    const free = W * H - s.body.length
    if (free <= 0) {
      s.dot = -1
      return
    }
    let k = s.next() % free
    for (let cell = 0; cell < W * H; cell++) {
      if (s.occupied[cell]) continue
      if (k === 0) {
        s.dot = cell
        return
      }
      k--
    }
  }

  Games.register({
    key: 'serpent',
    tickMs: 50,
    width: W,
    height: H,

    create(seed) {
      const s = {
        next: Games.rng(seed),
        body: [], // cells, head first
        occupied: new Uint8Array(W * H),
        dir: 2,
        queue: [],
        period: START_PERIOD,
        wait: START_PERIOD,
        dot: -1,
        dots: 0,
        score: 0,
        dead: false,
        ticks: 0,
      }
      const y = H >> 1
      for (let i = 0; i < 4; i++) {
        const cell = y * W + (8 - i)
        s.body.push(cell)
        s.occupied[cell] = 1
      }
      placeDot(s)
      return s
    },

    input(s, code) {
      if (code < 1 || code > 4 || s.dead || s.queue.length >= 2) return
      const prev = s.queue.length ? s.queue[s.queue.length - 1] : s.dir
      if (code === prev || (code + 2 - 1) % 4 + 1 === prev) return // the same way, or straight back
      s.queue.push(code)
    },

    tick(s) {
      if (s.dead) return
      s.ticks++
      if (--s.wait > 0) return
      s.wait = s.period

      if (s.queue.length) s.dir = s.queue.shift()
      const head = s.body[0]
      const x = (head % W) + DX[s.dir]
      const y = ((head / W) | 0) + DY[s.dir]
      if (x < 0 || x >= W || y < 0 || y >= H) {
        s.dead = true
        return
      }
      const cell = y * W + x
      const eats = cell === s.dot
      if (!eats) {
        const tail = s.body.pop()
        s.occupied[tail] = 0
      }
      if (s.occupied[cell]) {
        s.dead = true
        return
      }
      s.body.unshift(cell)
      s.occupied[cell] = 1

      if (eats) {
        s.dots++
        const level = START_PERIOD - s.period
        s.score += 10 + 5 * level
        if (s.dots % DOTS_PER_LEVEL === 0 && s.period > MIN_PERIOD) s.period--
        placeDot(s)
        if (s.dot < 0) s.dead = true // the field is full: the run is over (a perfect one)
      }
    },

    over(s) {
      return s.dead
    },

    score(s) {
      return s.score
    },

    /** autopilot: turn towards the dot, never into a wall or itself (the attract demo, the DevMode bot) */
    pilot(s) {
      if (s.dead) return []
      const head = s.body[0]
      const hx = head % W
      const hy = (head / W) | 0
      const tx = s.dot % W
      const ty = (s.dot / W) | 0
      let best = 0
      let bestD = 1e9
      for (let c = 1; c <= 4; c++) {
        const nx = hx + DX[c]
        const ny = hy + DY[c]
        if (nx < 0 || nx >= W || ny < 0 || ny >= H || s.occupied[ny * W + nx]) continue
        const d = Math.abs(nx - tx) + Math.abs(ny - ty)
        if (d < bestD) {
          bestD = d
          best = c
        }
      }
      return best && best !== s.dir && !s.queue.length ? [best] : []
    },
  })
})(typeof globalThis !== 'undefined' ? globalThis : this)
