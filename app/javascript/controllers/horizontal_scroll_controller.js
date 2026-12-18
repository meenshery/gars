import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  connect() {
    this.pointerId = null
    this.dragging = false
    this.suppressClick = false
  }

  scroll(event) {
    if (event.ctrlKey || Math.abs(event.deltaX) > Math.abs(event.deltaY)) return
    if (this.element.scrollWidth <= this.element.clientWidth) return

    let delta = event.deltaY

    if (event.deltaMode === 1) {
      delta *= 16
    } else if (event.deltaMode === 2) {
      delta *= this.element.clientWidth
    }

    const maxScroll = this.element.scrollWidth - this.element.clientWidth

    if (delta < 0 && this.element.scrollLeft <= 0) return
    if (delta > 0 && this.element.scrollLeft >= maxScroll - 1) return

    event.preventDefault()
    this.element.scrollLeft += delta
  }

  start(event) {
    this.suppressClick = false

    if (event.pointerType !== "mouse" || event.button !== 0) return
    if (event.target.closest(".M_likeButton, button, form")) return
    if (this.element.scrollWidth <= this.element.clientWidth) return

    this.pointerId = event.pointerId
    this.startX = event.clientX
    this.startScroll = this.element.scrollLeft
    this.dragging = false
  }

  move(event) {
    if (event.pointerId !== this.pointerId) return

    const distance = event.clientX - this.startX

    if (!this.dragging && Math.abs(distance) < 6) return

    if (!this.dragging) {
      this.dragging = true
      this.suppressClick = true
      this.element.setPointerCapture(event.pointerId)
      this.element.classList.add("is-dragging")
    }

    event.preventDefault()
    this.element.scrollLeft = this.startScroll - distance
  }

  end(event) {
    if (event.pointerId !== this.pointerId) return

    if (this.element.hasPointerCapture(event.pointerId)) {
      this.element.releasePointerCapture(event.pointerId)
    }

    this.pointerId = null
    this.dragging = false
    this.element.classList.remove("is-dragging")
  }

  click(event) {
    if (!this.suppressClick || event.detail === 0) return

    event.preventDefault()
    event.stopPropagation()
    this.suppressClick = false
  }

  preventDrag(event) {
    event.preventDefault()
  }
}