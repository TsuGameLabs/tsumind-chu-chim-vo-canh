export function physicsSystem (ecs, dt, config) {
  const frame = dt * 60
  const birds = ecs.queryComponents(['position', 'velocity', 'circle', 'bird'])
  for (const e of birds) {
    const pos = ecs.getComponent(e, 'position')
    const vel = ecs.getComponent(e, 'velocity')
    vel.y += config.gravity * frame
    pos.y += vel.y * frame
  }
  const pipes = ecs.queryComponents(['position', 'rect', 'pipe'])
  for (const p of pipes) {
    const pos = ecs.getComponent(p, 'position')
    pos.x -= config.pipe_speed * frame
  }
}
