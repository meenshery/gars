import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["image", "video", "trailer", "thumbnail", "preview"]

  connect() {
    this.previewTargets.forEach(preview => {
      if (preview.readyState >= 2) {
        preview.classList.add("is-ready")
      }
    })
  }

  select(event) {
    this.selectThumbnail(event.currentTarget)
  }

  selectThumbnail(thumbnail) {
    this.thumbnailTargets.forEach(item => {
      item.setAttribute("aria-pressed", item === thumbnail)
    })

    if (thumbnail.dataset.type === "video") {
      this.showVideo(thumbnail.dataset.src)
    } else {
      this.showImage(thumbnail.dataset.src, thumbnail.dataset.alt)
    }
  }

  showImage(src, alt) {
    this.videoTarget.pause()
    this.trailerTarget.hidden = true

    this.imageTarget.src = src
    this.imageTarget.alt = alt
    this.imageTarget.hidden = false
  }

  showVideo(src) {
    this.imageTarget.hidden = true
    this.trailerTarget.hidden = false

    if (this.videoTarget.getAttribute("src") !== src) {
      this.videoTarget.src = src
    }

    this.videoTarget.play().catch(() => this.updatePlayback())
  }

  togglePlayback() {
    if (this.videoTarget.paused) {
      this.videoTarget.play().catch(() => this.updatePlayback())
    } else {
      this.videoTarget.pause()
    }
  }

  updatePlayback() {
    if (!this.hasVideoTarget || !this.hasTrailerTarget) return

    const playing = !this.videoTarget.paused

    this.trailerTarget.classList.toggle("is-playing", playing)
    this.trailerTarget.setAttribute("aria-label", playing ? "Приостановить трейлер" : "Воспроизвести трейлер")
  }

  showThumbnail(event) {
    if (event.currentTarget.readyState >= 2) {
      event.currentTarget.classList.add("is-ready")
    }
  }

  reset() {
    this.selectThumbnail(this.thumbnailTargets[0])
    this.videoTarget.removeAttribute("src")
    this.videoTarget.load()
    this.updatePlayback()
  }

  disconnect() {
    if (this.hasVideoTarget) {
      this.videoTarget.pause()
    }
  }
}