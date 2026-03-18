class User < ApplicationRecord
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  has_one :user_points, dependent: :destroy
  has_many :goals, dependent: :destroy
  has_many :user_badges, dependent: :destroy
  has_many :badges, through: :user_badges
  has_many :quiz_answers, dependent: :destroy
  has_many :user_daily_challenges, dependent: :destroy
  has_many :daily_challenges, through: :user_daily_challenges
  has_many :point_transactions, dependent: :destroy

  after_create :initialize_points

  def total_points
    user_points&.total_points || 0
  end

  def level
    user_points&.level || 1
  end

  private

  def initialize_points
    create_user_points!(total_points: 0, level: 1)
  end
end
