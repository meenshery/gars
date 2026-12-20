import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = [
    "dialog",
    "form",
    "preview",
    "character",
    "colorOption",
    "characterOption"
  ]

  static values = {
    autoOpen: Boolean
  }

  connect() {
    this.updatePreview()

    if (this.autoOpenValue) {
      this.open()
    }
  }

  open() {
    this.updatePreview()

    if (!this.dialogTarget.open) {
      this.dialogTarget.showModal()
    }
  }

  updatePreview() {
    const color = this.colorOptionTargets.find(
      option => option.checked
    )

    const character = this.characterOptionTargets.find(
      option => option.checked
    )

    if (color) {
      this.previewTarget.style.setProperty(
        "--avatar-preview-color",
        color.dataset.color
      )
    }

    if (character) {
      this.characterTarget.src = character.dataset.src
    }
  }

  close() {
    this.dialogTarget.close()
    this.formTarget.reset()
    this.updatePreview()
  }

  cancel(event) {
    event.preventDefault()
    this.close()
  }

  backdrop(event) {
    if (event.target !== this.dialogTarget) return

    const rect = this.dialogTarget.getBoundingClientRect()

    const outside =
      event.clientX < rect.left ||
      event.clientX > rect.right ||
      event.clientY < rect.top ||
      event.clientY > rect.bottom

    if (outside) {
      this.close()
    }
  }

  beforeCache() {
    this.close()
  }
}