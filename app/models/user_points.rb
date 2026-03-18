class UserPoints < ApplicationRecord
  belongs_to :user

  LEVEL_THRESHOLDS = [ 0, 100, 250, 500, 1000, 2000, 5000, 10000 ].freeze

  def add_points!(amount, reason:, pointable: nil)
    return if amount <= 0

    PointTransaction.create!(
      user: user,
      points: amount,
      reason: reason,
      pointable: pointable
    )

    increment!(:total_points, amount)
    check_level_up!
    Badge.check_and_award!(user)
  end

  def next_level_threshold
    LEVEL_THRESHOLDS[level] || LEVEL_THRESHOLDS.last
  end

  def progress_to_next_level
    current_threshold = LEVEL_THRESHOLDS[level - 1] || 0
    next_threshold = next_level_threshold
    range = next_threshold - current_threshold
    return 100 if range <= 0
    ((total_points - current_threshold).to_f / range * 100).clamp(0, 100).round
  end

  private

  def check_level_up!
    new_level = LEVEL_THRESHOLDS.each_with_index.select { |t, _| total_points >= t }.last&.last || 0
    new_level = [ new_level, LEVEL_THRESHOLDS.length - 1 ].min + 1
    update_column(:level, new_level) if new_level > level
  end
end
