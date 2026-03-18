class SubStep < ApplicationRecord
  belongs_to :step

  acts_as_list scope: :step

  enum :status, { pending: 0, in_progress: 1, completed: 2 }

  validates :title, presence: true
  validates :difficulty, inclusion: { in: 1..5 }

  after_update :propagate_completion, if: -> { saved_change_to_status? && completed? }

  def points_for_completion
    (difficulty * 5) + ((time_required || 0) / 10).floor
  end

  private

  def propagate_completion
    step.goal.recalculate_progress!
  end
end
