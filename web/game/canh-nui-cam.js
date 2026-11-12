// Bối cảnh Núi Cấm (Thất Sơn, An Giang) vẽ thủ tục trên canvas - không ảnh ngoài, không phụ thuộc.
// Lớp (xa -> gần): bầu trời, mặt trời / trăng, dãy Thất Sơn có tượng Phật trên đỉnh, đồi rừng, mây mù,
// hàng thốt nốt; vách đá (chướng ngại), trái thốt nốt (vật phẩm), chim sáo (nhân vật), ruộng lúa (mặt đất).

export const BANG_MAU = {
  day: {
    troiTren: '#7cc6ef', troiDuoi: '#dff3fb', mat: '#fff3b0', matQuang: 'rgba(255, 240, 170, 0.35)',
    nuiXa: '#a9c3d3', tuong: '#f4f1e6', doi: '#5c8f6a', doiToi: '#41704f', may: 'rgba(255, 255, 255, 0.8)',
    thotNot: '#3d5a3a', da: '#9a9b8e', daSang: '#c3c4b6', daToi: '#64665c', reu: '#5c9a3a', so: '#ffffff',
    lua: '#9cc04a', luaToi: '#7aa036', bo: '#6f8f2c', sao: false
  },
  sunset: {
    troiTren: '#f08a5d', troiDuoi: '#ffd59a', mat: '#ffe08a', matQuang: 'rgba(255, 190, 110, 0.45)',
    nuiXa: '#b98d8f', tuong: '#ffe7c4', doi: '#7a6a4c', doiToi: '#5d5038', may: 'rgba(255, 228, 200, 0.75)',
    thotNot: '#4a3a2c', da: '#a08c78', daSang: '#c9b29a', daToi: '#6b5a4a', reu: '#7d8a3a', so: '#fff8ec',
    lua: '#c9b04a', luaToi: '#a88f36', bo: '#8a7a2c', sao: false
  },
  night: {
    troiTren: '#0d1630', troiDuoi: '#27406a', mat: '#eef3ff', matQuang: 'rgba(200, 220, 255, 0.18)',
    nuiXa: '#33476b', tuong: '#c9d4ea', doi: '#22384a', doiToi: '#182a38', may: 'rgba(190, 205, 235, 0.35)',
    thotNot: '#121e2a', da: '#5a6274', daSang: '#7d869a', daToi: '#3a4050', reu: '#3a6a4a', so: '#ffffff',
    lua: '#3d5a3a', luaToi: '#2e4a2e', bo: '#25402a', sao: true, vienChim: 'rgba(235, 242, 255, 0.7)'
  }
}

// Số giả ngẫu nhiên có hạt (mulberry32) - cùng hạt cho cùng hình, không nhấp nháy giữa các khung.
export function taoNgauNhien (hat) {
  let a = hat >>> 0
  return function () {
    a = (a + 0x6D2B79F5) >>> 0
    let t = a
    t = Math.imul(t ^ (t >>> 15), t | 1)
    t ^= t + Math.imul(t ^ (t >>> 7), t | 61)
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296
  }
}

const RONG_O = 640 // chu kỳ lặp của các lớp nền

function dayDoCao (hat, soDiem, thap, cao) {
  const r = taoNgauNhien(hat)
  const d = []
  for (let i = 0; i < soDiem; i++) d.push(thap + r() * (cao - thap))
  d.push(d[0]) // khép vòng để lặp liền mạch
  return d
}

// Dãy Thất Sơn: đỉnh cao nhất (Vồ Bồ Hong, Núi Cấm) đặt cố định trong mỗi chu kỳ.
const NUI_XA = dayDoCao(7, 16, 0.18, 0.42)
NUI_XA[10] = 0.62; NUI_XA[9] = 0.5; NUI_XA[11] = 0.48
const DOI = dayDoCao(19, 24, 0.08, 0.2)
const SAO = (() => { const r = taoNgauNhien(3); const s = []; for (let i = 0; i < 40; i++) s.push([r() * RONG_O, r() * 0.55, 0.4 + r() * 0.6]); return s })()
const MAY = (() => { const r = taoNgauNhien(11); const s = []; for (let i = 0; i < 6; i++) s.push([r() * RONG_O, 0.12 + r() * 0.38, 26 + r() * 30]); return s })()
const THOT_NOT = (() => { const r = taoNgauNhien(23); const s = []; for (let i = 0; i < 5; i++) s.push([i * 128 + r() * 70, 46 + r() * 24]); return s })()

function noiSuy (day, t) {
  const n = day.length - 1
  const f = ((t % 1) + 1) % 1 * n
  const i = Math.floor(f)
  const u = f - i
  const s = (1 - Math.cos(u * Math.PI)) / 2 // làm mềm sườn núi
  return day[i] * (1 - s) + day[i + 1] * s
}

function veDayNui (ctx, day, cuon, rong, dayY, caoToiDa, mau) {
  ctx.fillStyle = mau
  ctx.beginPath()
  ctx.moveTo(0, dayY)
  for (let x = 0; x <= rong; x += 4) {
    const t = (x + cuon) / RONG_O
    ctx.lineTo(x, dayY - noiSuy(day, t) * caoToiDa)
  }
  ctx.lineTo(rong, dayY)
  ctx.closePath()
  ctx.fill()
}

// Tượng Phật trên đỉnh núi: dáng ngồi đơn giản (đế, thân tròn, đầu).
function veTuong (ctx, x, y, mau) {
  ctx.fillStyle = mau
  ctx.fillRect(x - 6, y - 3, 12, 3)
  ctx.beginPath(); ctx.ellipse(x, y - 8, 6, 5.5, 0, 0, Math.PI * 2); ctx.fill()
  ctx.beginPath(); ctx.arc(x, y - 15.5, 3, 0, Math.PI * 2); ctx.fill()
}

function veMay (ctx, x, y, r, mau) {
  ctx.fillStyle = mau
  for (const [dx, dy, rx, ry] of [[0, 0, 1, 0.38], [-0.55, 2, 0.6, 0.28], [0.6, 3, 0.55, 0.26]]) {
    ctx.beginPath(); ctx.ellipse(x + dx * r, y + dy, r * rx, r * ry, 0, 0, Math.PI * 2); ctx.fill()
  }
}

// Cây thốt nốt: thân thẳng mảnh, tán lá quạt tròn - biểu tượng vùng Bảy Núi.
function veThotNot (ctx, x, dayY, cao, mau) {
  ctx.strokeStyle = mau
  ctx.fillStyle = mau
  ctx.lineWidth = 2.2
  ctx.beginPath(); ctx.moveTo(x, dayY); ctx.lineTo(x + 1, dayY - cao); ctx.stroke()
  const ty = dayY - cao
  ctx.lineWidth = 1.6
  for (let i = 0; i < 9; i++) {
    const g = Math.PI * (1.05 + i * 0.1)
    ctx.beginPath(); ctx.moveTo(x + 1, ty); ctx.lineTo(x + 1 + Math.cos(g) * 11, ty + Math.sin(g) * 9); ctx.stroke()
  }
  ctx.beginPath(); ctx.arc(x + 1, ty, 3, 0, Math.PI * 2); ctx.fill()
}

export function veNen (ctx, m, cuon, rong, cao, matDat) {
  const troi = ctx.createLinearGradient(0, 0, 0, cao)
  troi.addColorStop(0, m.troiTren)
  troi.addColorStop(1, m.troiDuoi)
  ctx.fillStyle = troi
  ctx.fillRect(0, 0, rong, cao)

  if (m.sao) {
    ctx.fillStyle = '#ffffff'
    for (const [sx, sy, a] of SAO) {
      const x = ((sx - cuon * 0.02) % RONG_O + RONG_O) % RONG_O
      if (x > rong) continue
      ctx.globalAlpha = a; ctx.fillRect(x, sy * cao, 1.4, 1.4)
    }
    ctx.globalAlpha = 1
  }
  // mặt trời / trăng
  const mx = rong * 0.74; const my = cao * 0.17
  const quang = ctx.createRadialGradient(mx, my, 14, mx, my, 44)
  quang.addColorStop(0, m.matQuang); quang.addColorStop(1, 'rgba(255, 255, 255, 0)')
  ctx.fillStyle = quang
  ctx.beginPath(); ctx.arc(mx, my, 44, 0, Math.PI * 2); ctx.fill()
  ctx.fillStyle = m.mat
  ctx.beginPath(); ctx.arc(mx, my, 17, 0, Math.PI * 2); ctx.fill()

  const day = cao - matDat
  const cuonXa = cuon * 0.12 + 260 // lệch để đỉnh có tượng Phật nằm trong khung lúc bắt đầu
  const caoXa = cao * 0.6
  veDayNui(ctx, NUI_XA, cuonXa, rong, day, caoXa, m.nuiXa)
  // tượng Phật trên đỉnh cao nhất (điểm 10/16 của chu kỳ)
  const dinhX = (10 / 16) * RONG_O
  for (let k = -1; k <= 1; k++) {
    const x = dinhX + k * RONG_O - (cuonXa % RONG_O)
    if (x > -20 && x < rong + 20) veTuong(ctx, x, day - noiSuy(NUI_XA, (x + cuonXa) / RONG_O) * caoXa + 1, m.tuong)
  }
  const cuonMay = cuon * 0.3
  for (const [sx, sy, r] of MAY) {
    const x = ((sx - cuonMay) % RONG_O + RONG_O) % RONG_O - 60
    if (x < rong + 60) veMay(ctx, x, sy * cao, r, m.may)
  }
  veDayNui(ctx, DOI, cuon * 0.35, rong, day, cao * 0.5, m.doi)
  veDayNui(ctx, DOI, cuon * 0.35 + 211, rong, day, cao * 0.32, m.doiToi)
  const cuonCay = cuon * 0.6
  for (const [sx, h] of THOT_NOT) {
    const x = ((sx - cuonCay) % RONG_O + RONG_O) % RONG_O - 20
    if (x < rong + 20) veThotNot(ctx, x, day + 2, h, m.thotNot)
  }
}

// Vách đá (chướng ngại): mép lởm chởm nằm TRONG khung va chạm (thụt tối đa 4px - đúng biên tha lỗi 4px).
export function veVachDa (ctx, m, x, y, w, h, laTren, hat) {
  if (h <= 0) return
  const r = taoNgauNhien(hat)
  const buoc = 12
  const trai = []; const phai = []
  for (let yy = 0; yy <= h; yy += buoc) { trai.push(r() * 4); phai.push(r() * 4) }
  const nen = ctx.createLinearGradient(x, 0, x + w, 0)
  nen.addColorStop(0, m.daSang); nen.addColorStop(0.45, m.da); nen.addColorStop(1, m.daToi)
  ctx.fillStyle = nen
  ctx.beginPath()
  trai.forEach((d, i) => { const yy = y + Math.min(h, i * buoc); i ? ctx.lineTo(x + d, yy) : ctx.moveTo(x + d, yy) })
  for (let i = phai.length - 1; i >= 0; i--) ctx.lineTo(x + w - phai[i], y + Math.min(h, i * buoc))
  ctx.closePath()
  ctx.fill()
  // vân đá
  ctx.strokeStyle = m.daToi
  ctx.globalAlpha = 0.45
  ctx.lineWidth = 1
  for (let yy = y + 10 + r() * 14; yy < y + h - 6; yy += 16 + r() * 18) {
    const x0 = x + 6 + r() * 10; const x1 = x0 + 10 + r() * 18
    ctx.beginPath(); ctx.moveTo(x0, yy); ctx.lineTo(x1, yy + (r() - 0.5) * 5); ctx.stroke()
  }
  ctx.globalAlpha = 1
  // mỏm đá ở miệng khe + rêu (đá dưới) / rễ treo (đá trên)
  const mieng = laTren ? y + h : y
  ctx.fillStyle = m.daToi
  ctx.fillRect(x, laTren ? mieng - 6 : mieng, w, 6)
  ctx.fillStyle = m.reu
  if (laTren) {
    ctx.strokeStyle = m.reu; ctx.lineWidth = 1.5
    for (let i = 0; i < 4; i++) {
      const rx = x + 8 + i * 12 + r() * 4
      ctx.beginPath(); ctx.moveTo(rx, mieng - 6); ctx.quadraticCurveTo(rx + 3, mieng - 2, rx + 1, mieng - 6 + Math.min(6, 2 + r() * 4)); ctx.stroke()
    }
  } else {
    for (let i = 0; i < 6; i++) {
      const rx = x + 3 + i * 8 + r() * 3
      ctx.beginPath(); ctx.ellipse(rx, mieng + 1, 5, 3, 0, Math.PI, 0); ctx.fill()
    }
  }
}

// Trái thốt nốt (vật phẩm): tròn tím sẫm, cuống ba lá.
export function veTraiThotNot (ctx, x, y, r, thoiGian) {
  const ny = y + Math.sin(thoiGian * 4 + x * 0.05) * 2
  ctx.fillStyle = 'rgba(255, 235, 150, 0.35)'
  ctx.beginPath(); ctx.arc(x, ny, r + 4, 0, Math.PI * 2); ctx.fill()
  ctx.fillStyle = '#3e2a3d'
  ctx.beginPath(); ctx.arc(x, ny, r, 0, Math.PI * 2); ctx.fill()
  ctx.fillStyle = 'rgba(255, 255, 255, 0.35)'
  ctx.beginPath(); ctx.arc(x - r * 0.35, ny - r * 0.35, r * 0.3, 0, Math.PI * 2); ctx.fill()
  ctx.fillStyle = '#6d8f2c'
  for (let i = -1; i <= 1; i++) {
    ctx.beginPath(); ctx.ellipse(x + i * 2.5, ny - r + 0.5, 2.2, 1.4, i * 0.6, 0, Math.PI * 2); ctx.fill()
  }
}

// Chim sáo: thân đen, mảng trắng trên cánh, mỏ và da quanh mắt vàng. khung 0..2 = vị trí cánh.
export function veChimSao (ctx, x, y, goc, khung, vien) {
  ctx.save()
  ctx.translate(x, y)
  ctx.rotate(goc)
  if (vien) { // viền sáng cho nền tối
    ctx.strokeStyle = vien; ctx.lineWidth = 2
    ctx.beginPath(); ctx.ellipse(0, 0, 13, 10.5, 0, 0, Math.PI * 2); ctx.stroke()
  }
  // đuôi
  ctx.fillStyle = '#1f1f26'
  ctx.beginPath(); ctx.moveTo(-9, -2); ctx.lineTo(-17, -5); ctx.lineTo(-16, 3); ctx.closePath(); ctx.fill()
  // thân
  ctx.fillStyle = '#2a2a33'
  ctx.beginPath(); ctx.ellipse(0, 0, 12, 9.5, 0, 0, Math.PI * 2); ctx.fill()
  // bụng sáng nhẹ
  ctx.fillStyle = '#44444f'
  ctx.beginPath(); ctx.ellipse(1, 4, 8, 4, 0, 0, Math.PI * 2); ctx.fill()
  // cánh (3 khung)
  const dy = [-7, -1, 4][khung % 3]
  ctx.fillStyle = '#1b1b22'
  ctx.beginPath(); ctx.moveTo(-6, -1); ctx.quadraticCurveTo(-2, dy - 4, 6, dy); ctx.lineTo(3, 2); ctx.closePath(); ctx.fill()
  ctx.fillStyle = '#f4f4f0'
  ctx.beginPath(); ctx.ellipse(1.5, (dy + 1) / 2, 3, 1.8, -0.3, 0, Math.PI * 2); ctx.fill()
  // đầu: da vàng quanh mắt, mắt, mỏ
  ctx.fillStyle = '#f6c234'
  ctx.beginPath(); ctx.ellipse(7, -3.5, 3.6, 3, 0, 0, Math.PI * 2); ctx.fill()
  ctx.fillStyle = '#111'
  ctx.beginPath(); ctx.arc(7.5, -3.8, 1.5, 0, Math.PI * 2); ctx.fill()
  ctx.fillStyle = '#ffffff'
  ctx.fillRect(7.8, -4.6, 0.8, 0.8)
  ctx.fillStyle = '#f6c234'
  ctx.beginPath(); ctx.moveTo(10.5, -2.5); ctx.lineTo(17, -0.5); ctx.lineTo(10.5, 1.5); ctx.closePath(); ctx.fill()
  ctx.restore()
}

// Mặt đất: bờ cỏ + ruộng lúa có luống chạy theo tốc độ trò chơi.
export function veMatDat (ctx, m, cuon, rong, cao, matDat) {
  const y = cao - matDat
  ctx.fillStyle = m.lua
  ctx.fillRect(0, y, rong, matDat)
  ctx.fillStyle = m.bo
  ctx.fillRect(0, y, rong, 5)
  ctx.fillStyle = m.luaToi
  const buoc = 16
  const lech = cuon % buoc
  for (let x = -lech; x < rong + buoc; x += buoc) {
    ctx.beginPath()
    ctx.moveTo(x, y + 8); ctx.lineTo(x + 4, y + 8); ctx.lineTo(x - 6, cao); ctx.lineTo(x - 10, cao)
    ctx.closePath(); ctx.fill()
  }
}
