class GenerateDailyChallengesJob < ApplicationJob
  queue_as :default

  CHALLENGE_TEMPLATES = [
    { title: "Méditation de 10 minutes", description: "Prenez 10 minutes pour méditer et clarifier vos pensées.", difficulty: 1, points_value: 20 },
    { title: "Promenade de 20 minutes", description: "Sortez marcher 20 minutes pour vous ressourcer.", difficulty: 1, points_value: 20 },
    { title: "Écrire 3 gratitudes", description: "Notez 3 choses pour lesquelles vous êtes reconnaissant aujourd'hui.", difficulty: 1, points_value: 15 },
    { title: "Apprendre quelque chose de nouveau", description: "Consacrez 30 minutes à apprendre quelque chose d'intéressant.", difficulty: 2, points_value: 30 },
    { title: "Ranger un espace", description: "Choisissez un espace et rangez-le complètement.", difficulty: 2, points_value: 25 },
    { title: "Appeler un proche", description: "Prenez des nouvelles d'une personne importante pour vous.", difficulty: 1, points_value: 20 },
    { title: "Cuisiner un repas sain", description: "Préparez un repas nutritif et équilibré.", difficulty: 2, points_value: 25 },
    { title: "Exercice de 30 minutes", description: "Faites 30 minutes d'exercice physique.", difficulty: 3, points_value: 40 },
    { title: "Lire pendant 20 minutes", description: "Lisez un livre ou un article enrichissant.", difficulty: 1, points_value: 20 },
    { title: "Désencombrer vos notifications", description: "Désactivez les notifications non essentielles sur votre téléphone.", difficulty: 2, points_value: 30 }
  ].freeze

  def perform
    tomorrow = Date.tomorrow
    return if DailyChallenge.where(challenge_date: tomorrow).count >= 3

    categories = Category.all.to_a
    selected = CHALLENGE_TEMPLATES.sample(3)

    selected.each do |template|
      DailyChallenge.find_or_create_by!(
        title: template[:title],
        challenge_date: tomorrow
      ) do |dc|
        dc.description = template[:description]
        dc.difficulty = template[:difficulty]
        dc.points_value = template[:points_value]
        dc.category = categories.sample
      end
    end
  end
end
