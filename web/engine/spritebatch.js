export class SpriteBatch {
  constructor (image, frames) {
    this.image = image || null
    this.frames = frames || {}
    this.commands = []
  }

  draw (name, x, y, options = {}) {
    this.commands.push({ name, x, y, options })
  }

  flush (ctx) {
    for (const cmd of this.commands) {
      const f = this.frames[cmd.name]
      if (this.image && f) {
        if (cmd.name === 'background') {
          // draw background stretched to full canvas
          ctx.drawImage(this.image, f.x, f.y, f.w, f.h, 0, 0, ctx.canvas.width, ctx.canvas.height)
        } else {
          const ax = (f.ax !== undefined) ? f.ax : f.w / 2
          const ay = (f.ay !== undefined) ? f.ay : f.h / 2
          const dx = Math.round(cmd.x - ax)
          const dy = Math.round(cmd.y - ay)
          const angle = cmd.options && (cmd.options.rotation || cmd.options.angle) || 0
          if (angle) {
            ctx.save()
            // rotate around sprite center
            ctx.translate(dx + ax, dy + ay)
            ctx.rotate(angle)
            ctx.drawImage(this.image, f.x, f.y, f.w, f.h, -ax, -ay, f.w, f.h)
            ctx.restore()
          } else {
            ctx.drawImage(this.image, f.x, f.y, f.w, f.h, dx, dy, f.w, f.h)
          }
        }
      } else {
        if (cmd.name === 'background') {
          ctx.fillStyle = '#87CEEB'
          ctx.fillRect(0, 0, ctx.canvas.width, ctx.canvas.height)
        } else if (cmd.name.indexOf('bird') === 0) {
          ctx.fillStyle = '#FFD54F'
          ctx.beginPath()
          ctx.arc(cmd.x, cmd.y, 12, 0, Math.PI * 2)
          ctx.fill()
        } else if (cmd.name === 'ground') {
          ctx.fillStyle = '#8B5A2B'
          const h = 40
          ctx.fillRect(0, cmd.y, ctx.canvas.width, h)
        } else if (cmd.name.indexOf('pipe') >= 0) {
          ctx.fillStyle = '#2E7D32'
          const r = cmd.options.rect
          if (r) ctx.fillRect(r.x, r.y, r.w, r.h)
        }
      }
    }
    this.commands.length = 0
  }
}
