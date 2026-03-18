import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["screen", "goalInput", "spiralCanvas", "stepsContainer",
                    "pulsingDot", "tagline", "startBtn", "continueToQuiz",
                    "quizContainer", "quizScore", "scorePts",
                    "anchorForm", "anchorLoading", "emailInput", "passwordInput",
                    "passwordConfirmInput", "createBtn"]
  static values = {
    token: String,
    sessionId: String,
    currentScreen: { type: Number, default: 1 },
    pendingPoints: { type: Number, default: 0 }
  }

  connect() {
    this.quizIndex = 0
    this.quizQuestions = []
    this.accumulatedPoints = 0
    this.startSpiralAnimation()
  }

  startSpiralAnimation() {
    if (!this.hasSpiralCanvasTarget) return
    const canvas = this.spiralCanvasTarget
    this.drawSpiral(canvas, false)
  }

  goToScreen2() {
    this.transitionTo(2)
    // Animate canvas to dimmed background
    if (this.hasSpiralCanvasTarget) {
      this.spiralCanvasTarget.classList.add('visible')
    }
    // Focus input
    setTimeout(() => {
      if (this.hasGoalInputTarget) this.goalInputTarget.focus()
    }, 600)
  }

  async submitGoal() {
    const raw = this.goalInputTarget?.value?.trim()
    if (!raw) {
      this.goalInputTarget?.classList.add('shake')
      return
    }

    // Create session if not already done
    if (!this.tokenValue) {
      const res = await fetch('/onboarding_sessions', {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          'X-CSRF-Token': document.querySelector('meta[name="csrf-token"]').content
        }
      })
      const data = await res.json()
      this.tokenValue = data.token
      this.sessionIdValue = data.id
    }

    this.transitionTo(3)
    this.advanceSession(raw)
  }

  async advanceSession(rawGoal) {
    try {
      const body = { raw_goal: rawGoal }
      const res = await fetch(`/onboarding_sessions/${this.tokenValue}/advance`, {
        method: 'PATCH',
        headers: {
          'Content-Type': 'application/json',
          'X-CSRF-Token': document.querySelector('meta[name="csrf-token"]').content
        },
        body: JSON.stringify(body)
      })
      const data = await res.json()

      if (data.generated_steps?.length) {
        this.displaySteps(data.generated_steps)
      }

      if (data.quiz_questions?.length) {
        this.quizQuestions = data.quiz_questions
      }
    } catch (e) {
      console.error('Error advancing session:', e)
      this.displayFallbackSteps()
    }
  }

  displaySteps(steps) {
    if (!this.hasStepsContainerTarget) return
    const container = this.stepsContainerTarget

    container.innerHTML = '<div class="spiral-steps-list"></div>'
    const list = container.querySelector('.spiral-steps-list')

    steps.forEach((step, i) => {
      const item = document.createElement('div')
      item.className = 'spiral-step-item'
      item.innerHTML = `
        <div class="step-num">${i + 1}</div>
        <div class="step-info">
          <div class="step-title">${step.title || step["title"]}</div>
          <div class="step-meta">${step.time_required || step["time_required"] || 30} min · ${step.difficulty || step["difficulty"] || 1}/5 difficulté · ${step.points_value || step["points_value"] || 20} pts</div>
        </div>
      `
      list.appendChild(item)

      // Staggered appearance
      setTimeout(() => item.classList.add('visible'), 100 + i * 400)
    })

    // Show continue button
    setTimeout(() => {
      if (this.hasContinueToQuizTarget) {
        this.continueToQuizTarget.style.display = 'block'
      }
    }, 100 + steps.length * 400 + 300)

    // Draw enhanced spiral
    if (this.hasSpiralCanvasTarget) {
      this.drawSpiral(this.spiralCanvasTarget, true)
    }
  }

  displayFallbackSteps() {
    const fallback = [
      { title: "Définir l'objectif clairement", time_required: 15, difficulty: 1, points_value: 10 },
      { title: "Rechercher et planifier", time_required: 30, difficulty: 2, points_value: 20 },
      { title: "Passer à l'action", time_required: 45, difficulty: 3, points_value: 30 },
      { title: "Avancer et ajuster", time_required: 60, difficulty: 3, points_value: 40 },
      { title: "Finaliser et célébrer", time_required: 20, difficulty: 2, points_value: 50 }
    ]
    this.displaySteps(fallback)
  }

  async goToScreen4() {
    this.transitionTo(4)

    // Fetch quiz if not already loaded
    if (!this.quizQuestions.length) {
      await this.fetchQuiz()
    }

    this.showQuizQuestion(0)
  }

  async fetchQuiz() {
    try {
      const res = await fetch(`/onboarding_sessions/${this.tokenValue}/advance`, {
        method: 'PATCH',
        headers: {
          'Content-Type': 'application/json',
          'X-CSRF-Token': document.querySelector('meta[name="csrf-token"]').content
        },
        body: JSON.stringify({})
      })
      const data = await res.json()
      if (data.quiz_questions?.length) {
        this.quizQuestions = data.quiz_questions
      }
    } catch (e) {
      console.error('Error fetching quiz:', e)
      this.quizQuestions = [
        {
          question: "Quelle est votre principale motivation pour cet objectif ?",
          options: ["A) Développement personnel", "B) Reconnaissance", "C) Obligation", "D) Curiosité"],
          correct_answer: "A",
          points_value: 15
        }
      ]
    }
  }

  showQuizQuestion(index) {
    if (!this.hasQuizContainerTarget) return
    if (index >= this.quizQuestions.length) {
      this.showQuizScore()
      return
    }

    const q = this.quizQuestions[index]
    const container = this.quizContainerTarget
    container.innerHTML = `
      <div class="quiz-question-card" data-quiz-index="${index}">
        <p class="quiz-question-text">${q.question}</p>
        <div class="quiz-options">
          ${q.options.map((opt, i) => `
            <button class="quiz-option-btn" data-answer="${['A','B','C','D'][i]}" data-correct="${q.correct_answer}" data-points="${q.points_value}">
              ${opt}
            </button>
          `).join('')}
        </div>
        <div class="quiz-feedback" style="display:none"></div>
      </div>
    `

    container.querySelectorAll('.quiz-option-btn').forEach(btn => {
      btn.addEventListener('click', (e) => this.handleQuizAnswer(e, index))
    })
  }

  handleQuizAnswer(e, index) {
    const btn = e.currentTarget
    const card = btn.closest('.quiz-question-card')
    const correct = btn.dataset.correct
    const answer = btn.dataset.answer
    const points = parseInt(btn.dataset.points)

    card.querySelectorAll('.quiz-option-btn').forEach(b => b.disabled = true)

    const feedback = card.querySelector('.quiz-feedback')
    feedback.style.display = 'block'

    if (answer === correct) {
      btn.classList.add('correct')
      this.accumulatedPoints += points
      feedback.className = 'quiz-feedback correct'
      feedback.innerHTML = `<i class="fa-solid fa-check me-2"></i>Bonne réponse ! +${points} pts`
    } else {
      btn.classList.add('wrong')
      card.querySelector(`[data-answer="${correct}"]`)?.classList.add('correct')
      feedback.className = 'quiz-feedback wrong'
      feedback.innerHTML = `<i class="fa-solid fa-xmark me-2"></i>La bonne réponse était : ${correct}`
    }

    // Move to next question after delay
    setTimeout(() => this.showQuizQuestion(index + 1), 2000)
  }

  showQuizScore() {
    if (this.hasQuizContainerTarget) {
      this.quizContainerTarget.style.display = 'none'
    }
    if (this.hasQuizScoreTarget) {
      this.quizScoreTarget.style.display = 'block'
      if (this.hasScorePtsTarget) {
        this.scorePtsTarget.textContent = `+${this.accumulatedPoints} pts`
      }
    }
    this.pendingPointsValue = this.accumulatedPoints
  }

  goToScreen5() {
    this.transitionTo(5)
    setTimeout(() => {
      if (this.hasEmailInputTarget) this.emailInputTarget.focus()
    }, 600)
  }

  async createAccount() {
    const email = this.emailInputTarget?.value?.trim()
    const password = this.passwordInputTarget?.value
    const passwordConfirm = this.passwordConfirmInputTarget?.value

    if (!email || !password) {
      this.showAnchorError("Veuillez remplir tous les champs.")
      return
    }

    if (password !== passwordConfirm) {
      this.showAnchorError("Les mots de passe ne correspondent pas.")
      return
    }

    // Show loading
    if (this.hasAnchorFormTarget) this.anchorFormTarget.style.display = 'none'
    if (this.hasAnchorLoadingTarget) this.anchorLoadingTarget.style.display = 'flex'

    try {
      const res = await fetch(`/onboarding_sessions/${this.tokenValue}/complete`, {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          'X-CSRF-Token': document.querySelector('meta[name="csrf-token"]').content
        },
        body: JSON.stringify({ email, password, password_confirmation: passwordConfirm })
      })

      if (res.redirected) {
        window.location.href = res.url
      } else if (res.ok) {
        window.location.href = '/today'
      } else {
        const data = await res.json()
        this.showAnchorError(data.errors?.join(', ') || "Erreur lors de la création du compte.")
        if (this.hasAnchorFormTarget) this.anchorFormTarget.style.display = 'block'
        if (this.hasAnchorLoadingTarget) this.anchorLoadingTarget.style.display = 'none'
      }
    } catch (e) {
      this.showAnchorError("Erreur réseau. Veuillez réessayer.")
      if (this.hasAnchorFormTarget) this.anchorFormTarget.style.display = 'block'
      if (this.hasAnchorLoadingTarget) this.anchorLoadingTarget.style.display = 'none'
    }
  }

  showAnchorError(msg) {
    const errDiv = document.getElementById('anchor-errors')
    if (errDiv) {
      errDiv.textContent = msg
      errDiv.style.display = 'block'
    }
  }

  transitionTo(screenNum) {
    this.screenTargets.forEach(screen => {
      screen.classList.toggle('active', parseInt(screen.dataset.screen) === screenNum)
    })
    this.currentScreenValue = screenNum
  }

  // Fibonacci spiral drawing using Canvas 2D
  drawSpiral(canvas, bright = false) {
    const ctx = canvas.getContext('2d')
    const w = canvas.width = window.innerWidth
    const h = canvas.height = window.innerHeight
    const cx = w / 2
    const cy = h / 2

    ctx.clearRect(0, 0, w, h)

    const PHI = 1.618033988749895
    const BASE = Math.min(w, h) * 0.02
    let r = BASE
    let ox = cx
    let oy = cy

    const dirs = [[1, 0], [0, 1], [-1, 0], [0, -1]]
    const turns = 6

    for (let i = 0; i < turns * 4 && r < Math.max(w, h); i++) {
      const [dx, dy] = dirs[i % 4]
      const startAngle = (i * Math.PI / 2)
      const endAngle = startAngle + Math.PI / 2
      const progress = i / (turns * 4)
      const alpha = bright ? 0.6 - progress * 0.3 : 0.3 - progress * 0.15

      ctx.beginPath()
      ctx.arc(ox, oy, r, startAngle, endAngle)
      ctx.strokeStyle = `rgba(108, 99, 255, ${alpha})`
      ctx.lineWidth = bright ? 2 : 1
      ctx.stroke()

      ox += dx * r
      oy += dy * r
      r *= PHI
    }

    canvas.classList.add('visible')
  }
}
