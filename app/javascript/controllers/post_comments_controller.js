import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["frame", "button"]

  static values = {
    postId: Number
  }

  toggle(event) {
    if (event.ctrlKey || event.metaKey ||
        event.shiftKey || event.altKey) return

    event.preventDefault()

    const opening = this.frameTarget.hidden

    this.frameTarget.hidden = !opening

    this.buttonTarget.setAttribute(
      "aria-expanded",
      String(opening)
    )

    if (opening && !this.frameTarget.hasAttribute("src")) {
      this.frameTarget.setAttribute(
        "src",
        this.frameTarget.dataset.commentsUrl
      )
    }

    this.element.querySelectorAll(
      ".C_Post > .W_ReactionsToPost form input[name='open_post']"
    ).forEach(input => {
      input.value = opening ? String(this.postIdValue) : ""
    })
  }
}