import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["text", "button", "label"]

  connect() {
    this.refresh()

    this.resizeObserver = new ResizeObserver(() => this.refresh())
    this.resizeObserver.observe(this.textTarget)

    document.fonts.ready.then(() => {
      if (this.element.isConnected && this.hasTextTarget && this.hasButtonTarget) {
        this.refresh()
      }
    })
  }

  disconnect() {
    this.resizeObserver?.disconnect()
  }

  refresh() {
    const text = this.textTarget
    const expanded = text.classList.contains("is-expanded")
    const lineHeight = parseFloat(window.getComputedStyle(text).lineHeight)

    text.classList.add("is-expanded")

    const overflow = text.scrollHeight > lineHeight * 3 + 1

    text.classList.toggle("is-expanded", expanded)

    this.buttonTarget.hidden = !overflow

    if (!overflow) {
      this.setExpanded(false)
    }
  }

  toggle() {
    const expanded = this.buttonTarget.getAttribute("aria-expanded") === "true"

    this.setExpanded(!expanded)
  }

  setExpanded(expanded) {
    this.textTarget.classList.toggle("is-expanded", expanded)
    this.buttonTarget.setAttribute("aria-expanded", expanded)
    this.labelTarget.textContent = expanded ? "Свернуть" : "Развернуть"
  }
}