import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = [ "bar", "label", "stopping" ]
  static values = {
    url: String,
    percent: { type: Number, default: 0 },
    interval: { type: Number, default: 2000 }
  }

  connect() {
    this.apply({ percent: this.percentValue, stop_requested: this.hasStoppingTarget && !this.stoppingTarget.classList.contains("is-hidden") })
    this.timer = setInterval(() => this.refresh(), this.intervalValue)
  }

  disconnect() {
    if (this.timer) clearInterval(this.timer)
  }

  async refresh() {
    try {
      const response = await fetch(this.urlValue, {
        headers: { Accept: "application/json" }
      })

      if (!response.ok) {
        this.disconnect()
        return
      }

      const data = await response.json()
      if (data.missing) {
        this.disconnect()
        return
      }

      this.apply(data)

      if (data.percent === 100) this.disconnect()
    } catch (_error) {
      this.disconnect()
    }
  }

  apply(data) {
    const percent = Number.isFinite(data.percent) ? data.percent : 0

    if (this.hasBarTarget) this.barTarget.style.width = `${percent}%`
    if (this.hasLabelTarget) this.labelTarget.textContent = `${percent}%`

    if (this.hasStoppingTarget) {
      this.stoppingTarget.classList.toggle("is-hidden", !data.stop_requested)
    }
  }
}
