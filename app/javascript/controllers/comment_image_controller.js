import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["input", "preview", "image"]

  pick() {
    this.inputTarget.click()
  }

  preview() {
    const file = this.inputTarget.files[0]

    this.release()

    if (!file) {
      this.previewTarget.hidden = true
      this.imageTarget.removeAttribute("src")
      return
    }

    this.objectUrl = URL.createObjectURL(file)

    this.imageTarget.src = this.objectUrl
    this.previewTarget.hidden = false
  }

  clear() {
    this.inputTarget.value = ""
    this.previewTarget.hidden = true

    this.imageTarget.removeAttribute("src")

    this.release()
  }

  release() {
    if (this.objectUrl) {
      URL.revokeObjectURL(this.objectUrl)

      this.objectUrl = null
    }
  }

  disconnect() {
    this.release()
  }
}