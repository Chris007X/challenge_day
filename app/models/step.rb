class Step < ApplicationRecord
  belongs_to :goal
  has_many :sub_steps, -> { order(:position) }, dependent: :destroy
  has_many :quizzes, as: :quizzable, dependent: :destroy

  acts_as_list scope: :goal

  enum :status, { pending: 0, in_progress: 1, completed: 2 }
  enum :sort_mode, { chronological: 0, by_difficulty: 1, by_time: 2 }

  validates :title, presence: true
  validates :difficulty, inclusion: { in: 1..5 }

  after_update :propagate_completion, if: -> { saved_change_to_status? && completed? }

  def points_for_completion
    (difficulty * 10) + ((time_required || 0) / 5).floor
  end

  private

  def propagate_completion
    goal.recalculate_progress!
  end
end
