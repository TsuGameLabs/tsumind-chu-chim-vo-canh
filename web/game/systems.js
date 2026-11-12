export function circleRectCollision (cx, cy, r, rx, ry, rw, rh, margin = 0) {
  // shrink rect by margin to create a forgiving collision area
  const shrx = rx + margin
  const shry = ry + margin
  const shrw = Math.max(0, rw - margin * 2)
  const shrh = Math.max(0, rh - margin * 2)
  const closestX = Math.max(shrx, Math.min(cx, shrx + shrw))
  const closestY = Math.max(shry, Math.min(cy, shry + shrh))
  const dx = cx - closestX
  const dy = cy - closestY
  return (dx * dx + dy * dy) <= r * r
}

export function spawnPipePair (state, ecs, pair, config) {
  const gap = config.gap_size
  const minTop = 20
  const maxTop = Math.max(80, state.canvasHeight - state.groundHeight - gap - 20)
  const topH = Math.floor(Math.random() * (maxTop - minTop + 1)) + minTop
  const bottomY = topH + gap
  const topRect = ecs.getComponent(pair.top, 'rect')
  const botRect = ecs.getComponent(pair.bottom, 'rect')
  topRect.h = topH
  botRect.h = Math.max(40, state.canvasHeight - bottomY - state.groundHeight)
  const sx = state.canvasWidth + 20
  ecs.getComponent(pair.top, 'position').x = sx
  ecs.getComponent(pair.top, 'position').y = 0
  ecs.getComponent(pair.bottom, 'position').x = sx
  ecs.getComponent(pair.bottom, 'position').y = bottomY
  pair.active = true
  pair.scored = false
  // assign an incremental visible number to this pipe pair (1,2,3...)
  if (typeof state.nextPipeNumber === 'undefined') state.nextPipeNumber = 1
  pair.value = state.nextPipeNumber
  state.nextPipeNumber = state.nextPipeNumber + 1
}

export function updatePipesPool (state, ecs, config, dt) {
  const frame = dt * 60
  for (const pair of state.pipesPool) {
    if (!pair.active) continue
    const topPos = ecs.getComponent(pair.top, 'position')
    const botPos = ecs.getComponent(pair.bottom, 'position')
    topPos.x -= config.pipe_speed * frame
    botPos.x = topPos.x
    const topRect = ecs.getComponent(pair.top, 'rect')
    if (topPos.x + topRect.w < -50) {
      pair.active = false
      topPos.x = -999
      botPos.x = -999
    }
  }
}

export function checkCollisions (state, ecs) {
  const birdEntities = ecs.queryComponents(['position', 'circle', 'bird'])
  if (!birdEntities.length) return false
  const b = birdEntities[0]
  const bpos = ecs.getComponent(b, 'position')
  const bc = ecs.getComponent(b, 'circle')
  if (bpos.y + bc.r >= state.canvasHeight - state.groundHeight) return true
  for (const pair of state.pipesPool) {
    if (!pair.active) continue
    const topPos = ecs.getComponent(pair.top, 'position')
    const topRect = ecs.getComponent(pair.top, 'rect')
    const botPos = ecs.getComponent(pair.bottom, 'position')
    const botRect = ecs.getComponent(pair.bottom, 'rect')
    const margin = 4 // forgiving margin
    if (circleRectCollision(bpos.x, bpos.y, bc.r, topPos.x, topPos.y, topRect.w, topRect.h, margin)) return true
    if (circleRectCollision(bpos.x, bpos.y, bc.r, botPos.x, botPos.y, botRect.w, botRect.h, margin)) return true
  }
  return false
}
