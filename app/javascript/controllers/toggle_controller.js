import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["content", "trigger"]

  toggle() {
    const content = this.contentTarget
    const visible = content.style.display !== 'none'
    content.style.display = visible ? 'none' : 'block'
  }
}
