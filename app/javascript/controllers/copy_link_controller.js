import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static values = { url: String }
  static targets = ["message"]

  disconnect() {
    clearTimeout(this.timeout)
  }

  async copy() {
    try {
      await navigator.clipboard.writeText(this.urlValue)

      this.messageTarget.textContent = "Ссылка скопирована в буфер обмена"
    } catch {
      this.messageTarget.textContent = "Не удалось скопировать ссылку"
    }

    clearTimeout(this.timeout)

    this.timeout = setTimeout(() => {
      this.messageTarget.textContent = ""
    }, 2500)
  }
}