import { ECS } from '../engine/ecs.js'
import { Input } from '../engine/input.js'
import { fitCanvasToScreen } from '../engine/resolution.js'
import { loadAssets } from '../engine/assets.js'
import { SpriteBatch } from '../engine/spritebatch.js'
import { AudioManager } from '../engine/audio.js'
import { physicsSystem } from '../engine/physics.js'
import { createBird, createPipePair } from './entities.js'
import { spawnPipePair, updatePipesPool, checkCollisions } from './systems.js'
import Leaderboard from './leaderboard.js'

const defaultConfig = {
  gravity: 0.25,
  jump_force: -5,
  pipe_speed: 2,
  pipe_spawn_rate: 1500,
  gap_size: 120
}

const LEVEL_FLOW = [
  { name: 'Khởi động', minScore: 0, nextScore: 4, gravity: 0.22, jump_force: -5.1, pipe_speed: 1.25, pipe_spawn_rate: 1850, gap_size: 156 },
  { name: 'Lướt gió', minScore: 4, nextScore: 9, gravity: 0.23, jump_force: -5.15, pipe_speed: 1.55, pipe_spawn_rate: 1720, gap_size: 146 },
  { name: 'Tăng tốc', minScore: 9, nextScore: 15, gravity: 0.24, jump_force: -5.2, pipe_speed: 1.9, pipe_spawn_rate: 1580, gap_size: 132 },
  { name: 'Gió mạnh', minScore: 15, nextScore: 22, gravity: 0.25, jump_force: -5.25, pipe_speed: 2.25, pipe_spawn_rate: 1450, gap_size: 118 },
  { name: 'Đường hẹp', minScore: 22, nextScore: 31, gravity: 0.26, jump_force: -5.35, pipe_speed: 2.55, pipe_spawn_rate: 1320, gap_size: 106 },
  { name: 'Cao thủ', minScore: 31, nextScore: null, gravity: 0.27, jump_force: -5.45, pipe_speed: 2.85, pipe_spawn_rate: 1200, gap_size: 96 }
]

const VISUAL_THEMES = {
  day: { skyTop: '#7dd3f7', skyBottom: '#b7ecff', pipe: '#20945a', pipeDark: '#176b42', ground: '#9a642e' },
  sunset: { skyTop: '#f5a15d', skyBottom: '#ffd186', pipe: '#2f9b70', pipeDark: '#207052', ground: '#8c4f2d' },
  night: { skyTop: '#111c35', skyBottom: '#243d66', pipe: '#34b27a', pipeDark: '#1f7b55', ground: '#5f4630' }
}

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
const assets = await loadAssets()
const batch = new SpriteBatch(assets.image, assets.frames)

const state = {
  canvasWidth: logicalWidth,
  canvasHeight: logicalHeight,
  groundHeight: 40,
  pipesPool: [],
  nextPipeIndex: 0,
  spawnTimer: 0,
  running: false,
  gameOver: false,
  score: 0,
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
  const nextIndex = levelForScore(state.score)
  if (nextIndex !== state.levelIndex) applyLevelConfig(nextIndex)
  else updateLevelPanel()
}

function updateLevelPanel () {
  const level = LEVEL_FLOW[state.levelIndex] || LEVEL_FLOW[0]
  const current = Math.max(0, state.score - level.minScore)
  const target = level.nextScore == null ? Math.max(1, current) : Math.max(1, level.nextScore - level.minScore)
  const shown = level.nextScore == null ? `${current}+` : `${current}/${target}`
  if (levelValueEl) levelValueEl.textContent = String(state.levelIndex + 1)
  if (levelNameEl) levelNameEl.textContent = level.name
  if (levelHudValEl) levelHudValEl.textContent = String(state.levelIndex + 1)
  if (levelProgressTextEl) levelProgressTextEl.textContent = shown
  if (levelProgressBarEl) levelProgressBarEl.style.width = `${Math.min(100, Math.round((current / target) * 100))}%`
}

function updateGameStatusScore () {
  const currentColumn = state.score + 1
  const suffix = state.score === 0 ? '0' : String(state.score)
  if (columnValEl) columnValEl.textContent = String(currentColumn)
  if (scoreValEl) scoreValEl.textContent = suffix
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
  }
  state.spawnTimer = 0
  state.running = false
  state.gameOver = false
  state.score = 0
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
        state.score += 1
        audio.playScore()
        updateProgressiveLevel()
        updateGameStatusScore()
        // scoreDisplay intentionally left absent (numbers are shown on pipes)
      }
    }
    if (checkCollisions(state, ecs)) {
      state.gameOver = true
      audio.playHit()
      // show DOM game-over overlay
      if (gameOverEl) {
        gameOverText.textContent = 'Thua - Nhấn để chơi lại'
        if (gameOverScoreEl) {
          gameOverScoreEl.textContent = `Bạn đã đạt Level ${state.levelIndex + 1}, đến cột thứ ${state.score + 1} và có ${state.score} điểm.`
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
  ctx.clearRect(0, 0, canvas.width, canvas.height)
  const sky = ctx.createLinearGradient(0, 0, 0, logicalHeight)
  sky.addColorStop(0, theme.skyTop)
  sky.addColorStop(1, theme.skyBottom)
  ctx.fillStyle = sky
  ctx.fillRect(0, 0, logicalWidth, logicalHeight)
  if (state.visualTheme === 'day') {
    batch.draw('background', 0, 0)
    batch.flush(ctx)
  }
  for (const pair of state.pipesPool) {
    if (!pair.active) continue
    const topPos = ecs.getComponent(pair.top, 'position')
    const topRect = ecs.getComponent(pair.top, 'rect')
    const botPos = ecs.getComponent(pair.bottom, 'position')
    const botRect = ecs.getComponent(pair.bottom, 'rect')
    ctx.fillStyle = theme.pipe
    ctx.fillRect(topPos.x, topPos.y, topRect.w, topRect.h)
    ctx.fillRect(botPos.x, botPos.y, botRect.w, botRect.h)
    ctx.fillStyle = theme.pipeDark
    ctx.fillRect(topPos.x + topRect.w - 7, topPos.y, 7, topRect.h)
    ctx.fillRect(botPos.x + botRect.w - 7, botPos.y, 7, botRect.h)
    if (state.debug) {
      ctx.strokeStyle = 'yellow'; ctx.strokeRect(topPos.x, topPos.y, topRect.w, topRect.h)
      ctx.strokeRect(botPos.x, botPos.y, botRect.w, botRect.h)
    }
    // draw column number in the center of the gap
    if (pair.value !== undefined) {
      try {
        ctx.fillStyle = '#FFFFFF'
        ctx.font = '16px Arial'
        ctx.textAlign = 'center'
        ctx.textBaseline = 'middle'
        const columnCenterX = topPos.x + (topRect.w / 2)
        const offsetFromMouth = Math.min(24, config.gap_size * 0.2)
        const columnCenterY = topPos.y + topRect.h + offsetFromMouth
        ctx.fillText(String(pair.value), columnCenterX, columnCenterY)
      } catch (e) {}
    }
  }
  const birdPos = ecs.getComponent(birdEntity, 'position')
  // compute draw Y with idle bob when not running
  let drawY = birdPos.y
  if (!state.running && !state.gameOver) drawY += Math.sin(performance.now() * 0.004) * 6
  const birdFrame = 'bird' + (state.birdAnim.index || 0)
  // compute tilt/rotation from velocity
  const vel = ecs.getComponent(birdEntity, 'velocity')
  const targetAngle = Math.max(-0.9, Math.min(1.2, (vel.y || 0) * 0.06))
  const dtForSmooth = (state._lastDt !== undefined) ? state._lastDt : 0.016
  state.birdAngle = (state.birdAngle === undefined) ? targetAngle : state.birdAngle + (targetAngle - state.birdAngle) * Math.min(1, dtForSmooth * 12)
  batch.draw(birdFrame, birdPos.x, drawY, { rotation: state.birdAngle })
  batch.flush(ctx)
  if (state.visualTheme === 'day') {
    batch.draw('ground', 0, logicalHeight - state.groundHeight, { rect: null })
    batch.flush(ctx)
  } else {
    ctx.fillStyle = theme.ground
    ctx.fillRect(0, logicalHeight - state.groundHeight, logicalWidth, state.groundHeight)
  }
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

