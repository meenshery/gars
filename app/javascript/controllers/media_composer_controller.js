import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = [
    "dialog", "form", "topic", "category", "topicMenu", "topicOption",
    "settings", "schedulePanel", "scheduleInput", "scheduleToggle",
    "scheduleDate", "scheduleTime", "scheduleMessage", "submitButton",
    "files", "filePreview", "fileMessage", "existingImage"
  ]

  static values = {
    open: Boolean,
    returnUrl: String,
    maxImages: Number
  }

  connect() {
    this.selectedFiles = []
    this.previewUrls = []

    if (!this.hasDialogTarget) return

    this.validateTopic()
    this.setSchedule()

    if (this.openValue) {
      this.dialogTarget.removeAttribute("open")
      this.dialogTarget.showModal()
    }
  }

  disconnect() {
    this.releasePreviews()
  }

  open(event) {
    if (!this.hasDialogTarget || event.ctrlKey || event.metaKey ||
        event.shiftKey || event.altKey) return

    event.preventDefault()

    if (!this.dialogTarget.open) {
      this.dialogTarget.showModal()
    }
  }

  cancelLink(event) {
    if (this.openValue) return

    event.preventDefault()
    this.closeDialog()
  }

  cancel(event) {
    event.preventDefault()
    this.closeDialog()
  }

  backdrop(event) {
    if (event.target !== this.dialogTarget) return

    const rect = this.dialogTarget.getBoundingClientRect()

    if (event.clientX < rect.left || event.clientX > rect.right ||
        event.clientY < rect.top || event.clientY > rect.bottom) {
      this.closeDialog()
    }
  }

  closeDialog() {
    if (this.openValue) {
      window.location.assign(this.returnUrlValue)
      return
    }

    this.dialogTarget.close()
    this.resetForm()
  }

  beforeCache() {
    if (!this.hasDialogTarget) return

    this.dialogTarget.close()

    if (!this.openValue) {
      this.resetForm()
    }
  }

  resetForm() {
    this.formTarget.reset()
    this.closeTopics()
    this.validateTopic()
    this.resetSchedule()

    this.selectedFiles = []
    this.syncFiles()
    this.fileMessageTarget.textContent = ""
  }

  filterTopics() {
    const query = this.categoryTarget.value.trim().toLocaleLowerCase("ru")

    this.topicOptionTargets.forEach(option => {
      option.hidden = !option.value.toLocaleLowerCase("ru").includes(query)

      option.setAttribute(
        "aria-selected",
        String(option.value === this.categoryTarget.value)
      )
    })

    const visible = this.topicOptionTargets.some(option => !option.hidden)

    this.topicMenuTarget.hidden = !visible

    this.categoryTarget.setAttribute(
      "aria-expanded",
      String(visible)
    )

    this.validateTopic()
  }

  chooseTopic(event) {
    this.categoryTarget.value = event.currentTarget.value

    this.validateTopic()
    this.categoryTarget.focus()
    this.closeTopics()
  }

  topicKeydown(event) {
    if (this.topicMenuTarget.hidden) return

    const visible = this.topicOptionTargets.filter(option => !option.hidden)

    if (event.key === "Escape") {
      event.preventDefault()
      event.stopPropagation()

      this.closeTopics()
    } else if (event.key === "ArrowDown" && visible.length > 0) {
      event.preventDefault()

      visible[0].focus()
    } else if (event.key === "Enter" && visible.length > 0) {
      event.preventDefault()

      this.categoryTarget.value = visible[0].value
      this.validateTopic()
      this.closeTopics()
    }
  }

  topicOptionKeydown(event) {
    const visible = this.topicOptionTargets.filter(option => !option.hidden)
    const index = visible.indexOf(event.currentTarget)

    if (event.key === "Escape") {
      event.preventDefault()
      event.stopPropagation()

      this.categoryTarget.focus()
      this.closeTopics()
    } else if (event.key === "ArrowDown") {
      event.preventDefault()

      visible[(index + 1) % visible.length].focus()
    } else if (event.key === "ArrowUp") {
      event.preventDefault()

      if (index === 0) {
        this.categoryTarget.focus()
      } else {
        visible[index - 1].focus()
      }
    }
  }

  validateTopic() {
    const value = this.categoryTarget.value.trim().toLocaleLowerCase("ru")

    const match = this.topicOptionTargets.find(option =>
      option.value.toLocaleLowerCase("ru") === value
    )

    this.categoryTarget.setCustomValidity(
      value && !match ? "Выберите одну из предложенных тем" : ""
    )

    return match
  }

  submit(event) {
    const match = this.validateTopic()

    if (!match) {
      event.preventDefault()
      this.categoryTarget.reportValidity()
      return
    }

    this.categoryTarget.value = match.value
    this.closeTopics()

    if (!this.validateSchedule(event)) return
  }

  closeTopics() {
    this.topicMenuTarget.hidden = true
    this.categoryTarget.setAttribute("aria-expanded", "false")
  }

  outside(event) {
    if (this.hasTopicTarget && !this.topicTarget.contains(event.target)) {
      this.closeTopics()
    }
  }

  topicFocusOut(event) {
    if (!this.topicTarget.contains(event.relatedTarget)) {
      this.closeTopics()
    }
  }

  setSchedule() {
    if (!this.hasScheduleToggleTarget) return

    const enabled = this.scheduleToggleTarget.checked

    this.scheduleDateTarget.disabled = !enabled
    this.scheduleTimeTarget.disabled = !enabled

    const date = this.scheduleDateTarget.value
    const time = this.scheduleTimeTarget.value

    this.scheduleInputTarget.value =
      enabled && date && time ? `${date}T${time}` : ""

    this.submitButtonTarget.textContent = enabled
      ? "Запланировать"
      : this.submitButtonTarget.dataset.defaultLabel

    this.scheduleMessageTarget.hidden = true
    this.scheduleMessageTarget.textContent = ""
  }

  resetSchedule() {
    if (!this.hasScheduleToggleTarget) return

    const value = this.scheduleInputTarget.value
    const [date = "", time = ""] = value.split("T")

    this.scheduleToggleTarget.checked = Boolean(value)
    this.scheduleDateTarget.value = date
    this.scheduleTimeTarget.value = time

    this.settingsTarget.open = false

    this.setSchedule()
  }

  validateSchedule(event) {
    if (!this.hasScheduleToggleTarget) return true
    if (!this.scheduleToggleTarget.checked) return true

    if (!this.scheduleDateTarget.value || !this.scheduleTimeTarget.value) {
      event.preventDefault()

      this.settingsTarget.open = true

      this.scheduleMessageTarget.textContent = "Укажите дату и время"
      this.scheduleMessageTarget.hidden = false

      if (!this.scheduleDateTarget.value) {
        this.scheduleDateTarget.focus()
      } else {
        this.scheduleTimeTarget.focus()
      }

      return false
    }

    this.setSchedule()

    return true
  }

  selectFiles() {
    this.filesTarget.click()
  }

  filesChanged() {
    const incoming = Array.from(this.filesTarget.files)
    const next = [...this.selectedFiles]

    for (const file of incoming) {
      if (!next.some(item =>
        item.name === file.name &&
        item.size === file.size &&
        item.lastModified === file.lastModified
      )) {
        next.push(file)
      }
    }

    const remaining = this.existingImageTargets.filter(input => !input.checked).length
    const types = ["image/jpeg", "image/png", "image/webp"]

    if (next.length + remaining > this.maxImagesValue) {
      this.fileMessageTarget.textContent =
        `Можно прикрепить не больше ${this.maxImagesValue} изображений`
    } else if (next.some(file =>
      !types.includes(file.type) || file.size > 10 * 1024 * 1024
    )) {
      this.fileMessageTarget.textContent =
        "Выберите JPG, PNG или WEBP до 10 МБ"
    } else {
      this.selectedFiles = next
      this.fileMessageTarget.textContent = ""
    }

    this.syncFiles()
  }

  syncFiles() {
    const transfer = new DataTransfer()

    this.selectedFiles.forEach(file => transfer.items.add(file))
    this.filesTarget.files = transfer.files

    this.renderPreviews()
  }

  renderPreviews() {
    this.releasePreviews()
    this.filePreviewTarget.replaceChildren()

    this.selectedFiles.forEach((file, index) => {
      const item = document.createElement("div")
      item.className = "M_PostUploadPreview"

      const image = document.createElement("img")
      const url = URL.createObjectURL(file)

      this.previewUrls.push(url)

      image.src = url
      image.alt = file.name

      const remove = document.createElement("button")

      remove.type = "button"
      remove.className = "A_PostRemoveImage"
      remove.textContent = "×"

      remove.setAttribute("aria-label", `Удалить ${file.name}`)

      remove.addEventListener("click", () => {
        this.selectedFiles.splice(index, 1)
        this.fileMessageTarget.textContent = ""
        this.syncFiles()
      })

      item.append(image, remove)

      this.filePreviewTarget.append(item)
    })
  }

  releasePreviews() {
    this.previewUrls?.forEach(url => URL.revokeObjectURL(url))
    this.previewUrls = []
  }
}