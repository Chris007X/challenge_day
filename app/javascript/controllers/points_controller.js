import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static values = { value: Number }

  connect() {
    this.animate()
  }

  animate() {
    // Position randomly on screen
    const x = 20 + Math.random() * 60
    const y = 30 + Math.random() * 40
    this.element.style.left = `${x}%`
    this.element.style.top = `${y}%`
    this.element.textContent = `+${this.valueValue} pts`

    // Remove after animation completes
    setTimeout(() => {
      this.element.remove()
    }, 1500)
  }
}
