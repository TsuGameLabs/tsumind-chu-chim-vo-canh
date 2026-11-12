export function createBird (ecs, x, y) {
  const id = ecs.createEntity()
  ecs.addComponent(id, 'position', { x, y })
  ecs.addComponent(id, 'velocity', { x: 0, y: 0 })
  ecs.addComponent(id, 'circle', { r: 10 })
  ecs.addComponent(id, 'sprite', { name: 'bird0' })
  ecs.addComponent(id, 'bird', {})
  return id
}
export function createPipePair (ecs) {
  const top = ecs.createEntity()
  ecs.addComponent(top, 'position', { x: -999, y: 0 })
  ecs.addComponent(top, 'rect', { w: 52, h: 120 })
  ecs.addComponent(top, 'sprite', { name: 'pipeTop' })
  ecs.addComponent(top, 'pipe', { pair: true })
  const bottom = ecs.createEntity()
  ecs.addComponent(bottom, 'position', { x: -999, y: 0 })
  ecs.addComponent(bottom, 'rect', { w: 52, h: 120 })
  ecs.addComponent(bottom, 'sprite', { name: 'pipeBottom' })
  ecs.addComponent(bottom, 'pipe', { pair: true })
  return { top, bottom, active: false }
}
