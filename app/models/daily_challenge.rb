class DailyChallenge < ApplicationRecord
  belongs_to :category, optional: true
  has_many :user_daily_challenges, dependent: :destroy
  has_many :users, through: :user_daily_challenges

  validates :title, :challenge_date, presence: true

  scope :for_today, -> { where(challenge_date: Date.current) }
  scope :upcoming, -> { where("challenge_date > ?", Date.current) }
end
