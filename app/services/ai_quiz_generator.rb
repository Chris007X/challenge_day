class AiQuizGenerator
  SYSTEM_PROMPT = <<~PROMPT.freeze
    Tu es un générateur de quiz pour une app de coaching. JSON uniquement, sans markdown.
  PROMPT

  def initialize(context_title, context_description = nil)
    @title = context_title
    @description = context_description
  end

  def call
    response = client.chat(
      parameters: {
        model: ENV.fetch("OPENAI_MODEL", "gpt-4o-mini"),
        messages: [
          { role: "system", content: SYSTEM_PROMPT },
          { role: "user", content: build_prompt }
        ],
        max_tokens: 800,
        response_format: { type: "json_object" }
      }
    )

    content = response.dig("choices", 0, "message", "content")
    parsed = JSON.parse(content)
    questions = parsed["questions"] || parsed

    { questions: normalize_questions(questions) }
  rescue => e
    Rails.logger.error("AiQuizGenerator error: #{e.message}")
    { questions: fallback_questions }
  end

  private

  def build_prompt
    <<~PROMPT
      Génère 2 questions à choix multiple pour aider cette personne à réfléchir à son objectif:
      Objectif: "#{@title}"
      #{@description ? "Contexte: #{@description}" : ""}

      Retourne un objet JSON:
      {
        "questions": [
          {
            "question": "texte de la question",
            "options": ["A) ...", "B) ...", "C) ...", "D) ..."],
            "correct_answer": "A",
            "points_value": 15
          }
        ]
      }

      Règles:
      - Une question sur la motivation, une sur les obstacles
      - Questions réflexives et actionnables, pas de trivia
      - correct_answer est la lettre (A, B, C ou D)
    PROMPT
  end

  def normalize_questions(questions)
    Array(questions).first(2).map do |q|
      {
        question: q["question"].to_s,
        options: Array(q["options"]).first(4),
        correct_answer: q["correct_answer"].to_s.upcase.first,
        points_value: q["points_value"].to_i.clamp(5, 30)
      }
    end
  end

  def fallback_questions
    [
      {
        question: "Quelle est votre principale motivation pour atteindre cet objectif?",
        options: [ "A) Développement personnel", "B) Reconnaissance sociale", "C) Obligation externe", "D) Curiosité" ],
        correct_answer: "A",
        points_value: 15
      },
      {
        question: "Quel est le principal obstacle à votre progression?",
        options: [ "A) Manque de temps", "B) Manque de ressources", "C) Manque de motivation", "D) Manque de connaissances" ],
        correct_answer: "A",
        points_value: 15
      }
    ]
  end

  def client
    @client ||= OpenAI::Client.new(access_token: ENV.fetch("OPENAI_API_KEY"))
  end
end
