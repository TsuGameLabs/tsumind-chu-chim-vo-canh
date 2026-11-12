export function fitCanvasToScreen (canvas, logicalWidth, logicalHeight) {
  const w = window.innerWidth
  const h = window.innerHeight
  const ratio = Math.min(w / logicalWidth, h / logicalHeight)
  canvas.style.width = Math.round(logicalWidth * ratio) + 'px'
  canvas.style.height = Math.round(logicalHeight * ratio) + 'px'
  // bộ đệm vẽ theo kích thước hiển thị x devicePixelRatio (tối đa 3) để hình sắc nét;
  // game vẽ theo toạ độ logic và tự setTransform mỗi khung.
  const dpr = Math.min(3, window.devicePixelRatio || 1)
  const scale = Math.max(1, ratio * dpr)
  canvas.width = Math.round(logicalWidth * scale)
  canvas.height = Math.round(logicalHeight * scale)
}
