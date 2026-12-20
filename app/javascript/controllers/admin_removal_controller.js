import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["toast", "message", "seconds"]

  connect() {
    this.pending = null
    this.submitting = null
    this.anchor = null
    this.panel = null
  }

  disconnect() {
    this.cancelPending()
  }

  open(event) {
    if (this.pending || this.submitting) {
      event.preventDefault()

      if (this.pending) {
        this.toastTarget.hidden = false
      }

      return
    }

    this.anchor = event.currentTarget
  }

  popoverChanged(event) {
    if (event.newState === "open") {
      this.panel = event.target
      this.reposition()
    } else if (this.panel === event.target) {
      this.panel = null
    }
  }

  reposition() {
    const panel = this.panel

    if (!panel?.matches(":popover-open") || !this.anchor) return

    const rect = this.anchor.getBoundingClientRect()
    const width = document.documentElement.clientWidth
    const height = document.documentElement.clientHeight

    const gap = 20
    const padding = 12

    const panelWidth = panel.offsetWidth
    const panelHeight = panel.offsetHeight

    let x = rect.right + gap
    let y = rect.top

    if (x + panelWidth > width - padding) {
      x = rect.left - panelWidth - gap

      if (x < padding) {
        x = Math.max(padding, (width - panelWidth) / 2)
        y = rect.bottom + gap

        if (y + panelHeight > height - padding) {
          y = rect.top - panelHeight - gap
        }
      }
    }

    if (y + panelHeight > height - padding) {
      y = rect.bottom - panelHeight
    }

    x = Math.max(
      padding,
      Math.min(x, width - panelWidth - padding)
    )

    y = Math.max(
      padding,
      Math.min(y, height - panelHeight - padding)
    )

    panel.style.left = `${x}px`
    panel.style.top = `${y}px`
  }

  clearValidity(event) {
    event.target.setCustomValidity("")
  }

  schedule(event) {
    const form = event.target

    if (this.submitting?.form === form) return

    event.preventDefault()

    if (this.pending || this.submitting) {
      if (this.pending) {
        this.toastTarget.hidden = false
      }

      return
    }

    const comment = form.querySelector("[name=moderation_comment]")

    if (
      comment &&
      !form.querySelector("[name=reason]:checked") &&
      !comment.value.trim()
    ) {
      comment.setCustomValidity(
        "Выберите причину удаления или напишите комментарий"
      )

      comment.reportValidity()
      comment.setCustomValidity("")

      return
    }

    const row = form.closest("[data-admin-removal-row]")

    if (!row) return

    const panel = form.closest("[popover]")

    if (panel?.matches(":popover-open")) {
      panel.hidePopover()
    }

    this.pending = {
      form,
      row,
      anchor: this.anchor,
      deadline: Date.now() + 3000
    }

    row.hidden = true

    this.messageTarget.textContent =
      form.dataset.adminRemovalLabel

    this.secondsTarget.textContent = "3"
    this.toastTarget.hidden = false

    this.toastTarget
      .querySelector("[data-action='admin-removal#undo']")
      .focus()

    this.interval = setInterval(() => this.tick(), 100)
    this.timer = setTimeout(() => this.commit(), 3000)
  }

  tick() {
    if (!this.pending) return

    this.secondsTarget.textContent = String(
      Math.max(
        1,
        Math.ceil((this.pending.deadline - Date.now()) / 1000)
      )
    )
  }

  dismiss() {
    this.toastTarget.hidden = true
  }

  undo() {
    if (!this.pending) return

    const anchor = this.pending.anchor

    this.cancelPending()
    anchor?.focus()
  }

  cancelPending() {
    clearTimeout(this.timer)
    clearInterval(this.interval)

    if (this.pending) {
      this.pending.row.hidden = false
      this.pending.form.reset()
      this.pending = null
    }

    if (this.hasToastTarget) {
      this.toastTarget.hidden = true
    }
  }

  commit() {
    if (!this.pending) return

    clearTimeout(this.timer)
    clearInterval(this.interval)

    this.submitting = this.pending
    this.pending = null

    this.toastTarget.hidden = true

    const { form } = this.submitting

    if (form.isConnected) {
      form.requestSubmit()
    } else {
      this.submitting = null
    }
  }

  submissionEnded(event) {
    if (!this.submitting || event.target !== this.submitting.form) return

    this.submitting.row.hidden = false
    this.submitting = null
  }

  reset() {
    this.cancelPending()

    if (this.submitting) {
      this.submitting.row.hidden = false
      this.submitting = null
    }

    if (this.panel?.matches(":popover-open")) {
      this.panel.hidePopover()
    }

    this.panel = null
    this.anchor = null
  }
}