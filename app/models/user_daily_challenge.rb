class UserDailyChallenge < ApplicationRecord
  belongs_to :user
  belongs_to :daily_challenge

  enum :status, { pending: 0, completed: 1, skipped: 2 }

  validates :daily_challenge_id, uniqueness: { scope: :user_id }
end
