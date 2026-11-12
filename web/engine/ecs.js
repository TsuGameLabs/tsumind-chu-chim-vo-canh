export class ECS {
  constructor () {
    this._nextEntityId = 1
    this.entities = new Set()
    this.components = new Map()
  }

  createEntity () {
    const id = this._nextEntityId++
    this.entities.add(id)
    return id
  }

  removeEntity (id) {
    this.entities.delete(id)
    for (const compMap of this.components.values()) compMap.delete(id)
  }

  addComponent (entity, name, data) {
    if (!this.components.has(name)) this.components.set(name, new Map())
    this.components.get(name).set(entity, data)
    return data
  }

  removeComponent (entity, name) {
    this.components.get(name)?.delete(entity)
  }

  getComponent (entity, name) {
    return this.components.get(name)?.get(entity)
  }

  queryComponents (names) {
    const result = []
    for (const e of this.entities) {
      let ok = true
      for (const n of names) {
        const m = this.components.get(n)
        if (!m || !m.has(e)) {
          ok = false
          break
        }
      }
      if (ok) result.push(e)
    }
    return result
  }
}
