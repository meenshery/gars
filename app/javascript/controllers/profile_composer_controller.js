import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  connect() {
    const dialog = this.element.querySelector("dialog")

    if (dialog && !dialog.open) {
      dialog.showModal()
    }
  }

  beforeCache() {
    this.element.remove()
  }
}