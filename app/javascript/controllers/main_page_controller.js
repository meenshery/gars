import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["hero", "trail", "cover"]
  static values = { covers: Array }

  connect() {
    this.stickers = []
    this.loadedCovers = []
    this.preloaders = []
    this.lastStickerUrl = null
    this.motionPreference = window.matchMedia(
      "(prefers-reduced-motion: reduce)"
    )

    this.resetPointer()
    this.trailTarget.replaceChildren()

    this.motionChanged = () => this.clearStickers()

    this.motionPreference.addEventListener(
      "change",
      this.motionChanged
    )

    if (!this.motionPreference.matches) {
      this.preloadCovers()
    }

    this.coverInterval = window.setInterval(() => {
      if (document.hidden || this.motionPreference.matches) return

      if (!this.preloaders.length) this.preloadCovers()

      this.changeCover()
    }, 1500)
  }

  disconnect() {
    window.clearInterval(this.coverInterval)

    this.motionPreference.removeEventListener(
      "change",
      this.motionChanged
    )

    this.clearStickers()

    this.preloaders.forEach((image) => {
      image.onload = null
      image.onerror = null
    })
  }

  preloadCovers() {
    this.preloaders = this.coversValue.map((url) => {
      const image = new Image()

      image.onload = () => this.loadedCovers.push(url)
      image.src = url

      return image
    })
  }

  randomCover(exclude) {
    const alternatives = this.loadedCovers.filter(
      (url) => url !== exclude
    )

    const pool = alternatives.length
      ? alternatives
      : this.loadedCovers

    return pool[Math.floor(Math.random() * pool.length)]
  }

  changeCover() {
    if (!this.hasCoverTarget || !this.loadedCovers.length) return

    const current = this.coverTarget.getAttribute("src")
    const next = this.randomCover(current)

    if (next && next !== current) {
      this.coverTarget.src = next
    }
  }

  resetPointer() {
    this.lastPoint = null
    this.lastSpawnAt = 0
  }

  move(event) {
    if (event.pointerType !== "mouse" || this.motionPreference.matches) return
    if (document.hidden || !this.loadedCovers.length) return

    const point = {
      x: event.clientX,
      y: event.clientY
    }

    if (!this.lastPoint) {
      this.lastPoint = point
      return
    }

    const dx = point.x - this.lastPoint.x
    const dy = point.y - this.lastPoint.y
    const now = performance.now()

    if (
      Math.hypot(dx, dy) < 44 ||
      now - this.lastSpawnAt < 90
    ) return

    this.lastPoint = point

    const angle = Math.atan2(dy, dx) + (Math.random() - 0.5) * Math.PI / 6
    const distance = Math.min(42, Math.max(24, Math.hypot(dx, dy) * 0.65))

    const offsetX = Math.cos(angle) * distance
    const offsetY = Math.sin(angle) * distance
    const rotation = (Math.random() - 0.5) * 28

    const end = {
      x: point.x + offsetX,
      y: point.y + offsetY
    }

    const bounds = this.trailTarget.getBoundingClientRect()

    if (!this.isSafe(point, end, bounds)) return

    this.lastSpawnAt = now

    this.spawnSticker(
      point,
      bounds,
      offsetX,
      offsetY,
      rotation
    )
  }

  isSafe(start, end, bounds) {
    const radius = 57
    const safeGap = 12

    const area = {
      left: Math.min(start.x, end.x) - radius,
      right: Math.max(start.x, end.x) + radius,
      top: Math.min(start.y, end.y) - radius,
      bottom: Math.max(start.y, end.y) + radius
    }

    if (
      area.left < bounds.left ||
      area.right > bounds.right ||
      area.top < bounds.top ||
      area.bottom > bounds.bottom
    ) return false

    const controls = this.heroTarget.querySelectorAll(
      "a, button, input, select, textarea, nav, [role='button'], [data-main-safe-zone]"
    )

    return !Array.from(controls).some((element) => {
      if (!element.getClientRects().length) return false

      const rect = element.getBoundingClientRect()

      return (
        area.left < rect.right + safeGap &&
        area.right > rect.left - safeGap &&
        area.top < rect.bottom + safeGap &&
        area.bottom > rect.top - safeGap
      )
    })
  }

  spawnSticker(point, bounds, offsetX, offsetY, rotation) {
    const url = this.randomCover(this.lastStickerUrl)

    if (!url) return

    while (this.stickers.length >= 12) {
      this.removeSticker(this.stickers[0])
    }

    const image = document.createElement("img")

    image.className = "Q_MainCoverSticker"
    image.alt = ""
    image.draggable = false
    image.src = url

    image.style.left = `${point.x - bounds.left}px`
    image.style.top = `${point.y - bounds.top}px`

    image.style.setProperty("--sticker-x", `${offsetX}px`)
    image.style.setProperty("--sticker-y", `${offsetY}px`)
    image.style.setProperty("--sticker-rotation", `${rotation}deg`)

    const sticker = {
      image,
      timer: null
    }

    this.stickers.push(sticker)
    this.trailTarget.append(image)

    this.lastStickerUrl = url

    sticker.timer = window.setTimeout(() => {
      this.removeSticker(sticker)
    }, 7500)
  }

  removeSticker(sticker) {
    window.clearTimeout(sticker.timer)
    sticker.image.remove()

    const index = this.stickers.indexOf(sticker)

    if (index !== -1) {
      this.stickers.splice(index, 1)
    }
  }

  clearStickers() {
    this.stickers.forEach((sticker) => {
      window.clearTimeout(sticker.timer)
    })

    this.stickers = []

    this.trailTarget.replaceChildren()
    this.resetPointer()
  }

  visibilityChanged() {
    if (document.hidden) {
      this.clearStickers()
    }
  }
}