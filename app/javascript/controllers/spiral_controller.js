import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  connect() {
    this.canvas = this.element
    this.drawHomeSpiral()
  }

  drawHomeSpiral() {
    const canvas = this.canvas
    const ctx = canvas.getContext('2d')
    canvas.width = canvas.parentElement?.offsetWidth || window.innerWidth
    canvas.height = canvas.parentElement?.offsetHeight || window.innerHeight

    const w = canvas.width
    const h = canvas.height
    const cx = w / 2
    const cy = h / 2

    this.animateSpiral(ctx, cx, cy, w, h)
  }

  animateSpiral(ctx, cx, cy, w, h) {
    const PHI = 1.618033988749895
    const BASE = Math.min(w, h) * 0.015
    let r = BASE
    let ox = cx
    let oy = cy
    const dirs = [[1, 0], [0, 1], [-1, 0], [0, -1]]
    const arcs = []

    // Pre-calculate all arcs
    for (let i = 0; i < 28 && r < Math.max(w, h) * 1.5; i++) {
      const [dx, dy] = dirs[i % 4]
      arcs.push({ ox, oy, r, startAngle: i * Math.PI / 2, endAngle: (i + 1) * Math.PI / 2, progress: i / 28 })
      ox += dx * r
      oy += dy * r
      r *= PHI
    }

    // Animate progressively
    let drawn = 0
    const drawNext = () => {
      if (drawn >= arcs.length) return
      const arc = arcs[drawn]
      const alpha = 0.8 - arc.progress * 0.6

      ctx.beginPath()
      ctx.arc(arc.ox, arc.oy, arc.r, arc.startAngle, arc.endAngle)
      ctx.strokeStyle = `rgba(108, 99, 255, ${alpha})`
      ctx.lineWidth = 2 - arc.progress
      ctx.stroke()

      drawn++
      setTimeout(drawNext, 80)
    }

    drawNext()
  }
}
