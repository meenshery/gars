import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["submit"]

  connect() {
    this.update()
  }

  update() {
    this.submitTarget.disabled = !this.element.checkValidity()
  }
}