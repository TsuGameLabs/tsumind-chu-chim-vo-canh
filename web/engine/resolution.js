export function fitCanvasToScreen (canvas, logicalWidth, logicalHeight) {
  const w = window.innerWidth
  const h = window.innerHeight
  const ratio = Math.min(w / logicalWidth, h / logicalHeight)
  canvas.style.width = Math.round(logicalWidth * ratio) + 'px'
  canvas.style.height = Math.round(logicalHeight * ratio) + 'px'
  canvas.width = logicalWidth
  canvas.height = logicalHeight
}
