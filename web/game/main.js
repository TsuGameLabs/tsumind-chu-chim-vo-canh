import { ECS } from '../engine/ecs.js'
import { Input } from '../engine/input.js'
import { fitCanvasToScreen } from '../engine/resolution.js'
import { AudioManager } from '../engine/audio.js'
import { physicsSystem } from '../engine/physics.js'
import { createBird, createPipePair } from './entities.js'
import { spawnPipePair, updatePipesPool, checkCollisions } from './systems.js'
import Leaderboard from './leaderboard.js'
import { BANG_MAU, veNen, veVachDa, veTraiThotNot, veChimSao, veMatDat } from './canh-nui-cam.js'

const defaultConfig = {
  gravity: 0.25,
  jump_force: -5,
  pipe_speed: 2,
  pipe_spawn_rate: 1500,
  gap_size: 120
}

const LEVEL_FLOW = [
  { name: 'Chân núi', minScore: 0, nextScore: 4, gravity: 0.22, jump_force: -5.1, pipe_speed: 1.25, pipe_spawn_rate: 1850, gap_size: 156 },
  { name: 'Hồ Thủy Liêm', minScore: 4, nextScore: 9, gravity: 0.23, jump_force: -5.15, pipe_speed: 1.55, pipe_spawn_rate: 1720, gap_size: 146 },
  { name: 'Rừng thốt nốt', minScore: 9, nextScore: 15, gravity: 0.24, jump_force: -5.2, pipe_speed: 1.9, pipe_spawn_rate: 1580, gap_size: 132 },
  { name: 'Vách đá', minScore: 15, nextScore: 22, gravity: 0.25, jump_force: -5.25, pipe_speed: 2.25, pipe_spawn_rate: 1450, gap_size: 118 },
  { name: 'Mây mù', minScore: 22, nextScore: 31, gravity: 0.26, jump_force: -5.35, pipe_speed: 2.55, pipe_spawn_rate: 1320, gap_size: 106 },
  { name: 'Vồ Bồ Hong', minScore: 31, nextScore: null, gravity: 0.27, jump_force: -5.45, pipe_speed: 2.85, pipe_spawn_rate: 1200, gap_size: 96 }
]

const VISUAL_THEMES = BANG_MAU

let config = { ...defaultConfig }
function applyDefaultSettings () {
  config.gravity = defaultConfig.gravity
  config.jump_force = defaultConfig.jump_force
  if (cfgGravityEl) cfgGravityEl.value = String(defaultConfig.gravity)
  if (cfgJumpEl) cfgJumpEl.value = String(defaultConfig.jump_force)
  applyLevelConfig(0)
}
try {
  const cfgUrl = new URL('../config.json', import.meta.url).href
  const res = await fetch(cfgUrl)
  if (res.ok) {
    config = await res.json()
  } else {
    console.warn('Config not found, using default config')
  }
} catch (e) {
  console.warn('Failed to load config, using default', e)
}
const canvas = document.getElementById('game-canvas')
const ctx = canvas.getContext('2d')
const logicalWidth = 320
const logicalHeight = 480
fitCanvasToScreen(canvas, logicalWidth, logicalHeight)
window.addEventListener('resize', () => fitCanvasToScreen(canvas, logicalWidth, logicalHeight))

const ecs = new ECS()
const input = new Input(window)
const audio = new AudioManager()
await audio.loadFromAssets()

const state = {
  canvasWidth: logicalWidth,
  canvasHeight: logicalHeight,
  groundHeight: 40,
  pipesPool: [],
  nextPipeIndex: 0,
  spawnTimer: 0,
  running: false,
  gameOver: false,
  score: 0, // = cot + 2 x trai
  cot: 0, // số vách đá đã vượt - quyết định Level
  trai: 0, // số trái thốt nốt đã nhặt
  cuon: 0, // quãng đường đã bay (px) - cuộn các lớp nền
  levelIndex: 0,
  visualTheme: 'day',
  nextPipeNumber: 1,
  debug: false
}

// bird animation state
state.birdAnim = { time: 0, index: 0 }

const scoreDisplay = document.getElementById('score-display')
const gameOverEl = document.getElementById('game-over')
const gameOverText = document.getElementById('game-over-text')
const gameOverScoreEl = document.getElementById('game-over-score')
const gameStatusScoreEl = document.getElementById('game-status-score')
const leaderboardNameEl = document.getElementById('leaderboard-name')
const saveScoreBtn = document.getElementById('save-score')
const playAgainBtn = document.getElementById('play-again')
const viewLeaderboardBtn = document.getElementById('view-leaderboard')
const leaderboardBtn = document.getElementById('leaderboard-btn')
const leaderboardModal = document.getElementById('leaderboard-modal')
const leaderboardList = document.getElementById('leaderboard-list')
const lbClose = document.getElementById('lb-close')
const lbClear = document.getElementById('lb-clear')
const levelValueEl = document.getElementById('level-value')
const levelNameEl = document.getElementById('level-name')
const levelProgressTextEl = document.getElementById('level-progress-text')
const levelProgressBarEl = document.getElementById('level-progress-bar')
const columnValEl = document.getElementById('columnVal')
const scoreValEl = document.getElementById('scoreVal')
const levelHudValEl = document.getElementById('levelHudVal')
const themeSelectEl = document.getElementById('bird-theme-select')
const fruitValEl = document.getElementById('fruitVal')

const leaderboard = new Leaderboard()

const readyIndicator = document.getElementById('ready-indicator')

function updateReadyIndicator () {
  if (!readyIndicator) return
  // hide when running or game over
  if (state.running || state.gameOver) {
    readyIndicator.classList.add('hidden')
    return
  }
  // hide when any modal is visible
  const modalIds = ['settings-modal', 'leaderboard-modal', 'game-over']
  for (const id of modalIds) {
    const el = document.getElementById(id)
    if (el && !el.classList.contains('hidden')) {
      readyIndicator.classList.add('hidden')
      return
    }
  }
  // otherwise show ready indicator
  readyIndicator.classList.remove('hidden')
}

const birdEntity = createBird(ecs, logicalWidth * 0.3, logicalHeight / 2)

for (let i = 0; i < 4; i++) {
  const pair = createPipePair(ecs)
  state.pipesPool.push(pair)
}

function levelForScore (score) {
  let index = 0
  for (let i = 0; i < LEVEL_FLOW.length; i++) {
    if (score >= LEVEL_FLOW[i].minScore) index = i
  }
  return index
}

function applyLevelConfig (index) {
  const nextIndex = Math.max(0, Math.min(index, LEVEL_FLOW.length - 1))
  const level = LEVEL_FLOW[nextIndex]
  Object.assign(config, {
    gravity: level.gravity,
    jump_force: level.jump_force,
    pipe_speed: level.pipe_speed,
    pipe_spawn_rate: level.pipe_spawn_rate,
    gap_size: level.gap_size
  })
  state.levelIndex = nextIndex
  if (cfgGravityEl) cfgGravityEl.value = String(config.gravity)
  if (cfgJumpEl) cfgJumpEl.value = String(config.jump_force)
  updateLevelPanel()
}

function updateProgressiveLevel () {
  const nextIndex = levelForScore(state.cot)
  if (nextIndex !== state.levelIndex) applyLevelConfig(nextIndex)
  else updateLevelPanel()
}

function updateLevelPanel () {
  const level = LEVEL_FLOW[state.levelIndex] || LEVEL_FLOW[0]
  const current = Math.max(0, state.cot - level.minScore)
  const target = level.nextScore == null ? Math.max(1, current) : Math.max(1, level.nextScore - level.minScore)
  const shown = level.nextScore == null ? `${current}+` : `${current}/${target}`
  if (levelValueEl) levelValueEl.textContent = String(state.levelIndex + 1)
  if (levelNameEl) levelNameEl.textContent = level.name
  if (levelHudValEl) levelHudValEl.textContent = String(state.levelIndex + 1)
  if (levelProgressTextEl) levelProgressTextEl.textContent = shown
  if (levelProgressBarEl) levelProgressBarEl.style.width = `${Math.min(100, Math.round((current / target) * 100))}%`
}

function updateGameStatusScore () {
  const currentColumn = state.cot + 1
  const suffix = String(state.score)
  if (columnValEl) columnValEl.textContent = String(currentColumn)
  if (scoreValEl) scoreValEl.textContent = suffix
  if (fruitValEl) fruitValEl.textContent = String(state.trai)
  if (levelHudValEl) levelHudValEl.textContent = String(state.levelIndex + 1)
  if (gameStatusScoreEl) {
    gameStatusScoreEl.textContent = `Level ${state.levelIndex + 1} · Cột: ${currentColumn} · Điểm: ${suffix}`
    gameStatusScoreEl.classList.add('hidden')
  }
}

function resetGame () {
  const pos = ecs.getComponent(birdEntity, 'position')
  ecs.getComponent(birdEntity, 'velocity').x = 0
  ecs.getComponent(birdEntity, 'velocity').y = 0
  pos.x = logicalWidth * 0.3
  pos.y = logicalHeight / 2
  for (const p of state.pipesPool) {
    ecs.getComponent(p.top, 'position').x = -999
    ecs.getComponent(p.bottom, 'position').x = -999
    p.active = false
    p.trai = null
  }
  state.spawnTimer = 0
  state.running = false
  state.gameOver = false
  state.score = 0
  state.cot = 0
  state.trai = 0
  state.levelIndex = 0
  state.nextPipeNumber = 1
  applyLevelConfig(0)
  if (scoreDisplay) scoreDisplay.textContent = 'Điểm: 0'
  if (gameStatusScoreEl) {
    gameStatusScoreEl.textContent = 'Điểm: 0'
    gameStatusScoreEl.classList.add('hidden')
  }
  updateGameStatusScore()
  if (gameOverEl) gameOverEl.classList.add('hidden')
  updateReadyIndicator()
}

// position controls to the left of the canvas so they don't overlap the game
const controlsEl = document.getElementById('controls')
function positionControlsOutsideCanvas () {
  try {
    if (!controlsEl) return
    controlsEl.style.position = ''
    controlsEl.style.left = ''
    controlsEl.style.right = ''
    controlsEl.style.top = ''
    controlsEl.style.width = ''
  } catch (e) {}
}
window.addEventListener('resize', () => { positionControlsOutsideCanvas(); updateReadyIndicator() })

// UI state
state.paused = false
state.soundEnabled = true
function setPaused (v) { state.paused = v }
function setSoundEnabled (v) { state.soundEnabled = v; audio.setMuted(!v) }

function flap () {
  if (state.gameOver) return
  const vel = ecs.getComponent(birdEntity, 'velocity')
  const pos = ecs.getComponent(birdEntity, 'position')
  const circle = ecs.getComponent(birdEntity, 'circle')
  const minY = (circle && circle.r) ? (circle.r + 4) : 14
  // prevent flapping above the ceiling when repeatedly tapping
  if (pos && pos.y <= minY) return
  vel.y = config.jump_force
  audio.playFlap()
}

input.onPointerDown((e) => {
  // ignore clicks that happen inside modals / controls so they don't trigger game input
  try {
    const t = e && e.target
    if (t && (t.closest('#settings-modal') || t.closest('#leaderboard-modal') || t.closest('#controls'))) return
    // if the game-over overlay is visible, ignore all pointer input until it's closed
    if (gameOverEl && !gameOverEl.classList.contains('hidden')) { e.stopPropagation(); return }
  } catch (err) {}
  if (state.gameOver) {
    resetGame()
  } else if (!state.running) {
    state.running = true
    updateReadyIndicator()
  }
  flap()
})

document.getElementById('restart-btn').addEventListener('click', () => resetGame())
document.getElementById('debug-toggle').addEventListener('change', (e) => { state.debug = e.target.checked })
document.getElementById('sound-toggle').addEventListener('change', (e) => { setSoundEnabled(e.target.checked) })
document.getElementById('pause-btn').addEventListener('click', () => { setPaused(!state.paused); document.getElementById('pause-btn').textContent = state.paused ? 'Tiếp tục' : 'Tạm dừng' })
document.getElementById('settings-btn').addEventListener('click', () => { document.getElementById('settings-modal').classList.remove('hidden'); updateReadyIndicator() })
document.getElementById('settings-close').addEventListener('click', () => { document.getElementById('settings-modal').classList.add('hidden'); updateReadyIndicator() })
const cfgGravityEl = document.getElementById('cfg-gravity')
const cfgJumpEl = document.getElementById('cfg-jump')
if (cfgGravityEl) {
  cfgGravityEl.value = String(config.gravity ?? 0.25)
  cfgGravityEl.addEventListener('input', (e) => { config.gravity = parseFloat(e.target.value) })
}
if (cfgJumpEl) {
  cfgJumpEl.value = String(config.jump_force ?? -5)
  cfgJumpEl.addEventListener('input', (e) => { config.jump_force = parseFloat(e.target.value) })
}
// default checkbox binding
const cfgDefaultEl = document.getElementById('cfg-default')
if (cfgDefaultEl) {
  cfgDefaultEl.addEventListener('change', (e) => {
    try {
      if (e.target.checked) {
        localStorage.setItem('chu-chim-default', '1')
        applyDefaultSettings()
      } else {
        localStorage.removeItem('chu-chim-default')
      }
    } catch (err) {}
  })
}
const soundToggleEl = document.getElementById('sound-toggle')
if (soundToggleEl) { soundToggleEl.checked = state.soundEnabled }
if (themeSelectEl) {
  try {
    state.visualTheme = localStorage.getItem('chu-chim-theme') || 'day'
    themeSelectEl.value = state.visualTheme
  } catch (e) {}
  themeSelectEl.addEventListener('change', (e) => {
    state.visualTheme = VISUAL_THEMES[e.target.value] ? e.target.value : 'day'
    try { localStorage.setItem('chu-chim-theme', state.visualTheme) } catch (err) {}
  })
}
// load default progressive level
try {
  const isDefault = localStorage.getItem('chu-chim-default') === '1'
  const defaultCb = document.getElementById('cfg-default')
  if (defaultCb) defaultCb.checked = !!isDefault
  if (isDefault) {
    applyDefaultSettings()
  } else {
    applyLevelConfig(0)
  }
} catch (e) { applyLevelConfig(0) }

// Prevent global keyboard actions when focus is inside editable fields
window.addEventListener('keydown', (e) => {
  try {
    const t = e && e.target
    const tag = (t && t.tagName) ? t.tagName.toUpperCase() : ''
    const isEditable = tag === 'INPUT' || tag === 'TEXTAREA' || tag === 'SELECT' || (t && t.isContentEditable)
    if (isEditable) return // ignore global keys while typing
  } catch (err) {}
  if (e.key === 'd' || e.key === 'D') state.debug = !state.debug
  if (e.code === 'Space' || e.key === ' ') {
    e.preventDefault()
    if (state.gameOver) {
      resetGame()
    } else {
      if (!state.running) {
        state.running = true
        updateReadyIndicator()
      }
      flap()
    }
  }
})

let lastTime = performance.now()
function loop (now) {
  const dt = Math.min(0.05, (now - lastTime) / 1000)
  lastTime = now
  update(dt)
  // expose last dt for render smoothing
  state._lastDt = dt
  render()
  requestAnimationFrame(loop)
}

function update (dt) {
  // advance bird animation regardless of running
  state.birdAnim.time += dt
  if (state.birdAnim.time > 0.12) {
    state.birdAnim.time = 0
    state.birdAnim.index = (state.birdAnim.index + 1) % 3
  }
  if (state.paused) return
  // nền vẫn trôi chậm khi chờ bắt đầu; dừng khi thua
  if (!state.gameOver) state.cuon += (state.running ? config.pipe_speed : 0.4) * dt * 60
  updateGameStatusScore()
  if (state.running && !state.gameOver) {
    state.spawnTimer += dt * 1000
    if (state.spawnTimer >= config.pipe_spawn_rate) {
      state.spawnTimer = 0
      const pair = state.pipesPool[state.nextPipeIndex]
      spawnPipePair(state, ecs, pair, config)
      state.nextPipeIndex = (state.nextPipeIndex + 1) % state.pipesPool.length
    }
    updatePipesPool(state, ecs, config, dt)
    physicsSystem(ecs, dt, config)
    // scoring: when a pipe pair passes the bird's x position
    const birdPos = ecs.getComponent(birdEntity, 'position')
    for (const pair of state.pipesPool) {
      if (!pair.active || pair.scored) continue
      const topPos = ecs.getComponent(pair.top, 'position')
      const topRect = ecs.getComponent(pair.top, 'rect')
      if (topPos.x + topRect.w < birdPos.x) {
        pair.scored = true
        state.cot += 1
        state.score += 1
        audio.playScore()
        updateProgressiveLevel()
        updateGameStatusScore()
        // scoreDisplay intentionally left absent (numbers are shown on pipes)
      }
    }
    // trái thốt nốt: +2 điểm (không tính vào tiến độ Level)
    const birdCircle = ecs.getComponent(birdEntity, 'circle')
    for (const pair of state.pipesPool) {
      const tr = pair.trai
      if (!pair.active || !tr || tr.nhat) continue
      const tx = ecs.getComponent(pair.top, 'position').x + tr.dx
      const dx = birdPos.x - tx; const dy = birdPos.y - tr.y
      if (dx * dx + dy * dy <= (birdCircle.r + tr.r) * (birdCircle.r + tr.r)) {
        tr.nhat = true
        state.trai += 1
        state.score += 2
        audio.playCollect()
        updateGameStatusScore()
      }
    }
    if (checkCollisions(state, ecs)) {
      state.gameOver = true
      audio.playHit()
      // show DOM game-over overlay
      if (gameOverEl) {
        gameOverText.textContent = 'Chim sáo đã va vách đá!'
        if (gameOverScoreEl) {
          gameOverScoreEl.textContent = `Level ${state.levelIndex + 1} (${LEVEL_FLOW[state.levelIndex].name}): vượt ${state.cot} vách đá, nhặt ${state.trai} trái thốt nốt - ${state.score} điểm.`
        }
        if (gameStatusScoreEl) gameStatusScoreEl.classList.add('hidden')
        gameOverEl.classList.remove('hidden')
        if (leaderboardNameEl) leaderboardNameEl.value = localStorage.getItem('chu-chim-lastname') || 'Người chơi'
        // ensure ready indicator and input handling reflect overlay
        updateReadyIndicator()
      }
    }
    // clamp to top
    // birdPos already fetched above
    if (birdPos.y < -50) { birdPos.y = -50; ecs.getComponent(birdEntity, 'velocity').y = 0 }
  }
}

function render () {
  const theme = VISUAL_THEMES[state.visualTheme] || VISUAL_THEMES.day
  // canvas có độ phân giải thật theo màn hình (engine/resolution.js); vẽ theo toạ độ logic 320x480
  ctx.setTransform(canvas.width / logicalWidth, 0, 0, canvas.height / logicalHeight, 0, 0)
  veNen(ctx, theme, state.cuon, logicalWidth, logicalHeight, state.groundHeight)
  const t = performance.now() / 1000
  for (const pair of state.pipesPool) {
    if (!pair.active) continue
    const topPos = ecs.getComponent(pair.top, 'position')
    const topRect = ecs.getComponent(pair.top, 'rect')
    const botPos = ecs.getComponent(pair.bottom, 'position')
    const botRect = ecs.getComponent(pair.bottom, 'rect')
    veVachDa(ctx, theme, topPos.x, topPos.y, topRect.w, topRect.h, true, pair.hat || 1)
    veVachDa(ctx, theme, botPos.x, botPos.y, botRect.w, botRect.h, false, (pair.hat || 1) + 7)
    if (state.debug) {
      ctx.strokeStyle = 'yellow'; ctx.lineWidth = 1; ctx.strokeRect(topPos.x, topPos.y, topRect.w, topRect.h)
      ctx.strokeRect(botPos.x, botPos.y, botRect.w, botRect.h)
    }
    if (pair.trai && !pair.trai.nhat) veTraiThotNot(ctx, topPos.x + pair.trai.dx, pair.trai.y, pair.trai.r, t)
    // số thứ tự vách đá ở giữa khe
    if (pair.value !== undefined) {
      ctx.fillStyle = theme.so
      ctx.font = 'bold 15px system-ui, sans-serif'
      ctx.textAlign = 'center'
      ctx.textBaseline = 'middle'
      ctx.shadowColor = 'rgba(0, 0, 0, 0.55)'; ctx.shadowBlur = 3
      const offsetFromMouth = Math.min(24, config.gap_size * 0.2)
      ctx.fillText(String(pair.value), topPos.x + (topRect.w / 2), topPos.y + topRect.h + offsetFromMouth)
      ctx.shadowBlur = 0
    }
  }
  const birdPos = ecs.getComponent(birdEntity, 'position')
  let drawY = birdPos.y
  if (!state.running && !state.gameOver) drawY += Math.sin(performance.now() * 0.004) * 6
  const vel = ecs.getComponent(birdEntity, 'velocity')
  const targetAngle = Math.max(-0.9, Math.min(1.2, (vel.y || 0) * 0.06))
  const dtForSmooth = (state._lastDt !== undefined) ? state._lastDt : 0.016
  state.birdAngle = (state.birdAngle === undefined) ? targetAngle : state.birdAngle + (targetAngle - state.birdAngle) * Math.min(1, dtForSmooth * 12)
  veMatDat(ctx, theme, state.cuon, logicalWidth, logicalHeight, state.groundHeight)
  veChimSao(ctx, birdPos.x, drawY, state.birdAngle, state.gameOver ? 1 : (state.birdAnim.index || 0), theme.vienChim)
  if (state.debug) {
    const bc = ecs.getComponent(birdEntity, 'circle')
    ctx.strokeStyle = 'red'; ctx.beginPath(); ctx.arc(birdPos.x, birdPos.y, bc.r, 0, Math.PI * 2); ctx.stroke()
  }
  // Score is rendered via DOM for crisp text
  // scoreDisplay intentionally not updated (removed): pipe numbers show targets

  // position ready indicator near bird when shown
  try {
    if (readyIndicator && !readyIndicator.classList.contains('hidden')) {
      const rect = canvas.getBoundingClientRect()
      const screenX = rect.left + (birdPos.x / logicalWidth) * rect.width
      const screenY = rect.top + (birdPos.y / logicalHeight) * rect.height
      readyIndicator.style.left = screenX + 'px'
      readyIndicator.style.top = (screenY - 44) + 'px'
      readyIndicator.style.transform = 'translateX(-50%)'
    }
  } catch (e) {}
}

resetGame()
requestAnimationFrame(loop)

// Leaderboard and overlay interactions
if (saveScoreBtn) {
  saveScoreBtn.addEventListener('click', () => {
    const name = (leaderboardNameEl && leaderboardNameEl.value.trim()) || 'Người chơi'
    localStorage.setItem('chu-chim-lastname', name)
    leaderboard.add({ name: name.slice(0, 12), score: state.score || 0, difficulty: `level-${state.levelIndex + 1}` });
    (async () => { await leaderboard.renderTo(leaderboardList); if (leaderboardModal) leaderboardModal.classList.remove('hidden'); if (gameOverEl) gameOverEl.classList.add('hidden'); updateReadyIndicator() })()
  })
}
// prevent global key handling while typing name (space/enter should not start game)
if (leaderboardNameEl) {
  leaderboardNameEl.addEventListener('keydown', (ev) => {
    // prevent global handlers from triggering while typing
    ev.stopPropagation()
    if (ev.key === 'Enter') {
      ev.preventDefault()
      if (saveScoreBtn) saveScoreBtn.click()
    }
  })
}
if (playAgainBtn) playAgainBtn.addEventListener('click', () => { resetGame(); updateReadyIndicator() })
if (viewLeaderboardBtn) viewLeaderboardBtn.addEventListener('click', () => { leaderboard.renderTo(leaderboardList); if (leaderboardModal) leaderboardModal.classList.remove('hidden'); updateReadyIndicator() })
if (leaderboardBtn) leaderboardBtn.addEventListener('click', () => { leaderboard.renderTo(leaderboardList); if (leaderboardModal) leaderboardModal.classList.remove('hidden'); updateReadyIndicator() })
if (lbClose) lbClose.addEventListener('click', () => { if (leaderboardModal) leaderboardModal.classList.add('hidden'); updateReadyIndicator() })
if (lbClear) lbClear.addEventListener('click', () => { leaderboard.clear(); leaderboard.renderTo(leaderboardList); updateReadyIndicator() })

// close settings modal with Escape
window.addEventListener('keydown', (e) => {
  if (e.key === 'Escape' || e.key === 'Esc') {
    try {
      const s = document.getElementById('settings-modal')
      if (s && !s.classList.contains('hidden')) s.classList.add('hidden')
    } catch (e) {}
  }
})

// ensure ready indicator and controls positioned on startup
try {
  updateReadyIndicator()
  positionControlsOutsideCanvas()
} catch (e) {}

// click on overlay background (not buttons) should reset game and not fall through to window input
if (gameOverEl) {
  gameOverEl.addEventListener('pointerdown', (e) => {
    // if clicked on action buttons or inputs, ignore here
    // if clicked on action buttons or inputs, ignore and don't start game
    if (e.target.closest('.over-actions')) { e.stopPropagation(); return }
    // always stop propagation so clicks on the overlay do not fall through to the canvas
    e.stopPropagation()
    // do NOT reset game here; user must press explicit action buttons to restart
  })
}

