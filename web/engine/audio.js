export class AudioManager {
  constructor () {
    try {
      this.ctx = new (window.AudioContext || window.webkitAudioContext)()
    } catch (e) {
      this.ctx = null
    }
    this.muted = false
    this.sfx = {}
  }

  async loadFromAssets (url = new URL('../assets/sfx.json', import.meta.url).href) {
    if (!this.ctx) return
    try {
      const res = await fetch(url)
      if (!res.ok) return
      const data = await res.json()
      for (const k of Object.keys(data)) {
        const def = data[k]
        // try to load sample file first (wav -> ogg)
        let buf = null
        try {
          const tryFetch = async (path) => {
            try {
              const r = await fetch(path)
              if (!r.ok) return null
              const ab = await r.arrayBuffer()
              return await this.ctx.decodeAudioData(ab.slice(0))
            } catch (e) { return null }
          }
          const base = new URL('../assets/sfx/', import.meta.url).href
          buf = await tryFetch(base + k + '.wav') || await tryFetch(base + k + '.ogg')
        } catch (e) {
          buf = null
        }
        if (buf) {
          this.sfx[k] = buf
        } else if (def && def.type) {
          // synth parameters: create buffer using existing generator
          this.sfx[k] = this._createToneBuffer(def.freq || 440, def.duration || 0.15, def.decay || 5, def.type)
        }
      }
    } catch (e) {
      // ignore
    }
  }

  _playOsc (type, freq, time, decay) {
    if (!this.ctx) return
    if (this.ctx.state === 'suspended') this.ctx.resume().catch(() => {})
    const o = this.ctx.createOscillator()
    const g = this.ctx.createGain()
    o.type = type
    o.frequency.value = freq
    o.connect(g)
    g.connect(this.ctx.destination)
    const now = this.ctx.currentTime
    g.gain.setValueAtTime(0.2, now)
    g.gain.exponentialRampToValueAtTime(0.001, now + decay)
    o.start(now)
    o.stop(now + decay + 0.02)
  }

  _createToneBuffer (freq, duration, _decay = 5, type = 'sine') {
    if (!this.ctx) return null
    const sr = this.ctx.sampleRate
    const len = Math.floor(sr * duration)
    const buf = this.ctx.createBuffer(1, len, sr)
    const data = buf.getChannelData(0)
    for (let i = 0; i < len; i++) {
      const t = i / sr
      // simple decaying sine
      const env = Math.exp(-_decay * t)
      let sample = 0
      if (type === 'sine') sample = Math.sin(2 * Math.PI * freq * t)
      else if (type === 'triangle') sample = 2 * Math.abs(2 * ((t * freq) % 1) - 1) - 1
      else if (type === 'square') sample = Math.sign(Math.sin(2 * Math.PI * freq * t))
      else sample = Math.sin(2 * Math.PI * freq * t)
      data[i] = sample * env * 0.6
    }
    return buf
  }

  _playBuffer (buf) {
    if (!this.ctx || !buf) return
    if (this.ctx.state === 'suspended') this.ctx.resume().catch(() => {})
    const s = this.ctx.createBufferSource()
    s.buffer = buf
    s.connect(this.ctx.destination)
    s.start()
  }

  playFlap () { if (this.muted) return; if (this.sfx && this.sfx.flap) this._playBuffer(this.sfx.flap); else this._playOsc('sine', 600, 0, 0.12) }
  playScore () { if (this.muted) return; if (this.sfx && this.sfx.score) this._playBuffer(this.sfx.score); else this._playOsc('triangle', 900, 0, 0.22) }
  playCollect () { if (this.muted) return; this._playOsc('sine', 1320, 0, 0.18) }
  playHit () { if (this.muted) return; if (this.sfx && this.sfx.hit) this._playBuffer(this.sfx.hit); else this._playOsc('square', 120, 0, 0.5) }
  setMuted (v) { this.muted = !!v }
}
