class Badge < ApplicationRecord
  has_many :user_badges
  has_many :users, through: :user_badges

  validates :name, :condition_type, presence: true

  def self.check_and_award!(user)
    all.each do |badge|
      next if user.badges.include?(badge)
      next unless badge.condition_met?(user)

      UserBadge.create!(user: user, badge: badge, earned_at: Time.current)
    end
  end

  def condition_met?(user)
    case condition_type
    when "goals_created"
      user.goals.count >= condition_value
    when "goals_completed"
      user.goals.completed.count >= condition_value
    when "steps_completed"
      Step.joins(:goal).where(goals: { user_id: user.id }, status: :completed).count >= condition_value
    when "points_earned"
      user.total_points >= condition_value
    when "quizzes_correct"
      user.quiz_answers.where(correct: true).count >= condition_value
    else
      false
    end
  end
end
