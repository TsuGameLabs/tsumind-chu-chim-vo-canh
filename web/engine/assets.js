export async function loadAssets () {
  // Try to load a static PNG atlas first
  const pngUrl = new URL('../assets/spritesheet.png', import.meta.url).href
  const tryLoadImage = (url) => new Promise((resolve) => {
    const img = new Image()
    img.onload = () => resolve({ ok: true, img })
    img.onerror = () => resolve({ ok: false })
    img.src = url
  })

  const staticResult = await tryLoadImage(pngUrl)
  if (staticResult.ok) {
    // static atlas found - define frames that match our expected layout
    const frames = {
      background: { x: 0, y: 0, w: 320, h: 160, ax: 0, ay: 0 },
      bird0: { x: 200, y: 160, w: 24, h: 24, ax: 12, ay: 12 },
      bird1: { x: 224, y: 160, w: 24, h: 24, ax: 12, ay: 12 },
      bird2: { x: 248, y: 160, w: 24, h: 24, ax: 12, ay: 12 },
      pipeTop: { x: 0, y: 184, w: 52, h: 120, ax: 0, ay: 0 },
      pipeBottom: { x: 64, y: 184, w: 52, h: 120, ax: 0, ay: 0 },
      ground: { x: 0, y: 304, w: 320, h: 40, ax: 0, ay: 0 }
    }
    return { image: staticResult.img, frames }
  }

  // No static atlas - generate one at runtime (fallback)
  const canvas = document.createElement('canvas')
  canvas.width = 320
  canvas.height = 344
  const ctx = canvas.getContext('2d')

  // background sky
  ctx.fillStyle = '#87CEEB'
  ctx.fillRect(0, 0, 320, 160)

  // pipes (two styles)
  ctx.fillStyle = '#2E7D32'
  ctx.fillRect(0, 0 + 184, 52, 120) // pipeTop at x=0,y=184
  ctx.fillStyle = '#1B5E20'
  ctx.fillRect(64, 0 + 184, 52, 120) // pipeBottom at x=64,y=184

  // draw a simple bird in three frames at x=200,224,248 y=160
  for (let i = 0; i < 3; i++) {
    const bx = 200 + i * 24
    const by = 160
    // body
    ctx.fillStyle = '#FFD54F'
    ctx.beginPath()
    ctx.arc(bx + 12, by + 12, 12, 0, Math.PI * 2)
    ctx.fill()
    // beak
    ctx.fillStyle = '#FF8A65'
    ctx.beginPath()
    ctx.moveTo(bx + 20, by + 12)
    ctx.lineTo(bx + 26, by + 10 + i - 1)
    ctx.lineTo(bx + 26, by + 14 + i - 1)
    ctx.closePath()
    ctx.fill()
    // wing (varying position)
    ctx.fillStyle = '#FFB74D'
    ctx.beginPath()
    if (i === 0) {
      ctx.ellipse(bx + 8, by + 16, 6, 3, -0.3, 0, Math.PI * 2)
    } else if (i === 1) {
      ctx.ellipse(bx + 10, by + 10, 6, 3, 0.1, 0, Math.PI * 2)
    } else {
      ctx.ellipse(bx + 6, by + 12, 6, 3, -0.8, 0, Math.PI * 2)
    }
    ctx.fill()
  }

  // ground
  ctx.fillStyle = '#8B5A2B'
  ctx.fillRect(0, 304, 320, 40)

  const png = new Image()
  const frames = {
    background: { x: 0, y: 0, w: 320, h: 160, ax: 0, ay: 0 },
    bird0: { x: 200, y: 160, w: 24, h: 24, ax: 12, ay: 12 },
    bird1: { x: 224, y: 160, w: 24, h: 24, ax: 12, ay: 12 },
    bird2: { x: 248, y: 160, w: 24, h: 24, ax: 12, ay: 12 },
    pipeTop: { x: 0, y: 184, w: 52, h: 120, ax: 0, ay: 0 },
    pipeBottom: { x: 64, y: 184, w: 52, h: 120, ax: 0, ay: 0 },
    ground: { x: 0, y: 304, w: 320, h: 40, ax: 0, ay: 0 }
  }

  return new Promise((resolve) => {
    png.onload = () => resolve({ image: png, frames })
    png.onerror = () => resolve({ image: null, frames })
    png.src = canvas.toDataURL('image/png')
  })
}
