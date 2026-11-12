export default class Leaderboard {
  constructor (key = 'chu-chim-leaderboard-v1', limit = 10) {
    this.key = key
    this.limit = limit
  }

  _load () {
    try {
      const raw = localStorage.getItem(this.key) || '[]'
      return JSON.parse(raw)
    } catch (e) {
      return []
    }
  }

  _save (arr) {
    try {
      localStorage.setItem(this.key, JSON.stringify(arr))
    } catch (e) {
      console.warn('Failed to save leaderboard', e)
    }
  }

  getAll () {
    return this._load()
  }

  add (entry) {
    const list = this._load()
    const now = new Date().toISOString()
    const rec = { name: entry.name || 'Người chơi', score: Number(entry.score) || 0, difficulty: entry.difficulty || 'med', date: now }
    list.push(rec)
    list.sort((a, b) => { if (b.score !== a.score) return b.score - a.score; return (a.date < b.date) ? 1 : -1 })
    const out = list.slice(0, this.limit)
    this._save(out)
    return out
  }

  clear () {
    try { localStorage.removeItem(this.key) } catch (e) {}
  }

  async renderTo (container) {
    if (!container) return
    let list = this._load()
    // build table via DOM for animated insertion
    container.innerHTML = ''
    const table = document.createElement('table')
    const thead = document.createElement('thead')
    thead.innerHTML = '<tr><th>#</th><th>Tên</th><th>Điểm</th><th>Chế độ</th><th>Ngày</th></tr>'
    table.appendChild(thead)
    const tbody = document.createElement('tbody')
    if (!list || list.length === 0) {
      const tr = document.createElement('tr')
      const td = document.createElement('td'); td.colSpan = 5; td.textContent = 'Chưa có dữ liệu'; tr.appendChild(td); tbody.appendChild(tr)
      table.appendChild(tbody)
      container.appendChild(table)
      // ensure minimal visibility
      requestAnimationFrame(() => { const r = tbody.querySelectorAll('tr'); r.forEach((el) => el.classList.add('visible')) })
      return
    }
    for (let i = 0; i < list.length; i++) {
      const r = list[i]
      const d = new Date(r.date)
      const dateStr = d.toLocaleString()
      const tr = document.createElement('tr')
      tr.innerHTML = `<td>${i + 1}</td><td>${this._escape(r.name)}</td><td>${r.score}</td><td>${this._escape(r.difficulty)}</td><td>${dateStr}</td>`
      tbody.appendChild(tr)
    }
    table.appendChild(tbody)
    container.appendChild(table)
    // staggered fade-in
    const rows = Array.from(tbody.querySelectorAll('tr'))
    rows.forEach((row, idx) => { row.classList.remove('visible'); row.style.transitionDelay = `${idx * 40}ms` })
    requestAnimationFrame(() => { rows.forEach((row) => row.classList.add('visible')) })
  }

  _escape (s) { return String(s).replace(/[&<>"']/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c])) }
}
