class Goal < ApplicationRecord
  belongs_to :user
  belongs_to :category, optional: true
  has_many :steps, -> { order(:position) }, dependent: :destroy
  has_many :sub_steps, through: :steps
  has_many :goal_brand_offers, dependent: :destroy
  has_many :brand_offers, through: :goal_brand_offers
  has_many :quizzes, as: :quizzable, dependent: :destroy
  has_many :point_transactions, as: :pointable

  enum :goal_type, { desire: 0, challenge: 1, project: 2 }
  enum :term, { short: 0, medium: 1, long: 2 }
  enum :status, { pending: 0, in_progress: 1, completed: 2, abandoned: 3 }
  enum :source, { user_created: 0, app_suggested: 1 }
  enum :mood, { energized: 0, focused: 1, tired: 2, anxious: 3, neutral: 4 }

  validates :title, presence: true

  scope :for_today, -> { where(term: :short, status: [ :pending, :in_progress ]) }
  scope :upcoming, -> { where(term: :medium, status: [ :pending, :in_progress ]) }
  scope :active, -> { where.not(status: [ :completed, :abandoned ]) }

  def recalculate_progress!
    all_steps = steps.includes(:sub_steps)
    return if all_steps.empty?

    total_weight = all_steps.sum { |s| s.progress_weight + s.sub_steps.sum(&:progress_weight) }
    completed_weight = all_steps.sum do |s|
      weight = s.completed? ? s.progress_weight : 0
      weight + s.sub_steps.select(&:completed?).sum(&:progress_weight)
    end

    percentage = total_weight > 0 ? (completed_weight / total_weight * 100).round(2) : 0
    update_columns(progress_percentage: percentage, status: percentage >= 100 ? 2 : (percentage > 0 ? 1 : 0))
  end
end
