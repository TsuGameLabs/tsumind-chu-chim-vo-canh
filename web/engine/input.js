export class Input {
  constructor (target) {
    this.target = target || window
    this._downs = []
    this._onPointerDown = this._onPointerDown.bind(this)
    this.target.addEventListener('pointerdown', this._onPointerDown)
    this.target.addEventListener('mousedown', this._onPointerDown)
    this.target.addEventListener('touchstart', this._onPointerDown, { passive: true })
  }

  _onPointerDown (e) {
    for (const cb of this._downs) cb(e)
  }

  onPointerDown (cb) {
    this._downs.push(cb)
    return () => { this._downs = this._downs.filter(c => c !== cb) }
  }

  destroy () {
    this.target.removeEventListener('pointerdown', this._onPointerDown)
    this.target.removeEventListener('mousedown', this._onPointerDown)
    this.target.removeEventListener('touchstart', this._onPointerDown)
    this._downs.length = 0
  }
}
