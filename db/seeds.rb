# Snail-R Seeds
puts "Seeding Snail-R data..."

# 1. Categories
categories_data = [
  { name: "Santé & Sport",   slug: "health",    icon: "fa-solid fa-heart-pulse",    description: "Activité physique, bien-être corporel, nutrition" },
  { name: "Apprentissage",   slug: "learning",  icon: "fa-solid fa-graduation-cap", description: "Formation, compétences, développement intellectuel" },
  { name: "Créativité",      slug: "creative",  icon: "fa-solid fa-palette",        description: "Arts, musique, écriture, expression créative" },
  { name: "Carrière",        slug: "career",    icon: "fa-solid fa-briefcase",      description: "Développement professionnel, projets, business" },
  { name: "Relations",       slug: "social",    icon: "fa-solid fa-users",          description: "Famille, amis, networking, communication" },
  { name: "Finance",         slug: "finance",   icon: "fa-solid fa-coins",          description: "Budget, épargne, investissement, comptabilité" },
  { name: "Bien-être",       slug: "wellness",  icon: "fa-solid fa-spa",            description: "Méditation, mindfulness, santé mentale" },
  { name: "Aventure",        slug: "adventure", icon: "fa-solid fa-compass",        description: "Voyages, explorations, nouvelles expériences" }
]

categories_data.each do |data|
  Category.find_or_create_by!(slug: data[:slug]) do |cat|
    cat.name = data[:name]
    cat.icon = data[:icon]
    cat.description = data[:description]
  end
end
puts "  ✓ #{Category.count} catégories"

# 2. Badges
badges_data = [
  { name: "Premier Horizon",   icon: "🌅", condition_type: "goals_created",   condition_value: 1,    description: "Créez votre premier objectif" },
  { name: "Architecte",        icon: "🏗️", condition_type: "goals_created",   condition_value: 5,    description: "Créez 5 objectifs" },
  { name: "Franchisseur",      icon: "🚀", condition_type: "steps_completed", condition_value: 10,   description: "Complétez 10 étapes" },
  { name: "Centurion",         icon: "💯", condition_type: "points_earned",   condition_value: 100,  description: "Atteignez 100 points" },
  { name: "Mille et un",       icon: "✨", condition_type: "points_earned",   condition_value: 1000, description: "Atteignez 1000 points" },
  { name: "Questionnaire",     icon: "🧠", condition_type: "quizzes_correct", condition_value: 5,    description: "Réussissez 5 quiz" },
  { name: "Spiral Master",     icon: "🌀", condition_type: "goals_completed", condition_value: 3,    description: "Complétez 3 objectifs" },
  { name: "Persévérant",       icon: "🔥", condition_type: "goals_completed", condition_value: 1,    description: "Complétez votre premier objectif" }
]

badges_data.each do |data|
  Badge.find_or_create_by!(name: data[:name]) do |badge|
    badge.icon = data[:icon]
    badge.condition_type = data[:condition_type]
    badge.condition_value = data[:condition_value]
    badge.description = data[:description]
  end
end
puts "  ✓ #{Badge.count} badges"

# 3. Brands and offers
if Rails.env.development?
  brands_data = [
    {
      name: "Decathlon",
      description: "Leader du sport accessible à tous",
      offers: [
        { title: "10% sur les chaussures de running", description: "Offre exclusive pour les coureurs en progression", points_required: 200, category_slug: "health" },
        { title: "Barre d'énergie offerte", description: "Profitez d'une barre protéinée gratuite pour votre entraînement", points_required: 50, category_slug: "health" }
      ]
    },
    {
      name: "Fnac",
      description: "Culture, loisirs et technologie",
      offers: [
        { title: "-15% sur les livres de développement", description: "Nourrissez votre soif d'apprendre avec une réduction exclusive", points_required: 150, category_slug: "learning" }
      ]
    }
  ]

  brands_data.each do |bdata|
    brand = Brand.find_or_create_by!(name: bdata[:name]) do |b|
      b.description = bdata[:description]
    end
    bdata[:offers].each do |odata|
      cat = Category.find_by(slug: odata[:category_slug])
      BrandOffer.find_or_create_by!(title: odata[:title], brand: brand) do |offer|
        offer.description = odata[:description]
        offer.points_required = odata[:points_required]
        offer[:category_ids] = cat ? [cat.id] : []
        offer.active = true
      end
    end
  end
  puts "  ✓ #{Brand.count} marques, #{BrandOffer.count} offres"

  # 4. Daily challenges for today and tomorrow
  [Date.current, Date.tomorrow].each do |date|
    next if DailyChallenge.where(challenge_date: date).count >= 3

    challenges = [
      { title: "Méditation de 10 minutes", description: "Prenez 10 minutes pour méditer et clarifier vos pensées.", difficulty: 1, points_value: 20, category_slug: "wellness" },
      { title: "Promenade de 20 minutes", description: "Sortez marcher 20 minutes pour vous ressourcer.", difficulty: 1, points_value: 20, category_slug: "health" },
      { title: "Apprendre quelque chose de nouveau", description: "Consacrez 30 minutes à apprendre quelque chose d'intéressant.", difficulty: 2, points_value: 30, category_slug: "learning" }
    ]

    challenges.each do |ch|
      cat = Category.find_by(slug: ch.delete(:category_slug))
      DailyChallenge.find_or_create_by!(title: ch[:title], challenge_date: date) do |dc|
        dc.description = ch[:description]
        dc.difficulty = ch[:difficulty]
        dc.points_value = ch[:points_value]
        dc.category = cat
      end
    end
  end
  puts "  ✓ #{DailyChallenge.count} défis quotidiens"

  # 5. Test user
  user = User.find_or_create_by!(email: "test@snailr.app") do |u|
    u.password = "password123"
    u.password_confirmation = "password123"
  end
  puts "  ✓ User test: test@snailr.app / password123"

  # Sample goal for test user
  if user.goals.empty?
    cat = Category.find_by(slug: "health")
    goal = user.goals.create!(
      title: "Courir mon premier 5km",
      description: "Je veux me lancer dans la course à pied et terminer un 5km sans m'arrêter.",
      goal_type: :challenge,
      term: :medium,
      category: cat,
      target_date: 6.weeks.from_now
    )

    [
      { title: "S'équiper correctement", description: "Acheter des chaussures de running adaptées et une tenue confortable.", difficulty: 1, time_required: 60, points_value: 15, position: 1 },
      { title: "Premier footing de 15 minutes", description: "Commencer par une séance douce, alterner marche et course.", difficulty: 2, time_required: 20, points_value: 25, position: 2 },
      { title: "Courir 20 minutes sans s'arrêter", description: "Progresser jusqu'à maintenir une allure régulière pendant 20 min.", difficulty: 3, time_required: 25, points_value: 35, position: 3 },
      { title: "Première sortie de 30 minutes", description: "Allonger la durée jusqu'à 30 minutes continues.", difficulty: 3, time_required: 35, points_value: 45, position: 4 },
      { title: "Courir le 5km complet", description: "Terminer les 5km en continu. Félicitez-vous !", difficulty: 4, time_required: 40, points_value: 80, position: 5 }
    ].each { |s| goal.steps.create!(s) }

    PointsService.award_for_goal_creation(user, goal)
    puts "  ✓ Exemple d'objectif créé pour le user test"
  end
end

puts "\n✅ Seeds terminées !"
