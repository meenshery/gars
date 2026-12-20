import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["dialog", "button"]

  open() {
    if (this.dialogTarget.open) return

    this.dialogTarget.showModal()
    this.buttonTarget.setAttribute("aria-expanded", "true")
  }

  close() {
    if (this.dialogTarget.open) {
      this.dialogTarget.close()
    }

    this.buttonTarget.setAttribute("aria-expanded", "false")
  }

  closed() {
    this.buttonTarget.setAttribute("aria-expanded", "false")
  }

  resize() {
    if (window.innerWidth > 760) {
      this.close()
    }
  }

  disconnect() {
    if (this.hasDialogTarget && this.dialogTarget.open) {
      this.dialogTarget.close()
    }
  }
}