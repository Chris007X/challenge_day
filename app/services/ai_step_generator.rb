class AiStepGenerator
  SYSTEM_PROMPT = <<~PROMPT.freeze
    You are a goal coaching assistant that creates actionable 5-step journeys.
    Always respond with valid JSON only, no markdown, no explanation.
  PROMPT

  def initialize(goal)
    @goal = goal
  end

  def call
    prompt = build_prompt
    response = client.chat(
      parameters: {
        model: ENV.fetch("OPENAI_MODEL", "gpt-4o-mini"),
        messages: [
          { role: "system", content: SYSTEM_PROMPT },
          { role: "user", content: prompt }
        ],
        max_tokens: 1200,
        response_format: { type: "json_object" }
      }
    )

    content = response.dig("choices", 0, "message", "content")
    parsed = JSON.parse(content)
    steps = parsed["steps"] || parsed

    { steps: normalize_steps(steps) }
  rescue => e
    Rails.logger.error("AiStepGenerator error: #{e.message}")
    { steps: fallback_steps }
  end

  private

  def build_prompt
    time_note = @goal.short? && @goal.time_available ? "Temps disponible aujourd'hui: #{@goal.time_available} minutes." : ""
    mood_note = @goal.mood ? "Humeur de l'utilisateur: #{@goal.mood}." : ""

    <<~PROMPT
      Crée exactement 5 étapes pour cet objectif:
      Titre: "#{@goal.title}"
      Description: "#{@goal.description}"
      Terme: #{@goal.term} (short = aujourd'hui, medium = cette semaine/ce mois, long = projet long terme)
      #{time_note}
      #{mood_note}
      Catégorie: #{@goal.category&.name || "Général"}

      Retourne un objet JSON avec une clé "steps" contenant exactement 5 objets:
      {
        "steps": [
          {
            "title": "titre court et actionnable",
            "description": "2-3 phrases avec des actions concrètes",
            "difficulty": <entier 1-5>,
            "time_required": <entier en minutes>,
            "points_value": <entier 10-100 selon la difficulté>
          }
        ]
      }

      Règles:
      - Les étapes doivent être ordonnées logiquement du début à la fin
      - difficulty 1 = trivial, 5 = effort d'expert
      - time_required doit être réaliste
      - Réponds UNIQUEMENT avec le JSON
    PROMPT
  end

  def normalize_steps(steps)
    steps.first(5).map.with_index(1) do |s, i|
      {
        title: s["title"].to_s.truncate(150),
        description: s["description"].to_s,
        difficulty: s["difficulty"].to_i.clamp(1, 5),
        time_required: s["time_required"].to_i,
        points_value: s["points_value"].to_i.clamp(10, 100),
        progress_weight: 1.0,
        position: i
      }
    end
  end

  def fallback_steps
    [
      { title: "Définir l'objectif", description: "Clarifiez exactement ce que vous voulez accomplir.", difficulty: 1, time_required: 15, points_value: 10, progress_weight: 1.0, position: 1 },
      { title: "Rechercher et planifier", description: "Recueillez les informations nécessaires et établissez un plan.", difficulty: 2, time_required: 30, points_value: 20, progress_weight: 1.0, position: 2 },
      { title: "Commencer l'action", description: "Lancez-vous sur la première action concrète.", difficulty: 3, time_required: 45, points_value: 30, progress_weight: 1.0, position: 3 },
      { title: "Avancer et ajuster", description: "Continuez en ajustant selon les obstacles rencontrés.", difficulty: 3, time_required: 60, points_value: 40, progress_weight: 1.0, position: 4 },
      { title: "Finaliser et célébrer", description: "Terminez et prenez le temps de célébrer votre accomplissement.", difficulty: 2, time_required: 20, points_value: 50, progress_weight: 1.0, position: 5 }
    ]
  end

  def client
    @client ||= OpenAI::Client.new(access_token: ENV.fetch("OPENAI_API_KEY"))
  end
end
