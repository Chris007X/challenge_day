class PointsService
  def self.award_for_goal_creation(user, goal)
    award(user, 10, reason: "Création d'un objectif", pointable: goal)
  end

  def self.award_for_step_creation(user, step)
    award(user, 5, reason: "Création d'une étape", pointable: step)
  end

  def self.award_for_step_completion(user, step)
    points = step.points_for_completion
    award(user, points, reason: "Étape complétée: #{step.title}", pointable: step)
  end

  def self.award_for_sub_step_completion(user, sub_step)
    points = sub_step.points_for_completion
    award(user, points, reason: "Sous-étape complétée: #{sub_step.title}", pointable: sub_step)
  end

  def self.award_for_quiz_correct(user, quiz)
    award(user, quiz.points_value, reason: "Quiz réussi", pointable: quiz)
  end

  def self.award_for_daily_challenge(user, challenge)
    award(user, challenge.points_value, reason: "Défi du jour complété: #{challenge.title}", pointable: challenge)
  end

  def self.award_for_onboarding(user, points)
    award(user, points, reason: "Points d'onboarding")
  end

  private

  def self.award(user, amount, reason:, pointable: nil)
    return 0 if amount <= 0

    user.user_points&.add_points!(amount, reason: reason, pointable: pointable)
    amount
  end
end
