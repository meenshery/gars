import { Controller } from "@hotwired/stimulus"

import {
  initializeLogoCoverRotation
} from "controllers/logo_cover_rotation"

export default class extends Controller {
  static values = {
    covers: Array
  }

  connect() {
    this.stopRotation = initializeLogoCoverRotation(
      this.element,
      this.coversValue
    )
  }

  disconnect() {
    this.stopRotation?.()
  }
}