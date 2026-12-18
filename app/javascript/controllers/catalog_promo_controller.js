import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["card", "video", "dot"]

  connect() {
    const index = this.cardTargets.findIndex(card => card.classList.contains("is-active"))

    this.activate(Math.max(index, 0))
    this.startTimer()
  }

  disconnect() {
    this.stop()
  }

  select(event) {
    this.activate(event.params.index)
    this.startTimer()
  }

  startTimer() {
    window.clearInterval(this.timer)

    if (this.cardTargets.length < 2) return
    if (window.matchMedia("(prefers-reduced-motion: reduce)").matches) return

    this.timer = window.setInterval(() => {
      if (document.hidden) return
      if (this.element.querySelector(":focus-visible")) return
      if (window.matchMedia("(prefers-reduced-motion: reduce)").matches) return

      this.next()
    }, 6000)
  }

  next() {
    const index = (this.activeIndex + 1) % this.cardTargets.length

    this.activate(index)
  }

  activate(index) {
    this.activeIndex = index

    this.cardTargets.forEach((card, cardIndex) => {
      const active = cardIndex === index
      const video = this.videoTargets[cardIndex]
      const dot = this.dotTargets[cardIndex]

      card.classList.toggle("is-active", active)
      card.querySelector("a").hidden = !active
      card.querySelector("button").hidden = active

      dot.classList.toggle("is-active", active)
      dot.setAttribute("aria-pressed", active)

      if (active) {
        this.playVideo(video)
      } else {
        this.stopVideo(video)
      }
    })
  }

  playVideo(video) {
    if (window.matchMedia("(prefers-reduced-motion: reduce)").matches) return

    video.muted = true

    if (!video.hasAttribute("src")) {
      video.src = video.dataset.src
    }

    video.play().catch(() => {
      video.classList.remove("is-playing")
    })
  }

  stopVideo(video) {
    video.pause()
    video.classList.remove("is-playing")

    if (video.hasAttribute("src")) {
      video.removeAttribute("src")
      video.load()
    }
  }

  showVideo(event) {
    event.currentTarget.classList.add("is-playing")
  }

  hideVideo(event) {
    event.currentTarget.classList.remove("is-playing")
  }

  stop() {
    window.clearInterval(this.timer)
    this.timer = null

    this.videoTargets.forEach(video => this.stopVideo(video))
  }
}