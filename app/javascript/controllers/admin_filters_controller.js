import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["filter"]

  toggle(event) {
    const filter = event.currentTarget

    if (!filter.open) return

    this.filterTargets.forEach(other => {
      if (other !== filter) {
        other.open = false
      }
    })
  }

  search(event) {
    const query = event.target.value
      .trim()
      .toLocaleLowerCase("ru")

    const filter = event.target.closest("details")

    filter.querySelectorAll("[data-admin-filter-option]").forEach(option => {
      option.hidden =
        option.dataset.adminFilterAll !== "true" &&
        !option.dataset.adminFilterOption.includes(query)
    })
  }

  closeOutside(event) {
    this.filterTargets.forEach(filter => {
      if (!filter.contains(event.target)) {
        filter.open = false
      }
    })
  }

  close(event) {
    const filter = this.filterTargets.find(item => item.open)

    if (!filter) return

    event.preventDefault()

    filter.open = false
    filter.querySelector("summary").focus()
  }

  closeAll() {
    this.filterTargets.forEach(filter => {
      filter.open = false

      filter.querySelectorAll("input[type=radio]").forEach(input => {
        input.checked = input.defaultChecked
      })

      const search = filter.querySelector("input[type=search]")

      if (search) {
        search.value = ""
      }

      filter.querySelectorAll("[data-admin-filter-option]").forEach(option => {
        option.hidden = false
      })
    })
  }
}