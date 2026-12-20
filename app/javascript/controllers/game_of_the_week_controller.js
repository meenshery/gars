import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["button", "link"]

  connect() {
    this.setOpen(false)
  }

  toggle() {
    const isOpen =
      this.buttonTarget.getAttribute("aria-expanded") === "true"

    this.setOpen(!isOpen)
  }

  close(event) {
    if (
      this.buttonTarget.getAttribute("aria-expanded") !== "true"
    ) return

    if (event?.type === "keydown") {
      this.buttonTarget.focus()
    }

    this.setOpen(false)
  }

  setOpen(isOpen) {
    this.element.classList.toggle("is-open", isOpen)

    this.buttonTarget.setAttribute("aria-expanded", isOpen)

    this.linkTarget.inert = !isOpen
  }
}