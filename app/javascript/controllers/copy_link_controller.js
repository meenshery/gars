import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static values = { url: String }
  static targets = ["message"]

  disconnect() {
    clearTimeout(this.timeout)
  }

  async copy() {
    clearTimeout(this.timeout)

    try {
      await navigator.clipboard.writeText(this.urlValue)

      this.messageTarget.textContent =
        "Ссылка скопирована!"
    } catch {
      this.messageTarget.textContent =
        "Не удалось скопировать ссылку"
    }

    this.messageTarget.hidden = false

    this.timeout = setTimeout(() => {
      this.messageTarget.hidden = true
      this.messageTarget.textContent = ""
    }, 2500)
  }
}