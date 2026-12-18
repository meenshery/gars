import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["filter"]

  toggle(event) {
    const filter = event.currentTarget

    if (filter.open) {
      this.filterTargets.forEach(other => {
        if (other !== filter && other.open) {
          this.closeFilter(other)
        }
      })
    }
  }

  update(event) {
    this.updateFilter(event.target.closest("details"))
  }

  updateFilter(filter) {
    const count = filter.querySelectorAll("input:checked").length
    const label = filter.querySelector("[data-filter-title]")
    const title = label.dataset.filterTitle

    label.textContent = count > 0 ? `${title} (${count})` : title
    filter.classList.toggle("is-selected", count > 0)
  }

  closeOutside(event) {
    this.filterTargets.forEach(filter => {
      if (filter.open && !filter.contains(event.target)) {
        this.closeFilter(filter)
      }
    })
  }

  close(event) {
    const filter = this.filterTargets.find(filter => filter.open)

    if (!filter) return

    event.preventDefault()
    this.closeFilter(filter)
    filter.querySelector("summary").focus()
  }

  closeFilter(filter) {
    filter.open = false
  }

  submit() {
    this.filterTargets.forEach(filter => {
      this.closeFilter(filter)
    })
  }

  reset() {
    this.filterTargets.forEach(filter => {
      this.closeFilter(filter)

      filter.querySelectorAll("input[type='checkbox']").forEach(input => {
        input.checked = input.defaultChecked
      })

      this.updateFilter(filter)
    })
  }
}