import { Controller } from "@hotwired/stimulus"

const LONG_PRESS_DURATION = 600 // ms

export default class extends Controller {
  static targets = ["details", "subStepForm"]
  static values = {
    completeUrl: String,
    stepId: Number
  }

  connect() {
    this.pressTimer = null
    this.isCompleting = false
  }

  expand(event) {
    // Don't expand if clicking a button
    if (event.target.closest('button, a, form')) return
    if (this.isCompleting) return

    const details = this.detailsTarget
    const expanded = details.classList.toggle('expanded')
    details.style.display = expanded ? 'block' : 'none'
  }

  startPress(event) {
    this.isLongPress = false
    this.pressTimer = setTimeout(() => {
      this.isLongPress = true
      this.completeStep()
    }, LONG_PRESS_DURATION)

    this.element.classList.add('step-brick--pressing')
  }

  endPress(event) {
    clearTimeout(this.pressTimer)
    this.pressTimer = null
    this.element.classList.remove('step-brick--pressing')
  }

  cancelPress() {
    clearTimeout(this.pressTimer)
    this.pressTimer = null
    this.element.classList.remove('step-brick--pressing')
  }

  toggleSubStepForm(event) {
    event.stopPropagation()
    if (!this.hasSubStepFormTarget) return
    const form = this.subStepFormTarget
    const visible = form.style.display !== 'none'
    form.style.display = visible ? 'none' : 'block'
  }

  async completeStep() {
    if (this.isCompleting) return
    if (this.element.classList.contains('step-brick--completed')) return

    this.isCompleting = true
    this.element.classList.add('step-brick--completing')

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
      console.error('Error completing step:', e)
    } finally {
      this.isCompleting = false
      this.element.classList.remove('step-brick--completing')
    }
  }
}
