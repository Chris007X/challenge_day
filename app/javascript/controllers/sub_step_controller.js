import { Controller } from "@hotwired/stimulus"

const LONG_PRESS_DURATION = 600

export default class extends Controller {
  static values = { completeUrl: String }

  connect() {
    this.pressTimer = null
  }

  startPress() {
    this.pressTimer = setTimeout(() => {
      this.completeSubStep()
    }, LONG_PRESS_DURATION)
  }

  endPress() {
    clearTimeout(this.pressTimer)
  }

  cancelPress() {
    clearTimeout(this.pressTimer)
  }

  toggle() {
    // Click-only expands parent step, not needed for sub-step
  }

  async completeSubStep() {
    if (this.element.classList.contains('sub-step--completed')) return

    try {
      const response = await fetch(this.completeUrlValue, {
        method: 'PATCH',
        headers: {
          'Accept': 'text/vnd.turbo-stream.html',
          'X-CSRF-Token': document.querySelector('meta[name="csrf-token"]').content
        }
      })
      if (response.ok) {
        const html = await response.text()
        Turbo.renderStreamMessage(html)
      }
    } catch (e) {
      console.error('Error completing sub-step:', e)
    }
  }
}
